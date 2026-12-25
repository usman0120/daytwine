import 'package:daytwine/app/providers.dart';
import 'package:daytwine/data/database/app_database.dart' show RoutineRow;
import 'package:daytwine/data/inbox_store.dart';
import 'package:daytwine/data/people_store.dart';
import 'package:daytwine/data/update_store.dart';
import 'package:daytwine/features/child/child_day.dart';
import 'package:daytwine/features/people/people_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The routine that someone changed.
// The type of a family is long and says nothing new.
// ignore: specify_nonobvious_property_types
final newsRoutineProvider = StreamProvider.autoDispose
    .family<RoutineRow?, String>(
      (ref, id) => ref.watch(routineStoreProvider).watchRow(id),
    );

/// The update of [day] in [space], if it is on this phone.
DailyUpdate? updateIn(List<DailyUpdate>? updates, String space, String day) =>
    (updates ?? const <DailyUpdate>[])
        .where((u) => u.space == space && '${u.day}' == day)
        .firstOrNull;

/// The notifications that still have something to say. The bell counts these
/// and the page lists these, so both always agree.
// The generated type is long and says nothing new.
// ignore: specify_nonobvious_property_types
final newsProvider = Provider.autoDispose<List<InboxEntry>?>((ref) {
  final entries = ref.watch(inboxProvider).value;
  return entries == null
      ? null
      : [
          for (final entry in entries)
            if (_isAlive(ref, entry)) entry,
        ];
});

/// False once the plan has ended, or what it tells was answered or taken back.
bool _isAlive(Ref ref, InboxEntry entry) {
  if (entry.kind == InboxKind.recap) return true;
  final plan = (ref.watch(plansProvider).value ?? const <Plan>[])
      .where((p) => p.id == entry.spaceId)
      .firstOrNull;
  final about = entry.ref;
  if (plan == null || about == null) return false;
  DailyUpdate? update() =>
      updateIn(ref.watch(updatesProvider).value, plan.id, about);
  return switch (entry.kind) {
    InboxKind.recap || InboxKind.joined => true,
    InboxKind.update => update() != null,
    InboxKind.reply => update()?.replyOf(entry.id.split('/').last) != null,
    InboxKind.suggestion =>
      (ref.watch(suggestedProvider).value ?? const <RoutineRow>[]).any(
        (r) => r.id == about,
      ),
    InboxKind.changed =>
      ref.watch(newsRoutineProvider(about)).value?.changedBy != null,
    InboxKind.cheer => plan.members.any(
      (m) => m.uid == about && m.word != null,
    ),
    InboxKind.confirm =>
      (ref.watch(childDayProvider(plan.id))?.waiting ?? 0) > 0,
  };
}
