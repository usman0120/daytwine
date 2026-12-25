import 'package:daytwine/app/l10n/app_localizations.dart';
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
    this.secret = false,
    this.isEmail = false,
    this.hints,
    this.lines = 1,
    this.enabled = true,
    this.focusNode,
    super.key,
  });

  final String label;
  final FocusNode? focusNode;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final int maxLength;
  final String? hint;
  final bool numeric;

  /// For a password.
  final bool secret;
  final bool isEmail;

  /// Lets a password manager fill it in.
  final List<String>? hints;

  /// Null grows with what is written.
  final int? lines;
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
            focusNode: focusNode,
            controller: controller,
            onChanged: onChanged,
            enabled: enabled,
            obscureText: secret,
            autofillHints: hints,
            autocorrect: !secret && !isEmail,
            enableSuggestions: !secret && !isEmail,
            maxLines: lines,
            keyboardType: isEmail
                ? TextInputType.emailAddress
                : numeric
                ? const TextInputType.numberWithOptions(decimal: true)
                : lines == 1
                ? TextInputType.text
                : TextInputType.multiline,
            textCapitalization: secret || isEmail
                ? TextCapitalization.none
                : TextCapitalization.sentences,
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
  const ChipRow(this.choices, {this.onCard = false, super.key});

  final List<ChipChoice> choices;

  /// They stand on a card, which already has the usual colour of a chip.
  final bool onCard;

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
              color: choice.selected
                  ? palette.primary
                  : onCard
                  ? palette.background
                  : palette.surface,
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

/// One row of a [RowGroup].
@immutable
class RowEntry {
  const RowEntry({
    required this.title,
    this.icon,
    this.dot,
    this.detail,
    this.value,
    this.onTap,
    this.danger = false,
    this.isInfo = false,
  }) : isOn = null,
       _isSwitch = false;

  /// A setting that is on or off.
  const RowEntry.toggle({
    required this.title,
    required bool this.isOn,
    this.icon,
    this.detail,
    this.onTap,
  }) : _isSwitch = true,
       dot = null,
       value = null,
       isInfo = false,
       danger = false;

  /// One of several things that can be picked.
  const RowEntry.check({
    required this.title,
    required bool this.isOn,
    this.icon,
    this.dot,
    this.detail,
    this.onTap,
  }) : _isSwitch = false,
       value = null,
       isInfo = false,
       danger = false;

  final AppIcon? icon;

  /// A colour in place of an icon.
  final Color? dot;
  final String title;
  final String? detail;

  /// What is chosen now, at the end of the row.
  final String? value;

  /// Null while there is nothing to open.
  final VoidCallback? onTap;

  /// For what cannot be undone.
  final bool danger;

  /// It opens nothing: it only tells something, or acts at once.
  final bool isInfo;
  final bool? isOn;
  final bool _isSwitch;
}

/// Rows on one card, each leading somewhere or switching something.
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
            _Row(row, isLast: i == rows.length - 1),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.row, {required this.isLast});

  final RowEntry row;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final sizes = context.sizes;
    final quiet = sizes.detail.copyWith(color: palette.quiet);
    // Large text leaves no room side by side.
    final isWide = MediaQuery.textScalerOf(context).scale(10) < 15;
    final value = row.value == null
        ? null
        : Text(
            row.value!,
            textAlign: isWide ? TextAlign.end : TextAlign.start,
            style: sizes.note.copyWith(color: palette.quiet),
          );
    return Semantics(
      button: row.isOn == null && (!row.isInfo || row.onTap != null),
      toggled: row._isSwitch ? row.isOn : null,
      checked: row._isSwitch ? null : row.isOn,
      enabled: row.isInfo && row.onTap == null ? null : row.onTap != null,
      child: InkWell(
        onTap: row.onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: isLast
              ? null
              : BoxDecoration(
                  border: Border(bottom: BorderSide(color: palette.empty)),
                ),
          child: Row(
            spacing: 14,
            children: [
              if (row.icon case final icon?)
                AppIconView(
                  icon,
                  colour: row.danger ? palette.danger : palette.primary,
                ),
              if (row.dot case final dot?)
                Container(
                  width: 14,
                  height: 30,
                  decoration: BoxDecoration(
                    color: dot,
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      row.title,
                      style: sizes.routine.copyWith(
                        fontSize: 16,
                        color: row.danger ? palette.danger : palette.text,
                      ),
                    ),
                    if (row.detail case final detail?)
                      Text(detail, style: quiet),
                    if (!isWide && value != null) value,
                  ],
                ),
              ),
              if (isWide && value != null)
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * 0.32,
                  ),
                  child: value,
                ),
              if (!row.isInfo)
                switch (row.isOn) {
                  null => DirectionalIcon(
                    AppIcon.forward,
                    colour: palette.quiet,
                    size: 20,
                  ),
                  final on when row._isSwitch => _Switch(isOn: on),
                  final on => _Check(isOn: on),
                },
            ],
          ),
        ),
      ),
    );
  }
}

class _Switch extends StatelessWidget {
  const _Switch({required this.isOn});

  final bool isOn;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 150),
    width: 50,
    height: 30,
    padding: const EdgeInsets.all(3),
    alignment: isOn
        ? AlignmentDirectional.centerEnd
        : AlignmentDirectional.centerStart,
    decoration: BoxDecoration(
      color: isOn ? context.palette.primary : context.palette.edge,
      borderRadius: BorderRadius.circular(15),
    ),
    child: const SizedBox.square(
      dimension: 24,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Color(0xFFFFFFFF),
          shape: BoxShape.circle,
        ),
      ),
    ),
  );
}

class _Check extends StatelessWidget {
  const _Check({required this.isOn});

  final bool isOn;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isOn ? palette.primary : null,
        border: Border.all(
          color: isOn ? palette.primary : palette.edge,
          width: 2.5,
        ),
      ),
      child: isOn
          ? AppIconView(
              AppIcon.tick,
              colour: palette.onPrimary,
              size: 16,
              stroke: 4,
            )
          : null,
    );
  }
}

/// A few choices side by side, one of them chosen.
class SegmentRow<T> extends StatelessWidget {
  const SegmentRow({
    required this.choices,
    required this.selected,
    required this.onSelect,
    super.key,
  });

  final List<(T, String)> choices;
  final T selected;
  final ValueChanged<T> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.empty,
        borderRadius: BorderRadius.circular(14),
      ),
      // The colour leaves 4 around each choice, and a tap there counts too.
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (value, label) in choices)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: value == selected,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onSelect(value),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      margin: const EdgeInsets.all(4),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 4,
                      ),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: value == selected ? palette.surface : null,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      // Words wrap, and a single long word becomes smaller.
                      child: label.contains(' ') && !_isShort(context, label)
                          ? _label(context, value, label)
                          : FittedBox(
                              fit: BoxFit.scaleDown,
                              child: _label(
                                context,
                                value,
                                _isShort(context, label)
                                    ? label.replaceAll(' ', '\n')
                                    : label,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// "30 days" gets one line for each word when the text is large.
  static bool _isShort(BuildContext context, String label) =>
      label.length <= 8 && MediaQuery.textScalerOf(context).scale(1) > 1.4;

  Widget _label(BuildContext context, T value, String label) => Text(
    label,
    textAlign: TextAlign.center,
    style: (value == selected ? context.sizes.smallButton : context.sizes.note)
        .copyWith(color: context.palette.text),
  );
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

/// A month, week or year with an arrow at each side.
class PeriodRow extends StatelessWidget {
  const PeriodRow({
    required this.label,
    required this.onEarlier,
    required this.onLater,
    super.key,
  });

  final String label;
  final VoidCallback? onEarlier;
  final VoidCallback? onLater;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final palette = context.palette;
    Widget arrow(AppIcon icon, String label, VoidCallback? onTap) => Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      child: InkResponse(
        onTap: onTap,
        child: SizedBox.square(
          dimension: Sizes.touchMin,
          child: Center(
            child: DirectionalIcon(
              icon,
              colour: onTap == null ? palette.edge : palette.text,
              size: 20,
            ),
          ),
        ),
      ),
    );
    return Row(
      children: [
        arrow(AppIcon.back, text.earlierPeriod, onEarlier),
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: context.sizes.smallButton.copyWith(color: palette.text),
          ),
        ),
        arrow(AppIcon.forward, text.laterPeriod, onLater),
      ],
    );
  }
}
