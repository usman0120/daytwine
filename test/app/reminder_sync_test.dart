import 'dart:convert';

import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/reminders/reminder_sync.dart';
import 'package:daytwine/app/reminders/reminder_work.dart';
import 'package:daytwine/app/update_work.dart';
import 'package:daytwine/data/database/app_database.dart' hide Alarms;
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/data/remote/account_store.dart';
import 'package:daytwine/data/remote/accounts.dart';
import 'package:daytwine/domain/daily_card.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/focus_timer.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/domain/slot_time.dart';
import 'package:daytwine/platform/alarms.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../data/helpers.dart';
import '../support/fake_alarms.dart';
import '../support/open_app.dart';
import '../support/sample_day.dart';
import '../support/sample_people.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Tuesday, 4:20 PM in Riyadh.
  final today = Day(2027, 1, 26);
  late AppDatabase db;
  late FakeAlarms alarms;
  late SampleClock clock;
  late ProviderContainer app;
  late ReminderSync sync;

  ProviderContainer open() {
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(clock),
        phoneZoneProvider.overrideWithValue(Riyadh()),
        alarmsProvider.overrideWithValue(alarms),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  setUp(() {
    db = openTestDatabase();
    alarms = FakeAlarms();
    clock = SampleClock(DateTime.utc(2027, 1, 26, 13, 20));
    app = open();
    sync = app.read(reminderSyncProvider);
  });

  Future<String> add(
    String name, {
    TrackingKind kind = TrackingKind.tick,
    double target = 1,
    String? unit,
    int at = 20 * 60,
    bool reminded = true,
    List<DraftStep> steps = const [],
  }) => app
      .read(routineStoreProvider)
      .add(
        RoutineDraft(
          start: today,
          name: name,
          kind: kind,
          target: target,
          unit: unit,
          slots: [ExactTime(at)],
          steps: steps,
          reminder: reminded ? DraftReminder(minutes: at) : null,
        ),
      );

  Future<void> logIt(String id, {double amount = 1}) => app
      .read(dayLogProvider)
      .add((routineId: id, day: today, slot: 0), [NewLog.done(amount: amount)]);

  Future<double> amountOf(String id) async {
    final events = await db.select(db.events).get();
    return [
      for (final e in events)
        if (e.routineId == id && e.action == 'done') e.amount,
    ].fold<double>(0, (sum, amount) => sum + amount);
  }

  String payload(String id, {Day? day}) =>
      jsonEncode({'owner': id, 'day': '${day ?? today}', 'slot': 0});

  group('alarms', () {
    test('a routine without a reminder sets none', () async {
      await add('Walk', reminded: false);
      await sync.run();
      expect(alarms.waiting, isEmpty);
    });

    test('a week is set, and running again changes nothing', () async {
      await add('Walk');
      await sync.run();
      expect(alarms.waiting, hasLength(7));
      expect(alarms.sets, 7);
      await sync.run();
      expect(alarms.sets, 7);
      expect(alarms.cancels, 0);
    });

    test('logging takes away today only', () async {
      final id = await add('Walk');
      await sync.run();
      await logIt(id);
      await sync.run();
      expect(alarms.waiting, hasLength(6));
      expect(alarms.times.first, DateTime.utc(2027, 1, 27, 17));
    });

    test('one that has come goes away when it is done', () async {
      final id = await add('Walk');
      await sync.run();
      clock.now = DateTime.utc(2027, 1, 26, 17, 5);
      app.invalidate(nowProvider);
      await sync.run();
      // It is still on the screen of the phone.
      expect(alarms.times.first, DateTime.utc(2027, 1, 26, 17));
      await logIt(id);
      await sync.run();
      expect(alarms.times.first, DateTime.utc(2027, 1, 27, 17));
    });

    test('archiving takes all away', () async {
      final id = await add('Walk');
      await sync.run();
      await app.read(routineStoreProvider).archive(id, today: today);
      await sync.run();
      expect(alarms.waiting, isEmpty);
    });

    test('a new name shows in the reminders already set', () async {
      final id = await add('Walk');
      await sync.run();
      final store = app.read(routineStoreProvider);
      final saved = await store.read(id, today: today);
      await store.save(id, saved.draft.copyWith(name: 'Run'), today: today);
      await sync.run();
      expect(alarms.titles.toSet(), {'Run'});
      expect(alarms.waiting, hasLength(7));
    });

    test('a new time moves them', () async {
      final id = await add('Walk');
      await sync.run();
      final store = app.read(routineStoreProvider);
      final saved = await store.read(id, today: today);
      expect(saved.draft.reminder, const DraftReminder(minutes: 20 * 60));
      await store.save(
        id,
        saved.draft.copyWith(slots: [ExactTime(21 * 60)]),
        today: today,
      );
      await sync.run();
      expect(alarms.waiting, hasLength(7));
      expect(alarms.times.first, DateTime.utc(2027, 1, 26, 18));
    });

    test('after "Force stop" they are all given again', () async {
      await add('Walk');
      await sync.run();
      alarms.waiting.clear();
      await sync.run(fresh: true);
      expect(alarms.waiting, hasLength(7));
    });

    test('losing the exact time sets them again as plain ones', () async {
      await add('Walk');
      await sync.run();
      expect(alarms.waiting.values.every((a) => a.$2.isExact), isTrue);
      alarms.exact = false;
      await sync.run();
      expect(alarms.waiting, hasLength(7));
      expect(alarms.waiting.values.any((a) => a.$2.isExact), isFalse);
    });

    test('a running timer rings when its minutes are full', () async {
      final id = await add('Read', kind: TrackingKind.timer, target: 30);
      final timer = FocusTimer(day: today, goal: 30).start(clock.nowUtc());
      final key = (routineId: id, slot: 0);
      await app.read(timerStoreProvider).save(key, timer);
      await sync.run();
      expect(alarms.titles.first, 'Read: time is up');
      expect(alarms.times.first, DateTime.utc(2027, 1, 26, 13, 50));
      await app.read(timerStoreProvider).save(key, timer.pause(clock.nowUtc()));
      await sync.run();
      expect(alarms.waiting, hasLength(7));
    });
  });

  group('words', () {
    test('each kind has its own buttons', () async {
      await add('Walk', at: 18 * 60);
      await add(
        'Water',
        kind: TrackingKind.count,
        target: 8,
        unit: 'glasses',
        at: 19 * 60,
      );
      await add('Read', kind: TrackingKind.timer, target: 30);
      await add('Mood', kind: TrackingKind.rating, at: 21 * 60);
      await sync.run();
      final first = {
        for (final (_, content) in alarms.waiting.values)
          content.title: [for (final (button, _) in content.buttons) button],
      };
      expect(first, {
        'Walk': [AlarmButton.done, AlarmButton.later],
        'Water': [AlarmButton.done, AlarmButton.later],
        'Read': [AlarmButton.start, AlarmButton.later],
        'Mood': [AlarmButton.later],
      });
      final water = alarms.waiting.values
          .firstWhere((a) => a.$2.title == 'Water')
          .$2;
      expect(water.body, '0 of 8 glasses');
      expect(water.buttons.first.$2, '+1');
    });

    test('speak Urdu when the app does', () async {
      await add('Walk');
      await sync.speak('ur', use24Hours: false);
      await sync.run();
      expect(alarms.waiting.values.first.$2.buttons.last.$2, 'بعد میں');
    });

    test('can be hidden', () async {
      await add('Private');
      await app
          .read(settingsStoreProvider)
          .change((s) => s.copyWith(hideReminderText: true));
      await sync.run();
      for (final (_, content) in alarms.waiting.values) {
        expect('${content.title}${content.body}', isNot(contains('Private')));
      }
    });

    test('three at once are one, and it names them', () async {
      for (final name in ['A', 'B', 'C']) {
        await add(name);
      }
      await sync.run();
      expect(alarms.waiting, hasLength(7));
      expect(alarms.titles.first, '3 routines now');
      expect(alarms.waiting.values.first.$2.body, 'A, B, C');
    });

    test('no name is kept in the table of alarms', () async {
      await add('Private');
      await sync.run();
      final kept = await db.select(db.kv).get();
      expect(kept.map((k) => k.value).join(), isNot(contains('Private')));
    });
  });

  group('buttons', () {
    test('Done logs it without opening the app', () async {
      final id = await add('Walk');
      await sync.run();
      final work = app.read(reminderWorkProvider);
      await work.press(AlarmButton.done, payload(id));
      expect(await amountOf(id), 1);
      expect(alarms.waiting, hasLength(6));
      // A second press on an old reminder changes nothing.
      await work.press(AlarmButton.done, payload(id));
      expect(await amountOf(id), 1);
    });

    test('+1 adds one', () async {
      final id = await add(
        'Water',
        kind: TrackingKind.count,
        target: 8,
        unit: 'glasses',
      );
      final work = app.read(reminderWorkProvider);
      await work.press(AlarmButton.done, payload(id));
      await work.press(AlarmButton.done, payload(id));
      expect(await amountOf(id), 2);
    });

    test('Done after midnight counts for the day it was for', () async {
      final id = await add('Walk');
      clock.now = DateTime.utc(2027, 1, 26, 21, 30);
      app.dispose();
      app = open();
      await app.read(reminderWorkProvider).press(AlarmButton.done, payload(id));
      final event = (await db.select(db.events).get()).single;
      expect(event.day, '$today');
    });

    test('Later comes again in 15 minutes, until it is done', () async {
      final id = await add('Walk');
      await sync.run();
      clock.now = DateTime.utc(2027, 1, 26, 17, 1);
      final work = app.read(reminderWorkProvider);
      await work.press(AlarmButton.later, payload(id));
      expect(alarms.times, contains(DateTime.utc(2027, 1, 26, 17, 16)));
      await sync.run();
      expect(alarms.times, contains(DateTime.utc(2027, 1, 26, 17, 16)));
      await logIt(id);
      await sync.run();
      expect(alarms.times, isNot(contains(DateTime.utc(2027, 1, 26, 17, 16))));
    });

    test('damaged words are ignored', () async {
      final work = app.read(reminderWorkProvider);
      await work.press(AlarmButton.done, 'nonsense');
      await work.press(AlarmButton.done, '{"owner":1}');
      await work.press(AlarmButton.done, payload('gone'));
      expect(await db.select(db.events).get(), isEmpty);
    });
  });

  group('people', () {
    setUp(() async {
      await addSamplePeople(db);
      await takeAccount(db, (
        uid: 'me',
        email: '',
        name: 'Usman',
        way: SignInWay.email,
      ));
    });

    test('nothing comes until it is chosen', () async {
      await sync.run();
      expect(alarms.waiting, isEmpty);
    });

    test('a summary in the evening says how the day went (S5)', () async {
      await app.read(peopleStoreProvider).setSummaryAt('baba', 21 * 60);
      await sync.run();
      expect(alarms.waiting, hasLength(7));
      expect(alarms.times.first, DateTime.utc(2027, 1, 26, 18));
      final (_, first) = alarms.waiting.values.first;
      expect(first.title, contains('Baba'));
      expect(first.body, contains('4 of 5'));
      // Later days are not known yet.
      final (_, last) = alarms.waiting.values.last;
      expect(last.body, isNot(contains('of 5')));
    });

    test('an update that arrived is told once, when chosen', () async {
      await app.read(peopleStoreProvider).setTellsUpdates('baba', isOn: true);
      await sync.run();
      expect(alarms.titles.where((t) => t.contains('Baba')), hasLength(1));
      final sets = alarms.sets;
      await sync.run();
      expect(alarms.sets, sets);
      await db.customStatement('UPDATE inbox SET read_at = 1');
      await sync.run();
      expect(alarms.waiting, isEmpty);
    });

    test('"show me first" comes before the update goes (U4)', () async {
      final store = app.read(updateStoreProvider);
      await store.setAuto(isOn: true, today: today);
      await sync.run();
      expect(alarms.waiting, isEmpty);
      await store.change((c) => c.copyWith(showFirst: true));
      await sync.run();
      expect(alarms.times.first, DateTime.utc(2027, 1, 26, 18));
      await app.read(updateWorkProvider).run();
      expect(alarms.updateJob, DateTime.utc(2027, 1, 26, 18, 30));
      // Once it is sent there is nothing to look at today.
      final card = await store.build(
        today,
        today: today,
        choices: const CardChoices(),
      );
      await store.send(today, card, spaces: ['ammi']);
      await sync.run();
      expect(alarms.times.first, DateTime.utc(2027, 1, 27, 18));
      await store.setAuto(isOn: false, today: today);
      await app.read(updateWorkProvider).run();
      await sync.run();
      expect(alarms.updateJob, isNull);
      expect(alarms.waiting, isEmpty);
    });
  });
}
