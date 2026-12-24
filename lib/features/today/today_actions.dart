import 'package:daytwine/app/providers.dart';
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/excuse.dart';
import 'package:daytwine/domain/local_time.dart';
import 'package:daytwine/domain/prayer.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/features/today/today_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final todayActionsProvider = Provider<TodayActions>(TodayActions.new);

/// What came of picking another time.
enum TimeOutcome { saved, addedLater, notYet }

/// What a tap on Today or in its sheets does.
class TodayActions {
  const TodayActions(this._ref);

  final Ref _ref;

  DayLog get _log => _ref.read(dayLogProvider);

  bool isToday(TodayRow row) => row.isStillOpen(_ref.read(todayProvider));

  /// Today: done or not done, and one more for an amount.
  /// A past day: done, missed, excused, and around again.
  Future<void> tapCircle(TodayRow row) {
    if (!isToday(row)) return _correct(row);
    if (row.isDone) return markNotDone(row);
    return row.kind == TrackingKind.count ? addQuick(row) : markDone(row);
  }

  Future<void> addQuick(TodayRow row) =>
      addAmount(row, row.routine.quickAmount);

  Future<void> addAmount(TodayRow row, double amount) =>
      _log.add(row.key, [NewLog.done(amount: amount)], later: !isToday(row));

  Future<void> takeOff(TodayRow row, double amount) =>
      _log.takeOff(row.key, amount, later: !isToday(row));

  Future<void> markDone(TodayRow row, {bool inCongregation = false}) =>
      _log.replace(
        row.key,
        inCongregation
            ? const [NewLog.done(inCongregation: true)]
            : _finished(row),
        later: !isToday(row),
      );

  Future<void> markNotDone(TodayRow row) =>
      _log.replace(row.key, const [], later: !isToday(row));

  /// The answer from 1 to 5.
  Future<void> rate(TodayRow row, int answer) => _log.replace(row.key, [
    NewLog.done(amount: answer.toDouble()),
  ], later: !isToday(row));

  Future<void> finishStep(TodayRow row, String step) =>
      _log.add(row.key, [NewLog.done(step: step)], later: !isToday(row));

  /// Done at [minutes] on that day's clock (R7). An amount adds one more.
  Future<TimeOutcome> doneAt(TodayRow row, int minutes) async {
    final now = _ref.read(clockProvider).nowUtc();
    final at = momentPicked(
      row.key.day,
      minutes,
      _ref.read(phoneZoneProvider),
      clockTarget: switch (row.kind) {
        TrackingKind.clock => row.version.target,
        // Isha at half past midnight is the night after that day.
        _ when row.routine.prayer == Prayer.isha => row.minutes.toDouble(),
        _ => null,
      },
      dayEndsAt: _ref.read(dayEndsAtProvider),
    );
    if (at.isAfter(now)) return TimeOutcome.notYet;
    if (row.kind == TrackingKind.count) {
      await _log.add(row.key, [
        NewLog.done(amount: row.routine.quickAmount, at: at),
      ]);
    } else {
      await _log.replace(row.key, _finished(row, at: at));
    }
    return now.difference(at) > DayLog.late
        ? TimeOutcome.addedLater
        : TimeOutcome.saved;
  }

  /// Something finished is taken back. A part of an amount or list stays.
  Future<void> excuse(TodayRow row, Reason reason) => _log.excuse(
    row.key,
    reason: reason,
    takeBack: row.isDone,
    later: !isToday(row),
  );

  /// A tap on a square of the week grid: done, missed, excused, and around
  /// again. Every time of that day changes together (H1). A rating needs its
  /// own answer, so it opens the sheet instead.
  Future<void> tapSquare(List<TodayRow> rows) => _log.together(() async {
    final allDone = rows.every((row) => row.isDone);
    for (final row in rows) {
      if (allDone) {
        await markNotDone(row);
      } else if (!isToday(row)) {
        await _correct(row);
      } else if (!row.isDone) {
        await markDone(row);
      }
    }
  });

  /// Saves what was chosen for several days at once (H7).
  Future<void> fillIn(Iterable<(List<TodayRow>, DayStatus)> days) =>
      _log.together(() async {
        for (final (rows, status) in days) {
          for (final row in rows) {
            await switch (status) {
              DayStatus.done when row.isDone => Future<void>.value(),
              DayStatus.done => markDone(row),
              DayStatus.excused => _log.excuse(
                row.key,
                takeBack: true,
                later: !isToday(row),
              ),
              _ => markNotDone(row),
            };
          }
        }
      });

  Future<void> removeExcuse(TodayRow row) => _log.removeExcuse(row.key);

  Future<void> _correct(TodayRow row) => switch (row.result.status) {
    DayStatus.done => markNotDone(row),
    DayStatus.excused ||
    DayStatus.skipped ||
    // There is no miss to excuse on a free day.
    DayStatus.free ||
    DayStatus.paused => markDone(row),
    _ => _log.excuse(row.key, takeBack: true, later: true),
  };

  /// What makes the row done in one go.
  List<NewLog> _finished(TodayRow row, {DateTime? at}) => switch (row.kind) {
    TrackingKind.tick => [
      // Another time does not change with whom it was prayed.
      NewLog.done(at: at, inCongregation: row.result.inCongregation),
    ],
    // Only the time changes. The answer itself comes from [rate].
    TrackingKind.rating => [NewLog.done(amount: row.result.rating!, at: at)],
    TrackingKind.count ||
    TrackingKind.timer => [NewLog.done(amount: row.version.target, at: at)],
    TrackingKind.steps => [
      for (final step in row.version.steps) NewLog.done(step: step, at: at),
    ],
    TrackingKind.clock => [NewLog.done(amount: _clockMinutes(row, at), at: at)],
  };

  /// At that moment, or on a past day the time it should have been.
  double _clockMinutes(TodayRow row, DateTime? at) =>
      at == null && !isToday(row)
      ? row.version.target
      : minutesInto(
          row.key.day,
          at ?? _ref.read(clockProvider).nowUtc(),
          _ref.read(phoneZoneProvider),
        ).toDouble();
}
