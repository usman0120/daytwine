import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/data/routine_history.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/makeup.dart';
import 'package:daytwine/domain/prayer.dart';
import 'package:drift/drift.dart';

/// Counts missed prayers and what was made up (H5). It never changes the
/// original day.
class MakeupStore {
  const MakeupStore(this._db, this._log);

  /// An event at this place is a make-up prayer. No day of a routine has it.
  static const int slot = DayLog.makeupSlot;

  final AppDatabase _db;
  final DayLog _log;

  Stream<Map<Prayer, MakeupBalance>> watch({required Day today}) => _db
      .customSelect(
        // Its own words: Drift gives equal queries one shared stream, and then
        // only the tables of the first would count.
        "SELECT 'makeup'",
        readsFrom: {
          _db.routines,
          _db.routineVersions,
          _db.events,
          _db.pauses,
          _db.makeupOpening,
        },
      )
      .watch()
      .asyncMap((_) => read(today: today));

  Future<Map<Prayer, MakeupBalance>> read({required Day today}) =>
      _db.transaction(() async {
        final openings = {
          for (final row in await _db.select(_db.makeupOpening).get())
            row.prayer: row,
        };
        final routines = await _routines();
        final histories = await readHistories(_db, routines);
        final madeUp = await _madeUp();
        return {
          for (final prayer in Prayer.values)
            prayer: () {
              final opening = openings[prayer.name];
              final since = opening == null ? null : Day.parse(opening.asOf);
              var missed = 0;
              for (final routine in routines) {
                if (routine.prayer != prayer.name) continue;
                final history = histories[routine.id];
                if (history == null) continue;
                missed += missedDays(
                  history.judge(today: today),
                  since ?? history.schedule.versions.first.from,
                );
              }
              return MakeupBalance(
                opening: opening?.count ?? 0,
                missed: missed,
                madeUp: [
                  for (final day in madeUp[prayer.name] ?? const <Day>[])
                    if (since == null || day >= since) day,
                ].length,
              );
            }(),
        };
      });

  /// Says how many are left now. An estimate is fine.
  Future<void> setLeft(Map<Prayer, int> left, {required Day today}) =>
      _db.transaction(() async {
        final madeUp = await _madeUp();
        for (final MapEntry(key: prayer, value: count) in left.entries) {
          if (count < 0) throw ArgumentError('A count cannot be negative');
          final already = [
            for (final day in madeUp[prayer.name] ?? const <Day>[])
              if (day >= today) day,
          ].length;
          await _db
              .into(_db.makeupOpening)
              .insertOnConflictUpdate(
                MakeupOpeningCompanion.insert(
                  prayer: prayer.name,
                  // What was made up today is already out of the number.
                  count: count + already,
                  asOf: '$today',
                ),
              );
        }
        await _db
            .into(_db.outbox)
            .insert(
              OutboxCompanion.insert(path: 'private/makeup', payload: '{}'),
            );
      });

  /// One more was made up today. Returns what takes it back.
  Future<Future<void> Function()> logOne(
    Prayer prayer, {
    required Day today,
  }) async {
    final routine = (await _routines())
        .where((r) => r.prayer == prayer.name)
        .last;
    final place = (routineId: routine.id, day: today, slot: slot);
    await _log.add(place, const [NewLog.done()]);
    return () => _log.takeOff(place, 1);
  }

  /// The active ones come last.
  Future<List<RoutineRow>> _routines() =>
      (_db.select(_db.routines)
            ..where(
              (r) => r.prayer.isIn([for (final p in Prayer.values) p.name]),
            )
            ..orderBy([
              (r) => OrderingTerm(expression: r.status.equals('active')),
              (r) => OrderingTerm(expression: r.createdAt),
              (r) => OrderingTerm(expression: r.id),
            ]))
          .get();

  Future<Map<String, List<Day>>> _madeUp() async {
    final undone = _db.alias(_db.events, 'undone');
    final rows =
        await (_db.select(_db.events).join([
              innerJoin(
                _db.routines,
                _db.routines.id.equalsExp(_db.events.routineId),
              ),
              leftOuterJoin(
                undone,
                undone.targetEvent.equalsExp(_db.events.id),
              ),
            ])..where(
              _db.events.slot.equals(slot) &
                  _db.events.action.equals('done') &
                  _db.routines.prayer.isNotNull() &
                  undone.id.isNull(),
            ))
            .get();
    final days = <String, List<Day>>{};
    for (final row in rows) {
      (days[row.readTable(_db.routines).prayer!] ??= []).add(
        Day.parse(row.readTable(_db.events).day),
      );
    }
    return days;
  }
}
