import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';
import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/remote/account_store.dart';
import 'package:daytwine/data/remote/outbox.dart';
import 'package:drift/drift.dart';

/// Why a backup file could not be opened. Nothing on the phone has changed.
enum BackupProblem {
  /// The password is wrong, or the file was changed. They look the same.
  wrongPassword,

  /// It is not one of our files.
  notABackup,

  /// It was made by a newer version of the app.
  tooNew,
}

class BackupException implements Exception {
  const BackupException(this.problem);

  final BackupProblem problem;

  @override
  String toString() => 'BackupException: ${problem.name}';
}

/// Everything in the database as one file with a password (H6).
///
/// The file is: 8 letters, a version byte, 16 bytes of salt, 12 bytes of nonce,
/// the locked text and 16 bytes that prove it was not changed. The key comes
/// from the password with Argon2id, which is slow on purpose.
class Backup {
  const Backup(
    this._db, {
    this.memory = 19456,
    this.iterations = 2,
    this.inPlace = false,
  });

  static const minPassword = 10;
  static const _name = 'DAYTWINE';
  static const _format = 1;

  /// Made again from the rest, or only about this phone's own state.
  static const Set<String> _left = {
    'alarms',
    'day_results',
    'outbox',
    ..._ownKeys,
  };
  static const _ownKeys = {
    'alarm_texts',
    'alarm_speech',
    'child_mode',
    'app_lock',
  };

  bool _staysHere(Object? key) =>
      _left.contains(key) || AccountStore.keys.contains(key);

  final AppDatabase _db;

  /// In KiB. Tests use less, to be quick.
  final int memory;
  final int iterations;

  /// Works without a second thread, which widget tests cannot wait for.
  final bool inPlace;

  Future<T> _aside<T>(Future<T> Function() work) =>
      inPlace ? work() : Isolate.run(work);

  Future<Uint8List> make(String password) async {
    final text = jsonEncode({
      'schema': _db.schemaVersion,
      'tables': await _db.transaction(
        () async => {
          for (final table in _tables)
            table.actualTableName: [
              for (final row
                  in await _db
                      .customSelect('SELECT * FROM "${table.actualTableName}"')
                      .get())
                if (!_staysHere(row.data['key'])) row.data,
            ],
        },
      ),
    });
    return await _aside(_locker(text, password, memory, iterations));
  }

  /// Puts back what is in [file], in place of what is on the phone. It is all
  /// or nothing.
  Future<void> restore(Uint8List file, String password) async {
    final text = await _aside(_unlocker(file, password, memory, iterations));
    final content = jsonDecode(text) as Map<String, Object?>;
    if ((content['schema']! as int) > _db.schemaVersion) {
      throw const BackupException(BackupProblem.tooNew);
    }
    final saved = content['tables']! as Map<String, Object?>;
    await _db.transaction(() async {
      await _db.customStatement('PRAGMA defer_foreign_keys = ON');
      final account = await AccountStore(_db).read();
      final owner = await readKey(_db, AccountStore.ownerKey);
      await _empty();
      for (final table in _tables) {
        final name = table.actualTableName;
        final known = table.columnsByName.keys.toSet();
        for (final row in saved[name] as List? ?? const <Object?>[]) {
          final values = {
            for (final MapEntry(:key, :value)
                in (row! as Map<String, Object?>).entries)
              if (known.contains(key)) key: value,
          };
          final columns = values.keys.map((c) => '"$c"').join(', ');
          final marks = List.filled(values.length, '?').join(', ');
          await _db.customStatement(
            'INSERT INTO "$name" ($columns) VALUES ($marks)',
            values.values.toList(),
          );
        }
      }
      // Someone who is signed in stays so, and what came back is sent too.
      if (account != null) {
        await AccountStore(_db).save(account);
        await writeKey(_db, AccountStore.ownerKey, owner);
        await enqueueAll(_db);
      }
    });
    _db.markTablesUpdated(_db.allTables);
  }

  /// Deletes everything on this phone.
  Future<void> clear() async {
    await _db.transaction(() async {
      await _db.customStatement('PRAGMA defer_foreign_keys = ON');
      await _empty();
    });
    _db.markTablesUpdated(_db.allTables);
  }

  /// The alarms stay in their table, so that they are also taken back from
  /// Android.
  Future<void> _empty() async {
    for (final table in _db.allTables) {
      final name = table.actualTableName;
      if (name == 'alarms') continue;
      await _db.customStatement(
        name == 'kv'
            ? 'DELETE FROM kv WHERE key NOT IN '
                  "(${_ownKeys.map((k) => "'$k'").join(', ')})"
            : 'DELETE FROM "$name"',
      );
    }
  }

  Iterable<TableInfo<Table, Object?>> get _tables =>
      _db.allTables.where((t) => !_left.contains(t.actualTableName));

  // Made in static functions, so that they do not carry the database along.
  static Future<Uint8List> Function() _locker(
    String text,
    String password,
    int memory,
    int iterations,
  ) =>
      () => _lock(text, password, memory, iterations);

  static Future<String> Function() _unlocker(
    Uint8List file,
    String password,
    int memory,
    int iterations,
  ) =>
      () => _unlock(file, password, memory, iterations);

  static Future<Uint8List> _lock(
    String text,
    String password,
    int memory,
    int iterations,
  ) async {
    final random = Random.secure();
    List<int> bytes(int count) => [
      for (var i = 0; i < count; i++) random.nextInt(256),
    ];
    final head = [...ascii.encode(_name), _format];
    final salt = bytes(16);
    final box = await DartAesGcm.with256bits().encrypt(
      gzip.encode(utf8.encode(text)),
      secretKey: await _key(password, salt, memory, iterations),
      nonce: bytes(12),
      aad: head,
    );
    return Uint8List.fromList([
      ...head,
      ...salt,
      ...box.nonce,
      ...box.cipherText,
      ...box.mac.bytes,
    ]);
  }

  static Future<String> _unlock(
    Uint8List file,
    String password,
    int memory,
    int iterations,
  ) async {
    const headLength = _name.length + 1;
    const start = headLength + 16 + 12;
    if (file.length < start + 16 ||
        String.fromCharCodes(file.take(_name.length)) != _name) {
      throw const BackupException(BackupProblem.notABackup);
    }
    if (file[_name.length] > _format) {
      throw const BackupException(BackupProblem.tooNew);
    }
    try {
      final plain = await DartAesGcm.with256bits().decrypt(
        SecretBox(
          file.sublist(start, file.length - 16),
          nonce: file.sublist(headLength + 16, start),
          mac: Mac(file.sublist(file.length - 16)),
        ),
        secretKey: await _key(
          password,
          file.sublist(headLength, headLength + 16),
          memory,
          iterations,
        ),
        aad: file.sublist(0, headLength),
      );
      return utf8.decode(gzip.decode(plain));
    } on SecretBoxAuthenticationError {
      throw const BackupException(BackupProblem.wrongPassword);
    }
  }

  static Future<SecretKey> _key(
    String password,
    List<int> salt,
    int memory,
    int iterations,
  ) => DartArgon2id(
    memory: memory,
    iterations: iterations,
    parallelism: 1,
    hashLength: 32,
  ).deriveKey(secretKey: SecretKey(utf8.encode(password)), nonce: salt);
}
