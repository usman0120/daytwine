import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/note_box.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/data/goal_store.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/goal.dart';
import 'package:daytwine/domain/local_time.dart';
import 'package:daytwine/domain/patterns.dart';
import 'package:daytwine/domain/streaks.dart';
import 'package:daytwine/features/history/calendar_view.dart';
import 'package:daytwine/features/history/goal_text.dart';
import 'package:daytwine/features/history/goals_screen.dart';
import 'package:daytwine/features/history/month_grid.dart';
import 'package:daytwine/features/history/pause_sheet.dart';
import 'package:daytwine/features/history/week_grid.dart';
import 'package:daytwine/features/history/year_grid.dart';
import 'package:daytwine/features/today/log_sheet.dart';
import 'package:daytwine/features/today/today_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// One routine with all of its days.
// The type of a family is long and says nothing new.
// ignore: specify_nonobvious_property_types
final wholeRoutineProvider = StreamProvider.autoDispose
    .family<RoutineDays?, String>(
      (ref, id) => watchWholeRoutine(
        ref.watch(databaseProvider),
        id,
        today: ref.watch(todayProvider),
      ),
    );

/// History, streak, goal and pause of one routine (`routine`, H3, H4).
class RoutineScreen extends ConsumerStatefulWidget {
  const RoutineScreen(this.id, {super.key});

  final String id;

  @override
  ConsumerState<RoutineScreen> createState() => _RoutineScreenState();
}

class _RoutineScreenState extends ConsumerState<RoutineScreen> {
  CalendarView _view = CalendarView.month;
  Day? _picked;

  Future<void> _tap(RoutineDays routine, Day day) async {
    final rows = rowsOn(day, [routine]);
    if (rows.isEmpty || day > ref.read(todayProvider)) return;
    await showLogSheet(context, rows.first);
  }

  Future<void> _archive() async {
    final text = AppText.of(context);
    final back = await ref
        .read(routineStoreProvider)
        .archive(widget.id, today: ref.read(todayProvider));
    if (!mounted) return;
    showNotice(
      context,
      text.archivedYourHistoryIsKept,
      action: (label: text.undo, onTap: () => unawaited(back())),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final routine = ref.watch(wholeRoutineProvider(widget.id)).value;
    if (routine == null) {
      return const AppPage(title: '', child: SizedBox.shrink());
    }
    final today = ref.watch(todayProvider);
    final judge = routine.judge;
    final start = judge.schedule.versions.first.from;
    final pattern = MissedPattern.find(
      start: start,
      today: today,
      resultOn: judge.resultOn,
    );
    return AppPage(
      title: routine.title,
      actions: [
        if (!routine.isArchived)
          (
            icon: AppIcon.edit,
            label: text.edit,
            onTap: () => context.push('/today/edit?id=${routine.id}'),
          ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          _Stats(
            Streaks.of(
              schedule: judge.schedule,
              resultOn: judge.resultOn,
              today: today,
              firstWeekday: ref.watch(firstWeekdayProvider),
            ),
          ),
          SegmentRow<CalendarView>(
            choices: [
              (CalendarView.week, text.week),
              (CalendarView.month, text.month),
              (CalendarView.year, text.year),
            ],
            selected: _view,
            onSelect: (view) => setState(() => _view = view),
          ),
          ..._history(routine, today, start),
          if (pattern != null)
            NoteBox(
              icon: AppIcon.chart,
              text: text.missedMostlyOn(
                pattern.misses,
                pattern.allMisses,
                // 4 January 2027 was a Monday.
                fullWeekdayText(text, Day(2027, 1, 3 + pattern.weekday)),
              ),
            ),
          _rows(routine, today),
        ],
      ),
    );
  }

  List<Widget> _history(RoutineDays routine, Day today, Day start) {
    final text = AppText.of(context);
    final firstWeekday = ref.watch(firstWeekdayProvider);
    final day = _picked ?? today;
    final range = rangeOf(_view, day, firstWeekday);
    void go(int count) => setState(() => _picked = movedBy(_view, day, count));
    return [
      PeriodRow(
        label: switch (_view) {
          CalendarView.year => '${day.year}',
          CalendarView.month => monthText(text, day),
          _ => text.twoDays(
            dateText(text, range.from, withYear: false),
            dateText(text, range.to, withYear: false),
          ),
        },
        onEarlier: range.from > start ? () => go(-1) : null,
        onLater: range.to < today ? () => go(1) : null,
      ),
      switch (_view) {
        CalendarView.week => WeekGrid(
          from: range.from,
          routines: [routine],
          squareOf: (routine, day) => squareOf(routine, day, today),
          onTap: _tap,
        ),
        CalendarView.year => YearGrid(
          key: ValueKey(range.from),
          months: [
            for (var month = 1; month <= 12; month++)
              YearMonth.of(Day(day.year, month, 1), [routine], today),
          ],
          onTap: (first) => setState(() {
            _view = CalendarView.month;
            _picked = first;
          }),
        ),
        _ => MonthGrid(
          key: ValueKey(range.from),
          days: [
            for (var d = range.from; d <= range.to; d = d.addDays(1))
              MonthDay.of(d, [routine], today).alone(),
          ],
          firstWeekday: firstWeekday,
          onTap: (day) => _tap(routine, day),
        ),
      },
    ];
  }

  Widget _rows(RoutineDays routine, Day today) {
    final text = AppText.of(context);
    final usual = _usual(routine, today);
    final goal = [
      for (final goal
          in ref.watch(goalsProvider).value ?? const <GoalOfRoutine>[])
        if (goal.routine.id == routine.id &&
            goal.progress.state == GoalState.open)
          goal,
    ].firstOrNull;
    final pause =
        ref.watch(pauseProvider(routine.id)).value ??
        ref.watch(pauseProvider(null)).value;
    return RowGroup([
      if (usual != null)
        RowEntry(
          icon: AppIcon.clock,
          title: text.usualTime,
          detail: usual,
          isInfo: true,
        ),
      if (!routine.isArchived) ...[
        RowEntry(
          icon: AppIcon.goal,
          title: text.goal,
          detail: goal == null
              ? text.setSomethingToReach
              : GoalText(text, goal).soFar,
          onTap: () => context.push('/calendar/goals'),
        ),
        RowEntry(
          icon: AppIcon.pause,
          title: text.pause,
          detail: pause == null
              ? text.travelIllnessOrABreak
              : pauseText(text, pause),
          onTap: () => showPauseSheet(context, routineId: routine.id),
        ),
        RowEntry(
          icon: AppIcon.people,
          title: text.shareWithSomeone,
          detail: text.theySeeOnlyThisRoutine,
        ),
        RowEntry(
          icon: AppIcon.archive,
          title: text.archive,
          detail: text.keepsAllHistory,
          onTap: _archive,
        ),
      ],
    ]);
  }

  /// Between which times it was mostly done in the last 30 days.
  String? _usual(RoutineDays routine, Day today) {
    final zone = ref.watch(phoneZoneProvider);
    final usual = usualTime([
      for (var i = 0; i < 30; i++)
        for (final slot in routine.judge.resultOn(today.addDays(-i)).slots)
          if (slot.status == DayStatus.done && !slot.addedLater)
            if (slot.doneAt case final at?)
              if (dayAt(at, zone, dayEndsAt: ref.watch(dayEndsAtProvider)) ==
                  today.addDays(-i))
                minutesInto(today.addDays(-i), at, zone),
    ]);
    if (usual == null) return null;
    String clock(int minutes) => clockText(
      MaterialLocalizations.of(context),
      minutes,
      use24Hours: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    final (from, to) = (clock(usual.from), clock(usual.to));
    return from == to ? from : AppText.of(context).betweenTimes(from, to);
  }
}

/// Three numbers side by side.
class _Stats extends StatelessWidget {
  const _Stats(this.streaks);

  final Streaks streaks;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final palette = context.palette;
    final sizes = context.sizes;
    final byWeek = streaks.unit == StreakUnit.weeks;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            for (final (i, (value, label)) in [
              (
                streaks.doneRecently,
                byWeek
                    ? text.statOfWeeks(streaks.dueRecently)
                    : text.statOfDays(streaks.dueRecently),
              ),
              (streaks.current, byWeek ? text.weekStreak : text.dayStreak),
              (streaks.best, text.bestStreak),
            ].indexed) ...[
              if (i > 0) VerticalDivider(width: 1, color: palette.empty),
              Expanded(
                child: MergeSemantics(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          numberText(text, value.toDouble()),
                          style: sizes.sheetTitle.copyWith(color: palette.text),
                        ),
                        Text(
                          label,
                          style: sizes.detail.copyWith(
                            fontSize: 13,
                            color: palette.quiet,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
