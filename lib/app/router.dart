import 'package:daytwine/domain/routine_draft.dart';
import 'package:daytwine/features/routine/edit_routine_screen.dart';
import 'package:daytwine/features/today/today_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/today',
    routes: [
      GoRoute(
        path: '/today',
        builder: (context, state) => const TodayScreen(),
        routes: [
          GoRoute(
            path: 'edit',
            builder: (context, state) => EditRoutineScreen(
              id: state.uri.queryParameters['id'],
              // What was already chosen in Quick add.
              begun: state.extra is RoutineDraft
                  ? state.extra! as RoutineDraft
                  : null,
            ),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
