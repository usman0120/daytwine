import 'package:flutter/services.dart';

/// The lock of this phone: a fingerprint, a face, a pattern or a PIN. The app
/// never sees any of them, only whether it was the right one.
abstract interface class PhoneLock {
  /// Whether this phone has one.
  Future<bool> isSet();

  /// Asks for it, with [title] above. True when it was opened.
  Future<bool> ask(String title);

  /// Hides the app in the list of open apps, and from screenshots.
  Future<void> hideContent({required bool isOn});
}

class AndroidPhoneLock implements PhoneLock {
  const AndroidPhoneLock();

  static const _phone = MethodChannel('daytwine/phone');

  @override
  Future<bool> isSet() async =>
      await _phone.invokeMethod<bool>('hasLock') ?? false;

  @override
  Future<bool> ask(String title) async =>
      await _phone.invokeMethod<bool>('askLock', title) ?? false;

  @override
  Future<void> hideContent({required bool isOn}) =>
      _phone.invokeMethod<void>('hideContent', isOn);
}
