import 'package:daytwine/core/clock.dart';
import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/data/people_store.dart';
import 'package:daytwine/data/remote/account_store.dart';
import 'package:daytwine/data/remote/outbox.dart';
import 'package:daytwine/data/routine_history.dart';
import 'package:daytwine/data/routine_store.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:drift/drift.dart';

/// Something that was done and not taken back, as a parent sees it.
typedef ChildMark = ({
  String event,
  String routine,
  Day day,
  int slot,

  /// Null for a routine without steps.
  String? step,
  DateTime at,

  /// It counts only after a parent confirmed it.
  bool isWaiting,

  /// The child marked it, and a parent agreed.
  bool isConfirmed,
});

/// Children on a parent's phone (S10, S13). A child has no account, email or
/// birth date, and stays on this phone until another parent is invited.
class ChildStore {
  const ChildStore(this._db, {required this._clock, required this._zoneName});

  final AppDatabase _db;
  final Clock _clock;
  final Future<String> Function() _zoneName;

  int get _now => _clock.nowUtc().millisecondsSinceEpoch ~/ 1000;

  /// Returns the space the child's routines are in.
  Future<String> add({
    required String name,
    required List<RoutineDraft> routines,
    required bool confirms,
  }) => _db.transaction(() async {
    final id = newId();
    await _db
        .into(_db.profiles)
        .insert(
          ProfilesCompanion.insert(
            id: id,
            kind: 'child',
            displayName: name.trim(),
            timeZone: '',
            createdAt: _now,
          ),
        );
    await _db
        .into(_db.spaces)
        .insert(
          SpacesCompanion.insert(
            id: id,
            type: 'managed',
            myRole: 'parent',
            title: name.trim(),
            doerProfileId: Value(id),
            parentConfirms: Value(confirms ? 1 : 0),
          ),
        );
    final store = RoutineStore(_db, clock: _clock);
    for (final routine in routines) {
      await store.add(routine.copyWith(reminder: () => null), space: id);
    }
    return id;
  });

  /// What was done since [from], the oldest first.
  Stream<List<ChildMark>> watchMarks(String space, {required Day from}) =>
      (_db.select(_db.events)
            ..where(
              (e) =>
                  e.spaceId.equals(space) & e.day.isBiggerOrEqualValue('$from'),
            )
            ..orderBy([
              (e) => OrderingTerm(expression: e.doneAt),
              (e) => OrderingTerm(expression: e.id),
            ]))
          .watch()
          .map(_marks);

  List<ChildMark> _marks(List<EventRow> events) {
    final undone = {
      for (final e in events)
        if (e.action == 'void') e.targetEvent,
    };
    final confirmed = confirmedEvents(events);
    return [
      for (final e in events)
        if (e.action == 'done' && !undone.contains(e.id))
          (
            event: e.id,
            routine: e.routineId,
            day: Day.parse(e.day),
            slot: e.slot,
            step: e.detail,
            at: DateTime.fromMillisecondsSinceEpoch(
              e.doneAt * 1000,
              isUtc: true,
            ),
            isWaiting: e.actorUid == DayLog.child && !confirmed.contains(e.id),
            isConfirmed: e.actorUid == DayLog.child && confirmed.contains(e.id),
          ),
    ];
  }

  /// A parent agrees with what the child marked (S13).
  Future<void> confirm(Iterable<ChildMark> marks) async {
    final zone = await _zoneName();
    await _db.transaction(() async {
      for (final mark in marks) {
        if (mark.isWaiting) await _about(mark, 'confirm', mark.event, zone);
      }
    });
  }

  /// Takes a confirmation back. What the child marked waits again.
  Future<void> unconfirm(ChildMark mark) async {
    final zone = await _zoneName();
    await _db.transaction(() async {
      final events = await (_db.select(
        _db.events,
      )..where((e) => e.routineId.equals(mark.routine))).get();
      final undone = {
        for (final e in events)
          if (e.action == 'void') e.targetEvent,
      };
      for (final e in events) {
        if (e.action != 'confirm' ||
            e.targetEvent != mark.event ||
            undone.contains(e.id)) {
          continue;
        }
        await _about(mark, 'void', e.id, zone);
      }
    });
  }

  /// The parent says it was not done after all.
  Future<void> takeBack(ChildMark mark) async {
    final zone = await _zoneName();
    await _db.transaction(() => _about(mark, 'void', mark.event, zone));
  }

  Future<void> _about(
    ChildMark mark,
    String action,
    String target,
    String zone,
  ) async {
    final event = await (_db.select(
      _db.events,
    )..where((e) => e.id.equals(mark.event))).getSingle();
    await addEvent(
      _db,
      EventsCompanion.insert(
        id: newId(),
        spaceId: event.spaceId,
        routineId: event.routineId,
        day: event.day,
        slot: Value(event.slot),
        action: action,
        targetEvent: Value(target),
        doneAt: _now,
        loggedAt: _now,
        zone: zone,
        source: 'app',
      ),
    );
  }

  /// Switched off, steps count at once, also the ones that wait now.
  Future<void> setConfirms(String space, {required bool isOn}) async {
    if (!isOn) {
      final events = await (_db.select(
        _db.events,
      )..where((e) => e.spaceId.equals(space))).get();
      await confirm(_marks(events));
    }
    await _db.transaction(() async {
      await (_db.update(_db.spaces)..where((s) => s.id.equals(space))).write(
        SpacesCompanion(parentConfirms: Value(isOn ? 1 : 0)),
      );
      await enqueue(_db, 'spaces/$space/about');
    });
  }

  /// Takes the profile off this phone. Other parents keep it.
  Future<void> remove(String space) async {
    final row = await (_db.select(
      _db.spaces,
    )..where((s) => s.id.equals(space))).getSingle();
    if (row.ownerUid != null) {
      return await PeopleStore(_db, clock: _clock).leave(space);
    }
    await _db.transaction(() async {
      await (_db.delete(
        _db.outbox,
      )..where((o) => o.path.like('spaces/$space/%'))).go();
      await (_db.delete(_db.spaces)..where((s) => s.id.equals(space))).go();
      await (_db.delete(_db.profiles)..where((p) => p.id.equals(space))).go();
    });
  }

  // ---- Child mode ----

  static const _modeKey = 'child_mode';

  /// The child who has the phone now, also after the app was closed.
  static Future<String?> inMode(AppDatabase db) async {
    final space = await readKey(db, _modeKey);
    if (space == null) return null;
    final row = await (db.select(
      db.spaces,
    )..where((s) => s.id.equals(space) & s.endedAt.isNull())).getSingleOrNull();
    return row?.id;
  }

  Future<void> setMode(String? space) => writeKey(_db, _modeKey, space);
}
