import 'package:daytwine/app/providers.dart';
import 'package:daytwine/data/people_store.dart';
import 'package:daytwine/data/remote/sharing.dart';
import 'package:daytwine/domain/pack.dart';
import 'package:daytwine/domain/routine_draft.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meta/meta.dart';

enum Relation { parent, partner, sibling, friend, relative }

/// One routine of a plan that is being made.
@immutable
class PlanItem {
  const PlanItem({required this.key, required this.routine, this.id});

  /// The key of its pack, or an own one for what the person wrote.
  final String key;
  final PlannedRoutine routine;

  /// Set when it is in the plan already.
  final String? id;

  PlanItem withDraft(RoutineDraft draft) => PlanItem(
    key: key,
    id: id,
    routine: (draft: draft, pack: routine.pack, faith: routine.faith),
  );
}

/// A plan while it is being made (S1). It is lost when the app closes, and
/// nothing is sent before "Make the invite".
@immutable
class PlanDraft {
  const PlanDraft({
    this.name = '',
    this.relation = Relation.parent,
    this.isForBoth = false,
    this.items = const [],
    this.pack,
    this.space,
  });

  final String name;

  /// Only chooses which pack is shown first. It is not saved.
  final Relation relation;
  final bool isForBoth;
  final List<PlanItem> items;

  /// The pack on the screen, or null for the first one.
  final String? pack;

  /// A plan that waits for an answer and is being changed.
  final String? space;

  String get shownPack =>
      pack ?? (relation == Relation.parent ? 'parent' : 'care');

  PlanItem? item(String key) => items.where((i) => i.key == key).firstOrNull;

  PlanDraft copyWith({
    String? name,
    Relation? relation,
    bool? isForBoth,
    List<PlanItem>? items,
    String? pack,
  }) => PlanDraft(
    name: name ?? this.name,
    relation: relation ?? this.relation,
    isForBoth: isForBoth ?? this.isForBoth,
    items: items ?? this.items,
    pack: pack ?? this.pack,
    space: space,
  );
}

class PlanDraftNotifier extends Notifier<PlanDraft> {
  @override
  PlanDraft build() => const PlanDraft();

  void start() => state = const PlanDraft();

  void change(PlanDraft Function(PlanDraft now) change) =>
      state = change(state);

  void put(PlanItem item) => change(
    (now) => now.copyWith(
      items: now.item(item.key) == null
          ? [...now.items, item]
          : [
              for (final i in now.items)
                if (i.key == item.key) item else i,
            ],
    ),
  );

  void remove(String key) => change(
    (now) => now.copyWith(
      items: [
        for (final item in now.items)
          if (item.key != key) item,
      ],
    ),
  );

  void toggle(PackRoutine routine) => state.item(routine.key) == null
      ? put(
          PlanItem(
            key: routine.key,
            routine: (
              draft: routine.draft(ref.read(todayProvider)),
              pack: routine.key,
              faith: routine.faith,
            ),
          ),
        )
      : remove(routine.key);

  /// Takes a plan that nobody accepted yet, to change it.
  Future<void> open(Plan plan) async {
    final store = ref.read(routineStoreProvider);
    final today = ref.read(todayProvider);
    final items = <PlanItem>[];
    for (final id in await store.ofPlan(plan.id, status: 'proposed')) {
      final saved = await store.read(id, today: today);
      final row = await store.row(id);
      items.add(
        PlanItem(
          key: row.pack ?? id,
          id: id,
          routine: (draft: saved.draft, pack: row.pack, faith: row.prayer),
        ),
      );
    }
    state = PlanDraft(
      name: plan.name,
      isForBoth: plan.pairId != null,
      items: items,
      space: plan.id,
    );
  }
}

final planDraftProvider = NotifierProvider<PlanDraftNotifier, PlanDraft>(
  PlanDraftNotifier.new,
);
