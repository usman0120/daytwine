import 'dart:convert';

import 'package:daytwine/data/city_list.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Read only when a city is looked for.
final FutureProvider<CityList> cityListProvider =
    FutureProvider.autoDispose<CityList>((ref) async {
      final file = await rootBundle.load('assets/cities.tsv.gz');
      return CityList.read(Uint8List.sublistView(file));
    });

/// The name of each country in English and Urdu, by its two letters.
final countriesProvider = FutureProvider<Map<String, (String, String)>>((
  ref,
) async {
  final file = await rootBundle.loadString('assets/countries.tsv');
  return {
    for (final line in const LineSplitter().convert(file))
      if (line.split('\t') case [final code, final english, final urdu])
        code: (english, urdu),
  };
});
