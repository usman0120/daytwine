import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/note_box.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/data/people_store.dart';
import 'package:daytwine/domain/invite_code.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:daytwine/features/people/people_providers.dart';
import 'package:daytwine/features/people/plan_draft.dart';
import 'package:daytwine/features/people/widgets.dart';
import 'package:daytwine/features/routine/draft_words.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr/qr.dart';

/// Whole days until an invite ends, at least one.
int daysLeft(Invite invite, DateTime now) =>
    (invite.expiresAt.difference(now).inHours / 24).ceil().clamp(1, 7);

/// The code, the link and a short message (`planinvite`, S2).
class PlanInviteScreen extends ConsumerStatefulWidget {
  const PlanInviteScreen(this.id, {super.key});

  final String id;

  @override
  ConsumerState<PlanInviteScreen> createState() => _PlanInviteScreenState();
}

class _PlanInviteScreenState extends ConsumerState<PlanInviteScreen> {
  final _note = TextEditingController();
  String? _sent;
  bool _busy = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  /// The message is a part of the invite, so it goes up first.
  Future<bool> _keepNote() async {
    final words = _note.text.trim();
    if (words == _sent) return true;
    setState(() => _busy = true);
    final done = await tryShare(context, () async {
      await ref.read(sharingProvider).renewInvite(widget.id, note: words);
      return true;
    });
    if (mounted) setState(() => _busy = false);
    if (done ?? false) _sent = words;
    return done ?? false;
  }

  String _words(AppText text, Invite invite) => text.inviteWithCode(
    '${InviteCode.link(invite.code)}',
    InviteCode.pretty(invite.code),
  );

  Future<void> _send(Invite invite) async {
    final text = AppText.of(context);
    if (!await _keepNote() || !mounted) return;
    final words = [
      if (_note.text.trim().isNotEmpty) _note.text.trim(),
      _words(text, invite),
    ].join('\n');
    if (!await ref.read(phoneProvider).shareText(words) && mounted) {
      showNotice(context, text.couldNotOpenLink);
    }
  }

  Future<void> _copy(Invite invite) async {
    final text = AppText.of(context);
    if (!await _keepNote()) return;
    await Clipboard.setData(
      ClipboardData(text: '${InviteCode.link(invite.code)}'),
    );
    if (mounted) showNotice(context, text.linkCopied);
  }

  Future<void> _done() async {
    if (!await _keepNote() || !mounted) return;
    final plan = ref.read(planProvider(widget.id));
    if (plan?.isChild ?? false) return context.pop();
    context.pushReplacement('/people/planpending?id=${widget.id}');
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final plan = ref.watch(planProvider(widget.id));
    final invite = plan?.invite;
    if (plan == null || invite == null) {
      return AppPage(
        title: text.inviteName(plan?.name ?? ''),
        child: const SizedBox.shrink(),
      );
    }
    if (_sent == null) _note.text = _sent = invite.note;
    return AppPage(
      title: plan.isChild ? text.addAnotherParent : text.inviteName(plan.name),
      subtitle: plan.role == PlanRole.helper ? text.stepOf(4, 4) : null,
      buttons: [
        OutlineWideButton(
          label: text.done2,
          outlined: false,
          onTap: _busy ? null : _done,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          _CodeCard(
            invite.code,
            text.worksOnceEndsIn(daysLeft(invite, ref.watch(nowProvider))),
          ),
          AppField(
            label: text.addAShortMessage,
            controller: _note,
            hint: text.iMadeThisForYouTryIt,
            maxLength: 140,
            lines: null,
            onChanged: (_) {},
          ),
          FilledWideButton(
            label: text.sendTheLink,
            onTap: _busy ? null : () => _send(invite),
          ),
          OutlineWideButton(
            label: text.copyTheLink,
            onTap: _busy ? null : () => _copy(invite),
          ),
        ],
      ),
    );
  }
}

/// White in every theme, so a camera can read it.
class _CodeCard extends StatelessWidget {
  const _CodeCard(this.code, this.detail);

  static const _ink = Color(0xFF14283A);

  final String code;
  final String detail;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      spacing: 10,
      children: [
        Semantics(
          image: true,
          label: AppText.of(context).inviteQrCode,
          child: CustomPaint(
            size: const Size.square(168),
            painter: _QrPainter('${InviteCode.link(code)}'),
          ),
        ),
        FittedBox(
          child: Text(
            InviteCode.pretty(code),
            textDirection: TextDirection.ltr,
            style: context.sizes.sheetTitle.copyWith(
              fontSize: 24,
              letterSpacing: 3,
              color: _ink,
            ),
          ),
        ),
        Text(
          detail,
          textAlign: TextAlign.center,
          style: context.sizes.detail.copyWith(color: const Color(0xFF4C6072)),
        ),
      ],
    ),
  );
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.link)
    : _image = QrImage(QrCode(payload: QrPayload.fromString(link)));

  final String link;
  final QrImage _image;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / _image.moduleCount;
    final squares = Path();
    for (var row = 0; row < _image.moduleCount; row++) {
      for (var column = 0; column < _image.moduleCount; column++) {
        if (!_image.isDark(row, column)) continue;
        squares.addRect(Rect.fromLTWH(column * cell, row * cell, cell, cell));
      }
    }
    canvas.drawPath(
      squares,
      Paint()
        ..color = _CodeCard._ink
        ..isAntiAlias = false,
    );
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.link != link;
}

/// A plan that nobody accepted yet (`planpending`).
class PlanPendingScreen extends ConsumerStatefulWidget {
  const PlanPendingScreen(this.id, {super.key});

  final String id;

  @override
  ConsumerState<PlanPendingScreen> createState() => _PlanPendingScreenState();
}

class _PlanPendingScreenState extends ConsumerState<PlanPendingScreen> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() work) async {
    setState(() => _busy = true);
    await work();
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _change(Plan plan) async {
    await ref.read(planDraftProvider.notifier).open(plan);
    if (mounted) await context.push('/people/planpick');
  }

  Future<void> _invite(Plan plan) => _run(() async {
    final code = await tryShare(
      context,
      () => ref
          .read(sharingProvider)
          .invite(plan.id, note: plan.invite?.note ?? ''),
    );
    if (code != null && mounted) {
      await context.push('/people/planinvite?id=${plan.id}');
    }
  });

  Future<void> _cancel(Plan plan) async {
    final text = AppText.of(context);
    if (!await askToEnd(context, yes: text.cancelTheInvite, isEnd: false)) {
      return;
    }
    await _run(() async {
      final done = await tryShare(context, () async {
        await ref.read(sharingProvider).cancel(plan.id);
        return true;
      });
      if (done == null || !mounted) return;
      showNotice(context, text.inviteCancelled);
      context.go('/people');
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final words = DraftWords.of(context);
    final plan = ref.watch(planProvider(widget.id));
    if (plan == null) {
      return AppPage(title: '', child: Quiet(text.planIsGone));
    }
    final invite = plan.invite;
    final now = ref.watch(nowProvider);
    final isOpen = invite != null && invite.expiresAt.isAfter(now);
    final isMine = plan.role == PlanRole.doer;
    return AppPage(
      title: text.planFor(plan.name),
      subtitle: text.waitingForAnAnswer,
      buttons: [
        OutlineWideButton(
          label: text.backToPeople,
          onTap: () => context.go('/people'),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          if (!isMine)
            NoteBox(
              icon: AppIcon.lock,
              text: text.nothingIsTrackedUntilTheyAccept,
            ),
          if (ref.watch(_waitingProvider(plan.id)).value case final drafts?
              when drafts.isNotEmpty)
            RowGroup([
              for (final draft in drafts)
                RowEntry(
                  dot: fillOf(draft.colour),
                  title: draft.name,
                  detail: words.summary(draft),
                  value: isMine ? null : text.suggestedLabel,
                  isInfo: true,
                ),
            ]),
          RowGroup([
            if (isOpen)
              RowEntry(
                icon: AppIcon.link,
                title: text.showTheInviteAgain,
                detail: text.endsInDays(daysLeft(invite, now)),
                onTap: () => context.push('/people/planinvite?id=${plan.id}'),
              )
            else
              RowEntry(
                icon: AppIcon.link,
                title: text.makeANewInvite,
                detail: text.theInviteEnded,
                onTap: _busy ? null : () => _invite(plan),
              ),
            if (!isMine && isOpen)
              RowEntry(
                icon: AppIcon.edit,
                title: text.changeThePlan,
                detail: text.beforeTheyAccept,
                onTap: _busy ? null : () => _change(plan),
              ),
            RowEntry(
              icon: AppIcon.archive,
              title: text.cancelTheInvite,
              detail: text.theLinkStopsWorking,
              danger: true,
              onTap: _busy ? null : () => _cancel(plan),
            ),
          ]),
        ],
      ),
    );
  }
}

// The type of a family is long and says nothing new.
// ignore: specify_nonobvious_property_types
final _waitingProvider = FutureProvider.autoDispose
    .family<List<RoutineDraft>, String>((ref, id) async {
      final plan = ref.watch(planProvider(id));
      final today = ref.watch(todayProvider);
      final store = ref.watch(routineStoreProvider);
      return [
        for (final routine in await store.ofPlan(
          id,
          status: plan?.role == PlanRole.doer ? 'active' : 'proposed',
        ))
          (await store.read(routine, today: today)).draft,
      ];
    });
