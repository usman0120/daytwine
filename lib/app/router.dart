import 'package:daytwine/domain/routine_draft.dart';
import 'package:daytwine/features/routine/edit_routine_screen.dart';
import 'package:daytwine/features/today/steps_screen.dart';
import 'package:daytwine/features/today/timer_screen.dart';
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
          GoRoute(
            path: 'timer',
            builder: (context, state) => TimerScreen((
              routineId: state.uri.queryParameters['id'] ?? '',
              slot: _slotOf(state),
            )),
          ),
          GoRoute(
            path: 'steps',
            builder: (context, state) => StepsScreen(
              routineId: state.uri.queryParameters['id'] ?? '',
              slot: _slotOf(state),
            ),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

int _slotOf(GoRouterState state) =>
    int.tryParse(state.uri.queryParameters['slot'] ?? '') ?? 0;
