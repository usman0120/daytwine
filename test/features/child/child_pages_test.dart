import 'package:daytwine/app/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/open_app.dart';
import '../../support/sample_child.dart';
import '../people/people_pages_test.dart' show settle;

/// Every page about a child, as pictures.
void main() {
  for (final name in [
    'childnew',
    'childhome',
    'child',
    'confirm',
    'childsteps',
    'people',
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
          final db = await openApp(
            tester,
            empty: true,
            dark: dark,
            language: language,
            textScale: scale,
            size: Size(390, scale == 1 ? 844 : 1500),
          );
          final id = await addSampleChild(db, urdu: language == 'ur');
          await settle(tester);
          final context = tester.element(find.byType(Scaffold).last);
          if (name == 'child') {
            await ProviderScope.containerOf(context)
                .read(childModeProvider.notifier)
                .change(id);
          } else {
            GoRouter.of(context)
                .go(name == 'people' ? '/people' : '/people/$name?id=$id');
          }
          await settle(tester);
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
