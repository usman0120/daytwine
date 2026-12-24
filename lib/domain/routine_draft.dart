import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/repeat_rule.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/domain/slot_time.dart';
import 'package:meta/meta.dart';

/// One step of a routine. Its ID stays when the words change.
typedef DraftStep = ({String id, String title});

/// When to remind. The minutes are after midnight, or null for a routine with
/// several times, which reminds at each of them (R13).
///
/// With [every] it comes again after that many minutes until the evening.
@immutable
class DraftReminder {
  const DraftReminder({
    this.minutes,
    this.isImportant = false,
    this.every,
    this.daysBefore = 0,
  });

  /// Every two hours from nine, for water and the like.
  static const twoHourly = DraftReminder(minutes: 9 * 60, every: 120);

  final int? minutes;
  final bool isImportant;
  final int? every;

  /// For a task with a date, such as one day before.
  final int daysBefore;

  @override
  bool operator ==(Object other) =>
      other is DraftReminder &&
      other.minutes == minutes &&
      other.isImportant == isImportant &&
      other.every == every &&
      other.daysBefore == daysBefore;

  @override
  int get hashCode => Object.hash(minutes, isImportant, every, daysBefore);
}

/// A routine while it is being written (R1, R2, R3, R4).
@immutable
class RoutineDraft {
  const RoutineDraft({
    required this.start,
    this.name = '',
    this.kind = TrackingKind.tick,
    this.target = 1,
    this.unit,
    this.steps = const [],
    this.repeat = const Daily(),
    this.slots = const [AnyTime()],
    this.colour = 'indigo',
    this.until,
    this.quickAmounts = const [],
    this.reminder,
  });

  static const maxNameLength = 140;
  static const maxUnitLength = 16;
  static const maxSteps = 20;
  static const maxTimes = 8;
  static const double maxTarget = 100000;

  final String name;
  final TrackingKind kind;

  /// As in [RoutineVersion.target].
  final double target;

  /// A known word such as `glasses`, or what the person typed.
  /// Null for plain times.
  final String? unit;
  final List<DraftStep> steps;
  final RepeatRule repeat;
  final List<SlotTime> slots;

  /// A name from the routine colours in `design/tokens.json`.
  final String colour;
  final Day start;
  final Day? until;

  /// The person's own quick buttons. Empty means [defaultQuickAmounts].
  final List<double> quickAmounts;

  /// Null until the person asks for one.
  final DraftReminder? reminder;

  RoutineDraft copyWith({
    String? name,
    double? target,
    String? Function()? unit,
    List<DraftStep>? steps,
    RepeatRule? repeat,
    List<SlotTime>? slots,
    String? colour,
    Day? start,
    Day? Function()? until,
    List<double>? quickAmounts,
    DraftReminder? Function()? reminder,
  }) => _copy(
    kind: kind,
    name: name,
    target: target,
    unit: unit,
    steps: steps,
    repeat: repeat,
    slots: slots,
    colour: colour,
    start: start,
    until: until,
    quickAmounts: quickAmounts,
    reminder: reminder,
  );

  /// The same routine tracked another way, with a sensible first target.
  RoutineDraft withKind(TrackingKind next) => next == kind
      ? this
      : _copy(
          kind: next,
          target: switch (next) {
            TrackingKind.count => 8,
            TrackingKind.timer => 30,
            // In bed by 11 PM.
            TrackingKind.clock => 23 * 60,
            TrackingKind.tick || TrackingKind.steps || TrackingKind.rating => 1,
          },
          unit: () => null,
          quickAmounts: const [],
        );

  RoutineDraft _copy({
    required TrackingKind kind,
    String? name,
    double? target,
    String? Function()? unit,
    List<DraftStep>? steps,
    RepeatRule? repeat,
    List<SlotTime>? slots,
    String? colour,
    Day? start,
    Day? Function()? until,
    List<double>? quickAmounts,
    DraftReminder? Function()? reminder,
  }) => RoutineDraft(
    kind: kind,
    name: name ?? this.name,
    target: target ?? this.target,
    unit: unit == null ? this.unit : unit(),
    steps: steps ?? this.steps,
    repeat: repeat ?? this.repeat,
    slots: slots ?? this.slots,
    colour: colour ?? this.colour,
    start: start ?? this.start,
    until: until == null ? this.until : until(),
    quickAmounts: quickAmounts ?? this.quickAmounts,
    reminder: reminder == null ? this.reminder : reminder(),
  )._movedFrom(this);

  /// A reminder follows its routine: half an hour before 6 PM stays half an
  /// hour before 7 PM.
  RoutineDraft _movedFrom(RoutineDraft before) {
    final now = reminder;
    if (now == null || now != before.reminder) return this;
    final (was, times) = (before.timesInOrder, timesInOrder);
    if (_sameTimes(was, times)) return this;
    final minutes = now.minutes;
    return _withReminder(
      DraftReminder(
        minutes: times.length > 1
            ? null
            : minutes != null &&
                  was.single is ExactTime &&
                  times.single is ExactTime
            ? (minutes + times.single.order - was.single.order) % (24 * 60)
            : usualReminderMinutes,
        isImportant: now.isImportant,
        every: times.length > 1 ? null : now.every,
        daysBefore: now.daysBefore,
      ),
    );
  }

  RoutineDraft _withReminder(DraftReminder? next) => RoutineDraft(
    name: name,
    kind: kind,
    target: target,
    unit: unit,
    steps: steps,
    repeat: repeat,
    slots: slots,
    colour: colour,
    start: start,
    until: until,
    quickAmounts: quickAmounts,
    reminder: next,
  );

  /// Where a new reminder starts. "By 11 PM" is reminded half an hour before.
  int? get usualReminderMinutes => switch (timesInOrder) {
    [final time] =>
      kind == TrackingKind.clock ? (time.order - 30) % (24 * 60) : time.order,
    _ => null,
  };

  /// Steps without the empty lines.
  List<DraftStep> get writtenSteps => [
    for (final step in steps)
      if (step.title.trim().isNotEmpty) (id: step.id, title: step.title.trim()),
  ];

  /// Something with a date, which has a shorter page of its own (R3).
  bool get isTask =>
      (repeat is Once || repeat is Yearly) &&
      (kind == TrackingKind.tick || kind == TrackingKind.steps);

  /// Whether everything needed to save is there.
  bool get isComplete =>
      name.trim().isNotEmpty &&
      target > 0 &&
      target <= maxTarget &&
      (kind != TrackingKind.steps || writtenSteps.isNotEmpty) &&
      (until == null || until! >= start);

  List<double> get shownQuickAmounts =>
      quickAmounts.isEmpty ? defaultQuickAmounts(target) : quickAmounts;

  /// The times of a day, earliest first and each once.
  List<SlotTime> get timesInOrder => kind == TrackingKind.clock
      // A clock time hangs on the day line at that time.
      ? [ExactTime(target.round())]
      : (slots.toSet().toList()..sort((a, b) => a.order.compareTo(b.order)));

  /// The version that applies from [from] on.
  RoutineVersion versionFrom(Day from) => RoutineVersion(
    from: from,
    until: until,
    repeat: repeat,
    target: target,
    slots: timesInOrder,
    steps: kind == TrackingKind.steps
        ? [for (final step in writtenSteps) step.id]
        : const [],
  );
}

/// +1, +2, +3 for glasses, and larger amounts for large targets (R10).
List<double> defaultQuickAmounts(double target) => switch (target) {
  >= 1000 => const [250, 500],
  >= 100 => const [10, 25, 50],
  _ => const [1, 2, 3],
};

/// Where each old time went after an edit. A time that is gone is missing.
///
/// Times that stayed keep their logs. A changed time takes over the log of the
/// one it replaced, in order.
Map<int, int> matchSlots(List<SlotTime> before, List<SlotTime> after) {
  final moved = <int, int>{
    for (final (i, time) in before.indexed)
      if (after.contains(time)) i: after.indexOf(time),
  };
  final free = [
    for (var i = 0; i < after.length; i++)
      if (!moved.containsValue(i)) i,
  ];
  for (var i = 0; i < before.length && free.isNotEmpty; i++) {
    if (!moved.containsKey(i)) moved[i] = free.removeAt(0);
  }
  return moved;
}

bool _sameTimes(List<SlotTime> a, List<SlotTime> b) =>
    a.length == b.length &&
    Iterable<int>.generate(a.length).every((i) => a[i] == b[i]);
