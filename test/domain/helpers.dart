import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/log_entry.dart';
import 'package:daytwine/domain/repeat_rule.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/domain/slot_time.dart';

Day d(String text) => Day.parse(text);

var _nextId = 0;

LogEntry log(
  String day, {
  num amount = 1,
  int slot = 0,
  LogAction action = LogAction.done,
  String? step,
  String? id,
}) => LogEntry(
  id: id ?? 'e${_nextId++}',
  day: d(day),
  slot: slot,
  action: action,
  amount: amount.toDouble(),
  step: step,
);

LogEntry excuse(String day, {int slot = 0}) =>
    log(day, slot: slot, action: LogAction.excuse);

LogEntry skip(String day, {int slot = 0}) =>
    log(day, slot: slot, action: LogAction.skip);

LogEntry undo(LogEntry target) => LogEntry(
  id: 'e${_nextId++}',
  day: target.day,
  slot: target.slot,
  action: LogAction.undo,
  targetId: target.id,
);

RoutineVersion from(
  String day, {
  String? until,
  RepeatRule repeat = const Daily(),
  num target = 1,
  int slots = 1,
  List<String> steps = const [],
}) => RoutineVersion(
  from: d(day),
  until: until == null ? null : d(until),
  repeat: repeat,
  target: target.toDouble(),
  slots: List.filled(slots, const AnyTime()),
  steps: steps,
);

DayJudge judge(
  List<LogEntry> entries, {
  required String today,
  List<RoutineVersion>? versions,
  TrackingKind kind = TrackingKind.tick,
  List<Pause> pauses = const [],
  Set<Day> datesNeverLived = const {},
  Day? openFrom,
  Day? knownBefore,
}) => DayJudge(
  schedule: RoutineSchedule(kind, versions ?? [from('2027-01-01')]),
  entries: entries,
  today: d(today),
  pauses: pauses,
  datesNeverLived: datesNeverLived,
  openFrom: openFrom,
  knownBefore: knownBefore,
);
