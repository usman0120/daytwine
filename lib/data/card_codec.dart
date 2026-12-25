import 'dart:convert';

import 'package:daytwine/domain/daily_card.dart';
import 'package:daytwine/domain/excuse.dart';

// How the parts of a card are kept on the phone and sent. A card from another
// person's phone is not trusted: what is damaged is left out.

List<Map<String, Object?>> itemsToJson(DailyCard card) => [
  for (final item in card.items)
    {
      'c': item.colour,
      if (item.isDone) 'd': true else ...{'f': item.fill, 'n': item.title},
      if (item.reason?.kind case final kind?) 'k': kind.name,
      if (item.reason?.words case final words? when words.isNotEmpty)
        'w': words,
    },
];

String? _short(Object? value, int most) =>
    value is String && value.length <= most ? value : null;

List<CardItem> itemsFromJson(Object? list) => [
  if (list is List<Object?>)
    for (final item in list.take(DailyCard.maxItems))
      if (item case {'c': final String colour})
        if (item['d'] == true)
          CardItem(colour: colour, fill: 1)
        else if (_short(item['n'], 140) case final title? when title.isNotEmpty)
          CardItem(
            colour: colour,
            title: title,
            fill: switch (item['f']) {
              final num fill when fill.isFinite => fill.clamp(0, 1).toDouble(),
              _ => 0,
            },
            reason: switch (Reason(
              kind: ReasonKind.values.asNameMap()[item['k']],
              words: _short(item['w'], Reason.maxLength) ?? '',
            )) {
              final reason when reason.isEmpty => null,
              final reason => reason,
            },
          ),
];

String encodeItems(DailyCard card) => jsonEncode(itemsToJson(card));
