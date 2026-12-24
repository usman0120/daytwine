import 'dart:convert';
import 'dart:typed_data';

import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/local_time.dart';
import 'package:daytwine/domain/slot_time.dart';

/// The words of the table's first row and of its cells.
typedef CsvWords = ({
  List<String> heads,
  String Function(DayStatus status) status,
  String Function(String unit) unit,
  String later,
});

/// One line for every routine, day and time until today, for a spreadsheet
/// (H6).
Future<Uint8List> exportCsv(
  AppDatabase db, {
  required Day today,
  required ZoneRules zone,
  required CsvWords words,
}) async {
  final routines = await readRoutineDays(db, to: today, today: today);
  final lines = <(Day, String)>[];
  for (final routine in routines) {
    final schedule = routine.judge.schedule;
    for (
      var day = schedule.versions.first.from;
      day <= today;
      day = day.addDays(1)
    ) {
      final version = schedule.versionOn(day);
      if (version == null) continue;
      for (final result in routine.judge.resultOn(day).slots) {
        if (result.status == DayStatus.free) continue;
        final doneAt = result.doneAt;
        final minutes = doneAt == null ? null : minutesInto(day, doneAt, zone);
        lines.add((
          day,
          [
            '$day',
            routine.title,
            words.status(result.status),
            _number(result.amount),
            _number(version.target),
            if (routine.unit case final unit?) words.unit(unit) else '',
            if (minutes == null || minutes < 0)
              ''
            else
              ExactTime(minutes % (24 * 60)).encode(),
            if (result.addedLater) words.later else '',
          ].map(csvCell).join(','),
        ));
      }
    }
  }
  final order = {for (final (i, line) in lines.indexed) line: i};
  lines.sort((a, b) {
    final byDay = a.$1.compareTo(b.$1);
    return byDay != 0 ? byDay : order[a]!.compareTo(order[b]!);
  });
  final text = [
    words.heads.map(csvCell).join(','),
    for (final (_, line) in lines) line,
  ].join('\r\n');
  // Excel needs the mark at the front to read Urdu.
  return Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode('$text\r\n')]);
}

String _number(double value) =>
    value == value.roundToDouble() ? '${value.round()}' : '$value';

/// A cell that no spreadsheet reads as a formula.
String csvCell(String text) {
  final safe = text.startsWith(RegExp(r'[=+\-@\t\r]')) ? "'$text" : text;
  return safe.contains(RegExp('[",\r\n]'))
      ? '"${safe.replaceAll('"', '""')}"'
      : safe;
}
