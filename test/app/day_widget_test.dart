import 'dart:convert';

import 'package:daytwine/app/day_widget_work.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/data/database/app_database.dart' hide Alarms;
import 'package:daytwine/domain/app_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_widget.dart';
import '../support/open_app.dart';

/// The widget on the home screen.
void main() {
  late FakeWidget widget;
  late AppDatabase db;
  setUp(() => widget = FakeWidget()..placed = true);

  Future<ProviderContainer> open(
    WidgetTester tester, {
    String language = 'en',
    bool empty = false,
  }) async {
    db = await openApp(
      tester,
      widget: widget,
      language: language,
      empty: empty,
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).last),
    );
  }

  testWidgets('it shows the day and the next routines', (tester) async {
    final app = await open(tester);
    expect(widget.shown['title'], 'Tuesday 26 January');
    expect(widget.shown['theme'], 'light');
    expect(widget.shown['rtl'], isFalse);
    expect(widget.rows.length, inInclusiveRange(4, 7));
    // The last done one stays in reach, and then what is next.
    expect(widget.rows.take(2).map((row) => row['done']), [true, false]);
    expect(widget.shown['open'], 1);
    expect(widget.shown['bar'], isNotEmpty);
    // It draws itself again at the next prayer, or tomorrow.
    final until = widget.shown['until']! as int;
    expect(
      until,
      greaterThan(app.read(clockProvider).nowUtc().millisecondsSinceEpoch),
    );
    expect(
      until,
      lessThanOrEqualTo(DateTime.utc(2027, 1, 26, 21).millisecondsSinceEpoch),
    );
    await app
        .read(settingsStoreProvider)
        .change((s) => s.copyWith(theme: ThemeChoice.dark));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(widget.shown['theme'], 'dark');
  });

  Map<String, Object?> rowOf(String key) =>
      widget.rows.firstWhere((row) => row['key'] == key);

  testWidgets('a tap logs once, and another takes it back', (tester) async {
    final app = await open(tester);
    final before = widget.rows.firstWhere(
      (row) =>
          row['page'] == null &&
          row['done'] == false &&
          (row['after']! as List).length == 1 &&
          jsonEncode(row['after']).contains('Done'),
    );
    final key = before['key']! as String;
    final work = app.read(dayWidgetWorkProvider);
    final count = widget.shown['count'];
    await work.tap(key);
    // A second tap came before the widget was drawn again.
    await work.tap(key);
    await tester.pumpAndSettle();
    expect(rowOf(key)['done'], isTrue);
    expect(widget.shown['count'], isNot(count));
    final routine = (jsonDecode(key) as Map<String, Object?>)['owner'];
    expect(
      (await db.select(db.events).get()).where(
        (e) => e.routineId == routine && e.day == '2027-01-26',
      ),
      hasLength(1),
    );
    await work.tap(key, undo: true);
    await work.tap(key, undo: true);
    expect(rowOf(key)['done'], isFalse);
    expect(rowOf(key)['detail'], before['detail']);
    expect(widget.shown['count'], count);
  });

  testWidgets('an amount goes up and shows what comes next', (tester) async {
    final app = await open(tester);
    final before = widget.rows.firstWhere(
      (row) => (row['after']! as List).length > 1,
    );
    final key = before['key']! as String;
    final after = (before['after']! as List).cast<Map<String, Object?>>();
    final work = app.read(dayWidgetWorkProvider);
    for (final step in after) {
      expect(rowOf(key)['done'], isFalse);
      await work.tap(key);
      // What the phone showed at once was right.
      expect(rowOf(key)['detail'], step['detail']);
      expect(rowOf(key)['done'], step['done']);
    }
    // Only the last part is taken back.
    final undone = rowOf(key)['undo'];
    await work.tap(key, undo: true);
    expect(rowOf(key)['detail'], undone);
    expect(rowOf(key)['done'], isFalse);
    expect(rowOf(key)['after'], hasLength(1));
  });

  testWidgets('an early answer does not hide a later tap', (tester) async {
    final app = await open(tester);
    final before = widget.shown;
    widget.lastTurn = 2;
    final key = before['rows']! as List;
    final row = key.cast<Map<String, Object?>>().firstWhere(
      (row) => row['done'] == false && row['page'] == null,
    );
    final work = app.read(dayWidgetWorkProvider);
    await work.tap(row['key']! as String, turn: 1);
    expect(widget.shown, same(before));
    await work.tap(row['key']! as String, undo: true, turn: 2);
    expect(widget.shown, isNot(same(before)));
  });

  testWidgets('a damaged or old tap does nothing', (tester) async {
    final app = await open(tester);
    final before = (await db.select(db.events).get()).length;
    await app.read(dayWidgetWorkProvider).tap('nonsense');
    await app
        .read(dayWidgetWorkProvider)
        .tap('{"owner":"gone","day":"2027-01-26","slot":0}');
    expect((await db.select(db.events).get()).length, before);
  });

  testWidgets('Urdu reads from the other side', (tester) async {
    await open(tester, language: 'ur');
    expect(widget.shown['rtl'], isTrue);
  });

  testWidgets('with the app lock it names nothing', (tester) async {
    final app = await open(tester);
    await app
        .read(appLockProvider.notifier)
        .change(title: 'Unlock', isOn: true);
    await app.read(dayWidgetWorkProvider).run();
    expect(widget.rows, isEmpty);
    expect(widget.shown['empty'], 'Daytwine is locked');
  });

  testWidgets('an empty day says so', (tester) async {
    await open(tester, empty: true);
    expect(widget.rows, isEmpty);
    expect(widget.shown['empty'], 'Nothing planned');
  });

  testWidgets('without the widget nothing is prepared', (tester) async {
    widget.placed = false;
    await open(tester);
    expect(widget.shown, isEmpty);
  });

  testWidgets('Android offers it, or we say how', (tester) async {
    await open(tester);
    GoRouter.of(tester.element(find.byType(Scaffold).last))
        .go('/settings/rems');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Home screen widget'));
    await tester.tap(find.text('Home screen widget'));
    await tester.pumpAndSettle();
    expect(widget.offers, 1);
    widget.canOffer = false;
    await tester.tap(find.text('Home screen widget'));
    await tester.pumpAndSettle();
    expect(find.textContaining('choose Widgets'), findsOneWidget);
  });
}
