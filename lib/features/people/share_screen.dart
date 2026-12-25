import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/data/people_store.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/features/people/people_providers.dart';
import 'package:daytwine/features/people/widgets.dart';
import 'package:daytwine/features/today/today_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Lets someone see this person's daily update, and the routines they choose
/// (U4, S7). It also changes what someone sees already.
class ShareScreen extends ConsumerStatefulWidget {
  const ShareScreen({this.id, this.routine, super.key});

  /// The plan to change, or null to invite someone.
  final String? id;

  /// Already chosen, when it was opened from a routine.
  final String? routine;

  @override
  ConsumerState<ShareScreen> createState() => _ShareScreenState();
}

class _ShareScreenState extends ConsumerState<ShareScreen> {
  final _name = TextEditingController();
  late final Set<String> _chosen = {?widget.routine};
  Set<String>? _before;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _invite() async {
    if (!await readyToShare(context, ref) || !mounted) return;
    setState(() => _busy = true);
    final space = await tryShare(
      context,
      () => ref
          .read(sharingProvider)
          .makeWatchers(
            name: _name.text.trim(),
            routines: [..._chosen],
            today: ref.read(todayProvider),
          ),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (space == null) return;
    context.go('/people');
    unawaited(context.push('/people/planinvite?id=$space'));
  }

  Future<void> _save(Plan plan) async {
    setState(() => _busy = true);
    final store = ref.read(routineStoreProvider);
    final today = ref.read(todayProvider);
    final own = await ref.read(ownSpaceProvider.future);
    for (final id in _chosen.difference(_before!)) {
      await store.moveTo(id, plan.id, today: today);
    }
    for (final id in _before!.difference(_chosen)) {
      await store.moveTo(id, own, today: today);
    }
    if (!mounted) return;
    showNotice(context, AppText.of(context).saved);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final id = widget.id;
    final plan = id == null ? null : ref.watch(planProvider(id));
    final own = ref.watch(ownSpaceProvider).value;
    // A routine is in one shared plan at most.
    final routines = [
      for (final routine
          in ref.watch(todayRoutinesProvider).value ?? const <RoutineDays>[])
        if (!routine.isArchived &&
            (routine.spaceId == own || routine.spaceId == id))
          routine,
    ];
    if (id != null && _before == null && routines.isNotEmpty) {
      _before = {
        for (final routine in routines)
          if (routine.spaceId == id) routine.id,
      };
      _chosen.addAll(_before!);
    }
    return AppPage(
      title: plan == null ? text.letSomeoneSeeMyDay : text.changeWhatTheySee,
      subtitle: plan == null ? null : helpersOf(text, plan),
      buttons: [
        if (id == null)
          FilledWideButton(
            label: text.makeTheInvite,
            onTap: _busy || _name.text.trim().isEmpty ? null : _invite,
          )
        else
          FilledWideButton(
            label: text.save,
            onTap: _busy || plan == null || _before == null
                ? null
                : () => _save(plan),
          ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          if (id == null)
            AppField(
              label: text.theirName,
              controller: _name,
              maxLength: PeopleStore.maxName,
              onChanged: (_) => setState(() {}),
            ),
          SectionTitle(text.whatShouldTheySee),
          RowGroup([
            RowEntry(
              icon: AppIcon.heart,
              title: text.dailyUpdateWhenYouSend,
              isInfo: true,
            ),
          ]),
          if (routines.isNotEmpty) ...[
            SectionTitle(text.alsoTheseRoutines),
            RowGroup([
              for (final routine in routines)
                RowEntry.check(
                  dot: fillOf(routine.colour),
                  title: routine.title,
                  isOn: _chosen.contains(routine.id),
                  onTap: () => setState(
                    () => _chosen.contains(routine.id)
                        ? _chosen.remove(routine.id)
                        : _chosen.add(routine.id),
                  ),
                ),
            ]),
            Quiet(text.sharedFromTodayOn),
          ],
        ],
      ),
    );
  }
}
