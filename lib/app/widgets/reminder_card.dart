import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:material_ui/material_ui.dart';

/// A picture of a reminder as the phone shows it. Nothing on it can be tapped.
class ReminderCard extends StatelessWidget {
  const ReminderCard({
    required this.title,
    required this.detail,
    required this.buttons,
    super.key,
  });

  final String title;
  final String detail;
  final List<String> buttons;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final sizes = context.sizes;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            Text(
              AppText.of(context).daytwineNow,
              style: sizes.detail.copyWith(fontSize: 13, color: palette.quiet),
            ),
            Text(
              title,
              style: sizes.routine.copyWith(fontSize: 16, color: palette.text),
            ),
            Text(detail, style: sizes.note.copyWith(color: palette.quiet)),
            const SizedBox(height: 4),
            Wrap(
              spacing: 20,
              children: [
                for (final button in buttons)
                  Text(
                    button,
                    textDirection: button.startsWith('+')
                        ? TextDirection.ltr
                        : null,
                    style: sizes.routine.copyWith(
                      fontSize: 15,
                      color: palette.primary,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
