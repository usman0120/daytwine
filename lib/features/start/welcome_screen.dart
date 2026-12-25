import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/domain/sky.dart';
import 'package:daytwine/features/today/widgets/sky_header.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The first screen of all (`welcome`).
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final sky = Sky.at(5 * 60 + 30);
    return Scaffold(
      backgroundColor: context.palette.background,
      body: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    SkyHeader(
                      sky: sky,
                      date: 'Daytwine',
                      sentence: text.keepYourDayHelpSomeoneKeepTheirs,
                      hasBell: false,
                    ),
                    Padding(
                      padding: const EdgeInsets.all(Sizes.screenEdge),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: Sizes.gap,
                        children: [
                          Text(
                            text.aSimpleDailyListForPrayersMeals,
                            style: context.sizes.body.copyWith(
                              color: context.palette.quiet,
                            ),
                          ),
                          SectionTitle(text.language),
                          SegmentRow(
                            // Each language in its own words.
                            choices: [
                              ('en', text.languageEnglish),
                              ('ur', text.languageUrdu),
                            ],
                            selected: text.localeName,
                            onSelect: (code) => unawaited(
                              ref
                                  .read(settingsStoreProvider)
                                  .change((s) => s.copyWith(language: code)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  Sizes.screenEdge,
                  10,
                  Sizes.screenEdge,
                  18 + MediaQuery.paddingOf(context).bottom,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: Sizes.gap,
                  children: [
                    FilledWideButton(
                      label: text.start,
                      onTap: () => context.push('/start/packs'),
                    ),
                    OutlineWideButton(
                      label: text.iHaveAnInvite,
                      onTap: () => context.push('/start/code'),
                    ),
                    OutlineWideButton(
                      label: text.restoreABackup,
                      onTap: () => context.push('/start/restore'),
                      outlined: false,
                    ),
                  ],
                ),
              ),
            ],
          ),
          Align(
            alignment: Alignment.topCenter,
            child: SkyStatusBar(sky: sky),
          ),
        ],
      ),
    );
  }
}
