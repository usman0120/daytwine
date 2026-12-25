import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/note_box.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/data/inbox_store.dart';
import 'package:daytwine/data/people_store.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/data/timer_store.dart';
import 'package:daytwine/data/update_store.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/focus_timer.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/features/people/people_providers.dart';
import 'package:daytwine/features/reminders/allow_reminders.dart';
import 'package:daytwine/features/routine/draft_words.dart';
import 'package:daytwine/features/today/log_sheet.dart';
import 'package:daytwine/features/today/news.dart';
import 'package:daytwine/features/today/row_text.dart';
import 'package:daytwine/features/today/today_actions.dart';
import 'package:daytwine/features/today/today_providers.dart';
import 'package:daytwine/features/today/today_view.dart';
import 'package:daytwine/features/today/widgets/day_bar.dart';
import 'package:daytwine/features/today/widgets/day_line.dart';
import 'package:daytwine/features/today/widgets/day_strip.dart';
import 'package:daytwine/features/today/widgets/routine_row.dart';
import 'package:daytwine/features/today/widgets/sky_header.dart';
import 'package:daytwine/features/updates/my_update_screens.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// The past day being looked at. Null is today.
class _PastDay extends Notifier<Day?> {
  @override
  Day? build() {
    // A new day starts on today again.
    ref.watch(todayProvider);
    return null;
  }

  // The screen only ever sets it, so a getter would say nothing new.
  // ignore: use_setters_to_change_properties
  void look(Day? day) => state = day;
}

/// Whether all of today is done, or null while nothing is known.
// The generated type is long and says nothing new.
// ignore: specify_nonobvious_property_types
final _allDoneProvider = Provider.autoDispose<bool?>((ref) {
  final routines = ref.watch(todayRoutinesProvider).value;
  if (routines == null) return null;
  final count = countOf(rowsOn(ref.watch(todayProvider), routines));
  return count.total > 0 && count.done == count.total;
});

/// The day whose end was already told, so it is told once.
class _Told {
  Day? day;
}

final _toldProvider = Provider<_Told>((ref) => _Told());

final _pastDayProvider = NotifierProvider<_PastDay, Day?>(_PastDay.new);

/// Today (`today`): the sky, seven days, the day bar and the day line.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final today = ref.watch(todayProvider);
    final day = ref.watch(_pastDayProvider) ?? today;
    final routines = ref.watch(todayRoutinesProvider).value;
    final rows = rowsOn(day, routines ?? const []);
    final count = countOf(rows);
    final sky = ref.watch(skyProvider);
    ref.listen(_allDoneProvider, (before, now) {
      // Only the last log of the day, not opening the app.
      final told = ref.read(_toldProvider);
      if (before != false || now != true || told.day == today) return;
      told.day = today;
      showNotice(
        context,
        text.everythingIsDoneLovely,
        action: (
          label: text.finishMyDay,
          onTap: () => context.push('/updates/review'),
        ),
      );
    });
    final hijri = watchHijri(ref, day);
    final night = day == today
        ? lastNightsIsha(today, routines ?? const [])
        : null;
    return Stack(
      children: [
        ListView(
          padding: EdgeInsets.zero,
          children: [
            SkyHeader(
              sky: sky,
              news: [
                for (final entry
                    in ref.watch(newsProvider) ?? const <InboxEntry>[])
                  if (entry.isNew) entry,
              ].length,
              onNotifications: () => context.push('/today/inbox'),
              date: hijri == null
                  ? longDateText(text, day)
                  : text.twoDetails(
                      longDateText(text, day),
                      hijriText(text, hijri),
                    ),
              sentence: switch (count) {
                // Nothing is known for a moment while the phone reads.
                _ when routines == null => '',
                _ when routines.every((r) => r.isArchived) => text.aFreshStart,
                (:final done, :final total)
                    when day == today && done > 0 && done == total =>
                  text.allDoneToday,
                (done: _, total: 0) => text.nothingPlanned,
                (:final done, :final total) => text.ofDone(done, total),
              },
            ),
            const SizedBox(height: Sizes.gap),
            _Strip(routines: routines ?? const [], today: today, selected: day),
            const SizedBox(height: Sizes.gap),
            const _RemindersOff(),
            if (day == today) const _RamadanNear(),
            if (day == today) const _FromPeople(),
            if (night != null) _LastNight(night),
            if (routines != null &&
                rows.isEmpty &&
                routines.every((r) => r.isArchived))
              const _Empty()
            else if (rows.isNotEmpty)
              _DayBody(rows: rows, count: count, isToday: day == today),
            const SizedBox(height: Sizes.listEnd),
          ],
        ),
        Align(
          alignment: Alignment.topCenter,
          child: SkyStatusBar(sky: sky),
        ),
      ],
    );
  }
}

/// Reminders were asked for, but the phone holds them back (R13).
class _RemindersOff extends ConsumerWidget {
  const _RemindersOff();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wanted = ref.watch(remindersWantedProvider).value ?? false;
    if (!wanted) return const SizedBox.shrink();
    final checks = ref.watch(reminderChecksProvider).value;
    if (checks == null || checks.allowed) return const SizedBox.shrink();
    return _TapNote(
      icon: AppIcon.bell,
      text: AppText.of(context).remindersAreOffInYourPhone,
      onTap: () => context.push('/settings/remcheck'),
    );
  }
}

/// Asks whether Ramadan began, some days around the expected one (P5).
class _RamadanNear extends ConsumerWidget {
  const _RamadanNear();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final settings = ref.watch(prayerSettingsProvider);
    if (!(ref.watch(prayerPackProvider).value ?? false) ||
        !settings.asksForRamadan(today)) {
      return const SizedBox.shrink();
    }
    final text = AppText.of(context);
    return _TapNote(
      icon: AppIcon.moon,
      text: text.ramadanExpectedNote(
        dateText(text, settings.expectedRamadan(today)!, withYear: false),
      ),
      onTap: () => context.push('/calendar/ramadan'),
    );
  }
}

/// Updates that were not answered yet, and the own one before it goes.
class _FromPeople extends ConsumerWidget {
  const _FromPeople();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final today = ref.watch(todayProvider);
    final plans = ref.watch(plansProvider).value ?? const <Plan>[];
    if (plans.isEmpty) return const SizedBox.shrink();
    final updates = ref.watch(updatesProvider).value ?? const <DailyUpdate>[];
    final me = ref.watch(accountProvider).value?.uid;
    final choices = ref.watch(updateChoicesProvider).value;
    final minute = ref.watch(minuteOfDayProvider);
    final bedtime = ref.watch(currentSettingsProvider).bedtime;
    final to = [
      for (final plan in canReceive(plans))
        if (choices?.to.contains(plan.id) ?? false) helpersOf(text, plan),
    ];
    final goesSoon =
        choices != null &&
        choices.isAuto &&
        choices.showFirst &&
        to.isNotEmpty &&
        minute >= choices.remindsAt(bedtime) &&
        minute < choices.sendsAt(bedtime) &&
        !updates.any((u) => u.isMine && u.day == today);
    final rows = [
      if (goesSoon)
        RowEntry(
          icon: AppIcon.send,
          title: text.updateGoesAt(
            to.join(text.listComma),
            DraftWords.of(context).clock(choices.sendsAt(bedtime)),
          ),
          detail: text.tapToCheckItFirst,
          onTap: () => context.push('/updates/preview'),
        ),
      for (final update in updates)
        // An older one is still in Daily updates.
        if (!update.isMine &&
            today.daysSince(update.day) <= 1 &&
            update.replyOf(me)?.emoji == null)
          RowEntry(
            icon: AppIcon.heart,
            title: text.sentTheirDay(
              plans.where((p) => p.id == update.space).firstOrNull?.name ?? '',
            ),
            detail: update.card.total > 0
                ? text.ofDoneAddAStamp(update.card.done, update.card.total)
                : text.tapToReadAndReply,
            onTap: () => context.push(
              '/updates/card?space=${update.space}&day=${update.day}',
            ),
          ),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Sizes.screenEdge,
        0,
        Sizes.screenEdge,
        Sizes.gap,
      ),
      child: RowGroup(rows),
    );
  }
}

class _TapNote extends StatelessWidget {
  const _TapNote({required this.icon, required this.text, required this.onTap});

  final AppIcon icon;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      Sizes.screenEdge,
      0,
      Sizes.screenEdge,
      Sizes.gap,
    ),
    child: Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: NoteBox(icon: icon, text: text),
      ),
    ),
  );
}

/// Isha of yesterday, which can still be prayed until Fajr. It counts for
/// the day it began on, so it is not in today's numbers.
class _LastNight extends ConsumerWidget {
  const _LastNight(this.row);

  final TodayRow row;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final words = RowText.of(
      context,
      ref.watch(phoneZoneProvider),
      now: ref.watch(nowProvider),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Sizes.screenEdge,
        0,
        Sizes.screenEdge,
        Sizes.gap,
      ),
      child: RowGroup([
        RowEntry.check(
          dot: colourOf(row.routine).fill,
          title: words.title(row),
          detail: text.twoDetails(
            text.lastNight,
            words.detail(row, isToday: true),
          ),
          isOn: row.isDone,
          onTap: () => showLogSheet(context, row),
        ),
      ]),
    );
  }
}

class _Strip extends ConsumerWidget {
  const _Strip({
    required this.routines,
    required this.today,
    required this.selected,
  });

  final List<RoutineDays> routines;
  final Day today;
  final Day selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final weekday = DateFormat.E(text.localeName);
    return DayStrip(
      days: [
        for (var ago = daysShown - 1; ago >= 0; ago--)
          () {
            final day = today.addDays(-ago);
            final (:done, :total) = countOf(rowsOn(day, routines));
            return (
              weekday: weekday.format(
                DateTime.utc(day.year, day.month, day.day),
              ),
              number: '${day.day}',
              fill: total == 0 ? 0.0 : done / total,
              selected: day == selected,
              label: total == 0
                  ? longDateText(text, day)
                  : text.twoDetails(
                      longDateText(text, day),
                      text.ofDone(done, total),
                    ),
              onTap: () => ref
                  .read(_pastDayProvider.notifier)
                  .look(day == today ? null : day),
            );
          }(),
      ],
    );
  }
}

class _DayBody extends ConsumerWidget {
  const _DayBody({
    required this.rows,
    required this.count,
    required this.isToday,
  });

  final List<TodayRow> rows;
  final DayCount count;
  final bool isToday;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final actions = ref.watch(todayActionsProvider);
    final words = RowText.of(
      context,
      ref.watch(phoneZoneProvider),
      dayEndsAt: ref.watch(dayEndsAtProvider),
      now: ref.watch(nowProvider),
    );
    final timers = ref.watch(timersProvider).value ?? const {};
    final isSent =
        isToday &&
        (ref.watch(updatesProvider).value ?? const []).any(
          (u) => u.isMine && u.day == rows.first.key.day,
        );
    const edge = EdgeInsets.symmetric(horizontal: Sizes.screenEdge);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Sizes.gap,
      children: [
        Padding(
          padding: edge,
          child: DayBar(
            label: text.ofDone(count.done, count.total),
            parts: [
              for (final row in rows)
                if (!row.result.status.isNeutral)
                  (colour: colourOf(row.routine), fill: row.fill),
            ],
          ),
        ),
        if (!isToday)
          Padding(
            padding: edge,
            child: NoteBox(
              icon: AppIcon.edit,
              text: text.youAreLookingAtAPastDay,
            ),
          ),
        DayLine(
          rows: [
            for (final row in rows)
              RoutineRow(
                key: ValueKey(row.key),
                title: words.title(row),
                detail: words.detail(
                  row,
                  isToday: isToday,
                  timer: isToday ? timers[_timerOf(row)] : null,
                ),
                colour: colourOf(row.routine),
                mark: switch (row.result.status) {
                  DayStatus.done => RowMark.done,
                  DayStatus.excused ||
                  DayStatus.skipped ||
                  DayStatus.paused => RowMark.excused,
                  _ => RowMark.open,
                },
                // A rating needs an answer, so its circle asks for one.
                onToggle: row.kind == TrackingKind.rating
                    ? () => showLogSheet(context, row)
                    : () => actions.tapCircle(row),
                toggleMeaning: row.kind == TrackingKind.rating
                    ? text.answerNamed(row.routine.title)
                    : null,
                onOpen: () => showLogSheet(context, row),
                actionLabel: switch (row.kind) {
                  _ when !isToday || row.isDone => null,
                  TrackingKind.count => words.quickLabel(row),
                  TrackingKind.timer || TrackingKind.steps =>
                    _hasBegun(row, timers) ? text.continueLabel : text.start,
                  _ => null,
                },
                actionMeaning: switch (row.kind) {
                  TrackingKind.count => text.addAmountTo(
                    words.number(row.routine.quickAmount),
                    row.routine.title,
                  ),
                  _ when _hasBegun(row, timers) => text.continueNamed(
                    row.routine.title,
                  ),
                  _ => text.startNamed(row.routine.title),
                },
                onAction: () => switch (row.kind) {
                  TrackingKind.count => unawaited(actions.addQuick(row)),
                  _ => unawaited(
                    context.push(
                      Uri(
                        path: '/today/${row.kind.name}',
                        queryParameters: {
                          'id': row.key.routineId,
                          'slot': '${row.key.slot}',
                        },
                      ).toString(),
                    ),
                  ),
                },
              ),
          ],
        ),
        Padding(
          padding: edge,
          child: isToday
              ? OutlineWideButton(
                  label: isSent ? text.seeTheUpdateYouSent : text.finishMyDay,
                  onTap: () => context.push(
                    isSent
                        ? '/updates/cardmine?day=${rows.first.key.day}'
                        : '/updates/review',
                  ),
                )
              : OutlineWideButton(
                  label: text.backToToday,
                  onTap: () => ref.read(_pastDayProvider.notifier).look(null),
                ),
        ),
      ],
    );
  }

  static TimerKey _timerOf(TodayRow row) =>
      (routineId: row.key.routineId, slot: row.key.slot);

  static bool _hasBegun(TodayRow row, Map<TimerKey, FocusTimer> timers) =>
      row.result.amount > 0 || timers.containsKey(_timerOf(row));
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Sizes.screenEdge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          Text(
            text.addYourFirstRoutine,
            style: context.sizes.bigSentence.copyWith(
              color: context.palette.text,
            ),
          ),
          Text(
            text.tapThePlusButton,
            style: context.sizes.body.copyWith(color: context.palette.quiet),
          ),
          OutlineWideButton(
            label: text.browseReadyRoutines,
            onTap: () => context.push('/today/templates'),
          ),
        ],
      ),
    );
  }
}
