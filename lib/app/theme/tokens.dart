import 'package:material_ui/material_ui.dart';

/// Values from `design/tokens.json`. `test/app/tokens_test.dart` keeps them equal.
enum Accent {
  petrol(Color(0xFF0B5D6B), Color(0xFF79CBD8)),
  indigo(Color(0xFF34499B), Color(0xFFA9B9F5)),
  rose(Color(0xFFA32E55), Color(0xFFF2A3BC)),
  forest(Color(0xFF25663F), Color(0xFF8ED0A5));

  Accent(this.light, this.dark);

  final Color light;
  final Color dark;
}

enum RoutineColour {
  indigo(Color(0xFF3B56A8), openDark: Color(0xFF8CA2EC)),
  sky(Color(0xFF2F87B5), openDark: Color(0xFF5FB2DC)),
  leaf(Color(0xFF37845A), openDark: Color(0xFF5DB488)),
  gold(
    Color(0xFFE0A021),
    openDark: Color(0xFFE0A021),
    openLight: Color(0xFFB57A00),
    onFill: Color(0xFF2B1D00),
  ),
  rose(Color(0xFFC9446E), openDark: Color(0xFFEC7C9E)),
  plum(Color(0xFF7A5A9E), openDark: Color(0xFFB79BDA)),
  clay(Color(0xFFC2602F), openDark: Color(0xFFE58A5B));

  RoutineColour(
    this.fill, {
    required this._openDark,
    this._openLight,
    this.onFill = const Color(0xFFFFFFFF),
  });

  final Color fill;

  /// Text and ticks drawn on [fill].
  final Color onFill;
  final Color _openDark;
  final Color? _openLight;

  /// The ring of a circle, readable against the background.
  Color ring(Brightness brightness) =>
      brightness == Brightness.dark ? _openDark : _openLight ?? fill;
}

/// The flat colours of one sky. The same in light and dark theme.
enum SkyColours {
  dawn(
    air: Color(0xFFF6CDBE),
    ink: Color(0xFF3A1F2B),
    sun: Color(0xFFEE7F57),
    far: Color(0xFFD98F96),
    near: Color(0xFF8E5A7A),
    chip: Color(0xFFFBE4DB),
  ),
  day(
    air: Color(0xFFA9DAEC),
    ink: Color(0xFF0F2C3D),
    sun: Color(0xFFF7C93F),
    far: Color(0xFF6FB58C),
    near: Color(0xFF2F7F62),
    chip: Color(0xFFD3EEF7),
  ),
  dusk(
    air: Color(0xFFF0A184),
    ink: Color(0xFF33182A),
    sun: Color(0xFFFBE08A),
    far: Color(0xFFB4577A),
    near: Color(0xFF5B3468),
    chip: Color(0xFFF8C9B5),
  ),
  night(
    air: Color(0xFF1C2C57),
    ink: Color(0xFFF4F2E6),
    sun: Color(0xFFF3EFD8),
    far: Color(0xFF2C4378),
    near: Color(0xFF122043),
    chip: Color(0xFF34487D),
  );

  SkyColours({
    required this.air,
    required this.ink,
    required this.sun,
    required this.far,
    required this.near,
    required this.chip,
  });

  final Color air;
  final Color ink;

  /// The sun, or the moon at night.
  final Color sun;

  /// The hills behind and in front.
  final Color far;
  final Color near;

  /// Behind a button on the sky.
  final Color chip;
}

abstract final class Sizes {
  static const double screenEdge = 20;
  static const double routineRowMin = 60;
  static const double touchMin = 48;
  static const double buttonRadius = 14;
  static const double circle = 32;
  static const double addButton = 56;

  /// Space after a list, so the Add button never hides its last item.
  static const double listEnd = 72;

  /// Between the parts of a screen.
  static const double gap = 14;
}

abstract final class Motion {
  static const circle = Duration(milliseconds: 350);
  static const stamp = Duration(milliseconds: 400);
  static const sky = Duration(milliseconds: 500);
  static const sheet = Duration(milliseconds: 250);
}

/// Surface and text colours for one brightness and accent.
@immutable
class Palette extends ThemeExtension<Palette> {
  const Palette({
    required this.background,
    required this.surface,
    required this.text,
    required this.quiet,
    required this.empty,
    required this.edge,
    required this.primary,
    required this.onPrimary,
    required this.thread,
    required this.tint,
    required this.danger,
  });

  factory Palette.of(Brightness brightness, Accent accent) =>
      brightness == Brightness.dark
      ? Palette(
          background: const Color(0xFF0F1B26),
          surface: const Color(0xFF1A2A38),
          text: const Color(0xFFEAF1F5),
          quiet: const Color(0xFFA9BAC7),
          empty: const Color(0xFF2A3D4D),
          edge: const Color(0xFF5E7689),
          primary: accent.dark,
          onPrimary: const Color(0xFF0A1F28),
          thread: const Color(0xFF456074),
          tint: const Color(0xFF1D3442),
          danger: const Color(0xFFF2A3A0),
        )
      : Palette(
          background: const Color(0xFFEFF4F7),
          surface: const Color(0xFFFFFFFF),
          text: const Color(0xFF14283A),
          quiet: const Color(0xFF4C6072),
          empty: const Color(0xFFD5E0E7),
          edge: const Color(0xFF6C8292),
          primary: accent.light,
          onPrimary: const Color(0xFFFFFFFF),
          thread: const Color(0xFFA9BCC9),
          tint: const Color(0xFFDDEBF0),
          danger: const Color(0xFFB3261E),
        );

  final Color background;
  final Color surface;
  final Color text;
  final Color quiet;
  final Color empty;
  final Color edge;
  final Color primary;
  final Color onPrimary;

  /// The line that joins the day's routines.
  final Color thread;
  final Color tint;

  /// For deleting and leaving only. A missed routine is never red.
  final Color danger;

  @override
  Palette copyWith() => this;

  @override
  Palette lerp(Palette? other, double t) =>
      other == null || t < 0.5 ? this : other;
}
