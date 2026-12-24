import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:material_ui/material_ui.dart';

/// A few numbers beside each other, with what they count below them.
class StatsRow extends StatelessWidget {
  const StatsRow(this.stats, {super.key});

  final List<({String value, String label})> stats;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final sizes = context.sizes;
    // Large text gets a line for each number.
    if (MediaQuery.textScalerOf(context).scale(1) > 1.4) {
      return RowGroup([
        for (final (:value, :label) in stats)
          RowEntry(title: value, detail: label, isInfo: true),
      ]);
    }
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            for (final (i, (:value, :label)) in stats.indexed) ...[
              if (i > 0) VerticalDivider(width: 1, color: palette.empty),
              Expanded(
                child: MergeSemantics(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // A clock time stays on one line.
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            value,
                            maxLines: 1,
                            softWrap: false,
                            style: sizes.sheetTitle.copyWith(
                              color: palette.text,
                            ),
                          ),
                        ),
                        Text(
                          label,
                          style: sizes.detail.copyWith(
                            fontSize: 13,
                            color: palette.quiet,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
