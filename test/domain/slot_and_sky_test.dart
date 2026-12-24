import 'package:daytwine/domain/sky.dart';
import 'package:daytwine/domain/slot_time.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every time of day can be saved and read back (R4)', () {
    final times = [
      const AnyTime(),
      for (final part in DayPart.values) PartOfDay(part),
      ExactTime(0),
      ExactTime(8 * 60 + 5),
      ExactTime(23 * 60 + 59),
    ];
    for (final time in times) {
      expect(SlotTime.decode(time.encode()), time);
    }
    expect(ExactTime(8 * 60 + 5).encode(), '08:05');
  });

  test('damaged times are refused', () {
    for (final text in ['', '24:00', '8:05', '08:60', 'lunch']) {
      expect(() => SlotTime.decode(text), throwsFormatException);
    }
    expect(() => ExactTime(24 * 60), throwsRangeError);
  });

  test('the sky follows the clock (J5)', () {
    SkyPhase at(int hour, [int minute = 0]) => Sky.at(hour * 60 + minute).phase;
    expect(at(0), SkyPhase.night);
    expect(at(4, 59), SkyPhase.night);
    expect(at(5), SkyPhase.dawn);
    expect(at(7), SkyPhase.day);
    expect(at(16, 59), SkyPhase.day);
    expect(at(17), SkyPhase.dusk);
    expect(at(19), SkyPhase.night);
  });

  test('sun and moon are highest in the middle, and only move forward', () {
    expect(Sky.at(12 * 60).along, closeTo(0.5, 0.001));
    expect(Sky.at(0).along, closeTo(0.5, 0.001));
    for (final (from, to) in [(5 * 60, 19 * 60), (19 * 60, 29 * 60)]) {
      var last = 0.0;
      for (var m = from; m < to; m++) {
        final along = Sky.at(m % (24 * 60)).along;
        expect(along, inExclusiveRange(last, 1));
        last = along;
      }
    }
  });
}
