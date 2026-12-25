import 'dart:convert';

import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/repeat_rule.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/domain/slot_time.dart';
import 'package:drift/drift.dart';

// How rows look in the cloud. What comes back may have been written by
// another person's phone, so nothing in it is trusted: a damaged part is left
// out and never stops the rest.

const _actions = {
  'done': 'd',
  'skip': 'n',
  'excuse': 'n',
  'void': 'v',
  'confirm': 'c',
};

/// One entry of a day document.
///
/// In a [shared] space a skip and an excuse look the same, and whether a
/// prayer was with others stays private.
Map<String, Object?> eventToCloud(
  EventRow event, {
  required String uid,
  required bool shared,
}) => {
  'r': event.routineId,
  's': event.slot,
  'a': _actions[event.action],
  'n': _number(event.amount),
  't': event.doneAt,
  'l': event.loggedAt,
  'o': event.source,
  'by': event.actorUid ?? uid,
  'z': event.zone,
  'x': ?event.targetEvent,
  if (event.detail case final detail?
      when !shared || detail != DayLog.congregation)
    'd': detail,
};

/// Whole numbers without a dot take less room.
num _number(double value) =>
    value == value.roundToDouble() ? value.round() : value;

EventsCompanion? eventFromCloud(
  String id,
  Object? entry, {
  required String spaceId,
  required Day day,
}) {
  if (entry
      case {
        'r': final String routine,
        's': final int slot,
        'a': final String action,
        'n': final num amount,
        't': final int doneAt,
        'l': final int loggedAt,
        'o': final String source,
      }
      when id.length <= 64 && slot >= -1 && slot < 100 && amount.isFinite) {
    final known = const {
      'd': 'done',
      'n': 'excuse',
      'v': 'void',
      'c': 'confirm',
    }[action];
    if (known == null || amount < 0 || amount > 1e9) return null;
    if (!const {'app', 'reminder', 'widget', 'later'}.contains(source)) {
      return null;
    }
    return EventsCompanion.insert(
      id: id,
      spaceId: spaceId,
      routineId: routine,
      day: '$day',
      slot: Value(slot),
      action: known,
      amount: Value(amount.toDouble()),
      detail: Value(_words(entry['d'], 140)),
      targetEvent: Value(_words(entry['x'], 64)),
      doneAt: doneAt,
      loggedAt: loggedAt,
      zone: _words(entry['z'], 64) ?? 'UTC',
      source: source,
      actorUid: Value(_words(entry['by'], 128)),
    );
  }
  return null;
}

String? _words(Object? value, int most) =>
    value is String && value.isNotEmpty && value.length <= most ? value : null;

typedef RoutineAndVersions = ({
  RoutinesCompanion routine,
  List<RoutineVersionsCompanion> versions,
});

Map<String, Object?> routineToCloud(
  RoutineRow row,
  List<RoutineVersionRow> versions, {
  required String uid,
}) => {
  'title': row.title,
  'icon': row.icon,
  'colour': row.colour,
  'kind': row.kind,
  'unit': ?row.unit,
  'prayer': ?row.prayer,
  'pack': ?row.pack,
  'zone': ?row.timeZone,
  'status': row.status,
  'order': row.sortOrder,
  'createdBy': row.createdBy ?? uid,
  'createdAt': row.createdAt,
  'changedBy': uid,
  'why': ?row.why,
  'since': ?row.sharedFrom,
  'versions': [
    for (final version in versions)
      {
        'f': version.fromDay,
        'u': ?version.untilDay,
        'p': version.repeat,
        'n': _number(version.target),
        's': jsonDecode(version.slots),
        if (version.steps case final steps?) 'e': jsonDecode(steps),
        if (version.quickAdd case final quick?) 'q': jsonDecode(quick),
      },
  ],
};

/// What stays in a plan when a routine moved to another one. Nothing of the
/// routine is told.
Map<String, Object?> movedRoutineToCloud(
  RoutineRow row, {
  required String uid,
}) => {
  'title': '-',
  'kind': row.kind,
  'status': 'archived',
  'versions': <Object?>[],
  'createdBy': row.createdBy ?? uid,
  'createdAt': row.createdAt,
  'changedBy': uid,
  'moved': true,
};

/// Null when it cannot be used, such as one from a newer version of the app.
///
/// For a helper with [clips] on, the days before it was shared are left out.
RoutineAndVersions? routineFromCloud(
  String id,
  Map<String, Object?> data, {
  required String spaceId,
  required int updatedAt,
  bool clips = false,
}) {
  if (data
      case {
        'title': final String title,
        'kind': final String kind,
        'status': final String status,
        'versions': final List<Object?> versions,
      }
      when title.isNotEmpty && title.length <= 140) {
    if (!TrackingKind.values.asNameMap().containsKey(kind)) return null;
    if (!const {'proposed', 'active', 'archived'}.contains(status)) return null;
    final rows = <String, RoutineVersionsCompanion>{};
    for (final version in versions) {
      final row = _version(id, version);
      if (row != null) rows[row.fromDay.value] = row;
    }
    if (rows.isEmpty) return null;
    final since = Day.tryParse(_words(data['since'], 10));
    final own = clips && since != null
        ? _from(since, rows.values)
        : rows.values.toList();
    if (own.isEmpty || !_isSound(kind, own)) return null;
    return (
      routine: RoutinesCompanion.insert(
        id: id,
        spaceId: spaceId,
        title: title,
        icon: _words(data['icon'], 40) ?? '',
        pack: Value(_words(data['pack'], 40)),
        prayer: Value(_words(data['prayer'], 10)),
        kind: kind,
        unit: Value(_words(data['unit'], 40)),
        status: status,
        sortOrder: Value(data['order'] is int ? data['order']! as int : 0),
        createdBy: Value(_words(data['createdBy'], 128)),
        createdAt: data['createdAt'] is int
            ? data['createdAt']! as int
            : updatedAt,
        updatedAt: updatedAt,
        colour: Value(_words(data['colour'], 20) ?? 'indigo'),
        timeZone: Value(_words(data['zone'], 64)),
        changedBy: Value(_words(data['changedBy'], 128)),
        why: Value(_words(data['why'], 140)),
        sharedFrom: Value(since?.toString()),
      ),
      versions: own,
    );
  }
  return null;
}

/// The versions that apply on [since] or later. Older days were not shared.
List<RoutineVersionsCompanion> _from(
  Day since,
  Iterable<RoutineVersionsCompanion> versions,
) {
  final sorted = versions.toList()
    ..sort((a, b) => a.fromDay.value.compareTo(b.fromDay.value));
  final first = sorted.lastIndexWhere(
    (v) => v.fromDay.value.compareTo('$since') <= 0,
  );
  return [
    for (final (i, version) in sorted.indexed)
      if (i > first)
        version
      else if (i == first &&
          (version.untilDay.value?.compareTo('$since') ?? 0) >= 0)
        version.copyWith(fromDay: Value('$since')),
  ];
}

/// Whether the app can work with it. A routine of steps without a step, for
/// example, would break every page that shows it.
bool _isSound(String kind, List<RoutineVersionsCompanion> versions) {
  try {
    RoutineSchedule(TrackingKind.values.byName(kind), [
      for (final v in versions)
        RoutineVersion(
          from: Day.parse(v.fromDay.value),
          until: Day.tryParse(v.untilDay.value),
          repeat: RepeatRule.decode(v.repeat.value),
          target: v.target.value,
          slots: [
            for (final slot in jsonDecode(v.slots.value) as List)
              SlotTime.decode(slot as String),
          ],
          steps: [
            if (v.steps.value case final steps?)
              for (final step in jsonDecode(steps) as List)
                (step as Map<String, Object?>)['id']! as String,
          ],
        ),
    ]);
    return true;
    // What another phone sent is not trusted: any damage means no.
    // ignore: avoid_catches_without_on_clauses
  } catch (_) {
    return false;
  }
}

RoutineVersionsCompanion? _version(String id, Object? version) {
  if (version
      case {
        'f': final String from,
        'p': final String repeat,
        'n': final num target,
        's': final List<Object?> slots,
      }
      when target.isFinite && target > 0 && target <= 1e9) {
    final until = version['u'];
    if (Day.tryParse(from) == null) return null;
    if (until != null && (until is! String || Day.tryParse(until) == null)) {
      return null;
    }
    if (slots.isEmpty || slots.length > 20) return null;
    try {
      RepeatRule.decode(repeat);
      for (final slot in slots) {
        SlotTime.decode(slot! as String);
      }
      final steps = version['e'];
      final quick = version['q'];
      return RoutineVersionsCompanion.insert(
        routineId: id,
        fromDay: from,
        repeat: repeat,
        target: Value(target.toDouble()),
        slots: jsonEncode(slots),
        steps: Value(steps == null ? null : jsonEncode(_steps(steps))),
        quickAdd: Value(
          quick == null
              ? null
              : jsonEncode([
                  for (final amount in (quick as List<Object?>).take(6))
                    (amount! as num).toDouble(),
                ]),
        ),
        untilDay: Value(until as String?),
      );
      // What is wrong in it does not matter, only that something is.
      // ignore: avoid_catches_without_on_clauses
    } catch (_) {
      return null;
    }
  }
  return null;
}

List<Map<String, String>> _steps(Object steps) => [
  for (final step in (steps as List<Object?>).take(40))
    {
      'id': (step! as Map<String, Object?>)['id']! as String,
      'title': _words((step as Map<String, Object?>)['title'], 140)!,
    },
];
