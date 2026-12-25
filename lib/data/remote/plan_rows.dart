import 'dart:convert';

import 'package:daytwine/core/clock.dart';
import 'package:daytwine/data/card_codec.dart';
import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/inbox_store.dart';
import 'package:daytwine/data/people_store.dart';
import 'package:daytwine/data/remote/cloud.dart';
import 'package:daytwine/data/remote/outbox.dart';
import 'package:daytwine/domain/daily_card.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/kind_word.dart';
import 'package:drift/drift.dart';

String? _words(Object? value, int most) =>
    value is String && value.isNotEmpty && value.length <= most ? value : null;

int _seconds(DateTime at) => at.millisecondsSinceEpoch ~/ 1000;

/// A time the cloud keeps for a card that was taken back.
final takenBackAt = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

/// Saves what comes from plans that several people share. Their phones wrote
/// it, so nothing in it is trusted.
class PlanRows {
  PlanRows(this._db, {required this._clock})
    : _inbox = InboxStore(_db, clock: _clock);

  final AppDatabase _db;
  final Clock _clock;
  final InboxStore _inbox;

  int get _now => _seconds(_clock.nowUtc());

  Future<SpaceRow?> space(String id) =>
      (_db.select(_db.spaces)..where((s) => s.id.equals(id))).getSingleOrNull();

  /// The plans in the cloud that have not ended.
  Future<List<SpaceRow>> open() async => [
    for (final space in await (_db.select(
      _db.spaces,
    )..where((s) => s.type.isNotValue('personal') & s.endedAt.isNull())).get())
      if (!isOnlyHere(space)) space,
  ];

  /// A child that no other parent helps with never leaves this phone (S10).
  static bool isOnlyHere(SpaceRow space) =>
      space.type == 'managed' && space.ownerUid == null;

  /// Drops what waits for the cloud about children that are only here. When
  /// one is shared later, everything goes up at once.
  Future<void> forgetLocal() => _db.transaction(() async {
    for (final space in await _db.select(_db.spaces).get()) {
      if (!isOnlyHere(space)) continue;
      await (_db.delete(
        _db.outbox,
      )..where((o) => o.path.like('spaces/${space.id}/%'))).go();
    }
  });

  /// Saves the plan itself: who is in it, their names and kind words. False
  /// when it is not for this phone. With [isQuiet] nothing is told, because
  /// the person did it just now.
  Future<bool> applySpace(
    String uid,
    CloudDoc doc, {
    bool isQuiet = false,
  }) => _db.transaction(() async {
    final id = doc.path.split('/').last;
    final data = doc.data;
    final roles = data['members'];
    final names = data['names'];
    if (roles is! Map<String, Object?>) return false;
    final type = data['type'];
    final role = roles[uid];
    if (type != 'shared' && type != 'managed') return false;
    if (role is! String || !_roles.contains(role)) return false;
    // This phone is just leaving.
    if (await isWaiting(_db, 'spaces/$id/remove/$uid')) return false;
    final known = await space(id);
    final knowsBetter = await isWaiting(_db, 'spaces/$id/about');
    String nameOf(String uid) =>
        names is Map<String, Object?> ? _words(names[uid], 40) ?? '' : '';

    final doer = _words(data['doerUid'], 128);
    final title = _words(data['title'], 140) ?? '';
    final isMade = data['ownerUid'] == uid;
    if (role != 'doer') {
      final profile = ProfilesCompanion(
        id: Value(id),
        kind: Value(type == 'managed' ? 'child' : 'person'),
        displayName: Value(
          type == 'managed' || (isMade && title.isNotEmpty) || doer == null
              ? title
              : nameOf(doer),
        ),
        timeZone: Value(_words(data['tz'], 64) ?? ''),
        remoteUid: Value(doer),
        createdAt: Value(_now),
      );
      await _db
          .into(_db.profiles)
          .insert(
            profile,
            onConflict: DoUpdate(
              (_) => profile.copyWith(createdAt: const Value.absent()),
            ),
          );
    }
    final row = SpacesCompanion(
      id: Value(id),
      type: Value(type! as String),
      doerProfileId: Value(role == 'doer' ? null : id),
      ownerUid: Value(_words(data['ownerUid'], 128)),
      myRole: Value(role),
      title: Value(title),
      pairId: Value(_words(data['pair'], 64)),
      parentConfirms: knowsBetter
          ? const Value.absent()
          : Value(data['confirm'] == true ? 1 : 0),
      paused: knowsBetter
          ? const Value.absent()
          : Value(data['paused'] == true ? 1 : 0),
      endedAt: const Value(null),
    );
    await _db.into(_db.spaces).insert(row, onConflict: DoUpdate((_) => row));

    final before = {
      for (final member in await (_db.select(
        _db.spaceMembers,
      )..where((m) => m.spaceId.equals(id))).get())
        member.uid: member,
    };
    final cheers = data['cheer'];
    var hasNew = false;
    for (final MapEntry(key: other, value: theirs) in roles.entries) {
      if (theirs is! String || !_roles.contains(theirs)) continue;
      if (await isWaiting(_db, 'spaces/$id/remove/$other')) continue;
      final old = before.remove(other);
      final word = cheers is Map<String, Object?>
          ? _cheer(cheers[other])
          : null;
      final member = SpaceMembersCompanion(
        spaceId: Value(id),
        uid: Value(other),
        role: Value(theirs),
        name: Value(nameOf(other)),
        cheer: other == uid && await isWaiting(_db, 'spaces/$id/cheer')
            ? const Value.absent()
            : Value(word),
        since: old != null
            ? const Value.absent()
            // A phone that learns of a whole plan cannot know since when.
            : Value(known == null && !isQuiet ? null : _now),
      );
      await _db
          .into(_db.spaceMembers)
          .insert(member, onConflict: DoUpdate((_) => member));
      if (other == uid || isQuiet || known == null) continue;
      if (old == null) {
        hasNew = true;
        await _inbox.add(
          'joined/$id/$other',
          InboxKind.joined,
          spaceId: id,
          ref: other,
        );
      }
      // A kind word is for the one who does the routines.
      if (word != null && word != old?.cheer && role == 'doer') {
        await _inbox.renew(
          'cheer/$id/$other',
          InboxKind.cheer,
          spaceId: id,
          ref: other,
        );
      }
    }
    for (final gone in before.keys) {
      await (_db.delete(
        _db.spaceMembers,
      )..where((m) => m.spaceId.equals(id) & m.uid.equals(gone))).go();
    }
    // The invite did its work.
    if (hasNew || (role == 'helper' && doer != null)) {
      await (_db.delete(_db.invites)..where((i) => i.spaceId.equals(id))).go();
    }
    if (role != 'doer') await _pauses(id, data['pauses']);
    return true;
  });

  static const _roles = {'doer', 'helper', 'parent'};

  static String? _cheer(Object? cheer) => switch (cheer) {
    {'k': final String word, 'at': final DateTime at}
        when KindWord.tryParse(word) != null =>
      PeopleStore.wordJson(word, _seconds(at)),
    _ => null,
  };

  /// Only the dates come, never the reason.
  Future<void> _pauses(String space, Object? pauses) async {
    await (_db.delete(_db.pauses)..where((p) => p.spaceId.equals(space))).go();
    if (pauses is! Map<String, Object?>) return;
    for (final MapEntry(key: id, :value) in pauses.entries.take(500)) {
      if (value case {'f': final String from} when Day.tryParse(from) != null) {
        final to = _words(value['t'], 10);
        final routine = _words(value['r'], 64);
        if (to != null) {
          final last = Day.tryParse(to);
          if (last == null || last < Day.parse(from)) continue;
        }
        // The routine may come only after the plan.
        if (routine != null && !await _hasRoutine(routine)) continue;
        await _db
            .into(_db.pauses)
            .insertOnConflictUpdate(
              PausesCompanion.insert(
                id: id,
                spaceId: space,
                fromDay: from,
                toDay: Value(to),
                routineId: Value(routine),
              ),
            );
      }
    }
  }

  Future<bool> _hasRoutine(String id) async =>
      await (_db.select(
        _db.routines,
      )..where((r) => r.id.equals(id))).getSingleOrNull() !=
      null;

  /// What the doer's phone tells of a plan, besides the routines and days.
  /// A pause of [touched] that is gone goes away there too.
  Future<Map<String, Object?>> about(
    String space, {
    required String uid,
    required String name,
    Set<String> touched = const {},
  }) async {
    final row = (await this.space(space))!;
    final isDoer = row.myRole == 'doer';
    final pauses = isDoer
        ? await (_db.select(
            _db.pauses,
          )..where((p) => p.spaceId.equals(space))).get()
        : const <PauseRow>[];
    final faith = [
      for (final routine in await (_db.select(
        _db.routines,
      )..where((r) => r.spaceId.equals(space))).get())
        if (routine.prayer != null && routine.prayer != 'quran') routine.id,
    ];
    final gone = touched.difference({for (final p in pauses) p.id});
    return {
      'names': {uid: name},
      // A child is where the parent who made the profile is.
      if (isDoer || (row.myRole == 'parent' && row.ownerUid == uid)) ...{
        'tz': await PeopleStore.myZone(_db) ?? 'UTC',
      },
      if (row.myRole == 'parent') 'confirm': row.parentConfirms == 1,
      if (isDoer) ...{
        'paused': row.paused == 1,
        'pauses': {
          for (final id in gone) ...{
            id: const NoValue(),
            for (final routine in faith) '${id}_$routine': const NoValue(),
          },
          for (final pause in pauses)
            if (pause.onlyPrayers == 1)
              // A pause of prayers looks like any other one (P7).
              for (final routine in faith)
                '${pause.id}_$routine': {
                  'f': pause.fromDay,
                  't': pause.toDay,
                  'r': routine,
                }
            else
              pause.id: {
                'f': pause.fromDay,
                't': pause.toDay,
                'r': ?pause.routineId,
              },
        },
      },
    };
  }

  // ---- Daily updates ----

  /// Saves a card and the replies on it. [isNew] tells the person about it.
  Future<void> applyUpdate(
    String uid,
    String spaceId,
    CloudDoc doc, {
    required bool isNew,
  }) => _db.transaction(() async {
    final day = Day.tryParse(doc.path.split('/').last);
    final row = await space(spaceId);
    final sentAt = doc.data['sentAt'];
    if (day == null || row == null || sentAt is! DateTime) return;
    final isMine = row.myRole == 'doer';
    final waits = await isWaiting(_db, 'spaces/$spaceId/updates/$day');
    final known =
        await (_db.select(_db.dailyUpdates)
              ..where((u) => u.spaceId.equals(spaceId) & u.day.equals('$day')))
            .getSingleOrNull();
    if (sentAt.isAtSameMomentAs(takenBackAt)) {
      if (isMine) {
        if (known != null && !waits) {
          await (_db.update(
                _db.dailyUpdates,
              )..where((u) => u.spaceId.equals(spaceId) & u.day.equals('$day')))
              .write(const DailyUpdatesCompanion(state: Value('draft')));
        }
      } else {
        await (_db.delete(
          _db.dailyUpdates,
        )..where((u) => u.spaceId.equals(spaceId) & u.day.equals('$day'))).go();
        await _inbox.remove('update/$spaceId/$day');
      }
      return;
    }
    if (!isMine || !waits) {
      final card = DailyUpdatesCompanion(
        spaceId: Value(spaceId),
        day: Value('$day'),
        state: const Value('sent'),
        auto: Value(doc.data['auto'] == true ? 1 : 0),
        mood: Value(switch (doc.data['mood']) {
          final int mood when mood >= 1 && mood <= 5 => mood,
          _ => null,
        }),
        note: Value(_words(doc.data['note'], DailyCard.maxNote)),
        done: Value(_count(doc.data['done'])),
        total: Value(_count(doc.data['total'])),
        items: Value(
          jsonEncode(
            itemsToJson(
              DailyCard(
                done: 0,
                total: 0,
                items: itemsFromJson(doc.data['items']),
              ),
            ),
          ),
        ),
        sentAt: Value(_seconds(sentAt)),
        updatedAt: Value(_seconds(doc.updatedAt)),
      );
      await _db
          .into(_db.dailyUpdates)
          .insert(card, onConflict: DoUpdate((_) => card));
      if (!isMine && known == null && isNew) {
        await _inbox.add(
          'update/$spaceId/$day',
          InboxKind.update,
          spaceId: spaceId,
          ref: '$day',
          at: sentAt,
        );
      }
    }
    if (known == null && isMine && waits) return;
    await _replies(uid, spaceId, day, doc.data, tells: isMine && isNew);
  });

  static int _count(Object? value) =>
      value is int && value >= 0 && value <= 1000 ? value : 0;

  Future<void> _replies(
    String uid,
    String space,
    Day day,
    Map<String, Object?> data, {
    required bool tells,
  }) async {
    Map<String, Object?> of(String name) => switch (data[name]) {
      final Map<String, Object?> map => map,
      _ => const {},
    };
    final (replies, seen) = (of('replies'), of('seen'));
    final blocked = {
      for (final row in await _db.select(_db.blocked).get()) row.uid,
    };
    for (final other in {...replies.keys, ...seen.keys}.take(10)) {
      if (blocked.contains(other)) continue;
      // Its own answer still waits to be sent.
      if (other == uid && await isWaiting(_db, 'spaces/$space/updates/$day')) {
        continue;
      }
      final reply = replies[other];
      final (emoji, text, at) = switch (reply) {
        {'at': final DateTime at} => (
          _words(reply['e'], 16),
          _words(reply['t'], 140),
          at,
        ),
        _ => (null, null, null),
      };
      final before =
          await (_db.select(_db.updateReplies)..where(
                (r) =>
                    r.spaceId.equals(space) &
                    r.day.equals('$day') &
                    r.uid.equals(other),
              ))
              .getSingleOrNull();
      final row = UpdateRepliesCompanion(
        spaceId: Value(space),
        day: Value('$day'),
        uid: Value(other),
        emoji: Value(emoji),
        text$: Value(text),
        seenAt: Value(switch (seen[other]) {
          final DateTime at => _seconds(at),
          _ => at == null ? null : _seconds(at),
        }),
        repliedAt: Value(at == null ? null : _seconds(at)),
      );
      await _db
          .into(_db.updateReplies)
          .insert(row, onConflict: DoUpdate((_) => row));
      if (tells &&
          other != uid &&
          at != null &&
          before?.repliedAt != _seconds(at)) {
        await _inbox.renew(
          'reply/$space/$day/$other',
          InboxKind.reply,
          spaceId: space,
          ref: '$day',
        );
      }
    }
  }

  /// What goes up for one day: the card of the doer, or the answer of a
  /// reader. Null when there is nothing to send.
  Future<Map<String, Object?>?> updateToCloud(
    String uid,
    String spaceId,
    Day day,
  ) async {
    final space = await this.space(spaceId);
    final row =
        await (_db.select(_db.dailyUpdates)
              ..where((u) => u.spaceId.equals(spaceId) & u.day.equals('$day')))
            .getSingleOrNull();
    if (space == null || row == null) return null;
    if (space.myRole != 'doer') {
      final reply =
          await (_db.select(_db.updateReplies)..where(
                (r) =>
                    r.spaceId.equals(spaceId) &
                    r.day.equals('$day') &
                    r.uid.equals(uid),
              ))
              .getSingleOrNull();
      return reply == null
          ? null
          : {
              'seen': {uid: const ServerTime()},
              if (reply.repliedAt != null)
                'replies': {
                  uid: {
                    'e': reply.emoji ?? '',
                    't': reply.text$ ?? '',
                    'at': const ServerTime(),
                  },
                },
            };
    }
    final isBack = row.state == 'draft';
    if (isBack && row.sentAt == null) return null;
    return {
      // The first moment it really went out, also after a correction.
      'sentAt': isBack
          ? takenBackAt
          : row.sentAt == null
          ? const ServerTime()
          : DateTime.fromMillisecondsSinceEpoch(
              row.sentAt! * 1000,
              isUtc: true,
            ),
      'auto': row.auto == 1,
      'mood': row.mood ?? 0,
      'note': row.note ?? '',
      'done': row.done,
      'total': row.total,
      'items': jsonDecode(row.items),
    };
  }

  /// The card reached the cloud.
  Future<void> updateSent(String space, Day day) =>
      (_db.update(_db.dailyUpdates)..where(
            (u) =>
                u.spaceId.equals(space) &
                u.day.equals('$day') &
                u.state.equals('queued'),
          ))
          .write(
            DailyUpdatesCompanion.custom(
              state: const Constant('sent'),
              sentAt: CustomExpression('coalesce(sent_at, $_now)'),
            ),
          );
}
