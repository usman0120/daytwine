import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_tally.dart';
import 'package:daytwine/domain/milestones.dart';
import 'package:drift/drift.dart';

typedef ReachedMilestone = ({Milestone milestone, Day on, bool isNew});

extension RecordOfRoutine on RoutineDays {
  RoutineRecord get record => (id: id, judge: judge, prayer: prayer);
}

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
