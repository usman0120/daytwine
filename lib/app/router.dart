import 'package:daytwine/features/today/day_line_preview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/today',
    routes: [
      GoRoute(
        path: '/today',
        builder: (context, state) => const DayLinePreview(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
