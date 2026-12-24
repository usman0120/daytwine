import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/widgets/app_tabs.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:daytwine/features/history/calendar_screen.dart';
import 'package:daytwine/features/history/fill_screen.dart';
import 'package:daytwine/features/history/goals_screen.dart';
import 'package:daytwine/features/history/insights_screen.dart';
import 'package:daytwine/features/history/milestones_screen.dart';
import 'package:daytwine/features/history/recap_screen.dart';
import 'package:daytwine/features/packs/pack_screen.dart';
import 'package:daytwine/features/packs/templates_screen.dart';
import 'package:daytwine/features/prayer/makeup_screen.dart';
import 'package:daytwine/features/prayer/prayer_settings_screen.dart';
import 'package:daytwine/features/prayer/prayer_times_screen.dart';
import 'package:daytwine/features/prayer/ramadan_screen.dart';
import 'package:daytwine/features/reminders/reminder_check_screen.dart';
import 'package:daytwine/features/reminders/reminders_screen.dart';
import 'package:daytwine/features/routine/edit_routine_screen.dart';
import 'package:daytwine/features/routine/quick_add_sheet.dart';
import 'package:daytwine/features/routine/routine_screen.dart';
import 'package:daytwine/features/routine/task_screen.dart';
import 'package:daytwine/features/settings/about_screens.dart';
import 'package:daytwine/features/settings/appearance_screen.dart';
import 'package:daytwine/features/settings/data_screen.dart';
import 'package:daytwine/features/settings/delete_account_screens.dart';
import 'package:daytwine/features/settings/help_screens.dart';
import 'package:daytwine/features/settings/language_screen.dart';
import 'package:daytwine/features/settings/legal_screen.dart';
import 'package:daytwine/features/settings/licences_screen.dart';
import 'package:daytwine/features/settings/privacy_screen.dart';
import 'package:daytwine/features/settings/profile_screen.dart';
import 'package:daytwine/features/settings/settings_screen.dart';
import 'package:daytwine/features/settings/usage_screen.dart';
import 'package:daytwine/features/start/ask_reminders_screen.dart';
import 'package:daytwine/features/start/choose_packs_screen.dart';
import 'package:daytwine/features/start/restore_screen.dart';
import 'package:daytwine/features/start/sign_in_screen.dart';
import 'package:daytwine/features/start/welcome_screen.dart';
import 'package:daytwine/features/today/inbox_screen.dart';
import 'package:daytwine/features/today/review_screen.dart';
import 'package:daytwine/features/today/steps_screen.dart';
import 'package:daytwine/features/today/timer_screen.dart';
import 'package:daytwine/features/today/today_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The tabs that are built, in the order of the branches below.
const List<AppTab> _tabs = [AppTab.today, AppTab.calendar, AppTab.settings];

final routerProvider = Provider<GoRouter>((ref) {
  final root = GlobalKey<NavigatorState>();
  // A page covers the tabs, so it belongs to the outer navigator.
  GoRoute page(String path, GoRouterWidgetBuilder builder) =>
      GoRoute(path: path, parentNavigatorKey: root, builder: builder);

  final router = GoRouter(
    navigatorKey: root,
    initialLocation: ref.read(startProvider).isNew
        ? '/start/welcome'
        : '/today',
    routes: [
      GoRoute(
        path: '/start/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      page('/start/packs', (context, state) => const ChoosePacksScreen()),
      page(
        '/start/prayset',
        (context, state) => const PrayerTimesScreen(isFirstUse: true),
      ),
      page('/updates/review', (context, state) => const ReviewScreen()),
      page('/start/remask', (context, state) => const AskRemindersScreen()),
      page('/start/restore', (context, state) => const RestoreScreen()),
      page(
        '/start/signin',
        (context, state) => SignInScreen(
          restores: state.uri.queryParameters['again'] == '1',
          next: state.uri.queryParameters['next'],
        ),
      ),
      page('/start/deleted', (context, state) => const AccountDeletedScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppTabs(
          current: _tabs[shell.currentIndex],
          onAdd: () => showQuickAdd(context),
          // A second tap goes back to the start of a tab.
          onSelect: (tab) => shell.goBranch(
            _tabs.indexOf(tab),
            initialLocation: _tabs.indexOf(tab) == shell.currentIndex,
          ),
          built: _tabs,
          child: shell,
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/today',
                builder: (context, state) => const TodayScreen(),
                routes: [
                  page(
                    'edit',
                    (context, state) => EditRoutineScreen(
                      id: state.uri.queryParameters['id'],
                      // What was already chosen in Quick add.
                      begun: state.extra is RoutineDraft
                          ? state.extra! as RoutineDraft
                          : null,
                    ),
                  ),
                  page('inbox', (context, state) => const InboxScreen()),
                  page(
                    'event',
                    (context, state) =>
                        TaskScreen(id: state.uri.queryParameters['id']),
                  ),
                  page(
                    'templates',
                    (context, state) => const TemplatesScreen(),
                  ),
                  page(
                    'pack',
                    (context, state) =>
                        PackScreen(state.uri.queryParameters['id'] ?? ''),
                  ),
                  page(
                    'routine',
                    (context, state) =>
                        RoutineScreen(state.uri.queryParameters['id'] ?? ''),
                  ),
                  page(
                    'timer',
                    (context, state) => TimerScreen((
                      routineId: state.uri.queryParameters['id'] ?? '',
                      slot: _slotOf(state),
                    )),
                  ),
                  page(
                    'steps',
                    (context, state) => StepsScreen(
                      routineId: state.uri.queryParameters['id'] ?? '',
                      slot: _slotOf(state),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/calendar',
                builder: (context, state) => CalendarScreen(
                  day: Day.tryParse(state.uri.queryParameters['day']),
                ),
                routes: [
                  page('fill', (context, state) => const FillScreen()),
                  page('goals', (context, state) => const GoalsScreen()),
                  page('insights', (context, state) => const InsightsScreen()),
                  page(
                    'milestones',
                    (context, state) => const MilestonesScreen(),
                  ),
                  page(
                    'recap',
                    (context, state) => RecapScreen(
                      from: Day.tryParse(state.uri.queryParameters['from']),
                    ),
                  ),
                  page('makeup', (context, state) => const MakeupScreen()),
                  page('ramadan', (context, state) => const RamadanScreen()),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsScreen(),
                routes: [
                  for (final (path, screen) in const [
                    ('rems', RemindersScreen()),
                    ('remcheck', ReminderCheckScreen()),
                    ('looks', AppearanceScreen()),
                    ('langs', LanguageScreen()),
                    ('prays', PrayerSettingsScreen()),
                    ('prayset', PrayerTimesScreen()),
                    ('privs', PrivacyScreen()),
                    ('datas', DataScreen()),
                    if (kDebugMode) ('usage', UsageScreen()),
                    ('profile', ProfileScreen()),
                    ('del1', DeleteAccountScreen()),
                    ('del2', ConfirmDeleteScreen()),
                    ('helps', HelpScreen()),
                    ('report', WriteToUsScreen()),
                    ('about', AboutScreen()),
                    ('newv', WhatIsNewScreen()),
                    ('legalp', LegalScreen(LegalText.privacy)),
                    ('terms', LegalScreen(LegalText.terms)),
                    ('health', LegalScreen(LegalText.health)),
                    ('lic', LicencesScreen()),
                  ])
                    page(path, (context, state) => screen),
                  page(
                    'lictext',
                    (context, state) =>
                        LicenceScreen(state.uri.queryParameters['name'] ?? ''),
                  ),
                ],
              ),
            ],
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
