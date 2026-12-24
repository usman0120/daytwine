import 'package:daytwine/app/app.dart';
import 'package:daytwine/data/database/app_database.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/open_app.dart';

void main() {
  late AppDatabase db;

  Future<void> open(
    WidgetTester tester, {
    String page = '/today/routine?id=fajr',
    bool dark = false,
    String language = 'en',
    double textScale = 1,
    double height = 844,
  }) async {
    db = await openApp(
      tester,
      dark: dark,
      language: language,
      textScale: textScale,
      size: Size(390, height),
      month: true,
    );
    for (final (id, routine, amount, from, to) in [
      ('a', 'study', 1200.0, '2027-01-01', '2027-01-31'),
      ('b', 'fajr', 25.0, '2027-01-01', '2027-01-31'),
      ('c', 'water', 100.0, '2027-01-01', '2027-01-15'),
    ]) {
      await db
          .into(db.goals)
          .insert(
            GoalsCompanion.insert(
              id: id,
              routineId: routine,
              amount: amount,
              fromDay: from,
              toDay: to,
            ),
          );
    }
    tester.element(find.text(language == 'ur' ? 'آج' : 'Today').last).go(page);
    await tester.pumpAndSettle();
  }

  group('images', () {
    for (final (name, page, dark, language, scale, height) in [
      ('routine_light', '/today/routine?id=fajr', false, 'en', 1.0, 1100.0),
      ('routine_dark', '/today/routine?id=fajr', true, 'en', 1.0, 1100.0),
      ('routine_urdu', '/today/routine?id=fajr', false, 'ur', 1.0, 1100.0),
      ('routine_200', '/today/routine?id=study', false, 'en', 2.0, 1800.0),
      ('goals_light', '/calendar/goals', false, 'en', 1.0, 844.0),
      ('goals_dark', '/calendar/goals', true, 'en', 1.0, 844.0),
      ('goals_urdu', '/calendar/goals', false, 'ur', 1.0, 844.0),
      ('goals_urdu_200', '/calendar/goals', false, 'ur', 2.0, 1500.0),
    ]) {
      testWidgets(name, (tester) async {
        await open(
          tester,
          page: page,
          dark: dark,
          language: language,
          textScale: scale,
          height: height,
        );
        await expectLater(
          find.byType(DaytwineApp),
          matchesGoldenFile('goldens/$name.png'),
        );
      });
    }

    for (final (name, button) in [('goal', 'New goal'), ('pause', 'Pause')]) {
      testWidgets(name, (tester) async {
        await open(
          tester,
          page: name == 'goal' ? '/calendar/goals' : '/today/routine?id=fajr',
          height: name == 'goal' ? 844 : 1100,
        );
        await tester.tap(find.text(button).last);
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(DaytwineApp),
          matchesGoldenFile('goldens/sheet_$name.png'),
        );
      });
    }
  });

  testWidgets('a new goal in hours is kept in minutes (R12)', (tester) async {
    await open(tester, page: '/calendar/goals');
    await tester.tap(find.text('New goal').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Study').last);
    await tester.pumpAndSettle();
    expect(find.text('I want to reach (hours)'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '1.5');
    await tester.pump();
    await tester.tap(find.text('This year'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Goal saved'), findsOneWidget);
    final saved = await (db.select(
      db.goals,
    )..where((g) => g.id.length.isBiggerThanValue(1))).getSingle();
    expect((saved.amount, saved.toDay), (90.0, '2027-12-31'));
  });

  testWidgets('half a day is not a goal', (tester) async {
    await open(tester, page: '/calendar/goals');
    await tester.tap(find.text('New goal').last);
    await tester.pumpAndSettle();
    for (final wrong in ['', '0', '2.5', '.']) {
      await tester.enterText(find.byType(TextField), wrong);
      await tester.pump();
      await tester.tap(find.text('Save'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text('Save'), findsOneWidget, reason: '"$wrong"');
    }
    expect(await db.select(db.goals).get(), hasLength(3));
  });

  testWidgets('a goal can be deleted', (tester) async {
    await open(tester, page: '/calendar/goals');
    await tester.tap(find.text('Fajr on 25 days'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete goal'));
    await tester.pumpAndSettle();
    expect(find.text('Fajr on 25 days'), findsNothing);
    expect(await db.select(db.goals).get(), hasLength(2));
  });

  testWidgets('archive can be undone (R1)', (tester) async {
    await open(tester, height: 1200);
    await tester.tap(find.text('Archive'));
    await tester.pumpAndSettle();
    expect(find.text('Archived. Your history is kept.'), findsOneWidget);
    Future<String> status() async => (await (db.select(
      db.routines,
    )..where((r) => r.id.equals('fajr'))).getSingle()).status;
    expect(await status(), 'archived');
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(await status(), 'active');
  });

  testWidgets('a pause is shown and ended (R8)', (tester) async {
    await open(tester, height: 1200);
    await tester.tap(find.text('Pause'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1 week'));
    await tester.pump();
    await tester.tap(find.text('Pause').last);
    await tester.pumpAndSettle();
    expect(find.text('Paused until 1 February'), findsOneWidget);
    await tester.tap(find.text('Pause'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('End the pause'));
    await tester.pumpAndSettle();
    expect(find.text('Travel, illness or a break'), findsOneWidget);
    expect(await db.select(db.pauses).get(), isEmpty);
  });

  testWidgets('a day of the month opens its sheet', (tester) async {
    await open(tester, height: 1200);
    await tester.tap(find.text('17'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Excuse it'), findsOneWidget);
  });
}
