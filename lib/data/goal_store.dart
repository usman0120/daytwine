import 'dart:convert';

import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/goal.dart';
import 'package:drift/drift.dart';

/// A goal with the routine it counts.
typedef GoalOfRoutine = ({RoutineDays routine, GoalProgress progress});

/// Saves goals over a period (R12). Progress is never saved.
class GoalStore {
  const GoalStore(this._db);

  final AppDatabase _db;

  Future<void> save({
    required String routineId,
    required double amount,
    required Day from,
    required Day to,
    String? id,
  }) => _db.transaction(() async {
    final goal = Goal(
      id: id ?? newId(),
      routineId: routineId,
      amount: amount,
      from: from,
      to: to,
    );
    await _db
        .into(_db.goals)
        .insertOnConflictUpdate(
          GoalsCompanion.insert(
            id: goal.id,
            routineId: goal.routineId,
            amount: goal.amount,
            fromDay: '${goal.from}',
            toDay: '${goal.to}',
          ),
        );
    await _queue(goal.id);
  });

  Future<void> delete(String id) => _db.transaction(() async {
    await (_db.delete(_db.goals)..where((g) => g.id.equals(id))).go();
    await _queue(id);
  });

  /// Every goal, the one that ends first at the top.
  Stream<List<GoalOfRoutine>> watch(Day today) => _db
      .customSelect(
        // Drift joins streams with the same text, so this one needs its own.
        "SELECT 'goals'",
        readsFrom: {..._db.routineTables, _db.goals},
      )
      .watch()
      .asyncMap((_) => _read(today));

  Future<List<GoalOfRoutine>> _read(Day today) => _db.transaction(() async {
    final rows =
        await (_db.select(_db.goals)..orderBy([
              (g) => OrderingTerm(expression: g.toDay),
              (g) => OrderingTerm(expression: g.id),
            ]))
            .get();
    if (rows.isEmpty) return const [];
    final first = rows
        .map((g) => g.fromDay)
        .reduce((a, b) => a.compareTo(b) < 0 ? a : b);
    final routines = {
      for (final routine in await readRoutineDays(
        _db,
        from: Day.parse(first),
        to: today,
        today: today,
      ))
        routine.id: routine,
    };
    return [
      for (final row in rows)
        if (routines[row.routineId] case final routine?)
          (
            routine: routine,
            progress: GoalProgress.of(
              Goal(
                id: row.id,
                routineId: row.routineId,
                amount: row.amount,
                from: Day.parse(row.fromDay),
                to: Day.parse(row.toDay),
              ),
              kind: routine.judge.schedule.kind,
              resultOn: routine.judge.resultOn,
              today: today,
            ),
          ),
    ];
  });

  /// Goals are private, so they never go to a shared space.
  Future<void> _queue(String id) => _db
      .into(_db.outbox)
      .insert(
        OutboxCompanion.insert(
          path: 'private/goals/$id',
          payload: jsonEncode({'goal': id}),
        ),
      );
}
