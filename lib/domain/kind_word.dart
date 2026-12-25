import 'package:meta/meta.dart';

/// The three ready phrases (S6).
enum KindPhrase { wellDone, thinkingOfYou, gentleReminder }

/// The six stamps, for a kind word and for a daily update.
const stamps = ['❤️', '👏', '🤲', '😊', '💪', '🌹'];

/// One kind word from one person. A new one takes the place of the last, so
/// it never becomes a chat.
@immutable
class KindWord {
  const KindWord(this.stamp, this.phrase);

  /// A place in [stamps].
  final int stamp;
  final KindPhrase phrase;

  /// Short, because the rules allow 16 characters.
  String encode() => '$stamp/${phrase.index}';

  static KindWord? tryParse(Object? text) {
    if (text is! String) return null;
    return switch (text.split('/').map(int.tryParse).toList()) {
      [final stamp?, final phrase?]
          when stamp >= 0 &&
              stamp < stamps.length &&
              phrase >= 0 &&
              phrase < KindPhrase.values.length =>
        KindWord(stamp, KindPhrase.values[phrase]),
      _ => null,
    };
  }

  @override
  bool operator ==(Object other) =>
      other is KindWord && other.stamp == stamp && other.phrase == phrase;

  @override
  int get hashCode => Object.hash(stamp, phrase);
}
