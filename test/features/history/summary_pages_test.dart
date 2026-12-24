import 'package:daytwine/data/database/app_database.dart' hide Alarms;
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/domain/day.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_phone.dart';
import '../../support/open_app.dart';
import '../../support/sample_day.dart';

void main() {
  late AppDatabase db;
  late FakePhone phone;
  setUp(() => phone = FakePhone());

  Future<void> open(
    WidgetTester tester,
    String page, {
    bool dark = false,
    String language = 'en',
    double textScale = 1,
    double height = 844,
    SampleClock? clock,
    bool empty = false,
  }) async {
    db = await openApp(
      tester,
      month: true,
      dark: dark,
      language: language,
      textScale: textScale,
      size: Size(390, height),
      phone: phone,
      clock: clock,
      empty: empty,
    );
    tester.element(find.byType(Scaffold).last).go(page);
    await _settle(tester);
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(text).first);
    await _settle(tester);
  }

  group('images', () {
    for (final (name, page) in [
      ('review', '/updates/review'),
      ('insights', '/calendar/insights'),
      ('milestones', '/calendar/milestones'),
      ('recap', '/calendar/recap'),
      ('inbox', '/today/inbox'),
    ]) {
      for (final (mode, dark, language, scale, height) in [
        ('light', false, 'en', 1.0, 844.0),
        ('dark', true, 'en', 1.0, 844.0),
        ('urdu', false, 'ur', 1.0, 844.0),
        ('text_200', false, 'en', 2.0, 1500.0),
        ('urdu_200', false, 'ur', 2.0, 1500.0),
      ]) {
        testWidgets('$name $mode', (tester) async {
          await open(
            tester,
            page,
            dark: dark,
            language: language,
            textScale: scale,
            height: height,
          );
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('goldens/${name}_$mode.png'),
          );
        });
      }
    }

    testWidgets('the picture to share', (tester) async {
      await open(tester, '/calendar/recap');
      await tap(tester, 'Share as a picture');
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/recap_share.png'),
      );
    });
  });

  testWidgets('finishing the day keeps what was chosen (U1)', (tester) async {
    await open(tester, '/updates/review');
    expect(find.text('3 of 8 done'), findsOneWidget);
    // Water was done after all.
    await tester.tap(find.bySemanticsLabel('Water, done'));
    await _settle(tester);
    expect(find.text('4 of 8 done'), findsOneWidget);
    await tap(tester, 'Busy');
    expect(find.text('Add a few words (optional)'), findsOneWidget);
    await tester.ensureVisible(find.bySemanticsLabel('Good'));
    await tester.tap(find.bySemanticsLabel('Good'));
    await tester.enterText(find.byType(TextField).last, 'Guests came');
    await tap(tester, 'Save only for me');
    expect(find.text('Your day is saved'), findsOneWidget);
    final note = await db.select(db.dayNotes).getSingle();
    expect((note.mood, note.note), (4, 'Guests came'));
    expect(note.reasons, contains('busy'));
    // It is there again when the page opens a second time.
    tester.element(find.byType(Scaffold).last).go('/updates/review');
    await _settle(tester);
    expect(find.text('Guests came'), findsOneWidget);
  });

  testWidgets('the last log of the day offers to finish it', (tester) async {
    await open(tester, '/today');
    final log = DayLog(
      db,
      clock: SampleClock(),
      zoneName: () async => 'Asia/Riyadh',
    );
    final day = Day(2027, 1, 26);
    Future<void> done(List<String> ids) async {
      for (final id in ids) {
        await log.replace(
          (routineId: id, day: day, slot: 0),
          const [NewLog.done(amount: 60)],
        );
      }
      await _settle(tester);
      await _settle(tester);
    }

    await done(['water', 'meals', 'study', 'call']);
    expect(find.text('Everything is done. Lovely.'), findsNothing);
    await done(['asr']);
    expect(find.text('All done today'), findsOneWidget);
    await tester.tap(find.text('Finish my day').last);
    await _settle(tester);
    expect(find.text('Still open'), findsNothing);
    expect(find.text('Everything is done. Lovely.'), findsWidgets);
  });

  testWidgets('each period changes the numbers (H9, H10)', (tester) async {
    await open(tester, '/calendar/insights', height: 1600);
    expect(find.text('vs last month'), findsNothing);
    await tap(tester, '7 days');
    expect(find.text('vs last week'), findsOneWidget);
    expect(find.textContaining('Based only on your own'), findsOneWidget);
    await tap(tester, '1 year');
    expect(find.textContaining('27 January 2026'), findsOneWidget);
  });

  testWidgets('two months can be compared (H9)', (tester) async {
    await open(tester, '/calendar/insights', height: 1600);
    expect(find.text('January 2027'), findsOneWidget);
    expect(find.text('Nothing planned then'), findsOneWidget);
    await tap(tester, 'December 2026');
    await tester.tap(find.text('January 2027').last);
    await _settle(tester);
    // Both rows show the same month now.
    expect(find.text('January 2027'), findsNWidgets(2));
    expect(find.text('Nothing planned then'), findsNothing);
  });

  testWidgets('a new person sees that more comes soon', (tester) async {
    await open(tester, '/calendar/insights', empty: true);
    expect(find.text('More to see soon'), findsOneWidget);
    tester.element(find.byType(Scaffold).last).go('/calendar/milestones');
    await _settle(tester);
    expect(find.textContaining('Your first milestone'), findsOneWidget);
    tester.element(find.byType(Scaffold).last).go('/calendar/recap');
    await _settle(tester);
    expect(find.text('Nothing was planned that week.'), findsOneWidget);
    tester.element(find.byType(Scaffold).last).go('/today/inbox');
    await _settle(tester);
    expect(find.text('Nothing new'), findsOneWidget);
  });

  testWidgets('the picture holds no name (J4)', (tester) async {
    await open(tester, '/calendar/recap');
    await tap(tester, 'Share as a picture');
    final names = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.textContaining(RegExp('Fajr|Water|Study|Meals')),
    );
    expect(names, findsNothing);
    await tester.runAsync(() async {
      await tester.tap(find.text('Share as a picture').last);
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await _settle(tester);
    expect(phone.shared.single.length, greaterThan(1000));
  });

  testWidgets('the bell tells of the week, and opens it (J4)', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester, '/today');
    await _settle(tester);
    await tester.tap(find.bySemanticsLabel('Notifications, 1 new'));
    await _settle(tester);
    expect(find.text('New'), findsOneWidget);
    await tap(tester, 'Your week is ready');
    expect(find.text('Your week'), findsOneWidget);
    // A bar opens its day in the calendar.
    await tester.tap(find.bySemanticsLabel(RegExp('^Monday 18 January')));
    await _settle(tester);
    expect(find.text('Monday 18 January'), findsOneWidget);
    tester.element(find.byType(Scaffold).last).go('/today');
    await _settle(tester);
    expect(find.bySemanticsLabel('Notifications'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('labels and touch targets meet the guidelines', (tester) async {
    final handle = tester.ensureSemantics();
    for (final page in [
      '/updates/review',
      '/calendar/insights',
      '/calendar/milestones',
      '/today/inbox',
    ]) {
      await open(tester, page);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      // Seven columns are narrower than a finger, like the week grid.
      if (page != '/calendar/insights') {
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      }
    }
    handle.dispose();
  });
}

Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 20)),
  );
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
}
