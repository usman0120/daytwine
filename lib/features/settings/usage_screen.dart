import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/data/remote/usage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

final FutureProvider<Map<String, ({int reads, int writes})>> _usageProvider =
    FutureProvider.autoDispose((ref) => readUsage(ref.watch(databaseProvider)));

/// What each day cost in the cloud. Only debug builds lead here.
class UsageScreen extends ConsumerWidget {
  const UsageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final usage = ref.watch(_usageProvider).value ?? const {};
    return AppPage(
      title: text.usageCounter,
      child: usage.isEmpty
          ? const SizedBox()
          : RowGroup([
              for (final day
                  in usage.keys.toList()..sort((a, b) => b.compareTo(a)))
                RowEntry(
                  title: day,
                  detail: text.usageOfDay(
                    usage[day]!.reads,
                    usage[day]!.writes,
                  ),
                  isInfo: true,
                ),
            ]),
    );
  }
}
