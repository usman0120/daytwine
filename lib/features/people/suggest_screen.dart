import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/widgets/notice.dart';
import 'package:daytwine/app/widgets/wide_button.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:daytwine/features/people/people_providers.dart';
import 'package:daytwine/features/people/widgets.dart';
import 'package:daytwine/features/routine/draft_sentence.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// A new routine for someone, which waits for their yes (`suggest`, S3).
class SuggestScreen extends ConsumerStatefulWidget {
  const SuggestScreen(this.id, {super.key});

  final String id;

  @override
  ConsumerState<SuggestScreen> createState() => _SuggestScreenState();
}

class _SuggestScreenState extends ConsumerState<SuggestScreen> {
  static const _maxWhy = 140;
  final _name = TextEditingController();
  final _why = TextEditingController();
  late RoutineDraft _draft = RoutineDraft(
    start: ref.read(theirClockProvider(widget.id)).today,
  );
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _why.dispose();
    super.dispose();
  }

  void _named(String name, {bool isTyped = false}) {
    if (!isTyped) _name.text = name;
    setState(() => _draft = _draft.copyWith(name: name));
  }

  Future<void> _send(String to) async {
    setState(() => _busy = true);
    final text = AppText.of(context);
    await ref
        .read(routineStoreProvider)
        .add(
          _draft,
          space: widget.id,
          isProposed: true,
          why: _why.text.trim().isEmpty ? null : _why.text.trim(),
        );
    if (!mounted) return;
    showNotice(context, text.suggestionSent(to));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final plan = ref.watch(planProvider(widget.id));
    if (plan == null) {
      return AppPage(title: '', child: Quiet(text.planIsGone));
    }
    return AppPage(
      title: text.suggestARoutine,
      subtitle: text.nameDecides(plan.name),
      buttons: [
        FilledWideButton(
          label: text.sendSuggestion,
          onTap: _draft.isComplete && !_busy ? () => _send(plan.name) : null,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Sizes.gap,
        children: [
          AppField(
            label: text.routine,
            controller: _name,
            hint: text.stretch,
            maxLength: RoutineDraft.maxNameLength,
            onChanged: (typed) => _named(typed, isTyped: true),
          ),
          ChipRow([
            for (final name in [
              text.stretch,
              text.fruit,
              text.callAFriend,
              text.callHome,
            ])
              (
                label: name,
                selected: name == _draft.name,
                onTap: () => _named(name),
              ),
          ]),
          DraftSentence(
            draft: _draft,
            today: _draft.start,
            onChanged: (next) => setState(() => _draft = next),
          ),
          AppField(
            label: text.whyOptional,
            controller: _why,
            maxLength: _maxWhy,
            lines: null,
            onChanged: (_) {},
          ),
        ],
      ),
    );
  }
}
