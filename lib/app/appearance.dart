import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/domain/app_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Theme, accent and language choices (X1, X2).
@immutable
class Appearance {
  const Appearance({
    this.mode = ThemeMode.system,
    this.accent = Accent.petrol,
    this.locale,
    this.largerText = false,
    this.lessMotion = false,
  });

  Appearance.of(AppSettings settings)
    : this(
        mode: switch (settings.theme) {
          ThemeChoice.system => ThemeMode.system,
          ThemeChoice.light => ThemeMode.light,
          ThemeChoice.dark => ThemeMode.dark,
        },
        accent: Accent.values.asNameMap()[settings.accent] ?? Accent.petrol,
        locale: switch (settings.language) {
          null => null,
          final code => Locale(code),
        },
        largerText: settings.largerText,
        lessMotion: settings.lessMotion,
      );

  final ThemeMode mode;
  final Accent accent;

  /// Null follows the phone.
  final Locale? locale;
  final bool largerText;
  final bool lessMotion;
}

final appearanceProvider = Provider<Appearance>(
  (ref) => Appearance.of(ref.watch(currentSettingsProvider)),
);
