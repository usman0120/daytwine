import 'dart:convert';

import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/remote/outbox.dart';
import 'package:daytwine/domain/app_settings.dart';
import 'package:drift/drift.dart';

/// Keeps the app's own choices on this phone.
class SettingsStore {
  const SettingsStore(this._db);

  static const _key = 'settings';

  final AppDatabase _db;

  Future<AppSettings> read() async => _decode(await _row().getSingleOrNull());

  Stream<AppSettings> watch() => _row().watchSingleOrNull().map(_decode);

  /// Changes one thing and keeps the rest.
  Future<void> change(AppSettings Function(AppSettings now) change) =>
      _db.transaction(() async {
        final next = change(await read());
        await _db
            .into(_db.kv)
            .insertOnConflictUpdate(
              KvCompanion.insert(key: _key, value: jsonEncode(next.toJson())),
            );
        await enqueue(_db, 'private/settings/$_key');
      });

  SimpleSelectStatement<Kv, KvRow> _row() =>
      _db.select(_db.kv)..where((k) => k.key.equals(_key));

  static AppSettings _decode(KvRow? row) {
    if (row == null) return const AppSettings();
    try {
      return AppSettings.fromJson(
        jsonDecode(row.value) as Map<String, Object?>,
      );
    } on FormatException {
      return const AppSettings();
    }
  }
}
