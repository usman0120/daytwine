import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/emoji_row.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/data/update_store.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/kind_word.dart';
import 'package:daytwine/features/people/kind_sheet.dart';
import 'package:daytwine/features/people/people_providers.dart';
import 'package:daytwine/features/people/widgets.dart';
import 'package:daytwine/features/updates/day_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Someone's day, and one stamp with one short line (`card`, U6).
class CardScreen extends ConsumerStatefulWidget {
  const CardScreen({required this.space, required this.day, super.key});

  final String space;
  final Day day;

  @override
  ConsumerState<CardScreen> createState() => _CardScreenState();
}

class _CardScreenState extends ConsumerState<CardScreen> {
  static const _maxWords = 140;
  final _words = TextEditingController();
  late final UpdateStore _store;
  int _stamp = 0;
  bool _isChanging = false;
  bool _isFresh = false;

  @override
  void initState() {
    super.initState();
    // It is kept for when the page is left.
    _store = ref.read(updateStoreProvider);
  }

  @override
  void dispose() {
    // Told when the page is left, so a reply and "seen" go out as one write.
    unawaited(_store.seen(widget.space, widget.day));
    _words.dispose();
    super.dispose();
  }

  Future<void> _reply() async {
    await _store.reply(
      widget.space,
      widget.day,
      emoji: stamps[_stamp],
      words: _words.text,
    );
    if (!mounted) return;
    setState(() {
      _isChanging = false;
      _isFresh = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final plan = ref.watch(planProvider(widget.space));
    final all = ref.watch(updatesProvider).value;
    final update = all
        ?.where((u) => u.space == widget.space && u.day == widget.day)
        .firstOrNull;
    if (plan == null || update == null) {
      return AppPage(
        title: text.dailyUpdates,
        home: '/today',
        child: all == null ? const SizedBox.shrink() : Quiet(text.updateIsGone),
      );
    }
    final reply = update.replyOf(ref.watch(accountProvider).value?.uid);
    final isAnswered = reply?.emoji != null && !_isChanging;
    return AppPage(
      title: text.dayOfName(plan.name),
      home: '/today',
      actions: [
        (
          icon: AppIcon.warning,
          label: text.reportOrBlock,
          onTap: () => context.push(
            '/people/safereport?space=${plan.id}&uid=${plan.doerUid}',
          ),
        ),
      ],
      buttons: isAnswered
          ? [
              OutlineWideButton(
                label: text.changeMyReply,
                onTap: () => setState(() {
                  _isChanging = true;
                  _isFresh = false;
                  _words.text = reply!.words;
                  final at = stamps.indexOf(reply.emoji!);
                  _stamp = at < 0 ? 0 : at;
                }),
              ),
              OutlineWideButton(
                label: text.backToPeople,
                outlined: false,
                onTap: () => context.go('/people'),
              ),
            ]
          : [FilledWideButton(label: text.sendMyReply, onTap: _reply)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          UpdateCard([update], isFresh: _isFresh),
          if (isAnswered)
            Quiet(text.theySeeYourStamp(plan.name))
          else ...[
            SectionTitle(text.putAStampOnIt),
            EmojiRow(
              choices: stampChoices(text),
              selected: _stamp,
              onSelect: (i) => setState(() => _stamp = i),
            ),
            AppField(
              label: text.oneShortLineOptional,
              controller: _words,
              hint: text.soGladToHearIt,
              maxLength: _maxWords,
              onChanged: (_) => setState(() {}),
            ),
            ChipRow([
              for (final words in [
                text.wellDone,
                text.proudOfYou,
                text.restWell,
                text.thinkingOfYou,
              ])
                (
                  label: words,
                  selected: words == _words.text,
                  onTap: () => setState(() => _words.text = words),
                ),
            ]),
          ],
        ],
      ),
    );
  }
}
