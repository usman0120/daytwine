import 'package:phone_widget/phone_widget.dart';

/// The widget on the home screen.
abstract interface class DayWidget {
  /// Whether the person put it there. Without it nothing needs drawing.
  Future<bool> isPlaced();

  /// Draws it again. [content] is what `DayWidget.kt` reads.
  Future<void> show(String content);

  /// Lets Android offer it. False when this home screen cannot.
  Future<bool> offer();
}

class AndroidDayWidget implements DayWidget {
  const AndroidDayWidget();

  @override
  Future<bool> isPlaced() => isWidgetPlaced();

  @override
  Future<void> show(String content) => showInWidget(content);

  @override
  Future<bool> offer() => offerWidget();
}
