import 'dart:math' as math;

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
    this.use24Hours,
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
        use24Hours: settings.use24Hours,
      );

  final ThemeMode mode;
  final Accent accent;

  /// Null follows the phone.
  final Locale? locale;
  final bool largerText;
  final bool lessMotion;

  /// Null follows the phone.
  final bool? use24Hours;
}

/// Text a little larger than the phone's own. It never grows past twice the
/// usual size by itself, because the pages are checked up to there.
@immutable
class LargerText extends TextScaler {
  const LargerText(this.phone);

  static const double by = 1.14;

  final TextScaler phone;

  @override
  double scale(double fontSize) {
    final own = phone.scale(fontSize);
    return math.max(own, math.min(own * by, fontSize * 2));
  }

  @override
  // The framework still asks for it.
  double get textScaleFactor => scale(14) / 14;

  @override
  bool operator ==(Object other) => other is LargerText && other.phone == phone;

  @override
  int get hashCode => Object.hash(LargerText, phone);
}

final appearanceProvider = Provider<Appearance>(
  (ref) => Appearance.of(ref.watch(currentSettingsProvider)),
);
