import 'dart:async';
import 'dart:convert';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/core/clock.dart';
import 'package:daytwine/core/named_zone.dart';
import 'package:daytwine/data/database/app_database.dart' hide Alarms;
import 'package:daytwine/data/day_note_store.dart';
import 'package:daytwine/data/inbox_store.dart';
import 'package:daytwine/data/people_store.dart';
import 'package:daytwine/data/prayer_store.dart';
import 'package:daytwine/data/reminder_store.dart';
import 'package:daytwine/data/remote/account_store.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/data/settings_store.dart';
import 'package:daytwine/data/timer_store.dart';
import 'package:daytwine/data/update_store.dart';
import 'package:daytwine/domain/app_settings.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/focus_timer.dart';
import 'package:daytwine/domain/local_time.dart';
import 'package:daytwine/domain/reminder_plan.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/features/today/row_text.dart';
import 'package:daytwine/features/today/today_view.dart';
import 'package:daytwine/platform/alarms.dart';
import 'package:material_ui/material_ui.dart'
    show GlobalMaterialLocalizations, Locale;

/// Where a tap on a reminder leads.
typedef ReminderTarget = ({String owner, Day day, int slot});

const finishOwner = 'finish';

/// The own daily update, before it goes by itself.
const updateOwner = 'update';

/// How someone's day went, with the ID of their plan (S5).
const summaryOwner = 'summary/';

/// A daily update that arrived, with the ID of the plan.
const newsOwner = 'news/';
const _group = 'group';
const _later = 'later/';
const _timer = 'timer/';

/// Keeps Android's alarms the same as what the person asked for.
///
/// It compares what should be set with what is set, and changes only the
/// difference. Running it twice changes nothing.
class ReminderSync {
  ReminderSync(
    this._db, {
    required this._alarms,
    required this._timers,
    required this._clock,
    required this._zone,
  }) : _store = ReminderStore(_db),
       _settings = SettingsStore(_db);

  static const laterBy = Duration(minutes: 15);

  /// Two reminders for one time of a day differ by this in their number.
  static const partSize = 1000;

  static const _textsKey = 'alarm_texts';
  static const _speechKey = 'alarm_speech';

  final AppDatabase _db;
  final Alarms _alarms;
  final TimerStore _timers;
  final Clock _clock;
  final ZoneRules _zone;
  final ReminderStore _store;
  final SettingsStore _settings;

  Future<void>? _running;
  bool _again = false;
  bool _fresh = false;

  /// Remembers the language and clock style for when the app is closed.
  Future<void> speak(String language, {required bool use24Hours}) =>
      _write(_speechKey, {'language': language, 'use24Hours': use24Hours});

  /// Calls while it runs are answered with one more run. With [fresh] every
  /// alarm is given to Android again, in case it forgot them.
  Future<void> run({bool fresh = false}) {
    _fresh = _fresh || fresh;
    if (_running case final running?) {
      _again = true;
      return running;
    }
    return _running = _loop().whenComplete(() => _running = null);
  }

  Future<void> _loop() async {
    do {
      _again = false;
      await _once();
    } while (_again);
  }

  Future<void> _once() async {
    final fresh = _fresh;
    _fresh = false;
    final now = _clock.nowUtc();
    final settings = await _settings.read();
    final today = dayAt(now, _zone, dayEndsAt: settings.dayEndsAt);
    final rules = await _store.rules();
    final set = await _store.alarms();
    final timers = await _timers.read();
    final people = await _ofPeople(settings, now: now, today: today, set: set);
    if (rules.isEmpty &&
        people.isEmpty &&
        set.isEmpty &&
        timers.isEmpty &&
        !settings.finishReminder) {
      return;
    }
    final prayers = await readPrayerClock(
      _db,
      now: now,
      today: today,
      zone: _zone,
    );
    final routines = {
      for (final routine in await readRoutineDays(
        _db,
        // This week too, so that "3 times a week" can be counted.
        from: today.addDays(-6),
        to: today.addDays(13),
        today: today,
        prayers: prayers,
      ))
        routine.id: routine,
    };
    final plan = planReminders(
      routines: [
        for (final MapEntry(key: id, value: own) in rules.entries)
          if (routines[id] case final routine? when !routine.isArchived)
            (id: id, judge: routine.judge, rules: own),
      ],
      now: now,
      today: today,
      zone: _zone,
      firstWeekday: settings.firstWeekday,
      quiet: settings.quietHours,
      dayEndsAt: settings.dayEndsAt,
      prayers: prayers.times,
      finishAt: settings.finishReminder ? settings.finishAt : null,
      finishedToday: (await DayNoteStore(_db, clock: _clock).read(today))
          .isClosed,
      grouped: settings.groupReminders,
    );
    final words = await _words(settings);
    final wanted = <ReminderTarget, (DateTime, AlarmContent)>{
      for (final MapEntry(:key, value: (at, content)) in people.entries)
        key: (at, content(words)),
      for (final reminder in plan)
        _targetOf(reminder): (reminder.at, words.of(reminder, routines)),
      for (final MapEntry(:key, value: timer) in timers.entries)
        if (_endOf(timer) case final end? when end.isAfter(now))
          if (routines[key.routineId] case final routine?)
            (owner: '$_timer${key.routineId}', day: timer.day, slot: key.slot):
                (end, words.ofTimer(routine, timer.goal)),
    };

    bool isOpen(String id, Day day, int slot) {
      final results = routines[id]?.judge.resultOn(day).slots;
      return results != null &&
          slot < results.length &&
          results[slot].status == DayStatus.open;
    }

    /// Whether a reminder that already came may stay on the screen.
    bool mayStay(SetAlarm alarm) => switch (alarm.owner) {
      finishOwner || updateOwner || _group => alarm.day == today,
      final owner when owner.startsWith(summaryOwner) => alarm.day == today,
      final owner when owner.startsWith(newsOwner) => people.containsKey((
        owner: owner,
        day: alarm.day,
        slot: alarm.slot,
      )),
      final owner when owner.startsWith(_timer) => timers.containsKey((
        routineId: owner.substring(_timer.length),
        slot: alarm.slot,
      )),
      final owner => isOpen(
        owner.startsWith(_later) ? owner.substring(_later.length) : owner,
        alarm.day,
        alarm.slot % partSize,
      ),
    };

    final style = words.style;
    final before = await _read(_textsKey);
    final texts = <String, Object?>{};
    for (final alarm in set) {
      final key = (owner: alarm.owner, day: alarm.day, slot: alarm.slot);
      final isPast = !alarm.at.isAfter(now);
      final waitsForLater = alarm.owner.startsWith(_later);
      final next = wanted[key];
      final stays = isPast || waitsForLater
          ? mayStay(alarm)
          : next != null &&
                next.$1 == alarm.at &&
                before['${alarm.id}'] == _print(next.$2, style);
      if (stays) {
        texts['${alarm.id}'] = before['${alarm.id}'];
        // The same reminder at a new time today is a new alarm. News is told
        // once.
        if (!isPast || alarm.owner.startsWith(newsOwner)) {
          wanted.remove(key);
          if (fresh && next != null && !isPast) {
            await _alarms.set(alarm.id, next.$1, next.$2, style);
          }
        }
      } else {
        await _alarms.cancel(alarm.id);
        await _store.removeAlarm(alarm.id);
      }
    }
    for (final MapEntry(:key, value: (at, content)) in wanted.entries) {
      final id = await _store.addAlarm(
        owner: key.owner,
        day: key.day,
        slot: key.slot,
        at: at,
      );
      await _alarms.set(id, at, content, style);
      texts['$id'] = _print(content, style);
    }
    if ('$texts' != '$before') await _write(_textsKey, texts);
  }

  /// What other people have to do with: the own update before it goes, the
  /// evening summaries, and updates that arrived.
  Future<
    Map<ReminderTarget, (DateTime, AlarmContent Function(ReminderWords words))>
  >
  _ofPeople(
    AppSettings settings, {
    required DateTime now,
    required Day today,
    required List<SetAlarm> set,
  }) async {
    final plans = await PeopleStore(_db, clock: _clock).read();
    if (plans.isEmpty) return const {};
    final wanted =
        <
          ReminderTarget,
          (DateTime, AlarmContent Function(ReminderWords words))
        >{};
    bool quiet(int minute) => isQuiet(settings.quietHours, minute);
    final updates = UpdateStore(_db, clock: _clock);
    final choices = await updates.choices();
    const days = 7;
    if (choices.isAuto && choices.showFirst && choices.to.isNotEmpty) {
      final minute = choices.remindsAt(settings.bedtime);
      for (var i = 0; i < days; i++) {
        final day = today.addDays(i);
        final at = momentOf(day, minute, _zone);
        if (!at.isAfter(now)) continue;
        final open = await updates.openSpaces(day, choices.to);
        if (open.isEmpty) continue;
        final target = (owner: updateOwner, day: day, slot: 0);
        wanted[target] = (
          at,
          (words) => words.ofUpdate(
            target,
            [
              for (final plan in plans)
                if (open.contains(plan.id)) ...plan.helpers.map((h) => h.name),
            ],
            choices.sendsAt(settings.bedtime),
            isSilent: quiet(minute),
          ),
        );
      }
    }
    for (final plan in plans) {
      if (plan.role == PlanRole.doer || plan.isWaiting) continue;
      final minute = plan.summaryAt;
      if (minute == null) continue;
      for (var i = 0; i < days; i++) {
        final day = today.addDays(i);
        final at = momentOf(day, minute, _zone);
        if (!at.isAfter(now)) continue;
        final said = i == 0 ? await _dayOf(plan, at, now) : null;
        final target = (owner: '$summaryOwner${plan.id}', day: day, slot: 0);
        wanted[target] = (
          at,
          (words) =>
              words.ofSummary(target, plan.name, said, isSilent: quiet(minute)),
        );
      }
    }
    final telling = {
      for (final plan in plans)
        if (plan.tellsUpdates) plan.id: plan.name,
    };
    if (telling.isEmpty) return wanted;
    final since = now.subtract(const Duration(days: 1));
    for (final entry in await InboxStore(_db, clock: _clock).unread()) {
      final name = telling[entry.spaceId];
      final day = Day.tryParse(entry.ref);
      if (entry.kind != InboxKind.update || name == null || day == null) {
        continue;
      }
      if (entry.at.isBefore(since)) continue;
      final target = (owner: '$newsOwner${entry.spaceId}', day: day, slot: 0);
      final told = set
          .where((a) => a.owner == target.owner && a.day == day)
          .firstOrNull;
      final minute = minutesInto(today, now, _zone);
      wanted[target] = (
        told?.at ?? now.add(const Duration(seconds: 1)),
        (words) => words.ofNews(target, name, isSilent: quiet(minute)),
      );
    }
    return wanted;
  }

  /// How far someone is on their day, as this phone knows it.
  Future<({int done, int total, DateTime? asOf})> _dayOf(
    Plan plan,
    DateTime at,
    DateTime now,
  ) async {
    final zone = plan.zone == null ? _zone : NamedZone(plan.zone!);
    final day = dayAt(at, zone);
    final count = countOf(
      rowsOn(
        day,
        await readRoutineDays(
          _db,
          space: plan.id,
          from: day,
          to: day,
          today: dayAt(now, zone),
        ),
      ),
    );
    final arrived = plan.syncedAt;
    return (
      done: count.done,
      total: count.total,
      // What arrived on an earlier day says nothing about this one.
      asOf: arrived != null && dayAt(arrived, zone) == day ? arrived : null,
    );
  }

  /// "Later" brings the same reminder back in a quarter of an hour.
  Future<void> remindLater(ReminderTarget target) async {
    final now = _clock.nowUtc();
    final settings = await _settings.read();
    final today = dayAt(now, _zone, dayEndsAt: settings.dayEndsAt);
    final routine = (await readRoutineDays(
      _db,
      only: target.owner,
      from: target.day,
      to: target.day,
      today: today,
      prayers: await readPrayerClock(_db, now: now, today: today, zone: _zone),
    )).firstOrNull;
    if (routine == null) return;
    final at = now.add(laterBy);
    final id = await _store.addAlarm(
      owner: '$_later${target.owner}',
      day: target.day,
      slot: target.slot,
      at: at,
    );
    final words = await _words(settings);
    final content = words.of(
      PlannedReminder(
        at: at,
        day: target.day,
        slots: [(routineId: routine.id, day: target.day, slot: target.slot)],
        isExact: true,
      ),
      {routine.id: routine},
    );
    await _alarms.set(id, at, content, words.style);
  }

  /// Something to look at in ten seconds, for the reminder check.
  Future<void> test() async {
    final words = await _words(await _settings.read());
    await _alarms.set(
      // Far above the numbers of the table.
      1 << 30,
      _clock.nowUtc().add(const Duration(seconds: 10)),
      AlarmContent(
        title: words.text.reminder,
        body: words.text.thisIsATestReminder,
        payload: '',
        isExact: words.isExactAllowed,
      ),
      words.style,
    );
  }

  /// When a running timer fills its dial.
  static DateTime? _endOf(FocusTimer timer) => switch (timer.runningSince) {
    final since? when timer.goal > 0 => since.add(
      Duration(minutes: timer.goal) - timer.before,
    ),
    _ => null,
  };

  static ReminderTarget _targetOf(PlannedReminder reminder) =>
      switch (reminder.slots) {
        [] => (owner: finishOwner, day: reminder.day, slot: 0),
        [final slot] => (
          owner: slot.routineId,
          day: slot.day,
          slot: slot.slot + reminder.part * partSize,
        ),
        _ => (
          owner: _group,
          day: reminder.day,
          slot: reminder.at.hour * 60 + reminder.at.minute,
        ),
      };

  /// A text that changes when anything about the alarm does. It is a number,
  /// so no names are kept twice.
  static String _print(AlarmContent content, AlarmStyle style) => _stableHash(
    '${content.title}|${content.body}|${content.payload}|'
    '${content.buttons}|${content.isExact}|${content.isSilent}|'
    '${content.hidesText}|$style',
  ).toRadixString(36);

  /// Not `hashCode`, which differs every time the app starts.
  static int _stableHash(String text) => utf8
      .encode(text)
      .fold(17, (hash, byte) => (hash * 31 + byte) & 0x3fffffffffff);

  Future<ReminderWords> _words(AppSettings settings) async {
    final speech = await readSpeech(_db, zone: _zone);
    return ReminderWords(
      speech.text,
      speech.rows,
      settings,
      isExactAllowed: await _alarms.areExact(),
    );
  }

  Future<Map<String, Object?>> _read(String key) => _readMap(_db, key);

  Future<void> _write(String key, Map<String, Object?> value) => _db
      .into(_db.kv)
      .insertOnConflictUpdate(
        KvCompanion.insert(key: key, value: jsonEncode(value)),
      );
}

Future<Map<String, Object?>> _readMap(AppDatabase db, String key) async =>
    switch (await readKey(db, key)) {
      null => const {},
      final saved => jsonDecode(saved) as Map<String, Object?>,
    };

/// The language and clock style of the app, also while it is closed.
Future<({AppText text, RowText rows, String language})> readSpeech(
  AppDatabase db, {
  required ZoneRules zone,
  int dayEndsAt = 0,
  DateTime? now,
}) async {
  final speech = await _readMap(db, ReminderSync._speechKey);
  final language = speech['language'] == 'ur' ? 'ur' : 'en';
  final locale = Locale(language);
  final text = lookupAppText(locale);
  return (
    text: text,
    rows: RowText(
      text,
      await GlobalMaterialLocalizations.delegate.load(locale),
      zone: zone,
      use24Hours: speech['use24Hours'] == true,
      dayEndsAt: dayEndsAt,
      now: now,
    ),
    language: language,
  );
}

/// Reads what was put in a reminder's payload.
ReminderTarget? targetOfPayload(String payload) {
  try {
    if (jsonDecode(payload) case {
      'owner': final String owner,
      'day': final String day,
      'slot': final int slot,
    }) {
      return (
        owner: owner,
        day: Day.parse(day),
        slot: slot % ReminderSync.partSize,
      );
    }
  } on FormatException {
    // It was not ours, or came from another version.
  }
  return null;
}

/// The words of a reminder, also when the app is closed.
class ReminderWords {
  const ReminderWords(
    this.text,
    this._rows,
    this._settings, {
    required this.isExactAllowed,
  });

  final AppText text;
  final RowText _rows;
  final AppSettings _settings;

  final bool isExactAllowed;

  AlarmStyle get style => (
    sound: _settings.sound,
    vibration: _settings.vibration,
    name: text.reminders,
    silentName: text.silentReminders,
  );

  AlarmContent of(PlannedReminder reminder, Map<String, RoutineDays> routines) {
    final payload = _payload(ReminderSync._targetOf(reminder));
    if (reminder.isFinish) {
      return AlarmContent(
        title: text.finishYourDay,
        body: text.howWasToday,
        payload: payload,
        isSilent: reminder.isSilent,
      );
    }
    final own = [for (final slot in reminder.slots) routines[slot.routineId]!];
    if (own.length > 1) {
      return AlarmContent(
        title: _hides ? text.reminder : text.remindersTogether(own.length),
        body: _hides
            ? text.youHaveAReminder
            : own.map((r) => r.title).join(text.listComma),
        payload: payload,
        isExact: reminder.isExact && isExactAllowed,
        isSilent: reminder.isSilent,
        hidesText: _hides,
      );
    }
    final slot = reminder.slots.single;
    final routine = own.single;
    final row = rowsOn(slot.day, [
      routine,
    ]).firstWhere((row) => row.key.slot == slot.slot);
    final rows = _rows.at(reminder.at);
    final name = rows.title(row);
    return AlarmContent(
      title: _hides
          ? text.reminder
          : rows.isPrayerTime(row)
          ? text.hasStarted(name)
          : name,
      body: _hides
          ? text.youHaveAReminder
          : row.kind == TrackingKind.count
          ? countText(text, row.result.amount, row.version.target, routine.unit)
          : rows.detail(row, isToday: true),
      payload: payload,
      isExact: reminder.isExact && isExactAllowed,
      isSilent: reminder.isSilent,
      hidesText: _hides,
      buttons: [
        switch (row.kind) {
          TrackingKind.tick ||
          TrackingKind.clock => (AlarmButton.done, text.done2),
          TrackingKind.count => (AlarmButton.done, _rows.quickLabel(row)),
          TrackingKind.timer ||
          TrackingKind.steps => (AlarmButton.start, text.start),
          // A rating needs an answer, which is given in the app.
          TrackingKind.rating => null,
        },
        (AlarmButton.later, text.later),
      ].nonNulls.toList(),
    );
  }

  AlarmContent _plain(
    ReminderTarget target,
    String title,
    String body, {
    required bool isSilent,
  }) => AlarmContent(
    title: _hides ? text.reminder : title,
    body: _hides ? text.youHaveAReminder : body,
    payload: _payload(target),
    isSilent: isSilent,
    hidesText: _hides,
  );

  /// "Your update goes to Ammi at 9:30 PM".
  AlarmContent ofUpdate(
    ReminderTarget target,
    List<String> names,
    int sendsAt, {
    required bool isSilent,
  }) => _plain(
    target,
    text.updateGoesAt(names.join(text.listComma), _rows.clock(sendsAt)),
    text.tapToCheckItFirst,
    isSilent: isSilent,
  );

  AlarmContent ofSummary(
    ReminderTarget target,
    String name,
    ({int done, int total, DateTime? asOf})? day, {
    required bool isSilent,
  }) => _plain(target, text.nameToday(name), switch (day) {
    // It is written again when that day comes.
    null => text.seeHowItWent,
    (done: _, total: 0, asOf: _) => text.nothingPlanned,
    (done: _, total: _, asOf: null) => text.nothingArrivedYet,
    (:final done, :final total, :final asOf?) => text.twoDetails(
      text.ofDone(done, total),
      text.summaryAsOf(_rows.clockAt(asOf)),
    ),
  }, isSilent: isSilent);

  AlarmContent ofNews(
    ReminderTarget target,
    String name, {
    required bool isSilent,
  }) => _plain(
    target,
    text.sentTheirDay(name),
    text.tapToReadAndReply,
    isSilent: isSilent,
  );

  AlarmContent ofTimer(RoutineDays routine, int minutes) => AlarmContent(
    title: _hides ? text.reminder : text.timeIsUp(routine.title),
    body: minutesText(text, minutes),
    payload: '',
    isExact: isExactAllowed,
    hidesText: _hides,
  );

  bool get _hides => _settings.hideReminderText;

  static String _payload(ReminderTarget target) => jsonEncode({
    'owner': target.owner,
    'day': '${target.day}',
    'slot': target.slot,
  });
}
