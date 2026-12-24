import 'package:daytwine/core/clock.dart';
import 'package:daytwine/data/database/app_database.dart';
import 'package:drift/drift.dart';

/// Tuesday 26 January 2027, 4:20 PM in Riyadh, as in the prototype.
class SampleClock implements Clock {
  SampleClock([this.now]);

  DateTime? now;

  @override
  DateTime nowUtc() => now ?? DateTime.utc(2027, 1, 26, 13, 20);
}

/// The day shown in the prototype. For tests and the sample app only: these
/// names must never be part of the real app.
Future<void> addSampleDay(
  AppDatabase db, {
  bool urdu = false,
  bool month = false,
}) => db.transaction(() async {
  const urduTitles = {
    'fajr': 'فجر',
    'morning': 'صبح کا معمول',
    'dhuhr': 'ظہر',
    'water': 'پانی',
    'meals': 'کھانا',
    'asr': 'عصر',
    'study': 'پڑھائی',
    'call': 'بابا کو فون',
  };
  for (final (id, role) in [('personal', 'doer'), ('someone', 'helper')]) {
    await db
        .into(db.spaces)
        .insert(
          SpacesCompanion.insert(
            id: id,
            type: id == 'personal' ? 'personal' : 'shared',
            myRole: role,
            title: '',
          ),
        );
  }

  var order = 0;
  Future<void> routine(
    String id,
    String title,
    String colour, {
    String kind = 'tick',
    String slot = 'any',
    double target = 1,
    String? unit,
    String? prayer,
    String? steps,
    String space = 'personal',
  }) async {
    await db
        .into(db.routines)
        .insert(
          RoutinesCompanion.insert(
            id: id,
            spaceId: space,
            title: urdu ? urduTitles[id] ?? title : title,
            icon: id,
            kind: kind,
            unit: Value(unit),
            prayer: Value(prayer),
            colour: Value(colour),
            status: 'active',
            sortOrder: Value(order++),
            createdAt: 0,
            updatedAt: 0,
          ),
        );
    await db
        .into(db.routineVersions)
        .insert(
          RoutineVersionsCompanion.insert(
            routineId: id,
            fromDay: '2027-01-01',
            repeat: 'daily',
            target: Value(target),
            slots: '["$slot"]',
            steps: Value(steps),
          ),
        );
  }

  await routine('fajr', 'Fajr', 'indigo', slot: '05:16', prayer: 'fajr');
  await routine(
    'morning',
    'Morning routine',
    'sky',
    kind: 'steps',
    slot: '06:30',
    steps:
        '[{"id":"a","title":"Wash"},{"id":"b","title":"Brush teeth"}, '
        '{"id":"c","title":"Dress"},{"id":"d","title":"Tidy up"}]',
  );
  await routine('dhuhr', 'Dhuhr', 'indigo', slot: '12:06', prayer: 'dhuhr');
  await routine(
    'water',
    'Water',
    'leaf',
    kind: 'count',
    target: 10,
    unit: 'glasses',
  );
  await routine(
    'meals',
    'Meals',
    'clay',
    kind: 'count',
    target: 3,
    unit: 'meals',
  );
  await routine('asr', 'Asr', 'indigo', slot: '15:18', prayer: 'asr');
  await routine(
    'study',
    'Study',
    'plum',
    kind: 'timer',
    slot: '18:00',
    target: 30,
  );
  await routine('call', 'Call Baba', 'gold', slot: '18:00');
  await routine('helped', 'Someone else', 'rose', space: 'someone');

  var nextEvent = 0;
  Future<void> done(
    String routine,
    int day,
    int hour,
    int minute, {
    double amount = 1,
    String? step,
    String action = 'done',
  }) => db
      .into(db.events)
      .insert(
        EventsCompanion.insert(
          id: 'sample-${'${nextEvent++}'.padLeft(4, '0')}',
          spaceId: 'personal',
          routineId: routine,
          day: '2027-01-${'$day'.padLeft(2, '0')}',
          action: action,
          amount: Value(amount),
          detail: Value(step),
          doneAt:
              // Riyadh is 3 hours ahead of UTC.
              DateTime.utc(
                2027,
                1,
                day,
                hour - 3,
                minute,
              ).millisecondsSinceEpoch ~/
              1000,
          loggedAt: 0,
          zone: 'Asia/Riyadh',
          source: 'app',
        ),
      );

  Future<void> morning(int day) async {
    for (final step in ['a', 'b', 'c', 'd']) {
      await done('morning', day, 6, 50, step: step);
    }
  }

  // Which routines were missed on the six days before, as in the prototype.
  final missed = {
    if (month) ...{
      for (var day = 1; day < 20; day++)
        if (day != 13 && day != 14)
          day: {
            if (day % 7 == 3) 'fajr',
            if (day % 3 == 0) 'study',
            if (day % 4 == 1) 'water',
            if (day % 5 == 2) 'call',
          },
    },
    20: <String>{},
    21: {'study', 'call'},
    22: {'meals'},
    23: {'water'},
    24: {'fajr', 'water', 'study', 'asr'},
    25: {'dhuhr'},
  };
  for (final MapEntry(key: day, value: skipped) in missed.entries) {
    Future<void> unlessMissed(String id, Future<void> Function() log) async {
      if (!skipped.contains(id)) await log();
    }

    await unlessMissed('fajr', () => done('fajr', day, 5, 21));
    await unlessMissed('morning', () => morning(day));
    await unlessMissed('dhuhr', () => done('dhuhr', day, 12, 24));
    await unlessMissed('water', () => done('water', day, 17, 0, amount: 10));
    await unlessMissed('meals', () => done('meals', day, 19, 0, amount: 3));
    await unlessMissed('asr', () => done('asr', day, 15, 40));
    await unlessMissed('study', () => done('study', day, 18, 30, amount: 30));
    await unlessMissed('call', () => done('call', day, 20, 0));
  }

  if (month) {
    for (final day in [13, 14]) {
      for (final id in urduTitles.keys) {
        await done(id, day, 9, 0, action: 'excuse');
      }
    }
  }

  await done('fajr', 26, 5, 21);
  await morning(26);
  await done('dhuhr', 26, 12, 24);
  for (var glass = 0; glass < 6; glass++) {
    await done('water', 26, 9 + glass, 40);
  }
  await done('meals', 26, 7, 30);
  await done('meals', 26, 13, 15);
});
