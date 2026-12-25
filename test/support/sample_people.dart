import 'dart:convert';

import 'package:daytwine/data/card_codec.dart';
import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/people_store.dart';
import 'package:daytwine/data/remote/account_store.dart';
import 'package:daytwine/domain/daily_card.dart';
import 'package:daytwine/domain/excuse.dart';
import 'package:drift/drift.dart';

import 'sample_day.dart';

const me = Account(uid: 'me', way: SignInWay.email, name: 'Usman');

int _at(int day, int hour, [int minute = 0]) =>
    DateTime.utc(2027, 1, day, hour, minute).millisecondsSinceEpoch ~/ 1000;

/// The people of the prototype, beside [addSampleDay]. For tests only.
///
/// Baba and Sara are helped, Ammi and Sara care, and a plan for Bilal waits.
Future<void> addSamplePeople(
  AppDatabase db, {
  bool sent = false,
}) => db.transaction(() async {
  await (db.update(db.spaces)..where((s) => s.id.equals('someone'))).write(
    const SpacesCompanion(endedAt: Value(1)),
  );

  Future<void> plan(
    String id,
    String name,
    String role, {
    String? zone,
    String? uid,
    String? pair,
    int? synced,
    String owner = 'me',
  }) async {
    if (role == 'helper') {
      await db
          .into(db.profiles)
          .insert(
            ProfilesCompanion.insert(
              id: 'of-$id',
              kind: 'person',
              displayName: name,
              timeZone: zone ?? 'Asia/Riyadh',
              remoteUid: Value(uid),
              createdAt: 0,
            ),
          );
    }
    await db
        .into(db.spaces)
        .insert(
          SpacesCompanion.insert(
            id: id,
            type: 'shared',
            myRole: role,
            title: name,
            ownerUid: Value(owner),
            doerProfileId: Value(role == 'helper' ? 'of-$id' : null),
            pairId: Value(pair),
            syncedAt: Value(synced),
          ),
        );
    for (final (member, called, part) in [
      ('me', 'Usman', role),
      if (uid != null) (uid, name, role == 'helper' ? 'doer' : 'helper'),
    ]) {
      await db
          .into(db.spaceMembers)
          .insert(
            SpaceMembersCompanion.insert(
              spaceId: id,
              uid: member,
              role: part,
              name: called,
              since: Value(_at(3, 9)),
            ),
          );
    }
  }

  await plan(
    'baba',
    'Baba',
    'helper',
    zone: 'Asia/Karachi',
    uid: 'baba',
    synced: _at(26, 13, 8),
  );
  await plan(
    'sara',
    'Sara',
    'helper',
    zone: 'America/Toronto',
    uid: 'sara',
    pair: 'pair',
    synced: _at(26, 13, 20),
  );
  await plan('ammi', 'Ammi', 'doer', uid: 'ammi');
  await plan('forsara', 'Sara', 'doer', uid: 'sara', pair: 'pair');
  await plan('bilal', 'Bilal', 'helper');
  await db
      .into(db.invites)
      .insert(
        InvitesCompanion.insert(
          code: 'K7M4QX92TB',
          spaceId: 'bilal',
          role: 'doer',
          note: const Value('Try it with me?'),
          expiresAt: _at(26, 13, 20) + 6 * 24 * 60 * 60,
        ),
      );

  var order = 0;
  Future<void> routine(
    String space,
    String id,
    String title,
    String colour, {
    String kind = 'tick',
    String slot = 'any',
    double target = 1,
    String status = 'active',
    String? pack,
    String? by,
    String? why,
  }) async {
    await db
        .into(db.routines)
        .insert(
          RoutinesCompanion.insert(
            id: id,
            spaceId: space,
            title: title,
            icon: id,
            kind: kind,
            colour: Value(colour),
            status: status,
            pack: Value(pack),
            createdBy: Value(by),
            why: Value(why),
            sortOrder: Value(order++),
            createdAt: 0,
            updatedAt: 0,
          ),
        );
    await db
        .into(db.routineVersions)
        .insert(
          RoutineVersionsCompanion.insert(
            routineId: id,
            fromDay: '2027-01-15',
            repeat: 'daily',
            target: Value(target),
            slots: '["$slot"]',
          ),
        );
  }

  await routine('baba', 'b1', 'Breakfast', 'gold', slot: '08:00');
  await routine('baba', 'b2', 'Medicine', 'rose', slot: '08:30');
  await routine('baba', 'b3', 'Lunch', 'gold', slot: '13:30');
  await routine('baba', 'b4', 'Walk', 'leaf', slot: '17:00');
  await routine('baba', 'b5', 'Dinner', 'clay', slot: '20:00');
  const read = 'care/read';
  await routine('sara', 's1', 'Read', 'sky', pack: read);
  await routine('sara', 's2', 'Stretch', 'plum', slot: '21:00');
  await routine('forsara', 'm1', 'Read', 'sky', pack: read);
  await routine('bilal', 'w1', 'Walk', 'leaf', status: 'proposed');
  await routine('bilal', 'w2', 'Drink water', 'sky', status: 'proposed');
  await routine(
    'forsara',
    'new',
    'Stretch for 5 minutes',
    'plum',
    slot: '21:00',
    status: 'proposed',
    by: 'sara',
    why: 'It helped my back a lot!',
  );

  var next = 0;
  Future<void> done(String space, String id, int day, int hour, int minute) =>
      db
          .into(db.events)
          .insert(
            EventsCompanion.insert(
              id: 'people-${'${next++}'.padLeft(4, '0')}',
              spaceId: space,
              routineId: id,
              day: '2027-01-${'$day'.padLeft(2, '0')}',
              action: 'done',
              amount: const Value(1),
              doneAt: _at(day, hour, minute),
              loggedAt: 0,
              zone: 'Asia/Karachi',
              source: 'app',
            ),
          );
  for (var day = 15; day <= 26; day++) {
    await done('baba', 'b1', day, 3, 10);
    await done('baba', 'b2', day, 3, 40);
    await done('baba', 'b3', day, 8, 45);
    if (day % 3 != 0) await done('baba', 'b4', day, 12, 20);
    if (day < 26) await done('baba', 'b5', day, 15, 5);
    if (day < 26 && day % 4 != 0) await done('sara', 's1', day, 20, 0);
    if (day < 26) await done('forsara', 'm1', day, 18, 0);
  }
  await done('sara', 's1', 26, 12, 30);

  Future<void> update(String space, int day, int at, DailyCard card) => db
      .into(db.dailyUpdates)
      .insert(
        DailyUpdatesCompanion.insert(
          spaceId: space,
          day: '2027-01-$day',
          state: 'sent',
          done: card.done,
          total: card.total,
          items: encodeItems(card),
          mood: Value(card.mood),
          note: Value(card.note),
          sentAt: Value(at),
          updatedAt: at,
        ),
      );
  Future<void> reply(
    String space,
    int day,
    String uid,
    String emoji,
    String words,
  ) => db
      .into(db.updateReplies)
      .insert(
        UpdateRepliesCompanion.insert(
          spaceId: space,
          day: '2027-01-$day',
          uid: uid,
          emoji: Value(emoji),
          text$: Value(words),
          seenAt: Value(_at(26, 13)),
          repliedAt: Value(_at(26, 13)),
        ),
      );

  await update(
    'baba',
    25,
    _at(25, 13, 30),
    DailyCard(
      done: 4,
      total: 5,
      mood: 4,
      note: 'Knee feels better today.',
      items: [
        const CardItem(colour: 'gold', fill: 1),
        const CardItem(colour: 'rose', fill: 1),
        const CardItem(colour: 'gold', fill: 1),
        const CardItem(colour: 'clay', fill: 1),
        CardItem(
          colour: 'leaf',
          title: 'Walk',
          fill: 0,
          reason: Reason(words: 'It was raining'),
        ),
      ],
    ),
  );
  await update(
    'sara',
    24,
    _at(25, 2, 30),
    DailyCard(
      done: 6,
      total: 6,
      mood: 5,
      note: 'Exam went well!',
      items: [
        for (final colour in ['sky', 'plum', 'leaf', 'gold', 'rose', 'sky'])
          CardItem(colour: colour, fill: 1),
      ],
    ),
  );
  await reply('sara', 24, 'me', '👏', 'So proud of you!');
  if (sent) {
    await update(
      'ammi',
      26,
      _at(26, 13, 4),
      DailyCard(
        done: 3,
        total: 5,
        mood: 4,
        note: 'A good day. I slept better too.',
        items: [
          const CardItem(colour: 'sky', fill: 1),
          const CardItem(colour: 'leaf', fill: 1),
          const CardItem(colour: 'clay', fill: 1),
          CardItem(
            colour: 'plum',
            title: 'Study',
            fill: 0,
            reason: Reason(words: 'Guests came over'),
          ),
          const CardItem(colour: 'gold', title: 'Call Baba', fill: 0),
        ],
      ),
    );
    await reply('ammi', 26, 'ammi', '🌹', 'Rest well, beta.');
  }

  Future<void> news(
    String id,
    String kind,
    String space,
    String ref,
    int at, {
    bool seen = false,
  }) => db
      .into(db.inbox)
      .insert(
        InboxCompanion.insert(
          id: id,
          kind: kind,
          spaceId: Value(space),
          ref: Value(ref),
          at: at,
          readAt: Value(seen ? at : null),
        ),
      );
  await news(
    'update/baba/2027-01-25',
    'update',
    'baba',
    '2027-01-25',
    _at(26, 13, 18),
  );
  if (sent) {
    await news(
      'reply/ammi/2027-01-26/ammi',
      'reply',
      'ammi',
      '2027-01-26',
      _at(26, 12, 20),
    );
  }
  await news('suggestion/new', 'suggestion', 'forsara', 'new', _at(26, 10, 20));
  await news(
    'cheer/baba/baba',
    'cheer',
    'baba',
    'baba',
    _at(25, 9),
    seen: true,
  );
  await (db.update(
    db.spaceMembers,
  )..where((m) => m.spaceId.equals('baba') & m.uid.equals('baba'))).write(
    SpaceMembersCompanion(
      cheer: Value(PeopleStore.wordJson('5/1', _at(25, 9))),
    ),
  );
  await db
      .into(db.kv)
      .insertOnConflictUpdate(
        KvCompanion.insert(
          key: 'updates',
          value: jsonEncode({
            'to': ['ammi'],
          }),
        ),
      );
});
