import 'package:daytwine/data/database/app_database.dart' hide Alarms;
import 'package:daytwine/data/people_store.dart';
import 'package:daytwine/data/remote/sharing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/open_app.dart';
import '../../support/sample_people.dart';

/// Every page about other people, as pictures.
void main() {
  Future<AppDatabase> open(
    WidgetTester tester,
    String page, {
    bool dark = false,
    String language = 'en',
    double textScale = 1,
    double height = 844,
  }) async {
    final db = await openApp(
      tester,
      account: me,
      dark: dark,
      language: language,
      textScale: textScale,
      size: Size(390, height),
    );
    await addSamplePeople(db, sent: page.contains('cardmine'));
    if (page.contains('changed')) {
      await db.customStatement(
        "UPDATE routines SET changed_by = 'sara' WHERE id = 'm1'",
      );
    }
    db.markTablesUpdated(db.allTables);
    await settle(tester);
    final router = GoRouter.of(tester.element(find.byType(Scaffold).last));
    if (page == 'accept') {
      router.go('/people/accept', extra: await invitation(db));
    } else {
      if (page.endsWith('planpick')) {
        router.go('/people/planwho');
        await settle(tester);
        await tester.enterText(find.byType(TextField), 'Baba');
        await tester.pumpAndSettle();
        router.push('/people/planpick').ignore();
        await settle(tester);
        return db;
      }
      router.go(page);
    }
    await settle(tester);
    return db;
  }

  for (final (name, page) in [
    ('people', '/people'),
    ('person', '/people/person?id=baba'),
    ('person_both', '/people/person?id=sara'),
    ('pmanage', '/people/pmanage?id=baba'),
    ('planwho', '/people/planwho'),
    ('planpick', '/people/planpick'),
    ('planinvite', '/people/planinvite?id=bilal'),
    ('planpending', '/people/planpending?id=bilal'),
    ('code', '/people/code'),
    ('accept', 'accept'),
    ('suggest', '/people/suggest?id=baba'),
    ('suggested', '/people/suggested?id=new'),
    ('safe', '/people/safe'),
    ('safereport', '/people/safereport'),
    ('share', '/people/share'),
    ('edit_theirs', '/today/edit?id=b4&plan=baba'),
    ('routine_changed', '/today/routine?id=m1&changed=1'),
    ('cards', '/updates/cards'),
    ('card', '/updates/card?space=baba&day=2027-01-25'),
    ('card_answered', '/updates/card?space=sara&day=2027-01-24'),
    ('cardmine', '/updates/cardmine?day=2027-01-26'),
    ('preview', '/updates/preview'),
    ('review_send', '/updates/review'),
    ('auto', '/updates/auto'),
    ('inbox_people', '/today/inbox'),
  ]) {
    group(name, () {
      for (final (mode, dark, language, scale) in [
        ('light', false, 'en', 1.0),
        ('dark', true, 'en', 1.0),
        ('urdu', false, 'ur', 1.0),
        ('text_200', false, 'en', 2.0),
        ('urdu_200', false, 'ur', 2.0),
      ]) {
        testWidgets('image $mode', (tester) async {
          await open(
            tester,
            page,
            dark: dark,
            language: language,
            textScale: scale,
            height: scale == 1 ? 844 : 1500,
          );
          // Nothing may be cut off, also where no picture is kept.
          expect(tester.takeException(), isNull);
          if (mode == 'urdu_200') return;
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('goldens/${name}_$mode.png'),
          );
        });
      }
    });
  }
}

/// Streams of the database arrive in real time, not in the time of a test.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(seconds: 1));
  }
  await tester.pumpAndSettle();
}

/// An invite as it arrives, with the routines of Bilal's plan in it.
Future<Invitation> invitation(AppDatabase db) async => Invitation(
  code: 'K7M4QX92TB',
  space: 'other',
  role: PlanRole.doer,
  from: 'Usman',
  to: 'Bilal',
  note: 'I made this for you. Try it with me?',
  zone: 'Asia/Karachi',
  pairCode: null,
  routines: [
    for (final id in ['w1', 'w2'])
      InvitedRoutine(
        id,
        (await (db.select(
          db.routines,
        )..where((r) => r.id.equals(id))).getSingle()).toCompanion(false),
        [
          (await (db.select(
            db.routineVersions,
          )..where((v) => v.routineId.equals(id))).getSingle()).toCompanion(
            false,
          ),
        ],
      ),
  ],
);
