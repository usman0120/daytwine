import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/data/own_space.dart';
import 'package:daytwine/data/remote/outbox.dart';
import 'package:daytwine/domain/day.dart';
import 'package:drift/drift.dart';
import 'package:meta/meta.dart';

/// Why days are paused. It stays private (R8).
enum PauseReason { travel, illness, rest }

/// A pause that covers a day now.
@immutable
class ActivePause {
  const ActivePause({required this.from, required this.to, this.reason});

  final Day from;

  /// The last paused day. Null until the person comes back.
  final Day? to;
  final PauseReason? reason;
}

/// Saves the days on which routines rest (R8).
class PauseStore {
  const PauseStore(this._db);

  final AppDatabase _db;

  /// The pause of [day], for one routine or for everything.
  /// With [onlyPrayers] it is the one of prayers and fasts (P7).
  Stream<ActivePause?> watch(
    Day day, {
    String? routineId,
    bool onlyPrayers = false,
  }) => _covering(day, routineId, onlyPrayers: onlyPrayers).watch().map(
    (rows) => switch (rows.firstOrNull) {
      null => null,
      final row => ActivePause(
        from: Day.parse(row.fromDay),
        to: row.toDay == null ? null : Day.parse(row.toDay!),
        reason: PauseReason.values.asNameMap()[row.reason],
      ),
    },
  );

  SimpleSelectStatement<Pauses, PauseRow> _covering(
    Day day,
    String? routineId, {
    bool onlyPrayers = false,
  }) => _db.select(_db.pauses)
    ..where(
      (p) =>
          p.fromDay.isSmallerOrEqualValue('$day') &
          (p.toDay.isNull() | p.toDay.isBiggerOrEqualValue('$day')) &
          p.onlyPrayers.equals(onlyPrayers ? 1 : 0) &
          (routineId == null
              ? p.routineId.isNull()
              : p.routineId.equals(routineId)),
    )
    ..orderBy([(p) => OrderingTerm(expression: p.fromDay)]);

  /// Rests [days] days from [today], or until the person ends it.
  Future<void> start({
    required Day today,
    PauseReason? reason,
    int? days,
    String? routineId,
    bool onlyPrayers = false,
  }) => _db.transaction(() async {
    await end(today: today, routineId: routineId, onlyPrayers: onlyPrayers);
    for (final space in await _spacesFor(routineId)) {
      final id = newId();
      await _db
          .into(_db.pauses)
          .insert(
            PausesCompanion.insert(
              id: id,
              spaceId: space,
              fromDay: '$today',
              toDay: Value(days == null ? null : '${today.addDays(days - 1)}'),
              reason: Value(reason?.name),
              onlyPrayers: Value(onlyPrayers ? 1 : 0),
              routineId: Value(routineId),
            ),
          );
      await _queue(space, id);
    }
  });

  /// Today counts again. The days before it stay paused.
  Future<void> end({
    required Day today,
    String? routineId,
    bool onlyPrayers = false,
  }) => _db.transaction(() async {
    for (final pause in await _covering(
      today,
      routineId,
      onlyPrayers: onlyPrayers,
    ).get()) {
      final row = _db.pauses.id.equals(pause.id);
      if (pause.fromDay == '$today') {
        await (_db.delete(_db.pauses)..where((_) => row)).go();
      } else {
        await (_db.update(_db.pauses)..where((_) => row)).write(
          PausesCompanion(toDay: Value('${today.addDays(-1)}')),
        );
      }
      await _queue(pause.spaceId, pause.id);
    }
  });

  /// Everything the person does, also what others planned for them.
  Future<List<String>> _spacesFor(String? routineId) async {
    if (routineId != null) {
      final routine = await (_db.select(
        _db.routines,
      )..where((r) => r.id.equals(routineId))).getSingle();
      return [routine.spaceId];
    }
    await ownSpace(_db);
    final mine = await (_db.select(
      _db.spaces,
    )..where((s) => s.myRole.equals('doer') & s.endedAt.isNull())).get();
    return [for (final space in mine) space.id];
  }

  Future<void> _queue(String space, String id) async {
    await enqueue(_db, 'spaces/$space/pauses/$id', {'pause': id});
    // The others in a plan learn the dates, and never the reason.
    if (space != personalSpace) {
      await enqueue(_db, 'spaces/$space/about', {'pause': id});
    }
  }
}
