import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/note_box.dart';
import 'package:daytwine/app/widgets/progress_card.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/data/people_store.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/patterns.dart';
import 'package:daytwine/domain/together.dart';
import 'package:daytwine/features/history/calendar_view.dart';
import 'package:daytwine/features/history/day_times.dart';
import 'package:daytwine/features/history/week_grid.dart';
import 'package:daytwine/features/people/kind_sheet.dart';
import 'package:daytwine/features/people/people_providers.dart';
import 'package:daytwine/features/people/widgets.dart';
import 'package:daytwine/features/today/row_text.dart';
import 'package:daytwine/features/today/today_providers.dart';
import 'package:daytwine/features/today/today_view.dart';
import 'package:daytwine/features/updates/day_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

enum _View { today, week, updates }

/// Someone the person helps: their day, their week and their updates
/// (`person`, S5, S8, S12).
class PersonScreen extends ConsumerStatefulWidget {
  const PersonScreen(this.id, {super.key});

  final String id;

  @override
  ConsumerState<PersonScreen> createState() => _PersonScreenState();
}

class _PersonScreenState extends ConsumerState<PersonScreen> {
  _View _view = _View.today;
  Day? _week;
  StreamSubscription<void>? _live;

  @override
  void initState() {
    super.initState();
    unawaited(_follow());
  }

  /// What they do now arrives while the page is open. It costs one read, and
  /// one more for each change.
  Future<void> _follow() async {
    final account = await ref.read(accountProvider.future);
    if (!mounted || account == null || !account.isSyncOn) return;
    _live = ref
        .read(syncProvider)
        .follow(
          account.uid,
          widget.id,
          ref.read(theirClockProvider(widget.id)).today,
        )
        // Without a connection the page shows what is known.
        .handleError((Object _) {})
        .listen((_) {});
  }

  @override
  void dispose() {
    unawaited(_live?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final plan = ref.watch(planProvider(widget.id));
    if (plan == null) {
      return AppPage(
        title: '',
        child: ref.watch(plansProvider).hasValue
            ? Quiet(text.planIsGone)
            : const SizedBox.shrink(),
      );
    }
    final clock = ref.watch(theirClockProvider(plan.id));
    final arrived = plan.syncedAt;
    return AppPage(
      title: plan.name,
      subtitle: arrived == null
          ? text.nothingArrivedYet
          : text.updatedAgo(
              agoText(text, ref.watch(nowProvider).difference(arrived)),
            ),
      actions: [
        (
          icon: AppIcon.more,
          label: text.planSettings,
          onTap: () => context.push('/people/pmanage?id=${plan.id}'),
        ),
      ],
      banner: _skies(context, plan, clock),
      buttons: [
        FilledWideButton(
          label: text.sendAKindWord,
          onTap: () => unawaited(showKindSheet(context, ref, plan)),
        ),
        OutlineWideButton(
          label: text.suggestARoutine,
          outlined: false,
          onTap: () => context.push('/people/suggest?id=${plan.id}'),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          SegmentRow<_View>(
            choices: [
              (_View.today, text.today),
              (_View.week, text.week),
              (_View.updates, text.updates),
            ],
            selected: _view,
            onSelect: (view) => setState(() => _view = view),
          ),
          if (plan.isPaused)
            NoteBox(
              icon: AppIcon.pause,
              text: text.theyPausedSharing(plan.name),
            ),
          ...switch (_view) {
            _View.today => _today(plan, clock),
            _View.week => _weekPart(plan, clock),
            _View.updates => _updates(plan),
          },
        ],
      ),
    );
  }

  Widget _skies(BuildContext context, Plan plan, TheirClock clock) {
    final text = AppText.of(context);
    String time(int minute) => clockText(
      MaterialLocalizations.of(context),
      minute,
      use24Hours: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    String at(String place, int minute) =>
        place.isEmpty ? time(minute) : text.placeAndTime(place, time(minute));
    return TwoSkies([
      (
        sky: skyAt(clock.minute),
        name: plan.name,
        detail: at(
          plan.zone == null ? '' : placeOfZone(ref, text, plan.zone!),
          clock.minute,
        ),
        part: 3,
      ),
      (
        sky: ref.watch(skyProvider),
        name: text.you2,
        detail: at(myPlace(ref, text), ref.watch(minuteOfDayProvider)),
        part: 2,
      ),
    ]);
  }

  List<RoutineDays>? _routines(String space, Day from, Day to, Day today) => ref
      .watch(
        planRoutinesProvider((space: space, from: from, to: to, today: today)),
      )
      .value;

  List<Widget> _today(Plan plan, TheirClock clock) {
    final text = AppText.of(context);
    final routines = _routines(plan.id, clock.today, clock.today, clock.today);
    if (routines == null) return const [];
    final rows = rowsOn(clock.today, routines);
    final count = countOf(rows);
    final both = ref.watch(togetherProvider(plan.id)).value ?? const [];
    return [
      BigSentence(
        rows.isEmpty
            ? text.nothingPlanned
            : text.ofDone(count.done, count.total),
      ),
      if (rows.isNotEmpty) DayTimes(rows, wordsOf: (row) => _when(row, clock)),
      if (both.isNotEmpty) _both(plan, both.first),
    ];
  }

  /// "8:10 AM, 6:10 AM for you", or how far it is.
  String _when(TodayRow row, TheirClock clock) {
    final text = AppText.of(context);
    final theirs = RowText.of(context, clock.zone);
    if (theirs.doneTime(row) case final at?) {
      final yours = RowText.of(
        context,
        ref.watch(phoneZoneProvider),
      ).clockAt(row.result.doneAt!);
      return at == yours ? at : text.timeForYou(at, yours);
    }
    return switch (row.result.status) {
      DayStatus.open ||
      DayStatus.unknown ||
      DayStatus.partlyDone when row.result.amount == 0 => text.stillOpen,
      _ => theirs.detail(row, isToday: false),
    };
  }

  Widget _both(Plan plan, Together both) {
    final text = AppText.of(context);
    final days = both.days.length;
    return ProgressCard(
      title: text.youBoth(both.title),
      value: text.daysTogether(days),
      part: days / Together.nextGoal(days),
      colour: RoutineColour.rose.fill,
      detail: switch ((both.mineToday, both.theirsToday)) {
        (true, true) => text.bothDoneToday,
        (false, true) => text.yourTurn(plan.name),
        (true, false) => text.theirTurn(plan.name),
        (false, false) => text.noneDoneToday,
      },
    );
  }

  List<Widget> _weekPart(Plan plan, TheirClock clock) {
    final text = AppText.of(context);
    final from = (_week ?? clock.today).weekStart(
      ref.watch(firstWeekdayProvider),
    );
    final to = from.addDays(6);
    final routines = _routines(plan.id, from, to, clock.today);
    if (routines == null) return const [];
    void go(int days) => setState(() => _week = from.addDays(days));
    final start = [
      for (final routine in routines)
        routine.judge.schedule.versions.first.from,
    ].fold<Day?>(null, (a, b) => a == null || b < a ? b : a);
    return [
      PeriodRow(
        label: daysText(text, from, to),
        onEarlier: start != null && from > start ? () => go(-7) : null,
        onLater: to < clock.today ? () => go(7) : null,
      ),
      WeekGrid(
        from: from,
        routines: routines,
        squareOf: (routine, day) => squareOf(routine, day, clock.today),
      ),
      const SquareLegend(),
      ?_pattern(plan, clock),
    ];
  }

  /// "Walk slips mostly on Sunday", from what they shared.
  Widget? _pattern(Plan plan, TheirClock clock) {
    final text = AppText.of(context);
    final routines = _routines(
      plan.id,
      clock.today.addDays(-MissedPattern.lookBack),
      clock.today,
      clock.today,
    );
    for (final routine in routines ?? const <RoutineDays>[]) {
      final pattern = MissedPattern.find(
        start: routine.judge.schedule.versions.first.from,
        today: clock.today,
        resultOn: routine.judge.resultOn,
      );
      if (pattern == null || routine.isArchived) continue;
      return NoteBox(
        icon: AppIcon.chart,
        text: text.slipsMostlyOn(
          routine.title,
          // 4 January 2027 was a Monday.
          fullWeekdayText(text, Day(2027, 1, 3 + pattern.weekday)),
        ),
      );
    }
    return null;
  }

  List<Widget> _updates(Plan plan) {
    final text = AppText.of(context);
    final last = (ref.watch(updatesProvider).value ?? const [])
        .where((u) => u.space == plan.id)
        .firstOrNull;
    return [
      if (last == null)
        Quiet(text.noUpdatesYet)
      else
        UpdateCard(
          [last],
          onTap: () =>
              context.push('/updates/card?space=${plan.id}&day=${last.day}'),
        ),
      OutlineWideButton(
        label: text.seeAllUpdates,
        onTap: () => context.push('/updates/cards'),
      ),
    ];
  }
}
