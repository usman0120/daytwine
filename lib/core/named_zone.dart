import 'package:daytwine/domain/local_time.dart';
import 'package:timezone/data/latest_all.dart' as data;
import 'package:timezone/timezone.dart' as tz;

/// The clock of another place, such as `Asia/Karachi`.
class NamedZone implements ZoneRules {
  /// A name from a newer list gets the clock of UTC.
  factory NamedZone(String name) {
    try {
      return NamedZone.orThrow(name);
    } on tz.LocationNotFoundException {
      return NamedZone.orThrow('UTC');
    }
  }

  NamedZone.orThrow(String name) : _place = _find(name);

  static bool _ready = false;

  static tz.Location _find(String name) {
    if (!_ready) {
      data.initializeTimeZones();
      _ready = true;
    }
    return tz.getLocation(name);
  }

  final tz.Location _place;

  @override
  Duration offsetAt(DateTime utc) =>
      tz.TZDateTime.from(utc, _place).timeZoneOffset;
}
