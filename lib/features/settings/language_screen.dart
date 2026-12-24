import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/app_sheet.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/note_box.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/domain/app_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Language, first weekday, clock and the end of the day (`langs`, X2).
class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final settings = ref.watch(currentSettingsProvider);
    final use24Hours = MediaQuery.alwaysUse24HourFormatOf(context);
    final zone = ref.watch(zoneNameProvider).value;
    void change(AppSettings Function(AppSettings now) change) =>
        unawaited(ref.read(settingsStoreProvider).change(change));
    final weekdays = {
      DateTime.saturday: text.saturday,
      DateTime.sunday: text.sunday,
      DateTime.monday: text.monday,
    };
    String end(int minutes) => minutes == 0
        ? text.midnight
        : clockText(
            MaterialLocalizations.of(context),
            minutes,
            use24Hours: use24Hours,
          );
    return AppPage(
      title: text.languageAndRegion,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          SectionTitle(text.language),
          SegmentRow(
            // Each language in its own words.
            choices: [('en', text.languageEnglish), ('ur', text.languageUrdu)],
            selected: text.localeName,
            onSelect: (code) => change((s) => s.copyWith(language: code)),
          ),
          Text(
            text.moreLanguagesWillComeLaterTellUs,
            style: context.sizes.body.copyWith(color: context.palette.quiet),
          ),
          SectionTitle(text.datesAndTime),
          RowGroup([
            RowEntry(
              icon: AppIcon.globe,
              title: text.timeZone,
              detail: zone == null
                  ? ''
                  : text.zoneFollowsPhone(
                      zone.split('/').last.replaceAll('_', ' '),
                    ),
              isInfo: true,
            ),
            RowEntry(
              icon: AppIcon.calendar,
              title: text.weekStartsOn,
              value: weekdays[settings.firstWeekday],
              onTap: () => _choose(
                context,
                title: text.weekStartsOn,
                choices: [
                  for (final MapEntry(key: day, value: name)
                      in weekdays.entries)
                    (day, name),
                ],
                chosen: settings.firstWeekday,
                onSave: (day) => change((s) => s.copyWith(firstWeekday: day)),
              ),
            ),
            RowEntry(
              icon: AppIcon.clock,
              title: text.timeFormat,
              value: use24Hours ? text.hours24 : text.hours12,
              onTap: () => change((s) => s.copyWith(use24Hours: !use24Hours)),
            ),
            RowEntry(
              icon: AppIcon.moon,
              title: text.myDayEndsAt,
              detail: text.forPeopleWhoSleepLate,
              value: end(settings.dayEndsAt),
              onTap: () => _choose(
                context,
                title: text.myDayEndsAt,
                hint: text.dayEndsLater,
                choices: [
                  for (
                    var minutes = 0;
                    minutes <= AppSettings.latestDayEnd;
                    minutes += 60
                  )
                    (minutes, end(minutes)),
                ],
                chosen: settings.dayEndsAt,
                onSave: (minutes) =>
                    change((s) => s.copyWith(dayEndsAt: minutes)),
              ),
            ),
          ]),
          NoteBox(
            icon: AppIcon.globe,
            text: text.whenYouTravelYourRoutinesFollowYour,
          ),
        ],
      ),
    );
  }
}

Future<void> _choose(
  BuildContext context, {
  required String title,
  required List<(int, String)> choices,
  required int chosen,
  required ValueChanged<int> onSave,
  String? hint,
}) {
  var picked = chosen;
  return showAppSheet<void>(
    context,
    title: title,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          if (hint != null)
            Text(
              hint,
              style: context.sizes.body.copyWith(color: context.palette.quiet),
            ),
          RowGroup([
            for (final (value, name) in choices)
              RowEntry.check(
                title: name,
                isOn: value == picked,
                onTap: () => setState(() => picked = value),
              ),
          ]),
          FilledWideButton(
            label: AppText.of(context).save,
            onTap: () {
              onSave(picked);
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    ),
  );
}
