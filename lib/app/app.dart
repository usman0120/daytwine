import 'package:daytwine/app/appearance.dart';
import 'package:daytwine/app/day_keeper.dart';
import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/lock_keeper.dart';
import 'package:daytwine/app/reminders/reminder_keeper.dart';
import 'package:daytwine/app/router.dart';
import 'package:daytwine/app/sync_keeper.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class DaytwineApp extends ConsumerWidget {
  const DaytwineApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = ref.watch(appearanceProvider);
    return MaterialApp.router(
      title: 'Daytwine',
      debugShowCheckedModeBanner: false,
      routerConfig: ref.watch(routerProvider),
      locale: look.locale,
      supportedLocales: AppText.supportedLocales,
      localizationsDelegates: const [
        AppText.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      themeMode: look.mode,
      // A new theme shows at once, with no fade (X1).
      themeAnimationDuration: Duration.zero,
      theme: buildTheme(brightness: Brightness.light, accent: look.accent),
      darkTheme: buildTheme(brightness: Brightness.dark, accent: look.accent),
      // Line heights depend on the script, which is known only down here.
      builder: (context, child) => Theme(
        data: buildTheme(
          brightness: Theme.of(context).brightness,
          accent: look.accent,
          locale: Localizations.localeOf(context),
        ),
        // Clock and battery follow the theme, unless a screen draws a sky.
        child: AnnotatedRegion(
          value: Theme.of(context).brightness == Brightness.dark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark,
          child: _OwnMedia(
            child: ReminderKeeper(
              child: SyncKeeper(
                child: DayKeeper(child: LockKeeper(child: child!)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The phone's own settings with the person's choices for this app on top.
class _OwnMedia extends ConsumerWidget {
  const _OwnMedia({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = ref.watch(appearanceProvider);
    final phone = MediaQuery.of(context);
    return MediaQuery(
      data: phone.copyWith(
        textScaler: look.largerText ? LargerText(phone.textScaler) : null,
        disableAnimations: look.lessMotion || phone.disableAnimations,
        alwaysUse24HourFormat: look.use24Hours,
      ),
      child: child,
    );
  }
}
