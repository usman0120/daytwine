import 'dart:math' as math;

import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/log_entry.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:meta/meta.dart';

enum DayStatus {
  done,

  /// Some of the target, and the day has closed.
  partlyDone,

  /// Nothing logged, and the day has closed. Calculated, never stored as an
  /// event.
  missed,

  /// The day has not closed yet.
  open,
  skipped,
  excused,
  paused,
  notDue,

  /// Nothing logged on a day of an "N times a week" routine. Only the whole
  /// week can fall short.
  free,

  /// A helper's phone has not received this day yet.
  unknown;

  /// Neutral days never break a streak and are left out of percentages.
  bool get isNeutral => switch (this) {
    skipped || excused || paused || notDue || free => true,
    done || partlyDone || missed || open || unknown => false,
  };
}

/// The result for one of the day's times.
@immutable
class SlotResult {
  const SlotResult(
    this.status, {
    required this.amount,
    required this.target,
    this.doneAt,
    this.addedLater = false,
    this.rating,
    this.steps = const {},
    this.inCongregation = false,
  });

  final DayStatus status;
  final double amount;
  final double target;

  /// When it was last logged as done, in UTC.
  final DateTime? doneAt;

  /// Whether any part of it was entered some time after it was done.
  final bool addedLater;

  /// The answer from 1 to 5, for a rating.
  final double? rating;

  /// The finished steps, for a routine made of steps.
  final Set<String> steps;

  /// Whether a prayer was prayed together with others (P3).
  final bool inCongregation;
}

@immutable
class DayResult {
  const DayResult(
    this.status, {
    this.amount = 0,
    this.target = 0,
    this.slots = const [],
  });

  final DayStatus status;

  /// Totals over the day's times, without the skipped and excused ones.
  final double amount;
  final double target;

  /// One result for each time of the day. Empty when nothing was due.
  final List<SlotResult> slots;
}

/// Dates when a routine rests (R8). The reason is private and not needed here.
@immutable
class Pause {
  Pause(this.from, this.to) {
    if (to != null && to! < from) {
      throw ArgumentError('A pause cannot end before it starts');
    }
  }

  final Day from;

  /// The last paused day, included. Null until the person comes back.
  final Day? to;

  bool covers(Day day) => day >= from && (to == null || day <= to!);
}

/// Works out what happened on each day of one routine (R6, R8, R9).
///
/// The result depends only on which entries exist, never on their order, so
/// two phones with the same entries always agree.
class DayJudge {
  DayJudge({
    required this.schedule,
    required Iterable<LogEntry> entries,
    required this.today,
    Iterable<Pause> pauses = const [],
    this.datesNeverLived = const {},
    Day? openFrom,
    this.knownBefore,
  }) : _pauses = List.unmodifiable(pauses),
       openFrom = openFrom ?? today,
       _entries = _group(entries);

  final RoutineSchedule schedule;

  /// The doer's day now.
  final Day today;

  /// The oldest day still open. Before today only while a window such as
  /// Isha runs past midnight.
  final Day openFrom;

  /// Dates that were skipped by crossing the date line.
  final Set<Day> datesNeverLived;

  /// On a helper's phone, the first day that was not closed at the last sync.
  final Day? knownBefore;

  final List<Pause> _pauses;
  final Map<(Day, int), List<LogEntry>> _entries;

  /// Entries that still count, without doubles and undone ones.
  static Map<(Day, int), List<LogEntry>> _group(Iterable<LogEntry> entries) {
    final byId = {for (final entry in entries) entry.id: entry};
    final undone = {
      for (final entry in byId.values)
        if (entry.action == LogAction.undo) entry.targetId,
    };
    final groups = <(Day, int), List<LogEntry>>{};
    for (final entry in byId.values) {
      if (undone.contains(entry.id)) continue;
      groups.putIfAbsent((entry.day, entry.slot), () => []).add(entry);
    }
    return groups;
  }

  DayResult resultOn(Day day) {
    final version = schedule.versionOn(day);
    if (version == null || !schedule.isDue(day)) {
      return const DayResult(DayStatus.notDue);
    }
    final otherwise = _statusWithoutLogs(day, version);
    final slots = [
      for (var slot = 0; slot < version.slots.length; slot++)
        _judgeSlot(_entries[(day, slot)] ?? const [], version, otherwise),
    ];

    bool isLeftOut(SlotResult slot) =>
        slot.status == DayStatus.skipped || slot.status == DayStatus.excused;
    final expected = slots.where((slot) => !isLeftOut(slot)).toList();
    final counted = expected.isEmpty ? slots : expected;
    return DayResult(
      _combine(slots, expected, otherwise),
      amount: counted.fold(0, (sum, slot) => sum + slot.amount),
      target: counted.fold(0, (sum, slot) => sum + slot.target),
      slots: List.unmodifiable(slots),
    );
  }

  DayStatus _combine(
    List<SlotResult> all,
    List<SlotResult> expected,
    DayStatus otherwise,
  ) {
    if (expected.isEmpty) {
      return all.any((slot) => slot.status == DayStatus.excused)
          ? DayStatus.excused
          : DayStatus.skipped;
    }
    if (expected.every((slot) => slot.status == DayStatus.done)) {
      return DayStatus.done;
    }
    final hasProgress = expected.any(
      (slot) =>
          slot.status == DayStatus.done || slot.status == DayStatus.partlyDone,
    );
    return _withProgress(otherwise, hasProgress: hasProgress);
  }

  /// What a due day is when nothing was logged.
  DayStatus _statusWithoutLogs(Day day, RoutineVersion version) {
    if (datesNeverLived.contains(day)) return DayStatus.notDue;
    if (_pauses.any((pause) => pause.covers(day))) return DayStatus.paused;
    if (day >= openFrom) return DayStatus.open;
    final known = knownBefore;
    if (known != null && day >= known) return DayStatus.unknown;
    return version.repeat.isJudgedByWeek ? DayStatus.free : DayStatus.missed;
  }

  /// Progress below the target matters only once the day has closed.
  static DayStatus _withProgress(
    DayStatus otherwise, {
    required bool hasProgress,
  }) =>
      hasProgress &&
          (otherwise == DayStatus.missed || otherwise == DayStatus.free)
      ? DayStatus.partlyDone
      : otherwise;

  SlotResult _judgeSlot(
    List<LogEntry> entries,
    RoutineVersion version,
    DayStatus otherwise,
  ) {
    final done = entries.where((e) => e.action == LogAction.done);
    final (amount, target, isDone) = _progress(done, version);
    final DayStatus status;
    if (isDone) {
      status = DayStatus.done;
    } else if (entries.any((e) => e.action == LogAction.excuse)) {
      status = DayStatus.excused;
    } else if (entries.any((e) => e.action == LogAction.skip)) {
      status = DayStatus.skipped;
    } else {
      status = _withProgress(otherwise, hasProgress: amount > 0);
    }
    LogEntry? last;
    for (final entry in done) {
      if (last == null || _isAfter(entry, last)) last = entry;
    }
    return SlotResult(
      status,
      amount: amount,
      target: target,
      doneAt: last?.doneAt,
      addedLater: done.any((e) => e.addedLater),
      rating: schedule.kind == TrackingKind.rating ? last?.amount : null,
      steps: {for (final e in done) ?e.step},
      inCongregation: last?.inCongregation ?? false,
    );
  }

  /// The ID decides between two entries of the same moment, so that two phones
  /// agree.
  static bool _isAfter(LogEntry a, LogEntry b) {
    final byTime = switch ((a.doneAt, b.doneAt)) {
      (final x?, final y?) => x.compareTo(y),
      (null, null) => 0,
      (null, _) => -1,
      (_, null) => 1,
    };
    return byTime != 0 ? byTime > 0 : a.id.compareTo(b.id) > 0;
  }

  /// The amount, the target and whether it was reached.
  (double, double, bool) _progress(
    Iterable<LogEntry> done,
    RoutineVersion version,
  ) {
    switch (schedule.kind) {
      case TrackingKind.tick || TrackingKind.rating:
        return (done.isEmpty ? 0 : 1, 1, done.isNotEmpty);
      case TrackingKind.count || TrackingKind.timer:
        final total = done
            .map((e) => e.amount)
            .where((amount) => amount.isFinite && amount > 0)
            .fold<double>(0, (sum, amount) => sum + amount);
        // Ten times 0.1 is a little under 1 in a computer.
        return (total, version.target, total >= version.target - 1e-6);
      case TrackingKind.clock:
        if (done.isEmpty) return (0, version.target, false);
        final earliest = done.map((e) => e.amount).reduce(math.min);
        return (earliest, version.target, earliest <= version.target);
      case TrackingKind.steps:
        final finished = {for (final e in done) e.step};
        final count = version.steps.toSet().where(finished.contains).length;
        final target = version.steps.toSet().length;
        return (count.toDouble(), target.toDouble(), count == target);
    }
  }
}
