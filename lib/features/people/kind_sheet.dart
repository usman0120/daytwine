import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_sheet.dart';
import 'package:daytwine/app/widgets/emoji_row.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/data/people_store.dart';
import 'package:daytwine/domain/kind_word.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Each stamp with what TalkBack says.
List<(String, String)> stampChoices(AppText text) => [
  for (final (i, meaning) in [
    text.love,
    text.clap,
    text.prayerStamp,
    text.smile,
    text.strong,
    text.rose,
  ].indexed)
    (stamps[i], meaning),
];

String phraseText(AppText text, KindPhrase phrase) => switch (phrase) {
  KindPhrase.wellDone => text.wellDone,
  KindPhrase.thinkingOfYou => text.thinkingOfYou,
  KindPhrase.gentleReminder => text.aGentleReminder,
};

/// A stamp and one of three phrases (`kind`, S6).
Future<void> showKindSheet(
  BuildContext context,
  WidgetRef ref,
  Plan plan,
) async {
  final text = AppText.of(context);
  final word = await showAppSheet<KindWord>(
    context,
    title: text.kindWordFor(plan.name),
    builder: (context) => const _KindWords(),
  );
  if (word == null) return;
  await ref.read(peopleStoreProvider).cheer(plan.id, word);
  if (context.mounted) showNotice(context, text.kindWordSent(plan.name));
}

class _KindWords extends StatefulWidget {
  const _KindWords();

  @override
  State<_KindWords> createState() => _KindWordsState();
}

class _KindWordsState extends State<_KindWords> {
  int _stamp = 0;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Sizes.gap,
      children: [
        EmojiRow(
          choices: stampChoices(text),
          selected: _stamp,
          onSelect: (i) => setState(() => _stamp = i),
        ),
        for (final phrase in KindPhrase.values)
          OutlineWideButton(
            label: phraseText(text, phrase),
            onTap: () => Navigator.of(context).pop(KindWord(_stamp, phrase)),
          ),
      ],
    );
  }
}
