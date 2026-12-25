import 'package:flutter/services.dart';

const _channel = MethodChannel('daytwine/widget');

/// Whether the person put the widget on their home screen.
Future<bool> isWidgetPlaced() async =>
    await _channel.invokeMethod<bool>('isPlaced') ?? false;

/// Keeps [content] and draws the widget again. After the tap number [turn] it
/// does so only when no other tap came since.
Future<void> showInWidget(String content, {int? turn}) =>
    _channel.invokeMethod<void>('show', {'content': content, 'turn': turn});

/// Asks Android to offer the widget. False when this phone cannot.
Future<bool> offerWidget() async =>
    await _channel.invokeMethod<bool>('offer') ?? false;
