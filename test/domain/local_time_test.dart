import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/local_time.dart';
import 'package:flutter_test/flutter_test.dart';

/// A zone whose offset changes once, at [change].
class _OneChange implements ZoneRules {
  _OneChange(this.change, {required this.before, required this.after});

  final DateTime change;
  final Duration before;
  final Duration after;

  @override
  Duration offsetAt(DateTime utc) => utc.isBefore(change) ? before : after;
}

const _hour = Duration(hours: 1);

void main() {
  // London: 01:00 becomes 02:00 on 28 March 2027.
  final spring = _OneChange(
    DateTime.utc(2027, 3, 28, 1),
    before: Duration.zero,
    after: _hour,
  );
  // London: 02:00 becomes 01:00 on 31 October 2027.
  final autumn = _OneChange(
    DateTime.utc(2027, 10, 31, 1),
    before: _hour,
    after: Duration.zero,
  );

  test('an ordinary time uses the offset of that day', () {
    expect(
      momentOf(Day(2027, 3, 27), 8 * 60, spring),
      DateTime.utc(2027, 3, 27, 8),
    );
    expect(
      momentOf(Day(2027, 3, 28), 8 * 60, spring),
      DateTime.utc(2027, 3, 28, 7),
    );
  });

  test('a time that does not exist moves to the next valid minute', () {
    // 01:30 is skipped, and 02:00 is the next minute on the clock.
    expect(
      momentOf(Day(2027, 3, 28), 90, spring),
      DateTime.utc(2027, 3, 28, 1),
    );
  });

  test('the minutes around a skipped hour stay as they are', () {
    expect(
      momentOf(Day(2027, 3, 28), 59, spring),
      DateTime.utc(2027, 3, 28, 0, 59),
    );
    expect(
      momentOf(Day(2027, 3, 28), 120, spring),
      DateTime.utc(2027, 3, 28, 1),
    );
  });

  test('a time that happens twice gives the first one only', () {
    expect(
      momentOf(Day(2027, 10, 31), 90, autumn),
      DateTime.utc(2027, 10, 31, 0, 30),
    );
  });

  test('works in zones far from UTC and with half hours', () {
    final india = _OneChange(
      DateTime.utc(1900),
      before: Duration.zero,
      after: const Duration(hours: 5, minutes: 30),
    );
    expect(
      momentOf(Day(2027, 1, 5), 60, india),
      DateTime.utc(2027, 1, 4, 19, 30),
    );
    final kiritimati = _OneChange(
      DateTime.utc(1900),
      before: Duration.zero,
      after: const Duration(hours: 14),
    );
    expect(
      momentOf(Day(2027, 1, 1), 0, kiritimati),
      DateTime.utc(2026, 12, 31, 10),
    );
  });

  test('a whole day skipped at the date line starts at the next day', () {
    // Samoa skipped 30 December 2011.
    final samoa = _OneChange(
      DateTime.utc(2011, 12, 30, 10),
      before: const Duration(hours: -10),
      after: const Duration(hours: 14),
    );
    expect(
      momentOf(Day(2011, 12, 30), 8 * 60, samoa),
      DateTime.utc(2011, 12, 30, 10),
    );
  });

  group('which day a moment belongs to', () {
    final karachi = _OneChange(
      DateTime.utc(1900),
      before: Duration.zero,
      after: const Duration(hours: 5),
    );
    // 00:30 on 6 January in Karachi.
    final halfPastMidnight = DateTime.utc(2027, 1, 5, 19, 30);

    test('a day ends at midnight unless the person chose later', () {
      expect(dayAt(halfPastMidnight, karachi), Day(2027, 1, 6));
      expect(
        dayAt(halfPastMidnight, karachi, dayEndsAt: 3 * 60),
        Day(2027, 1, 5),
      );
      expect(
        dayAt(DateTime.utc(2027, 1, 5, 22), karachi, dayEndsAt: 3 * 60),
        Day(2027, 1, 6),
      );
    });

    test('minutes keep counting after midnight on the same day', () {
      expect(
        minutesInto(Day(2027, 1, 5), halfPastMidnight, karachi),
        24 * 60 + 30,
      );
      expect(minutesInto(Day(2027, 1, 6), halfPastMidnight, karachi), 30);
    });
  });

  group('a picked time', () {
    final zone = _OneChange(
      DateTime.utc(2000),
      before: const Duration(hours: 5),
      after: const Duration(hours: 5),
    );
    final day = Day(2027, 1, 25);

    test('is on that day', () {
      expect(momentPicked(day, 30, zone), DateTime.utc(2027, 1, 24, 19, 30));
    });

    test('after midnight belongs to the night of a late bedtime', () {
      expect(
        momentPicked(day, 30, zone, clockTarget: 23 * 60),
        DateTime.utc(2027, 1, 25, 19, 30),
      );
      expect(
        momentPicked(day, 22 * 60, zone, clockTarget: 23 * 60),
        DateTime.utc(2027, 1, 25, 17),
      );
      expect(
        momentPicked(day, 30, zone, clockTarget: 6 * 60),
        DateTime.utc(2027, 1, 24, 19, 30),
      );
    });
  });
}
