import 'package:daytwine/domain/local_time.dart';
import 'package:flutter_timezone/flutter_timezone.dart';

/// The time zone this phone is set to now.
class PhoneZone implements ZoneRules {
  const PhoneZone();

  /// Such as `Asia/Karachi`.
  Future<String> name() async =>
      (await FlutterTimezone.getLocalTimezone()).identifier;

  @override
  Duration offsetAt(DateTime utc) => utc.toLocal().timeZoneOffset;
}
