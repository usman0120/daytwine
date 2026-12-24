import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_sheet.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/note_box.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/domain/repeat_rule.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/features/routine/draft_sentence.dart';
import 'package:daytwine/features/routine/number_box.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Edit routine (`edit`), also used to add one with every setting (R1, R9).
class EditRoutineScreen extends ConsumerStatefulWidget {
  const EditRoutineScreen({this.id, this.begun, super.key});

  /// Null for a new routine.
  final String? id;
  final RoutineDraft? begun;

  @override
  ConsumerState<EditRoutineScreen> createState() => _EditRoutineScreenState();
}

class _EditRoutineScreenState extends ConsumerState<EditRoutineScreen> {
  final _name = TextEditingController();
  RoutineDraft? _draft;
  bool _hasStarted = false;
  bool _keepsKind = false;
  bool _saving = false;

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
    final saved = await ref
        .read(routineStoreProvider)
        .read(id, today: ref.read(todayProvider));
    if (!mounted) return;
    setState(() {
      _draft = saved.draft;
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

  void _change(RoutineDraft next) => setState(() => _draft = next);

  Future<void> _save() async {
    setState(() => _saving = true);
    final store = ref.read(routineStoreProvider);
    if (widget.id case final id?) {
      await store.save(id, _draft!, today: ref.read(todayProvider));
    } else {
      await store.add(_draft!);
    }
    if (!mounted) return;
    final palette = context.palette;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        // Above the tabs.
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 92),
        backgroundColor: palette.text,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sizes.buttonRadius),
        ),
        content: Text(
          AppText.of(context).saved,
          style: context.sizes.note.copyWith(color: palette.background),
        ),
      ),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final draft = _draft;
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(
              title: widget.id == null ? text.newRoutine : text.editRoutine,
            ),
            Expanded(
              child: draft == null
                  ? const SizedBox.shrink()
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        Sizes.screenEdge,
                        6,
                        Sizes.screenEdge,
                        Sizes.screenEdge,
                      ),
                      child: _form(context, draft),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Sizes.screenEdge,
                10,
                Sizes.screenEdge,
                18,
              ),
              child: FilledWideButton(
                label: text.save,
                onTap: (draft?.isComplete ?? false) && !_saving ? _save : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _form(BuildContext context, RoutineDraft draft) {
    final text = AppText.of(context);
    final quiet = context.sizes.body.copyWith(color: context.palette.quiet);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Sizes.gap,
      children: [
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
          _StepList(
            steps: draft.steps,
            onChanged: (steps) => _change(_draft!.copyWith(steps: steps)),
          ),
        DraftSentence(
          draft: draft,
          today: ref.watch(todayProvider),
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
          (
            icon: AppIcon.calendar,
            title: text.startAndEndDates,
            detail: _dates(text, draft),
            onTap: _openDates,
          ),
          (
            icon: AppIcon.globe,
            title: text.timeZone,
            detail: text.followsMeWhenITravel,
            onTap: null,
          ),
          if (draft.kind == TrackingKind.count)
            (
              icon: AppIcon.download,
              title: text.quickAmounts,
              detail: draft.shownQuickAmounts
                  .map((n) => '+${numberText(text, n)}')
                  .join(text.listComma),
              onTap: _openQuickAmounts,
            ),
        ]),
        if (_hasStarted)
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
              (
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
              (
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

class _Header extends StatelessWidget {
  const _Header({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(10, 14, Sizes.screenEdge, 6),
    child: Row(
      spacing: 8,
      children: [
        Semantics(
          button: true,
          label: AppText.of(context).back,
          child: InkResponse(
            onTap: () => context.pop(),
            child: SizedBox.square(
              dimension: Sizes.touchMin,
              child: Center(
                child: DirectionalIcon(
                  AppIcon.back,
                  colour: context.palette.text,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: context.sizes.sheetTitle.copyWith(
                color: context.palette.text,
              ),
            ),
          ),
        ),
      ],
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

/// The steps in order, each with a button to remove it.
class _StepList extends StatefulWidget {
  const _StepList({required this.steps, required this.onChanged});

  final List<DraftStep> steps;
  final ValueChanged<List<DraftStep>> onChanged;

  @override
  State<_StepList> createState() => _StepListState();
}

class _StepListState extends State<_StepList> {
  late final List<(String, TextEditingController)> _lines = [
    for (final step in widget.steps)
      (step.id, TextEditingController(text: step.title)),
  ];

  @override
  void initState() {
    super.initState();
    if (_lines.isEmpty) _lines.add((newId(), TextEditingController()));
  }

  @override
  void dispose() {
    for (final (_, line) in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  void _tell() => widget.onChanged([
    for (final (id, line) in _lines) (id: id, title: line.text),
  ]);

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Sizes.gap,
      children: [
        for (final (i, (id, line)) in _lines.indexed)
          Row(
            key: ValueKey(id),
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 8,
            children: [
              Expanded(
                child: AppField(
                  label: text.stepNumber(i + 1),
                  controller: line,
                  maxLength: RoutineDraft.maxNameLength,
                  onChanged: (_) => _tell(),
                ),
              ),
              Semantics(
                button: true,
                label: text.removeName(text.stepNumber(i + 1)),
                child: InkResponse(
                  onTap: _lines.length == 1
                      ? null
                      : () {
                          setState(() => _lines.removeAt(i));
                          _tell();
                          // Its text box is still on screen until then.
                          WidgetsBinding.instance.addPostFrameCallback(
                            (_) => line.dispose(),
                          );
                        },
                  child: SizedBox.square(
                    dimension: Sizes.touchMin + 4,
                    child: Center(
                      child: AppIconView(
                        AppIcon.cross,
                        colour: _lines.length == 1
                            ? context.palette.empty
                            : context.palette.quiet,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        if (_lines.length < RoutineDraft.maxSteps)
          OutlineWideButton(
            label: text.addAStep,
            onTap: () =>
                setState(() => _lines.add((newId(), TextEditingController()))),
          ),
      ],
    );
  }
}
