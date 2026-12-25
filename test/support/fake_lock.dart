import 'package:daytwine/platform/phone_lock.dart';

/// A phone with a lock that opens when the test says so.
class FakeLock implements PhoneLock {
  bool has = true;
  bool opens = true;
  bool hides = false;
  int asked = 0;

  @override
  Future<bool> isSet() async => has;

  @override
  Future<bool> ask(String title) async {
    asked++;
    return opens;
  }

  @override
  Future<void> hideContent({required bool isOn}) async => hides = isOn;
}
