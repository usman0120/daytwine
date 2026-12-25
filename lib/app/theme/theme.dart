import 'package:daytwine/app/theme/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// The text sizes used in the app. Arabic script needs taller lines.
@immutable
class TextSizes extends ThemeExtension<TextSizes> {
  const TextSizes({required this.tallScript});

  final bool tallScript;

  double get _line => tallScript ? 1.65 : 1.35;
  double get _bigLine => tallScript ? 1.5 : 1.15;

  TextStyle get daySentence => _style(29, 600, _bigLine);
  TextStyle get screenTitle => _style(28, 600, _bigLine);
  TextStyle get sheetTitle => _style(22, 600, _bigLine);
  TextStyle get routine => _style(17, 500, _line);
  TextStyle get section => _style(18, 600, _line);
  TextStyle get input => _style(17, 400, _line);
  TextStyle get chip => _style(15, 500, _line);
  TextStyle get button => _style(17, 600, _line);
  TextStyle get body => _style(16, 400, _line);
  TextStyle get smallButton => _style(15, 600, _line);
  TextStyle get detail => _style(14, 400, _line);
  TextStyle get note => _style(15, 400, _line);
  TextStyle get bigSentence => _style(26, 600, _bigLine);
  TextStyle get stripDay => _style(17, 600, _line);
  TextStyle tab({required bool selected}) =>
      _style(13, selected ? 600 : 400, _line);
  TextStyle get dial => _style(46, 600, _bigLine);
  TextStyle get stepName => _style(34, 700, _bigLine);
  TextStyle get smallest => _style(12, 400, _line);

  static TextStyle _style(double size, int weight, double height) => TextStyle(
    fontFamily: latinFont,
    fontFamilyFallback: const [arabicFont],
    fontSize: size,
    fontWeight: FontWeight.values[weight ~/ 100 - 1],
    // Both bundled fonts are variable, so the weight axis is set as well.
    fontVariations: [FontVariation.weight(weight.toDouble())],
    height: height,
  );

  @override
  TextSizes copyWith() => this;

  @override
  TextSizes lerp(TextSizes? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

/// Readex Pro lacks several Urdu letters, so it is bundled for Latin only and
/// every Arabic-script letter comes from Noto Sans Arabic.
const latinFont = 'ReadexPro';
const arabicFont = 'NotoSansArabic';

const _tallScripts = {'ur', 'ar', 'fa'};

final _built = <(Brightness, Accent, bool), ThemeData>{};

/// Each theme is worked out once, since that takes a slow phone a moment.
ThemeData buildTheme({
  required Brightness brightness,
  Accent accent = Accent.petrol,
  Locale locale = const Locale('en'),
}) =>
    _built[(brightness, accent, _tallScripts.contains(locale.languageCode))] ??=
        _build(brightness, accent, locale);

ThemeData _build(Brightness brightness, Accent accent, Locale locale) {
  final palette = Palette.of(brightness, accent);
  final sizes = TextSizes(
    tallScript: _tallScripts.contains(locale.languageCode),
  );
  return ThemeData(
    brightness: brightness,
    scaffoldBackgroundColor: palette.background,
    fontFamily: latinFont,
    fontFamilyFallback: const [arabicFont],
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: palette.primary,
          brightness: brightness,
        ).copyWith(
          primary: palette.primary,
          onPrimary: palette.onPrimary,
          surface: palette.background,
          onSurface: palette.text,
          outline: palette.edge,
          error: palette.danger,
        ),
    textTheme: TextTheme(
      bodyMedium: sizes.body.copyWith(color: palette.text),
      bodyLarge: sizes.body.copyWith(color: palette.text),
    ),
    extensions: [palette, sizes],
  );
}

extension ThemeLookup on BuildContext {
  Palette get palette => Theme.of(this).extension<Palette>()!;
  TextSizes get sizes => Theme.of(this).extension<TextSizes>()!;
}
