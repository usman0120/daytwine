import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/domain/app_settings.dart';
import 'package:daytwine/features/today/widgets/day_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Theme, accent, text size and motion (`looks`, X1).
class AppearanceScreen extends ConsumerWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final settings = ref.watch(currentSettingsProvider);
    void change(AppSettings Function(AppSettings now) change) =>
        unawaited(ref.read(settingsStoreProvider).change(change));
    return AppPage(
      title: text.appearance,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          SectionTitle(text.theme),
          SegmentRow(
            choices: [
              (ThemeChoice.light, text.light),
              (ThemeChoice.dark, text.dark),
              (ThemeChoice.system, text.sameAsPhone),
            ],
            selected: settings.theme,
            onSelect: (theme) => change((s) => s.copyWith(theme: theme)),
          ),
          SectionTitle(text.colour),
          _Accents(
            chosen: settings.accent,
            onChosen: (accent) => change((s) => s.copyWith(accent: accent)),
          ),
          SectionTitle(text.textSize),
          SegmentRow(
            choices: [(false, text.normal), (true, text.large)],
            selected: settings.largerText,
            onSelect: (large) => change((s) => s.copyWith(largerText: large)),
          ),
          RowGroup([
            RowEntry.toggle(
              icon: AppIcon.pause,
              title: text.lessMotion,
              detail: text.stopsMovingPictures,
              isOn: settings.lessMotion,
              onTap: () => change((s) => s.copyWith(lessMotion: !s.lessMotion)),
            ),
          ]),
          SectionTitle(text.preview),
          ExcludeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Sizes.gap,
              children: [
                const DayBar(
                  label: '',
                  parts: [
                    (colour: RoutineColour.sky, fill: 1),
                    (colour: RoutineColour.leaf, fill: 0.6),
                    (colour: RoutineColour.clay, fill: 0.7),
                    (colour: RoutineColour.plum, fill: 0),
                  ],
                ),
                RowGroup([
                  RowEntry.check(
                    title: text.walk,
                    detail: text.done2,
                    isOn: true,
                    dot: RoutineColour.sky.fill,
                  ),
                  RowEntry.check(
                    title: text.water,
                    detail: countText(text, 6, 10, 'glasses'),
                    isOn: false,
                    dot: RoutineColour.leaf.fill,
                  ),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Accents extends StatelessWidget {
  const _Accents({required this.chosen, required this.onChosen});

  final String chosen;
  final ValueChanged<String> onChosen;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (accent, name) in [
          (Accent.petrol, text.petrol),
          (Accent.indigo, text.indigo),
          (Accent.rose, text.roseColour),
          (Accent.forest, text.forest),
        ])
          Expanded(
            child: Semantics(
              button: true,
              selected: accent.name == chosen,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChosen(accent.name),
                child: Column(
                  children: [
                    Container(
                      height: 64,
                      padding: const EdgeInsets.all(3),
                      // A ring as well, so colour is not the only signal.
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: accent.name == chosen
                              ? palette.text
                              : palette.background,
                          width: 3,
                        ),
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: isDark ? accent.dark : accent.light,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const SizedBox.expand(),
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        name,
                        style: context.sizes.detail.copyWith(
                          color: palette.text,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
