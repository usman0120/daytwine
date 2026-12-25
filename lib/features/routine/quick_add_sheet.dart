import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_sheet.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:daytwine/features/routine/draft_sentence.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Quick add (`add`): a name and one sentence (R1).
Future<void> showQuickAdd(BuildContext context) async {
  final more = await showAppSheet<Object>(
    context,
    title: AppText.of(context).whatWouldYouLikeToKeepUp,
    builder: (context) => const _QuickAdd(),
  );
  // "More settings" carries on with what was already chosen.
  if (!context.mounted) return;
  if (more is RoutineDraft) {
    unawaited(context.push('/today/edit', extra: more));
  } else if (more is String) {
    unawaited(context.push(more));
  }
}

class _QuickAdd extends ConsumerStatefulWidget {
  const _QuickAdd();

  @override
  ConsumerState<_QuickAdd> createState() => _QuickAddState();
}

class _QuickAddState extends ConsumerState<_QuickAdd> {
  final _name = TextEditingController();
  late RoutineDraft _draft = RoutineDraft(start: ref.read(todayProvider));
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<RoutineDraft> _coloured() async => _draft.copyWith(
    colour: await ref.read(routineStoreProvider).freshColour([
      for (final c in RoutineColour.values) c.name,
    ]),
  );

  Future<void> _add() async {
    setState(() => _saving = true);
    await ref.read(routineStoreProvider).add(await _coloured());
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _more() async {
    final draft = await _coloured();
    if (mounted) Navigator.of(context).pop(draft);
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    void name(String typed) =>
        setState(() => _draft = _draft.copyWith(name: typed));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Sizes.gap,
      children: [
        AppField(
          label: text.name,
          controller: _name,
          hint: text.walkAfterDinner,
          maxLength: RoutineDraft.maxNameLength,
          onChanged: name,
        ),
        ChipRow([
          for (final idea in [
            text.walk,
            text.read,
            text.sleepBy11,
            text.stretch,
            text.tidyUp,
          ])
            (
              label: idea,
              selected: idea == _draft.name,
              onTap: () {
                _name.text = idea;
                name(idea);
              },
            ),
        ]),
        DraftSentence(
          draft: _draft,
          today: ref.watch(todayProvider),
          hasPrayers: ref.watch(prayerPackProvider).value ?? false,
          choosesKind: true,
          onChanged: (next) => setState(() => _draft = next),
        ),
        FilledWideButton(
          label: text.addToMyDay,
          onTap: _draft.isComplete && !_saving ? _add : null,
        ),
        RowGroup([
          RowEntry(
            icon: AppIcon.grid,
            title: text.readyRoutines,
            detail: text.sevenPacks,
            onTap: () => Navigator.of(context).pop('/today/templates'),
          ),
          RowEntry(
            icon: AppIcon.calendar,
            title: text.taskOrDate,
            detail: text.somethingWithADueDate,
            onTap: () => Navigator.of(context).pop('/today/event'),
          ),
          RowEntry(
            icon: AppIcon.settings,
            title: text.moreSettings,
            detail: text.typeColourDates,
            onTap: _more,
          ),
          RowEntry(
            icon: AppIcon.people,
            title: text.planForSomeoneElse,
            onTap: () => Navigator.of(context).pop('/people/planwho'),
          ),
        ]),
      ],
    );
  }
}
