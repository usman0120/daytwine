import 'package:daytwine/app/theme/theme.dart';
import 'package:material_ui/material_ui.dart';

/// How far something is, with a thick bar.
class ProgressCard extends StatelessWidget {
  const ProgressCard({
    required this.title,
    required this.value,
    required this.detail,
    required this.part,
    required this.colour,
    this.onTap,
    super.key,
  });

  final String title;
  final String value;
  final String detail;

  /// From 0 to 1.
  final double part;
  final Color colour;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final sizes = context.sizes;
    final quiet = sizes.detail.copyWith(color: palette.quiet);
    return Semantics(
      button: onTap != null,
      child: Material(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                // The value moves below a long title.
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  children: [
                    Text(
                      title,
                      style: sizes.button.copyWith(color: palette.text),
                    ),
                    Text(
                      value,
                      style: sizes.note.copyWith(color: palette.quiet),
                    ),
                  ],
                ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: SizedBox(
                    height: 12,
                    child: ColoredBox(
                      color: palette.empty,
                      child: FractionallySizedBox(
                        alignment: AlignmentDirectional.centerStart,
                        widthFactor: part.clamp(0, 1),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: colour,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Text(detail, style: quiet),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
