import 'dart:convert';

import 'package:daytwine/data/database/app_database.dart';
import 'package:drift/drift.dart';
import 'package:meta/meta.dart';

enum SignInWay { google, email }

/// Who is signed in on this phone.
@immutable
class Account {
  const Account({
    required this.uid,
    required this.way,
    this.email = '',
    this.name = '',
    this.isSyncOn = true,
  });

  factory Account.fromJson(Map<String, Object?> json) => Account(
    uid: json['uid']! as String,
    way: SignInWay.values.asNameMap()[json['way']] ?? SignInWay.email,
    email: json['email'] as String? ?? '',
    name: json['name'] as String? ?? '',
    isSyncOn: json['sync'] as bool? ?? true,
  );

  /// The rules ask for the same.
  static const nameLength = 40;

  final String uid;
  final SignInWay way;
  final String email;

  /// What the people one shares with see.
  final String name;
  final bool isSyncOn;

  Account copyWith({String? name, bool? isSyncOn}) => Account(
    uid: uid,
    way: way,
    email: email,
    name: name ?? this.name,
    isSyncOn: isSyncOn ?? this.isSyncOn,
  );

  Map<String, Object?> toJson() => {
    'uid': uid,
    'way': way.name,
    'email': email,
    'name': name,
    'sync': isSyncOn,
  };
}

/// How the last sync went.
typedef SyncState = ({
  DateTime? at,
  bool isWaiting,
  int refused,
  bool isSignedOut,
});

/// Keeps who is signed in and how far sync has come. All of it is about this
/// phone, so none of it goes into a backup file.
class AccountStore {
  const AccountStore(this._db);

  static const accountKey = 'account';
  static const ownerKey = 'account_owner';
  static const cursorsKey = 'cursors';
  static const syncedKey = 'synced_at';

  /// The cloud wants the person to sign in again.
  static const signedOutKey = 'signed_out';

  /// What belongs to this phone and its account.
  static const Set<String> keys = {
    accountKey,
    ownerKey,
    cursorsKey,
    syncedKey,
    signedOutKey,
    'usage',
  };

  final AppDatabase _db;

  Future<Account?> read() async => _account(await readKey(_db, accountKey));

  Stream<Account?> watch() =>
      (_db.select(_db.kv)..where((k) => k.key.equals(accountKey)))
          .watchSingleOrNull()
          .map((row) => _account(row?.value));

  static Account? _account(String? value) => value == null
      ? null
      : Account.fromJson(jsonDecode(value) as Map<String, Object?>);

  Future<void> save(Account account) =>
      writeKey(_db, accountKey, jsonEncode(account.toJson()));

  /// Changes one thing, when somebody is signed in.
  Future<void> change(Account Function(Account now) change) =>
      _db.transaction(() async {
        final now = await read();
        if (now != null) await save(change(now));
      });

  /// What is waiting, what was refused and when it last worked.
  Stream<SyncState> watchState() => _db
      .customSelect(
        'SELECT (SELECT value FROM kv WHERE key = ?1) AS at, '
        // What rests with its plan does not count as waiting.
        '(SELECT count(*) FROM outbox o WHERE NOT EXISTS '
        "(SELECT 1 FROM spaces s WHERE s.paused = 1 AND s.my_role = 'doer' "
        "AND (o.path LIKE 'spaces/' || s.id || '/days/%' "
        "OR o.path LIKE 'spaces/' || s.id || '/updates/%'))) AS waiting, "
        "(SELECT count(*) FROM outbox WHERE last_error = 'refused') AS refused, "
        '(SELECT count(*) FROM kv WHERE key = ?2) AS signed_out',
        variables: [
          Variable.withString(syncedKey),
          Variable.withString(signedOutKey),
        ],
        readsFrom: {_db.kv, _db.outbox, _db.spaces},
      )
      .watchSingle()
      .map(
        (row) => (
          at: switch (row.read<String?>('at')) {
            null => null,
            final at => DateTime.fromMillisecondsSinceEpoch(
              int.parse(at),
              isUtc: true,
            ),
          },
          isWaiting: row.read<int>('waiting') > 0,
          refused: row.read<int>('refused'),
          isSignedOut: row.read<int>('signed_out') > 0,
        ),
      );
}

Future<String?> readKey(AppDatabase db, String key) async => (await (db.select(
  db.kv,
)..where((k) => k.key.equals(key))).getSingleOrNull())?.value;

Future<void> writeKey(AppDatabase db, String key, String? value) async {
  if (value == null) {
    await (db.delete(db.kv)..where((k) => k.key.equals(key))).go();
  } else {
    await db
        .into(db.kv)
        .insertOnConflictUpdate(KvCompanion.insert(key: key, value: value));
  }
}
