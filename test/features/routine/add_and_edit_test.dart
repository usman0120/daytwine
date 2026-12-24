import 'package:daytwine/app/app.dart';
import 'package:daytwine/data/database/app_database.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/open_app.dart';
import '../../support/sample_day.dart';

void main() {
  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Through the sheet that a routine's name opens.
  Future<void> openEdit(WidgetTester tester, {bool urdu = false}) async {
    await tap(tester, find.text(urdu ? 'پانی' : 'Water'));
    await tap(tester, find.text(urdu ? 'تبدیل کریں' : 'Edit'));
  }

  Finder addButton(String language) => find.bySemanticsLabel(
    language == 'ur' ? 'نیا معمول شامل کریں' : 'Add a routine',
  );

  Future<RoutineRow> newest(AppDatabase db) async =>
      (await db.select(db.routines).get()).last;

  Future<RoutineVersionRow> versionOf(AppDatabase db, String id) async =>
      (await db.select(db.routineVersions).get()).lastWhere(
        (v) => v.routineId == id,
      );

  group('images', () {
    final night = SampleClock(DateTime.utc(2027, 1, 26, 20));
    for (final (name, dark, language, scale, height) in [
      ('light', false, 'en', 1.0, 844.0),
      ('dark', true, 'en', 1.0, 844.0),
      ('urdu', false, 'ur', 1.0, 844.0),
      ('text_200', false, 'en', 2.0, 1700.0),
      ('urdu_200', false, 'ur', 2.0, 1700.0),
    ]) {
      testWidgets('add $name', (tester) async {
        await openApp(
          tester,
          dark: dark,
          language: language,
          textScale: scale,
          size: Size(390, height),
          clock: dark ? night : null,
        );
        await tap(tester, addButton(language));
        await expectLater(
          find.byType(DaytwineApp),
          matchesGoldenFile('goldens/add_$name.png'),
        );
      });

      testWidgets('edit $name', (tester) async {
        await openApp(
          tester,
          dark: dark,
          language: language,
          textScale: scale,
          size: Size(390, height),
        );
        await openEdit(tester, urdu: language == 'ur');
        await expectLater(
          find.byType(DaytwineApp),
          matchesGoldenFile('goldens/edit_$name.png'),
        );
      });
    }

    testWidgets('choosing days', (tester) async {
      await openApp(tester);
      await tap(tester, addButton('en'));
      await tap(tester, find.text('every day'));
      await tap(tester, find.text('Chosen days'));
      await expectLater(
        find.byType(DaytwineApp),
        matchesGoldenFile('goldens/add_days.png'),
      );
    });

    testWidgets('choosing an amount in Urdu', (tester) async {
      await openApp(tester, language: 'ur');
      await tap(tester, addButton('ur'));
      await tap(tester, find.text('ایک بار'));
      await tap(tester, find.text('گنتی'));
      await expectLater(
        find.byType(DaytwineApp),
        matchesGoldenFile('goldens/add_amount_urdu.png'),
      );
    });

    testWidgets('new with steps', (tester) async {
      await openApp(tester, size: const Size(390, 1200));
      await tap(tester, addButton('en'));
      await tap(tester, find.text('More settings'));
      await tap(tester, find.text('Steps'));
      await expectLater(
        find.byType(DaytwineApp),
        matchesGoldenFile('goldens/new_steps.png'),
      );
    });
  });

  testWidgets('a typed routine is saved in three taps (R1)', (tester) async {
    final db = await openApp(tester, empty: true);
    await tap(tester, addButton('en'));
    // Nothing happens without a name.
    await tap(tester, find.text('Add to my day'));
    expect(await db.select(db.routines).get(), isEmpty);

    await tester.enterText(find.byType(TextField), 'Walk after dinner');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Add to my day'));
    expect(find.text('0 of 1 done'), findsOneWidget);
    expect(find.text('Walk after dinner'), findsOneWidget);
    expect(find.text('Any time today'), findsOneWidget);
  });

  testWidgets('the sentence sets amount, days and time (R2, R3, R4)', (
    tester,
  ) async {
    final db = await openApp(tester, empty: true);
    await tap(tester, addButton('en'));
    await tester.enterText(find.byType(TextField), 'Drink');
    await tester.pumpAndSettle();
    await tap(tester, find.text('once'));
    await tap(tester, find.text('Count'));
    await tester.enterText(find.byType(TextField).at(1), '2,000');
    await tester.pumpAndSettle();
    await tap(tester, find.text('ml'));
    expect(find.text('2,000 ml'), findsOneWidget);

    await tap(tester, find.text('every day'));
    await tap(tester, find.text('Chosen days'));
    expect(find.text('on weekdays'), findsOneWidget);
    await tap(tester, find.text('Wed').last);
    expect(find.text('on Mon, Tue, Thu, Fri'), findsOneWidget);

    await tap(tester, find.text('any time'));
    await tap(tester, find.text('Evening'));
    await tap(tester, find.text('Morning'));
    expect(find.text('in the morning, in the evening'), findsOneWidget);

    await tap(tester, find.text('Add to my day'));
    final routine = await newest(db);
    final version = await versionOf(db, routine.id);
    expect((routine.kind, routine.unit), ('count', 'ml'));
    expect((version.target, version.repeat), (2000, 'weekdays:1,2,4,5'));
    expect(version.slots, '["morning","evening"]');
    // Large targets get large quick buttons (R10).
    expect(find.text('+250'), findsNWidgets(2));
  });

  testWidgets('an empty number cannot be saved', (tester) async {
    await openApp(tester, empty: true);
    await tap(tester, addButton('en'));
    await tester.enterText(find.byType(TextField), 'Drink');
    await tap(tester, find.text('once'));
    await tap(tester, find.text('Count'));
    await tester.enterText(find.byType(TextField).at(1), '');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Add to my day'));
    expect(find.text('Add to my day'), findsOneWidget);
  });

  testWidgets('More settings keeps the name, and saves steps', (tester) async {
    final db = await openApp(tester, empty: true);
    await tap(tester, addButton('en'));
    await tester.enterText(find.byType(TextField), 'Bedtime');
    await tap(tester, find.text('More settings'));
    expect(find.text('New routine'), findsOneWidget);
    expect(find.text('Bedtime'), findsOneWidget);

    await tap(tester, find.text('Steps'));
    await tester.enterText(find.byType(TextField).at(1), 'Wash');
    await tap(tester, find.text('Add a step'));
    await tester.enterText(find.byType(TextField).at(2), 'Story');
    await tap(tester, find.text('Add a step'));
    await tester.enterText(find.byType(TextField).at(3), 'Mistake');
    await tap(tester, find.bySemanticsLabel('Remove Step 3'));
    await tap(tester, find.bySemanticsLabel('Plum'));
    await tap(tester, find.text('Save'));

    expect(find.text('2 steps'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
    expect((await newest(db)).colour, 'plum');
  });

  testWidgets('a new target leaves past days alone (R9)', (tester) async {
    final db = await openApp(tester, size: const Size(390, 1400));
    await openEdit(tester);
    await tap(tester, find.text('10 glasses'));
    await tester.enterText(find.byType(TextField).at(1), '6');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Save'));
    expect(find.text('4 of 8 done'), findsOneWidget);
    expect(find.text('6 of 6 glasses'), findsOneWidget);
    expect(
      [
        for (final v in await db.select(db.routineVersions).get())
          if (v.routineId == 'water') (v.fromDay, v.target),
      ],
      [('2027-01-01', 10), ('2027-01-26', 6)],
    );
  });

  testWidgets('the type is fixed once there is history', (tester) async {
    await openApp(tester);
    await openEdit(tester);
    await tap(tester, find.text('Timer'));
    expect(find.text('10 glasses'), findsOneWidget);
    expect(find.textContaining('This routine has history'), findsOneWidget);
  });

  testWidgets('a start date in the future leaves today free', (tester) async {
    final db = await openApp(tester, empty: true, size: const Size(390, 1400));
    await tap(tester, addButton('en'));
    await tester.enterText(find.byType(TextField), 'Course');
    await tap(tester, find.text('More settings'));
    await tap(tester, find.text('Start and end dates'));
    await tap(tester, find.text('Start date'));
    await tap(tester, find.text('29'));
    // The date picker closes before the sheet does.
    await tap(tester, find.text('OK').last);
    await tap(tester, find.text('OK'));
    expect(find.text('Starts 29 January 2027, no end'), findsOneWidget);
    await tap(tester, find.text('Save'));
    expect(find.text('Nothing planned'), findsOneWidget);
    final version = await versionOf(db, (await newest(db)).id);
    expect(version.fromDay, '2027-01-29');
  });

  testWidgets('the clock and battery stay readable on Edit', (tester) async {
    Brightness? icons() => SystemChrome.latestStyle?.statusBarIconBrightness;
    for (final dark in [true, false]) {
      tester.view.padding = const FakeViewPadding(top: 40);
      await openApp(tester, dark: dark);
      // The day sky on Today needs dark icons in both themes.
      expect(icons(), Brightness.dark);
      await openEdit(tester);
      expect(icons(), dark ? Brightness.light : Brightness.dark);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('labels and touch targets meet the guidelines', (tester) async {
    final handle = tester.ensureSemantics();
    await openApp(tester);
    await tap(tester, addButton('en'));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await tap(tester, find.text('More settings'));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });
}
