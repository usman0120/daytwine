import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// A full-width button with only an outline, for the second choice.
class OutlineWideButton extends StatelessWidget {
  const OutlineWideButton({
    required this.label,
    this.onTap,
    this.outlined = true,
    this.danger = false,
    super.key,
  });

  final String label;

  /// Null while there is nothing to open.
  final VoidCallback? onTap;

  /// Without a line it is the quietest choice of a page.
  final bool outlined;

  /// For what takes something away.
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final primary = danger ? context.palette.danger : context.palette.primary;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Sizes.buttonRadius),
      side: outlined ? BorderSide(color: primary, width: 2) : BorderSide.none,
    );
    return Semantics(
      button: true,
      enabled: onTap != null,
      child: Material(
        type: MaterialType.transparency,
        shape: shape,
        child: InkWell(
          onTap: onTap,
          customBorder: shape,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 54),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Center(
                heightFactor: 1,
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: context.sizes.button.copyWith(color: primary),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The main action of a page or sheet. Pale while something is missing.
class FilledWideButton extends StatelessWidget {
  const FilledWideButton({
    required this.label,
    required this.onTap,
    this.danger = false,
    super.key,
  });

  final String label;
  final VoidCallback? onTap;

  /// For what cannot be undone.
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      enabled: onTap != null,
      child: Material(
        color: onTap == null
            ? palette.empty
            : danger
            ? palette.danger
            : palette.primary,
        borderRadius: BorderRadius.circular(Sizes.buttonRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 54),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Center(
                heightFactor: 1,
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: context.sizes.button.copyWith(
                    color: onTap == null ? palette.quiet : palette.onPrimary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
