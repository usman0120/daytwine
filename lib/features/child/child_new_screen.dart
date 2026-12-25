import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/note_box.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/data/people_store.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:daytwine/features/packs/packs.dart';
import 'package:daytwine/features/people/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The ready lists of picture steps, in the order of a day.
List<({String id, String name, String detail, String colour})> childLists(
  AppText text,
) => [
  (
    id: 'morning',
    name: text.morning,
    detail: text.wakeUpBrushDressBreakfast,
    colour: 'gold',
  ),
  (
    id: 'bedtime',
    name: text.bedtime,
    detail: text.tidyBathTeethStory,
    colour: 'indigo',
  ),
  (
    id: 'school',
    name: text.afterSchool,
    detail: text.snackHomeworkPlay,
    colour: 'leaf',
  ),
];

/// One of [childLists] as a routine. Null while the packs are read.
RoutineDraft? childListDraft(BuildContext context, WidgetRef ref, String id) {
  final list = childLists(AppText.of(context)).firstWhere((l) => l.id == id);
  return watchPacks(context, ref)?['child']?.routines
      .where((routine) => routine.key == 'child/$id')
      .firstOrNull
      ?.draft(ref.watch(todayProvider))
      .copyWith(name: list.name, colour: list.colour);
}

/// Adds a child without an account (`childnew`, S10).
class ChildNewScreen extends ConsumerStatefulWidget {
  const ChildNewScreen({super.key});

  @override
  ConsumerState<ChildNewScreen> createState() => _ChildNewScreenState();
}

class _ChildNewScreenState extends ConsumerState<ChildNewScreen> {
  final _name = TextEditingController();
  final _chosen = {'morning', 'bedtime'};
  bool _confirms = true;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save(List<RoutineDraft> routines) async {
    setState(() => _saving = true);
    final id = await ref
        .read(childStoreProvider)
        .add(name: _name.text, routines: routines, confirms: _confirms);
    if (!mounted) return;
    context.go('/people');
    unawaited(context.push('/people/childhome?id=$id'));
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final drafts = {
      for (final list in childLists(text))
        list.id: childListDraft(context, ref, list.id),
    };
    final isReady =
        !_saving &&
        _name.text.trim().isNotEmpty &&
        drafts.values.every((draft) => draft != null);
    return AppPage(
      title: text.addAChild,
      subtitle: text.staysOnYourPhone,
      buttons: [
        FilledWideButton(
          label: text.save,
          onTap: isReady
              ? () => _save([
                  for (final MapEntry(:key, :value) in drafts.entries)
                    if (_chosen.contains(key)) value!,
                ])
              : null,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          AppField(
            label: text.nameOrNickname,
            controller: _name,
            maxLength: PeopleStore.maxName,
            onChanged: (_) => setState(() {}),
          ),
          SectionTitle(text.pictureSteps),
          RowGroup([
            for (final list in childLists(text))
              RowEntry.check(
                dot: fillOf(list.colour),
                title: list.name,
                detail: list.detail,
                isOn: _chosen.contains(list.id),
                onTap: () => setState(
                  () => _chosen.contains(list.id)
                      ? _chosen.remove(list.id)
                      : _chosen.add(list.id),
                ),
              ),
          ]),
          RowGroup([
            RowEntry.toggle(
              icon: AppIcon.star,
              title: text.iConfirmFinishedSteps,
              detail: text.offMeansTheyCountAtOnce,
              isOn: _confirms,
              onTap: () => setState(() => _confirms = !_confirms),
            ),
          ]),
          NoteBox(icon: AppIcon.lock, text: text.noAccountEmailOrBirthDateIs),
        ],
      ),
    );
  }
}
