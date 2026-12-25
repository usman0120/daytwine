import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/app_sheet.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:daytwine/data/people_store.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:daytwine/features/people/people_providers.dart';
import 'package:daytwine/features/people/widgets.dart';
import 'package:daytwine/features/reminders/allow_reminders.dart';
import 'package:daytwine/features/routine/draft_words.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The routines of a plan with their IDs, as they are now.
// The type of a family is long and says nothing new.
// ignore: specify_nonobvious_property_types
final planDraftsProvider = FutureProvider.autoDispose
    .family<List<({String id, RoutineDraft draft})>, String>((ref, id) async {
      final today = ref.watch(theirClockProvider(id).select((c) => c.today));
      // It is read again after every change.
      ref.watch(
        planRoutinesProvider((space: id, from: today, to: today, today: today)),
      );
      final store = ref.watch(routineStoreProvider);
      return [
        for (final routine in await store.ofPlan(id, status: 'active'))
          (id: routine, draft: (await store.read(routine, today: today)).draft),
      ];
    });

/// What a helper can change in a plan (`pmanage`, S4, S5, S7).
class PlanSettingsScreen extends ConsumerWidget {
  const PlanSettingsScreen(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final plan = ref.watch(planProvider(id));
    if (plan == null) {
      return AppPage(title: '', child: Quiet(text.planIsGone));
    }
    final words = DraftWords.of(context);
    final people = ref.read(peopleStoreProvider);
    final summary = plan.summaryAt;
    return AppPage(
      title: text.planFor(plan.name),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          SectionTitle(text.routines),
          RowGroup([
            for (final (:id, :draft)
                in ref.watch(planDraftsProvider(plan.id)).value ??
                    const <({String id, RoutineDraft draft})>[])
              RowEntry(
                dot: fillOf(draft.colour),
                title: draft.name,
                detail: words.summary(draft),
                onTap: () => context.push('/today/edit?id=$id&plan=${plan.id}'),
              ),
            RowEntry(
              icon: AppIcon.edit,
              title: text.suggestAnother,
              detail: text.nameAcceptsFirst(plan.name),
              onTap: () => context.push('/people/suggest?id=${plan.id}'),
            ),
          ]),
          SectionTitle(text.settings),
          RowGroup([
            RowEntry.toggle(
              icon: AppIcon.bell,
              title: text.tellMeWhenUpdateArrives,
              isOn: plan.tellsUpdates,
              onTap: () async {
                await people.setTellsUpdates(plan.id, isOn: !plan.tellsUpdates);
                if (plan.tellsUpdates || !context.mounted) return;
                await askForReminders(context, ref, exact: false);
              },
            ),
            RowEntry(
              icon: AppIcon.clock,
              title: text.myEveningSummary,
              detail: summary == null
                  ? text.off
                  : text.myTimeAt(words.clock(summary)),
              onTap: () => _summary(context, ref, plan),
            ),
            RowEntry(
              icon: AppIcon.people,
              title: text.inviteAnotherHelper,
              detail: text.onlyNameCanDoThis(plan.name),
              onTap: () =>
                  showNotice(context, text.nameCanInviteHelpers(plan.name)),
            ),
          ]),
          RowGroup([
            RowEntry(
              icon: AppIcon.warning,
              title: text.reportOrBlock,
              detail: text.weNeverTellThem,
              onTap: () => context.push(
                '/people/safereport?space=${plan.id}&uid=${plan.doerUid}',
              ),
            ),
            RowEntry(
              icon: AppIcon.signOut,
              title: text.leaveThisPlan,
              detail: text.nameKeepsTheHistory(plan.name),
              danger: true,
              onTap: () => _leave(context, ref, plan),
            ),
          ]),
        ],
      ),
    );
  }

  Future<void> _summary(BuildContext context, WidgetRef ref, Plan plan) async {
    final text = AppText.of(context);
    final words = DraftWords.of(context);
    // Minus one is off, because null is going back.
    final picked = await showAppSheet<int>(
      context,
      title: text.myEveningSummary,
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          Quiet(text.eveningSummaryWhy),
          ChipRow([
            for (final minutes in const [
              -1,
              19 * 60,
              20 * 60,
              21 * 60,
              22 * 60,
            ])
              (
                label: minutes < 0 ? text.off : words.clock(minutes),
                selected: minutes == (plan.summaryAt ?? -1),
                onTap: () => Navigator.of(context).pop(minutes),
              ),
          ]),
        ],
      ),
    );
    if (picked == null) return;
    await ref
        .read(peopleStoreProvider)
        .setSummaryAt(plan.id, picked < 0 ? null : picked);
    if (picked >= 0 && context.mounted) {
      await askForReminders(context, ref, exact: false);
    }
  }

  Future<void> _leave(BuildContext context, WidgetRef ref, Plan plan) async {
    final text = AppText.of(context);
    if (!await askToEnd(context, yes: text.yesEndIt)) return;
    await ref.read(peopleStoreProvider).leave(plan.id);
    if (!context.mounted) return;
    showNotice(context, text.planEnded);
    context.go('/people');
  }
}
