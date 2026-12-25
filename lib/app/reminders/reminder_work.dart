import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/reminders/reminder_sync.dart';
import 'package:daytwine/data/prayer_store.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/features/today/today_actions.dart';
import 'package:daytwine/features/today/today_view.dart';
import 'package:daytwine/platform/alarms.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final reminderWorkProvider = Provider<ReminderWork>(ReminderWork.new);

/// What a button under a reminder does, also while the app is closed.
class ReminderWork {
  const ReminderWork(this._ref);

  final Ref _ref;

  Future<void> press(AlarmButton button, String payload) async {
    final target = targetOfPayload(payload);
    if (target == null) return;
    final sync = _ref.read(reminderSyncProvider);
    switch (button) {
      case AlarmButton.later:
        await sync.remindLater(target);
      case AlarmButton.done:
        await markDone(target);
        await sync.run();
      case AlarmButton.start:
        // It opens the app instead.
        break;
    }
  }

  /// Where a tap on the reminder leads.
  Future<String> pageOf(ReminderTarget target) async {
    final today = _ref.read(todayProvider);
    final space = target.owner.split('/').last;
    if (target.owner.startsWith(newsOwner)) {
      return '/updates/card?space=$space&day=${target.day}';
    }
    if (target.owner.startsWith(summaryOwner)) {
      return '/people/person?id=$space';
    }
    if (target.day != today) return '/today';
    if (target.owner == updateOwner) return '/updates/preview';
    if (target.owner == finishOwner) return '/updates/review';
    final routine = (await readRoutineDays(
      _ref.read(databaseProvider),
      only: target.owner,
      from: today,
      to: today,
      today: today,
    )).firstOrNull;
    final query = 'id=${target.owner}&slot=${target.slot}';
    return switch (routine?.judge.schedule.kind) {
      TrackingKind.timer => '/today/timer?$query',
      TrackingKind.steps => '/today/steps?$query',
      _ => '/today',
    };
  }

  Future<TodayRow?> _rowOf(ReminderTarget target) async {
    final today = _ref.read(todayProvider);
    final routines = await readRoutineDays(
      _ref.read(databaseProvider),
      only: target.owner,
      from: target.day,
      to: today,
      today: today,
      prayers: await readPrayerClock(
        _ref.read(databaseProvider),
        now: _ref.read(clockProvider).nowUtc(),
        today: today,
        zone: _ref.read(phoneZoneProvider),
      ),
    );
    final row = rowsOn(
      target.day,
      routines,
    ).where((row) => row.key.slot == target.slot).firstOrNull;
    return row == null || row.routine.isArchived ? null : row;
  }

  /// What one tap can log. Anything else needs the app.
  Future<void> markDone(ReminderTarget target) async {
    final row = await _rowOf(target);
    // It may have been logged, excused or archived since.
    if (row == null || row.isDone) return;
    if (row.result.status case DayStatus.excused || DayStatus.skipped) return;
    final actions = _ref.read(todayActionsProvider);
    switch (row.kind) {
      case TrackingKind.count:
        await actions.addQuick(row);
      case TrackingKind.tick || TrackingKind.clock:
        await actions.markDone(row);
      case TrackingKind.timer || TrackingKind.steps || TrackingKind.rating:
        break;
    }
  }

  /// Takes back what one tap logged. An amount loses its last part, not all.
  Future<void> takeBack(ReminderTarget target) async {
    final row = await _rowOf(target);
    if (row == null || !row.isDone) return;
    final actions = _ref.read(todayActionsProvider);
    switch (row.kind) {
      case TrackingKind.count:
        final (amount, goal) = (row.result.amount, row.result.target);
        await actions.takeOff(row, amount - goal + row.routine.quickAmount);
      case TrackingKind.tick || TrackingKind.clock:
        await actions.markNotDone(row);
      case TrackingKind.timer || TrackingKind.steps || TrackingKind.rating:
        break;
    }
  }
}
