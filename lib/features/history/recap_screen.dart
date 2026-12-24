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
import 'package:daytwine/app/widgets/picture.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/data/milestone_store.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/data/week_choice.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/insights.dart';
import 'package:daytwine/domain/week_recap.dart';
import 'package:daytwine/features/history/summary.dart';
import 'package:daytwine/features/today/today_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

const _nothing = 'nothing';

// The type of a family is long and says nothing new.
// ignore: specify_nonobvious_property_types
final _choiceProvider = StreamProvider.autoDispose.family<String?, Day>(
  (ref, week) => WeekChoice(ref.watch(databaseProvider)).watch(week),
);

/// Whether the routine worth a look has no reminder yet.
// ignore: specify_nonobvious_property_types
final _needsReminderProvider = FutureProvider.autoDispose.family<bool, String>((
  ref,
  id,
) async {
  final saved = await ref
      .watch(routineStoreProvider)
      .read(id, today: ref.watch(todayProvider));
  return saved.draft.reminder == null;
});

/// The last week, one strength and one thing to look at (`recap`, J4).
class RecapScreen extends ConsumerWidget {
  const RecapScreen({this.from, super.key});

  /// The first day of the week. Null is the last full week.
  final Day? from;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final first =
        from ??
        ref
            .watch(todayProvider)
            .weekStart(ref.watch(firstWeekdayProvider))
            .addDays(-7);
    final routines = ref
        .watch(routineDaysProvider((from: first, to: first.addDays(6))))
        .value;
    final names = {
      for (final routine in routines ?? const <RoutineDays>[])
        routine.id: routine,
    };
    final week = WeekRecap.of([
      for (final routine in names.values) routine.record,
    ], from: first);
    final dates = daysText(text, week.from, week.to);
    final hasDays = week.all.total > 0;
    return AppPage(
      title: text.yourWeek,
      subtitle: dates,
      buttons: [
        FilledWideButton(
          label: text.shareAsAPicture,
          onTap: hasDays
              ? () => unawaited(
                  showAppSheet<void>(
                    context,
                    title: text.shareAsAPicture,
                    builder: (_) => _ShareSheet(week, dates),
                  ),
                )
              : null,
        ),
      ],
      child: routines == null
          ? const SizedBox.shrink()
          : !hasDays
          ? Text(
              text.nothingThatWeek,
              style: context.sizes.body.copyWith(color: context.palette.quiet),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Sizes.gap,
              children: [
                Text(
                  text.ofDone(week.all.done, week.all.total),
                  style: context.sizes.bigSentence.copyWith(
                    color: context.palette.text,
                  ),
                ),
                _WeekBars(
                  week,
                  onTap: (day) => context.go('/calendar?day=$day'),
                ),
                RowGroup([
                  if (week.steady case final steady?)
                    RowEntry(
                      icon: AppIcon.star,
                      title: text.mostSteady,
                      value: _of(text, steady, names),
                      isInfo: true,
                    ),
                  if (week.look case final look?)
                    RowEntry(
                      icon: AppIcon.warning,
                      title: text.worthALook,
                      value: _of(text, look, names),
                      isInfo: true,
                    ),
                  if (week.bestDay case final day?)
                    RowEntry(
                      icon: AppIcon.calendar,
                      title: text.bestDay,
                      value: fullWeekdayText(text, day),
                      isInfo: true,
                    ),
                ]),
                if (week.look case final look?
                    when !(names[look.id]?.isArchived ?? true))
                  _SmallThing(week: first, routine: names[look.id]!),
              ],
            ),
    );
  }

  static String _of(
    AppText text,
    RoutineWeek week,
    Map<String, RoutineDays> names,
  ) => text.nameOfTotal(
    names[week.id]!.title,
    week.tally.done,
    week.tally.total,
  );
}

class _WeekBars extends StatelessWidget {
  const _WeekBars(this.week, {this.onTap});

  final WeekRecap week;
  final ValueChanged<Day>? onTap;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final most = week.days
        .map((day) => day.total)
        .fold(1, (a, b) => a > b ? a : b);
    return BarsCard(
      title: text.dayByDay,
      bars: [
        for (final (i, tally) in week.days.indexed)
          () {
            final day = week.from.addDays(i);
            return (
              value: '${tally.done}',
              name: weekdayText(text, day),
              meaning: text.twoDetails(
                longDateText(text, day),
                text.ofDone(tally.done, tally.total),
              ),
              part: tally.done / most,
              colour: tally.done == 0
                  ? context.palette.empty
                  : tally.isFull
                  ? RoutineColour.leaf.fill
                  : context.palette.primary,
              onTap: onTap == null ? null : () => onTap!(day),
            );
          }(),
      ],
    );
  }
}

/// One thing to try, chosen by the person. It only opens the page where it
/// can be set.
class _SmallThing extends ConsumerWidget {
  const _SmallThing({required this.week, required this.routine});

  final Day week;
  final RoutineDays routine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final chosen = ref.watch(_choiceProvider(week)).value;
    final early = [
      for (final insight
          in ref.watch(insightsProvider(90))?.noticed ?? const <Insight>[])
        if (insight is BetterEarly && insight.routineId == routine.id) insight,
    ].firstOrNull;
    final needsReminder =
        ref.watch(_needsReminderProvider(routine.id)).value ?? false;

    Future<void> choose(String choice) async {
      await WeekChoice(ref.read(databaseProvider)).choose(week, choice);
      if (!context.mounted) return;
      showNotice(
        context,
        choice == _nothing ? text.niceWeek : text.goodYouCanSetItUp,
        action: choice == _nothing
            ? null
            : (
                label: text.edit,
                onTap: () => context.push('/today/edit?id=${routine.id}'),
              ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Sizes.gap,
      children: [
        SectionTitle(text.oneSmallThingForNextWeek),
        ChipRow([
          for (final (id, name) in [
            if (early != null)
              (
                'early',
                text.nameBefore(
                  routine.title,
                  clockText(
                    MaterialLocalizations.of(context),
                    early.minutes,
                    use24Hours: MediaQuery.alwaysUse24HourFormatOf(context),
                  ),
                ),
              ),
            if (needsReminder) ('reminder', text.reminderFor(routine.title)),
            (_nothing, text.nothingIAmFine),
          ])
            (
              label: name,
              selected: id == chosen,
              onTap: () => unawaited(choose(id)),
            ),
        ]),
      ],
    );
  }
}

/// Shows exactly what would be shared: numbers and no names.
class _ShareSheet extends ConsumerStatefulWidget {
  const _ShareSheet(this.week, this.dates);

  final WeekRecap week;
  final String dates;

  @override
  ConsumerState<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends ConsumerState<_ShareSheet> {
  final GlobalKey _picture = GlobalKey();

  Future<void> _share() async {
    final text = AppText.of(context);
    final shared = await sharePicture(ref.read(phoneProvider), _picture);
    if (!mounted) return;
    if (shared) {
      Navigator.of(context).pop();
    } else {
      showNotice(context, text.couldNotShare);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final sizes = context.sizes;
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Sizes.gap,
      children: [
        Picture(
          pictureKey: _picture,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: Sizes.gap,
            children: [
              Text(
                widget.dates,
                style: sizes.body.copyWith(color: palette.quiet),
              ),
              Text(
                text.ofDone(widget.week.all.done, widget.week.all.total),
                style: sizes.bigSentence.copyWith(color: palette.text),
              ),
              _WeekBars(widget.week),
            ],
          ),
        ),
        Text(
          text.noNamesInThePicture,
          style: sizes.body.copyWith(color: palette.quiet),
        ),
        FilledWideButton(label: text.shareAsAPicture, onTap: _share),
      ],
    );
  }
}
