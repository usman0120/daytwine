import 'package:daytwine/core/clock.dart';
import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/data/people_store.dart';
import 'package:daytwine/data/remote/account_store.dart';
import 'package:daytwine/data/remote/cloud.dart';
import 'package:daytwine/data/remote/doc_codec.dart';
import 'package:daytwine/data/remote/outbox.dart';
import 'package:daytwine/data/remote/sync.dart';
import 'package:daytwine/data/routine_store.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/invite_code.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:drift/drift.dart';
import 'package:meta/meta.dart';

enum ShareProblem {
  offline,

  /// Nobody is signed in, or they have to sign in again.
  signedOut,

  /// Syncing was turned off, and sharing needs it.
  syncOff,

  /// There is no such invite.
  unknown,

  /// It was used, it ended, or the plan is full.
  used,

  /// The person made it themself.
  own,

  /// More plans than one account may have.
  tooMany,
  refused,
}

class ShareException implements Exception {
  const ShareException(this.problem);

  final ShareProblem problem;

  @override
  String toString() => 'ShareException: ${problem.name}';
}

/// A routine for someone else's plan.
typedef PlannedRoutine = ({RoutineDraft draft, String? pack, String? faith});

/// One routine as an invite shows it.
@immutable
class InvitedRoutine {
  const InvitedRoutine(this.id, this.row, this.versions);

  final String id;
  final RoutinesCompanion row;
  final List<RoutineVersionsCompanion> versions;

  String get title => row.title.value;
  String get colour => row.colour.value;
  RoutineDraft get draft => draftOf(row, versions.last);
}

/// What someone sees before they accept (S2).
@immutable
class Invitation {
  const Invitation({
    required this.code,
    required this.space,
    required this.role,
    required this.from,
    required this.to,
    required this.note,
    required this.zone,
    required this.routines,
    required this.pairCode,
  });

  final String code;
  final String space;
  final PlanRole role;

  /// Who made it, and what they call the other person.
  final String from;
  final String to;
  final String note;

  /// The clock of the one who made it.
  final String? zone;
  final List<InvitedRoutine> routines;
  final String? pairCode;

  /// Each does the routines and sees the other (S12).
  bool get isForBoth => pairCode != null;
}

/// Makes plans and invites, and joins them (S1, S2, S9, S12). These need a
/// connection, because a code must exist before it is given to someone.
class Sharing {
  const Sharing(
    this._db, {
    required this._cloud,
    required this._sync,
    required this._clock,
  });

  static const _lasts = Duration(days: 7);

  /// Tables can hold more, but an invite cannot.
  static const maxRoutines = 60;

  final AppDatabase _db;
  final Cloud _cloud;
  final Sync _sync;
  final Clock _clock;

  RoutineStore get _routines => RoutineStore(_db, clock: _clock);
  PeopleStore get _people => PeopleStore(_db, clock: _clock);

  Future<Account> _account() async {
    final account = await AccountStore(_db).read();
    if (account == null) throw const ShareException(ShareProblem.signedOut);
    if (!account.isSyncOn) throw const ShareException(ShareProblem.syncOff);
    return account;
  }

  /// Does [work] while no sync runs, and gives its problems a name.
  Future<T> _alone<T>(Future<T> Function() work) async {
    try {
      return await _sync.alone(work);
    } on CloudException catch (error) {
      throw ShareException(switch (error.problem) {
        CloudProblem.offline => ShareProblem.offline,
        CloudProblem.signedOut => ShareProblem.signedOut,
        CloudProblem.refused => ShareProblem.refused,
      });
    }
  }

  Future<void> _checkRoom() async {
    if ((await _people.read()).length >= PeopleStore.maxPlans) {
      throw const ShareException(ShareProblem.tooMany);
    }
  }

  Map<String, Object?> _space(
    Account account, {
    required String title,
    required bool isHelper,
    required String? zone,
    String? pair,
    String type = 'shared',
  }) => {
    'type': type,
    'ownerUid': account.uid,
    'doerUid': isHelper ? null : account.uid,
    'members': {account.uid: isHelper ? 'helper' : 'doer'},
    'memberIds': [account.uid],
    'names': {account.uid: account.name},
    'title': title,
    if (!isHelper) 'tz': zone ?? 'UTC',
    'pair': ?pair,
    'updatedAt': const ServerTime(),
  };

  /// Makes a plan for someone who accepts it first (S1). With [isForBoth] the
  /// person does the same routines, and each sees the other. Returns the plan.
  Future<String> makePlan({
    required String name,
    required List<PlannedRoutine> routines,
    required bool isForBoth,
    String note = '',
  }) async {
    final account = await _account();
    await _checkRoom();
    final zone = await PeopleStore.myZone(_db);
    final theirs = newId();
    final mine = isForBoth ? newId() : null;
    await _alone(
      () => _cloud.write([
        PutDoc(
          'spaces/$theirs',
          _space(account, title: name, isHelper: true, zone: zone, pair: mine),
        ),
        if (mine != null)
          PutDoc(
            'spaces/$mine',
            _space(
              account,
              title: name,
              isHelper: false,
              zone: zone,
              pair: mine,
            ),
          ),
      ]),
    );
    await _alone(() async {
      await _sync.open(account.uid, theirs);
      if (mine != null) await _sync.open(account.uid, mine);
      await _db.transaction(() async {
        for (final routine in routines.take(maxRoutines)) {
          await _routines.add(
            routine.draft,
            pack: routine.pack,
            faith: routine.faith,
            space: theirs,
            isProposed: true,
          );
          if (mine != null) {
            await _routines.add(
              routine.draft.copyWith(reminder: () => null),
              pack: routine.pack,
              faith: routine.faith,
              space: mine,
            );
          }
        }
      });
    });
    await invite(theirs, note: note);
    return theirs;
  }

  /// Changes a plan before it is accepted. A routine with an ID was in it, and
  /// one that is missing now goes away. In "both of us" new ones join the
  /// person's own half too.
  Future<void> changePlan(
    String space,
    List<({String? id, PlannedRoutine routine})> routines, {
    required Day today,
  }) async {
    final plan = (await _people.read()).firstWhere((p) => p.id == space);
    final before =
        await (_db.select(_db.routines)..where(
              (r) => r.spaceId.equals(space) & r.status.equals('proposed'),
            ))
            .get();
    final mine = plan.pairId;
    // The same routine in my own half of a plan for both.
    Future<RoutineRow?> ownOf(RoutineRow row) async => mine == null
        ? null
        : await (_db.select(_db.routines)
                ..where(
                  (r) =>
                      r.spaceId.equals(mine) &
                      r.title.equals(row.title) &
                      r.status.equals('active'),
                )
                ..limit(1))
              .getSingleOrNull();
    await _db.transaction(() async {
      final kept = {for (final (:id, routine: _) in routines) ?id};
      for (final row in before.where((r) => !kept.contains(r.id))) {
        await _routines.withdraw(row.id);
        if (await ownOf(row) case final own?) {
          await _routines.archive(own.id, today: today);
        }
      }
      for (final (:id, :routine) in routines) {
        if (id != null) {
          final row = before.where((r) => r.id == id).firstOrNull;
          if (row == null) continue;
          if (await ownOf(row) case final own?) {
            final now = await _routines.read(own.id, today: today);
            await _routines.save(
              own.id,
              // The reminder is my own choice.
              routine.draft.copyWith(reminder: () => now.draft.reminder),
              today: today,
            );
          }
          await _routines.saveForOther(id, routine.draft, theirToday: today);
          continue;
        }
        for (final to in [space, ?mine]) {
          await _routines.add(
            routine.draft.copyWith(reminder: () => null),
            pack: routine.pack,
            faith: routine.faith,
            space: to,
            isProposed: to == space,
          );
        }
      }
    });
    await renewInvite(space);
  }

  /// Lets someone see the person's day or some of their routines. They get a
  /// plan of their own, so each can be told something else (U8).
  Future<String> makeWatchers({
    required String name,
    required List<String> routines,
    required Day today,
  }) async {
    final account = await _account();
    await _checkRoom();
    final id = newId();
    final zone = await PeopleStore.myZone(_db);
    await _alone(
      () => _cloud.write([
        PutDoc(
          'spaces/$id',
          _space(account, title: name, isHelper: false, zone: zone),
        ),
      ]),
    );
    await _alone(() => _sync.open(account.uid, id));
    for (final routine in routines) {
      await _routines.moveTo(routine, id, today: today);
    }
    await invite(id);
    return id;
  }

  /// Lets another parent help with a child (S10). Until then nothing about
  /// the child was in the cloud, so now all of it goes up.
  Future<String> shareChild(String space) async {
    final account = await _account();
    final row = await (_db.select(
      _db.spaces,
    )..where((s) => s.id.equals(space))).getSingle();
    if (row.ownerUid == null) {
      final child = await (_db.select(
        _db.profiles,
      )..where((p) => p.id.equals(row.doerProfileId!))).getSingle();
      final zone = await PeopleStore.myZone(_db);
      await _alone(
        () => _cloud.write([
          PutDoc('spaces/$space', {
            'type': 'managed',
            'ownerUid': account.uid,
            'doerUid': null,
            'members': {account.uid: 'parent'},
            'memberIds': [account.uid],
            'names': {account.uid: account.name},
            'title': child.displayName,
            'tz': zone ?? 'UTC',
            'confirm': row.parentConfirms == 1,
            'updatedAt': const ServerTime(),
          }),
        ]),
      );
      await _db.transaction(() async {
        await (_db.update(_db.spaces)..where((s) => s.id.equals(space))).write(
          SpacesCompanion(ownerUid: Value(account.uid)),
        );
        for (final (part, payload) in const [
          ("'routines/' || id AS path FROM routines", '{}'),
          ("'days/' || day AS path FROM events", '{"all":true}'),
        ]) {
          await _db.customStatement(
            'INSERT INTO outbox (path, payload) '
            "SELECT DISTINCT 'spaces/' || space_id || '/' || path, ?2 FROM "
            '(SELECT space_id, $part WHERE space_id = ?1)',
            [space, payload],
          );
        }
      });
      await _alone(() => _sync.open(account.uid, space));
    }
    return await invite(space);
  }

  /// A new invite for a plan. The one before it stops working.
  Future<String> invite(String space, {String note = ''}) async {
    final account = await _account();
    // What it shows must be in the plan already.
    await _sync.run(pull: false, force: true);
    final plan = (await _people.read()).firstWhere((p) => p.id == space);
    final code = InviteCode.make();
    final pair = plan.role == PlanRole.helper && plan.pairId != null
        ? InviteCode.make()
        : null;
    final ends = _clock.nowUtc().add(_lasts);
    // A few minutes less, in case this phone's clock runs ahead.
    final expires = ends.subtract(const Duration(minutes: 10));
    final role = switch (plan.role) {
      PlanRole.helper => 'doer',
      PlanRole.doer => 'helper',
      PlanRole.parent => 'parent',
    };
    await _alone(() async {
      await _cloud.write([
        for (final old in [plan.invite?.code, plan.invite?.pairCode].nonNulls)
          DeleteDoc('invites/$old'),
        PutDoc('invites/$code', {
          'spaceId': space,
          'role': role,
          'createdBy': account.uid,
          'preview': await _preview(account, plan, note: note, pair: pair),
          'usedBy': null,
          'expiresAt': expires,
        }),
        if (pair != null)
          PutDoc('invites/$pair', {
            'spaceId': plan.pairId,
            'role': 'helper',
            'createdBy': account.uid,
            'preview': {'from': account.name},
            'usedBy': null,
            'expiresAt': expires,
          }),
      ]);
      await _db.transaction(() async {
        await (_db.delete(
          _db.invites,
        )..where((i) => i.spaceId.equals(space))).go();
        await _db
            .into(_db.invites)
            .insert(
              InvitesCompanion.insert(
                code: code,
                spaceId: space,
                role: role,
                note: Value(note.trim().isEmpty ? null : note.trim()),
                pairCode: Value(pair),
                expiresAt: expires.millisecondsSinceEpoch ~/ 1000,
              ),
            );
      });
    });
    return code;
  }

  Future<Map<String, Object?>> _preview(
    Account account,
    Plan plan, {
    required String note,
    required String? pair,
  }) async => {
    'from': account.name,
    'title': '',
    'for': plan.name.length > 40 ? plan.name.substring(0, 40) : plan.name,
    'note': note.trim(),
    'tz': await PeopleStore.myZone(_db) ?? '',
    'pair': ?pair,
    'items': [
      for (final (row, versions) in await _shown(plan))
        {'id': row.id, ...routineToCloud(row, versions, uid: account.uid)},
    ],
  };

  /// The routines an invite shows.
  Future<List<(RoutineRow, List<RoutineVersionRow>)>> _shown(Plan plan) async {
    final rows =
        await (_db.select(_db.routines)
              ..where(
                (r) =>
                    r.spaceId.equals(plan.id) &
                    r.status.equals(
                      plan.role == PlanRole.helper ? 'proposed' : 'active',
                    ),
              )
              ..orderBy([(r) => OrderingTerm(expression: r.sortOrder)])
              ..limit(maxRoutines))
            .get();
    return [
      for (final row in rows)
        (
          row,
          await (_db.select(_db.routineVersions)
                ..where((v) => v.routineId.equals(row.id))
                ..orderBy([(v) => OrderingTerm(expression: v.fromDay)]))
              .get(),
        ),
    ];
  }

  /// Puts new words or a changed plan in the invite. The link stays the same.
  Future<void> renewInvite(String space, {String? note}) async {
    final account = await _account();
    await _sync.run(pull: false, force: true);
    final plan = (await _people.read()).firstWhere((p) => p.id == space);
    final invite = plan.invite;
    if (invite == null) return;
    final words = note ?? invite.note;
    await _alone(() async {
      await _cloud.write([
        PutDoc('invites/${invite.code}', {
          'preview': await _preview(
            account,
            plan,
            note: words,
            pair: invite.pairCode,
          ),
        }, merge: true),
      ]);
      await (_db.update(
        _db.invites,
      )..where((i) => i.code.equals(invite.code))).write(
        InvitesCompanion(
          note: Value(words.trim().isEmpty ? null : words.trim()),
        ),
      );
    });
  }

  /// Takes an invite back. A plan that nobody accepted goes with it.
  Future<void> cancel(String space) async {
    final account = await _account();
    final plan = (await _people.read()).firstWhere((p) => p.id == space);
    await _alone(() async {
      final codes = [plan.invite?.code, plan.invite?.pairCode].nonNulls;
      if (codes.isNotEmpty) {
        await _cloud.write([
          for (final code in codes) DeleteDoc('invites/$code'),
        ]);
      }
      final isEmpty = plan.isWaiting && plan.isMade;
      if (isEmpty) await _deleteUnused(account.uid, space);
      await _db.transaction(() async {
        await (_db.delete(
          _db.invites,
        )..where((i) => i.spaceId.equals(space))).go();
        if (!isEmpty) return;
        await (_db.delete(
          _db.outbox,
        )..where((o) => o.path.like('spaces/$space/%'))).go();
        await (_db.delete(_db.spaces)..where((s) => s.id.equals(space))).go();
        await (_db.delete(_db.profiles)..where((p) => p.id.equals(space))).go();
      });
    });
  }

  Future<void> _deleteUnused(String uid, String space) async {
    final docs = await _cloud.changed('spaces/$space/routines');
    if (docs.isNotEmpty) {
      await _cloud.write([for (final doc in docs) DeleteDoc(doc.path)]);
    }
    await _cloud.write([DeleteDoc('spaces/$space')]);
  }

  // ---- The other side ----

  /// Reads an invite, and shows everything in it before anything happens.
  Future<Invitation> look(String code) async {
    final account = await _account();
    final doc = await _alone(() => _cloud.read('invites/$code'));
    if (doc == null) throw const ShareException(ShareProblem.unknown);
    final data = doc.data;
    if (data['createdBy'] == account.uid) {
      throw const ShareException(ShareProblem.own);
    }
    final expires = data['expiresAt'];
    if (data['usedBy'] != null ||
        expires is! DateTime ||
        !expires.isAfter(_clock.nowUtc())) {
      throw const ShareException(ShareProblem.used);
    }
    final blocked = await (_db.select(
      _db.blocked,
    )..where((b) => b.uid.equals('${data['createdBy']}'))).getSingleOrNull();
    final role = PlanRole.values.asNameMap()[data['role']];
    final space = data['spaceId'];
    if (blocked != null || role == null || space is! String) {
      throw const ShareException(ShareProblem.unknown);
    }
    final preview = switch (data['preview']) {
      final Map<String, Object?> map => map,
      _ => const <String, Object?>{},
    };
    String words(String key, int most) => switch (preview[key]) {
      final String text when text.length <= most => text,
      _ => '',
    };
    final pair = words('pair', 20);
    return Invitation(
      code: code,
      space: space,
      role: role,
      from: words('from', 40),
      to: words('for', 40),
      note: words('note', 140),
      zone: words('tz', 64).isEmpty ? null : words('tz', 64),
      pairCode: pair.isEmpty ? null : pair,
      routines: [
        if (preview['items'] case final List<Object?> items)
          for (final item in items.take(maxRoutines))
            if (item case final Map<String, Object?> map
                when map['id'] is String)
              if (routineFromCloud(
                    map['id']! as String,
                    map,
                    spaceId: space,
                    updatedAt: 0,
                  )
                  case final routine?)
                InvitedRoutine(
                  map['id']! as String,
                  routine.routine,
                  routine.versions,
                ),
      ],
    );
  }

  /// Joins, and starts the [chosen] routines from [today]. The others go away
  /// quietly.
  Future<void> join(
    Invitation invitation, {
    required Set<String> chosen,
    required Day today,
  }) async {
    final account = await _account();
    await _checkRoom();
    final pair = invitation.pairCode;
    final pairSpace = pair == null
        ? null
        : (await _alone(() => _cloud.read('invites/$pair')))?.data['spaceId'];
    try {
      await _alone(
        () => _cloud.write([
          ..._joining(
            account,
            invitation.code,
            invitation.space,
            invitation.role,
          ),
          if (pair != null && pairSpace is String)
            ..._joining(account, pair, pairSpace, PlanRole.helper),
        ]),
      );
    } on ShareException catch (error) {
      if (error.problem == ShareProblem.refused) {
        throw const ShareException(ShareProblem.used);
      }
      rethrow;
    }
    await _alone(() async {
      await _sync.open(account.uid, invitation.space);
      if (pairSpace is String) await _sync.open(account.uid, pairSpace);
    });
    if (invitation.role != PlanRole.doer) return;
    await _db.transaction(() async {
      final suggested =
          await (_db.select(_db.routines)..where(
                (r) =>
                    r.spaceId.equals(invitation.space) &
                    r.status.equals('proposed'),
              ))
              .get();
      for (final routine in suggested) {
        if (chosen.contains(routine.id)) {
          await _routines.accept(routine.id, today: today);
        } else {
          await _routines.decline(routine.id);
        }
      }
      // The other person sees the right clock.
      await enqueue(_db, 'spaces/${invitation.space}/about');
    });
  }

  List<CloudWrite> _joining(
    Account account,
    String code,
    String space,
    PlanRole role,
  ) => [
    PutDoc('invites/$code', {'usedBy': account.uid}, merge: true),
    PutDoc('spaces/$space', {
      'members': {account.uid: role.name},
      'memberIds': AddToList(account.uid),
      'names': {account.uid: account.name},
      if (role == PlanRole.doer) 'doerUid': account.uid,
      'via': code,
      'updatedAt': const ServerTime(),
    }, merge: true),
  ];
}
