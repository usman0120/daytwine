import 'dart:convert';

import 'package:daytwine/platform/day_widget.dart';

/// A home screen that remembers what the widget shows.
class FakeWidget implements DayWidget {
  bool placed = false;
  bool canOffer = true;
  int offers = 0;

  /// The number of the last tap.
  int lastTurn = 0;
  Map<String, Object?> shown = const {};

  List<Map<String, Object?>> get rows =>
      (shown['rows']! as List).cast<Map<String, Object?>>();

  @override
  Future<bool> isPlaced() async => placed;

  @override
  Future<void> show(String content, {int? turn}) async {
    if (turn != null && turn < lastTurn) return;
    shown = jsonDecode(content) as Map<String, Object?>;
  }

  @override
  Future<bool> offer() async {
    offers++;
    return canOffer;
  }
}
