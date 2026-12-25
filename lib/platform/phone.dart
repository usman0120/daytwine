import 'package:flutter/services.dart';

typedef RoughPlace = ({double latitude, double longitude});

/// Files, links and facts of this phone that need Android itself.
abstract interface class Phone {
  /// Asks where to keep a file and writes it. False when the person went back.
  Future<bool> saveFile(String name, String type, Uint8List bytes);

  /// Asks for a file and reads it. Null when the person went back.
  Future<Uint8List?> openFile();

  /// Opens a web page, or the email app for a `mailto:` link.
  Future<bool> openLink(Uri link);

  /// Opens the share menu with a picture. False when nothing can take it.
  Future<bool> sharePicture(Uint8List png);

  /// Opens the share menu with some words, such as an invite.
  Future<bool> shareText(String text);

  /// Where the phone roughly is, asked for once and never kept. Null when
  /// the person refused or the phone does not know.
  Future<RoughPlace?> roughPlace();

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
  Future<bool> sharePicture(Uint8List png) async =>
      await _phone.invokeMethod<bool>('sharePicture', png) ?? false;

  @override
  Future<bool> shareText(String text) async =>
      await _phone.invokeMethod<bool>('shareText', text) ?? false;

  @override
  Future<RoughPlace?> roughPlace() async =>
      switch (await _phone.invokeListMethod<double>('roughPlace')) {
        [final latitude, final longitude] => (
          latitude: latitude,
          longitude: longitude,
        ),
        _ => null,
      };

  @override
  Future<String> model() async =>
      await _phone.invokeMethod<String>('model') ?? '';
}
