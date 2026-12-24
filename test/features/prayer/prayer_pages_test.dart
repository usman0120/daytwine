import 'package:daytwine/data/database/app_database.dart' hide Alarms;
import 'package:daytwine/data/prayer_store.dart';
import 'package:daytwine/data/routine_store.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/prayer.dart';
import 'package:daytwine/domain/repeat_rule.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_phone.dart';
import '../../support/open_app.dart';
import '../../support/sample_day.dart';

const _riyadh = PrayerSettings(city: riyadhCity);

void main() {
  late AppDatabase db;

  Future<void> open(
    WidgetTester tester,
    String page, {
    bool dark = false,
    String language = 'en',
    double textScale = 1,
    double height = 844,
    PrayerSettings prayer = _riyadh,
    FakePhone? phone,
    SampleClock? clock,
    bool empty = false,
  }) async {
    db = await openApp(
      tester,
      dark: dark,
      language: language,
      textScale: textScale,
      size: Size(390, height),
      prayer: prayer,
      phone: phone,
      clock: clock,
      empty: empty,
    );
    tester.element(find.byType(Scaffold).last).go(page);
    await _settle(tester);
  }

  Future<PrayerSettings> saved() => PrayerStore(db).read();

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(text).first);
    await _settle(tester);
  }

  group('images', () {
    for (final (name, page) in [
      ('prays', '/settings/prays'),
      ('prayset', '/settings/prayset'),
      ('makeup', '/calendar/makeup'),
      ('ramadan', '/calendar/ramadan'),
      ('event', '/today/event'),
      ('today', '/today'),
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

    for (final (name, row) in [
      ('adjust', 'Adjust minutes'),
      ('hijri', 'Hijri date'),
    ]) {
      testWidgets(name, (tester) async {
        await open(tester, '/settings/prays');
        await tap(tester, row);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/$name.png'),
        );
      });
    }

    testWidgets('Ramadan after it began', (tester) async {
      await open(tester, '/calendar/ramadan');
      await tap(tester, 'Begin on 8 February');
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/ramadan_begun.png'),
      );
    });
  });

  testWidgets('a city is found by typing, and its method follows (P1, P2)', (
    tester,
  ) async {
    await open(tester, '/settings/prayset', prayer: const PrayerSettings());
    expect(find.text('Choose your city to see the times.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'karach');
    await _settle(tester);
    expect(find.text('Pakistan'), findsOneWidget);
    await tap(tester, 'Karachi');
    final now = await saved();
    expect(now.city!.zone, 'Asia/Karachi');
    expect(now.method, PrayerMethod.karachi);
    await tap(tester, 'Hanafi');
    expect((await saved()).asr, AsrRule.hanafi);
    expect(find.text('Fajr and Isha in summer'), findsNothing);
  });

  testWidgets('the phone may give a rough place, or not (P1)', (tester) async {
    final phone = FakePhone();
    await open(
      tester,
      '/settings/prayset',
      prayer: const PrayerSettings(),
      phone: phone,
    );
    await tap(tester, 'Use my approximate location');
    expect(find.textContaining('Choose your city from the list'), findsOne);
    phone.place = (latitude: 59.9, longitude: 10.7);
    await tap(tester, 'Use my approximate location');
    expect((await saved()).city!.name, 'Oslo');
    expect(find.text('Fajr and Isha in summer'), findsOneWidget);
    await tap(tester, 'Middle of the night');
    expect((await saved()).highLatitude, HighLatitudeRule.middleOfNight);
  });

  testWidgets('minutes go from -5 to 5 and move the time (P2)', (tester) async {
    await open(tester, '/settings/prays');
    await tap(tester, 'Adjust minutes');
    final fajr = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.text('Fajr'),
    );
    for (var i = 0; i < 2; i++) {
      await tester.tap(fajr);
      await tester.pump();
    }
    expect(find.textContaining('+2'), findsOneWidget);
    await tap(tester, 'Save');
    expect((await saved()).minutes, {Prayer.fajr: 2});
    expect(find.text('1 time changed'), findsOneWidget);
    await tap(tester, 'Adjust minutes');
    for (var i = 0; i < 4; i++) {
      await tester.tap(fajr);
      await tester.pump();
    }
    expect(find.textContaining('\u22125'), findsOneWidget);
  });

  testWidgets('the Hijri date follows the local sighting (P4)', (tester) async {
    await open(tester, '/settings/prays');
    expect(find.text('18 Shaban 1448, no correction'), findsOneWidget);
    await tap(tester, 'Hijri date');
    await tap(tester, '\u2066+1\u2069');
    expect(find.text('Today is 19 Shaban 1448'), findsOneWidget);
    await tap(tester, 'Save');
    expect((await saved()).hijriShift, 1);
    tester.element(find.byType(Scaffold).last).go('/today');
    await _settle(tester);
    expect(find.text('Tuesday 26 January, 19 Shaban 1448'), findsOneWidget);
  });

  testWidgets('one make-up prayer can be logged and undone (H5)', (
    tester,
  ) async {
    await open(tester, '/calendar/makeup');
    await tap(tester, 'Set starting numbers');
    for (final (i, number) in ['12', '4', '9', '3', '6'].indexed) {
      await tester.enterText(find.byType(TextField).at(i), number);
    }
    await tester.pump();
    await tap(tester, 'Save');
    expect(find.text('34 days'), findsOneWidget);
    await tap(tester, 'Log one');
    expect(find.text('11 left'), findsOneWidget);
    await tap(tester, 'Undo');
    expect(find.text('12 left'), findsOneWidget);
  });

  group('Today', () {
    testWidgets('asks about congregation only when wanted (P3)', (
      tester,
    ) async {
      await open(tester, '/today');
      await tester.longPress(find.text('Asr'));
      await _settle(tester);
      await tap(tester, 'In congregation');
      expect(find.textContaining('In congregation at 4:20'), findsOneWidget);
      await PrayerStore(db).change((s) => s.copyWith(askCongregation: false));
      await _settle(tester);
      await tester.longPress(find.text('Asr'));
      await _settle(tester);
      expect(find.text('In congregation'), findsNothing);
    });

    testWidgets('a prayer can be not required, and that stays here (P3)', (
      tester,
    ) async {
      await open(tester, '/today');
      await tester.longPress(find.text('Asr'));
      await _settle(tester);
      await tap(tester, 'Not required');
      expect(find.text('3 of 7 done'), findsOneWidget);
      for (final row in await db.select(db.outbox).get()) {
        expect(row.payload, isNot(contains('notRequired')));
      }
    });

    testWidgets('Dhuhr is Jumuah on Friday (P6)', (tester) async {
      final friday = SampleClock(DateTime.utc(2027, 1, 29, 13, 20));
      await open(tester, '/today', clock: friday);
      expect(find.text("Jumu'ah"), findsOneWidget);
      expect(find.text('Dhuhr'), findsNothing);
      await PrayerStore(db).change((s) => s.copyWith(jumuah: false));
      await _settle(tester);
      expect(find.text('Dhuhr'), findsOneWidget);
    });

    testWidgets('asks about Ramadan when it is near (P5)', (tester) async {
      final near = SampleClock(DateTime.utc(2027, 2, 7, 13, 20));
      await open(tester, '/today', clock: near);
      await tester.tap(find.textContaining('Ramadan is expected'));
      await _settle(tester);
      await tap(tester, 'Begin on 8 February');
      expect((await saved()).ramadanStart, Day(2027, 2, 8));
      tester.element(find.byType(Scaffold).last).go('/today');
      await _settle(tester);
      expect(find.textContaining('Ramadan is expected'), findsNothing);
    });
  });

  testWidgets('last night still has its Isha before Fajr', (tester) async {
    // 1:30 in the night to Wednesday.
    final night = SampleClock(DateTime.utc(2027, 1, 26, 10));
    await open(tester, '/today/pack?id=muslim', clock: night, empty: true);
    await tap(tester, 'Add to my day');
    night.now = DateTime.utc(2027, 1, 26, 22, 30);
    tester.element(find.byType(Scaffold).last).go('/today');
    await tester.pump(const Duration(minutes: 1));
    await _settle(tester);
    expect(find.textContaining('Last night'), findsOneWidget);
    await tester.tap(find.textContaining('Last night'));
    await _settle(tester);
    await tap(tester, 'Done now');
    final event = await db.select(db.events).getSingle();
    expect(event.day, '2027-01-26');
    expect(find.text('0 of 6 done'), findsOneWidget);
  });

  testWidgets('adding the prayers asks for a city (P1)', (tester) async {
    await open(
      tester,
      '/today/pack?id=muslim',
      empty: true,
      prayer: const PrayerSettings(),
    );
    await tap(tester, 'Add to my day');
    expect(find.text('Choose your city to see the times.'), findsOneWidget);
  });

  group('task or date (R3)', () {
    testWidgets('once, with a reminder the day before', (tester) async {
      await open(tester, '/today/event');
      await tester.enterText(find.byType(TextField), 'Renew the passport');
      await tap(tester, 'Reminder');
      await tap(tester, 'One day before');
      await tap(tester, 'OK');
      expect(find.textContaining('One day before, 9:00'), findsOneWidget);
      await tap(tester, 'Save');
      expect(find.text('Renew the passport'), findsWidgets);
      final row = await (db.select(
        db.routines,
      )..where((r) => r.title.equals('Renew the passport'))).getSingle();
      tester.element(find.byType(Scaffold).last).go('/today/edit?id=${row.id}');
      await _settle(tester);
      expect(find.text('Edit task or date'), findsOneWidget);
      expect(find.textContaining('One day before, 9:00'), findsOneWidget);
    });

    testWidgets('every year', (tester) async {
      await open(tester, '/today/event');
      await tester.enterText(find.byType(TextField), 'Birthday');
      await tap(tester, 'Every year');
      await tap(tester, 'Save');
      final row = await (db.select(
        db.routines,
      )..where((r) => r.title.equals('Birthday'))).getSingle();
      final saved = await RoutineStore(
        db,
        clock: SampleClock(),
      ).read(row.id, today: Day(2027, 1, 26));
      expect(saved.draft.repeat, Yearly(1, 26));
      expect(find.text('Birthday'), findsOneWidget);
    });
  });

  testWidgets('labels and touch targets meet the guidelines', (tester) async {
    final handle = tester.ensureSemantics();
    for (final page in [
      '/settings/prays',
      '/settings/prayset',
      '/calendar/makeup',
      '/calendar/ramadan',
      '/today/event',
    ]) {
      await open(tester, page);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    }
    handle.dispose();
  });
}

/// Reminders are planned and the city list is read off the fake clock.
Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 20)),
  );
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
}
