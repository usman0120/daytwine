import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Opens a sheet from the bottom. It scrolls, and moves up for the keyboard.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
}) {
  final still = MediaQuery.disableAnimationsOf(context);
  return showModalBottomSheet<T>(
    context: context,
    // Above the tabs and the Add button.
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    barrierColor: const Color(0x8C0A1620),
    barrierLabel: AppText.of(context).close,
    backgroundColor: context.palette.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    sheetAnimationStyle: AnimationStyle(
      duration: still ? Duration.zero : Motion.sheet,
      reverseDuration: still ? Duration.zero : Motion.sheet,
    ),
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.86,
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            Sizes.screenEdge,
            Sizes.screenEdge,
            Sizes.screenEdge,
            24 + MediaQuery.paddingOf(context).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: Sizes.gap,
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: context.sizes.sheetTitle.copyWith(
                    color: context.palette.text,
                  ),
                ),
              ),
              builder(context),
            ],
          ),
        ),
      ),
    ),
  );
}
