import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/features/today/widgets/mark_circle.dart';
import 'package:material_ui/material_ui.dart';

export 'package:daytwine/features/today/widgets/mark_circle.dart' show RowMark;

/// One routine on the day line: a circle to log it, its name, and an
/// optional quick button such as "+1".
class RoutineRow extends StatelessWidget {
  const RoutineRow({
    required this.title,
    required this.detail,
    required this.colour,
    required this.mark,
    required this.onToggle,
    required this.onOpen,
    this.toggleMeaning,
    this.actionLabel,
    this.actionMeaning,
    this.onAction,
    super.key,
  });

  final String title;
  final String detail;
  final RoutineColour colour;
  final RowMark mark;

  final VoidCallback onToggle;

  /// What TalkBack says for the circle, when it is not "mark as done".
  final String? toggleMeaning;
  final VoidCallback onOpen;
  final String? actionLabel;

  /// What TalkBack says for the quick button.
  final String? actionMeaning;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final palette = context.palette;
    final sizes = context.sizes;
    final done = mark == RowMark.done;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 62),
      child: Row(
        children: [
          Semantics(
            button: true,
            checked: done,
            label:
                toggleMeaning ??
                (done ? text.done(title) : text.markAsDone(title)),
            child: InkResponse(
              onTap: onToggle,
              radius: Sizes.touchMin / 2,
              child: SizedBox.square(
                dimension: Sizes.touchMin,
                child: Center(
                  child: MarkCircle(mark: mark, colour: colour),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Semantics(
              button: true,
              child: InkWell(
                onTap: onOpen,
                // The padding shows only when large text fills the row.
                child: Container(
                  constraints: const BoxConstraints(minHeight: 60),
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: sizes.routine.copyWith(color: palette.text),
                      ),
                      Text(
                        detail,
                        style: sizes.detail.copyWith(color: palette.quiet),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (actionLabel case final label?) ...[
            const SizedBox(width: 10),
            _QuickButton(
              label: label,
              meaning: actionMeaning,
              colour: colour,
              onTap: onAction,
            ),
          ],
        ],
      ),
    );
  }
}

class _QuickButton extends StatelessWidget {
  const _QuickButton({
    required this.label,
    required this.meaning,
    required this.colour,
    required this.onTap,
  });

  final String label;
  final String? meaning;
  final RoutineColour colour;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Material(
      color: colour.fill,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: 64,
            minHeight: Sizes.touchMin,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                label,
                // Keeps "+1" from turning into "1+" in Urdu.
                textDirection: TextDirection.ltr,
                semanticsLabel: meaning,
                style: context.sizes.smallButton.copyWith(color: colour.onFill),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
