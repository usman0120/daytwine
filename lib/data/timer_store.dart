import 'dart:convert';

import 'package:daytwine/core/clock.dart';
import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/domain/focus_timer.dart';
import 'package:drift/drift.dart';

/// Which routine and time a timer is for. The timer itself knows its day.
typedef TimerKey = ({String routineId, int slot});

const _prefix = 'timer/';

String _nameOf(TimerKey key) => '$_prefix${key.routineId}/${key.slot}';

/// Keeps timers on the phone, so they go on when the app is closed.
class TimerStore {
  TimerStore(this._db, this._log, {required this._clock});

  final AppDatabase _db;
  final DayLog _log;
  final Clock _clock;

  /// Every timer that was started and not finished.
  Stream<Map<TimerKey, FocusTimer>> watch() => _all().watch().map(_decode);

  Future<Map<TimerKey, FocusTimer>> read() async => _decode(await _all().get());

  SimpleSelectStatement<Kv, KvRow> _all() =>
      _db.select(_db.kv)..where((k) => k.key.like('$_prefix%'));

  static Map<TimerKey, FocusTimer> _decode(List<KvRow> rows) => {
    for (final row in rows)
      _keyOf(row.key): FocusTimer.fromJson(
        jsonDecode(row.value) as Map<String, Object?>,
      ),
  };

  Future<void> save(TimerKey key, FocusTimer timer) => _db
      .into(_db.kv)
      .insertOnConflictUpdate(
        KvCompanion.insert(
          key: _nameOf(key),
          value: jsonEncode(timer.toJson()),
        ),
      );

  Future<void> clear(TimerKey key) =>
      (_db.delete(_db.kv)..where((k) => k.key.equals(_nameOf(key)))).go();

  /// Logs the minutes and ends the timer, or neither. Returns the minutes.
  Future<int> finish(TimerKey key, FocusTimer timer) async {
    final minutes = timer.minutes(_clock.nowUtc());
    await _db.transaction(() async {
      if (minutes > 0) {
        await _log.add(
          (routineId: key.routineId, day: timer.day, slot: key.slot),
          [NewLog.done(amount: minutes.toDouble())],
        );
      }
      await clear(key);
    });
    return minutes;
  }
}

TimerKey _keyOf(String name) {
  final [_, id, slot] = name.split('/');
  return (routineId: id, slot: int.parse(slot));
}

/// Follows a routine whose times changed today.
Future<void> moveTimers(
  AppDatabase db,
  String routineId,
  Map<int, int> places,
) async {
  final rows = await (db.select(
    db.kv,
  )..where((k) => k.key.like('$_prefix$routineId/%'))).get();
  for (final row in rows) {
    await (db.delete(db.kv)..where((k) => k.key.equals(row.key))).go();
  }
  for (final row in rows) {
    if (places[_keyOf(row.key).slot] case final place?) {
      await db
          .into(db.kv)
          .insert(
            KvCompanion.insert(
              key: _nameOf((routineId: routineId, slot: place)),
              value: row.value,
            ),
          );
    }
  }
}
