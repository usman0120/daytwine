import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/features/today/widgets/day_line.dart';
import 'package:daytwine/features/today/widgets/routine_row.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _app({
  Brightness brightness = Brightness.light,
  Locale locale = const Locale('en'),
  double textScale = 1,
  bool stillPictures = false,
  RowMark water = RowMark.open,
  VoidCallback? onToggle,
  VoidCallback? onAction,
  VoidCallback? onOpen,
}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  locale: locale,
  supportedLocales: AppText.supportedLocales,
  localizationsDelegates: const [
    AppText.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  themeAnimationDuration: Duration.zero,
  theme: buildTheme(brightness: brightness, locale: locale),
  home: Builder(
    builder: (context) {
      final text = AppText.of(context);
      return MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: stillPictures,
        ),
        child: Scaffold(
          body: Center(
            child: DayLine(
              rows: [
                RoutineRow(
                  title: text.fajr,
                  detail: text.done2,
                  colour: RoutineColour.indigo,
                  mark: RowMark.done,
                  onToggle: () {},
                  onOpen: () {},
                ),
                RoutineRow(
                  title: text.water,
                  detail: text.ofGlasses(6, 10),
                  colour: RoutineColour.leaf,
                  mark: water,
                  actionLabel: '+1',
                  onToggle: onToggle ?? () {},
                  onAction: onAction ?? () {},
                  onOpen: onOpen ?? () {},
                ),
                RoutineRow(
                  title: text.study,
                  detail: text.excused,
                  colour: RoutineColour.plum,
                  mark: RowMark.excused,
                  onToggle: () {},
                  onOpen: () {},
                ),
              ],
            ),
          ),
        ),
      );
    },
  ),
);

void main() {
  void phone(WidgetTester tester, {double height = 220}) {
    tester.view
      ..physicalSize = Size(390, height)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  group('images', () {
    for (final (name, app, height) in [
      ('light', _app(), 220.0),
      ('dark', _app(brightness: Brightness.dark), 220.0),
      ('urdu', _app(locale: const Locale('ur')), 240.0),
      ('text_200', _app(textScale: 2), 340.0),
      ('urdu_200', _app(locale: const Locale('ur'), textScale: 2), 400.0),
    ]) {
      testWidgets(name, (tester) async {
        phone(tester, height: height);
        await tester.pumpWidget(app);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/routine_row_$name.png'),
        );
      });
    }
  });

  testWidgets('each part of the row does its own job', (tester) async {
    phone(tester);
    final calls = <String>[];
    await tester.pumpWidget(
      _app(
        onToggle: () => calls.add('toggle'),
        onAction: () => calls.add('action'),
        onOpen: () => calls.add('open'),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Water, mark as done'));
    await tester.tap(find.text('+1'));
    await tester.tap(find.text('Water'));
    expect(calls, ['toggle', 'action', 'open']);
  });

  testWidgets('touch targets and labels meet the guidelines', (tester) async {
    phone(tester);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app());
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    expect(find.bySemanticsLabel('Fajr, done'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('the circle pops when done, and settles in 350 ms', (
    tester,
  ) async {
    phone(tester);
    await tester.pumpWidget(_app());
    await tester.pumpWidget(_app(water: RowMark.done));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pump(const Duration(milliseconds: 260));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('nothing moves when animations are off', (tester) async {
    phone(tester);
    await tester.pumpWidget(_app(stillPictures: true));
    await tester.pumpWidget(_app(stillPictures: true, water: RowMark.done));
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('Urdu puts the circle on the right', (tester) async {
    phone(tester, height: 240);
    await tester.pumpWidget(_app(locale: const Locale('ur')));
    expect(
      tester.getCenter(find.byType(RoutineRow).first).dx,
      closeTo(191, 10),
    );
    expect(tester.getCenter(find.text('+1')).dx, lessThan(390 / 2));
  });
}
