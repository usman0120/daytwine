import 'package:daytwine/domain/prayer.dart';
import 'package:meta/meta.dart';

/// When in the day a routine wants to be done (R4).
@immutable
sealed class SlotTime {
  const SlotTime();

  /// Reads the text made by [encode]. Throws a [FormatException] if damaged.
  factory SlotTime.decode(String text) {
    if (text == 'any') return const AnyTime();
    for (final part in DayPart.values) {
      if (part.name == text) return PartOfDay(part);
    }
    final tied = RegExp(r'^([a-z]+)([+-]\d{1,3})?$').firstMatch(text);
    if (tied != null) {
      if (Prayer.values.asNameMap()[tied[1]] case final prayer?) {
        return PrayerTied(prayer, int.parse(tied[2] ?? '0'));
      }
    }
    final clock = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$').firstMatch(text);
    if (clock == null) throw FormatException('Not a time of day', text);
    return ExactTime(int.parse(clock[1]!) * 60 + int.parse(clock[2]!));
  }

  String encode();

  /// Where it hangs on the day line, in minutes after midnight.
  int get order;

  /// The same on a day whose prayer times are known.
  int on(PrayerDay? prayers) => order;

  @override
  bool operator ==(Object other) =>
      other is SlotTime && other.encode() == encode();

  @override
  int get hashCode => encode().hashCode;
}

/// Sits early in the afternoon, so it stays in the middle of the line.
class AnyTime extends SlotTime {
  const AnyTime();

  @override
  String encode() => 'any';

  @override
  int get order => 14 * 60;
}

enum DayPart {
  morning(8),
  noon(12),
  afternoon(16),
  evening(19);

  DayPart(this.hour);

  /// The hour used only to put routines in order.
  final int hour;
}

class PartOfDay extends SlotTime {
  const PartOfDay(this.part);

  final DayPart part;

  @override
  String encode() => part.name;

  @override
  int get order => part.hour * 60;
}

class ExactTime extends SlotTime {
  ExactTime(this.minutes) {
    RangeError.checkValueInInterval(minutes, 0, 24 * 60 - 1, 'minutes');
  }

  final int minutes;

  @override
  String encode() =>
      '${'${minutes ~/ 60}'.padLeft(2, '0')}:'
      '${'${minutes % 60}'.padLeft(2, '0')}';

  @override
  int get order => minutes;
}

/// A time that moves with a prayer, such as 15 minutes after Maghrib (R4).
class PrayerTied extends SlotTime {
  const PrayerTied(this.prayer, [this.offset = 0]);

  final Prayer prayer;

  /// Minutes after the prayer begins, or before it when negative.
  final int offset;

  @override
  String encode() => switch (offset) {
    0 => prayer.name,
    > 0 => '${prayer.name}+$offset',
    _ => '${prayer.name}$offset',
  };

  @override
  int get order => prayer.usual + offset;

  @override
  int on(PrayerDay? prayers) =>
      prayers == null ? order : prayers.of(prayer) + offset;
}
