import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:material_ui/material_ui.dart';

/// One helpful sentence on a tinted background.
class NoteBox extends StatelessWidget {
  const NoteBox({required this.icon, required this.text, super.key});

  final AppIcon icon;
  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.palette.tint,
      borderRadius: BorderRadius.circular(Sizes.buttonRadius),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppIconView(
            icon,
            colour: context.palette.primary,
            size: 22,
            stroke: 2.2,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: context.sizes.note.copyWith(color: context.palette.text),
            ),
          ),
        ],
      ),
    ),
  );
}
