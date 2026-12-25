import 'dart:convert';

import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/reminder_plan.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:daytwine/domain/slot_time.dart';
import 'package:drift/drift.dart';

/// An alarm this app gave to Android.
typedef SetAlarm = ({int id, String owner, Day day, int slot, DateTime at});

/// Wanted reminders, and the alarms now set in Android.
class ReminderStore {
  const ReminderStore(this._db);

  final AppDatabase _db;

  /// The reminders of every routine that has one.
  Future<Map<String, List<ReminderRule>>> rules() async {
    final rows = await (_db.select(
      _db.reminders,
    )..where((r) => r.enabled.equals(1))).get();
    final byRoutine = <String, List<ReminderRule>>{};
    for (final row in rows) {
      byRoutine.putIfAbsent(row.routineId, () => []).add(_rule(row));
    }
    return byRoutine;
  }

  Stream<bool> watchAny() =>
      (_db.select(_db.reminders)
            ..where((r) => r.enabled.equals(1))
            ..limit(1))
          .watch()
          .map((rows) => rows.isNotEmpty);

  Future<List<SetAlarm>> alarms() async => [
    for (final row in await _db.select(_db.alarms).get())
      (
        id: row.notificationId,
        owner: row.routineId,
        day: Day.parse(row.day),
        slot: row.slot,
        at: DateTime.fromMillisecondsSinceEpoch(row.fireAt * 1000, isUtc: true),
      ),
  ];

  /// Remembers an alarm and gives it a number.
  Future<int> addAlarm({
    required String owner,
    required Day day,
    required int slot,
    required DateTime at,
  }) => _db
      .into(_db.alarms)
      .insert(
        AlarmsCompanion.insert(
          routineId: owner,
          day: '$day',
          slot: slot,
          fireAt: at.millisecondsSinceEpoch ~/ 1000,
        ),
      );

  Future<void> removeAlarm(int id) =>
      (_db.delete(_db.alarms)..where((a) => a.notificationId.equals(id))).go();
}

ReminderRule _rule(ReminderRow row) => ReminderRule(
  slot: row.slot,
  offset: row.offsetMin,
  isImportant: row.important != 0,
  every: row.everyMin,
);

/// The reminder of a routine as it is edited. Null when there is none.
Future<DraftReminder?> readReminder(
  AppDatabase db,
  String routineId,
  List<SlotTime> slots,
) async {
  final rows =
      await (db.select(db.reminders)
            ..where((r) => r.routineId.equals(routineId) & r.enabled.equals(1))
            ..orderBy([(r) => OrderingTerm(expression: r.slot)]))
          .get();
  if (rows.isEmpty) return null;
  final first = _rule(rows.first);
  final minutes = slots.first.order + first.offset;
  return DraftReminder(
    minutes: slots.length == 1 ? minutes % (24 * 60) : null,
    isImportant: first.isImportant,
    every: first.every,
    daysBefore: slots.length == 1 && minutes < 0
        ? (-minutes / (24 * 60)).ceil()
        : 0,
  );
}

/// Saves the reminder of [draft] for each of its times. Call it in a
/// transaction.
Future<void> writeReminder(
  AppDatabase db,
  String routineId,
  RoutineDraft draft,
) async {
  await (db.delete(
    db.reminders,
  )..where((r) => r.routineId.equals(routineId))).go();
  if (draft.reminder case final reminder?) {
    final times = draft.timesInOrder;
    for (final (slot, time) in times.indexed) {
      final minutes = times.length == 1 ? reminder.minutes : null;
      await db
          .into(db.reminders)
          .insert(
            RemindersCompanion.insert(
              routineId: routineId,
              slot: slot,
              offsetMin: Value(
                minutes == null
                    ? 0
                    : minutes - time.order - reminder.daysBefore * 24 * 60,
              ),
              important: Value(reminder.isImportant ? 1 : 0),
              everyMin: Value(minutes == null ? null : reminder.every),
            ),
          );
    }
  }
  await db
      .into(db.outbox)
      .insert(
        OutboxCompanion.insert(
          path: 'private/reminders/$routineId',
          payload: jsonEncode({'reminders': routineId}),
        ),
      );
}

/// Tells when something changed that an alarm may depend on.
Stream<void> reminderChanges(AppDatabase db) => db.tableUpdates(
  TableUpdateQuery.onAllTables([
    db.events,
    db.pauses,
    db.reminders,
    db.routineVersions,
    db.routines,
    db.kv,
    // A finished day needs no evening reminder.
    db.dayNotes,
    // What others send may be told, and the own update may be gone.
    db.dailyUpdates,
    db.inbox,
    db.spaces,
  ]),
);

/// A number that changes when another connection writes to the file.
Future<int> databaseVersion(AppDatabase db) async =>
    (await db.customSelect('PRAGMA data_version').getSingle()).read<int>(
      'data_version',
    );
