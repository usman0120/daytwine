import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/note_box.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/domain/routine_schedule.dart';
import 'package:daytwine/features/history/calendar_view.dart';
import 'package:daytwine/features/history/week_grid.dart';
import 'package:daytwine/features/today/today_actions.dart';
import 'package:daytwine/features/today/today_providers.dart';
import 'package:daytwine/features/today/today_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Two weeks of squares to correct before saving them together (H7).
class FillScreen extends ConsumerStatefulWidget {
  const FillScreen({super.key});

  @override
  ConsumerState<FillScreen> createState() => _FillScreenState();
}

class _FillScreenState extends ConsumerState<FillScreen> {
  bool _isLastWeek = false;
  bool _isSaving = false;

  /// What was tapped and not saved yet.
  final _changed = <(String, Day), Square>{};

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final today = ref.watch(todayProvider);
    final thisWeek = today.weekStart(ref.watch(firstWeekdayProvider));
    final routines =
        ref
            .watch(
              routineDaysProvider((
                from: thisWeek.addDays(-7),
                to: thisWeek.addDays(6),
              )),
            )
            .value ??
        const <RoutineDays>[];
    return AppPage(
      title: text.fillInSeveralDays,
      subtitle: text.tapSquaresToChangeThem,
      buttons: [
        FilledWideButton(
          label: text.save,
          onTap: _changed.isEmpty || _isSaving
              ? null
              : () => unawaited(_save(routines)),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          SegmentRow<bool>(
            choices: [(false, text.thisWeek), (true, text.lastWeek)],
            selected: _isLastWeek,
            onSelect: (isLast) => setState(() => _isLastWeek = isLast),
          ),
          WeekGrid(
            from: _isLastWeek ? thisWeek.addDays(-7) : thisWeek,
            routines: routines,
            squareOf: (routine, day) =>
                _changed[(routine.id, day)] ?? squareOf(routine, day, today),
            onTap: (routine, day) => _tap(routine, day, today),
          ),
          const SquareLegend(),
          NoteBox(
            icon: AppIcon.info,
            text: text.theseEntriesAreMarkedAddedLaterWith,
          ),
        ],
      ),
    );
  }

  void _tap(RoutineDays routine, Day day, Day today) {
    final saved = squareOf(routine, day, today);
    final now = _changed[(routine.id, day)] ?? saved;
    final next = nextSquare(
      now,
      canExcuse:
          day != today && routine.judge.resultOn(day).status != DayStatus.free,
      // A rating needs its own answer, which is only asked in its sheet.
      canBeDone:
          routine.judge.schedule.kind != TrackingKind.rating ||
          saved == Square.done,
    );
    setState(() {
      if (next == saved) {
        _changed.remove((routine.id, day));
      } else {
        _changed[(routine.id, day)] = next;
      }
    });
  }

  Future<void> _save(List<RoutineDays> routines) async {
    setState(() => _isSaving = true);
    final byId = {for (final routine in routines) routine.id: routine};
    await ref.read(todayActionsProvider).fillIn([
      for (final MapEntry(key: (id, day), :value) in _changed.entries)
        if (byId[id] case final routine?)
          (
            rowsOn(day, [routine]),
            switch (value) {
              Square.done => DayStatus.done,
              Square.excused => DayStatus.excused,
              _ => DayStatus.missed,
            },
          ),
    ]);
    if (!mounted) return;
    showNotice(context, AppText.of(context).savedMarkedAsAddedLater);
    context.pop();
  }
}
