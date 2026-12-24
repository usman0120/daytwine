import 'dart:convert';

import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/domain/day.dart';

/// The one small thing for the next week (J4). It stays on this phone.
class WeekChoice {
  const WeekChoice(this._db);

  static const _key = 'week_choice';

  final AppDatabase _db;

  /// What was chosen after the week that began on [week].
  Stream<String?> watch(Day week) =>
      (_db.select(
        _db.kv,
      )..where((k) => k.key.equals(_key))).watchSingleOrNull().map((row) {
        if (row == null) return null;
        final saved = jsonDecode(row.value) as Map<String, Object?>;
        return saved['week'] == '$week' ? saved['choice'] as String? : null;
      });

  Future<void> choose(Day week, String choice) => _db
      .into(_db.kv)
      .insertOnConflictUpdate(
        KvCompanion.insert(
          key: _key,
          value: jsonEncode({'week': '$week', 'choice': choice}),
        ),
      );
}
