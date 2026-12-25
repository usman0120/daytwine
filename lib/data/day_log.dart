import 'dart:convert';

import 'package:daytwine/core/clock.dart';
import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/day_reasons.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/excuse.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

/// One of a routine's times on one day. It is what a circle stands for.
typedef DaySlot = ({String routineId, Day day, int slot});

/// Something done for a [DaySlot].
class NewLog {
  const NewLog.done({
    this.amount = 1,
    this.step,
    this.at,
    this.inCongregation = false,
    this.waitsForParent = false,
  });

  final double amount;

  /// The finished step, for a routine made of steps.
  final String? step;

  /// When it was done, in UTC. Null is now.
  final DateTime? at;

  /// A prayer prayed together with others (P3).
  final bool inCongregation;

  /// A child marked it, and it counts once a parent confirmed it (S13).
  final bool waitsForParent;
}

/// Saves what the person did (R5, R6, R7).
///
/// Every event is saved together with its outbox row, or not at all. Nothing
/// is ever changed or deleted: taking something back adds a `void` event.
class DayLog {
  DayLog(
    this._db, {
    required this._clock,
    required this._zoneName,
    this._source = 'app',
  });

  /// An entry made longer than this after it was done is "Added later".
  static const late = Duration(minutes: 15);

  /// Make-up prayers are kept here, beside the times of a day (H5).
  static const int makeupSlot = -1;

  /// Who logged an event that waits for a parent. A child has no account.
  static const child = 'child';

  /// What the detail of an event says about a prayer.
  static const congregation = 'congregation';

  final AppDatabase _db;
  final Clock _clock;
  final Future<String> Function() _zoneName;

  /// Where it is logged: `app`, `reminder` or `widget`.
  final String _source;

  /// Adds to what was already logged. Doing it ends an excuse.
  ///
  /// [later] marks a correction of a past day as "Added later".
  Future<void> add(DaySlot slot, List<NewLog> logs, {bool later = false}) =>
      _write(slot, later: later, (writer) async {
        await writer.takeBack((e) => e.action != 'done');
        await writer.allDone(logs);
      });

  /// Takes back everything logged for [slot], then saves [logs].
  Future<void> replace(DaySlot slot, List<NewLog> logs, {bool later = false}) =>
      _write(slot, later: later, (writer) async {
        await writer.takeBack((_) => true);
        await writer.allDone(logs);
      });

  /// Takes [amount] off, starting with what was logged last.
  Future<void> takeOff(DaySlot slot, double amount, {bool later = false}) =>
      _write(slot, later: later, (writer) async {
        var left = amount;
        for (final event in (await writer.live()).reversed) {
          if (event.action != 'done' || left <= 0) continue;
          await writer.takeBack((e) => e.id == event.id);
          if (event.amount > left) {
            await writer.done(
              NewLog.done(
                amount: event.amount - left,
                at: DateTime.fromMillisecondsSinceEpoch(
                  event.doneAt * 1000,
                  isUtc: true,
                ),
              ),
            );
          }
          left -= event.amount;
        }
      });

  /// Excuses [slot] and keeps the private [reason] on the phone.
  ///
  /// A part that was done stays, unless [takeBack] says it was a mistake.
  Future<void> excuse(
    DaySlot slot, {
    Reason? reason,
    bool takeBack = false,
    bool later = false,
  }) => _write(slot, later: later, (writer) async {
    await writer.takeBack((e) => takeBack || e.action != 'done');
    await writer.excuse(reason);
  });

  Future<void> removeExcuse(DaySlot slot) => _write(
    slot,
    later: false,
    (writer) => writer.takeBack((e) => e.action != 'done'),
  );

  /// Saves several changes together, or none of them.
  Future<void> together(Future<void> Function() changes) =>
      _db.transaction(changes);

  Stream<Reason?> watchReason(DaySlot slot) =>
      (_db.select(
        _db.dayNotes,
      )..where((n) => n.day.equals('${slot.day}'))).watch().asyncMap(
        (_) => readReason(_db, slot.routineId, slot.day, slot.slot),
      );

  Future<void> _write(
    DaySlot slot,
    Future<void> Function(_Writer writer) change, {
    required bool later,
  }) async {
    final now = _clock.nowUtc();
    final zone = await _zoneName();
    await _db.transaction(() async {
      final routine = await (_db.select(
        _db.routines,
      )..where((r) => r.id.equals(slot.routineId))).getSingle();
      await change(
        _Writer(
          _db,
          slot,
          routine.spaceId,
          now,
          zone,
          later: later,
          source: _source,
        ),
      );
    });
  }
}

/// Adds the events of one change. All share its moment and zone.
class _Writer {
  _Writer(
    this._db,
    this._slot,
    this._space,
    this._now,
    this._zone, {
    required this.later,
    required this._source,
  });

  final AppDatabase _db;
  final String _source;
  final DaySlot _slot;
  final String _space;
  final DateTime _now;
  final String _zone;
  final bool later;

  /// What still counts for this slot, oldest first.
  Future<List<EventRow>> live() async => [
    for (final event in await liveEvents(_db, _slot.routineId, _slot.day))
      if (event.slot == _slot.slot) event,
  ];

  Future<void> takeBack(bool Function(EventRow event) which) async {
    for (final event in (await live()).where(which)) {
      await _save('void', target: event.id);
      // The reason belonged to that excuse.
      if (event.action != 'done') await _reason(null);
    }
  }

  Future<void> done(NewLog log) async {
    final at = log.at ?? _now;
    if (at.isAfter(_now)) throw ArgumentError('That time has not come yet');
    await _save(
      'done',
      amount: log.amount,
      detail: log.step ?? (log.inCongregation ? DayLog.congregation : null),
      at: at,
      actor: log.waitsForParent ? DayLog.child : null,
    );
  }

  Future<void> allDone(List<NewLog> logs) async {
    for (final log in logs) {
      await done(log);
    }
  }

  Future<void> excuse(Reason? reason) async {
    await _save('excuse');
    await _reason(reason);
  }

  Future<void> _reason(Reason? reason) =>
      writeReason(_db, _slot.routineId, _slot.day, _slot.slot, reason);

  Future<void> _save(
    String action, {
    double amount = 1,
    String? detail,
    String? target,
    DateTime? at,
    String? actor,
  }) => addEvent(
    _db,
    EventsCompanion.insert(
      id: newId(),
      spaceId: _space,
      routineId: _slot.routineId,
      day: '${_slot.day}',
      slot: Value(_slot.slot),
      action: action,
      amount: Value(amount),
      detail: Value(detail),
      targetEvent: Value(target),
      actorUid: Value(actor),
      doneAt: (at ?? _now).millisecondsSinceEpoch ~/ 1000,
      loggedAt: _now.millisecondsSinceEpoch ~/ 1000,
      zone: _zone,
      source: later || (at != null && _now.difference(at) > DayLog.late)
          ? 'later'
          : _source,
    ),
  );
}

/// Version 7 IDs sort by time and never clash between phones.
String newId() => const Uuid().v7();

/// Saves an event and its outbox row. Call it in a transaction.
Future<void> addEvent(AppDatabase db, EventsCompanion event) async {
  await db.into(db.events).insert(event);
  // Sync reads the event itself, so nothing private is copied here.
  await db
      .into(db.outbox)
      .insert(
        OutboxCompanion.insert(
          path: 'spaces/${event.spaceId.value}/days/${event.day.value}',
          payload: jsonEncode({'event': event.id.value}),
        ),
      );
}

/// What was logged on [day] and not taken back, in the order it was done.
Future<List<EventRow>> liveEvents(
  AppDatabase db,
  String routineId,
  Day day,
) async {
  final events =
      await (db.select(db.events)
            ..where((e) => e.routineId.equals(routineId) & e.day.equals('$day'))
            ..orderBy([
              (e) => OrderingTerm(expression: e.doneAt),
              (e) => OrderingTerm(expression: e.id),
            ]))
          .get();
  final undone = {
    for (final e in events)
      if (e.action == 'void') e.targetEvent,
  };
  return [
    for (final e in events)
      if (const {'done', 'skip', 'excuse'}.contains(e.action) &&
          !undone.contains(e.id))
        e,
  ];
}
