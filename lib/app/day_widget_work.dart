import 'dart:convert';
import 'dart:math';

import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/reminders/reminder_sync.dart';
import 'package:daytwine/app/reminders/reminder_work.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/data/prayer_store.dart';
import 'package:daytwine/data/remote/account_store.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/local_time.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/features/today/row_text.dart';
import 'package:daytwine/features/today/today_providers.dart';
import 'package:daytwine/features/today/today_view.dart';
import 'package:flutter/widgets.dart' show Brightness;
import 'package:flutter_riverpod/flutter_riverpod.dart';

final dayWidgetWorkProvider = Provider<DayWidgetWork>(DayWidgetWork.new);

/// Fills the home screen widget, and does what a tap on it means. Both also
/// work while the app is closed.
class DayWidgetWork {
  const DayWidgetWork(this._ref);

  static const _rows = 7;

  final Ref _ref;

  /// A tap on a row. [turn] counts the taps, so an early answer does not hide
  /// what a later tap already shows.
  Future<void> tap(String key, {bool undo = false, int? turn}) async {
    if (targetOfPayload(key) case final target?) {
      final work = _ref.read(reminderWorkProvider);
      await (undo ? work.takeBack(target) : work.markDone(target));
    }
    await run(turn: turn);
  }

  Future<void> run({int? turn}) async {
    final widget = _ref.read(dayWidgetProvider);
    if (!await widget.isPlaced()) return;
    await widget.show(jsonEncode(await _content()), turn: turn);
  }

  Future<Map<String, Object?>> _content() async {
    final db = _ref.read(databaseProvider);
    final now = _ref.read(clockProvider).nowUtc();
    final zone = _ref.read(phoneZoneProvider);
    final settings = await _ref.read(settingsStoreProvider).read();
    final today = dayAt(now, zone, dayEndsAt: settings.dayEndsAt);
    final (:text, :rows, :language) = await readSpeech(
      db,
      zone: zone,
      dayEndsAt: settings.dayEndsAt,
      now: now,
    );
    final day = rowsOn(today, [
      for (final routine in await readRoutineDays(
        db,
        from: today,
        to: today,
        today: today,
        prayers: await readPrayerClock(db, now: now, today: today, zone: zone),
      ))
        if (!routine.isArchived) routine,
    ]);
    final count = countOf(day);
    final due = [
      for (final row in day)
        if (!row.result.status.isNeutral) row,
    ];
    final open = [
      for (final row in due)
        if (!row.isDone) row,
    ];
    // From the last done one on, so a tap can also be taken back.
    final next = due.indexWhere((row) => !row.isDone);
    final first = max(0, next < 0 ? due.length - 2 : next - 1);
    // The home screen must not show what the app lock hides.
    final isLocked = await readKey(db, AppLockNotifier.key) != null;
    final accent = Accent.values.asNameMap()[settings.accent] ?? Accent.petrol;
    return {
      'until': _nextChange(
        open,
        today,
        now,
        zone,
        settings.dayEndsAt,
      ).millisecondsSinceEpoch,
      'rtl': language == 'ur',
      'theme': settings.theme.name,
      'light': _colours(Palette.of(Brightness.light, accent)),
      'dark': _colours(Palette.of(Brightness.dark, accent)),
      'title': longDateText(text, today),
      'count': text.nOfTotal(count.done, count.total),
      'empty': isLocked
          ? text.daytwineIsLocked
          : count.total == 0
          ? text.nothingPlanned
          : open.isEmpty
          ? text.allDoneToday
          : '',
      'open': (next < 0 ? due.length : next) - first,
      'bar': [
        for (final row in due)
          {'colour': colourOf(row.routine).fill.toARGB32(), 'fill': row.fill},
      ],
      'rows': [
        for (final row
            in isLocked ? const <TodayRow>[] : due.skip(first).take(_rows))
          {
            'key': jsonEncode({
              'owner': row.routine.id,
              'day': '${row.key.day}',
              'slot': row.key.slot,
            }),
            'name': rows.title(row),
            'detail': rows.detail(row, isToday: true),
            'done': row.isDone,
            // What the next taps and taking one back will show.
            'after': _after(row, rows),
            'undo': rows.detail(
              row.withAmount(_amountBack(row)),
              isToday: true,
            ),
            'say': text.markAsDone(rows.title(row)),
            'sayUndo': text.markThisAsNotDone(rows.title(row)),
            'page': _pageOf(row),
            'fill': colourOf(row.routine).fill.toARGB32(),
            'onFill': colourOf(row.routine).onFill.toARGB32(),
            'ring': colourOf(row.routine).ring(Brightness.light).toARGB32(),
            'ringDark': colourOf(row.routine).ring(Brightness.dark).toARGB32(),
          },
      ],
    };
  }

  static List<Map<String, Object?>> _after(TodayRow row, RowText rows) {
    if (row.isDone) return const [];
    final (amount, target) = (row.result.amount, row.result.target);
    final quick = row.routine.quickAmount;
    final steps = row.kind == TrackingKind.count && quick > 0
        ? [for (var i = 1; i <= 10; i++) amount + i * quick]
        : [target];
    final last = steps.indexWhere((step) => step >= target);
    return [
      for (final step in last < 0 ? steps : steps.take(last + 1))
        {
          'detail': rows.detail(row.withAmount(step), isToday: true),
          'done': step >= target,
        },
    ];
  }

  static double _amountBack(TodayRow row) => row.kind == TrackingKind.count
      ? max(0, row.result.target - row.routine.quickAmount)
      : 0;

  static Map<String, int> _colours(Palette palette) => {
    'ground': palette.surface.toARGB32(),
    'text': palette.text.toARGB32(),
    'quiet': palette.quiet.toARGB32(),
    'empty': palette.empty.toARGB32(),
  };

  /// What cannot be done with one tap opens the app instead.
  static String? _pageOf(TodayRow row) {
    final query = 'id=${row.routine.id}&slot=${row.key.slot}';
    return switch (row.kind) {
      TrackingKind.timer => '/today/timer?$query',
      TrackingKind.steps => '/today/steps?$query',
      TrackingKind.rating => '/today',
      TrackingKind.tick || TrackingKind.count || TrackingKind.clock => null,
    };
  }

  /// The next prayer changes the small lines, and tomorrow changes all.
  static DateTime _nextChange(
    List<TodayRow> open,
    Day today,
    DateTime now,
    ZoneRules zone,
    int dayEndsAt,
  ) {
    final times = [
      for (final row in open)
        if (row.routine.prayer != null)
          momentOf(row.key.day, row.minutes, zone),
      momentOf(today.addDays(1), dayEndsAt, zone),
    ].where((at) => at.isAfter(now)).toList()..sort();
    return times.first;
  }
}
