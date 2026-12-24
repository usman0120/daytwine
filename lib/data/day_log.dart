import 'dart:convert';

import 'package:daytwine/core/clock.dart';
import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/domain/day.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

/// One of a routine's times on one day. It is what a circle stands for.
typedef DaySlot = ({String routineId, Day day, int slot});

/// Something to save for a [DaySlot].
class NewLog {
  const NewLog.done({this.amount = 1, this.step}) : _action = 'done';
  const NewLog.excuse() : _action = 'excuse', amount = 1, step = null;

  final String _action;
  final double amount;

  /// The finished step, for a routine made of steps.
  final String? step;
}

/// Saves what the person did (R5, R6, R7).
///
/// Every event is saved together with its outbox row, or not at all. Nothing
/// is ever changed or deleted: taking something back adds a `void` event.
class DayLog {
  DayLog(this._db, {required this._clock, required this._zoneName});

  final AppDatabase _db;
  final Clock _clock;
  final Future<String> Function() _zoneName;

  /// Adds to what was already logged.
  Future<void> add(DaySlot slot, List<NewLog> logs, {bool later = false}) =>
      _save(slot, logs, later: later, takeBack: false);

  /// Takes back everything logged for [slot], then saves [logs].
  ///
  /// [later] marks a correction of a past day as "Added later".
  Future<void> replace(DaySlot slot, List<NewLog> logs, {bool later = false}) =>
      _save(slot, logs, later: later, takeBack: true);

  Future<void> _save(
    DaySlot slot,
    List<NewLog> logs, {
    required bool later,
    required bool takeBack,
  }) async {
    final now = _clock.nowUtc().millisecondsSinceEpoch ~/ 1000;
    final zone = await _zoneName();
    await _db.transaction(() async {
      final routine = await (_db.select(
        _db.routines,
      )..where((r) => r.id.equals(slot.routineId))).getSingle();

      Future<void> save(
        String action, {
        double amount = 1,
        String? step,
        String? target,
      }) async {
        // Version 7 IDs sort by time and never clash between phones.
        final id = const Uuid().v7();
        await _db
            .into(_db.events)
            .insert(
              EventsCompanion.insert(
                id: id,
                spaceId: routine.spaceId,
                routineId: slot.routineId,
                day: '${slot.day}',
                slot: Value(slot.slot),
                action: action,
                amount: Value(amount),
                detail: Value(step),
                targetEvent: Value(target),
                doneAt: now,
                loggedAt: now,
                zone: zone,
                source: later ? 'later' : 'app',
              ),
            );
        // Sync reads the event itself, so nothing private is copied here.
        await _db
            .into(_db.outbox)
            .insert(
              OutboxCompanion.insert(
                path: 'spaces/${routine.spaceId}/days/${slot.day}',
                payload: jsonEncode({'event': id}),
              ),
            );
      }

      if (takeBack) {
        for (final id in await _stillCounting(slot)) {
          await save('void', target: id);
        }
      }
      for (final log in logs) {
        await save(log._action, amount: log.amount, step: log.step);
      }
    });
  }

  Future<List<String>> _stillCounting(DaySlot slot) async {
    final events =
        await (_db.select(_db.events)..where(
              (e) =>
                  e.routineId.equals(slot.routineId) &
                  e.day.equals('${slot.day}') &
                  e.slot.equals(slot.slot),
            ))
            .get();
    final undone = {for (final e in events) e.targetEvent};
    return [
      for (final e in events)
        if (const {'done', 'skip', 'excuse'}.contains(e.action) &&
            !undone.contains(e.id))
          e.id,
    ];
  }
}
