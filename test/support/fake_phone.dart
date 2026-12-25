import 'dart:typed_data';

import 'package:daytwine/platform/phone.dart';

/// A phone that only remembers what it was asked.
class FakePhone implements Phone {
  /// What the person does when asked where to keep a file.
  bool keeps = true;
  bool canOpenLinks = true;
  Uint8List? chosen;
  final saved = <String, Uint8List>{};
  final links = <Uri>[];

  @override
  Future<bool> saveFile(String name, String type, Uint8List bytes) async {
    if (keeps) saved[name] = bytes;
    return keeps;
  }

  @override
  Future<Uint8List?> openFile() async => chosen;

  @override
  Future<bool> openLink(Uri link) async {
    links.add(link);
    return canOpenLinks;
  }

  final shared = <Uint8List>[];

  @override
  Future<bool> sharePicture(Uint8List png) async {
    shared.add(png);
    return canOpenLinks;
  }

  final texts = <String>[];

  @override
  Future<bool> shareText(String text) async {
    texts.add(text);
    return canOpenLinks;
  }

  RoughPlace? place;

  @override
  Future<RoughPlace?> roughPlace() async => place;

  @override
  Future<String> model() async => 'Test phone, Android 16';
}
