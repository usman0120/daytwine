import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_tally.dart';
import 'package:daytwine/domain/milestones.dart';
import 'package:daytwine/domain/together.dart';
import 'package:drift/drift.dart';

typedef ReachedMilestone = ({Milestone milestone, Day on, bool isNew});

extension RecordOfRoutine on RoutineDays {
  RoutineRecord get record => (id: id, judge: judge, prayer: prayer);
}

/// What two people both do, from their two plans.
Future<List<Together>> readTogether(
  AppDatabase db, {
  required String mine,
  required String theirs,
  required Day myToday,
  required Day theirToday,
}) => db.transaction(() async {
  Future<List<SharedRoutine>> of(String space, Day today) async => [
    for (final routine in await readRoutineDays(
      db,
      space: space,
      to: today,
      today: today,
    ))
      (title: routine.title, pack: routine.pack, judge: routine.judge),
  ];
  return Together.of(
    await of(mine, myToday),
    await of(theirs, theirToday),
    myToday: myToday,
    theirToday: theirToday,
  );
});

/// Keeps what was reached for good (J3).
class MilestoneStore {
  const MilestoneStore(this._db);

  final AppDatabase _db;

  /// Looks for new ones and returns what comes next. One that was reached is
  /// never taken away, also when a log is.
  Future<List<NextMilestone>> refresh({required Day today}) =>
      _db.transaction(() async {
        final routines = await readRoutineDays(_db, to: today, today: today);
        final sent =
            await (_db.selectOnly(_db.dailyUpdates, distinct: true)
                  ..addColumns([_db.dailyUpdates.day])
                  ..where(_db.dailyUpdates.state.equals('sent') & _mine))
                .get();
        final found = findMilestones(
          [for (final routine in routines) routine.record],
          today: today,
          updates: [
            for (final row in sent) Day.parse(row.read(_db.dailyUpdates.day)!),
          ],
          together: await _together(today),
        );
        await _db.batch((batch) {
          for (final MapEntry(key: milestone, value: day)
              in found.reached.entries) {
            batch.insert(
              _db.milestones,
              MilestonesCompanion.insert(key: milestone.key, reachedOn: '$day'),
              mode: InsertMode.insertOrIgnore,
            );
          }
        });
        return found.next;
      });

  /// The days with each person who does the same routines (S12), by the ID
  /// of their plan.
  Future<Map<String, List<Day>>> _together(Day today) async {
    final pairs = await (_db.select(
      _db.spaces,
    )..where((s) => s.pairId.isNotNull() & s.endedAt.isNull())).get();
    final days = <String, List<Day>>{};
    for (final theirs in pairs.where((s) => s.myRole == 'helper')) {
      final mine = pairs
          .where((s) => s.pairId == theirs.pairId && s.myRole == 'doer')
          .firstOrNull;
      if (mine == null) continue;
      final both = await readTogether(
        _db,
        mine: mine.id,
        theirs: theirs.id,
        myToday: today,
        theirToday: today,
      );
      days[theirs.id] = {for (final one in both) ...one.days}.toList()..sort();
    }
    return days;
  }

  /// Updates of other people are in the same table.
  Expression<bool> get _mine => _db.dailyUpdates.spaceId.isInQuery(
    _db.selectOnly(_db.spaces)
      ..addColumns([_db.spaces.id])
      ..where(_db.spaces.myRole.equals('doer')),
  );

  /// The newest first.
  Stream<List<ReachedMilestone>> watch() =>
      (_db.select(_db.milestones)..orderBy([
            (m) => OrderingTerm.desc(m.reachedOn),
            (m) => OrderingTerm(expression: m.key),
          ]))
          .watch()
          .map(
            (rows) => [
              for (final row in rows)
                if (Milestone.parse(row.key) case final milestone?)
                  (
                    milestone: milestone,
                    on: Day.parse(row.reachedOn),
                    isNew: row.seen == 0,
                  ),
            ],
          );

  Future<void> markSeen() =>
      (_db.update(_db.milestones)..where((m) => m.seen.equals(0))).write(
        const MilestonesCompanion(seen: Value(1)),
      );
}
