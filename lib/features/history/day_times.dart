import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/domain/day_judge.dart';
import 'package:daytwine/features/today/log_sheet.dart';
import 'package:daytwine/features/today/row_text.dart';
import 'package:daytwine/features/today/today_providers.dart';
import 'package:daytwine/features/today/today_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Everything planned for one day, with the time each thing was done (H8).
class DayTimes extends ConsumerWidget {
  const DayTimes(this.rows, {this.wordsOf, super.key});

  final List<TodayRow> rows;

  /// For someone else's day: the line under a name. Nothing can be tapped,
  /// because only they log their day.
  final String Function(TodayRow row)? wordsOf;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final today = ref.watch(todayProvider);
    final words = RowText.of(
      context,
      ref.watch(phoneZoneProvider),
      dayEndsAt: ref.watch(dayEndsAtProvider),
    );
    final large = MediaQuery.textScalerOf(context).scale(10) > 15;
    final quiet = context.sizes.detail.copyWith(color: palette.quiet);
    return Material(
      color: palette.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            for (final row in rows)
              Semantics(
                button: wordsOf == null && row.key.day <= today,
                child: InkWell(
                  onTap: wordsOf != null || row.key.day > today
                      ? null
                      : () => showLogSheet(context, row),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 60),
                    child: IntrinsicHeight(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          spacing: 12,
                          children: [
                            // Large text puts the time below the name.
                            if (!large)
                              SizedBox(
                                width: 62,
                                child: Text(
                                  wordsOf == null
                                      ? words.doneTime(row) ?? ''
                                      : '',
                                  style: quiet,
                                ),
                              ),
                            SizedBox(
                              width: 26,
                              child: CustomPaint(
                                size: Size.infinite,
                                painter: _DotPainter(
                                  line: palette.thread,
                                  dot: _dotOf(context, row),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 6,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      words.title(row),
                                      style: context.sizes.routine.copyWith(
                                        fontSize: 16,
                                        color: palette.text,
                                      ),
                                    ),
                                    Text(
                                      wordsOf?.call(row) ??
                                          _stateOf(
                                            context,
                                            row,
                                            words,
                                            large: large,
                                            isFuture: row.key.day > today,
                                          ),
                                      style: quiet,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static String _stateOf(
    BuildContext context,
    TodayRow row,
    RowText words, {
    required bool large,
    required bool isFuture,
  }) {
    final text = AppText.of(context);
    final state = switch (row.result.status) {
      DayStatus.paused => text.paused,
      _ when isFuture => text.toCome,
      DayStatus.open || DayStatus.unknown => text.stillOpen,
      _ => words.detail(row, isToday: false),
    };
    final extra = [
      if (large) ?words.doneTime(row),
      if (row.result.addedLater) text.addedLater,
    ];
    return extra.fold(state, text.twoDetails);
  }

  static _Dot _dotOf(BuildContext context, TodayRow row) {
    final palette = context.palette;
    final colour = colourOf(row.routine);
    return switch (row.result.status) {
      DayStatus.done => (
        ring: colour.ring(Theme.of(context).brightness),
        fill: colour.fill,
        dashed: false,
      ),
      DayStatus.excused || DayStatus.skipped || DayStatus.paused => (
        ring: palette.edge,
        fill: palette.surface,
        dashed: true,
      ),
      _ => (ring: palette.edge, fill: palette.surface, dashed: false),
    };
  }
}

typedef _Dot = ({Color ring, Color fill, bool dashed});

class _DotPainter extends CustomPainter {
  const _DotPainter({required this.line, required this.dot});

  final Color line;
  final _Dot dot;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    canvas
      ..drawLine(
        Offset(centre.dx, 0),
        Offset(centre.dx, size.height),
        Paint()
          ..color = line
          ..strokeWidth = 2,
      )
      ..drawCircle(centre, 9, Paint()..color = dot.fill);
    final edge = Paint()
      ..color = dot.ring
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    if (!dot.dashed) {
      canvas.drawCircle(centre, 7.5, edge);
      return;
    }
    const step = 6.2832 / 8;
    for (var i = 0; i < 8; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: centre, radius: 7.5),
        i * step,
        step * 0.6,
        false,
        edge,
      );
    }
  }

  @override
  bool shouldRepaint(_DotPainter old) => old.line != line || old.dot != dot;
}
