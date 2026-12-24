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
    final clock = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$').firstMatch(text);
    if (clock == null) throw FormatException('Not a time of day', text);
    return ExactTime(int.parse(clock[1]!) * 60 + int.parse(clock[2]!));
  }

  String encode();

  /// Where it hangs on the day line, in minutes after midnight.
  int get order;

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
