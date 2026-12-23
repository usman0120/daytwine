import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/features/today/widgets/day_line.dart';
import 'package:daytwine/features/today/widgets/routine_row.dart';
import 'package:material_ui/material_ui.dart';

/// Phase 0 only: shows the day line on a phone. The Today screen replaces it.
class DayLinePreview extends StatefulWidget {
  const DayLinePreview({super.key});

  @override
  State<DayLinePreview> createState() => _DayLinePreviewState();
}

class _DayLinePreviewState extends State<DayLinePreview> {
  static const _target = 10;
  bool _fajr = true;
  int _glasses = 6;

  void _addGlass() =>
      setState(() => _glasses = _glasses >= _target ? 0 : _glasses + 1);

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final waterDone = _glasses >= _target;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: DayLine(
            rows: [
              RoutineRow(
                title: text.fajr,
                detail: _fajr ? text.done2 : text.stillOpen,
                colour: RoutineColour.indigo,
                mark: _fajr ? RowMark.done : RowMark.open,
                onToggle: () => setState(() => _fajr = !_fajr),
                onOpen: () {},
              ),
              RoutineRow(
                title: text.water,
                detail: text.ofGlasses(_glasses, _target),
                colour: RoutineColour.leaf,
                mark: waterDone ? RowMark.done : RowMark.open,
                actionLabel: waterDone ? null : '+1',
                onAction: _addGlass,
                onToggle: _addGlass,
                onOpen: () {},
              ),
              RoutineRow(
                title: text.study,
                detail: text.excused,
                colour: RoutineColour.plum,
                mark: RowMark.excused,
                onToggle: () {},
                onOpen: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}
