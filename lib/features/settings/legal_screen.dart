import 'package:daytwine/app/app_facts.dart';
import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/note_box.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The texts in `docs/legal`. They are part of the app, so they open offline.
enum LegalText {
  privacy('privacy-policy'),
  terms('terms-of-use'),
  health('health-notice');

  LegalText(this._file);

  final String _file;

  String get asset => 'docs/legal/$_file.md';
}

typedef LegalPart = ({String? heading, List<String> paragraphs});

/// Reads the headings and paragraphs. The title, the date, the note to the
/// owner and the part that is only for the website are left out.
List<LegalPart> readLegal(String markdown) {
  final parts = <LegalPart>[(heading: null, paragraphs: [])];
  for (final block in markdown.replaceAll('\r', '').split(RegExp('\n{2,}'))) {
    final line = block.trim().replaceAll('\n', ' ');
    if (line.startsWith('## Details the website')) break;
    if (line.startsWith('## ')) {
      parts.add((heading: line.substring(3), paragraphs: []));
    } else if (line.isNotEmpty &&
        !line.startsWith('#') &&
        !line.startsWith('>') &&
        !line.startsWith('Last updated')) {
      parts.last.paragraphs.add(line);
    }
  }
  return [
    for (final part in parts)
      if (part.paragraphs.isNotEmpty) part,
  ];
}

final legalProvider = FutureProvider<Map<LegalText, List<LegalPart>>>(
  (ref) async => {
    for (final which in LegalText.values)
      which: readLegal(
        ref
            .watch(appFactsProvider)
            .fill(await rootBundle.loadString(which.asset)),
      ),
  },
);

/// The Privacy Policy, the Terms and the Health notice.
class LegalScreen extends ConsumerWidget {
  const LegalScreen(this.which, {super.key});

  final LegalText which;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final palette = context.palette;
    final parts = ref.watch(legalProvider).value?[which] ?? const [];
    final legalDate = ref.watch(appFactsProvider).legalDate;
    final isHealth = which == LegalText.health;
    return AppPage(
      title: switch (which) {
        LegalText.privacy => text.privacyPolicy,
        LegalText.terms => text.termsOfUse,
        LegalText.health => text.healthNotice,
      },
      subtitle: isHealth
          ? null
          : legalDate.isEmpty
          ? text.draftVersion
          : text.lastUpdated(legalDate),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          if (text.localeName != 'en')
            NoteBox(
              icon: AppIcon.globe,
              text: text.legalPagesAreShownInEnglishUntil,
            ),
          if (isHealth)
            Text(
              text.notAMedicalDevice,
              style: context.sizes.screenTitle.copyWith(color: palette.text),
            ),
          // English stays English, also inside an Urdu app.
          Directionality(
            textDirection: TextDirection.ltr,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Sizes.gap,
              children: [
                for (final part in parts) ...[
                  if (part.heading case final heading?) SectionTitle(heading),
                  for (final paragraph in part.paragraphs)
                    Text(
                      paragraph,
                      locale: const Locale('en'),
                      style: context.sizes.note.copyWith(
                        color: palette.quiet,
                        height: 1.6,
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
