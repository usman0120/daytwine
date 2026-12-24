import 'package:flutter/services.dart';

/// Files, links and facts of this phone that need Android itself.
abstract interface class Phone {
  /// Asks where to keep a file and writes it. False when the person went back.
  Future<bool> saveFile(String name, String type, Uint8List bytes);

  /// Asks for a file and reads it. Null when the person went back.
  Future<Uint8List?> openFile();

  /// Opens a web page, or the email app for a `mailto:` link.
  Future<bool> openLink(Uri link);

  /// Such as "Samsung SM-A065F, Android 16".
  Future<String> model();
}

class AndroidPhone implements Phone {
  const AndroidPhone();

  static const _phone = MethodChannel('daytwine/phone');

  @override
  Future<bool> saveFile(String name, String type, Uint8List bytes) async =>
      await _phone.invokeMethod<bool>('saveFile', {
        'name': name,
        'type': type,
        'bytes': bytes,
      }) ??
      false;

  @override
  Future<Uint8List?> openFile() => _phone.invokeMethod<Uint8List>('openFile');

  @override
  Future<bool> openLink(Uri link) async =>
      await _phone.invokeMethod<bool>('openLink', '$link') ?? false;

  @override
  Future<String> model() async =>
      await _phone.invokeMethod<String>('model') ?? '';
}
