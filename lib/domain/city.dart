import 'dart:math' as math;

import 'package:meta/meta.dart';

/// A place on the bundled list, for prayer times and the sky (P1, J5).
@immutable
class City {
  const City({
    required this.name,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.zone,
    this.urduName,
  });

  factory City.fromJson(Map<String, Object?> json) => City(
    name: json['name']! as String,
    urduName: json['urdu'] as String?,
    country: json['country']! as String,
    latitude: (json['lat']! as num).toDouble(),
    longitude: (json['lon']! as num).toDouble(),
    zone: json['zone']! as String,
  );

  final String name;
  final String? urduName;

  /// Two letters, such as `PK`.
  final String country;
  final double latitude;
  final double longitude;

  /// Such as `Asia/Karachi`.
  final String zone;

  String nameIn(String language) => language == 'ur' ? urduName ?? name : name;

  /// Roughly how far a place is, only to compare two cities.
  double distanceTo(double latitude, double longitude) {
    double rad(double degrees) => degrees * math.pi / 180;
    final (a, b) = (rad(this.latitude), rad(latitude));
    final h =
        math.pow(math.sin((b - a) / 2), 2) +
        math.cos(a) *
            math.cos(b) *
            math.pow(math.sin(rad(longitude - this.longitude) / 2), 2);
    return 2 * 6371 * math.asin(math.sqrt(math.min(1, h)));
  }

  Map<String, Object?> toJson() => {
    'name': name,
    if (urduName != null) 'urdu': urduName,
    'country': country,
    'lat': latitude,
    'lon': longitude,
    'zone': zone,
  };

  @override
  bool operator ==(Object other) =>
      other is City && '${other.toJson()}' == '${toJson()}';

  @override
  int get hashCode => '${toJson()}'.hashCode;
}
