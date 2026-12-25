import 'package:daytwine/app/calm_router.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/widgets/app_tabs.dart';
import 'package:daytwine/data/remote/sharing.dart';
import 'package:daytwine/domain/day.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:daytwine/features/child/child_mode_screen.dart';
import 'package:daytwine/features/child/child_new_screen.dart';
import 'package:daytwine/features/child/child_screens.dart';
import 'package:daytwine/features/history/calendar_screen.dart';
import 'package:daytwine/features/history/fill_screen.dart';
import 'package:daytwine/features/history/goals_screen.dart';
import 'package:daytwine/features/history/insights_screen.dart';
import 'package:daytwine/features/history/milestones_screen.dart';
import 'package:daytwine/features/history/recap_screen.dart';
import 'package:daytwine/features/packs/pack_screen.dart';
import 'package:daytwine/features/packs/templates_screen.dart';
import 'package:daytwine/features/people/accept_screens.dart';
import 'package:daytwine/features/people/invite_screens.dart';
import 'package:daytwine/features/people/make_plan_screens.dart';
import 'package:daytwine/features/people/people_screen.dart';
import 'package:daytwine/features/people/person_screen.dart';
import 'package:daytwine/features/people/plan_settings_screen.dart';
import 'package:daytwine/features/people/safe_screens.dart';
import 'package:daytwine/features/people/share_screen.dart';
import 'package:daytwine/features/people/suggest_screen.dart';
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
import 'package:daytwine/features/updates/card_screen.dart';
import 'package:daytwine/features/updates/my_update_screens.dart';
import 'package:daytwine/features/updates/updates_screens.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The tabs that are built, in the order of the branches below.
const List<AppTab> _tabs = AppTab.values;

const _childMode = '/child';

final routerProvider = Provider<GoRouter>((ref) {
  final root = GlobalKey<NavigatorState>();
  // A page covers the tabs, so it belongs to the outer navigator.
  GoRoute page(String path, GoRouterWidgetBuilder builder) =>
      GoRoute(path: path, parentNavigatorKey: root, builder: builder);

  final childMode = ValueNotifier(ref.read(childModeProvider));
  ref
    ..listen(childModeProvider, (_, next) => childMode.value = next)
    ..onDispose(childMode.dispose);

  final router = CalmRouter(
    navigatorKey: root,
    initialLocation: ref.read(startProvider).isNew
        ? '/start/welcome'
        : '/today',
    refreshListenable: childMode,
    routingConfig: ValueNotifier(
      RoutingConfig(
        // A reminder or a link does not lead out of child mode.
        redirect: (context, state) =>
            ref.read(childModeProvider) != null && state.uri.path != _childMode
            ? _childMode
            : null,
        routes: [
          GoRoute(
            path: '/start/welcome',
            builder: (context, state) => const WelcomeScreen(),
          ),
          GoRoute(
            path: _childMode,
            builder: (context, state) => const ChildModeScreen(),
          ),
          page('/start/packs', (context, state) => const ChoosePacksScreen()),
          page(
            '/start/prayset',
            (context, state) => const PrayerTimesScreen(isFirstUse: true),
          ),
          page('/start/code', (context, state) => const CodeScreen()),
          // The link of an invite opens this.
          page(
            '/i/:code',
            (context, state) => CodeScreen(code: state.pathParameters['code']),
          ),
          page(
            '/updates/review',
            (context, state) => ReviewScreen(day: _dayOf(state)),
          ),
          page(
            '/updates/preview',
            (context, state) => PreviewScreen(day: _dayOf(state)),
          ),
          page(
            '/updates/cardmine',
            (context, state) => SentUpdateScreen(_dayOf(state) ?? _never),
          ),
          page(
            '/updates/card',
            (context, state) => CardScreen(
              space: state.uri.queryParameters['space'] ?? '',
              day: _dayOf(state) ?? _never,
            ),
          ),
          page('/updates/cards', (context, state) => const CardsScreen()),
          page(
            '/updates/auto',
            (context, state) => const UpdateSettingsScreen(),
          ),
          page('/start/remask', (context, state) => const AskRemindersScreen()),
          page('/start/restore', (context, state) => const RestoreScreen()),
          page(
            '/start/signin',
            (context, state) => SignInScreen(
              restores: state.uri.queryParameters['again'] == '1',
              next: state.uri.queryParameters['next'],
            ),
          ),
          page(
            '/start/deleted',
            (context, state) => const AccountDeletedScreen(),
          ),
          StatefulShellRoute.indexedStack(
            builder: (context, state, shell) => AppTabs(
              current: _tabs[shell.currentIndex],
              onAdd: () => showQuickAdd(context),
              // A second tap goes back to the start of a tab.
              onSelect: (tab) => shell.goBranch(
                _tabs.indexOf(tab),
                initialLocation: _tabs.indexOf(tab) == shell.currentIndex,
              ),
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
                          plan: state.uri.queryParameters['plan'],
                          isSuggested:
                              state.uri.queryParameters['suggested'] == '1',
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
                        (context, state) => RoutineScreen(
                          state.uri.queryParameters['id'] ?? '',
                        ),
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
                      page(
                        'insights',
                        (context, state) => const InsightsScreen(),
                      ),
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
                      page(
                        'ramadan',
                        (context, state) => const RamadanScreen(),
                      ),
                    ],
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/people',
                    builder: (context, state) => const PeopleScreen(),
                    routes: [
                      for (final (path, screen)
                          in <(String, Widget Function(String))>[
                            ('person', PersonScreen.new),
                            ('pmanage', PlanSettingsScreen.new),
                            ('planinvite', PlanInviteScreen.new),
                            ('planpending', PlanPendingScreen.new),
                            ('suggest', SuggestScreen.new),
                            ('suggested', SuggestedScreen.new),
                          ])
                        page(
                          path,
                          (context, state) =>
                              screen(state.uri.queryParameters['id'] ?? ''),
                        ),
                      page(
                        'planwho',
                        (context, state) => const PlanWhoScreen(),
                      ),
                      page(
                        'planpick',
                        (context, state) => const PlanPickScreen(),
                      ),
                      page(
                        'plantimes',
                        (context, state) => const PlanTimesScreen(),
                      ),
                      page('code', (context, state) => const CodeScreen()),
                      page(
                        'accept',
                        (context, state) => switch (state.extra) {
                          final Invitation invitation => AcceptScreen(
                            invitation,
                          ),
                          // Android closed the app meanwhile.
                          _ => const CodeScreen(),
                        },
                      ),
                      page('safe', (context, state) => const WhoSeesScreen()),
                      page(
                        'safereport',
                        (context, state) => ReportScreen(
                          space: state.uri.queryParameters['space'],
                          uid: state.uri.queryParameters['uid'],
                        ),
                      ),
                      page(
                        'childnew',
                        (context, state) => const ChildNewScreen(),
                      ),
                      page(
                        'childhome',
                        (context, state) => ChildHomeScreen(
                          state.uri.queryParameters['id'] ?? '',
                        ),
                      ),
                      page(
                        'childsteps',
                        (context, state) => ChildStepsScreen(
                          state.uri.queryParameters['id'] ?? '',
                        ),
                      ),
                      page(
                        'confirm',
                        (context, state) => ConfirmScreen(
                          state.uri.queryParameters['id'] ?? '',
                        ),
                      ),
                      page(
                        'share',
                        (context, state) => ShareScreen(
                          id: state.uri.queryParameters['id'],
                          routine: state.uri.queryParameters['routine'],
                        ),
                      ),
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
                        (context, state) => LicenceScreen(
                          state.uri.queryParameters['name'] ?? '',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ),
  );
  ref.onDispose(router.dispose);
  return router;
});

/// No update was ever sent for this day.
final _never = Day(1970, 1, 1);

Day? _dayOf(GoRouterState state) =>
    Day.tryParse(state.uri.queryParameters['day']);

int _slotOf(GoRouterState state) =>
    int.tryParse(state.uri.queryParameters['slot'] ?? '') ?? 0;
