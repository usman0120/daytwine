import 'package:daytwine/app/providers.dart';
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/local_time.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/features/today/today_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final todayActionsProvider = Provider<TodayActions>(TodayActions.new);

/// What a tap on Today does.
class TodayActions {
  const TodayActions(this._ref);

  final Ref _ref;

  DayLog get _log => _ref.read(dayLogProvider);

  /// A rating needs a number, so its circle cannot be answered with one tap.
  bool canTapCircle(TodayRow row) => row.kind != TrackingKind.rating;

  /// Today: done or not done, and one more for an amount.
  /// A past day: done, missed, excused, and around again.
  Future<void> tapCircle(TodayRow row) {
    if (row.key.day != _ref.read(todayProvider)) return _correct(row);
    if (row.isDone) return _log.replace(row.key, const []);
    return row.kind == TrackingKind.count
        ? addQuick(row)
        : _log.replace(row.key, _finished(row));
  }

  Future<void> addQuick(TodayRow row) =>
      _log.add(row.key, [NewLog.done(amount: row.routine.quickAmount)]);

  Future<void> _correct(TodayRow row) =>
      _log.replace(row.key, switch (row.result.status) {
        DayStatus.done => const [],
        DayStatus.excused ||
        DayStatus.skipped ||
        DayStatus.paused => _finished(row),
        _ => const [NewLog.excuse()],
      }, later: true);

  /// What makes the row done in one go.
  List<NewLog> _finished(TodayRow row) => switch (row.kind) {
    TrackingKind.tick || TrackingKind.rating => const [NewLog.done()],
    TrackingKind.count ||
    TrackingKind.timer => [NewLog.done(amount: row.version.target)],
    TrackingKind.steps => [
      for (final step in row.version.steps) NewLog.done(step: step),
    ],
    TrackingKind.clock => [NewLog.done(amount: _clockMinutes(row))],
  };

  /// Now, or on a past day the time it should have been.
  double _clockMinutes(TodayRow row) => row.key.day == _ref.read(todayProvider)
      ? minutesInto(
          row.key.day,
          _ref.read(clockProvider).nowUtc(),
          _ref.read(phoneZoneProvider),
        ).toDouble()
      : row.version.target;
}
