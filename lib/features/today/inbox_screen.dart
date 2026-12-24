import 'dart:async';

import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/theme/theme.dart';
import 'package:daytwine/app/theme/tokens.dart';
import 'package:daytwine/app/widgets/app_icon.dart';
import 'package:daytwine/app/widgets/app_page.dart';
import 'package:daytwine/app/widgets/form_parts.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/data/inbox_store.dart';
import 'package:daytwine/domain/local_time.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Updates, replies, suggestions and the week (`inbox`).
class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key});

  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen> {
  /// What was new when it was first seen here. It stays under "New" until the
  /// page is left.
  final _fresh = <String>{};

  @override
  void initState() {
    super.initState();
    ref.listenManual(inboxProvider, fireImmediately: true, (_, entries) {
      final fresh = [
        for (final entry in entries.value ?? const <InboxEntry>[])
          if (entry.isNew) entry.id,
      ];
      if (fresh.isEmpty) return;
      _fresh.addAll(fresh);
      unawaited(
        Future.microtask(() => ref.read(inboxStoreProvider).markRead()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final entries = ref.watch(inboxProvider).value;
    final (fresh, earlier) = (<RowEntry>[], <RowEntry>[]);
    for (final entry in entries ?? const <InboxEntry>[]) {
      final row = _row(text, entry);
      if (row != null) (_fresh.contains(entry.id) ? fresh : earlier).add(row);
    }
    return AppPage(
      title: text.notifications,
      child: entries == null
          ? const SizedBox.shrink()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Sizes.gap,
              children: [
                if (fresh.isEmpty && earlier.isEmpty) ...[
                  Text(
                    text.nothingNew,
                    style: context.sizes.bigSentence.copyWith(
                      color: context.palette.text,
                    ),
                  ),
                  Text(
                    text.nothingNewWhy,
                    style: context.sizes.body.copyWith(
                      color: context.palette.quiet,
                    ),
                  ),
                ],
                if (fresh.isNotEmpty) ...[
                  SectionTitle(text.newOnes),
                  RowGroup(fresh),
                ],
                if (earlier.isNotEmpty) ...[
                  SectionTitle(text.earlier),
                  RowGroup(earlier),
                ],
              ],
            ),
    );
  }

  RowEntry? _row(AppText text, InboxEntry entry) => switch (entry.kind) {
    InboxKind.recap => RowEntry(
      icon: AppIcon.chart,
      title: text.yourWeekIsReady,
      detail: text.seeHowItWent,
      value: _when(text, entry.at),
      onTap: () => context.push('/calendar/recap?from=${entry.ref}'),
    ),
    _ => null,
  };

  /// Such as "2 min", "3 hours", "Yesterday", "Sunday" or a date.
  String _when(AppText text, DateTime at) {
    final passed = ref.watch(nowProvider).difference(at);
    if (passed.inMinutes < 1) return text.justNow;
    if (passed.inHours < 1) return text.minutesAgo(passed.inMinutes);
    final today = ref.watch(todayProvider);
    final day = dayAt(
      at,
      ref.watch(phoneZoneProvider),
      dayEndsAt: ref.watch(dayEndsAtProvider),
    );
    return switch (today.daysSince(day)) {
      <= 0 => text.hoursAgo(passed.inHours),
      1 => text.yesterday,
      < 7 => fullWeekdayText(text, day),
      _ => dateText(text, day, withYear: false),
    };
  }
}
