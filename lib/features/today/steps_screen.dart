import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/features/today/today_actions.dart';
import 'package:daytwine/features/today/today_providers.dart';
import 'package:daytwine/features/today/today_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Steps (`steps`): one step at a time (R11).
///
/// Every finished step is saved at once, so leaving halfway keeps them.
class StepsScreen extends ConsumerStatefulWidget {
  const StepsScreen({required this.routineId, required this.slot, super.key});

  final String routineId;
  final int slot;

  @override
  ConsumerState<StepsScreen> createState() => _StepsScreenState();
}

class _StepsScreenState extends ConsumerState<StepsScreen> {
  /// The screen stays on the day it was opened, even past midnight.
  late final Day _day = ref.read(todayProvider);

  /// Steps before this one were done or skipped just now.
  int _from = 0;
  bool _saving = false;

  Future<void> _done(TodayRow row, int at) async {
    setState(() => _saving = true);
    await ref.read(todayActionsProvider).finishStep(row, row.version.steps[at]);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _from = at + 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final row = ref.watch(
      todayRowProvider((
        routineId: widget.routineId,
        day: _day,
        slot: widget.slot,
      )),
    );
    if (row == null) return const AppPage(title: '', child: SizedBox.shrink());
    final text = AppText.of(context);
    final steps = row.version.steps;
    final finished = row.result.steps;
    final at = [
      for (var i = _from; i < steps.length; i++)
        if (!finished.contains(steps[i])) i,
    ].firstOrNull;
    final count = steps.where(finished.contains).length;
    return AppPage(
      title: row.routine.title,
      buttons: at == null
          ? [
              FilledWideButton(
                label: text.backToToday,
                onTap: () => context.pop(),
              ),
            ]
          : [
              FilledWideButton(
                label: text.done2,
                onTap: _saving ? null : () => _done(row, at),
              ),
              OutlineWideButton(
                label: text.skipThisStep,
                outlined: false,
                onTap: _saving ? null : () => setState(() => _from = at + 1),
              ),
            ],
      child: Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 20),
        child: Column(
          spacing: 22,
          children: [
            Row(
              spacing: 6,
              children: [
                for (final step in steps)
                  Expanded(
                    child: Container(
                      height: 12,
                      decoration: BoxDecoration(
                        color: finished.contains(step)
                            ? context.palette.primary
                            : context.palette.empty,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
              ],
            ),
            if (at == null)
              const _Star()
            else
              _Number(at + 1, colour: colourOf(row.routine)),
            Semantics(
              liveRegion: true,
              child: Text(
                at != null
                    ? row.routine.stepTitles[steps[at]] ??
                          text.stepNumber(at + 1)
                    : count == steps.length
                    ? text.allStepsDone
                    : text.finished,
                textAlign: TextAlign.center,
                style: context.sizes.stepName.copyWith(
                  color: context.palette.text,
                ),
              ),
            ),
            Text(
              at == null
                  ? text.stepsSaved(count, steps.length)
                  : text.stepOf(at + 1, steps.length),
              textAlign: TextAlign.center,
              style: context.sizes.body.copyWith(color: context.palette.quiet),
            ),
          ],
        ),
      ),
    );
  }
}

const double _pictureSize = 220;

/// A step the person wrote has no picture, so it shows its number.
class _Number extends StatelessWidget {
  const _Number(this.number, {required this.colour});

  final int number;
  final RoutineColour colour;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: _pictureSize,
      height: _pictureSize,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(color: colour.fill, shape: BoxShape.circle),
      child: FittedBox(
        child: Text(
          numberText(AppText.of(context), number.toDouble()),
          style: context.sizes.dial.copyWith(
            fontSize: 96,
            color: colour.onFill,
          ),
        ),
      ),
    ),
  );
}

/// The picture for the end of the list.
class _Star extends StatelessWidget {
  const _Star();

  @override
  Widget build(BuildContext context) => const ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(_pictureSize),
      painter: _StarPainter(),
    ),
  );
}

class _StarPainter extends CustomPainter {
  const _StarPainter();

  static final Path _star = parsePath(
    'M60 26l9 20 22 2-16 15 4 22-19-11-19 11 4-22-16-15 22-2Z',
  );
  static final Path _tick = parsePath('M50 60l8 8 14-15');

  @override
  void paint(Canvas canvas, Size size) => canvas
    ..scale(size.width / 120)
    ..drawCircle(
      const Offset(60, 60),
      58,
      Paint()..color = const Color(0xFFD8CDF0),
    )
    ..drawPath(_star, Paint()..color = const Color(0xFF7A5A9E))
    ..drawPath(
      _tick,
      Paint()
        ..color = const Color(0xFF14283A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

  @override
  bool shouldRepaint(_StarPainter old) => false;
}
