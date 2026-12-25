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
import 'package:daytwine/core/named_zone.dart';
import 'package:daytwine/data/people_store.dart';
import 'package:daytwine/data/remote/sharing.dart';
import 'package:daytwine/domain/invite_code.dart';
import 'package:daytwine/domain/local_time.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:daytwine/features/people/people_providers.dart';
import 'package:daytwine/features/people/people_screen.dart';
import 'package:daytwine/features/people/widgets.dart';
import 'package:daytwine/features/routine/draft_words.dart';
import 'package:daytwine/features/today/today_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Types or receives a code (`code`, S2). A link opens it with the code in it.
class CodeScreen extends ConsumerStatefulWidget {
  const CodeScreen({this.code, super.key});

  final String? code;

  @override
  ConsumerState<CodeScreen> createState() => _CodeScreenState();
}

class _CodeScreenState extends ConsumerState<CodeScreen> {
  late final _typed = TextEditingController(
    text: InviteCode.pretty(InviteCode.tryParse(widget.code ?? '') ?? ''),
  );
  bool _busy = false;

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  Future<void> _continue(String code) async {
    if (!await readyToShare(context, ref) || !mounted) return;
    setState(() => _busy = true);
    final invitation = await tryShare(
      context,
      () => ref.read(sharingProvider).look(code),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (invitation == null) return;
    await context.push('/people/accept', extra: invitation);
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final code = InviteCode.tryParse(_typed.text);
    return AppPage(
      title: text.iHaveAnInvite,
      home: '/people',
      buttons: [
        FilledWideButton(
          label: text.continueLabel,
          onTap: code == null || _busy ? null : () => _continue(code),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          AppField(
            label: text.inviteCode,
            controller: _typed,
            // An example of how a code looks.
            hint: 'ABCD-EFGH-JK',
            maxLength: 120,
            onChanged: (_) => setState(() {}),
          ),
          Quiet(text.orPointYourPhoneCameraAtThe),
          NoteBox(
            icon: AppIcon.lock,
            text: text.youWillSeeEverythingBeforeYouAccept,
          ),
        ],
      ),
    );
  }
}

/// Everything about an invite before a yes (`accept`, S2).
class AcceptScreen extends ConsumerStatefulWidget {
  const AcceptScreen(this.invitation, {super.key});

  final Invitation invitation;

  @override
  ConsumerState<AcceptScreen> createState() => _AcceptScreenState();
}

class _AcceptScreenState extends ConsumerState<AcceptScreen> {
  late final Set<String> _chosen = {
    for (final routine in widget.invitation.routines) routine.id,
  };
  bool _busy = false;

  Invitation get _invitation => widget.invitation;
  bool get _isMine => _invitation.role == PlanRole.doer;

  Future<void> _accept() async {
    setState(() => _busy = true);
    final done = await tryShare(context, () async {
      await ref
          .read(sharingProvider)
          .join(_invitation, chosen: _chosen, today: ref.read(todayProvider));
      return true;
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (done == null) return;
    final text = AppText.of(context);
    showNotice(
      context,
      _isMine
          ? text.addedNameCanSee(_invitation.from)
          : text.joinedName(_invitation.from),
    );
    context.go(_isMine ? '/today' : '/people');
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final words = DraftWords.of(context);
    final from = _invitation.from;
    final zoneName = _invitation.zone;
    final zone = zoneName == null
        ? ref.watch(phoneZoneProvider)
        : NamedZone(zoneName);
    final now = ref.watch(nowProvider);
    final theirMinute = minutesInto(dayAt(now, zone), now, zone);
    final myMinute = ref.watch(minuteOfDayProvider);
    String at(String place, int minute) => place.isEmpty
        ? words.clock(minute)
        : text.placeAndTime(place, words.clock(minute));
    return AppPage(
      title: _isMine
          ? text.madeAPlanForYou(from)
          : _invitation.role == PlanRole.parent
          ? text.parentOfName(from, _invitation.to)
          : text.wantsToShareWithYou(from),
      banner: TwoSkies([
        (
          sky: ref.watch(skyProvider),
          name: text.you2,
          detail: at(myPlace(ref, text), myMinute),
          part: 1,
        ),
        (
          sky: skyAt(theirMinute),
          name: from,
          detail: at(
            zoneName == null ? '' : placeOfZone(ref, text, zoneName),
            theirMinute,
          ),
          part: 1,
        ),
      ]),
      buttons: [
        FilledWideButton(
          label: _isMine ? text.acceptThese : text.accept,
          onTap: _busy || (_isMine && _chosen.isEmpty) ? null : _accept,
        ),
        OutlineWideButton(
          label: text.noThanks,
          outlined: false,
          onTap: () => context.go('/people'),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          if (_invitation.note.isNotEmpty) Quiet(text.quoted(_invitation.note)),
          if (_invitation.isForBoth) Quiet(text.bothSeeEachOther(from)),
          if (_isMine) ...[
            SectionTitle(text.chooseWhatYouWant),
            RowGroup([
              for (final routine in _invitation.routines)
                RowEntry.check(
                  dot: fillOf(routine.colour),
                  title: routine.title,
                  detail: words.summary(routine.draft),
                  isOn: _chosen.contains(routine.id),
                  onTap: () => setState(
                    () => _chosen.contains(routine.id)
                        ? _chosen.remove(routine.id)
                        : _chosen.add(routine.id),
                  ),
                ),
            ]),
            SectionTitle(text.nameWillSee(from)),
            RowGroup([
              RowEntry(
                icon: AppIcon.star,
                title: text.theseRoutinesAndTheirTimes,
                isInfo: true,
              ),
              RowEntry(
                icon: AppIcon.heart,
                title: text.yourDailyUpdateIfYouSendIt,
                isInfo: true,
              ),
            ]),
            SectionTitle(text.nameWillNotSee(from)),
            RowGroup([
              RowEntry(
                icon: AppIcon.lock,
                title: text.anythingElseInYourApp,
                isInfo: true,
              ),
              RowEntry(
                icon: AppIcon.lock,
                title: text.yourLocationOrYourPhoneUse,
                isInfo: true,
              ),
            ]),
          ] else ...[
            SectionTitle(text.youWillSee),
            RowGroup([
              for (final routine in _invitation.routines)
                RowEntry(
                  dot: fillOf(routine.colour),
                  title: routine.title,
                  detail: words.summary(routine.draft),
                  isInfo: true,
                ),
              if (_invitation.role != PlanRole.parent)
                RowEntry(
                  icon: AppIcon.heart,
                  title: text.theirUpdateIfSent,
                  isInfo: true,
                ),
            ]),
          ],
          Quiet(text.youCanPauseOrLeaveAtAny),
        ],
      ),
    );
  }
}

/// A routine that someone suggested (`suggested`, S3).
class SuggestedScreen extends ConsumerWidget {
  const SuggestedScreen(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final words = DraftWords.of(context);
    final all = ref.watch(suggestedProvider).value;
    final routine = all?.where((r) => r.id == id).firstOrNull;
    final draft = ref.watch(_draftProvider(id)).value;
    if (routine == null || draft == null) {
      return AppPage(
        title: text.suggestedLabel,
        child: all != null && routine == null
            ? Quiet(text.suggestionIsGone)
            : const SizedBox.shrink(),
      );
    }
    final plans = ref.watch(plansProvider).value ?? const [];
    final name = nameOf(plans, routine.spaceId, routine.createdBy);
    final plan = plans.where((p) => p.id == routine.spaceId).firstOrNull;
    final others = [
      for (final helper in plan?.helpers ?? const <Member>[])
        if (helper.uid != routine.createdBy) helper.name,
    ];
    final store = ref.read(routineStoreProvider);
    return AppPage(
      title: text.nameSuggested(name),
      buttons: [
        FilledWideButton(
          label: text.addToMyDay,
          onTap: () async {
            await store.accept(id, today: ref.read(todayProvider));
            if (!context.mounted) return;
            showNotice(context, text.addedToYourDay);
            context.go('/today');
          },
        ),
        OutlineWideButton(
          label: text.changeItFirst,
          onTap: () => context.push('/today/edit?id=$id&suggested=1'),
        ),
        OutlineWideButton(
          label: text.notForMe,
          outlined: false,
          onTap: () async {
            await store.decline(id);
            if (context.mounted) context.pop();
          },
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          BigSentence(draft.name),
          if (routine.why case final why? when why.isNotEmpty)
            Quiet(text.quoted(why)),
          RowGroup([
            RowEntry(
              icon: AppIcon.clock,
              title: text.time,
              detail: words.summary(draft),
              isInfo: true,
            ),
            RowEntry(
              icon: AppIcon.lock,
              title: text.whoSeesIt,
              detail: text.onlyYouAndName(
                [name, ...others].join(text.listComma),
              ),
              isInfo: true,
            ),
          ]),
        ],
      ),
    );
  }
}

// The type of a family is long and says nothing new.
// ignore: specify_nonobvious_property_types
final _draftProvider = FutureProvider.autoDispose.family<RoutineDraft, String>((
  ref,
  id,
) async {
  ref.watch(suggestedProvider);
  final saved = await ref
      .watch(routineStoreProvider)
      .read(id, today: ref.watch(todayProvider));
  return saved.draft;
});
