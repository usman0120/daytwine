import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_tabs.dart';
import 'package:daytwine/app/widgets/note_box.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/domain/sky.dart';
import 'package:daytwine/features/routine/quick_add_sheet.dart';
import 'package:daytwine/features/today/row_text.dart';
import 'package:daytwine/features/today/today_actions.dart';
import 'package:daytwine/features/today/today_view.dart';
import 'package:daytwine/features/today/widgets/day_bar.dart';
import 'package:daytwine/features/today/widgets/day_line.dart';
import 'package:daytwine/features/today/widgets/day_strip.dart';
import 'package:daytwine/features/today/widgets/routine_row.dart';
import 'package:daytwine/features/today/widgets/sky_header.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

const _daysShown = 7;

final _routinesProvider = StreamProvider<List<RoutineDays>>((ref) {
  final today = ref.watch(todayProvider);
  return watchRoutineDays(
    ref.watch(databaseProvider),
    from: today.addDays(1 - _daysShown),
    today: today,
  );
});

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

final _pastDayProvider = NotifierProvider<_PastDay, Day?>(_PastDay.new);

/// Today (`today`): the sky, seven days, the day bar and the day line.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final today = ref.watch(todayProvider);
    final day = ref.watch(_pastDayProvider) ?? today;
    final routines = ref.watch(_routinesProvider).value;
    final rows = rowsOn(day, routines ?? const []);
    final count = countOf(rows);
    final sky = Sky.at(ref.watch(minuteOfDayProvider));
    return AppTabs(
      current: AppTab.today,
      onAdd: () => showQuickAdd(context),
      child: Stack(
        children: [
          ListView(
            padding: EdgeInsets.zero,
            children: [
              SkyHeader(
                sky: sky,
                date: _longDate(text, day),
                sentence: switch (count) {
                  // Nothing is known for a moment while the phone reads.
                  _ when routines == null => '',
                  _ when routines.isEmpty => text.aFreshStart,
                  (:final done, :final total)
                      when day == today && done > 0 && done == total =>
                    text.allDoneToday,
                  (done: _, total: 0) => text.nothingPlanned,
                  (:final done, :final total) => text.ofDone(done, total),
                },
              ),
              const SizedBox(height: Sizes.gap),
              _Strip(
                routines: routines ?? const [],
                today: today,
                selected: day,
              ),
              const SizedBox(height: Sizes.gap),
              if (routines != null && routines.isEmpty)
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
      ),
    );
  }
}

String _longDate(AppText text, Day day) => DateFormat(
  'EEEE d MMMM',
  text.localeName,
).format(DateTime.utc(day.year, day.month, day.day));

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
        for (var ago = _daysShown - 1; ago >= 0; ago--)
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
                  ? _longDate(text, day)
                  : text.twoDetails(
                      _longDate(text, day),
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
    final words = RowText(
      text,
      MaterialLocalizations.of(context),
      zone: ref.watch(phoneZoneProvider),
      use24Hours: MediaQuery.alwaysUse24HourFormatOf(context),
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
                  (colour: _colourOf(row), fill: row.fill),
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
                title: row.routine.title,
                detail: words.detail(row, isToday: isToday),
                colour: _colourOf(row),
                mark: switch (row.result.status) {
                  DayStatus.done => RowMark.done,
                  DayStatus.excused ||
                  DayStatus.skipped ||
                  DayStatus.paused => RowMark.excused,
                  _ => RowMark.open,
                },
                onToggle: actions.canTapCircle(row)
                    ? () => actions.tapCircle(row)
                    : null,
                onOpen: () =>
                    context.push('/today/edit?id=${row.key.routineId}'),
                actionLabel: switch (row.kind) {
                  _ when !isToday || row.isDone => null,
                  TrackingKind.count => words.quickLabel(row),
                  TrackingKind.timer || TrackingKind.steps => text.start,
                  _ => null,
                },
                actionMeaning: row.kind == TrackingKind.count
                    ? text.addAmountTo(
                        words.number(row.routine.quickAmount),
                        row.routine.title,
                      )
                    : null,
                // The timer and the steps screen come later.
                onAction: row.kind == TrackingKind.count
                    ? () => actions.addQuick(row)
                    : null,
              ),
          ],
        ),
        Padding(
          padding: edge,
          child: isToday
              ? OutlineWideButton(label: text.finishMyDay)
              : OutlineWideButton(
                  label: text.backToToday,
                  onTap: () => ref.read(_pastDayProvider.notifier).look(null),
                ),
        ),
      ],
    );
  }

  /// An unknown colour can only come from a newer version of the app.
  static RoutineColour _colourOf(TodayRow row) =>
      RoutineColour.values.asNameMap()[row.routine.colour] ??
      RoutineColour.indigo;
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
          OutlineWideButton(label: text.browseReadyRoutines),
        ],
      ),
    );
  }
}
