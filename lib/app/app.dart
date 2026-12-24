import 'package:daytwine/app/appearance.dart';
import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/reminders/reminder_keeper.dart';
import 'package:daytwine/app/router.dart';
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
          child: ReminderKeeper(child: child!),
        ),
      ),
    );
  }
}
