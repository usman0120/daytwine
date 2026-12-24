import 'package:daytwine/app/theme/theme.dart';
import 'package:material_ui/material_ui.dart';

typedef Bar = ({
  String value,
  String name,
  String meaning,
  double part,
  Color colour,
  VoidCallback? onTap,
});

/// Seven columns with their number above and their day below.
class BarsCard extends StatelessWidget {
  const BarsCard({required this.title, required this.bars, super.key});

  static const double _tallest = 84;

  final String title;
  final List<Bar> bars;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final small = context.sizes.detail.copyWith(
      fontSize: 12,
      height: 1.2,
      color: palette.quiet,
    );
    // One height for all, so a longer name does not move its column.
    final height = MediaQuery.textScalerOf(context).scale(12) * 1.3;
    Widget line(String text, TextStyle style) => SizedBox(
      height: height,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(text, maxLines: 1, softWrap: false, style: style),
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Text(
              title,
              style: context.sizes.button.copyWith(color: palette.text),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 8,
              children: [
                for (final bar in bars)
                  Expanded(
                    child: Semantics(
                      button: bar.onTap != null,
                      label: bar.meaning,
                      excludeSemantics: true,
                      onTap: bar.onTap,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: bar.onTap,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 4,
                          children: [
                            line(
                              bar.value,
                              small.copyWith(
                                fontWeight: FontWeight.w600,
                                color: palette.text,
                              ),
                            ),
                            Container(
                              height: _tallest * bar.part.clamp(0.02, 1),
                              decoration: BoxDecoration(
                                color: bar.colour,
                                borderRadius: BorderRadius.circular(7),
                              ),
                            ),
                            line(bar.name, small),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
