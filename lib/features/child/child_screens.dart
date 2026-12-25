import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/app_sheet.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:daytwine/app/widgets/stats_row.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/data/child_store.dart';
import 'package:daytwine/data/people_store.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/local_time.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/features/child/child_day.dart';
import 'package:daytwine/features/child/child_new_screen.dart';
import 'package:daytwine/features/history/calendar_view.dart';
import 'package:daytwine/features/history/week_grid.dart';
import 'package:daytwine/features/people/people_providers.dart';
import 'package:daytwine/features/people/widgets.dart';
import 'package:daytwine/features/routine/draft_words.dart';
import 'package:daytwine/features/today/today_actions.dart';
import 'package:daytwine/features/today/today_providers.dart';
import 'package:daytwine/features/today/today_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// A child's day and week (`childhome`, S10).
class ChildHomeScreen extends ConsumerWidget {
  const ChildHomeScreen(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final plan = ref.watch(planProvider(id));
    if (plan == null) {
      return AppPage(title: '', child: Quiet(text.childIsGone));
    }
    final today = ref.watch(theirClockProvider(id).select((c) => c.today));
    final from = today.weekStart(ref.watch(firstWeekdayProvider));
    final week =
        ref
            .watch(
              planRoutinesProvider((
                space: id,
                from: from,
                to: from.addDays(6),
                today: today,
              )),
            )
            .value ??
        const <RoutineDays>[];
    final day = ref.watch(childDayProvider(id));
    final names = [
      for (final routine in day?.routines ?? const <RoutineDays>[])
        if (!routine.isArchived) routine.title,
    ];
    String number(int value) => numberText(text, value.toDouble());
    return AppPage(
      title: plan.name,
      subtitle: plan.zone == null
          ? text.onThisPhone
          : placeOfZone(ref, text, plan.zone!),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          StatsRow([
            (
              value: text.nOfTotal(day?.done ?? 0, day?.steps.length ?? 0),
              label: text.today2,
            ),
            (
              value: number(_fullDays(week, from, today)),
              label: text.daysThisWeek,
            ),
            (value: number(day?.waiting ?? 0), label: text.toConfirm),
          ]),
          RowGroup([
            RowEntry(
              icon: AppIcon.child,
              title: text.startChildMode,
              detail: text.bigPicturesNothingElseToTap,
              onTap: names.isEmpty
                  ? null
                  : () => unawaited(_startMode(context, ref)),
            ),
            RowEntry(
              icon: AppIcon.star,
              title: text.confirmSteps,
              detail: (day?.waiting ?? 0) == 0
                  ? text.nothingToConfirm
                  : text.nWaiting(number(day!.waiting)),
              onTap: () => context.push('/people/confirm?id=$id'),
            ),
            RowEntry(
              icon: AppIcon.edit,
              title: text.editSteps,
              detail: names.isEmpty ? null : names.join(text.listComma),
              onTap: () => context.push('/people/childsteps?id=$id'),
            ),
            RowEntry(
              icon: AppIcon.people,
              title: text.addAnotherParent,
              detail: plan.parents.isEmpty
                  ? text.theyUseTheirOwnPhone
                  : plan.parents.map((p) => p.name).join(text.listComma),
              onTap: () => unawaited(_addParent(context, ref, plan)),
            ),
          ]),
          if (week.isNotEmpty) ...[
            WeekGrid(
              from: from,
              routines: week,
              squareOf: (routine, day) => squareOf(routine, day, today),
              onTap: (routine, day) => unawaited(_tap(ref, routine, day)),
            ),
            const SquareLegend(),
          ],
        ],
      ),
    );
  }

  /// The days on which everything that was planned got done.
  static int _fullDays(List<RoutineDays> week, Day from, Day today) {
    var count = 0;
    for (var day = from; day <= today; day = day.addDays(1)) {
      final due = [
        for (final routine in week)
          if (routine.judge.resultOn(day).status case final status
              when !status.isNeutral)
            status,
      ];
      if (due.isNotEmpty && due.every((s) => s == DayStatus.done)) count++;
    }
    return count;
  }

  Future<void> _tap(WidgetRef ref, RoutineDays routine, Day day) async {
    final rows = rowsOn(day, [routine]);
    // A rating needs an answer, which only the child has.
    if (rows.isEmpty || rows.first.kind == TrackingKind.rating) return;
    await ref.read(todayActionsProvider).tapSquare(rows);
  }

  Future<void> _startMode(BuildContext context, WidgetRef ref) async {
    final text = AppText.of(context);
    final starts = await showAppSheet<bool>(
      context,
      title: text.startChildMode,
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          Quiet(text.leavingChildMode),
          FilledWideButton(
            label: text.start,
            onTap: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (starts ?? false) {
      await ref.read(childModeProvider.notifier).change(id);
    }
  }

  Future<void> _addParent(
    BuildContext context,
    WidgetRef ref,
    Plan plan,
  ) async {
    final text = AppText.of(context);
    final now = ref.read(nowProvider);
    if (plan.invite case final invite? when invite.expiresAt.isAfter(now)) {
      await context.push('/people/planinvite?id=$id');
      return;
    }
    // Until now nothing about the child has left this phone.
    if (plan.isOnlyHere) {
      final goes = await showAppSheet<bool>(
        context,
        title: text.addAnotherParent,
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Sizes.gap,
          children: [
            Quiet(text.otherParentWhy),
            FilledWideButton(
              label: text.continueLabel,
              onTap: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      );
      if (!(goes ?? false) || !context.mounted) return;
    }
    if (!await readyToShare(context, ref) || !context.mounted) return;
    final code = await tryShare(
      context,
      () => ref.read(sharingProvider).shareChild(id),
    );
    if (code != null && context.mounted) {
      await context.push('/people/planinvite?id=$id');
    }
  }
}

/// What a child marked and a parent has not confirmed yet (`confirm`, S13).
class ConfirmScreen extends ConsumerStatefulWidget {
  const ConfirmScreen(this.id, {super.key});

  final String id;

  @override
  ConsumerState<ConfirmScreen> createState() => _ConfirmScreenState();
}

class _ConfirmScreenState extends ConsumerState<ConfirmScreen> {
  /// What was confirmed here stays in the list, in case it was a mistake.
  final _seen = <String>{};

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final plan = ref.watch(planProvider(widget.id));
    if (plan == null) {
      return AppPage(title: '', child: Quiet(text.childIsGone));
    }
    final clock = ref.watch(theirClockProvider(widget.id));
    final marks = ref.watch(childMarksProvider(widget.id)).value;
    final routines = {
      for (final routine
          in ref.watch(childDayProvider(widget.id))?.routines ??
              const <RoutineDays>[])
        routine.id: routine,
    };
    final shown = [
      for (final mark in marks ?? const <ChildMark>[])
        if (routines.containsKey(mark.routine) &&
            (mark.isWaiting || _seen.contains(mark.event)))
          mark,
    ];
    for (final mark in shown) {
      _seen.add(mark.event);
    }
    final waiting = shown.where((mark) => mark.isWaiting).toList();
    final days = {for (final mark in shown) mark.day}.toList()..sort();
    final store = ref.read(childStoreProvider);
    final material = MaterialLocalizations.of(context);
    RowEntry row(ChildMark mark) {
      final routine = routines[mark.routine]!;
      return RowEntry.check(
        dot: colourOf(routine).fill,
        title: routine.stepTitles[mark.step] ?? routine.title,
        detail: text.markedByAt(
          plan.name,
          clockText(
            material,
            minutesInto(mark.day, mark.at, clock.zone),
            use24Hours: MediaQuery.alwaysUse24HourFormatOf(context),
          ),
        ),
        isOn: !mark.isWaiting,
        onTap: () => unawaited(
          mark.isWaiting ? store.confirm([mark]) : store.unconfirm(mark),
        ),
      );
    }

    return AppPage(
      title: text.confirmSteps,
      subtitle: days.length == 1
          ? text.nameAndDay(
              plan.name,
              days.single == clock.today
                  ? text.today2
                  : dateText(text, days.single, withYear: false),
            )
          : plan.name,
      buttons: [
        FilledWideButton(
          label: text.confirmAll,
          onTap: waiting.isEmpty
              ? null
              : () async {
                  await store.confirm(waiting);
                  if (!context.mounted) return;
                  showNotice(context, text.confirmed);
                  context.pop();
                },
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          if (marks != null && shown.isEmpty) Quiet(text.nothingToConfirm),
          for (final day in days.reversed) ...[
            if (days.length > 1)
              SectionTitle(
                day == clock.today
                    ? text.today
                    : dateText(text, day, withYear: false),
              ),
            RowGroup([
              for (final mark in shown)
                if (mark.day == day) row(mark),
            ]),
          ],
        ],
      ),
    );
  }
}

/// The lists of a child, and what a parent decides about them (`childsteps`).
class ChildStepsScreen extends ConsumerWidget {
  const ChildStepsScreen(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final plan = ref.watch(planProvider(id));
    if (plan == null) {
      return AppPage(title: '', child: Quiet(text.childIsGone));
    }
    final words = DraftWords.of(context);
    final routines =
        (ref.watch(childDayProvider(id))?.routines ?? const <RoutineDays>[])
            .where((routine) => !routine.isArchived)
            .toList();
    final unused = [
      for (final list in childLists(text))
        if (!routines.any((routine) => routine.title == list.name))
          (list, childListDraft(context, ref, list.id)),
    ];
    return AppPage(
      title: text.editSteps,
      subtitle: plan.name,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          RowGroup([
            for (final routine in routines)
              RowEntry(
                dot: colourOf(routine).fill,
                title: routine.title,
                detail: routine.stepTitles.isEmpty
                    ? null
                    : [
                        for (final step in _stepsOf(ref, routine))
                          ?routine.stepTitles[step],
                      ].join(text.listComma),
                onTap: () =>
                    context.push('/today/edit?id=${routine.id}&plan=$id'),
              ),
            for (final (list, draft) in unused)
              if (draft != null)
                RowEntry(
                  icon: AppIcon.download,
                  title: list.name,
                  detail: words.summary(draft),
                  onTap: () => unawaited(
                    context.push('/today/edit?plan=$id', extra: draft),
                  ),
                ),
            RowEntry(
              icon: AppIcon.edit,
              title: text.addRoutineForName(plan.name),
              onTap: () => context.push('/today/edit?plan=$id'),
            ),
          ]),
          RowGroup([
            RowEntry.toggle(
              icon: AppIcon.star,
              title: text.iConfirmFinishedSteps,
              detail: text.offMeansTheyCountAtOnce,
              isOn: plan.confirms,
              onTap: () => unawaited(
                ref
                    .read(childStoreProvider)
                    .setConfirms(id, isOn: !plan.confirms),
              ),
            ),
          ]),
          RowGroup([
            RowEntry(
              icon: AppIcon.signOut,
              title: text.removeName(plan.name),
              detail: plan.parents.isEmpty
                  ? text.removesChildHere
                  : text.removesChildShared,
              danger: true,
              onTap: () => unawaited(_remove(context, ref, plan)),
            ),
          ]),
        ],
      ),
    );
  }

  static List<String> _stepsOf(WidgetRef ref, RoutineDays routine) =>
      routine.judge.schedule.versionOn(ref.watch(todayProvider))?.steps ??
      routine.stepTitles.keys.toList();

  Future<void> _remove(BuildContext context, WidgetRef ref, Plan plan) async {
    final text = AppText.of(context);
    if (!await askToEnd(
      context,
      yes: text.removeName(plan.name),
      isEnd: plan.parents.isNotEmpty,
    )) {
      return;
    }
    await ref.read(childStoreProvider).remove(plan.id);
    if (context.mounted) context.go('/people');
  }
}
