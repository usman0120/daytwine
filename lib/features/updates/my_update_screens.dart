import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/app_sheet.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/note_box.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:daytwine/app/widgets/picture.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/data/people_store.dart';
import 'package:daytwine/data/update_store.dart';
import 'package:daytwine/domain/daily_card.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/local_time.dart';
import 'package:daytwine/features/people/people_providers.dart';
import 'package:daytwine/features/people/widgets.dart';
import 'package:daytwine/features/routine/draft_words.dart';
import 'package:daytwine/features/today/today_providers.dart';
import 'package:daytwine/features/updates/day_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The plans this person's update may go to now.
List<Plan> canReceive(Iterable<Plan> plans) => [
  for (final plan in plans.readers)
    if (!plan.isPaused) plan,
];

/// One switch for each person who may get the update.
class SendTo extends ConsumerWidget {
  const SendTo({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final to = ref.watch(updateChoicesProvider).value?.to ?? const <String>{};
    final store = ref.read(updateStoreProvider);
    return RowGroup([
      for (final plan in canReceive(ref.watch(plansProvider).value ?? const []))
        RowEntry.toggle(
          icon: AppIcon.heart,
          title: helpersOf(text, plan),
          isOn: to.contains(plan.id),
          onTap: () => store.change((now) {
            final next = {...now.to};
            if (!next.remove(plan.id)) next.add(plan.id);
            return now.copyWith(to: next);
          }),
        ),
    ]);
  }
}

// The type of a family is long and says nothing new.
// ignore: specify_nonobvious_property_types
final _cardProvider = FutureProvider.autoDispose.family<DailyCard, Day>((
  ref,
  day,
) async {
  final choices = await ref.watch(updateChoicesProvider.future);
  return await ref
      .watch(updateStoreProvider)
      .build(
        day,
        today: ref.watch(todayProvider),
        choices: choices.card,
        prayers: ref.watch(prayerClockProvider),
      );
});

/// Exactly what will be sent (`preview`, U2).
class PreviewScreen extends ConsumerStatefulWidget {
  const PreviewScreen({this.day, super.key});

  final Day? day;

  @override
  ConsumerState<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends ConsumerState<PreviewScreen> {
  late final Day _day = widget.day ?? ref.read(todayProvider);
  bool _busy = false;

  Future<void> _send(DailyCard card, List<Plan> to) async {
    setState(() => _busy = true);
    final text = AppText.of(context);
    await ref
        .read(updateStoreProvider)
        .send(_day, card, spaces: [for (final plan in to) plan.id]);
    if (!mounted) return;
    showNotice(context, text.updateSent);
    context.go('/today');
    unawaited(context.push('/updates/cardmine?day=$_day'));
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final card = ref.watch(_cardProvider(_day)).value;
    final choices = ref.watch(updateChoicesProvider).value;
    final readers = canReceive(ref.watch(plansProvider).value ?? const []);
    final to = [
      for (final plan in readers)
        if (choices?.to.contains(plan.id) ?? false) plan,
    ];
    final names = to.map((p) => helpersOf(text, p)).join(text.listComma);
    if (card == null || choices == null) {
      return AppPage(title: text.yourUpdate, child: const SizedBox.shrink());
    }
    return AppPage(
      title: text.yourUpdate,
      home: '/today',
      subtitle: to.isEmpty ? null : text.onlyWhatNamesSee(names),
      buttons: [
        if (to.isNotEmpty)
          FilledWideButton(
            label: text.sendToName(names),
            onTap: _busy || card.isEmpty ? null : () => _send(card, to),
          ),
        OutlineWideButton(
          label: text.shareAsAPicture,
          onTap: card.isEmpty
              ? null
              : () => showAppSheet<void>(
                  context,
                  title: text.shareAsAPicture,
                  builder: (context) => PictureSheet(
                    phone: ref.read(phoneProvider),
                    child: DayCard(
                      title: text.myDay,
                      day: _day,
                      card: card,
                      sky: ref.read(skyProvider),
                    ),
                  ),
                ),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          if (card.isEmpty)
            Quiet(text.nothingToSendYet)
          else
            DayCard(
              title: text.myDay,
              day: _day,
              card: card,
              sky: ref.watch(skyProvider),
            ),
          NoteBox(
            icon: AppIcon.lock,
            text: choices.card.prayers
                ? text.prayersAreIncludedBecauseYouChoseIt
                : text.prayersAreNotIncludedYouCanChange,
          ),
          if (to.isEmpty)
            if (readers.isEmpty) ...[
              Quiet(text.nobodyGetsUpdatesYet),
              OutlineWideButton(
                label: text.letSomeoneSeeMyDay,
                onTap: () => context.push('/people/share'),
              ),
            ] else ...[
              SectionTitle(text.sendTo),
              const SendTo(),
            ],
        ],
      ),
    );
  }
}

/// What was sent, who saw it, and a way to take it back (`cardmine`, U7).
class SentUpdateScreen extends ConsumerWidget {
  const SentUpdateScreen(this.day, {super.key});

  final Day day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final words = DraftWords.of(context);
    final plans = ref.watch(plansProvider).value ?? const <Plan>[];
    final all = ref.watch(updatesProvider).value;
    final updates = [
      for (final update in all ?? const <DailyUpdate>[])
        if (update.isMine && update.day == day) update,
    ];
    if (updates.isEmpty) {
      return AppPage(
        title: text.dailyUpdates,
        child: all == null ? const SizedBox.shrink() : Quiet(text.updateIsGone),
      );
    }
    final zone = ref.watch(phoneZoneProvider);
    String when(DateTime at, {bool withDay = true}) {
      final on = dayAt(at, zone);
      final time = words.clock(minutesInto(on, at, zone));
      return withDay && on != ref.watch(todayProvider)
          ? text.placeAndTime(fullWeekdayText(text, on), time)
          : time;
    }

    final names = [
      for (final update in updates)
        for (final plan in plans)
          if (plan.id == update.space && plan.helpers.isNotEmpty)
            helpersOf(text, plan),
    ].join(text.listComma);
    final now = ref.watch(nowProvider);
    final canCorrect = updates.every((u) => u.canCorrect(now));
    final sentAt = updates.map((u) => u.sentAt).nonNulls.firstOrNull;
    return AppPage(
      title: names.isEmpty ? text.myDay : text.sentToName(names),
      subtitle: switch (sentAt) {
        null => text.goesWhenOnline,
        final at when updates.first.isAuto => text.sentByItselfAt(when(at)),
        final at => when(at),
      },
      buttons: [
        if (canCorrect)
          OutlineWideButton(
            label: text.changeMyUpdate,
            onTap: () => context.push('/updates/review?day=$day'),
          ),
        OutlineWideButton(
          label: text.takeItBack,
          danger: true,
          outlined: false,
          onTap: () async {
            final store = ref.read(updateStoreProvider);
            for (final update in updates) {
              await store.takeBack(update.space, day);
            }
            if (!context.mounted) return;
            showNotice(context, text.updateRemoved);
            context.pop();
          },
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          UpdateCard(updates),
          if (updates.any((u) => u.replies.any((r) => r.seenAt != null)))
            RowGroup([
              for (final update in updates)
                for (final reply in update.replies)
                  if (reply.seenAt case final at?)
                    RowEntry(
                      icon: AppIcon.star,
                      title: text.seenByName(
                        nameOf(plans, update.space, reply.uid),
                      ),
                      value: when(at),
                      isInfo: true,
                    ),
            ]),
          Quiet(
            canCorrect ? text.youCanCorrectFor24Hours : text.the24HoursAreOver,
          ),
        ],
      ),
    );
  }
}
