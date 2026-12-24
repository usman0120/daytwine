import 'package:daytwine/app/app.dart';
import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/domain/day.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/open_app.dart';
import '../../support/sample_day.dart';

void main() {
  final today = Day(2027, 1, 26);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Types a time into the phone's time picker.
  Future<void> pick(WidgetTester tester, int hour, int minute) async {
    if (find.byIcon(Icons.keyboard_outlined).evaluate().isNotEmpty) {
      await tester.tap(find.byIcon(Icons.keyboard_outlined));
      await tester.pumpAndSettle();
    }
    final boxes = find.descendant(
      of: find.byType(TimePickerDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(boxes.at(0), '${(hour + 11) % 12 + 1}');
    await tester.enterText(boxes.at(1), '$minute'.padLeft(2, '0'));
    await tester.tap(find.text(hour < 12 ? 'AM' : 'PM'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
  }

  Future<List<EventRow>> live(AppDatabase db, String id, [Day? day]) =>
      liveEvents(db, id, day ?? today);

  /// Everything is undone first, because the sample morning is finished.
  Future<void> openSteps(WidgetTester tester, {required bool urdu}) async {
    await tap(tester, find.text(urdu ? 'صبح کا معمول' : 'Morning routine'));
    await tap(tester, find.text(urdu ? 'نامکمل کریں' : 'Mark as not done'));
    await tap(
      tester,
      find.bySemanticsLabel(
        urdu ? 'صبح کا معمول شروع کریں' : 'Start Morning routine',
      ),
    );
  }

  Future<void> openTimer(WidgetTester tester, {bool urdu = false}) => tap(
    tester,
    find.bySemanticsLabel(urdu ? 'پڑھائی شروع کریں' : 'Start Study'),
  );

  group('images', () {
    final night = SampleClock(DateTime.utc(2027, 1, 26, 20));
    for (final (name, dark, language, scale, height) in [
      ('light', false, 'en', 1.0, 844.0),
      ('dark', true, 'en', 1.0, 844.0),
      ('urdu', false, 'ur', 1.0, 844.0),
      ('text_200', false, 'en', 2.0, 1500.0),
      ('urdu_200', false, 'ur', 2.0, 1700.0),
    ]) {
      final urdu = language == 'ur';
      Future<void> open(WidgetTester tester, {SampleClock? clock}) => openApp(
        tester,
        dark: dark,
        language: language,
        textScale: scale,
        size: Size(390, height),
        clock: clock,
      );
      Future<void> matches(String screen) => expectLater(
        find.byType(DaytwineApp),
        matchesGoldenFile('goldens/${screen}_$name.png'),
      );

      testWidgets('log and excuse $name', (tester) async {
        await open(tester, clock: dark ? night : null);
        await tap(tester, find.text(urdu ? 'فجر' : 'Fajr'));
        await matches('log');
        await tap(tester, find.text(urdu ? 'عذر لکھیں' : 'Excuse it'));
        await matches('excuse');
      });

      testWidgets('count $name', (tester) async {
        await open(tester);
        await tap(tester, find.text(urdu ? 'پانی' : 'Water'));
        await matches('log_count');
      });

      testWidgets('timer $name', (tester) async {
        final clock = SampleClock(SampleClock().nowUtc());
        await open(tester, clock: clock);
        await openTimer(tester, urdu: urdu);
        await tap(tester, find.text(urdu ? 'شروع' : 'Start').last);
        clock.now = clock.now!.add(const Duration(minutes: 12, seconds: 34));
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('12:34'), findsOneWidget);
        await matches('timer');
      });

      testWidgets('steps $name', (tester) async {
        await open(tester);
        await openSteps(tester, urdu: urdu);
        await tap(tester, find.text(urdu ? 'مکمل' : 'Done'));
        await matches('steps');
      });
    }

    testWidgets('steps finished', (tester) async {
      await openApp(tester);
      await openSteps(tester, urdu: false);
      for (var i = 0; i < 4; i++) {
        await tap(tester, find.text('Done'));
      }
      await expectLater(
        find.byType(DaytwineApp),
        matchesGoldenFile('goldens/steps_finished.png'),
      );
    });
  });

  group('another time (R7)', () {
    testWidgets('earlier today is saved with that time', (tester) async {
      final db = await openApp(tester);
      await tap(tester, find.text('Asr'));
      await tap(tester, find.text('Done at another time'));
      await pick(tester, 15, 30);
      expect(find.text('Saved. Marked as added later.'), findsOneWidget);
      expect(find.text('Prayed at 3:30\u00a0PM'), findsOneWidget);
      expect((await live(db, 'asr')).single.source, 'later');
      await tap(tester, find.text('Asr'));
      expect(find.text('Prayed at 3:30\u00a0PM, Added later'), findsOneWidget);
    });

    testWidgets('a time still to come is refused', (tester) async {
      final db = await openApp(tester);
      await tap(tester, find.text('Asr'));
      await tap(tester, find.text('Done at another time'));
      await pick(tester, 16, 21);
      expect(find.text('That time has not come yet.'), findsOneWidget);
      expect(await live(db, 'asr'), isEmpty);
    });

    testWidgets('an amount adds one more at that time', (tester) async {
      final db = await openApp(tester);
      await tap(tester, find.text('Water'));
      await tap(tester, find.text('Add at another time'));
      await pick(tester, 8, 0);
      expect(find.text('7 of 10 glasses'), findsOneWidget);
      expect(
        (await live(db, 'water')).map((e) => e.doneAt),
        contains(DateTime.utc(2027, 1, 26, 5).millisecondsSinceEpoch ~/ 1000),
      );
    });
  });

  testWidgets('amounts go up and down in the sheet (R5, R6)', (tester) async {
    final db = await openApp(tester);
    await tap(tester, find.text('Water'));
    await tap(tester, find.bySemanticsLabel('Add 2 to Water'));
    expect(find.text('8 of 10 glasses'), findsWidgets);
    await tap(tester, find.bySemanticsLabel('Take 1 off Water'));
    expect(find.text('7 of 10 glasses'), findsWidgets);
    expect(
      (await live(db, 'water')).fold<double>(0, (sum, e) => sum + e.amount),
      7,
    );
  });

  group('an excuse (R6)', () {
    testWidgets('keeps the reason, and can be changed or removed', (
      tester,
    ) async {
      await openApp(tester);
      await tap(tester, find.text('Asr'));
      await tap(tester, find.text('Excuse it'));
      await tap(tester, find.text('Busy'));
      await tester.enterText(find.byType(TextField), 'Guests');
      await tap(tester, find.text('Save'));
      expect(find.text('Excused. Your streak is safe.'), findsOneWidget);
      // One circle fewer is expected of the day.
      expect(find.text('3 of 7 done'), findsOneWidget);

      await tap(tester, find.text('Asr'));
      expect(find.text('Busy, Guests'), findsOneWidget);
      await tap(tester, find.text('Excuse it'));
      expect(find.text('Guests'), findsOneWidget);
      await tap(tester, find.text('Remove the excuse'));
      expect(find.text('3 of 8 done'), findsOneWidget);
    });

    testWidgets('needs no reason', (tester) async {
      final db = await openApp(tester);
      await tap(tester, find.text('Asr'));
      await tap(tester, find.text('Excuse it'));
      expect(find.text('Remove the excuse'), findsNothing);
      await tap(tester, find.text('Save'));
      expect((await live(db, 'asr')).single.action, 'excuse');
    });
  });

  testWidgets('a past day is corrected in the sheet (R7)', (tester) async {
    final db = await openApp(tester);
    await tap(tester, find.text('25'));
    await tap(tester, find.text('Dhuhr'));
    await tap(tester, find.text('Done').last);
    final event = (await live(db, 'dhuhr', today.addDays(-1))).single;
    expect((event.action, event.source), ('done', 'later'));
  });

  group('the timer', () {
    testWidgets('goes on after the screen is closed', (tester) async {
      final clock = SampleClock(SampleClock().nowUtc());
      final db = await openApp(tester, clock: clock);
      await openTimer(tester);
      await tap(tester, find.text('Start').last);
      await tap(tester, find.bySemanticsLabel('Back'));
      expect(find.text('Timer running'), findsOneWidget);

      clock.now = clock.now!.add(const Duration(minutes: 20));
      await tap(tester, find.bySemanticsLabel('Continue Study'));
      expect(find.text('20:00'), findsOneWidget);
      await tap(tester, find.text('Finish and save'));
      expect((await live(db, 'study')).single.amount, 20);
      expect(find.text('20 of 30 minutes, 6:00\u00a0PM'), findsOneWidget);

      // Only what is missing is suggested the next time.
      await tap(tester, find.bySemanticsLabel('Continue Study'));
      expect(find.text('of 10 minutes'), findsOneWidget);
      expect(find.text('0:00'), findsOneWidget);
    });

    testWidgets('stands still while paused, and can be cleared', (
      tester,
    ) async {
      final clock = SampleClock(SampleClock().nowUtc());
      final db = await openApp(tester, clock: clock);
      await openTimer(tester);
      await tap(tester, find.text('Start').last);
      clock.now = clock.now!.add(const Duration(minutes: 5));
      await tap(tester, find.text('Pause'));
      clock.now = clock.now!.add(const Duration(minutes: 5));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('5:00'), findsOneWidget);
      await tap(tester, find.text('Clear the timer'));
      expect(find.text('0:00'), findsOneWidget);
      expect(await live(db, 'study'), isEmpty);
    });

    testWidgets('from before midnight says where it is saved', (tester) async {
      final clock = SampleClock(DateTime.utc(2027, 1, 26, 20, 50));
      final db = await openApp(tester, clock: clock);
      await openTimer(tester);
      await tap(tester, find.text('Start').last);
      clock.now = clock.now!.add(const Duration(minutes: 30));
      await tester.pump(const Duration(minutes: 1));
      await tester.pumpAndSettle();
      expect(
        find.text('Started 26 January. The minutes are saved on that day.'),
        findsOneWidget,
      );
      await tap(tester, find.text('Finish and save'));
      expect((await live(db, 'study')).single.amount, 30);
    });
  });

  testWidgets('leaving halfway keeps the finished steps (R11)', (tester) async {
    final db = await openApp(tester);
    await openSteps(tester, urdu: false);
    await tap(tester, find.text('Done'));
    await tap(tester, find.text('Skip this step'));
    expect(find.text('Dress'), findsOneWidget);
    await tap(tester, find.bySemanticsLabel('Back'));
    expect([for (final e in await live(db, 'morning')) e.detail], ['a']);

    // It goes on with the first step that is not done.
    await tap(tester, find.bySemanticsLabel('Continue Morning routine'));
    expect(find.text('Brush teeth'), findsOneWidget);
    await tap(tester, find.text('Skip this step'));
    await tap(tester, find.text('Done'));
    await tap(tester, find.text('Done'));
    expect(find.text('Finished'), findsOneWidget);
    expect(find.text('3 of 4 steps saved'), findsOneWidget);
    await tap(tester, find.text('Back to today'));
    expect(find.text('3 of 4 steps, 6:30\u00a0AM'), findsOneWidget);
  });

  testWidgets('a rating is answered, changed and taken back (R2)', (
    tester,
  ) async {
    final db = await openApp(tester, empty: true);
    await tap(tester, find.bySemanticsLabel('Add a routine'));
    await tester.enterText(find.byType(TextField), 'My day');
    await tap(tester, find.text('More settings'));
    await tap(tester, find.text('1 to 5'));
    await tap(tester, find.text('Save'));
    final id = (await db.select(db.routines).getSingle()).id;

    await tap(tester, find.bySemanticsLabel('Answer My day'));
    await tap(tester, find.text('2'));
    expect((await live(db, id)).single.amount, 2);
    expect(find.text('All done today'), findsOneWidget);
    await tap(tester, find.text('My day'));
    await tap(tester, find.text('5'));
    expect((await live(db, id)).single.amount, 5);
    await tap(tester, find.text('My day'));
    await tap(tester, find.text('Mark as not done'));
    expect(await live(db, id), isEmpty);
  });

  testWidgets('labels and touch targets', (tester) async {
    final handle = tester.ensureSemantics();
    Future<void> check() async {
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    }

    await openApp(tester);
    await tap(tester, find.text('Water'));
    await check();
    await tap(tester, find.text('Excuse it'));
    await check();
    await tap(tester, find.text('Save'));
    await openTimer(tester);
    await check();
    await tap(tester, find.bySemanticsLabel('Back'));
    await openSteps(tester, urdu: false);
    await check();
    handle.dispose();
  });
}
