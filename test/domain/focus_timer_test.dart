import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/focus_timer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime.utc(2027, 1, 26, 13);
  DateTime after(int minutes, [int seconds = 0]) =>
      start.add(Duration(minutes: minutes, seconds: seconds));
  final fresh = FocusTimer(day: Day(2027, 1, 26), goal: 30);

  test('counts from when it was started, and not while paused', () {
    final paused = fresh.start(start).pause(after(10));
    expect(paused.elapsed(after(60)), const Duration(minutes: 10));
    final again = paused.start(after(60));
    expect(again.elapsed(after(65)), const Duration(minutes: 15));
  });

  test('a second start does not begin again', () {
    final running = fresh.start(start);
    expect(running.start(after(5)).elapsed(after(10)).inMinutes, 10);
  });

  test('survives being saved while it runs', () {
    final running = fresh.start(start).pause(after(3)).start(after(4));
    final read = FocusTimer.fromJson(running.withGoal(45).toJson());
    expect(read.elapsed(after(9)), const Duration(minutes: 8));
    expect((read.day, read.goal), (Day(2027, 1, 26), 45));
  });

  test('a clock set back takes nothing away', () {
    final running = fresh.start(start).pause(after(10)).start(after(10));
    expect(running.elapsed(start), const Duration(minutes: 10));
  });

  test('a forgotten timer stops at 12 hours', () {
    expect(fresh.start(start).minutes(after(60 * 30)), 12 * 60);
  });

  test('rounds to whole minutes, so a slip saves nothing', () {
    final running = fresh.start(start);
    expect(running.minutes(after(0, 29)), 0);
    expect(running.minutes(after(29, 40)), 30);
  });
}
