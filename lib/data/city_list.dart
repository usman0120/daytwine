import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:daytwine/domain/city.dart';

/// The cities that come with the app, the largest first (P1).
class CityList {
  CityList._(this._rows);

  /// Reads `assets/cities.tsv.gz`, which `tool/build_cities.py` makes.
  factory CityList.read(Uint8List file) => CityList._([
    for (final line in const LineSplitter().convert(
      utf8.decode(gzip.decode(file)),
    ))
      line.split('\t'),
  ]);

  final List<List<String>> _rows;

  int get length => _rows.length;

  static City _city(List<String> row) => City(
    name: row[0],
    urduName: row[2].isEmpty ? null : row[2],
    country: row[3],
    latitude: double.parse(row[4]),
    longitude: double.parse(row[5]),
    zone: row[6],
  );

  /// The city a time zone is named after, such as Karachi for `Asia/Karachi`.
  City? ofZone(String zone) {
    final name = zone.split('/').last.replaceAll('_', ' ');
    for (final row in _rows) {
      if (row[6] == zone && (row[0] == name || row[1] == name)) {
        return _city(row);
      }
    }
    return null;
  }

  /// Cities that start with [text], and then those that only contain it.
  List<City> search(String text, {int limit = 8}) {
    final wanted = _plain(text);
    if (wanted.isEmpty) return const [];
    final (starts, contains) = (<City>[], <City>[]);
    for (final row in _rows) {
      final names = [row[0], row[1], row[2]].map(_plain);
      if (names.any((name) => name.startsWith(wanted))) {
        starts.add(_city(row));
        if (starts.length == limit) break;
      } else if (contains.length < limit &&
          names.any((name) => name.contains(' $wanted'))) {
        contains.add(_city(row));
      }
    }
    return [...starts, ...contains].take(limit).toList();
  }

  /// The nearest city, for a rough place from the phone.
  City nearest(double latitude, double longitude) => _city(
    _rows.reduce((a, b) {
      double far(List<String> row) =>
          _city(row).distanceTo(latitude, longitude);
      return far(b) < far(a) ? b : a;
    }),
  );

  /// Arabic keyboards write some Urdu letters differently.
  static String _plain(String text) => text
      .trim()
      .toLowerCase()
      .replaceAll('ي', 'ی')
      .replaceAll('ك', 'ک')
      .replaceAll(RegExp('[ھہ]'), 'ہ')
      .replaceAll(RegExp('[\u064b-\u0652\u200c]'), '');
}
