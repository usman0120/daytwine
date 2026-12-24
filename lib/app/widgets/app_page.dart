import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

typedef PageAction = ({AppIcon icon, String label, VoidCallback? onTap});

/// A page above the tabs: a way back, a title, a part that scrolls and
/// buttons that stay at the bottom.
class AppPage extends StatelessWidget {
  const AppPage({
    required this.title,
    required this.child,
    this.subtitle,
    this.banner,
    this.actions = const [],
    this.buttons = const [],
    this.home,
    super.key,
  });

  final String title;
  final String? subtitle;
  final List<PageAction> actions;

  /// Where the arrow leads when a reminder opened this page.
  final String? home;

  /// Goes from edge to edge above [child].
  final Widget? banner;
  final Widget child;
  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(10, 14, 10, 6),
            child: Row(
              children: [
                if (context.canPop() || home != null)
                  _IconButton(
                    icon: AppIcon.back,
                    label: AppText.of(context).back,
                    onTap: () =>
                        context.canPop() ? context.pop() : context.go(home!),
                  )
                else
                  const SizedBox(width: 10),
                const SizedBox(width: 8),
                Expanded(
                  child: _Titles(
                    title: title,
                    subtitle: subtitle,
                    style: context.sizes.sheetTitle,
                  ),
                ),
                for (final action in actions)
                  _IconButton(
                    icon: action.icon,
                    label: action.label,
                    onTap: action.onTap,
                  ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (banner case final banner?) ...[
                    const SizedBox(height: 6),
                    banner,
                  ],
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      Sizes.screenEdge,
                      banner == null ? 6 : Sizes.gap,
                      Sizes.screenEdge,
                      Sizes.screenEdge,
                    ),
                    child: child,
                  ),
                ],
              ),
            ),
          ),
          if (buttons.isNotEmpty)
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

/// What a tab shows above its tab bar: a large title and a list.
class TabPage extends StatelessWidget {
  const TabPage({
    required this.title,
    required this.children,
    this.subtitle,
    this.actions = const [],
    super.key,
  });

  final String title;
  final String? subtitle;
  final List<PageAction> actions;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 10, 10, 4),
          child: Row(
            children: [
              Expanded(
                child: _Titles(
                  title: title,
                  subtitle: subtitle,
                  style: context.sizes.screenTitle,
                ),
              ),
              for (final action in actions)
                _IconButton(
                  icon: action.icon,
                  label: action.label,
                  onTap: action.onTap,
                ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              Sizes.screenEdge,
              10,
              Sizes.screenEdge,
              Sizes.listEnd,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Sizes.gap,
              children: children,
            ),
          ),
        ),
      ],
    ),
  );
}

class _Titles extends StatelessWidget {
  const _Titles({
    required this.title,
    required this.subtitle,
    required this.style,
  });

  final String title;
  final String? subtitle;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        header: true,
        // A single long word becomes smaller and is never split.
        child: title.contains(' ')
            ? _text(context)
            : FittedBox(fit: BoxFit.scaleDown, child: _text(context)),
      ),
      if (subtitle case final subtitle?)
        Text(
          subtitle,
          style: context.sizes.detail.copyWith(color: context.palette.quiet),
        ),
    ],
  );

  Widget _text(BuildContext context) =>
      Text(title, style: style.copyWith(color: context.palette.text));
}

class _IconButton extends StatelessWidget {
  const _IconButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final AppIcon icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colour = onTap == null ? context.palette.edge : context.palette.text;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      child: InkResponse(
        onTap: onTap,
        child: SizedBox.square(
          dimension: Sizes.touchMin,
          child: Center(
            child: icon == AppIcon.back || icon == AppIcon.forward
                ? DirectionalIcon(icon, colour: colour)
                : AppIconView(icon, colour: colour, stroke: 2.2),
          ),
        ),
      ),
    );
  }
}
