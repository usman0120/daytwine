import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/data/database/app_database.dart' show RoutineRow;
import 'package:daytwine/data/inbox_store.dart';
import 'package:daytwine/data/people_store.dart';
import 'package:daytwine/data/update_store.dart';
import 'package:daytwine/domain/kind_word.dart';
import 'package:daytwine/domain/local_time.dart';
import 'package:daytwine/features/child/child_day.dart';
import 'package:daytwine/features/people/kind_sheet.dart';
import 'package:daytwine/features/people/people_providers.dart';
import 'package:daytwine/features/people/people_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

// The type of a family is long and says nothing new.
// ignore: specify_nonobvious_property_types
final _routineProvider = StreamProvider.autoDispose.family<RoutineRow?, String>(
  (ref, id) => ref.watch(routineStoreProvider).watchRow(id),
);

/// Updates, replies, suggestions and the week (`inbox`).
class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key});

  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen> {
  /// What was new when it was first seen here. It stays under "New" until the
  /// page is left.
  final _fresh = <String>{};

  @override
  void initState() {
    super.initState();
    ref.listenManual(inboxProvider, fireImmediately: true, (_, entries) {
      final fresh = [
        for (final entry in entries.value ?? const <InboxEntry>[])
          if (entry.isNew) entry.id,
      ];
      if (fresh.isEmpty) return;
      _fresh.addAll(fresh);
      unawaited(
        Future.microtask(() => ref.read(inboxStoreProvider).markRead()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final entries = ref.watch(inboxProvider).value;
    final (fresh, earlier) = (<RowEntry>[], <RowEntry>[]);
    for (final entry in entries ?? const <InboxEntry>[]) {
      final row = _row(text, entry);
      if (row != null) (_fresh.contains(entry.id) ? fresh : earlier).add(row);
    }
    return AppPage(
      title: text.notifications,
      child: entries == null
          ? const SizedBox.shrink()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Sizes.gap,
              children: [
                if (fresh.isEmpty && earlier.isEmpty) ...[
                  Text(
                    text.nothingNew,
                    style: context.sizes.bigSentence.copyWith(
                      color: context.palette.text,
                    ),
                  ),
                  Text(
                    text.nothingNewWhy,
                    style: context.sizes.body.copyWith(
                      color: context.palette.quiet,
                    ),
                  ),
                ],
                if (fresh.isNotEmpty) ...[
                  SectionTitle(text.newOnes),
                  RowGroup(fresh),
                ],
                if (earlier.isNotEmpty) ...[
                  SectionTitle(text.earlier),
                  RowGroup(earlier),
                ],
              ],
            ),
    );
  }

  RowEntry? _row(AppText text, InboxEntry entry) => switch (entry.kind) {
    InboxKind.recap => RowEntry(
      icon: AppIcon.chart,
      title: text.yourWeekIsReady,
      detail: text.seeHowItWent,
      value: _when(text, entry.at),
      onTap: () => context.push('/calendar/recap?from=${entry.ref}'),
    ),
    _ => _fromPeople(text, entry),
  };

  /// What came from someone else. Null when the plan has ended since.
  RowEntry? _fromPeople(AppText text, InboxEntry entry) {
    final plans = ref.watch(plansProvider).value ?? const <Plan>[];
    final plan = plans.where((p) => p.id == entry.spaceId).firstOrNull;
    final about = entry.ref;
    if (plan == null || about == null) return null;
    final value = _when(text, entry.at);
    RowEntry row(AppIcon icon, String title, String detail, String page) =>
        RowEntry(
          icon: icon,
          title: title,
          detail: detail,
          value: value,
          onTap: () => context.push(page),
        );
    switch (entry.kind) {
      case InboxKind.update:
        final update = _update(plan.id, about);
        if (update == null) return null;
        final card = update.card;
        final done = card.total > 0
            ? text.ofDone(card.done, card.total)
            : text.done5(numberText(text, card.done.toDouble()));
        return row(
          AppIcon.heart,
          text.sentTheirDay(plan.name),
          card.note.isEmpty ? done : text.twoDetails(done, text.withANote),
          '/updates/card?space=${plan.id}&day=$about',
        );
      case InboxKind.reply:
        final uid = entry.id.split('/').last;
        final reply = _update(plan.id, about)?.replyOf(uid);
        if (reply == null) return null;
        return row(
          AppIcon.star,
          text.nameReplied(nameOf(plans, plan.id, uid)),
          [?reply.emoji, if (reply.words.isNotEmpty) reply.words].join(' '),
          '/updates/cardmine?day=$about',
        );
      case InboxKind.suggestion:
        final routine = (ref.watch(suggestedProvider).value ?? const [])
            .where((r) => r.id == about)
            .firstOrNull;
        if (routine == null) return null;
        return row(
          AppIcon.send,
          text.suggestedARoutine(nameOf(plans, plan.id, routine.createdBy)),
          routine.title,
          '/people/suggested?id=$about',
        );
      case InboxKind.changed:
        final routine = ref.watch(_routineProvider(about)).value;
        final by = routine?.changedBy;
        if (routine == null || by == null) return null;
        return row(
          AppIcon.edit,
          text.nameChangedRoutine(nameOf(plans, plan.id, by), routine.title),
          text.seeOrChangeBack,
          '/today/routine?id=$about',
        );
      case InboxKind.joined:
        return row(
          AppIcon.people,
          text.nameAccepted(nameOf(plans, plan.id, about)),
          text.youAreConnected,
          plan.role == PlanRole.doer
              ? '/people/safe'
              : '/people/person?id=${plan.id}',
        );
      case InboxKind.cheer:
        final member = plan.members.where((m) => m.uid == about).firstOrNull;
        final word = member?.word;
        if (word == null) return null;
        return RowEntry(
          icon: AppIcon.heart,
          title: text.kindWordFrom(member!.name),
          detail: '${stamps[word.stamp]} ${phraseText(text, word.phrase)}',
          value: value,
          isInfo: true,
        );
      case InboxKind.confirm:
        final waiting = ref.watch(childDayProvider(plan.id))?.waiting ?? 0;
        if (waiting == 0) return null;
        return row(
          AppIcon.star,
          text.nameNeedsConfirm(plan.name),
          text.nToConfirm(numberText(text, waiting.toDouble())),
          '/people/confirm?id=${plan.id}',
        );
      case InboxKind.recap:
        return null;
    }
  }

  DailyUpdate? _update(String space, String day) =>
      (ref.watch(updatesProvider).value ?? const <DailyUpdate>[])
          .where((u) => u.space == space && '${u.day}' == day)
          .firstOrNull;

  /// Such as "2 min", "3 hours", "Yesterday", "Sunday" or a date.
  String _when(AppText text, DateTime at) {
    final passed = ref.watch(nowProvider).difference(at);
    if (passed.inMinutes < 1) return text.justNow;
    if (passed.inHours < 1) return text.minutesAgo(passed.inMinutes);
    final today = ref.watch(todayProvider);
    final day = dayAt(
      at,
      ref.watch(phoneZoneProvider),
      dayEndsAt: ref.watch(dayEndsAtProvider),
    );
    return switch (today.daysSince(day)) {
      <= 0 => text.hoursAgo(passed.inHours),
      1 => text.yesterday,
      < 7 => fullWeekdayText(text, day),
      _ => dateText(text, day, withYear: false),
    };
  }
}
