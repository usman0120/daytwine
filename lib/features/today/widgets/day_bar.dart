import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// One part of the bar for each routine, filled from the start (J1).
class DayBar extends StatelessWidget {
  const DayBar({
    required this.parts,
    required this.label,
    this.height = 14,
    super.key,
  });

  final List<({RoutineColour colour, double fill})> parts;

  /// What TalkBack says, such as "3 of 8 done".
  final String label;
  final double height;

  @override
  Widget build(BuildContext context) {
    final empty = context.palette.empty;
    final motion = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Motion.circle;
    return Semantics(
      image: true,
      label: label,
      child: SizedBox(
        height: height,
        child: Row(
          spacing: 4,
          children: [
            for (final part in parts)
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: ColoredBox(
                    color: empty,
                    child: AnimatedFractionallySizedBox(
                      duration: motion,
                      curve: Curves.easeOutCubic,
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: part.fill.clamp(0, 1),
                      heightFactor: 1,
                      child: ColoredBox(color: part.colour.fill),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
