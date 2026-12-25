import 'package:phone_widget/phone_widget.dart';

/// The widget on the home screen.
abstract interface class DayWidget {
  /// Whether the person put it there. Without it nothing needs drawing.
  Future<bool> isPlaced();

  /// Draws it again. [content] is what `DayWidget.kt` reads.
  /// After the tap number [turn] a later tap wins.
  Future<void> show(String content, {int? turn});

  /// Lets Android offer it. False when this home screen cannot.
  Future<bool> offer();
}

class AndroidDayWidget implements DayWidget {
  const AndroidDayWidget();

  @override
  Future<bool> isPlaced() => isWidgetPlaced();

  @override
  Future<void> show(String content, {int? turn}) =>
      showInWidget(content, turn: turn);

  @override
  Future<bool> offer() => offerWidget();
}
