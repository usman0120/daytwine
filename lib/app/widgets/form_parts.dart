import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// A heading inside a page or sheet.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: context.sizes.section.copyWith(color: context.palette.text),
      ),
    ),
  );
}

/// A text box with its label above it.
class AppField extends StatelessWidget {
  const AppField({
    required this.label,
    required this.controller,
    required this.onChanged,
    required this.maxLength,
    this.hint,
    this.numeric = false,
    this.enabled = true,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final int maxLength;
  final String? hint;
  final bool numeric;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    OutlineInputBorder border(Color colour) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: colour, width: 2),
    );
    final input = context.sizes.input;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text(
            label,
            style: context.sizes.detail.copyWith(color: palette.quiet),
          ),
        ),
        const SizedBox(height: 6),
        Semantics(
          label: label,
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            enabled: enabled,
            keyboardType: numeric
                ? const TextInputType.numberWithOptions(decimal: true)
                : TextInputType.text,
            textCapitalization: TextCapitalization.sentences,
            inputFormatters: [
              LengthLimitingTextInputFormatter(maxLength),
              if (numeric) FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
            ],
            style: input.copyWith(
              color: enabled ? palette.text : palette.quiet,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: palette.surface,
              hintText: hint,
              hintStyle: input.copyWith(color: palette.quiet),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              enabledBorder: border(palette.edge),
              disabledBorder: border(palette.empty),
              focusedBorder: border(palette.primary),
            ),
          ),
        ),
      ],
    );
  }
}

typedef ChipChoice = ({String label, bool selected, VoidCallback? onTap});

/// Round choices that wrap onto more lines.
class ChipRow extends StatelessWidget {
  const ChipRow(this.choices, {super.key});

  final List<ChipChoice> choices;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final choice in choices)
          Semantics(
            button: true,
            selected: choice.selected,
            enabled: choice.onTap != null,
            child: Material(
              color: choice.selected ? palette.primary : palette.surface,
              borderRadius: BorderRadius.circular(24),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: choice.onTap,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: Sizes.touchMin,
                    minWidth: Sizes.touchMin,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    child: Center(
                      widthFactor: 1,
                      heightFactor: 1,
                      child: Text(
                        choice.label,
                        style: context.sizes.chip.copyWith(
                          color: choice.selected
                              ? palette.onPrimary
                              : choice.onTap == null
                              ? palette.quiet
                              : palette.text,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

typedef RowEntry = ({
  AppIcon icon,
  String title,
  String? detail,

  /// Null while there is nothing to open.
  VoidCallback? onTap,
});

/// Rows on one card, each leading somewhere.
class RowGroup extends StatelessWidget {
  const RowGroup(this.rows, {super.key});

  final List<RowEntry> rows;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: palette.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, row) in rows.indexed)
            Semantics(
              button: true,
              enabled: row.onTap != null,
              child: InkWell(
                onTap: row.onTap,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 60),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 9,
                  ),
                  decoration: i == rows.length - 1
                      ? null
                      : BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: palette.empty),
                          ),
                        ),
                  child: Row(
                    spacing: 14,
                    children: [
                      AppIconView(row.icon, colour: palette.primary),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              row.title,
                              style: context.sizes.routine.copyWith(
                                fontSize: 16,
                                color: palette.text,
                              ),
                            ),
                            if (row.detail case final detail?)
                              Text(
                                detail,
                                style: context.sizes.detail.copyWith(
                                  color: palette.quiet,
                                ),
                              ),
                          ],
                        ),
                      ),
                      DirectionalIcon(
                        AppIcon.forward,
                        colour: palette.quiet,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// An arrow that turns around in right-to-left languages.
class DirectionalIcon extends StatelessWidget {
  const DirectionalIcon(
    this.icon, {
    required this.colour,
    this.size = 24,
    super.key,
  });

  final AppIcon icon;
  final Color colour;
  final double size;

  @override
  Widget build(BuildContext context) => Transform.flip(
    flipX: Directionality.of(context) == TextDirection.rtl,
    child: AppIconView(icon, colour: colour, size: size),
  );
}
