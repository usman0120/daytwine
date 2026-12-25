import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/app_sheet.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/note_box.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/data/day_log.dart' show newId;
import 'package:daytwine/data/people_store.dart';
import 'package:daytwine/domain/pack.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:daytwine/features/packs/packs.dart';
import 'package:daytwine/features/people/plan_draft.dart';
import 'package:daytwine/features/people/widgets.dart';
import 'package:daytwine/features/routine/draft_sentence.dart';
import 'package:daytwine/features/routine/draft_words.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

const _steps = 4;

/// Who the plan is for (`planwho`).
class PlanWhoScreen extends ConsumerStatefulWidget {
  const PlanWhoScreen({super.key});

  @override
  ConsumerState<PlanWhoScreen> createState() => _PlanWhoScreenState();
}

class _PlanWhoScreenState extends ConsumerState<PlanWhoScreen> {
  final _name = TextEditingController();
  final _field = FocusNode();

  @override
  void initState() {
    super.initState();
    unawaited(
      Future.microtask(() => ref.read(planDraftProvider.notifier).start()),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final draft = ref.watch(planDraftProvider);
    final change = ref.read(planDraftProvider.notifier).change;
    return AppPage(
      title: text.whoIsItFor,
      subtitle: text.stepOf(1, _steps),
      buttons: [
        FilledWideButton(
          label: text.next,
          onTap: draft.name.trim().isEmpty
              ? null
              : () => context.push('/people/planpick'),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          RowGroup([
            RowEntry(
              icon: AppIcon.people,
              title: text.someoneWithAPhone,
              detail: text.theyAcceptYourInviteAndStayIn,
              onTap: _field.requestFocus,
            ),
            RowEntry(
              icon: AppIcon.child,
              title: text.aChildOnThisPhone,
              detail: text.noAccountNeeded,
              onTap: () => context.push('/people/childnew'),
            ),
          ]),
          AppField(
            label: text.theirName,
            focusNode: _field,
            controller: _name,
            maxLength: PeopleStore.maxName,
            onChanged: (typed) => change((d) => d.copyWith(name: typed)),
          ),
          SectionTitle(text.theyAreMy),
          ChipRow([
            for (final (relation, label) in [
              (Relation.parent, text.parent),
              (Relation.partner, text.partner),
              (Relation.sibling, text.brotherOrSister),
              (Relation.friend, text.friend),
              (Relation.relative, text.relative),
            ])
              (
                label: label,
                selected: relation == draft.relation,
                onTap: () => change((d) => d.copyWith(relation: relation)),
              ),
          ]),
          SectionTitle(text.whoDoesTheRoutines),
          SegmentRow<bool>(
            choices: [(false, text.forThem), (true, text.bothOfUs)],
            selected: draft.isForBoth,
            onSelect: (both) => change((d) => d.copyWith(isForBoth: both)),
          ),
          Quiet(
            draft.isForBoth
                ? text.youBothDoThemAndSeeEach
                : text.theyDoTheRoutinesYouSeeHow,
          ),
        ],
      ),
    );
  }
}

/// Which routines (`planpick`).
class PlanPickScreen extends ConsumerStatefulWidget {
  const PlanPickScreen({super.key});

  @override
  ConsumerState<PlanPickScreen> createState() => _PlanPickScreenState();
}

class _PlanPickScreenState extends ConsumerState<PlanPickScreen> {
  /// So many of the first pack are ticked at first. Three or four are easier
  /// to accept than all of it.
  static const _few = 4;
  bool _isFilled = false;

  void _fill(Map<String, Pack> packs) {
    if (_isFilled) return;
    _isFilled = true;
    final draft = ref.read(planDraftProvider);
    if (draft.space != null || draft.items.isNotEmpty) return;
    unawaited(
      Future.microtask(() {
        if (!mounted) return;
        final notifier = ref.read(planDraftProvider.notifier);
        packs[draft.shownPack]!.routines.take(_few).forEach(notifier.toggle);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final words = DraftWords.of(context);
    final draft = ref.watch(planDraftProvider);
    final notifier = ref.read(planDraftProvider.notifier);
    final packs = watchPacks(context, ref);
    if (packs != null) _fill(packs);
    final keys = {
      for (final pack in packs?.values ?? const <Pack>[])
        for (final routine in pack.routines) routine.key,
    };
    return AppPage(
      title: text.whatWouldHelp(draft.name),
      subtitle: draft.space == null ? text.stepOf(2, _steps) : null,
      buttons: [
        FilledWideButton(
          label: text.next,
          onTap: draft.items.isEmpty
              ? null
              : () => context.push('/people/plantimes'),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          ChipRow([
            for (final (id, label) in [
              ('parent', text.forAParent),
              ('care', text.everydayCare),
              ('study', text.study),
              ('muslim', text.prayer),
            ])
              (
                label: label,
                selected: id == draft.shownPack,
                onTap: () => notifier.change((d) => d.copyWith(pack: id)),
              ),
          ]),
          RowGroup([
            for (final routine
                in packs?[draft.shownPack]?.routines ?? const <PackRoutine>[])
              RowEntry.check(
                dot: fillOf(routine.colour),
                title: routine.title,
                detail: routine.detail,
                isOn: draft.item(routine.key) != null,
                onTap: () => notifier.toggle(routine),
              ),
            // What the person wrote stays in sight in every pack.
            for (final item in draft.items)
              if (!keys.contains(item.key))
                RowEntry.check(
                  dot: fillOf(item.routine.draft.colour),
                  title: item.routine.draft.name,
                  detail: words.summary(item.routine.draft),
                  isOn: true,
                  onTap: () => notifier.remove(item.key),
                ),
          ]),
          OutlineWideButton(
            label: text.writeMyOwn,
            onTap: () => _writeOwn(context),
          ),
          NoteBox(
            icon: AppIcon.heart,
            text: text.startSmallThreeOrFourRoutinesAre,
          ),
        ],
      ),
    );
  }

  Future<void> _writeOwn(BuildContext context) async {
    final written = await showAppSheet<RoutineDraft>(
      context,
      title: AppText.of(context).writeYourOwn,
      builder: (context) => DraftForm(
        draft: RoutineDraft(start: ref.read(todayProvider)),
        hasName: true,
        button: AppText.of(context).addToThePlan,
      ),
    );
    if (written == null) return;
    ref
        .read(planDraftProvider.notifier)
        .put(
          PlanItem(
            key: 'own/${newId()}',
            routine: (draft: written, pack: null, faith: null),
          ),
        );
  }
}

/// A sentence, with a name when it is a new routine (`own`, `ptime`).
class DraftForm extends ConsumerStatefulWidget {
  const DraftForm({
    required this.draft,
    required this.button,
    this.hasName = false,
    super.key,
  });

  final RoutineDraft draft;
  final String button;
  final bool hasName;

  @override
  ConsumerState<DraftForm> createState() => _DraftFormState();
}

class _DraftFormState extends ConsumerState<DraftForm> {
  late RoutineDraft _draft = widget.draft;
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Sizes.gap,
      children: [
        if (widget.hasName)
          AppField(
            label: text.routine,
            controller: _name,
            hint: text.waterThePlants,
            maxLength: RoutineDraft.maxNameLength,
            onChanged: (typed) =>
                setState(() => _draft = _draft.copyWith(name: typed)),
          )
        else
          Quiet(text.inTheirLocalTime),
        DraftSentence(
          draft: _draft,
          today: ref.watch(todayProvider),
          choosesKind: widget.hasName,
          onChanged: (next) => setState(() => _draft = next),
        ),
        FilledWideButton(
          label: widget.button,
          onTap: _draft.isComplete
              ? () => Navigator.of(context).pop(_draft)
              : null,
        ),
      ],
    );
  }
}

/// When, and who sees what (`plantimes`).
class PlanTimesScreen extends ConsumerStatefulWidget {
  const PlanTimesScreen({super.key});

  @override
  ConsumerState<PlanTimesScreen> createState() => _PlanTimesScreenState();
}

class _PlanTimesScreenState extends ConsumerState<PlanTimesScreen> {
  bool _busy = false;

  Future<void> _change(PlanItem item) async {
    final next = await showAppSheet<RoutineDraft>(
      context,
      title: item.routine.draft.name,
      builder: (context) => DraftForm(
        draft: item.routine.draft,
        button: AppText.of(context).save,
      ),
    );
    if (next != null) {
      ref.read(planDraftProvider.notifier).put(item.withDraft(next));
    }
  }

  Future<void> _make() async {
    if (!await readyToShare(context, ref) || !mounted) return;
    setState(() => _busy = true);
    final draft = ref.read(planDraftProvider);
    final sharing = ref.read(sharingProvider);
    final space = await tryShare(context, () async {
      if (draft.space case final space?) {
        await sharing.changePlan(space, [
          for (final item in draft.items) (id: item.id, routine: item.routine),
        ], today: ref.read(todayProvider));
        return space;
      }
      return await sharing.makePlan(
        name: draft.name.trim(),
        routines: [for (final item in draft.items) item.routine],
        isForBoth: draft.isForBoth,
      );
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (space == null) return;
    context.go('/people');
    unawaited(
      context.push(
        draft.space == null
            ? '/people/planinvite?id=$space'
            : '/people/planpending?id=$space',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final words = DraftWords.of(context);
    final draft = ref.watch(planDraftProvider);
    return AppPage(
      title: text.timesAndSharing,
      subtitle: draft.space == null ? text.stepOf(3, _steps) : null,
      buttons: [
        FilledWideButton(
          label: draft.space == null ? text.makeTheInvite : text.save,
          onTap: _busy || draft.items.isEmpty ? null : _make,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          SectionTitle(text.timesAreInTheirLocalTime),
          RowGroup([
            for (final item in draft.items)
              RowEntry(
                dot: fillOf(item.routine.draft.colour),
                title: item.routine.draft.name,
                detail: words.summary(item.routine.draft),
                onTap: () => _change(item),
              ),
          ]),
          SectionTitle(text.youWillSee),
          RowGroup([
            RowEntry(
              icon: AppIcon.star,
              title: text.whatIsDoneAndWhen,
              isInfo: true,
            ),
            RowEntry(
              icon: AppIcon.edit,
              title: text.reasonsTheyChooseToShare,
              isInfo: true,
            ),
            RowEntry(
              icon: AppIcon.heart,
              title: text.theirDailyUpdate,
              isInfo: true,
            ),
          ]),
          SectionTitle(text.youWillNeverSee),
          RowGroup([
            RowEntry(
              icon: AppIcon.lock,
              title: text.theirOtherRoutinesAndPrayers,
              isInfo: true,
            ),
            RowEntry(
              icon: AppIcon.lock,
              title: text.locationMessagesOrPhoneUse,
              isInfo: true,
            ),
          ]),
        ],
      ),
    );
  }
}
