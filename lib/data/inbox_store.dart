import 'package:daytwine/core/clock.dart';
import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/milestone_store.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/week_recap.dart';
import 'package:drift/drift.dart';
import 'package:meta/meta.dart';

/// What the Notifications page can show.
enum InboxKind {
  recap,
  update,
  reply,
  suggestion,
  confirm,
  changed,
  joined,
  cheer,
}

@immutable
class InboxEntry {
  const InboxEntry({
    required this.id,
    required this.kind,
    required this.at,
    required this.isNew,
    this.spaceId,
    this.ref,
  });

  final String id;
  final InboxKind kind;
  final DateTime at;
  final bool isNew;
  final String? spaceId;

  /// The day of an update, or the ID of a routine.
  final String? ref;
}

/// The Notifications page. It is filled on this phone only.
class InboxStore {
  const InboxStore(this._db, {required this._clock});

  /// Older ones are cleaned up.
  static const keptDays = 60;

  final AppDatabase _db;
  final Clock _clock;

  int get _now => _clock.nowUtc().millisecondsSinceEpoch ~/ 1000;

  /// Adds one. The same [id] again changes nothing.
  Future<void> add(
    String id,
    InboxKind kind, {
    String? spaceId,
    String? ref,
    DateTime? at,
  }) => _db
      .into(_db.inbox)
      .insert(
        InboxCompanion.insert(
          id: id,
          kind: kind.name,
          spaceId: Value(spaceId),
          ref: Value(ref),
          at: at == null ? _now : at.millisecondsSinceEpoch ~/ 1000,
        ),
        mode: InsertMode.insertOrIgnore,
      );

  /// Adds one that takes the place of the last one with the same [id], such
  /// as a new kind word.
  Future<void> renew(
    String id,
    InboxKind kind, {
    String? spaceId,
    String? ref,
  }) => _db.transaction(() async {
    await remove(id);
    await add(id, kind, spaceId: spaceId, ref: ref);
  });

  Future<void> remove(String id) =>
      (_db.delete(_db.inbox)..where((i) => i.id.equals(id))).go();

  /// The newest first.
  Stream<List<InboxEntry>> watch() =>
      (_db.select(_db.inbox)..orderBy([
            (i) => OrderingTerm.desc(i.at),
            (i) => OrderingTerm(expression: i.id),
          ]))
          .watch()
          .map((rows) => [for (final row in rows) ?_entry(row)]);

  /// Null for a kind that only a newer version of the app knows.
  static InboxEntry? _entry(InboxRow row) {
    final kind = InboxKind.values.asNameMap()[row.kind];
    if (kind == null) return null;
    return InboxEntry(
      id: row.id,
      kind: kind,
      at: DateTime.fromMillisecondsSinceEpoch(row.at * 1000, isUtc: true),
      isNew: row.readAt == null,
      spaceId: row.spaceId,
      ref: row.ref,
    );
  }

  /// What was not looked at yet.
  Future<List<InboxEntry>> unread() async => [
    for (final row in await (_db.select(
      _db.inbox,
    )..where((i) => i.readAt.isNull())).get())
      ?_entry(row),
  ];

  Future<void> markRead() =>
      (_db.update(_db.inbox)..where((i) => i.readAt.isNull())).write(
        InboxCompanion(readAt: Value(_now)),
      );

  /// Tells once that the last week is ready (J4), and cleans up.
  Future<void> newDay({required Day today, required int firstWeekday}) =>
      _db.transaction(() async {
        await (_db.delete(_db.inbox)..where(
              (i) => i.at.isSmallerThanValue(_now - keptDays * 24 * 60 * 60),
            ))
            .go();
        final from = today.weekStart(firstWeekday).addDays(-7);
        final id = 'recap/$from';
        final known = await (_db.select(
          _db.inbox,
        )..where((i) => i.id.equals(id))).getSingleOrNull();
        if (known != null) return;
        final week = WeekRecap.of([
          for (final routine in await readRoutineDays(
            _db,
            from: from,
            to: from.addDays(6),
            today: today,
          ))
            routine.record,
        ], from: from);
        // An empty week has nothing to tell.
        if (week.all.done == 0) return;
        await add(id, InboxKind.recap, ref: '$from');
      });
}
