import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_tally.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:meta/meta.dart';

enum MilestoneKind {
  fullDay,
  backAgain,
  days,
  prayers,
  hours,
  updates,
  together,
}

/// Something to reach that is a total, never a streak (J3).
@immutable
class Milestone {
  const Milestone(this.kind, {this.amount = 1, this.routineId});

  /// Reads what [key] wrote. Null for one of a newer version of the app.
  static Milestone? parse(String key) {
    final parts = key.split('/');
    final kind = MilestoneKind.values.asNameMap()[parts.first];
    return switch ((kind, parts)) {
      (null, _) => null,
      (final kind?, [_]) => Milestone(kind),
      (final kind?, [_, final amount]) when int.tryParse(amount) != null =>
        Milestone(kind, amount: int.parse(amount)),
      (final kind?, [_, final routine, final amount])
          when int.tryParse(amount) != null =>
        Milestone(kind, amount: int.parse(amount), routineId: routine),
      _ => null,
    };
  }

  final MilestoneKind kind;
  final int amount;

  /// For hours of one routine, and for what two people do together.
  final String? routineId;

  /// It is saved, so it never changes.
  String get key => [
    kind.name,
    ?routineId,
    if (kind != MilestoneKind.fullDay && kind != MilestoneKind.backAgain)
      '$amount',
  ].join('/');

  @override
  bool operator ==(Object other) => other is Milestone && other.key == key;

  @override
  int get hashCode => key.hashCode;

  @override
  String toString() => key;
}

typedef NextMilestone = ({Milestone milestone, int have});

const _days = [10, 50, 100, 200, 365, 500, 730, 1000, 1500, 2000];
const _prayers = [100, 500, 1000, 2500, 5000, 10000];
const _hours = [20, 50, 100, 250, 500, 1000];
const _updates = [10, 50, 100, 250, 500];
const _together = [14, 30, 100, 365];

/// Everything that was reached, with its day, and what comes next.
///
/// [routines] must know every day since their start. [updates] are the days
/// on which a daily update was sent. [together] are the days on which both
/// people did one routine, by its ID.
({Map<Milestone, Day> reached, List<NextMilestone> next}) findMilestones(
  Iterable<RoutineRecord> routines, {
  required Day today,
  Iterable<Day> updates = const [],
  Map<String, Iterable<Day>> together = const {},
}) {
  final reached = <Milestone, Day>{};
  final next = <NextMilestone>[];
  if (routines.isNotEmpty) {
    var days = 0;
    var prayers = 0;
    final minutes = <String, double>{};
    Day? lastLogged;
    void reach(
      MilestoneKind kind,
      List<int> steps,
      int have,
      Day day, [
      String? id,
    ]) {
      for (final step in steps) {
        if (have < step) break;
        reached.putIfAbsent(
          Milestone(kind, amount: step, routineId: id),
          () => day,
        );
      }
    }

    final first = routines.map(startOf).reduce((a, b) => a < b ? a : b);
    for (var day = first; day <= today; day = day.addDays(1)) {
      var logged = false;
      var tally = Tally.none;
      for (final routine in routines) {
        final slots = routine.judge.resultOn(day).slots;
        final own = Tally.of(slots);
        tally += own;
        logged |= own.done > 0;
        if (routine.prayer != null) prayers += own.done;
        if (routine.judge.schedule.kind == TrackingKind.timer) {
          final now = slots.fold(
            minutes[routine.id] ?? 0.0,
            (sum, slot) => sum + slot.amount,
          );
          minutes[routine.id] = now;
          reach(MilestoneKind.hours, _hours, now ~/ 60, day, routine.id);
        }
      }
      reach(MilestoneKind.prayers, _prayers, prayers, day);
      if (tally.isFull) {
        reached.putIfAbsent(const Milestone(MilestoneKind.fullDay), () => day);
      }
      if (!logged) continue;
      days++;
      reach(MilestoneKind.days, _days, days, day);
      if (lastLogged != null && day.daysSince(lastLogged) > 7) {
        reached.putIfAbsent(
          const Milestone(MilestoneKind.backAgain),
          () => day,
        );
      }
      lastLogged = day;
    }

    void then(MilestoneKind kind, List<int> steps, int have, [String? id]) {
      // Nothing begun is nothing to show.
      if (have == 0) return;
      for (final step in steps) {
        if (have >= step) continue;
        next.add((
          milestone: Milestone(kind, amount: step, routineId: id),
          have: have,
        ));
        return;
      }
    }

    then(MilestoneKind.days, _days, days);
    then(MilestoneKind.prayers, _prayers, prayers);
    for (final routine in routines) {
      then(
        MilestoneKind.hours,
        _hours,
        (minutes[routine.id] ?? 0) ~/ 60,
        routine.id,
      );
    }
  }
  void count(
    MilestoneKind kind,
    List<int> steps,
    Iterable<Day> on, [
    String? id,
  ]) {
    final sorted = on.toSet().toList()..sort((a, b) => a.compareTo(b));
    for (final step in steps) {
      final milestone = Milestone(kind, amount: step, routineId: id);
      if (sorted.length >= step) {
        reached[milestone] = sorted[step - 1];
      } else {
        if (sorted.isNotEmpty) {
          next.add((milestone: milestone, have: sorted.length));
        }
        break;
      }
    }
  }

  count(MilestoneKind.updates, _updates, updates);
  for (final MapEntry(key: id, value: days) in together.entries) {
    count(MilestoneKind.together, _together, days, id);
  }
  next.sort((a, b) => _part(b).compareTo(_part(a)));
  return (reached: reached, next: next);
}

double _part(NextMilestone next) => next.have / next.milestone.amount;
