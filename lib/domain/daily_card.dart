import 'package:daytwine/domain/excuse.dart';
import 'package:meta/meta.dart';

/// One routine at one time, as it stands on a card.
@immutable
class CardItem {
  const CardItem({
    required this.colour,
    required this.fill,
    this.title,
    this.reason,
  });

  /// A name from the routine colours in `design/tokens.json`.
  final String colour;

  /// From 0 to 1. A finished one is 1.
  final double fill;

  /// Only what was not finished has a name, because only that is shown.
  final String? title;

  /// Only when the person chose to share it.
  final Reason? reason;

  bool get isDone => title == null;

  @override
  bool operator ==(Object other) =>
      other is CardItem &&
      other.colour == colour &&
      other.fill == fill &&
      other.title == title &&
      other.reason == reason;

  @override
  int get hashCode => Object.hash(colour, fill, title, reason);
}

/// What the person lets others see of a day (U5).
@immutable
class CardChoices {
  const CardChoices({
    this.finished = true,
    this.missed = true,
    this.reasons = true,
    this.mood = true,
    this.prayers = false,
  });

  final bool finished;
  final bool missed;
  final bool reasons;

  /// The mood and the note.
  final bool mood;

  /// Off until the person turns it on.
  final bool prayers;

  CardChoices copyWith({
    bool? finished,
    bool? missed,
    bool? reasons,
    bool? mood,
    bool? prayers,
  }) => CardChoices(
    finished: finished ?? this.finished,
    missed: missed ?? this.missed,
    reasons: reasons ?? this.reasons,
    mood: mood ?? this.mood,
    prayers: prayers ?? this.prayers,
  );
}

/// What a card is made from: one routine at one time of the day.
typedef CardSource = ({
  String title,
  String colour,
  double fill,
  bool isDone,

  /// Skipped, excused or paused. It counts neither way.
  bool isNeutral,

  /// A prayer, a fast or anything else of a person's faith.
  bool isFaith,
  Reason? reason,
});

/// One day as a finished picture (U2). It holds exactly what the reader sees
/// and nothing else.
@immutable
class DailyCard {
  const DailyCard({
    required this.done,
    required this.total,
    this.items = const [],
    this.mood,
    this.note = '',
  });

  /// Builds the card from the person's choices. What was left out is left out
  /// of the totals too, so nobody can work it out.
  factory DailyCard.of(
    Iterable<CardSource> day,
    CardChoices choices, {
    int? mood,
    String note = '',
  }) {
    final counted = [
      for (final source in day)
        if (!source.isNeutral && (choices.prayers || !source.isFaith)) source,
    ];
    final done = counted.where((s) => s.isDone).length;
    return DailyCard(
      done: choices.finished ? done : 0,
      // Without the missed ones only the number of finished ones is told.
      total: choices.finished && choices.missed ? counted.length : 0,
      items: [
        for (final source in counted)
          if (source.isDone ? choices.finished : choices.missed)
            source.isDone
                ? CardItem(colour: source.colour, fill: 1)
                : CardItem(
                    colour: source.colour,
                    fill: source.fill,
                    title: source.title,
                    reason:
                        choices.reasons &&
                            source.reason?.kind != ReasonKind.notRequired
                        ? source.reason
                        : null,
                  ),
      ].take(maxItems).toList(),
      mood: choices.mood ? mood : null,
      note: choices.mood ? note.trim() : '',
    );
  }

  static const maxItems = 40;
  static const maxNote = 140;

  final int done;

  /// Zero when the person did not share what was missed.
  final int total;
  final List<CardItem> items;

  /// From 1 to 5.
  final int? mood;
  final String note;

  bool get isEmpty => items.isEmpty && mood == null && note.isEmpty;

  /// The bar shows the day only when its finished part is on the card.
  bool get hasBar => items.any((i) => i.isDone) || total > 0;

  List<CardItem> get withReason => [
    for (final item in items)
      if (item.reason case final reason? when !reason.isEmpty) item,
  ];

  /// Not finished, and without a reason.
  List<CardItem> get stillOpen => [
    for (final item in items)
      if (!item.isDone && (item.reason?.isEmpty ?? true)) item,
  ];

  @override
  bool operator ==(Object other) =>
      other is DailyCard &&
      other.done == done &&
      other.total == total &&
      other.mood == mood &&
      other.note == note &&
      other.items.length == items.length &&
      Iterable<int>.generate(items.length)
          .every((i) => other.items[i] == items[i]);

  @override
  int get hashCode =>
      Object.hash(done, total, mood, note, Object.hashAll(items));
}
