import 'dart:convert';
import 'dart:io';

import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/pack.dart';
import 'package:daytwine/domain/reminder_plan.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Map<String, Object?> file(String language) =>
      jsonDecode(File('assets/packs/packs_$language.json').readAsStringSync())
          as Map<String, Object?>;
  final today = Day(2027, 1, 26);

  test('every routine can be saved as it is, and none reminds (R1, R13)', () {
    for (final language in ['en', 'ur']) {
      for (final pack in readPacks(file(language)).values) {
        expect(pack.routines, isNotEmpty);
        for (final routine in pack.routines) {
          final draft = routine.draft(today);
          expect(draft.isComplete, isTrue, reason: routine.key);
          expect(draft.reminder, isNull);
          expect(routine.detail, isNotEmpty);
          // Throws when the rules do not fit together.
          draft.versionFrom(today);
        }
      }
    }
  });

  test('both languages mean the same', () {
    Object? withoutWords(Object? value) => switch (value) {
      final Map<String, Object?> map => {
        for (final MapEntry(:key, :value) in map.entries)
          if (key != 'title' && key != 'detail') key: withoutWords(value),
      },
      final List<Object?> list => list.map(withoutWords).toList(),
      _ => value,
    };
    expect(withoutWords(file('ur')), withoutWords(file('en')));
  });

  test('exam weeks end by themselves', () {
    final exam = readPacks(file('en'))['exam']!;
    expect(exam.routines.first.draft(today).until, Day(2027, 2, 8));
  });

  test('water every two hours goes on until the evening', () {
    // 9 AM to 9 PM.
    expect((ReminderRule.lastRepeat - 9 * 60) ~/ 120 + 1, 7);
  });
}
