import 'package:daytwine/app/app.dart';
import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/features/history/month_grid.dart';
import 'package:daytwine/features/history/week_grid.dart';
import 'package:daytwine/features/history/year_grid.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/open_app.dart';

void main() {
  late AppDatabase db;

  Future<void> open(
    WidgetTester tester, {
    bool dark = false,
    String language = 'en',
    double textScale = 1,
    double height = 844,
    String? view,
  }) async {
    db = await openApp(
      tester,
      dark: dark,
      language: language,
      textScale: textScale,
      size: Size(390, height),
      month: true,
    );
    await tester.tap(find.text(language == 'ur' ? 'کیلنڈر' : 'Calendar'));
    await tester.pumpAndSettle();
    if (view != null) {
      await tester.tap(find.text(view).first);
      await tester.pumpAndSettle();
    }
  }

  Future<List<(String, String)>> eventsOf(String routine, String day) async => [
    for (final event
        in await (db.select(db.events)
              ..where((e) => e.routineId.equals(routine) & e.day.equals(day))
              ..orderBy([(e) => OrderingTerm(expression: e.rowId)]))
            .get())
      (event.action, event.source),
  ];

  Finder square(String label) => find.bySemanticsLabel(label);

  group('images', () {
    for (final (name, dark, language, scale, height, view) in [
      ('month_light', false, 'en', 1.0, 844.0, null),
      ('month_dark', true, 'en', 1.0, 844.0, null),
      ('month_urdu', false, 'ur', 1.0, 900.0, null),
      ('month_text_200', false, 'en', 2.0, 1500.0, null),
      ('week_light', false, 'en', 1.0, 844.0, 'Week'),
      ('week_dark', true, 'en', 1.0, 844.0, 'Week'),
      ('week_urdu', false, 'ur', 1.0, 844.0, 'ہفتہ'),
      ('week_urdu_200', false, 'ur', 2.0, 1300.0, 'ہفتہ'),
      ('day_light', false, 'en', 1.0, 844.0, 'Day'),
      ('day_text_200', false, 'en', 2.0, 1500.0, 'Day'),
      ('year_light', false, 'en', 1.0, 844.0, 'Year'),
      ('year_dark', true, 'en', 1.0, 844.0, 'Year'),
      ('year_urdu_200', false, 'ur', 2.0, 1300.0, 'سال'),
    ]) {
      testWidgets(name, (tester) async {
        await open(
          tester,
          dark: dark,
          language: language,
          textScale: scale,
          height: height,
          view: view,
        );
        await expectLater(
          find.byType(DaytwineApp),
          matchesGoldenFile('goldens/calendar_$name.png'),
        );
      });
    }

    testWidgets('fill', (tester) async {
      await open(tester, view: 'Week');
      await tester.tap(find.text('Fill in several days'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(DaytwineApp),
        matchesGoldenFile('goldens/fill_light.png'),
      );
    });

    testWidgets('more', (tester) async {
      await open(tester);
      await tester.tap(find.bySemanticsLabel('More'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(DaytwineApp),
        matchesGoldenFile('goldens/calendar_more.png'),
      );
    });
  });

  testWidgets('a past square goes done, missed, excused (H1)', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester, view: 'Week');
    await tester.tap(square('Call Baba, 25 January, done'));
    await tester.pumpAndSettle();
    await tester.tap(square('Call Baba, 25 January, missed'));
    await tester.pumpAndSettle();
    await tester.tap(square('Call Baba, 25 January, excused'));
    await tester.pumpAndSettle();
    expect(square('Call Baba, 25 January, done'), findsOneWidget);
    final events = await eventsOf('call', '2027-01-25');
    expect(events.map((e) => e.$1), ['done', 'void', 'excuse', 'void', 'done']);
    // Every correction of a past day says so (R7).
    expect(events.skip(1).map((e) => e.$2), everyElement('later'));
    semantics.dispose();
  });

  testWidgets('a day that has not come cannot be tapped', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester, view: 'Week');
    await tester.tap(square('Fajr, 28 January, to come'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(await eventsOf('fajr', '2027-01-28'), isEmpty);
    semantics.dispose();
  });

  testWidgets('a month chip shows one routine alone', (tester) async {
    await open(tester);
    expect(find.text('3 of 8 done'), findsOneWidget);
    await tester.tap(find.widgetWithText(GestureDetector, 'Fajr').first);
    await tester.pumpAndSettle();
    expect(find.text('1 of 1 done'), findsOneWidget);
  });

  testWidgets('the row under the month opens that day (H8)', (tester) async {
    await open(tester, height: 1100);
    await tester.tap(find.text('12'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tuesday 12 January'));
    await tester.pumpAndSettle();
    expect(find.byType(MonthGrid), findsNothing);
    expect(find.text('Tuesday 12 January'), findsOneWidget);
    // An old day can still be corrected.
    await tester.ensureVisible(find.text('Asr'));
    await tester.tap(find.text('Asr'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
  });

  testWidgets('a small month opens that month (H2)', (tester) async {
    await open(tester, view: 'Year');
    await tester.tap(find.text('Jan'));
    await tester.pumpAndSettle();
    expect(find.byType(MonthGrid), findsOneWidget);
    expect(find.text('Tuesday 26 January'), findsOneWidget);
  });

  testWidgets('the arrows stop at the first day of a routine', (tester) async {
    await open(tester);
    await tester.tap(find.bySemanticsLabel('Go back'));
    await tester.pumpAndSettle();
    expect(find.text('January 2027'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Go forward'));
    await tester.pumpAndSettle();
    expect(find.text('February 2027'), findsOneWidget);
    expect(find.text('Still to come'), findsOneWidget);
    await tester.fling(find.byType(MonthGrid), const Offset(200, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('January 2027'), findsOneWidget);
  });

  testWidgets('only a day that changed is drawn again (J2)', (tester) async {
    await open(tester, height: 1100);
    List<Widget> cells() => tester
        .widgetList(
          find.descendant(
            of: find.byType(MonthGrid),
            matching: find.byWidgetPredicate(
              (w) => w.runtimeType.toString() == '_DaySquare',
            ),
          ),
        )
        .toList();
    final before = cells();
    await db
        .into(db.events)
        .insert(
          EventsCompanion.insert(
            id: 'new',
            spaceId: 'personal',
            routineId: 'study',
            day: '2027-01-26',
            action: 'done',
            amount: const Value(30),
            doneAt: 1800000000,
            loggedAt: 1800000000,
            zone: 'Asia/Riyadh',
            source: 'app',
          ),
        );
    await tester.pumpAndSettle();
    final after = cells();
    final changed = [
      for (final (i, cell) in after.indexed)
        if (!identical(cell, before[i])) i + 1,
    ];
    expect(changed, [26]);
  });

  testWidgets('fourteen days are filled in at once (H7)', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester, view: 'Week');
    await tester.tap(find.text('Fill in several days'));
    await tester.pumpAndSettle();
    await tester.tap(square('Study, 24 January, missed'));
    await tester.pumpAndSettle();
    expect(square('Study, 24 January, excused'), findsOneWidget);
    await tester.tap(square('Study, 24 January, excused'));
    await tester.tap(find.text('Last week'));
    await tester.pumpAndSettle();
    await tester.tap(square('Fajr, 17 January, missed'));
    await tester.pumpAndSettle();
    expect(await eventsOf('study', '2027-01-24'), isEmpty);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Saved. Marked as added later.'), findsOneWidget);
    expect(find.byType(WeekGrid), findsOneWidget);
    expect(await eventsOf('study', '2027-01-24'), [('done', 'later')]);
    expect(await eventsOf('fajr', '2027-01-17'), [('excuse', 'later')]);
    semantics.dispose();
  });

  testWidgets('tapping back to the start leaves nothing to save', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await open(tester, view: 'Week');
    await tester.tap(find.text('Fill in several days'));
    await tester.pumpAndSettle();
    for (final state in ['done', 'missed', 'excused']) {
      await tester.tap(square('Fajr, 25 January, $state'));
      await tester.pumpAndSettle();
    }
    final before = (await db.select(db.events).get()).length;
    await tester.tap(find.text('Save'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Save'), findsOneWidget);
    expect((await db.select(db.events).get()).length, before);
    semantics.dispose();
  });

  testWidgets('the year keeps twelve months', (tester) async {
    await open(tester, view: 'Year');
    expect(find.byType(YearGrid), findsOneWidget);
    for (final name in ['Jan', 'Jun', 'Dec']) {
      expect(find.text(name), findsOneWidget);
    }
  });
}
