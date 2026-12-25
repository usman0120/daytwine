import 'dart:convert';

import 'package:daytwine/core/clock.dart';
import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/data/own_space.dart';
import 'package:daytwine/data/remote/account_store.dart';
import 'package:daytwine/data/remote/outbox.dart';
import 'package:daytwine/domain/kind_word.dart';
import 'package:drift/drift.dart';
import 'package:meta/meta.dart';

enum PlanRole { doer, helper, parent }

/// Someone else in a plan.
@immutable
class Member {
  const Member({
    required this.uid,
    required this.name,
    required this.role,
    this.since,
    this.word,
    this.wordAt,
  });

  final String uid;

  /// What they call themselves, or what this person calls them.
  final String name;
  final PlanRole role;

  /// When they joined. Null when that was before this phone knew the plan.
  final DateTime? since;

  /// Their last kind word.
  final KindWord? word;
  final DateTime? wordAt;
}

typedef Invite = ({
  String code,
  PlanRole role,
  String note,
  String? pairCode,
  DateTime expiresAt,
});

/// A plan that two or more people see. The routines in it belong to one
/// person, the doer.
@immutable
class Plan {
  const Plan({
    required this.id,
    required this.role,
    required this.name,
    required this.members,
    this.isChild = false,
    this.zone,
    this.doerUid,
    this.pairId,
    this.isPaused = false,
    this.isMade = false,
    this.isOnlyHere = false,
    this.confirms = false,
    this.syncedAt,
    this.tellsUpdates = false,
    this.summaryAt,
    this.invite,
  });

  final String id;

  /// What this person is in it.
  final PlanRole role;

  /// Who it is about: the doer for a helper, and the one it was made for
  /// otherwise.
  final String name;

  /// Everyone else.
  final List<Member> members;

  /// A child's profile, on this phone or on another parent's.
  final bool isChild;

  /// The doer's time zone, such as `Asia/Karachi`.
  final String? zone;
  final String? doerUid;

  /// The same in both plans of "both of us" (S12).
  final String? pairId;
  final bool isPaused;

  /// This person made it.
  final bool isMade;

  /// A child that no other parent helps with. Nothing of it is in the cloud.
  final bool isOnlyHere;

  /// A parent confirms finished steps (S13).
  final bool confirms;

  /// When the doer's phone last sent something.
  final DateTime? syncedAt;

  // Choices of this phone.
  final bool tellsUpdates;

  /// Minutes after midnight for the evening summary (S5), or null.
  final int? summaryAt;
  final Invite? invite;

  /// Nobody has accepted yet. Nothing is tracked.
  bool get isWaiting => role == PlanRole.helper && doerUid == null;

  /// The other parents of a child.
  List<Member> get parents => [
    for (final member in members)
      if (member.role == PlanRole.parent) member,
  ];

  List<Member> get helpers => [
    for (final member in members)
      if (member.role == PlanRole.helper) member,
  ];
}

/// The people someone shares with, as this phone knows them (S1 to S9).
class PeopleStore {
  const PeopleStore(this._db, {required this._clock});

  /// One doer and five helpers (S9).
  static const maxHelpers = 5;
  static const maxPlans = 20;
  static const maxName = 40;

  final AppDatabase _db;
  final Clock _clock;

  int get _now => _clock.nowUtc().millisecondsSinceEpoch ~/ 1000;

  static DateTime? _time(int? seconds) => seconds == null
      ? null
      : DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true);

  Stream<List<Plan>> watch() => _db
      .customSelect(
        "SELECT 'plans'",
        readsFrom: {
          _db.spaces,
          _db.spaceMembers,
          _db.profiles,
          _db.invites,
          _db.blocked,
          _db.kv,
        },
      )
      .watch()
      .asyncMap((_) => read());

  /// Every plan that has not ended, in the order it came.
  Future<List<Plan>> read() => _db.transaction(() async {
    final me = (await AccountStore(_db).read())?.uid;
    final blocked = {
      for (final row in await _db.select(_db.blocked).get()) row.uid,
    };
    final spaces =
        await (_db.select(_db.spaces)
              ..where((s) => s.type.isNotValue('personal') & s.endedAt.isNull())
              ..orderBy([(s) => OrderingTerm(expression: s.id)]))
            .get();
    final members = await _db.select(_db.spaceMembers).get();
    final profiles = {
      for (final row in await _db.select(_db.profiles).get()) row.id: row,
    };
    final invites = {
      for (final row in await _db.select(_db.invites).get()) row.spaceId: row,
    };
    return [
      for (final space in spaces)
        if (_plan(
              space,
              members.where((m) => m.spaceId == space.id),
              profiles[space.doerProfileId],
              invites[space.id],
              me,
            )
            case final plan when !blocked.contains(plan.doerUid))
          plan,
    ];
  });

  Plan _plan(
    SpaceRow space,
    Iterable<SpaceMemberRow> members,
    ProfileRow? doer,
    InviteRow? invite,
    String? me,
  ) {
    final others = members.where((m) => m.uid != me).toList();
    final isMade = space.ownerUid == me;
    // The one who made a plan chose a name for the other person.
    String nameOf(SpaceMemberRow member) =>
        isMade &&
            space.type == 'shared' &&
            others.length == 1 &&
            space.title.isNotEmpty
        ? space.title
        : member.name;
    return Plan(
      id: space.id,
      role: PlanRole.values.byName(space.myRole),
      name: space.myRole == 'doer' ? space.title : doer?.displayName ?? '',
      isChild: space.type == 'managed',
      zone: space.type == 'managed' && (space.ownerUid == null || isMade)
          // Here, wherever that is.
          ? null
          : doer?.timeZone,
      doerUid: space.myRole == 'doer' ? me : doer?.remoteUid,
      pairId: space.pairId,
      isPaused: space.paused == 1,
      isMade: isMade,
      isOnlyHere: space.type == 'managed' && space.ownerUid == null,
      confirms: space.parentConfirms == 1,
      syncedAt: _time(space.syncedAt),
      tellsUpdates: space.tellUpdates == 1,
      summaryAt: space.summaryAt,
      members: [
        for (final member in others)
          Member(
            uid: member.uid,
            name: nameOf(member),
            role: PlanRole.values.asNameMap()[member.role] ?? PlanRole.helper,
            since: _time(member.since),
            word: _wordOf(member.cheer).$1,
            wordAt: _time(_wordOf(member.cheer).$2),
          ),
      ],
      invite: invite == null
          ? null
          : (
              code: invite.code,
              role: PlanRole.values.byName(invite.role),
              note: invite.note ?? '',
              pairCode: invite.pairCode,
              expiresAt: _time(invite.expiresAt)!,
            ),
    );
  }

  static (KindWord?, int?) _wordOf(String? saved) {
    if (saved == null) return (null, null);
    final json = jsonDecode(saved) as Map<String, Object?>;
    return (KindWord.tryParse(json['k']), json['at'] as int?);
  }

  static String wordJson(String word, int at) =>
      jsonEncode({'k': word, 'at': at});

  Future<void> _change(String space, SpacesCompanion change) =>
      (_db.update(_db.spaces)..where((s) => s.id.equals(space))).write(change);

  /// Sends a kind word (S6). It takes the place of the last one.
  Future<void> cheer(String space, KindWord word) => _db.transaction(() async {
    final me = (await AccountStore(_db).read())?.uid;
    if (me == null) return;
    final cheer = Value(wordJson(word.encode(), _now));
    await (_db.update(_db.spaceMembers)
          ..where((m) => m.spaceId.equals(space) & m.uid.equals(me)))
        .write(SpaceMembersCompanion(cheer: cheer));
    await enqueue(_db, 'spaces/$space/cheer');
  });

  /// While it is paused nothing new is sent. What was logged meanwhile goes
  /// when sharing starts again (S7).
  Future<void> setPaused(String space, {required bool isOn}) =>
      _db.transaction(() async {
        await _change(space, SpacesCompanion(paused: Value(isOn ? 1 : 0)));
        await enqueue(_db, 'spaces/$space/about');
      });

  Future<void> setTellsUpdates(String space, {required bool isOn}) =>
      _change(space, SpacesCompanion(tellUpdates: Value(isOn ? 1 : 0)));

  /// Null turns the evening summary off.
  Future<void> setSummaryAt(String space, int? minutes) =>
      _change(space, SpacesCompanion(summaryAt: Value(minutes)));

  /// The doer takes someone's access away. They only learn that it ended.
  Future<void> remove(String space, String uid) => _db.transaction(() async {
    await (_db.delete(
      _db.spaceMembers,
    )..where((m) => m.spaceId.equals(space) & m.uid.equals(uid))).go();
    await enqueue(_db, 'spaces/$space/remove/$uid');
  });

  /// A helper leaves. The person keeps their plan and its history. When both
  /// saw each other, both ways end.
  Future<void> leave(String space) => _db.transaction(() async {
    final me = (await AccountStore(_db).read())?.uid;
    final row = await (_db.select(
      _db.spaces,
    )..where((s) => s.id.equals(space))).getSingle();
    if (me == null || row.myRole == 'doer') return;
    await closePlan(_db, space, now: _now);
    await enqueue(_db, 'spaces/$space/remove/$me');
    if (row.pairId == null) return;
    for (final pair
        in await (_db.select(_db.spaces)..where(
              (s) => s.pairId.equals(row.pairId!) & s.myRole.equals('doer'),
            ))
            .get()) {
      for (final member in await (_db.select(
        _db.spaceMembers,
      )..where((m) => m.spaceId.equals(pair.id))).get()) {
        if (member.uid != me) await remove(pair.id, member.uid);
      }
    }
  });

  /// Ends everything with [uid] in both directions, at once on this phone.
  /// They are not told (X4).
  Future<void> block(String uid, String name) => _db.transaction(() async {
    await _db
        .into(_db.blocked)
        .insertOnConflictUpdate(
          BlockedCompanion.insert(uid: uid, name: Value(name), at: _now),
        );
    for (final plan in await _db.select(_db.spaces).get()) {
      if (plan.endedAt != null || plan.id == personalSpace) continue;
      final members = await (_db.select(
        _db.spaceMembers,
      )..where((m) => m.spaceId.equals(plan.id) & m.uid.equals(uid))).get();
      if (members.isEmpty) continue;
      if (plan.myRole == 'doer') {
        await remove(plan.id, uid);
      } else if (members.single.role == 'doer') {
        await leave(plan.id);
      }
    }
    await (_db.delete(_db.updateReplies)..where((r) => r.uid.equals(uid))).go();
  });

  Stream<List<BlockedRow>> watchBlocked() => (_db.select(
    _db.blocked,
  )..orderBy([(b) => OrderingTerm.desc(b.at)])).watch();

  Future<void> unblock(String uid) =>
      (_db.delete(_db.blocked)..where((b) => b.uid.equals(uid))).go();

  /// Tells the makers of the app what is wrong. It can only be sent, never
  /// read from the app.
  Future<void> report({
    required String about,
    required String space,
    required ReportReason reason,
    String words = '',
  }) => enqueue(_db, 'reports/${newId()}', {
    'about': about,
    'spaceId': space,
    'reason': reason.code,
    'text': words.trim(),
  });

  /// The doer's own clock, which the others see. Sent only when it changes.
  Future<void> keepZone(String zone) => _db.transaction(() async {
    if (await readKey(_db, _zoneKey) == zone) return;
    await writeKey(_db, _zoneKey, zone);
    await enqueueAbout(_db);
  });

  static const _zoneKey = 'my_zone';
  static Future<String?> myZone(AppDatabase db) => readKey(db, _zoneKey);
}

enum ReportReason {
  unkind('unkind'),
  pressure('pressure'),
  unknownPerson('unknown_person'),
  other('other');

  new(this.code);

  /// As the rules know it.
  final String code;
  static const maxWords = 500;
}

/// Tells every plan the person's name and clock again.
Future<void> enqueueAbout(AppDatabase db) => db.transaction(() async {
  await db.customStatement(
    "INSERT INTO outbox (path, payload) SELECT 'spaces/' || id || '/about', "
    "'{}' FROM spaces WHERE type <> 'personal' AND ended_at IS NULL",
  );
  db.markTablesUpdated([db.outbox]);
});

/// The plan closes on this phone. What waited for it is not needed any more.
Future<void> closePlan(AppDatabase db, String space, {required int now}) async {
  await (db.update(db.spaces)..where((s) => s.id.equals(space))).write(
    SpacesCompanion(endedAt: Value(now)),
  );
  await (db.delete(
    db.outbox,
  )..where((o) => o.path.like('spaces/$space/%'))).go();
  // Someone else's day is not kept after the plan ended.
  await (db.delete(db.routines)..where((r) => r.spaceId.equals(space))).go();
  await (db.delete(
    db.dailyUpdates,
  )..where((u) => u.spaceId.equals(space))).go();
}
