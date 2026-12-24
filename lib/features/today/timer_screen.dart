import 'dart:async';
import 'dart:math' as math;

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/note_box.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/data/timer_store.dart';
import 'package:daytwine/domain/focus_timer.dart';
import 'package:daytwine/features/today/today_providers.dart';
import 'package:daytwine/features/today/today_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Timer (`timer`): focus time that goes on when the app is closed (R2).
class TimerScreen extends ConsumerStatefulWidget {
  const TimerScreen(this.timerKey, {super.key});

  final TimerKey timerKey;

  @override
  ConsumerState<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends ConsumerState<TimerScreen> {
  late final Timer _second;

  /// Chosen before the timer was started.
  int? _goal;
  bool _saving = false;

  TimerStore get _store => ref.read(timerStoreProvider);
  DateTime get _now => ref.read(clockProvider).nowUtc();

  @override
  void initState() {
    super.initState();
    // Only redraws. The time itself comes from when the timer was started.
    _second = Timer.periodic(const Duration(seconds: 1), (_) {
      final timer = ref.read(timersProvider).value?[widget.timerKey];
      if (timer?.isRunning ?? false) setState(() {});
    });
  }

  @override
  void dispose() {
    _second.cancel();
    super.dispose();
  }

  Future<void> _finish(FocusTimer timer) async {
    setState(() => _saving = true);
    final minutes = await _store.finish(widget.timerKey, timer);
    if (!mounted) return;
    final text = AppText.of(context);
    showNotice(
      context,
      minutes > 0 ? text.saved : text.underAMinuteNothingSaved,
    );
    context.pop();
  }

  /// What is still missing today, or the whole target once it is reached.
  static int _usualGoal(TodayRow row) {
    final target = row.version.target;
    final left = target - row.result.amount;
    return math.max(1, (left > 0 ? left : target).ceil());
  }

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    final timers = ref.watch(timersProvider).value;
    final (:routineId, :slot) = widget.timerKey;
    final row = ref.watch(
      todayRowProvider((routineId: routineId, day: today, slot: slot)),
    );
    final routine = ref
        .watch(todayRoutinesProvider)
        .value
        ?.where((r) => r.id == routineId)
        .firstOrNull;
    final timer = timers?[widget.timerKey];
    if (timers == null || routine == null || (row == null && timer == null)) {
      return const AppPage(title: '', child: SizedBox.shrink());
    }

    final text = AppText.of(context);
    final usual = row == null ? timer!.goal : _usualGoal(row);
    final goal = timer?.goal ?? _goal ?? usual;
    final elapsed = timer?.elapsed(_now) ?? Duration.zero;
    final running = timer?.isRunning ?? false;
    final hasTime = elapsed > Duration.zero;
    return AppPage(
      title: routine.title,
      buttons: [
        FilledWideButton(
          label: running
              ? text.pause
              : hasTime
              ? text.continueLabel
              : text.start,
          onTap: _saving
              ? null
              : () => _store.save(
                  widget.timerKey,
                  running
                      ? timer!.pause(_now)
                      : (timer ?? FocusTimer(day: today, goal: goal)).start(
                          _now,
                        ),
                ),
        ),
        OutlineWideButton(
          label: text.finishAndSave,
          onTap: timer == null || _saving ? null : () => _finish(timer),
        ),
        if (hasTime && !running)
          OutlineWideButton(
            label: text.clearTheTimer,
            outlined: false,
            onTap: _saving ? null : () => _store.clear(widget.timerKey),
          ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          _Dial(elapsed: elapsed, goal: goal, colour: colourOf(routine).fill),
          ChipRow([
            for (final minutes in {
              15,
              30,
              45,
              60,
              usual,
              goal,
            }.toList()..sort())
              (
                label: text.shortMinutes(minutes),
                selected: minutes == goal,
                onTap: () => timer == null
                    ? setState(() => _goal = minutes)
                    : unawaited(
                        _store.save(widget.timerKey, timer.withGoal(minutes)),
                      ),
              ),
          ]),
          NoteBox(
            icon: AppIcon.clock,
            text: text.theTimerKeepsCountingIfYouLeave,
          ),
          if (timer != null && timer.day != today)
            NoteBox(
              icon: AppIcon.calendar,
              text: text.timerBeganOn(
                dateText(text, timer.day, withYear: false),
              ),
            ),
        ],
      ),
    );
  }
}

/// The only ring in the app: how much of the chosen time has passed.
class _Dial extends StatelessWidget {
  const _Dial({
    required this.elapsed,
    required this.goal,
    required this.colour,
  });

  final Duration elapsed;
  final int goal;
  final Color colour;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final palette = context.palette;
    final seconds = '${elapsed.inSeconds % 60}'.padLeft(2, '0');
    return Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 20),
      child: Center(
        child: MergeSemantics(
          child: CustomPaint(
            painter: _DialPainter(
              part: (elapsed.inSeconds / (goal * 60)).clamp(0, 1),
              colour: colour,
              empty: palette.empty,
            ),
            child: SizedBox.square(
              dimension: 260,
              child: Padding(
                padding: const EdgeInsets.all(44),
                // Large text shrinks to stay inside the ring.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${elapsed.inMinutes}:$seconds',
                        textDirection: TextDirection.ltr,
                        style: context.sizes.dial.copyWith(color: palette.text),
                      ),
                      Text(
                        text.ofGoalMinutes(goal),
                        style: context.sizes.note.copyWith(
                          color: palette.quiet,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.part,
    required this.colour,
    required this.empty,
  });

  /// From 0 to 1.
  final double part;
  final Color colour;
  final Color empty;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = empty
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;
    final ring = Rect.fromCircle(center: size.center(Offset.zero), radius: 112);
    canvas.drawOval(ring, line);
    if (part > 0) {
      canvas.drawArc(
        ring,
        -math.pi / 2,
        2 * math.pi * part,
        false,
        line..color = colour,
      );
    }
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.part != part || old.colour != colour || old.empty != empty;
}
