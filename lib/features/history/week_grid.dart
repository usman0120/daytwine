import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/data/routine_days.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/features/history/calendar_view.dart';
import 'package:daytwine/features/today/today_providers.dart';
import 'package:material_ui/material_ui.dart';

/// One square for each routine and day of a week (H1).
class WeekGrid extends StatelessWidget {
  const WeekGrid({
    required this.from,
    required this.routines,
    required this.squareOf,
    this.onTap,
    super.key,
  });

  final Day from;
  final List<RoutineDays> routines;
  final Square Function(RoutineDays routine, Day day) squareOf;

  /// Null for someone else's week, which only they can change.
  final void Function(RoutineDays routine, Day day)? onTap;

  static const double _column = 36;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final palette = context.palette;
    final sizes = context.sizes;
    final days = [for (var i = 0; i < 7; i++) from.addDays(i)];
    final planned = [
      for (final routine in routines)
        if (days.any((day) => squareOf(routine, day) != Square.none)) routine,
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      // Seven days and the names must fit side by side.
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: Column(
          spacing: 2,
          children: [
            ExcludeSemantics(
              child: Row(
                children: [
                  const Spacer(),
                  for (final day in days)
                    SizedBox(
                      width: _column,
                      child: Column(
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              weekdayText(text, day),
                              style: sizes.smallest.copyWith(
                                color: palette.quiet,
                                height: 1.4,
                              ),
                            ),
                          ),
                          Text(
                            '${day.day}',
                            style: sizes.detail.copyWith(
                              color: palette.text,
                              fontWeight: FontWeight.w600,
                              fontVariations: const [FontVariation.weight(600)],
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            for (final routine in planned)
              Row(
                children: [
                  Expanded(
                    child: ExcludeSemantics(
                      child: Text(
                        routine.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: sizes.detail.copyWith(
                          color: palette.text,
                          fontWeight: FontWeight.w500,
                          fontVariations: const [FontVariation.weight(500)],
                          height: 1.3,
                        ),
                      ),
                    ),
                  ),
                  for (final day in days)
                    _SquareButton(
                      square: squareOf(routine, day),
                      colour: colourOf(routine),
                      label: (state) => text.cellMeaning(
                        routine.title,
                        dateText(text, day, withYear: false),
                        state,
                      ),
                      onTap: onTap == null ? null : () => onTap!(routine, day),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _SquareButton extends StatelessWidget {
  const _SquareButton({
    required this.square,
    required this.colour,
    required this.label,
    required this.onTap,
  });

  final Square square;
  final RoutineColour colour;
  final String Function(String state) label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    const size = Size(WeekGrid._column, Sizes.touchMin);
    final text = AppText.of(context);
    final state = switch (square) {
      Square.none => null,
      Square.done => text.done3,
      Square.partlyDone => text.partlyDone,
      Square.missed => text.missed2,
      Square.excused => text.excused2,
      Square.paused => text.paused,
      Square.open => text.stillOpen,
      Square.toCome => text.toCome2,
    };
    if (state == null) return SizedBox.fromSize(size: size);
    final canTap = onTap != null && square != Square.toCome;
    return Semantics(
      button: canTap,
      label: label(state),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: canTap ? onTap : null,
        child: SizedBox.fromSize(
          size: size,
          child: Center(
            child: SquareMark(square: square, colour: colour, size: 24),
          ),
        ),
      ),
    );
  }
}

/// Filled when done, hollow when missed, dashed when excused.
class SquareMark extends StatelessWidget {
  const SquareMark({
    required this.square,
    required this.size,
    this.colour,
    super.key,
  });

  final Square square;
  final double size;

  /// Null for the legend, which uses the accent.
  final RoutineColour? colour;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final fill = colour?.fill ?? palette.primary;
    final ring = colour?.ring(Theme.of(context).brightness) ?? palette.primary;
    return CustomPaint(
      size: Size.square(size),
      painter: _SquarePainter(
        fill: switch (square) {
          Square.done || Square.partlyDone => fill,
          Square.paused => palette.empty,
          _ => null,
        },
        isHalf: square == Square.partlyDone,
        ring: switch (square) {
          Square.done || Square.partlyDone => ring,
          Square.toCome || Square.paused => palette.empty,
          _ => palette.edge,
        },
        isDashed: square == Square.excused,
        line: size > 20 ? 2.5 : 2,
      ),
    );
  }
}

class _SquarePainter extends CustomPainter {
  const _SquarePainter({
    required this.fill,
    required this.isHalf,
    required this.ring,
    required this.isDashed,
    required this.line,
  });

  final Color? fill;
  final bool isHalf;
  final Color ring;
  final bool isDashed;
  final double line;

  @override
  void paint(Canvas canvas, Size size) {
    final box = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(line / 2),
      Radius.circular(size.width / 3),
    );
    if (fill case final fill?) {
      canvas
        ..save()
        ..clipRRect(box)
        ..drawRect(
          isHalf
              ? Rect.fromLTRB(0, size.height / 2, size.width, size.height)
              : Offset.zero & size,
          Paint()..color = fill,
        )
        ..restore();
    }
    final edge = Paint()
      ..color = ring
      ..style = PaintingStyle.stroke
      ..strokeWidth = line;
    if (!isDashed) {
      canvas.drawRRect(box, edge);
      return;
    }
    final outline = (Path()..addRRect(box)).computeMetrics().first;
    const dashes = 8;
    final step = outline.length / dashes;
    for (var i = 0; i < dashes; i++) {
      canvas.drawPath(outline.extractPath(i * step, (i + 0.6) * step), edge);
    }
  }

  @override
  bool shouldRepaint(_SquarePainter old) =>
      old.fill != fill ||
      old.isHalf != isHalf ||
      old.ring != ring ||
      old.isDashed != isDashed ||
      old.line != line;
}

/// What the three kinds of squares mean.
class SquareLegend extends StatelessWidget {
  const SquareLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    return Wrap(
      spacing: 14,
      runSpacing: 6,
      children: [
        for (final (square, name) in [
          (Square.done, text.done2),
          (Square.missed, text.missed),
          (Square.excused, text.excused),
        ])
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              SquareMark(square: square, size: 14),
              Text(
                name,
                style: context.sizes.detail.copyWith(
                  fontSize: 13,
                  color: context.palette.quiet,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
