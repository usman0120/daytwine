import 'package:daytwine/app/theme/theme.dart';
import 'package:material_ui/material_ui.dart';

/// A few faces or stamps, one of which can be chosen.
class EmojiRow extends StatelessWidget {
  const EmojiRow({
    required this.choices,
    required this.selected,
    required this.onSelect,
    super.key,
  });

  /// Each with what TalkBack says.
  final List<(String, String)> choices;
  final int? selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      spacing: 6,
      children: [
        for (final (i, (emoji, meaning)) in choices.indexed)
          Expanded(
            child: Semantics(
              button: true,
              selected: i == selected,
              label: meaning,
              excludeSemantics: true,
              onTap: () => onSelect(i),
              child: Material(
                color: i == selected ? palette.tint : palette.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: i == selected
                      ? BorderSide(color: palette.primary, width: 3)
                      : BorderSide.none,
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onSelect(i),
                  child: SizedBox(
                    height: 56,
                    child: Center(
                      child: Text(
                        emoji,
                        // The button does not grow, so neither does this.
                        textScaler: TextScaler.noScaling,
                        style: const TextStyle(fontSize: 27, height: 1.2),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
