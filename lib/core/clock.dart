/// The only place the app reads the current time. Tests pass a fixed clock.
abstract interface class Clock {
  /// The current moment in UTC.
  DateTime nowUtc();
}

class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime nowUtc() => DateTime.now().toUtc();
}
