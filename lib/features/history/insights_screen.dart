import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/app_sheet.dart';
import 'package:daytwine/app/widgets/bars_card.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:daytwine/app/widgets/stats_row.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/data/goal_store.dart';
import 'package:daytwine/data/milestone_store.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_tally.dart';
import 'package:daytwine/domain/goal.dart';
import 'package:daytwine/domain/insights.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/features/history/goals_screen.dart';
import 'package:daytwine/features/history/summary.dart';
import 'package:daytwine/features/today/today_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Best weekdays, patterns and the change since the period before
/// (`insights`, H9, H10).
class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  int _days = 30;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final found = ref.watch(insightsProvider(_days));
    return AppPage(
      title: text.insights,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          SegmentRow<int>(
            choices: [
              (7, text.sevenDays),
              (30, text.thirtyDays),
              (90, text.ninetyDays),
              (365, text.oneYear),
            ],
            selected: _days,
            onSelect: (days) => setState(() => _days = days),
          ),
          if (found != null) ..._found(text, found),
          _Links(),
        ],
      ),
    );
  }

  List<Widget> _found(AppText text, Insights found) {
    final palette = context.palette;
    final quiet = context.sizes.body.copyWith(color: palette.quiet);
    final part = found.now.all.part;
    final before = found.before?.all.part;
    final first = ref.watch(firstWeekdayProvider);
    final weakest = found.now.weakest;
    return [
      StatsRow([
        (value: part == null ? '–' : percentText(part), label: text.done3),
        if (part != null && before != null)
          (
            value: _change(part, before),
            label: switch (_days) {
              7 => text.vsLastWeek,
              30 => text.vsLastMonth,
              365 => text.vsLastYear,
              _ => text.vsPeriodBefore(_days),
            },
          ),
        (
          value: numberText(text, found.now.fullDays.toDouble()),
          label: text.fullDays,
        ),
      ]),
      if (part != null)
        BarsCard(
          title: text.whichDaysGoBest,
          bars: [
            for (var i = 0; i < 7; i++)
              () {
                final weekday = (first - 1 + i) % 7 + 1;
                final part = found.now.byWeekday[weekday].part;
                // 4 January 2027 was a Monday.
                final day = Day(2027, 1, 3 + weekday);
                final percent = part == null ? '–' : percentText(part);
                final meaning = text.percentDoneOn(
                  fullWeekdayText(text, day),
                  percent,
                );
                return (
                  value: percent,
                  name: weekdayText(text, day),
                  meaning: meaning,
                  part: part ?? 0,
                  colour: part == null
                      ? palette.empty
                      : weekday == weakest
                      ? RoutineColour.gold.fill
                      : palette.primary,
                  onTap: () => showNotice(context, meaning),
                );
              }(),
          ],
        ),
      SectionTitle(found.isEarly ? text.moreToSeeSoon : text.whatWeNoticed),
      if (found.isEarly)
        Text(text.moreToSeeSoonWhy, style: quiet)
      else if (found.noticed.isEmpty)
        Text(text.nothingStandsOut, style: quiet)
      else
        RowGroup([
          for (final insight in found.noticed)
            _insight(text, insight, found.routines[insight.routineId]!),
        ]),
      if (part != null)
        Text(
          text.basedOnlyOnYourRecords(
            dateText(text, found.now.from, withYear: _days > 90),
            dateText(text, found.now.to, withYear: _days > 90),
          ),
          style: quiet,
        ),
    ];
  }

  static String _change(double now, double before) {
    final points = (now * 100).round() - (before * 100).round();
    // The marks keep the sign first in Urdu.
    return switch (points) {
      > 0 => '\u2066+$points%\u2069',
      < 0 => '\u2066\u2212${-points}%\u2069',
      _ => '0%',
    };
  }

  RowEntry _insight(AppText text, Insight insight, RoutineDays routine) {
    final (icon, title, detail) = switch (insight) {
      MissedOn(:final pattern) => (
        routine.prayer == null ? AppIcon.calendar : AppIcon.moon,
        text.slipsMostlyOn(
          routine.title,
          fullWeekdayText(text, Day(2027, 1, 3 + pattern.weekday)),
        ),
        text.missesOnThatDay(pattern.misses, pattern.allMisses),
      ),
      BetterEarly(:final minutes, :final early, :final late) => (
        AppIcon.clock,
        text.isBetterBefore(routine.title, _clock(minutes)),
        text.earlyAndLate(early.done, early.total, late.done, late.total),
      ),
      Improving(:final before, :final now, inAmounts: true) => (
        AppIcon.chart,
        text.isImproving(routine.title),
        text.fromToADay(
          numberText(text, before.roundToDouble()),
          _amount(text, routine, now.roundToDouble()),
        ),
      ),
      Improving(:final before, :final now) => (
        AppIcon.chart,
        text.isImproving(routine.title),
        text.fromToOfDays(percentText(before), percentText(now)),
      ),
    };
    return RowEntry(
      icon: icon,
      title: title,
      detail: detail,
      onTap: () => context.push('/today/routine?id=${routine.id}'),
    );
  }

  static String _amount(AppText text, RoutineDays routine, double amount) =>
      switch ((routine.judge.schedule.kind, routine.unit)) {
        (TrackingKind.timer, _) => minutesText(text, amount.round()),
        (_, null || '') => numberText(text, amount),
        (_, final unit?) => text.amountWithUnit(
          numberText(text, amount),
          unitName(text, unit),
        ),
      };

  String _clock(int minutes) => clockText(
    MaterialLocalizations.of(context),
    minutes,
    use24Hours: MediaQuery.alwaysUse24HourFormatOf(context),
  );
}

/// Where a longer look continues.
class _Links extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final goals = [
      for (final goal
          in ref.watch(goalsProvider).value ?? const <GoalOfRoutine>[])
        if (goal.progress.state == GoalState.open && !goal.routine.isArchived)
          goal,
    ].length;
    // Reading what comes next also finds the new ones.
    ref.watch(nextMilestonesProvider);
    final reached =
        ref.watch(milestonesProvider).value ?? const <ReachedMilestone>[];
    final fresh = reached.where((m) => m.isNew).length;
    final week = ref
        .watch(todayProvider)
        .weekStart(ref.watch(firstWeekdayProvider))
        .addDays(-7);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Sizes.gap,
      children: [
        RowGroup([
          RowEntry(
            icon: AppIcon.goal,
            title: text.goals,
            detail: text.countActive(goals),
            onTap: () => context.push('/calendar/goals'),
          ),
          RowEntry(
            icon: AppIcon.star,
            title: text.milestones,
            detail: fresh == 0
                ? text.countReached(reached.length)
                : text.countReachedNew(reached.length, fresh),
            onTap: () => context.push('/calendar/milestones'),
          ),
          RowEntry(
            icon: AppIcon.calendar,
            title: text.weekRecap,
            detail: daysText(text, week, week.addDays(6)),
            onTap: () => context.push('/calendar/recap'),
          ),
        ]),
        SectionTitle(text.compareTwoMonths),
        const _TwoMonths(),
      ],
    );
  }
}

/// Any two months side by side (H9).
class _TwoMonths extends ConsumerStatefulWidget {
  const _TwoMonths();

  @override
  ConsumerState<_TwoMonths> createState() => _TwoMonthsState();
}

class _TwoMonthsState extends ConsumerState<_TwoMonths> {
  /// How many months ago each one was.
  final _ago = [0, 1];

  static Day _monthsAgo(Day today, int count) {
    final first = DateTime.utc(today.year, today.month - count);
    return Day(first.year, first.month, 1);
  }

  Future<void> _choose(Day today, int place) => showAppSheet<void>(
    context,
    title: AppText.of(context).chooseAMonth,
    builder: (sheet) => ChipRow([
      for (var ago = 0; ago < 24; ago++)
        (
          label: monthText(AppText.of(sheet), _monthsAgo(today, ago)),
          selected: ago == _ago[place],
          onTap: () {
            setState(() => _ago[place] = ago);
            Navigator.of(sheet).pop();
          },
        ),
    ]),
  );

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final today = ref.watch(todayProvider);
    return RowGroup([
      for (final (place, ago) in _ago.indexed)
        () {
          final first = _monthsAgo(today, ago);
          final last = first.addDays(
            Day.daysInMonth(first.year, first.month) - 1,
          );
          final range = (from: first, to: last < today ? last : today);
          final routines = ref.watch(routineDaysProvider(range)).value;
          final month = PeriodSummary.of(
            [for (final r in routines ?? const <RoutineDays>[]) r.record],
            from: range.from,
            to: range.to,
          );
          return RowEntry(
            icon: AppIcon.calendar,
            title: monthText(text, first),
            detail: switch (month.all.part) {
              _ when routines == null => null,
              null => text.nothingPlannedThen,
              final part => text.percentAndFullDays(
                percentText(part),
                month.fullDays,
              ),
            },
            onTap: () => unawaited(_choose(today, place)),
          );
        }(),
    ]);
  }
}
