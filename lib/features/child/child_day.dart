import 'package:daytwine/app/providers.dart';
import 'package:daytwine/data/child_store.dart';
import 'package:daytwine/data/people_store.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/features/people/people_providers.dart';
import 'package:daytwine/features/today/today_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How long a parent can still confirm.
const _daysToConfirm = 14;

/// What was marked in the last two weeks.
// The type of a family is long and says nothing new.
// ignore: specify_nonobvious_property_types
final childMarksProvider = StreamProvider.autoDispose
    .family<List<ChildMark>, String>((ref, space) {
      final today = ref.watch(theirClockProvider(space).select((c) => c.today));
      return ref
          .watch(childStoreProvider)
          .watchMarks(space, from: today.addDays(-_daysToConfirm));
    });

/// One thing to do in child mode: a step, or a whole routine without steps.
typedef ChildStep = ({TodayRow row, String? id, String title, bool isDone});

/// A child's day: what is planned, and what the child or a parent marked.
class ChildDay {
  const ChildDay(this.plan, this.routines, this.steps, this.waiting);

  final Plan plan;
  final List<RoutineDays> routines;

  /// In the order of the day. What waits for a parent counts as done here.
  final List<ChildStep> steps;

  /// How many marks wait for a parent, also from the days before.
  final int waiting;

  int get done => steps.where((step) => step.isDone).length;

  static const int _early = 2 * 60;
  static const int _late = 5 * 60;

  /// The steps to show at [minute]: the first list of this part of the day
  /// that is not finished. When every list is, the last one, all done.
  ///
  /// A morning that was missed does not come back in the evening.
  List<ChildStep> at(int minute) {
    final lists = <TodayRow, List<ChildStep>>{};
    for (final step in steps) {
      if (step.row.minutes <= minute + _early &&
          step.row.minutes >= minute - _late) {
        (lists[step.row] ??= []).add(step);
      }
    }
    for (final list in lists.values) {
      if (list.any((step) => !step.isDone)) return list;
    }
    return lists.values.lastOrNull ?? const [];
  }
}

// The type of a family is long and says nothing new.
// ignore: specify_nonobvious_property_types
final childDayProvider = Provider.autoDispose.family<ChildDay?, String>((
  ref,
  space,
) {
  final plan = ref.watch(planProvider(space));
  final today = ref.watch(theirClockProvider(space).select((c) => c.today));
  final routines = ref
      .watch(
        planRoutinesProvider((
          space: space,
          from: today,
          to: today,
          today: today,
        )),
      )
      .value;
  final marks = ref.watch(childMarksProvider(space)).value;
  if (plan == null || routines == null || marks == null) return null;
  return ChildDay(
    plan,
    routines,
    childSteps(rowsOn(today, routines), marks),
    marks.where((mark) => mark.isWaiting).length,
  );
});

List<ChildStep> childSteps(List<TodayRow> rows, List<ChildMark> marks) => [
  for (final row in rows)
    if (!row.routine.isArchived)
      if (row.kind == TrackingKind.steps)
        for (final id in row.version.steps)
          (
            row: row,
            id: id,
            title: row.routine.stepTitles[id] ?? row.routine.title,
            isDone:
                row.result.steps.contains(id) ||
                marks.any((m) => _isOf(m, row) && m.step == id),
          )
      // An amount, a timer or a question is for a grown-up to enter.
      else if (row.kind == TrackingKind.tick)
        (
          row: row,
          id: null,
          title: row.routine.title,
          isDone: row.isDone || marks.any((m) => _isOf(m, row)),
        ),
];

bool _isOf(ChildMark mark, TodayRow row) =>
    mark.routine == row.key.routineId &&
    mark.day == row.key.day &&
    mark.slot == row.key.slot;
