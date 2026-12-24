import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/app_sheet.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/features/history/calendar_view.dart';
import 'package:daytwine/features/history/day_times.dart';
import 'package:daytwine/features/history/month_grid.dart';
import 'package:daytwine/features/history/pause_sheet.dart';
import 'package:daytwine/features/history/week_grid.dart';
import 'package:daytwine/features/history/year_grid.dart';
import 'package:daytwine/features/today/log_sheet.dart';
import 'package:daytwine/features/today/today_actions.dart';
import 'package:daytwine/features/today/today_providers.dart';
import 'package:daytwine/features/today/today_view.dart';
import 'package:daytwine/features/today/widgets/day_bar.dart';
import 'package:daytwine/features/today/widgets/day_strip.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The past in colour, by day, week, month and year (H1, H2, H8, J2).
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({this.day, super.key});

  /// A day that another page asked to see.
  final Day? day;

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  late CalendarView _view = widget.day == null
      ? CalendarView.month
      : CalendarView.day;

  /// Null follows today.
  late Day? _picked = widget.day;

  /// The routine the month shows alone. Null shows all.
  String? _only;

  /// Shown until the next days are read, so nothing jumps.
  List<RoutineDays> _last = const [];

  @override
  void didUpdateWidget(CalendarScreen old) {
    super.didUpdateWidget(old);
    if (widget.day case final day? when day != old.day) {
      _view = CalendarView.day;
      _picked = day;
    }
  }

  void _show(CalendarView view, Day day) => setState(() {
    _view = view;
    _picked = day == ref.read(todayProvider) ? null : day;
  });

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final today = ref.watch(todayProvider);
    final firstWeekday = ref.watch(firstWeekdayProvider);
    final day = _picked ?? today;
    final range = rangeOf(_view, day, firstWeekday);
    final routines = _last =
        ref.watch(routineDaysProvider(range)).value ?? _last;

    // Nothing was planned before the first routine began.
    final starts = [
      for (final routine in routines)
        routine.judge.schedule.versions.first.from,
    ];
    final start = starts.fold(today, (a, b) => b < a ? b : a);
    final canGoBack = range.from > start;
    final canGoOn = range.to < today.addDays(366);
    // The month shows its first and last Hijri month, a day only its own.
    final hijri = watchHijri(
      ref,
      _view == CalendarView.month ? range.from : day,
    );
    void go(int count) => _show(_view, movedBy(_view, day, count));

    return GestureDetector(
      // A swipe turns the page, as in a paper calendar.
      onHorizontalDragEnd: (drag) {
        final speed = drag.primaryVelocity ?? 0;
        if (speed.abs() < 300) return;
        final isForward =
            (speed < 0) == (Directionality.of(context) == TextDirection.ltr);
        if (isForward ? canGoOn : canGoBack) go(isForward ? 1 : -1);
      },
      child: TabPage(
        title: text.calendar,
        subtitle: _view == CalendarView.year
            ? '${day.year}'
            : hijri == null
            ? monthText(text, day)
            : text.twoDetails(
                monthText(text, day),
                _view == CalendarView.month
                    ? hijriMonths(text, hijri, watchHijri(ref, range.to))
                    : hijriText(text, hijri),
              ),
        actions: [
          (
            icon: AppIcon.back,
            label: text.earlierPeriod,
            onTap: canGoBack ? () => go(-1) : null,
          ),
          (
            icon: AppIcon.forward,
            label: text.laterPeriod,
            onTap: canGoOn ? () => go(1) : null,
          ),
          (
            icon: AppIcon.chart,
            label: text.insights,
            onTap: () => context.push('/calendar/insights'),
          ),
          (
            icon: AppIcon.more,
            label: text.more,
            onTap: () => _showMore(
              context,
              hasPrayers: ref.read(prayerPackProvider).value ?? false,
            ),
          ),
        ],
        children: [
          SegmentRow<CalendarView>(
            choices: [
              (CalendarView.day, text.day),
              (CalendarView.week, text.week),
              (CalendarView.month, text.month),
              (CalendarView.year, text.year),
            ],
            selected: _view,
            onSelect: (view) => _show(view, day),
          ),
          ...switch (_view) {
            CalendarView.day => _day(routines, day, today, range),
            CalendarView.week => _week(routines, today, range),
            CalendarView.month => _month(routines, day, today, range),
            CalendarView.year => _year(routines, day, today),
          },
        ],
      ),
    );
  }

  List<Widget> _day(
    List<RoutineDays> routines,
    Day day,
    Day today,
    DayRange range,
  ) {
    final text = AppText.of(context);
    final rows = rowsOn(day, routines);
    final count = countOf(rows);
    return [
      DayStrip(
        hasMargin: false,
        days: [
          for (var i = 0; i < 7; i++)
            _stripDay(range.from.addDays(i), day, today, routines),
        ],
      ),
      Semantics(
        header: true,
        child: Text(
          longDateText(text, day),
          style: context.sizes.sheetTitle.copyWith(
            fontSize: 24,
            color: context.palette.text,
          ),
        ),
      ),
      if (rows.isEmpty)
        _Quiet(text.nothingPlanned)
      else ...[
        DayBar(
          label: text.ofDone(count.done, count.total),
          parts: [
            for (final row in rows)
              (colour: colourOf(row.routine), fill: day > today ? 0 : row.fill),
          ],
        ),
        DayTimes(rows),
      ],
    ];
  }

  StripDay _stripDay(
    Day day,
    Day selected,
    Day today,
    List<RoutineDays> routines,
  ) {
    final text = AppText.of(context);
    final count = countOf(rowsOn(day, routines));
    final isFuture = day > today;
    final date = longDateText(text, day);
    return (
      weekday: weekdayText(text, day),
      number: '${day.day}',
      fill: count.total == 0 || isFuture ? 0 : count.done / count.total,
      selected: day == selected,
      label: isFuture
          ? date
          : text.twoDetails(date, text.ofDone(count.done, count.total)),
      onTap: () => _show(_view, day),
    );
  }

  List<Widget> _week(List<RoutineDays> routines, Day today, DayRange range) {
    final text = AppText.of(context);
    return [
      _Quiet(text.tapASquareToChangeItDone),
      WeekGrid(
        from: range.from,
        routines: routines,
        squareOf: (routine, day) => squareOf(routine, day, today),
        onTap: _tapSquare,
      ),
      const SquareLegend(),
      OutlineWideButton(
        label: text.fillInSeveralDays,
        onTap: () => context.push('/calendar/fill'),
      ),
    ];
  }

  Future<void> _tapSquare(RoutineDays routine, Day day) async {
    final rows = rowsOn(day, [routine]);
    if (rows.isEmpty) return;
    if (routine.judge.schedule.kind == TrackingKind.rating) {
      await showLogSheet(context, rows.first);
      return;
    }
    await ref.read(todayActionsProvider).tapSquare(rows);
  }

  List<Widget> _month(
    List<RoutineDays> routines,
    Day day,
    Day today,
    DayRange range,
  ) {
    final text = AppText.of(context);
    final shown = [
      for (final routine in routines)
        if (Iterable<int>.generate(range.to.daysSince(range.from) + 1).any(
          (i) =>
              routine.judge.resultOn(range.from.addDays(i)).status !=
              DayStatus.notDue,
        ))
          routine,
    ];
    final only = shown.where((r) => r.id == _only).firstOrNull;
    final chosen = only == null ? shown : [only];
    final days = [
      for (var d = range.from; d <= range.to; d = d.addDays(1))
        MonthDay.of(d, chosen, today),
    ];
    final selected = days[day.day - 1];
    final count = selected.count;
    return [
      if (shown.length > 1)
        ChipRow([
          (
            label: text.all,
            selected: only == null,
            onTap: () => setState(() => _only = null),
          ),
          for (final routine in shown)
            (
              label: routine.title,
              selected: routine.id == only?.id,
              onTap: () => setState(() => _only = routine.id),
            ),
        ]),
      MonthGrid(
        // Another month or filter has other days.
        key: ValueKey(range.from),
        days: days,
        firstWeekday: ref.watch(firstWeekdayProvider),
        selected: day,
        onTap: (picked) => _show(_view, picked),
      ),
      _Quiet(text.aRingMarksADayWhenEverything),
      RowGroup([
        RowEntry(
          title: longDateText(text, day),
          dot: context.palette.primary,
          detail: selected.isFuture
              ? text.stillToCome
              : count.total == 0
              ? text.nothingPlanned
              : text.ofDone(count.done, count.total),
          onTap: () => _show(CalendarView.day, day),
        ),
      ]),
    ];
  }

  List<Widget> _year(List<RoutineDays> routines, Day day, Day today) => [
    _Quiet(AppText.of(context).darkerDaysAreFullerDaysTapA),
    YearGrid(
      key: ValueKey(day.year),
      months: [
        for (var month = 1; month <= 12; month++)
          YearMonth.of(Day(day.year, month, 1), routines, today),
      ],
      onTap: (first) => _show(
        CalendarView.month,
        // The month of today opens on today.
        first.year == today.year && first.month == today.month ? today : first,
      ),
    ),
  ];
}

class _Quiet extends StatelessWidget {
  const _Quiet(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: context.sizes.body.copyWith(color: context.palette.quiet),
  );
}

Future<void> _showMore(BuildContext context, {required bool hasPrayers}) =>
    showAppSheet<void>(
      context,
      title: AppText.of(context).more,
      builder: (sheet) {
        final text = AppText.of(sheet);
        void open(String path) {
          Navigator.of(sheet).pop();
          unawaited(context.push(path));
        }

        return RowGroup([
          RowEntry(
            icon: AppIcon.edit,
            title: text.fillInSeveralDays,
            onTap: () => open('/calendar/fill'),
          ),
          RowEntry(
            icon: AppIcon.goal,
            title: text.goals,
            onTap: () => open('/calendar/goals'),
          ),
          RowEntry(
            icon: AppIcon.star,
            title: text.milestones,
            onTap: () => open('/calendar/milestones'),
          ),
          RowEntry(
            icon: AppIcon.chart,
            title: text.weekRecap,
            onTap: () => open('/calendar/recap'),
          ),
          if (hasPrayers) ...[
            RowEntry(
              icon: AppIcon.moon,
              title: text.makeUpPrayers,
              onTap: () => open('/calendar/makeup'),
            ),
            RowEntry(
              icon: AppIcon.moon,
              title: text.ramadan,
              onTap: () => open('/calendar/ramadan'),
            ),
          ],
          RowEntry(
            icon: AppIcon.pause,
            title: text.pauseForTravelOrIllness,
            onTap: () {
              Navigator.of(sheet).pop();
              unawaited(showPauseSheet(context));
            },
          ),
        ]);
      },
    );
