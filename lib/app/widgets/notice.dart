import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// A short message above the tabs that goes away by itself.
void showNotice(
  BuildContext context,
  String message, {
  ({String label, VoidCallback onTap})? action,
}) {
  final palette = context.palette;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 92),
        backgroundColor: palette.text,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sizes.buttonRadius),
        ),
        action: action == null
            ? null
            : SnackBarAction(
                label: action.label,
                textColor: palette.background,
                onPressed: action.onTap,
              ),
        content: Text(
          message,
          style: context.sizes.note.copyWith(color: palette.background),
        ),
      ),
    );
}
