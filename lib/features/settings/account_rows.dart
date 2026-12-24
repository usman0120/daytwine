import 'package:daytwine/app/l10n/app_localizations.dart';
import 'package:daytwine/app/providers.dart';
import 'package:daytwine/app/words.dart';
import 'package:daytwine/data/remote/account_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const SyncState _nothing = (
  at: null,
  isWaiting: false,
  refused: 0,
  isSignedOut: false,
);

SyncState _state(WidgetRef ref) =>
    ref.watch(syncStateProvider).value ?? _nothing;

String? _ago(AppText text, WidgetRef ref) => switch (_state(ref).at) {
  null => null,
  final at => agoText(text, ref.watch(nowProvider).difference(at)),
};

/// Under the name on the Settings tab.
String signedInText(AppText text, WidgetRef ref, Account account) {
  if (!account.isSyncOn) return text.signedInSyncOff;
  if (_state(ref).isSignedOut) return text.signInAgain;
  final ago = _ago(text, ref);
  return ago == null ? text.signedInNotBackedUp : text.signedInBackedUp(ago);
}

/// Under the sync switch.
String lastSyncText(AppText text, WidgetRef ref, Account account) {
  if (!account.isSyncOn) return text.syncIsOff;
  if (_state(ref).isSignedOut) return text.signInAgain;
  final ago = _ago(text, ref);
  return ago == null ? text.notSyncedYet : text.lastSynced(ago);
}

/// Under "Sync now".
String waitingText(AppText text, WidgetRef ref) {
  final state = _state(ref);
  if (state.refused > 0) return text.changesRefused(state.refused);
  return state.isWaiting ? text.changesWaiting : text.everythingIsUpToDate;
}
