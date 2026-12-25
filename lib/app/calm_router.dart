import 'package:go_router/go_router.dart';

/// A second tap on something that is already opening does not open it twice.
/// On a slow phone both taps arrive before the page is there.
class CalmRouter extends GoRouter {
  CalmRouter({
    required super.routingConfig,
    super.navigatorKey,
    super.initialLocation,
    super.refreshListenable,
  }) : super.routingConfig() {
    routerDelegate.addListener(_arrived);
  }

  String? _opening;

  void _arrived() => _opening = null;

  bool _isOnTop(String location) =>
      switch (routerDelegate.currentConfiguration.matches.lastOrNull) {
        final ImperativeRouteMatch top => '${top.matches.uri}' == location,
        _ => false,
      };

  @override
  Future<T?> push<T extends Object?>(String location, {Object? extra}) async {
    if (_opening == location || _isOnTop(location)) return null;
    _opening = location;
    return await super.push<T>(location, extra: extra);
  }

  @override
  void go(String location, {Object? extra}) {
    _opening = null;
    super.go(location, extra: extra);
  }

  @override
  void dispose() {
    routerDelegate.removeListener(_arrived);
    super.dispose();
  }
}
