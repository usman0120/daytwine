import 'dart:convert';

import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/routine_history.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/prayer.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:drift/drift.dart';

/// A routine with its results for a few days.
class RoutineDays {
  const RoutineDays({
    required this.id,
    required this.title,
    required this.colour,
    required this.judge,
    this.spaceId = '',
    this.pack,
    this.unit,
    this.faith,
    this.prayers,
    this.isArchived = false,
    this.quickAmounts = const [1],
    this.stepTitles = const {},
  });

  final String id;

  /// What the person typed. Never translated.
  final String title;

  /// A name from the routine colours in `design/tokens.json`.
  final String colour;

  /// Covers only the days that were asked for.
  final DayJudge judge;
  final String? unit;

  /// The plan it is in.
  final String spaceId;

  /// Which pack routine it came from, such as `care/water`.
  final String? pack;

  /// One of the [Prayer]s or a [FaithItem]. Such a routine stays out of
  /// updates unless the person includes prayers.
  final String? faith;

  /// Null until the prayer part is known.
  final PrayerClock? prayers;

  /// A prayer or another part of a person's faith, which stays private until
  /// they choose to share it (S8, U5).
  bool get isFaith => faith != null || (pack?.startsWith('reflect/') ?? false);

  /// Which of the five prayers this is.
  Prayer? get prayer => Prayer.values.asNameMap()[faith];

  /// Ended by the person. Its past stays in the calendar.
  final bool isArchived;

  /// What the quick buttons add, in the person's order.
  final List<double> quickAmounts;

  /// What each step is called, by its ID.
  final Map<String, String> stepTitles;

  /// What the button on the day line adds.
  double get quickAmount => quickAmounts.first;
}

/// Something was logged and not taken back.
const _wasEverDone =
    'EXISTS (SELECT 1 FROM events e WHERE e.routine_id = routines.id '
    "AND e.action <> 'void' AND NOT EXISTS "
    '(SELECT 1 FROM events v WHERE v.target_event = e.id '
    "AND v.action = 'void'))";

/// The routines this person does, again after every change. An archived one is
/// there only when something was logged for it.
Stream<List<RoutineDays>> watchRoutineDays(
  AppDatabase db, {
  required Day from,
  required Day to,
  required Day today,
  PrayerClock? prayers,
  String? space,
  Day? knownBefore,
}) => db
    .customSelect('SELECT 1', readsFrom: db.routineTables)
    .watch()
    .asyncMap(
      (_) => readRoutineDays(
        db,
        space: space,
        knownBefore: knownBefore,
        from: from,
        to: to,
        today: today,
        prayers: prayers,
      ),
    );

/// One routine with every day since its start. Null when it does not exist.
Stream<RoutineDays?> watchWholeRoutine(
  AppDatabase db,
  String id, {
  required Day today,
  PrayerClock? prayers,
}) => db
    .customSelect('SELECT 1', readsFrom: db.routineTables)
    .watch()
    .asyncMap(
      (_) async => (await readRoutineDays(
        db,
        only: id,
        to: today,
        today: today,
        prayers: prayers,
      )).firstOrNull,
    );

extension RoutineTables on AppDatabase {
  /// Every table that decides what a routine shows.
  Set<ResultSetImplementation<dynamic, dynamic>> get routineTables => {
    spaces,
    routines,
    routineVersions,
    events,
    pauses,
  };
}

/// The same once. Without [from] it holds every day since the start, and
/// with [only] a single routine. With a [space] it is that plan, also when
/// someone else does it. Then days from [knownBefore] on may not have arrived.
Future<List<RoutineDays>> readRoutineDays(
  AppDatabase db, {
  required Day to,
  required Day today,
  Day? from,
  String? only,
  String? space,
  Day? knownBefore,
  PrayerClock? prayers,
}) => db.transaction(() async {
  final mine =
      db.select(db.routines).join([
          innerJoin(db.spaces, db.spaces.id.equalsExp(db.routines.spaceId)),
        ])
        ..where(
          (db.routines.status.equals('active') |
                  (db.routines.status.equals('archived') &
                      const CustomExpression<bool>(_wasEverDone))) &
              (only == null
                  ? const Constant(true)
                  : db.routines.id.equals(only)) &
              (space == null
                  ? db.spaces.myRole.equals('doer')
                  : db.spaces.id.equals(space)) &
              db.spaces.endedAt.isNull(),
        )
        ..orderBy([
          OrderingTerm(expression: db.routines.sortOrder),
          OrderingTerm(expression: db.routines.createdAt),
          OrderingTerm(expression: db.routines.id),
        ]);
  final routines = [
    for (final row in await mine.get()) row.readTable(db.routines),
  ];
  final histories = await readHistories(db, routines, from: from, to: to);
  final (:quick, :steps) = await _extras(db, routines);
  return [
    for (final routine in routines)
      if (histories[routine.id] case final history?)
        RoutineDays(
          id: routine.id,
          title: routine.title,
          colour: routine.colour,
          spaceId: routine.spaceId,
          pack: routine.pack,
          judge: history.judge(
            today: today,
            knownBefore: knownBefore,
            openFrom:
                routine.prayer == Prayer.isha.name &&
                    (prayers?.isBeforeFajr ?? false)
                ? today.addDays(-1)
                : null,
          ),
          unit: routine.unit,
          faith: routine.prayer,
          prayers: prayers,
          isArchived: routine.status == 'archived',
          quickAmounts:
              quick[routine.id] ??
              defaultQuickAmounts(history.schedule.versions.last.target),
          stepTitles: steps[routine.id] ?? const {},
        ),
  ];
});

/// The quick buttons of each routine's newest version, and the name of every
/// step it ever had.
Future<
  ({Map<String, List<double>> quick, Map<String, Map<String, String>> steps})
>
_extras(AppDatabase db, List<RoutineRow> routines) async {
  final versions =
      await (db.select(db.routineVersions)
            ..where((v) => v.routineId.isIn(routines.map((r) => r.id)))
            ..orderBy([(v) => OrderingTerm(expression: v.fromDay)]))
          .get();
  final quick = <String, List<double>>{};
  final steps = <String, Map<String, String>>{};
  for (final version in versions) {
    if (version.quickAdd case final amounts?) {
      quick[version.routineId] = [
        for (final amount in jsonDecode(amounts) as List)
          (amount as num).toDouble(),
      ];
    }
    if (version.steps case final list?) {
      for (final step in jsonDecode(list) as List) {
        final {'id': id as String, 'title': title as String} =
            step as Map<String, Object?>;
        (steps[version.routineId] ??= {})[id] = title;
      }
    }
  }
  return (quick: quick, steps: steps);
}
