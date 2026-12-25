import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/note_box.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/data/update_store.dart';
import 'package:daytwine/domain/daily_card.dart';
import 'package:daytwine/features/people/widgets.dart';
import 'package:daytwine/features/reminders/allow_reminders.dart';
import 'package:daytwine/features/routine/draft_words.dart';
import 'package:daytwine/features/updates/day_card.dart';
import 'package:daytwine/features/updates/my_update_screens.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The cards of everyone, and this person's own (`cards`, U8).
class CardsScreen extends ConsumerStatefulWidget {
  const CardsScreen({super.key});

  @override
  ConsumerState<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends ConsumerState<CardsScreen> {
  static const _page = 20;
  bool _isMine = false;
  int _shown = _page;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final all = [
      for (final update
          in ref.watch(updatesProvider).value ?? const <DailyUpdate>[])
        if (update.isMine == _isMine) update,
    ];
    // My own day is one card, no matter how many people got it.
    final byDay = <Object, List<DailyUpdate>>{};
    for (final update in all) {
      byDay.putIfAbsent(_isMine ? update.day : update, () => []).add(update);
    }
    final cards = [...byDay.values];
    return AppPage(
      title: text.dailyUpdates,
      actions: [
        (
          icon: AppIcon.settings,
          label: text.settings,
          onTap: () => context.push('/updates/auto'),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          SegmentRow<bool>(
            choices: [(false, text.fromOthers), (true, text.fromMe)],
            selected: _isMine,
            onSelect: (mine) => setState(() {
              _isMine = mine;
              _shown = _page;
            }),
          ),
          if (cards.isEmpty) BigSentence(text.noUpdatesYet),
          for (final card in cards.take(_shown))
            UpdateCard(
              key: ValueKey((card.first.space, card.first.day)),
              card,
              onTap: () => context.push(
                _isMine
                    ? '/updates/cardmine?day=${card.first.day}'
                    : '/updates/card?space=${card.first.space}'
                          '&day=${card.first.day}',
              ),
            ),
          if (cards.length > _shown)
            OutlineWideButton(
              label: text.earlier,
              onTap: () => setState(() => _shown += _page),
            ),
          Quiet(text.oneUpdateADayAndOneReply),
        ],
      ),
    );
  }
}

/// When the update goes, to whom, and what is in it (`auto`, U4, U5).
class UpdateSettingsScreen extends ConsumerWidget {
  const UpdateSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final words = DraftWords.of(context);
    final choices =
        ref.watch(updateChoicesProvider).value ?? const UpdateChoices();
    final store = ref.read(updateStoreProvider);
    final readers = canReceive(ref.watch(plansProvider).value ?? const []);
    void include(CardChoices Function(CardChoices now) change) =>
        unawaited(store.change((now) => now.copyWith(card: change(now.card))));
    final card = choices.card;
    return AppPage(
      title: text.dailyUpdates,
      subtitle: text.whatYouSendAboutYourDay,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          RowGroup([
            RowEntry.toggle(
              icon: AppIcon.send,
              title: text.sendByItselfEveryDay,
              detail: choices.isAuto
                  ? text.atTimeFromThisPhone(
                      words.clock(
                        choices.sendsAt(
                          ref.watch(currentSettingsProvider).bedtime,
                        ),
                      ),
                    )
                  : text.youPressSendYourself,
              isOn: choices.isAuto,
              onTap: () => store.setAuto(
                isOn: !choices.isAuto,
                today: ref.read(todayProvider),
              ),
            ),
            RowEntry.toggle(
              icon: AppIcon.bell,
              title: text.showMeFirst,
              detail: text.aReminderLetsYouCheckItBefore,
              isOn: choices.showFirst,
              onTap: () async {
                final isOn = !choices.showFirst;
                await store.change((now) => now.copyWith(showFirst: isOn));
                if (isOn && context.mounted) {
                  await askForReminders(context, ref, exact: false);
                }
              },
            ),
          ]),
          if (choices.isAuto) ...[
            SectionTitle(text.time),
            ChipRow([
              for (final at in const [20 * 60, 21 * 60, 22 * 60, null])
                (
                  label: at == null ? text.bedtime : words.clock(at),
                  selected: choices.at == at,
                  onTap: () =>
                      store.change((now) => now.copyWith(at: () => at)),
                ),
            ]),
            if (choices.showFirst) Quiet(text.updateGoesLater),
            NoteBox(icon: AppIcon.clock, text: text.yourPhoneSendsItIfThePhone),
          ],
          SectionTitle(text.sendTo),
          if (readers.isEmpty) ...[
            Quiet(text.nobodyGetsUpdatesYet),
            OutlineWideButton(
              label: text.letSomeoneSeeMyDay,
              onTap: () => context.push('/people/share'),
            ),
          ] else ...[
            const SendTo(),
            if (!readers.any((p) => choices.to.contains(p.id)))
              Quiet(text.chooseWhoGetsIt),
          ],
          SectionTitle(text.include),
          RowGroup([
            RowEntry.toggle(
              title: text.whatIFinished,
              isOn: card.finished,
              onTap: () => include((c) => c.copyWith(finished: !c.finished)),
            ),
            RowEntry.toggle(
              title: text.whatIMissed,
              isOn: card.missed,
              onTap: () => include((c) => c.copyWith(missed: !c.missed)),
            ),
            RowEntry.toggle(
              title: text.myReasons,
              isOn: card.reasons,
              onTap: () => include((c) => c.copyWith(reasons: !c.reasons)),
            ),
            RowEntry.toggle(
              title: text.moodAndNote,
              isOn: card.mood,
              onTap: () => include((c) => c.copyWith(mood: !c.mood)),
            ),
            RowEntry.toggle(
              title: text.prayers,
              detail: text.offUnlessYouChooseIt,
              isOn: card.prayers,
              onTap: () => include((c) => c.copyWith(prayers: !c.prayers)),
            ),
          ]),
          OutlineWideButton(
            label: text.previewAnUpdate,
            onTap: () => context.push('/updates/preview'),
          ),
        ],
      ),
    );
  }
}
