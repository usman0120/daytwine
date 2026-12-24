import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/data/day_log.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:material_ui/material_ui.dart';

/// The steps in order, each with a button to remove it.
class StepList extends StatefulWidget {
  const StepList({required this.steps, required this.onChanged, super.key});

  final List<DraftStep> steps;
  final ValueChanged<List<DraftStep>> onChanged;

  @override
  State<StepList> createState() => _StepListState();
}

class _StepListState extends State<StepList> {
  late final List<(String, TextEditingController)> _lines = [
    for (final step in widget.steps)
      (step.id, TextEditingController(text: step.title)),
  ];

  @override
  void initState() {
    super.initState();
    if (_lines.isEmpty) _lines.add((newId(), TextEditingController()));
  }

  @override
  void dispose() {
    for (final (_, line) in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  void _tell() => widget.onChanged([
    for (final (id, line) in _lines) (id: id, title: line.text),
  ]);

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Sizes.gap,
      children: [
        for (final (i, (id, line)) in _lines.indexed)
          Row(
            key: ValueKey(id),
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 8,
            children: [
              Expanded(
                child: AppField(
                  label: text.stepNumber(i + 1),
                  controller: line,
                  maxLength: RoutineDraft.maxNameLength,
                  onChanged: (_) => _tell(),
                ),
              ),
              Semantics(
                button: true,
                label: text.removeName(text.stepNumber(i + 1)),
                child: InkResponse(
                  onTap: _lines.length == 1
                      ? null
                      : () {
                          setState(() => _lines.removeAt(i));
                          _tell();
                          // Its text box is still on screen until then.
                          WidgetsBinding.instance.addPostFrameCallback(
                            (_) => line.dispose(),
                          );
                        },
                  child: SizedBox.square(
                    dimension: Sizes.touchMin + 4,
                    child: Center(
                      child: AppIconView(
                        AppIcon.cross,
                        colour: _lines.length == 1
                            ? context.palette.empty
                            : context.palette.quiet,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        if (_lines.length < RoutineDraft.maxSteps)
          OutlineWideButton(
            label: text.addAStep,
            onTap: () =>
                setState(() => _lines.add((newId(), TextEditingController()))),
          ),
      ],
    );
  }
}
