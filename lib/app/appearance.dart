import 'package:daytwine/app/theme/tokens.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Theme, accent and language choices (X1, X2).
@immutable
class Appearance {
  const Appearance({
    this.mode = ThemeMode.system,
    this.accent = Accent.petrol,
    this.locale,
  });

  final ThemeMode mode;
  final Accent accent;

  /// Null follows the phone.
  final Locale? locale;
}

class AppearanceNotifier extends Notifier<Appearance> {
  @override
  Appearance build() => const Appearance();

  Appearance get current => state;
  set current(Appearance value) => state = value;
}

final appearanceProvider = NotifierProvider<AppearanceNotifier, Appearance>(
  AppearanceNotifier.new,
);
