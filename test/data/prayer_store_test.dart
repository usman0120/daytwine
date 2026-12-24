import 'dart:io';

import 'package:daytwine/core/clock.dart';
import 'package:daytwine/data/city_list.dart';
import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/data/makeup_store.dart';
import 'package:daytwine/data/pause_store.dart';
import 'package:daytwine/data/prayer_store.dart';
import 'package:daytwine/data/ramadan_store.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/data/routine_store.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/excuse.dart';
import 'package:daytwine/domain/pack.dart';
import 'package:daytwine/domain/prayer.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/open_app.dart';
import '../support/sample_day.dart';
import 'helpers.dart';

void main() {
  final today = Day(2027, 1, 26);
  final Clock clock = SampleClock();
  late AppDatabase db;
  late DayLog log;
  late RoutineStore routines;

  setUp(() {
    db = openTestDatabase();
    log = DayLog(db, clock: clock, zoneName: () async => 'Asia/Riyadh');
    routines = RoutineStore(db, clock: clock);
  });

  Future<DayStatus> statusOf(String id, Day day) async {
    final all = await readRoutineDays(
      db,
      from: Day(2027, 1, 1),
      to: today.addDays(60),
      today: today,
    );
    return all.firstWhere((r) => r.id == id).judge.resultOn(day).status;
  }

  test('the choices are kept, and one change keeps the rest', () async {
    final store = PrayerStore(db);
    expect((await store.read()).city, isNull);
    await store.change((s) => s.copyWith(city: riyadhCity));
    await store.change((s) => s.copyWith(hijriShift: 1));
    final saved = await store.read();
    expect((saved.city, saved.hijriShift), (riyadhCity, 1));
  });

  group('make-up prayers (H5)', () {
    late MakeupStore store;

    setUp(() async {
      await addSampleDay(db);
      store = MakeupStore(db, log);
    });

    Future<int> left(Prayer prayer) async =>
        (await store.read(today: today))[prayer]!.left;

    test(
      'logging one takes exactly one away, and undo brings it back',
      () async {
        await store.setLeft({Prayer.asr: 12, Prayer.fajr: 3}, today: today);
        expect(await left(Prayer.asr), 12);
        final undo = await store.logOne(Prayer.asr, today: today);
        expect(await left(Prayer.asr), 11);
        expect(await left(Prayer.fajr), 3);
        await undo();
        expect(await left(Prayer.asr), 12);
      },
    );

    test('it never changes the original day', () async {
      final missedDay = today.addDays(-2);
      final before = await statusOf('asr', missedDay);
      final open = await statusOf('asr', today);
      await store.setLeft({Prayer.asr: 1}, today: today);
      await store.logOne(Prayer.asr, today: today);
      expect(await statusOf('asr', missedDay), before);
      expect(await statusOf('asr', today), open);
    });

    test('counts what was missed, but nothing excused or paused', () async {
      final begin = await left(Prayer.asr);
      expect(begin, greaterThan(1));
      final missed = [
        for (var i = 1; i < 14; i++)
          if (await statusOf('asr', today.addDays(-i)) == DayStatus.missed)
            today.addDays(-i),
      ];
      await log.excuse((
        routineId: 'asr',
        day: missed.first,
        slot: 0,
      ), reason: Reason(kind: ReasonKind.notRequired));
      expect(await left(Prayer.asr), begin - 1);
      await PauseStore(db).start(today: Day(2026, 1, 1), onlyPrayers: true);
      expect(await left(Prayer.asr), 0);
    });

    test('a new number begins from today', () async {
      await store.setLeft({Prayer.asr: 40}, today: today);
      await store.logOne(Prayer.asr, today: today);
      await store.setLeft({Prayer.asr: 20}, today: today);
      expect(await left(Prayer.asr), 20);
      expect(
        () => store.setLeft({Prayer.asr: -1}, today: today),
        throwsArgumentError,
      );
    });

    test('goes on after an edit and after archiving', () async {
      await store.setLeft({Prayer.asr: 5}, today: today);
      await store.logOne(Prayer.asr, today: today);
      final saved = await routines.read('asr', today: today);
      await routines.save(
        'asr',
        saved.draft.copyWith(name: 'Asr prayer'),
        today: today,
      );
      await routines.archive('asr', today: today);
      expect(await left(Prayer.asr), 4);
    });
  });

  test('the private pause rests prayers and fasts only (P7)', () async {
    await addSampleDay(db);
    final store = PauseStore(db);
    await store.start(today: today, onlyPrayers: true);
    expect(await statusOf('asr', today), DayStatus.paused);
    expect(await statusOf('water', today), isNot(DayStatus.paused));
    // The ordinary pause does not see it, so it never tells.
    expect(await store.watch(today).first, isNull);
    await store.end(today: today, onlyPrayers: true);
    expect(await statusOf('asr', today), DayStatus.open);
  });

  test('the prayer part can be turned off and back on', () async {
    await addSampleDay(db);
    final store = PrayerStore(db);
    expect(await store.watchIsOn().first, isTrue);
    final undo = await routines.archivePrayers(today: today);
    expect(await store.watchIsOn().first, isFalse);
    await undo();
    expect(await store.watchIsOn().first, isTrue);
  });

  group('Ramadan (P5)', () {
    final start = Day(2027, 2, 8);
    final chosen = readPacks({
      'ramadan': {
        'colour': 'indigo',
        'routines': [
          {
            'id': 'fast',
            'title': 'fast',
            'faith': 'fast',
            'slots': ['maghrib'],
          },
          {'id': 'quran', 'title': 'quran', 'faith': 'quran'},
        ],
      },
    })['ramadan']!.routines;
    late RamadanStore store;
    setUp(() => store = RamadanStore(db, routines));

    Future<Map<String, List<Day>>> dueDays({Day? on}) async {
      final all = await readRoutineDays(
        db,
        from: start.addDays(-3),
        to: start.addDays(40),
        today: on ?? today,
      );
      return {
        for (final routine in all)
          if (!routine.isArchived)
            routine.title: [
              for (var i = -3; i < 40; i++)
                if (routine.judge.resultOn(start.addDays(i)).status !=
                    DayStatus.notDue)
                  start.addDays(i),
            ],
      };
    }

    test('begins on the confirmed day and ends by itself', () async {
      await store.begin(start, chosen, today: today);
      final days = await dueDays();
      expect(days.keys, unorderedEquals(['fast', 'quran']));
      expect(days['fast']!.first, start);
      expect(days['fast']!.last, start.addDays(29));
      final settings = await PrayerStore(db).read();
      expect(settings.isRamadan(start), isTrue);
      expect(settings.isRamadan(start.addDays(-1)), isFalse);
    });

    test('can have 29 days, also when told on the last evening', () async {
      await store.begin(start, chosen, today: today);
      final evening = start.addDays(28);
      await store.setDays(29, today: evening);
      expect((await dueDays(on: evening))['fast']!.last, evening);
      await store.setDays(30, today: evening);
      expect((await dueDays(on: evening))['fast']!.last, start.addDays(29));
      await store.setDays(29, today: evening.addDays(1));
      expect((await dueDays(on: evening))['fast']!.last, evening);
    });

    test('began by mistake, it goes away', () async {
      await store.begin(start, chosen, today: today);
      await store.stop(today: today);
      expect(await dueDays(), isEmpty);
      expect((await PrayerStore(db).read()).ramadanStart, isNull);
    });
  });

  group('cities (P1)', () {
    final cities = CityList.read(
      File('assets/cities.tsv.gz').readAsBytesSync(),
    );

    test('are found in English and Urdu, the largest first', () {
      expect(cities.search('karach').first.name, 'Karachi');
      expect(cities.search('کراچی').first.name, 'Karachi');
      expect(cities.search('LAHORE').first.country, 'PK');
      expect(cities.search('london').first.country, 'GB');
      expect(cities.search('zzzz'), isEmpty);
      expect(cities.search('a').length, 8);
    });

    test('the nearest one is found from a rough place', () {
      expect(cities.nearest(33.70, 73.05).name, 'Islamabad');
      expect(cities.nearest(24.7, 46.7).name, 'Riyadh');
    });

    test('every country has a name in both languages', () {
      final countries = {
        for (final line in File('assets/countries.tsv').readAsLinesSync())
          if (line.split('\t') case [final code, final en, final ur]
              when en.isNotEmpty && ur.isNotEmpty)
            code,
      };
      for (final place in ['karachi', 'riyadh', 'oslo', 'toronto']) {
        expect(countries, contains(cities.search(place).first.country));
      }
      expect(countries.length, greaterThan(200));
    });
  });
}
