import 'dart:async';
import 'dart:convert';

import 'package:daytwine/core/clock.dart';
import 'package:daytwine/data/card_codec.dart';
import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/day_note_store.dart';
import 'package:daytwine/data/remote/account_store.dart';
import 'package:daytwine/data/remote/outbox.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/domain/daily_card.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/prayer.dart';
import 'package:drift/drift.dart';
import 'package:meta/meta.dart';

/// How and to whom the person sends updates (U4, U5). It stays on this phone,
/// because this phone sends them.
@immutable
class UpdateChoices {
  const UpdateChoices({
    this.isAuto = false,
    this.showFirst = false,
    this.at = 21 * 60,
    this.to = const {},
    this.card = const CardChoices(),
  });

  factory UpdateChoices.fromJson(Map<String, Object?> json) {
    bool read(String key, {required bool usual}) =>
        json[key] is bool ? json[key]! as bool : usual;
    const usual = CardChoices();
    return UpdateChoices(
      isAuto: read('auto', usual: false),
      showFirst: read('showFirst', usual: false),
      at: json.containsKey('at')
          ? switch (json['at']) {
              final int at when at >= 0 && at < 24 * 60 => at,
              null => null,
              _ => 21 * 60,
            }
          : 21 * 60,
      to: {
        if (json['to'] case final List<Object?> spaces)
          ...spaces.whereType<String>(),
      },
      card: CardChoices(
        finished: read('finished', usual: usual.finished),
        missed: read('missed', usual: usual.missed),
        reasons: read('reasons', usual: usual.reasons),
        mood: read('mood', usual: usual.mood),
        prayers: read('prayers', usual: usual.prayers),
      ),
    );
  }

  /// Off by default.
  final bool isAuto;

  /// A reminder comes first, and the update follows half an hour later.
  final bool showFirst;

  /// Minutes after midnight, or null for bedtime.
  final int? at;

  /// The plans whose people get it.
  final Set<String> to;
  final CardChoices card;

  static const lookFor = 30;

  /// When the phone sends it, with [bedtime] in minutes after midnight.
  int sendsAt(int bedtime) =>
      (remindsAt(bedtime) + (showFirst ? lookFor : 0)).clamp(0, 24 * 60 - 1);
  int remindsAt(int bedtime) => at ?? bedtime;

  Map<String, Object?> toJson() => {
    'auto': isAuto,
    'showFirst': showFirst,
    'at': at,
    'to': to.toList(),
    'finished': card.finished,
    'missed': card.missed,
    'reasons': card.reasons,
    'mood': card.mood,
    'prayers': card.prayers,
  };

  UpdateChoices copyWith({
    bool? isAuto,
    bool? showFirst,
    int? Function()? at,
    Set<String>? to,
    CardChoices? card,
  }) => UpdateChoices(
    isAuto: isAuto ?? this.isAuto,
    showFirst: showFirst ?? this.showFirst,
    at: at == null ? this.at : at(),
    to: to ?? this.to,
    card: card ?? this.card,
  );

  @override
  bool operator ==(Object other) =>
      other is UpdateChoices &&
      jsonEncode(other.toJson()) == jsonEncode(toJson());

  @override
  int get hashCode => jsonEncode(toJson()).hashCode;
}

/// The one answer of a reader (U6).
typedef Reply = ({
  String uid,
  String? emoji,
  String words,
  DateTime? seenAt,
  DateTime? repliedAt,
});

/// A card about one day in one plan.
@immutable
class DailyUpdate {
  const DailyUpdate({
    required this.space,
    required this.day,
    required this.card,
    required this.isMine,
    this.isAuto = false,
    this.sentAt,
    this.replies = const [],
  });

  final String space;
  final Day day;
  final DailyCard card;

  /// This person sent it.
  final bool isMine;
  final bool isAuto;

  /// Null while it waits for a connection.
  final DateTime? sentAt;
  final List<Reply> replies;

  /// It may be corrected for a day (U7).
  bool canCorrect(DateTime now) =>
      isMine &&
      (sentAt == null || now.difference(sentAt!) < const Duration(days: 1));

  Reply? replyOf(String? uid) => replies.where((r) => r.uid == uid).firstOrNull;
}

class UpdateStore {
  const UpdateStore(this._db, {required this._clock});

  static const _choicesKey = 'updates';

  final AppDatabase _db;
  final Clock _clock;

  int get _now => _clock.nowUtc().millisecondsSinceEpoch ~/ 1000;

  // ---- Choices ----

  Future<UpdateChoices> choices() async =>
      _decode(await readKey(_db, _choicesKey));

  Stream<UpdateChoices> watchChoices() =>
      (_db.select(_db.kv)..where((k) => k.key.equals(_choicesKey)))
          .watchSingleOrNull()
          .map((row) => _decode(row?.value));

  static UpdateChoices _decode(String? saved) => saved == null
      ? const UpdateChoices()
      : UpdateChoices.fromJson(jsonDecode(saved) as Map<String, Object?>);

  Future<void> change(UpdateChoices Function(UpdateChoices now) change) =>
      _db.transaction(() async {
        final next = change(await choices());
        await writeKey(_db, _choicesKey, jsonEncode(next.toJson()));
      });

  // ---- Making a card ----

  /// The card of [day] as it would be sent now.
  Future<DailyCard> build(
    Day day, {
    required Day today,
    required CardChoices choices,
    PrayerClock? prayers,
  }) => _db.transaction(() async {
    final note = await DayNoteStore(_db, clock: _clock).read(day);
    final routines = await readRoutineDays(
      _db,
      from: day,
      to: day,
      today: today,
      prayers: prayers,
    );
    final sources = <(int, CardSource)>[];
    for (final routine in routines) {
      final version = routine.judge.schedule.versionOn(day);
      if (version == null) continue;
      final prayerDay = prayers?.times?.on(day);
      for (final (slot, result) in routine.judge.resultOn(day).slots.indexed) {
        final isDone = result.status == DayStatus.done;
        sources.add((
          version.slots[slot].on(prayerDay),
          (
            title: routine.title,
            colour: routine.colour,
            isDone: isDone,
            fill: isDone
                ? 1
                : (result.amount / result.target).clamp(0, 1).toDouble(),
            isNeutral: result.status.isNeutral,
            isFaith: routine.isFaith,
            reason: note.reasons[(routine.id, slot)],
          ),
        ));
      }
    }
    // In the order of the day, like the day bar.
    final places = {for (final (i, source) in sources.indexed) source: i};
    sources.sort((a, b) {
      final byTime = a.$1.compareTo(b.$1);
      return byTime != 0 ? byTime : places[a]!.compareTo(places[b]!);
    });
    return DailyCard.of(
      [for (final (_, source) in sources) source],
      choices,
      mood: note.mood,
      note: note.note,
    );
  });

  /// Puts [card] in the outbox for each plan of [spaces]. A card that is there
  /// already is corrected.
  Future<void> send(
    Day day,
    DailyCard card, {
    required Iterable<String> spaces,
    bool isAuto = false,
  }) => _db.transaction(() async {
    for (final space in spaces) {
      final known =
          await (_db.select(_db.dailyUpdates)
                ..where((u) => u.spaceId.equals(space) & u.day.equals('$day')))
              .getSingleOrNull();
      final row = DailyUpdatesCompanion(
        spaceId: Value(space),
        day: Value('$day'),
        state: const Value('queued'),
        auto: Value(isAuto ? 1 : 0),
        mood: Value(card.mood),
        note: Value(card.note.isEmpty ? null : card.note),
        done: Value(card.done),
        total: Value(card.total),
        items: Value(encodeItems(card)),
        // After it was taken back it is sent as a new one.
        sentAt: known?.state == 'draft'
            ? const Value(null)
            : const Value.absent(),
        updatedAt: Value(_now),
      );
      await _db
          .into(_db.dailyUpdates)
          .insert(row, onConflict: DoUpdate((_) => row));
      await enqueue(_db, 'spaces/$space/updates/$day');
    }
  });

  /// It disappears from the other phones at their next sync (U7). The empty
  /// row stays, so the phone does not send it again by itself.
  Future<void> takeBack(String space, Day day) => _db.transaction(() async {
    await (_db.update(
      _db.dailyUpdates,
    )..where((u) => u.spaceId.equals(space) & u.day.equals('$day'))).write(
      DailyUpdatesCompanion(
        state: const Value('draft'),
        mood: const Value(null),
        note: const Value(null),
        done: const Value(0),
        total: const Value(0),
        items: const Value('[]'),
        updatedAt: Value(_now),
      ),
    );
    await (_db.delete(
      _db.updateReplies,
    )..where((r) => r.spaceId.equals(space) & r.day.equals('$day'))).go();
    await enqueue(_db, 'spaces/$space/updates/$day');
  });

  /// Sends the card by itself when its time has come (U4). It also catches up
  /// with yesterday, when the phone was off in the evening. Returns whether
  /// something was sent.
  Future<bool> sendIfDue({
    required Day today,
    required int minute,
    required int bedtime,
    PrayerClock? prayers,
  }) async {
    final choices = await this.choices();
    if (!choices.isAuto || choices.to.isEmpty) return false;
    final since = Day.tryParse(await readKey(_db, _sinceKey));
    if (since == null) return false;
    var sent = false;
    for (final day in [
      today.addDays(-1),
      if (minute >= choices.sendsAt(bedtime)) today,
    ]) {
      if (day < since) continue;
      final open = await _openSpaces(day, choices.to);
      if (open.isEmpty) continue;
      final card = await build(
        day,
        today: today,
        choices: choices.card,
        prayers: prayers,
      );
      if (card.isEmpty) continue;
      await send(day, card, spaces: open, isAuto: true);
      sent = true;
    }
    return sent;
  }

  static const _sinceKey = 'updates_since';

  /// Turns sending by itself on from [today], or off.
  Future<void> setAuto({required bool isOn, required Day today}) =>
      _db.transaction(() async {
        await change((now) => now.copyWith(isAuto: isOn));
        await writeKey(_db, _sinceKey, isOn ? '$today' : null);
      });

  /// The chosen plans that have someone in them and no card for [day] yet.
  Future<List<String>> _openSpaces(Day day, Set<String> chosen) async => [
    for (final row
        in await _db
            .customSelect(
              "SELECT id FROM spaces s WHERE my_role = 'doer' "
              "AND type = 'shared' AND ended_at IS NULL AND paused = 0 "
              'AND EXISTS (SELECT 1 FROM space_members m '
              "WHERE m.space_id = s.id AND m.role = 'helper') "
              'AND NOT EXISTS (SELECT 1 FROM daily_updates u '
              'WHERE u.space_id = s.id AND u.day = ?)',
              variables: [Variable.withString('$day')],
            )
            .get())
      if (chosen.contains(row.read<String>('id'))) row.read<String>('id'),
  ];

  // ---- Reading ----

  /// Cards of all plans, the newest day first. Taken-back ones are left out.
  Stream<List<DailyUpdate>> watch() => _db
      .customSelect(
        'SELECT u.*, s.my_role AS my_role FROM daily_updates u '
        'JOIN spaces s ON s.id = u.space_id '
        "WHERE u.state <> 'draft' AND s.ended_at IS NULL "
        'ORDER BY u.day DESC, u.space_id',
        readsFrom: {_db.dailyUpdates, _db.spaces, _db.updateReplies},
      )
      .watch()
      .asyncMap((rows) async {
        final replies = await _db.select(_db.updateReplies).get();
        return [
          for (final row in rows)
            _update(
              row.read<String>('my_role') == 'doer',
              await _db.dailyUpdates.mapFromRow(row),
              replies,
            ),
        ];
      });

  static DateTime? _time(int? seconds) => seconds == null
      ? null
      : DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true);

  static DailyUpdate _update(
    bool isMine,
    DailyUpdateRow row,
    List<UpdateReplyRow> replies,
  ) => DailyUpdate(
    space: row.spaceId,
    day: Day.parse(row.day),
    isMine: isMine,
    isAuto: row.auto == 1,
    sentAt: _time(row.sentAt),
    card: DailyCard(
      done: row.done,
      total: row.total,
      mood: row.mood,
      note: row.note ?? '',
      items: itemsFromJson(jsonDecode(row.items)),
    ),
    replies: [
      for (final reply in replies)
        if (reply.spaceId == row.spaceId && reply.day == row.day)
          (
            uid: reply.uid,
            emoji: reply.emoji,
            words: reply.text$ ?? '',
            seenAt: _time(reply.seenAt),
            repliedAt: _time(reply.repliedAt),
          ),
    ],
  );

  /// The one reply of this person. A second one takes the place of the first.
  Future<void> reply(
    String space,
    Day day, {
    required String emoji,
    required String words,
  }) async {
    final short = words.trim();
    if (short.length > 140) throw ArgumentError('The reply is too long');
    await _answer(
      space,
      day,
      UpdateRepliesCompanion(
        emoji: Value(emoji),
        text$: Value(short.isEmpty ? null : short),
        seenAt: Value(_now),
        repliedAt: Value(_now),
      ),
    );
  }

  /// The person looked at the card. Told once.
  Future<void> seen(String space, Day day) => _db.transaction(() async {
    final me = (await AccountStore(_db).read())?.uid;
    if (me == null) return;
    final known =
        await (_db.select(_db.updateReplies)..where(
              (r) =>
                  r.spaceId.equals(space) &
                  r.day.equals('$day') &
                  r.uid.equals(me),
            ))
            .getSingleOrNull();
    if (known?.seenAt != null) return;
    await _answer(space, day, UpdateRepliesCompanion(seenAt: Value(_now)));
  });

  Future<void> _answer(String space, Day day, UpdateRepliesCompanion change) =>
      _db.transaction(() async {
        final me = (await AccountStore(_db).read())?.uid;
        if (me == null) return;
        final known =
            await (_db.select(
                  _db.dailyUpdates,
                )..where((u) => u.spaceId.equals(space) & u.day.equals('$day')))
                .getSingleOrNull();
        // It was taken back meanwhile.
        if (known == null) return;
        final row = change.copyWith(
          spaceId: Value(space),
          day: Value('$day'),
          uid: Value(me),
        );
        await _db
            .into(_db.updateReplies)
            .insert(row, onConflict: DoUpdate((_) => row));
        await enqueue(_db, 'spaces/$space/updates/$day');
      });
}
