import 'dart:convert';

import 'package:daytwine/core/clock.dart';
import 'package:daytwine/data/child_store.dart';
import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/data/people_store.dart';
import 'package:daytwine/data/remote/account_store.dart';
import 'package:daytwine/data/remote/accounts.dart';
import 'package:daytwine/data/remote/cloud.dart';
import 'package:daytwine/data/remote/sharing.dart';
import 'package:daytwine/data/remote/sync.dart';
import 'package:daytwine/data/routine_store.dart';
import 'package:daytwine/data/update_store.dart';
import 'package:drift/native.dart';

class TestClock implements Clock {
  DateTime now = DateTime.utc(2027, 1, 26, 13);

  @override
  DateTime nowUtc() => now;
}

/// One phone with its own database.
class TestPhone {
  TestPhone(Cloud cloud, this.clock)
    : db = AppDatabase(NativeDatabase.memory()) {
    sync = Sync(db, cloud: cloud, clock: clock);
    log = DayLog(db, clock: clock, zoneName: () async => 'Asia/Riyadh');
    routines = RoutineStore(db, clock: clock);
    people = PeopleStore(db, clock: clock);
    children = ChildStore(
      db,
      clock: clock,
      zoneName: () async => 'Asia/Riyadh',
    );
    updates = UpdateStore(db, clock: clock);
    sharing = Sharing(db, cloud: cloud, sync: sync, clock: clock);
  }

  final AppDatabase db;
  final TestClock clock;
  late final Sync sync;
  late final DayLog log;
  late final RoutineStore routines;
  late final PeopleStore people;
  late final ChildStore children;
  late final UpdateStore updates;
  late final Sharing sharing;

  Future<void> signIn([String uid = 'sara', String name = 'Sara']) =>
      takeAccount(db, (uid: uid, email: '', name: name, way: SignInWay.email));

  /// Everything that both phones should agree on.
  Future<String> content() async {
    Future<Object> rows(String sql) async => [
      for (final row in await db.customSelect(sql).get()) row.data,
    ];
    return const JsonEncoder.withIndent(' ').convert([
      await rows(
        'SELECT id, title, kind, unit, status, colour, prayer, pack '
        'FROM routines ORDER BY id',
      ),
      await rows(
        'SELECT * FROM routine_versions ORDER BY routine_id, from_day',
      ),
      await rows(
        'SELECT id, space_id, routine_id, day, slot, action, amount, detail, '
        'target_event, done_at, logged_at, zone, source FROM events ORDER BY id',
      ),
      await rows('SELECT * FROM goals ORDER BY id'),
      await rows('SELECT * FROM pauses ORDER BY id'),
      await rows('SELECT * FROM reminders ORDER BY routine_id, slot'),
      await rows('SELECT * FROM day_notes ORDER BY day'),
      await rows('SELECT * FROM makeup_opening ORDER BY prayer'),
    ]);
  }
}
