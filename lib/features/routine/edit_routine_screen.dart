import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/app_sheet.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/note_box.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/repeat_rule.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/features/people/people_providers.dart';
import 'package:daytwine/features/reminders/allow_reminders.dart';
import 'package:daytwine/features/reminders/reminder_sheet.dart';
import 'package:daytwine/features/routine/draft_sentence.dart';
import 'package:daytwine/features/routine/number_box.dart';
import 'package:daytwine/features/routine/step_list.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Edit routine (`edit`), also used to add one with every setting (R1, R9).
class EditRoutineScreen extends ConsumerStatefulWidget {
  const EditRoutineScreen({
    this.id,
    this.begun,
    this.plan,
    this.isSuggested = false,
    super.key,
  });

  /// Null for a new routine.
  final String? id;
  final RoutineDraft? begun;

  /// The plan of someone else, whose routine this is (S4).
  final String? plan;

  /// Saving it accepts it (S3).
  final bool isSuggested;

  @override
  ConsumerState<EditRoutineScreen> createState() => _EditRoutineScreenState();
}

class _EditRoutineScreenState extends ConsumerState<EditRoutineScreen> {
  final _name = TextEditingController();
  RoutineDraft? _draft;
  bool _hasStarted = false;
  bool _keepsKind = false;
  bool _saving = false;
  DraftReminder? _reminderBefore;

  @override
  void initState() {
    super.initState();
    if (widget.id case final id?) {
      unawaited(_load(id));
    } else {
      _draft = widget.begun ?? RoutineDraft(start: ref.read(todayProvider));
      _name.text = _draft!.name;
    }
  }

  Future<void> _load(String id) async {
    final saved = await ref.read(routineStoreProvider).read(id, today: _today);
    if (!mounted) return;
    if (saved.draft.isTask) {
      context.pushReplacement('/today/event?id=$id');
      return;
    }
    setState(() {
      _draft = saved.draft;
      _reminderBefore = saved.draft.reminder;
      _hasStarted = saved.hasStarted;
      _keepsKind = saved.keepsKind;
      _name.text = saved.draft.name;
    });
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// The day where the one lives who does it.
  Day get _today => widget.plan == null
      ? ref.read(todayProvider)
      : ref.read(theirClockProvider(widget.plan!)).today;

  bool get _isChild =>
      widget.plan != null &&
      (ref.read(planProvider(widget.plan!))?.isChild ?? false);

  void _change(RoutineDraft next) => setState(() => _draft = next);

  Future<void> _takeOut() async {
    final text = AppText.of(context);
    await ref.read(routineStoreProvider).withdraw(widget.id!);
    if (!mounted) return;
    showNotice(context, text.takenOutOfThePlan);
    context.pop();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final store = ref.read(routineStoreProvider);
    if (widget.plan case final plan? when _isChild) {
      if (widget.id case final id?) {
        await store.save(id, _draft!, today: _today);
      } else {
        await store.add(_draft!, space: plan);
      }
      if (!mounted) return;
      showNotice(context, AppText.of(context).saved);
      return context.pop();
    }
    if (widget.plan != null) {
      await store.saveForOther(widget.id!, _draft!, theirToday: _today);
      if (!mounted) return;
      showNotice(context, AppText.of(context).saved);
      return context.pop();
    }
    if (widget.isSuggested) {
      await store.accept(widget.id!, today: _today, draft: _draft);
    } else if (widget.id case final id?) {
      await store.save(id, _draft!, today: ref.read(todayProvider));
    } else {
      await store.add(_draft!);
    }
    if (!mounted) return;
    if (_draft!.reminder case final reminder?
        when reminder != _reminderBefore) {
      await askForReminders(context, ref, exact: true);
      if (!mounted) return;
    }
    showNotice(context, AppText.of(context).saved);
    widget.isSuggested ? context.go('/today') : context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final draft = _draft;
    return AppPage(
      title: widget.id == null ? text.newRoutine : text.editRoutine,
      buttons: [
        FilledWideButton(
          label: text.save,
          onTap: (draft?.isComplete ?? false) && !_saving ? _save : null,
        ),
        if (widget.plan != null && widget.id != null)
          OutlineWideButton(
            label: text.takeOutOfThePlan,
            danger: true,
            outlined: false,
            onTap: _takeOut,
          ),
      ],
      child: draft == null ? const SizedBox.shrink() : _form(context, draft),
    );
  }

  Widget _form(BuildContext context, RoutineDraft draft) {
    final text = AppText.of(context);
    final quiet = context.sizes.body.copyWith(color: context.palette.quiet);
    final isTheirs = widget.plan != null;
    final plan = isTheirs ? ref.watch(planProvider(widget.plan!)) : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Sizes.gap,
      children: [
        if (plan != null && !plan.isChild)
          NoteBox(icon: AppIcon.info, text: text.helperChangeNote(plan.name)),
        AppField(
          label: text.name,
          controller: _name,
          hint: text.walkAfterDinner,
          maxLength: RoutineDraft.maxNameLength,
          onChanged: (typed) => _change(draft.copyWith(name: typed)),
        ),
        SectionTitle(text.howDoYouTrackIt),
        ChipRow([
          for (final (kind, name) in [
            (TrackingKind.tick, text.tick),
            (TrackingKind.count, text.count),
            (TrackingKind.timer, text.timer),
            (TrackingKind.clock, text.clockTime),
            (TrackingKind.steps, text.steps),
            (TrackingKind.rating, text.oneToFive),
          ])
            (
              label: name,
              selected: kind == draft.kind,
              onTap: _keepsKind ? null : () => _change(draft.withKind(kind)),
            ),
        ]),
        Text(
          _keepsKind
              ? text.howYouTrackItStays
              : switch (draft.kind) {
                  TrackingKind.tick => text.doneOrNotDone,
                  TrackingKind.count => text.addAmountsUntil,
                  TrackingKind.timer => text.countMinutesLike,
                  TrackingKind.clock => text.doItByATime,
                  TrackingKind.steps => text.aShortListDoneInOrder,
                  TrackingKind.rating => text.aQuickAnswerLikeHowYouFeel,
                },
          style: quiet,
        ),
        if (draft.kind == TrackingKind.steps)
          StepList(
            steps: draft.steps,
            onChanged: (steps) => _change(_draft!.copyWith(steps: steps)),
          ),
        DraftSentence(
          draft: draft,
          today: ref.watch(todayProvider),
          hasPrayers:
              !isTheirs && (ref.watch(prayerPackProvider).value ?? false),
          fixedUnit: _keepsKind,
          onChanged: _change,
        ),
        SectionTitle(text.colour),
        _Colours(
          chosen: draft.colour,
          onChosen: (colour) => _change(draft.copyWith(colour: colour)),
        ),
        SectionTitle(text.more),
        RowGroup([
          // Only the person decides about sounds on their phone.
          if (!isTheirs)
            RowEntry(
              icon: AppIcon.bell,
              title: text.reminder,
              detail: reminderText(context, draft),
              onTap: () => showReminderSheet(
                context,
                draft: draft,
                onChanged: (reminder) =>
                    _change(_draft!.copyWith(reminder: () => reminder)),
              ),
            ),
          RowEntry(
            icon: AppIcon.calendar,
            title: text.startAndEndDates,
            detail: _dates(text, draft),
            onTap: _openDates,
          ),
          if (!isTheirs)
            RowEntry(
              icon: AppIcon.globe,
              title: text.timeZone,
              detail: text.followsMeWhenITravel,
            ),
          if (draft.kind == TrackingKind.count)
            RowEntry(
              icon: AppIcon.download,
              title: text.quickAmounts,
              detail: draft.shownQuickAmounts
                  .map((n) => '+${numberText(text, n)}')
                  .join(text.listComma),
              onTap: _openQuickAmounts,
            ),
        ]),
        if (_hasStarted && !isTheirs)
          NoteBox(
            icon: AppIcon.info,
            text: text.changesStartTodayPastDaysKeepTheir,
          ),
      ],
    );
  }

  String _dates(AppText text, RoutineDraft draft) {
    final today = ref.read(todayProvider);
    if (draft.start == today && draft.until == null) {
      return text.startsTodayNoEnd;
    }
    final start = dateText(text, draft.start);
    return text.twoDetails(
      draft.start < today ? text.startedOn(start) : text.startsOn(start),
      switch (draft.until) {
        null => text.noEndInDetail,
        final end => text.endsOn(dateText(text, end)),
      },
    );
  }

  Future<void> _openDates() => showAppSheet<void>(
    context,
    title: AppText.of(context).startAndEndDates,
    builder: (context) => StatefulBuilder(
      builder: (context, redraw) {
        final text = AppText.of(context);
        final draft = _draft!;
        final today = ref.read(todayProvider);
        final earliestEnd = draft.start < today ? today : draft.start;
        void change(RoutineDraft next) {
          _change(next);
          redraw(() {});
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Sizes.gap,
          children: [
            RowGroup([
              RowEntry(
                icon: AppIcon.calendar,
                title: text.startDate,
                detail: dateText(text, draft.start),
                onTap: _hasStarted
                    ? null
                    : () async {
                        final day = await pickDay(
                          context,
                          shown: draft.start,
                          first: today,
                        );
                        if (day == null) return;
                        final end = draft.until;
                        change(
                          draft.copyWith(
                            start: day,
                            until: () => end != null && end < day ? day : end,
                            // "Just once" cannot be before the start.
                            repeat: switch (draft.repeat) {
                              Once(day: final once) when once < day => Once(
                                day,
                              ),
                              final rule => rule,
                            },
                          ),
                        );
                      },
              ),
              RowEntry(
                icon: AppIcon.calendar,
                title: text.endDate,
                detail: switch (draft.until) {
                  null => text.noEndDate,
                  final end => dateText(text, end),
                },
                onTap: () async {
                  final end = draft.until;
                  final day = await pickDay(
                    context,
                    shown: end == null || end < earliestEnd ? earliestEnd : end,
                    first: earliestEnd,
                  );
                  if (day != null) change(draft.copyWith(until: () => day));
                },
              ),
            ]),
            if (draft.until != null)
              OutlineWideButton(
                label: text.noEndDate,
                onTap: () => change(draft.copyWith(until: () => null)),
              ),
            FilledWideButton(
              label: text.ok,
              onTap: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    ),
  );

  Future<void> _openQuickAmounts() => showAppSheet<void>(
    context,
    title: AppText.of(context).quickAmounts,
    builder: (context) => StatefulBuilder(
      builder: (context, redraw) {
        final text = AppText.of(context);
        final amounts = _draft!.shownQuickAmounts;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Sizes.gap,
          children: [
            for (final (i, amount) in amounts.indexed)
              NumberBox(
                label: text.quickAmountNumber(i + 1),
                value: amount,
                max: RoutineDraft.maxTarget,
                onChanged: (value) {
                  _change(
                    _draft!.copyWith(quickAmounts: [...amounts]..[i] = value),
                  );
                  redraw(() {});
                },
              ),
            FilledWideButton(
              label: text.ok,
              onTap: amounts.every((a) => a > 0)
                  ? () => Navigator.of(context).pop()
                  : null,
            ),
          ],
        );
      },
    ),
  );
}

class _Colours extends StatelessWidget {
  const _Colours({required this.chosen, required this.onChosen});

  final String chosen;
  final ValueChanged<String> onChosen;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final palette = context.palette;
    return Row(
      children: [
        for (final (colour, name) in [
          (RoutineColour.indigo, text.indigo),
          (RoutineColour.gold, text.goldColour),
          (RoutineColour.rose, text.roseColour),
          (RoutineColour.leaf, text.leafGreen),
          (RoutineColour.sky, text.skyBlue),
          (RoutineColour.plum, text.plumColour),
          (RoutineColour.clay, text.clayColour),
        ])
          Expanded(
            child: Semantics(
              button: true,
              selected: colour.name == chosen,
              label: name,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChosen(colour.name),
                child: Container(
                  height: 60,
                  padding: const EdgeInsets.all(4),
                  // A ring as well, so colour is not the only signal.
                  decoration: colour.name == chosen
                      ? BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: palette.text, width: 3),
                        )
                      : null,
                  child: Padding(
                    padding: colour.name == chosen
                        ? EdgeInsets.zero
                        : const EdgeInsets.all(1),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colour.fill,
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
