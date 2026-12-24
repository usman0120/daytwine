import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/domain/slot_time.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final today = Day(2027, 1, 26);
  final empty = RoutineDraft(start: today);
  const morning = PartOfDay(DayPart.morning);
  const evening = PartOfDay(DayPart.evening);

  test('only the name is needed (R1)', () {
    expect(empty.isComplete, isFalse);
    expect(empty.copyWith(name: '  ').isComplete, isFalse);
    expect(empty.copyWith(name: 'Walk').isComplete, isTrue);
  });

  test('steps need at least one written step, and empty lines are dropped', () {
    final draft = empty.copyWith(name: 'Morning').withKind(TrackingKind.steps);
    expect(draft.isComplete, isFalse);
    final written = draft.copyWith(
      steps: const [(id: 'a', title: ' Wash '), (id: 'b', title: ' ')],
    );
    expect(written.isComplete, isTrue);
    expect(written.writtenSteps, const [(id: 'a', title: 'Wash')]);
    expect(written.versionFrom(today).steps, ['a']);
  });

  test('it cannot end before it starts or ask for nothing', () {
    final draft = empty.copyWith(name: 'Walk');
    expect(draft.copyWith(until: () => today.addDays(-1)).isComplete, isFalse);
    expect(draft.copyWith(until: () => today).isComplete, isTrue);
    expect(draft.copyWith(target: 0).isComplete, isFalse);
    expect(draft.copyWith(target: 100001).isComplete, isFalse);
  });

  test('a new type brings its own target and forgets the unit', () {
    final count = empty
        .withKind(TrackingKind.count)
        .copyWith(target: 2000, unit: () => 'ml');
    expect(count.withKind(TrackingKind.count), same(count));
    final timer = count.withKind(TrackingKind.timer);
    expect((timer.target, timer.unit), (30, null));
  });

  test('times are sorted, once each, and a clock time sets its own', () {
    final draft = empty.copyWith(slots: const [evening, morning, evening]);
    expect(draft.versionFrom(today).slots, const [morning, evening]);
    expect(draft.withKind(TrackingKind.clock).versionFrom(today).slots, [
      ExactTime(23 * 60),
    ]);
  });

  test('quick amounts fit the target until chosen (R10)', () {
    expect(empty.copyWith(target: 8).shownQuickAmounts, [1, 2, 3]);
    expect(empty.copyWith(target: 2000).shownQuickAmounts, [250, 500]);
    expect(empty.copyWith(quickAmounts: [5]).shownQuickAmounts, [5]);
  });

  test('logs follow their time after an edit', () {
    const any = AnyTime();
    expect(matchSlots(const [any], const [morning]), {0: 0});
    expect(matchSlots(const [morning, evening], const [evening]), {1: 0});
    expect(matchSlots(const [evening], const [morning, evening]), {0: 1});
    expect(matchSlots(const [morning, evening], const [any]), {0: 0});
  });
}
