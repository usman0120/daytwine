import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/routine_history.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/domain/streaks.dart';
import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  late AppDatabase db;

  Future<void> addRoutine(
    String id, {
    String space = 'personal',
    String kind = 'count',
    String? prayer,
  }) => db
      .into(db.routines)
      .insert(
        RoutinesCompanion.insert(
          id: id,
          spaceId: space,
          title: 'Example',
          icon: 'drop',
          kind: kind,
          prayer: Value(prayer),
          status: 'active',
          createdAt: 0,
          updatedAt: 0,
        ),
      );

  Future<void> addVersion(
    String routine,
    String from, {
    double target = 1,
    String slots = '["any"]',
    String? steps,
  }) => db
      .into(db.routineVersions)
      .insert(
        RoutineVersionsCompanion.insert(
          routineId: routine,
          fromDay: from,
          repeat: 'daily',
          target: Value(target),
          slots: slots,
          steps: Value(steps),
        ),
      );

  var nextId = 0;
  Future<String> addEvent(
    String routine,
    String day, {
    double amount = 1,
    String action = 'done',
    String? detail,
    String? target,
  }) async {
    final id = 'event-${nextId++}';
    await db
        .into(db.events)
        .insert(
          EventsCompanion.insert(
            id: id,
            spaceId: 'personal',
            routineId: routine,
            day: day,
            action: action,
            amount: Value(amount),
            detail: Value(detail),
            targetEvent: Value(target),
            doneAt: 0,
            loggedAt: 0,
            zone: 'Asia/Karachi',
            source: 'app',
          ),
        );
    return id;
  }

  Future<void> addPause(
    String from,
    String to, {
    String space = 'personal',
    String? routine,
    bool onlyPrayers = false,
  }) => db
      .into(db.pauses)
      .insert(
        PausesCompanion.insert(
          id: 'pause-${nextId++}',
          spaceId: space,
          fromDay: from,
          toDay: Value(to),
          routineId: Value(routine),
          onlyPrayers: Value(onlyPrayers ? 1 : 0),
        ),
      );

  Future<DayJudge> judge(String routine, String today) async =>
      (await readRoutineHistory(db, routine)).judge(today: Day.parse(today));

  DayStatus statusOf(DayJudge judge, String day) =>
      judge.resultOn(Day.parse(day)).status;

  setUp(() async {
    db = openTestDatabase();
    for (final space in ['personal', 'other']) {
      await db
          .into(db.spaces)
          .insert(
            SpacesCompanion.insert(
              id: space,
              type: 'personal',
              myRole: 'doer',
              title: '',
            ),
          );
    }
  });

  test('saved rows give the right days and streak (R6, R8, R9, H3)', () async {
    await addRoutine('water');
    await addRoutine('walk');
    await addVersion('water', '2027-01-05', target: 10);
    await addVersion('water', '2027-01-01', target: 8);
    await addEvent('water', '2027-01-01', amount: 8);
    await addEvent('water', '2027-01-02', amount: 5);
    await addEvent('water', '2027-01-02', amount: 3);
    await addEvent('water', '2027-01-03', action: 'excuse');
    await addPause('2027-01-04', '2027-01-04');
    await addEvent('water', '2027-01-05', amount: 10);
    final mistake = await addEvent('water', '2027-01-06', amount: 10);
    await addEvent('water', '2027-01-06', action: 'void', target: mistake);
    await addEvent('water', '2027-01-06', amount: 8);
    await addEvent('walk', '2027-01-06', amount: 10);

    final j = await judge('water', '2027-01-07');
    expect(
      [for (var i = 1; i <= 7; i++) statusOf(j, '2027-01-0$i')],
      [
        DayStatus.done,
        DayStatus.done,
        DayStatus.excused,
        DayStatus.paused,
        DayStatus.done,
        DayStatus.partlyDone,
        DayStatus.open,
      ],
    );
    final streaks = Streaks.of(
      schedule: j.schedule,
      resultOn: j.resultOn,
      today: j.today,
      firstWeekday: DateTime.sunday,
    );
    expect((streaks.current, streaks.best), (0, 3));
    expect((streaks.doneRecently, streaks.dueRecently), (3, 4));
  });

  test('a pause covers everything, one routine or only prayers', () async {
    await addRoutine('water');
    await addRoutine('fajr', kind: 'tick', prayer: 'fajr');
    await addVersion('water', '2027-01-01');
    await addVersion('fajr', '2027-01-01');
    await addPause('2027-01-01', '2027-01-01');
    await addPause('2027-01-02', '2027-01-02', routine: 'water');
    await addPause('2027-01-03', '2027-01-03', onlyPrayers: true);
    await addPause('2027-01-04', '2027-01-04', space: 'other');

    Future<List<DayStatus>> days(String routine) async {
      final j = await judge(routine, '2027-01-10');
      return [for (var i = 1; i <= 4; i++) statusOf(j, '2027-01-0$i')];
    }

    const paused = DayStatus.paused;
    const missed = DayStatus.missed;
    expect(await days('water'), [paused, paused, missed, missed]);
    expect(await days('fajr'), [paused, missed, paused, missed]);
  });

  test('times of day and steps are read', () async {
    await addRoutine('morning', kind: 'steps');
    await addVersion(
      'morning',
      '2027-01-01',
      slots: '["morning","evening"]',
      steps: '[{"id":"a","title":"Wash"},{"id":"b","title":"Dress"}]',
    );
    await addEvent('morning', '2027-01-02', detail: 'a');
    await addEvent('morning', '2027-01-02', detail: 'b');

    final j = await judge('morning', '2027-01-10');
    expect(j.schedule.kind, TrackingKind.steps);
    expect(
      [for (final s in j.resultOn(Day.parse('2027-01-02')).slots) s.status],
      [DayStatus.done, DayStatus.missed],
    );
  });
}
