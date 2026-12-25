import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:material_ui/material_ui.dart';

enum AppTab { today, calendar, people, settings }

/// The four tabs, with the Add button floating above their start corner.
class AppTabs extends StatelessWidget {
  const AppTabs({
    required this.current,
    required this.child,
    this.onAdd,
    this.onSelect,
    this.built = AppTab.values,
    super.key,
  });

  final AppTab current;
  final Widget child;

  /// The tabs that open something. The others come later.
  final List<AppTab> built;

  /// Null while there is nothing to open.
  final VoidCallback? onAdd;
  final ValueChanged<AppTab>? onSelect;

  @override
  Widget build(BuildContext context) => PopScope(
    // Android's Back leaves the app only from Today.
    canPop: current == AppTab.today,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) onSelect?.call(AppTab.today);
    },
    child: Scaffold(
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(child: child),
                if (current != AppTab.settings)
                  PositionedDirectional(
                    start: Sizes.screenEdge,
                    bottom: Sizes.screenEdge,
                    child: _AddButton(onTap: onAdd),
                  ),
              ],
            ),
          ),
          _TabBar(current: current, onSelect: onSelect, built: built),
        ],
      ),
    ),
  );
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final shape = BorderRadius.circular(18);
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: AppText.of(context).addARoutine,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: shape,
          boxShadow: const [
            BoxShadow(
              color: Color(0x470A1620),
              offset: Offset(0, 6),
              blurRadius: 18,
            ),
          ],
        ),
        child: Material(
          color: palette.primary,
          borderRadius: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox.square(
              dimension: Sizes.addButton,
              child: Center(
                child: AppIconView(
                  AppIcon.plus,
                  colour: palette.onPrimary,
                  size: 26,
                  stroke: 2.8,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar({
    required this.current,
    required this.onSelect,
    required this.built,
  });

  final AppTab current;
  final ValueChanged<AppTab>? onSelect;
  final List<AppTab> built;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = AppText.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(top: BorderSide(color: palette.empty)),
      ),
      child: SafeArea(
        top: false,
        // Four words must fit side by side, so they grow only a little.
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 71),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  for (final (tab, icon, name) in [
                    (AppTab.today, AppIcon.today, text.today),
                    (AppTab.calendar, AppIcon.calendar, text.calendar),
                    (AppTab.people, AppIcon.people, text.people),
                    (AppTab.settings, AppIcon.settings, text.settings),
                  ])
                    Expanded(
                      child: _Tab(
                        icon: icon,
                        name: name,
                        selected: tab == current,
                        onTap: onSelect == null || !built.contains(tab)
                            ? null
                            : () => onSelect!(tab),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.icon,
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final AppIcon icon;
  final String name;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colour = selected ? context.palette.primary : context.palette.quiet;
    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      child: InkResponse(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIconView(icon, colour: colour),
              const SizedBox(height: 3),
              Text(
                name,
                maxLines: 1,
                style: context.sizes
                    .tab(selected: selected)
                    .copyWith(color: colour),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
