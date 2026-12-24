import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/data/milestone_store.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/domain/day_tally.dart';
import 'package:daytwine/domain/insights.dart';
import 'package:daytwine/domain/milestones.dart';
import 'package:daytwine/features/today/today_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef Insights = ({
  PeriodSummary now,
  PeriodSummary? before,
  List<Insight> noticed,
  Map<String, RoutineDays> routines,
  bool isEarly,
});

/// The last days, as many as asked for, and the same number before them.
// The type of a family is long and says nothing new.
// ignore: specify_nonobvious_property_types
final insightsProvider = Provider.autoDispose.family<Insights?, int>((
  ref,
  days,
) {
  final today = ref.watch(todayProvider);
  final from = today.addDays(1 - days);
  final routines = ref
      .watch(routineDaysProvider((from: from.addDays(-days), to: today)))
      .value;
  if (routines == null) return null;
  final records = [for (final routine in routines) routine.record];
  final starts = records.map(startOf).toList()..sort((a, b) => a.compareTo(b));
  final before = PeriodSummary.of(
    records,
    from: from.addDays(-days),
    to: from.addDays(-1),
  );
  return (
    now: PeriodSummary.of(records, from: from, to: today),
    // Half a period would compare unlike things.
    before:
        starts.isEmpty ||
            starts.first > from.addDays(-days) ||
            before.all.total == 0
        ? null
        : before,
    noticed: findInsights(
      records,
      from: from,
      today: today,
      zone: ref.watch(phoneZoneProvider),
    ),
    routines: {for (final routine in routines) routine.id: routine},
    isEarly:
        starts.isEmpty || today.daysSince(starts.first) < leastDaysForInsights,
  );
});

// The generated types are long and say nothing new.
// ignore: specify_nonobvious_property_types
final milestonesProvider = StreamProvider.autoDispose<List<ReachedMilestone>>(
  (ref) => ref.watch(milestoneStoreProvider).watch(),
);

/// What comes next. Reading it also saves what was reached.
// ignore: specify_nonobvious_property_types
final nextMilestonesProvider = FutureProvider.autoDispose<List<NextMilestone>>(
  (ref) => ref
      .watch(milestoneStoreProvider)
      .refresh(today: ref.watch(todayProvider)),
);

/// Every name, also of archived routines.
// ignore: specify_nonobvious_property_types
final routineNamesProvider = FutureProvider.autoDispose<Map<String, String>>((
  ref,
) async {
  final db = ref.watch(databaseProvider);
  return {
    for (final row in await db.select(db.routines).get()) row.id: row.title,
  };
});

String percentText(double part) => '${(part * 100).round()}%';

/// Such as "50 days logged".
String milestoneTitle(
  AppText text,
  Milestone milestone,
  Map<String, String> names,
) {
  final name = names[milestone.routineId] ?? '';
  return switch (milestone.kind) {
    MilestoneKind.fullDay => text.firstFullDay,
    MilestoneKind.backAgain => text.backAgain,
    MilestoneKind.days => text.daysLogged(milestone.amount),
    MilestoneKind.prayers => text.prayersCount(milestone.amount),
    MilestoneKind.hours => text.hoursOf(milestone.amount, name),
    MilestoneKind.updates => text.sentUpdates(milestone.amount),
    MilestoneKind.together => text.togetherForDays(name, milestone.amount),
  };
}
