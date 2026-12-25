import 'dart:ui';

import 'package:daytwine/app/day_widget_work.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/reminders/reminder_work.dart';
import 'package:daytwine/app/update_work.dart';
import 'package:daytwine/core/clock.dart';
import 'package:daytwine/platform/phone_alarms.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workmanager/workmanager.dart';

/// Android starts this when a button under a reminder is pressed. The app
/// does not open.
@pragma('vm:entry-point')
Future<void> reminderButtonPressed(NotificationResponse response) async {
  final tap = tapOf(response);
  if (tap?.button case final button?) {
    await _withApp(source: 'reminder', (app) async {
      await app.read(reminderWorkProvider).press(button, tap!.payload);
      await app.read(dayWidgetWorkProvider).run();
    });
  }
}

/// Android starts this once a day, and when the phone's time zone changes.
@pragma('vm:entry-point')
void backgroundJob() => Workmanager().executeTask((task, _) async {
  // `DayWidget.kt` puts what was tapped behind the name.
  if (task.startsWith(_widgetJob)) {
    await _withApp(source: 'widget', (app) async {
      final widget = app.read(dayWidgetWorkProvider);
      // The number of the tap, what it asks for, and the row.
      final parts = _tapped.firstMatch(task);
      if (parts == null) return await widget.run();
      await widget.tap(
        parts[3]!,
        undo: parts[2] == 'undo',
        turn: int.parse(parts[1]!),
      );
      await app.read(reminderSyncProvider).run();
    });
    return true;
  }
  await _withApp((app) async {
    switch (task) {
      case _sendJob:
        await app.read(syncProvider).run(pull: false, force: true);
      case _updateJob:
        if (await app.read(updateWorkProvider).run()) {
          await app.read(syncProvider).run(pull: false, force: true);
          // Without a connection it goes as soon as there is one.
          if ((await app.read(syncStateProvider.future)).isWaiting) {
            await sendWhenOnline();
          }
        }
      case _syncJob:
        await app.read(updateWorkProvider).run();
        await app.read(syncProvider).run();
        // A change from another phone may move a reminder.
        await app.read(reminderSyncProvider).run();
      case _:
        await app.read(reminderSyncProvider).run(fresh: true);
    }
    await app.read(dayWidgetWorkProvider).run();
  });
  return true;
});

const _widgetJob = 'widget|';
final _tapped = RegExp(r'^widget\|(\d+)\|(done|undo)\|(.+)$', dotAll: true);
const _syncJob = 'sync';
const _sendJob = 'send';
const _updateJob = 'update';
final _online = Constraints(networkType: NetworkType.connected);

/// Every six hours, when there is a connection.
Future<void> setSyncJob({required bool isOn}) async {
  await Workmanager().initialize(backgroundJob);
  if (isOn) {
    await Workmanager().registerPeriodicTask(
      _syncJob,
      _syncJob,
      frequency: const Duration(hours: 6),
      constraints: _online,
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
    );
  } else {
    await Workmanager().cancelByUniqueName(_syncJob);
    await Workmanager().cancelByUniqueName(_sendJob);
  }
}

Future<void> sendWhenOnline() async {
  await Workmanager().initialize(backgroundJob);
  await Workmanager().registerOneOffTask(
    _sendJob,
    _sendJob,
    constraints: _online,
    existingWorkPolicy: ExistingWorkPolicy.replace,
  );
}

/// Android may run it some minutes later, to save the battery.
Future<void> setUpdateJob(DateTime? at) async {
  await Workmanager().initialize(backgroundJob);
  if (at == null) {
    await Workmanager().cancelByUniqueName(_updateJob);
    return;
  }
  final wait = at.difference(const SystemClock().nowUtc());
  await Workmanager().registerOneOffTask(
    _updateJob,
    _updateJob,
    initialDelay: wait.isNegative ? Duration.zero : wait,
    existingWorkPolicy: ExistingWorkPolicy.replace,
  );
}

Future<void> _withApp(
  Future<void> Function(ProviderContainer app) work, {
  String source = 'app',
}) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  final app = ProviderContainer(
    overrides: [logSourceProvider.overrideWithValue(source)],
  );
  try {
    await work(app);
  } finally {
    app.dispose();
  }
}

/// Asks Android for the daily run.
Future<void> startDailyJob() async {
  await Workmanager().initialize(backgroundJob);
  await Workmanager().registerPeriodicTask(
    'replan',
    'replan',
    frequency: const Duration(days: 1),
    existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
  );
}
