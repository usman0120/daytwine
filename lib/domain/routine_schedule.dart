import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/repeat_rule.dart';
import 'package:daytwine/domain/slot_time.dart';
import 'package:meta/meta.dart';

enum TrackingKind { tick, count, timer, clock, steps, rating }

/// What a routine asked for from one date until the next version (R9).
@immutable
class RoutineVersion {
  RoutineVersion({
    required this.from,
    required this.repeat,
    this.until,
    this.target = 1,
    List<SlotTime> slots = const [AnyTime()],
    List<String> steps = const [],
  }) : slots = List.unmodifiable(slots),
       steps = List.unmodifiable(steps) {
    if (until != null && until! < from) {
      throw ArgumentError('A routine cannot end before it starts');
    }
    if (!target.isFinite || target <= 0) {
      throw ArgumentError.value(target, 'target');
    }
    if (slots.isEmpty) throw ArgumentError('At least one time is needed');
  }

  final Day from;

  /// The last day, included. Null when there is no end.
  final Day? until;
  final RepeatRule repeat;

  /// What each time needs. For a clock time, the latest minute of the day.
  final double target;

  /// The times of the day, one or more.
  final List<SlotTime> slots;
  final List<String> steps;
}

/// Every version of one routine, so each past day keeps its own rules (R9).
@immutable
class RoutineSchedule {
  RoutineSchedule(this.kind, Iterable<RoutineVersion> versions)
    : versions = List.unmodifiable(
        versions.toList()..sort((a, b) => a.from.compareTo(b.from)),
      ) {
    if (this.versions.isEmpty) throw ArgumentError('A version is needed');
    for (final (i, version) in this.versions.indexed) {
      if (i > 0 && this.versions[i - 1].from == version.from) {
        throw ArgumentError('Two versions start on ${version.from}');
      }
      if (kind == TrackingKind.steps && version.steps.isEmpty) {
        throw ArgumentError('At least one step is needed');
      }
      if (kind == TrackingKind.clock && version.slots.length > 1) {
        throw ArgumentError('A clock time happens once a day');
      }
    }
  }

  final TrackingKind kind;

  /// Oldest first.
  final List<RoutineVersion> versions;

  /// The schedule after an edit that applies from [next] on.
  ///
  /// Older versions stay. A version from the same day or later is replaced.
  RoutineSchedule edited(RoutineVersion next, {required Day today}) {
    if (next.from < today) {
      throw ArgumentError('An edit cannot change past days');
    }
    return RoutineSchedule(kind, [
      ...versions.where((v) => v.from < next.from),
      next,
    ]);
  }

  /// The version that applies on [day], or null before the start, after the
  /// end or during a break.
  RoutineVersion? versionOn(Day day) {
    final index = _indexOn(day);
    return index == null ? null : versions[index];
  }

  bool isDue(Day day) {
    final index = _indexOn(day);
    return index != null &&
        versions[index].repeat.isDue(day, start: _rhythmStart(index));
  }

  int? _indexOn(Day day) {
    final index = versions.lastIndexWhere((v) => v.from <= day);
    if (index < 0) return null;
    final until = versions[index].until;
    return until != null && day > until ? null : index;
  }

  /// Where "every 3 days" counts from. An edit that leaves the repeat alone
  /// must not move the days.
  Day _rhythmStart(int index) {
    var i = index;
    while (i > 0) {
      final before = versions[i - 1];
      final until = before.until;
      final hasBreak = until != null && until.addDays(1) < versions[i].from;
      if (hasBreak || before.repeat != versions[i].repeat) break;
      i--;
    }
    return versions[i].from;
  }
}
