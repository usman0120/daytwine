import 'package:daytwine/data/child_store.dart';
import 'package:daytwine/data/database/app_database.dart' hide Alarms;
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/domain/slot_time.dart';

import 'sample_day.dart';

/// Zayd, with a morning and an evening list. For tests only. Yesterday is
/// done and confirmed, and one step of today waits. Returns his space.
Future<String> addSampleChild(AppDatabase db, {bool urdu = false}) async {
  final today = Day(2027, 1, 26);
  final from = today.addDays(-3);
  SampleClock at(int day, int hour, int minute) =>
      SampleClock()..now = DateTime.utc(2027, 1, day, hour - 3, minute);
  ChildStore store(SampleClock clock) =>
      ChildStore(db, clock: clock, zoneName: () async => 'Asia/Riyadh');
  DayLog log(SampleClock clock) =>
      DayLog(db, clock: clock, zoneName: () async => 'Asia/Riyadh');
  RoutineDraft list(
    String name,
    String colour,
    DayPart part,
    List<DraftStep> steps,
  ) => RoutineDraft(
    name: name,
    kind: TrackingKind.steps,
    colour: colour,
    start: from,
    slots: [PartOfDay(part)],
    steps: steps,
  );
  final space = await store(at(23, 7, 0)).add(
    name: urdu ? 'زید' : 'Zayd',
    confirms: true,
    routines: [
      list(urdu ? 'صبح' : 'Morning', 'gold', DayPart.morning, [
        (id: 'wake', title: urdu ? 'جاگنا' : 'Wake up'),
        (id: 'brush', title: urdu ? 'دانت صاف کرنا' : 'Brush teeth'),
        (id: 'dress', title: urdu ? 'کپڑے پہننا' : 'Get dressed'),
      ]),
      list(urdu ? 'اسکول کے بعد' : 'After school', 'leaf', DayPart.afternoon, [
        (id: 'snack', title: urdu ? 'ہلکا کھانا' : 'Snack'),
        (id: 'homework', title: urdu ? 'اسکول کا کام' : 'Homework'),
      ]),
    ],
  );
  final routines = await (db.select(
    db.routines,
  )..where((r) => r.spaceId.equals(space))).get();
  final morning = routines.firstWhere((r) => r.colour == 'gold').id;
  final school = routines.firstWhere((r) => r.colour == 'leaf').id;
  Future<void> mark(
    SampleClock clock,
    String routine,
    Day day,
    String step, {
    bool waits = false,
  }) => log(clock).add(
    (routineId: routine, day: day, slot: 0),
    [NewLog.done(step: step, waitsForParent: waits)],
  );
  for (final step in ['wake', 'brush', 'dress']) {
    await mark(at(25, 8, 0), morning, today.addDays(-1), step);
  }
  for (final step in ['snack', 'homework']) {
    await mark(at(25, 16, 0), school, today.addDays(-1), step);
  }
  await mark(at(26, 7, 10), morning, today, 'wake');
  await mark(at(26, 7, 12), morning, today, 'brush', waits: true);
  await mark(at(26, 7, 20), morning, today, 'dress', waits: true);
  return space;
}
