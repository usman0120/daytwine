import 'package:meta/meta.dart';

/// The six ready reasons, and the one that only a prayer has (P3).
enum ReasonKind {
  busy,
  unwell,
  travelling,
  forgot,
  resting,
  other,
  notRequired,
}

/// Why something was not done (R6, U3). Private to the person.
@immutable
class Reason {
  Reason({this.kind, String words = ''}) : words = words.trim() {
    if (this.words.length > maxLength) {
      throw ArgumentError('The words are too long');
    }
  }

  factory Reason.fromJson(Map<String, Object?> json) => Reason(
    // A newer version of the app may know more reasons.
    kind: ReasonKind.values.asNameMap()[json['kind']],
    words: json['words'] as String? ?? '',
  );

  static const maxLength = 140;

  final ReasonKind? kind;

  /// What the person typed. Never translated.
  final String words;

  bool get isEmpty => kind == null && words.isEmpty;

  Map<String, Object?> toJson() => {
    if (kind case final kind?) 'kind': kind.name,
    if (words.isNotEmpty) 'words': words,
  };

  @override
  bool operator ==(Object other) =>
      other is Reason && other.kind == kind && other.words == words;

  @override
  int get hashCode => Object.hash(kind, words);
}
