import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/note_box.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/data/database/app_database.dart' show BlockedRow;
import 'package:daytwine/data/people_store.dart';
import 'package:daytwine/domain/local_time.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:daytwine/features/people/people_providers.dart';
import 'package:daytwine/features/people/plan_settings_screen.dart';
import 'package:daytwine/features/people/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Everyone who sees something of this person, with what and since when
/// (`safe`, S7).
class WhoSeesScreen extends ConsumerWidget {
  const WhoSeesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final plans = [...?ref.watch(plansProvider).value?.readers];
    return AppPage(
      title: text.whoCanSeeMyDay,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          if (plans.isEmpty) Quiet(text.nobodySeesMyDay),
          for (final plan in plans) ...[
            SectionTitle(helpersOf(text, plan)),
            RowGroup(_rows(context, ref, plan)),
            if (plan.isPaused) Quiet(text.heldUntilYouShareAgain),
          ],
          SectionTitle(text.safety),
          RowGroup([
            RowEntry(
              icon: AppIcon.warning,
              title: text.reportOrBlock,
              detail: text.weNeverTellThem,
              onTap: () => context.push('/people/safereport'),
            ),
          ]),
          NoteBox(icon: AppIcon.lock, text: text.noOneCanBeAddedHereWithout),
        ],
      ),
    );
  }

  List<RowEntry> _rows(BuildContext context, WidgetRef ref, Plan plan) {
    final text = AppText.of(context);
    final people = ref.read(peopleStoreProvider);
    final drafts =
        ref.watch(planDraftsProvider(plan.id)).value ??
        const <({String id, RoutineDraft draft})>[];
    final since = plan.helpers.map((h) => h.since).nonNulls.firstOrNull;
    return [
      RowEntry(
        icon: AppIcon.heart,
        title: text.sees,
        detail: drafts.isEmpty
            ? text.dailyUpdateOnly
            : drafts.map((d) => d.draft.name).join(text.listComma),
        isInfo: true,
      ),
      if (since != null)
        RowEntry(
          icon: AppIcon.calendar,
          title: text.since,
          value: dateText(text, dayAt(since, ref.watch(phoneZoneProvider))),
          isInfo: true,
        ),
      RowEntry(
        icon: AppIcon.edit,
        title: text.changeWhatTheySee,
        onTap: () => context.push('/people/share?id=${plan.id}'),
      ),
      if (plan.isPaused)
        RowEntry(
          icon: AppIcon.play,
          title: text.shareAgain,
          onTap: () async {
            await people.setPaused(plan.id, isOn: false);
            if (context.mounted) showNotice(context, text.sharingIsOnAgain);
          },
        )
      else
        RowEntry(
          icon: AppIcon.pause,
          title: text.pauseSharing,
          detail: text.nothingNewIsSent,
          onTap: () async {
            await people.setPaused(plan.id, isOn: true);
            if (context.mounted) showNotice(context, text.sharingPaused);
          },
        ),
      for (final helper in plan.helpers)
        RowEntry(
          icon: AppIcon.signOut,
          title: text.removeName(helper.name),
          detail: text.theyLoseAccess,
          danger: true,
          onTap: () async {
            if (!await askToEnd(context, yes: text.yesEndIt)) return;
            await people.remove(plan.id, helper.uid);
            if (context.mounted) showNotice(context, text.planEnded);
          },
        ),
    ];
  }
}

final StreamProvider<List<BlockedRow>> _blockedProvider =
    StreamProvider.autoDispose<List<BlockedRow>>(
      (ref) => ref.watch(peopleStoreProvider).watchBlocked(),
    );

typedef _Person = ({String uid, String name, String space});

/// Blocks someone, and tells us what is wrong if the person wants to
/// (`safereport`, X4).
class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({this.space, this.uid, super.key});

  /// Already chosen, when it was opened from someone's page.
  final String? space;
  final String? uid;

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  static const _maxWords = 500;
  final _words = TextEditingController();
  late String? _uid = widget.uid;
  ReportReason? _reason;

  @override
  void dispose() {
    _words.dispose();
    super.dispose();
  }

  List<_Person> get _people {
    final found = <String, _Person>{};
    for (final plan in ref.watch(plansProvider).value ?? const <Plan>[]) {
      if (plan.doerUid case final uid? when plan.role != PlanRole.doer) {
        found[uid] ??= (uid: uid, name: plan.name, space: plan.id);
      }
      for (final helper in plan.helpers) {
        // Another helper of the same person is not someone to report here.
        if (plan.role != PlanRole.doer) continue;
        found[helper.uid] ??= (
          uid: helper.uid,
          name: helper.name,
          space: plan.id,
        );
      }
    }
    return [...found.values];
  }

  Future<void> _block(_Person person, {required bool reports}) async {
    final people = ref.read(peopleStoreProvider);
    if (reports) {
      await people.report(
        about: person.uid,
        space: person.space,
        reason: _reason!,
        words: _words.text.trim(),
      );
    }
    await people.block(person.uid, person.name);
    if (!mounted) return;
    showNotice(context, AppText.of(context).blockedTheyCanNoLongerSeeYour);
    context.go('/people');
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final people = _people;
    final person = people.length == 1 && _uid == null
        ? people.single
        : people.where((p) => p.uid == _uid).firstOrNull;
    final blocked = ref.watch(_blockedProvider).value ?? const [];
    return AppPage(
      title: text.reportOrBlock,
      buttons: [
        if (people.isNotEmpty) ...[
          FilledWideButton(
            label: text.blockAndReport,
            onTap: person == null || _reason == null
                ? null
                : () => _block(person, reports: true),
          ),
          OutlineWideButton(
            label: text.onlyBlock,
            onTap: person == null ? null : () => _block(person, reports: false),
          ),
        ],
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          if (people.isEmpty)
            Quiet(text.nobodyToReport)
          else ...[
            SectionTitle(text.whoIsItAbout),
            RowGroup([
              for (final one in people)
                RowEntry.check(
                  title: one.name,
                  isOn: one.uid == person?.uid,
                  onTap: () => setState(() => _uid = one.uid),
                ),
            ]),
            SectionTitle(text.whatIsWrong),
            RowGroup([
              for (final (reason, label) in [
                (ReportReason.unkind, text.unkindOrThreateningWords),
                (ReportReason.pressure, text.pressureToShareOrLogThings),
                (ReportReason.unknownPerson, text.iDoNotKnowThisPerson),
                (ReportReason.other, text.somethingElse),
              ])
                RowEntry.check(
                  title: label,
                  isOn: reason == _reason,
                  onTap: () => setState(() => _reason = reason),
                ),
            ]),
            AppField(
              label: text.tellUsMoreOptional,
              controller: _words,
              hint: text.onlyOurSupportSeesThis,
              maxLength: _maxWords,
              lines: null,
              onChanged: (_) {},
            ),
          ],
          NoteBox(
            icon: AppIcon.warning,
            text: text.ifYouAreInDangerContactLocal,
          ),
          if (blocked.isNotEmpty) ...[
            SectionTitle(text.blockedPeople),
            RowGroup([
              for (final row in blocked)
                RowEntry(
                  icon: AppIcon.person,
                  title: row.name ?? '',
                  value: text.unblock,
                  onTap: () async {
                    await ref.read(peopleStoreProvider).unblock(row.uid);
                    if (context.mounted) showNotice(context, text.unblocked);
                  },
                ),
            ]),
          ],
        ],
      ),
    );
  }
}
