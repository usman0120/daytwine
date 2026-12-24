import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// A page above the tabs: a way back, a title, a part that scrolls and
/// buttons that stay at the bottom.
class AppPage extends StatelessWidget {
  const AppPage({
    required this.title,
    required this.child,
    this.buttons = const [],
    super.key,
  });

  final String title;
  final Widget child;
  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(title: title),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                Sizes.screenEdge,
                6,
                Sizes.screenEdge,
                Sizes.screenEdge,
              ),
              child: child,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Sizes.screenEdge,
              10,
              Sizes.screenEdge,
              18,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Sizes.gap,
              children: buttons,
            ),
          ),
        ],
      ),
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(10, 14, Sizes.screenEdge, 6),
    child: Row(
      spacing: 8,
      children: [
        Semantics(
          button: true,
          label: AppText.of(context).back,
          child: InkResponse(
            onTap: () => context.pop(),
            child: SizedBox.square(
              dimension: Sizes.touchMin,
              child: Center(
                child: DirectionalIcon(
                  AppIcon.back,
                  colour: context.palette.text,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: context.sizes.sheetTitle.copyWith(
                color: context.palette.text,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
