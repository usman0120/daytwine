import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/words.dart';
import 'package:material_ui/material_ui.dart';

/// A number to type, with buttons for a little less or more.
class NumberBox extends StatefulWidget {
  const NumberBox({
    required this.label,
    required this.value,
    required this.max,
    required this.onChanged,
    super.key,
  });

  final String label;
  final double value;
  final double max;

  /// Gives 0 while the text is not a possible number.
  final ValueChanged<double> onChanged;

  @override
  State<NumberBox> createState() => _NumberBoxState();
}

class _NumberBoxState extends State<NumberBox> {
  final _typed = TextEditingController();
  double? _shown;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _show();
  }

  @override
  void didUpdateWidget(NumberBox old) {
    super.didUpdateWidget(old);
    _show();
  }

  /// Leaves the text alone while the person is typing it.
  void _show() {
    if (widget.value == _shown) return;
    _shown = widget.value;
    _typed.text = numberText(AppText.of(context), widget.value);
  }

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  void _type(String text) {
    final number = double.tryParse(text.replaceAll(',', ''));
    final possible = number != null && number > 0 && number <= widget.max;
    _shown = possible ? number : 0;
    widget.onChanged(_shown!);
  }

  void _step(int direction) {
    final value = widget.value;
    final size = switch (direction < 0 ? value - 1 : value) {
      < 20 => 1,
      < 100 => 5,
      < 1000 => 50,
      _ => 250,
    };
    // Never below 1.
    widget.onChanged((value + direction * size).clamp(1, widget.max));
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 8,
      children: [
        Expanded(
          child: AppField(
            label: widget.label,
            controller: _typed,
            onChanged: _type,
            maxLength: 9,
            numeric: true,
          ),
        ),
        _StepButton(
          icon: AppIcon.minus,
          label: '${widget.label}: ${text.oneLess}',
          onTap: widget.value > 1 ? () => _step(-1) : null,
        ),
        _StepButton(
          icon: AppIcon.plus,
          label: '${widget.label}: ${text.oneMore}',
          onTap: widget.value < widget.max ? () => _step(1) : null,
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final AppIcon icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      child: Material(
        color: palette.surface,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox.square(
            dimension: Sizes.touchMin + 4,
            child: Center(
              child: AppIconView(
                icon,
                colour: onTap == null ? palette.edge : palette.primary,
                size: 20,
                stroke: 2.6,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
