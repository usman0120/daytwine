import 'package:daytwine/app/app.dart';
import 'package:daytwine/app/appearance.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/features/today/widgets/sky_header.dart';
import 'package:daytwine/platform/phone_zone.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/sample_day.dart';

class _Riyadh implements PhoneZone {
  @override
  Future<String> name() async => 'Asia/Riyadh';

  @override
  Duration offsetAt(DateTime utc) => const Duration(hours: 3);
}

class _Look extends AppearanceNotifier {
  _Look(this.look);
  final Appearance look;

  @override
  Appearance build() => look;
}

void main() {
  late AppDatabase db;

  Future<void> open(
    WidgetTester tester, {
    bool empty = false,
    bool dark = false,
    String language = 'en',
    double textScale = 1,
    Size size = const Size(390, 844),
    SampleClock? clock,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    if (!empty) await addSampleDay(db, urdu: language == 'ur');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(clock ?? SampleClock()),
          phoneZoneProvider.overrideWithValue(_Riyadh()),
          appearanceProvider.overrideWith(
            () => _Look(
              Appearance(
                mode: dark ? ThemeMode.dark : ThemeMode.light,
                locale: Locale(language),
              ),
            ),
          ),
        ],
        child: const DaytwineApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<List<String>> actionsOf(String routine, String day) async => [
    for (final event
        in await (db.select(db.events)
              ..where((e) => e.routineId.equals(routine) & e.day.equals(day))
              ..orderBy([(e) => OrderingTerm(expression: e.rowId)]))
            .get())
      event.action,
  ];

  group('images', () {
    final night = SampleClock(DateTime.utc(2027, 1, 26, 20));
    for (final (name, dark, language, scale, height, clock) in [
      ('light', false, 'en', 1.0, 844.0, null),
      ('dark', true, 'en', 1.0, 844.0, night),
      ('urdu', false, 'ur', 1.0, 844.0, null),
      ('text_200', false, 'en', 2.0, 1500.0, null),
      ('urdu_200', false, 'ur', 2.0, 1700.0, null),
    ]) {
      testWidgets(name, (tester) async {
        await open(
          tester,
          dark: dark,
          language: language,
          textScale: scale,
          size: Size(390, height),
          clock: clock,
        );
        await expectLater(
          find.byType(DaytwineApp),
          matchesGoldenFile('goldens/today_$name.png'),
        );
      });
    }

    testWidgets('empty', (tester) async {
      await open(tester, empty: true);
      await expectLater(
        find.byType(DaytwineApp),
        matchesGoldenFile('goldens/today_empty.png'),
      );
    });

    testWidgets('past day', (tester) async {
      await open(tester);
      await tester.tap(find.text('24'));
      await tester.pumpAndSettle();
      expect(find.text('4 of 8 done'), findsOneWidget);
      await expectLater(
        find.byType(DaytwineApp),
        matchesGoldenFile('goldens/today_past.png'),
      );
    });
  });

  testWidgets('one tap on +1 saves a glass (R2, R5)', (tester) async {
    await open(tester);
    expect(find.text('3 of 8 done'), findsOneWidget);
    expect(find.text('6 of 10 glasses'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Add 1 to Water'));
    await tester.pumpAndSettle();
    expect(find.text('7 of 10 glasses'), findsOneWidget);
    expect(await actionsOf('water', '2027-01-26'), hasLength(7));
  });

  testWidgets('a circle marks done, and a second tap takes it back (R6)', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.bySemanticsLabel('Asr, mark as done'));
    await tester.pumpAndSettle();
    expect(find.text('4 of 8 done'), findsOneWidget);
    expect(find.text('Prayed at 4:20\u00a0PM'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Asr, done'));
    await tester.pumpAndSettle();
    expect(find.text('3 of 8 done'), findsOneWidget);
    expect(await actionsOf('asr', '2027-01-26'), ['done', 'void']);
  });

  testWidgets('finishing everything changes the sentence', (tester) async {
    await open(tester, size: const Size(390, 1200));
    for (final name in ['Asr', 'Study', 'Call Baba']) {
      await tester.tap(find.bySemanticsLabel('$name, mark as done'));
      await tester.pumpAndSettle();
    }
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.bySemanticsLabel('Add 1 to Water'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.bySemanticsLabel('Add 1 to Meals'));
    await tester.pumpAndSettle();
    expect(find.text('All done today'), findsOneWidget);
    expect(find.text('+1'), findsNothing);
  });

  testWidgets('a past day goes from missed to excused to done (R7)', (
    tester,
  ) async {
    await open(tester, size: const Size(390, 1200));
    await tester.tap(find.text('25'));
    await tester.pumpAndSettle();
    expect(find.text('Missed'), findsOneWidget);
    expect(find.text('+1'), findsNothing);

    final dhuhr = find.bySemanticsLabel('Dhuhr, mark as done');
    await tester.tap(dhuhr);
    await tester.pumpAndSettle();
    expect(find.text('Missed'), findsNothing);
    expect(find.text('Excused'), findsOneWidget);
    // An excused routine is left out of the count.
    expect(find.text('7 of 7 done'), findsOneWidget);

    await tester.tap(dhuhr);
    await tester.pumpAndSettle();
    expect(find.text('8 of 8 done'), findsOneWidget);
    expect(await actionsOf('dhuhr', '2027-01-25'), ['excuse', 'void', 'done']);

    await tester.ensureVisible(find.text('Back to today'));
    await tester.tap(find.text('Back to today'));
    await tester.pumpAndSettle();
    expect(find.text('3 of 8 done'), findsOneWidget);
  });

  testWidgets('the screen moves to the new day at midnight', (tester) async {
    final clock = SampleClock(DateTime.utc(2027, 1, 26, 20, 59));
    await open(tester, clock: clock);
    expect(find.text('Tuesday 26 January'), findsOneWidget);
    clock.now = DateTime.utc(2027, 1, 26, 21);
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    expect(find.text('Wednesday 27 January'), findsOneWidget);
    expect(find.text('0 of 8 done'), findsOneWidget);
  });

  testWidgets('scrolling keeps the sky behind the status bar', (tester) async {
    tester.view.padding = const FakeViewPadding(top: 40);
    await open(tester);
    await tester.drag(find.byType(ListView), const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.byType(SkyStatusBar)),
      const Rect.fromLTWH(0, 0, 390, 40),
    );
    // The last button stays clear of the Add button.
    expect(
      tester.getRect(find.byType(OutlineWideButton)).bottom,
      lessThan(tester.getRect(find.bySemanticsLabel('Add a routine')).top),
    );
  });

  testWidgets('times follow the 24-hour setting of the phone', (tester) async {
    tester.platformDispatcher.alwaysUse24HourFormatTestValue = true;
    await open(tester);
    expect(find.text('Prayed at 05:21'), findsOneWidget);
  });

  testWidgets('labels and touch targets meet the guidelines', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    expect(
      find.bySemanticsLabel('Monday 25 January, 7 of 8 done'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('Urdu mirrors the line, the Add button and the sky', (
    tester,
  ) async {
    await open(tester, language: 'ur');
    double x(Finder finder) => tester.getCenter(finder).dx;
    expect(x(find.bySemanticsLabel('نیا معمول شامل کریں')), greaterThan(300));
    expect(x(find.text('+1').first), lessThan(100));
    expect(find.textContaining('6:50\u00a0AM'), findsOneWidget);
    final sky = tester.widget<CustomPaint>(
      find
          .descendant(
            of: find.byType(SkyHeader),
            matching: find.byWidgetPredicate(
              (w) => w is CustomPaint && w.painter is SkyPainter,
            ),
          )
          .first,
    );
    expect((sky.painter! as SkyPainter).flip, isTrue);
  });
}
