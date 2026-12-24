import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The packs picked in the first-use screens. They are added at the end, so
/// going back and choosing again leaves nothing behind.
class PickedPacks extends Notifier<Set<String>> {
  @override
  Set<String> build() => {'care'};

  void toggle(String id) =>
      state = state.contains(id) ? ({...state}..remove(id)) : {...state, id};
}

final pickedPacksProvider = NotifierProvider<PickedPacks, Set<String>>(
  PickedPacks.new,
);
