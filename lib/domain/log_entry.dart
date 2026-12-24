import 'package:daytwine/domain/day.dart';
import 'package:meta/meta.dart';

enum LogAction {
  done,
  skip,
  excuse,

  /// Cancels the entry named by [LogEntry.targetId].
  undo,

  /// A parent agrees with a child's entry. It does not change a result.
  confirm,
}

/// One thing that happened. Entries are added, never changed or removed.
@immutable
class LogEntry {
  const LogEntry({
    required this.id,
    required this.day,
    required this.action,
    this.slot = 0,
    this.amount = 1,
    this.step,
    this.inCongregation = false,
    this.targetId,
    this.doneAt,
    this.addedLater = false,
  });

  final String id;
  final Day day;
  final LogAction action;

  /// Which of the day's times this is for, from 0.
  final int slot;

  /// Glasses, minutes or a rating. For a clock time, minutes into the day.
  final double amount;

  /// The finished step, for a routine made of steps.
  final String? step;

  /// A prayer prayed together with others (P3).
  final bool inCongregation;

  /// The entry an undo or a confirmation is about.
  final String? targetId;

  /// The moment in UTC. It is shown, and never changes a result.
  final DateTime? doneAt;

  /// Entered some time after it was done. It is shown, and never changes a
  /// result.
  final bool addedLater;
}
