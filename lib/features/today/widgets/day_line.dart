import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/features/today/widgets/routine_row.dart';
import 'package:material_ui/material_ui.dart';

/// One line through the day, with each routine hanging on it.
class DayLine extends StatelessWidget {
  const DayLine({required this.rows, super.key});

  final List<RoutineRow> rows;

  @override
  Widget build(BuildContext context) {
    // The touch area is wider than the circle, so it starts before the edge.
    const inset = (Sizes.touchMin - Sizes.circle) / 2;
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: Sizes.screenEdge - inset,
        end: Sizes.screenEdge,
      ),
      child: Column(
        children: [
          for (final (i, row) in rows.indexed)
            Stack(
              children: [
                PositionedDirectional(
                  start: Sizes.touchMin / 2 - 1,
                  top: 0,
                  bottom: 0,
                  width: 2,
                  child: _Segment(above: i > 0, below: i < rows.length - 1),
                ),
                row,
              ],
            ),
        ],
      ),
    );
  }
}

/// The part of the line behind one row. It ends at the first and last circle.
class _Segment extends StatelessWidget {
  const _Segment({required this.above, required this.below});

  final bool above;
  final bool below;

  @override
  Widget build(BuildContext context) {
    final line = ColoredBox(color: context.palette.thread);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: above ? line : const SizedBox.shrink()),
        Expanded(child: below ? line : const SizedBox.shrink()),
      ],
    );
  }
}
