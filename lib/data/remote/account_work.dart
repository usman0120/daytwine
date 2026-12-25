import 'dart:async';

import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/people_store.dart';
import 'package:daytwine/data/remote/account_store.dart';
import 'package:daytwine/data/remote/accounts.dart';
import 'package:daytwine/data/remote/cloud.dart';
import 'package:daytwine/data/remote/outbox.dart';
import 'package:daytwine/data/remote/sync.dart';

/// What a person can do with an account (X3).
class AccountWork {
  const AccountWork(this._db, {required this._signIn, required this._sync});

  final AppDatabase _db;
  final SignIn _signIn;
  final Sync _sync;

  AccountStore get _store => AccountStore(_db);

  bool get hasGoogle => _signIn.hasGoogle;

  /// False when the person closed Google's window.
  Future<bool> withGoogle() async => await _take(await _signIn.withGoogle());

  Future<void> withEmail(String email, String password) async =>
      await _take(await _signIn.withEmail(email.trim(), password));

  Future<bool> _take(SignedIn? person) async {
    if (person == null) return false;
    try {
      await takeAccount(_db, person);
    } on SignInException {
      // Otherwise the phone would stay signed in without saying so.
      await _signIn.signOut();
      rethrow;
    }
    return true;
  }

  Future<void> sendPasswordMail(String email) =>
      _signIn.sendPasswordMail(email.trim());

  Future<void> rename(String name) => _db.transaction(() async {
    await _store.change((now) => now.copyWith(name: name));
    if (!await isWaiting(_db, 'private/name')) {
      await enqueue(_db, 'private/name');
    }
    await enqueueAbout(_db);
  });

  Future<void> setSync({required bool isOn}) =>
      _store.change((now) => now.copyWith(isSyncOn: isOn));

  /// Sends what waits, but does not make the person wait for a bad line.
  Future<void> sendLast() async {
    try {
      await _sync
          .run(pull: false, force: true)
          .timeout(const Duration(seconds: 8));
    } on TimeoutException {
      return;
    }
  }

  Future<bool> hasUnsent() async =>
      await (_db.select(_db.outbox)..limit(1)).getSingleOrNull() != null;

  /// The routines stay on this phone.
  Future<void> leave() async {
    await sendLast();
    await leaveAccount(_db);
    await _signIn.signOut();
  }

  /// Deletes the account and everything of it in the cloud. False when the
  /// person did not confirm. What is on this phone is for the caller to clear.
  Future<bool> delete({String? password}) => _sync.alone(() async {
    final account = await _store.read();
    if (account == null) return false;
    // Who it is comes first: after that nothing may stop half way.
    if (!await _signIn.again(password: password)) return false;
    try {
      await _sync.deleteAll(account.uid);
      await _signIn.delete();
    } on Exception catch (error) {
      // The account still exists, so what is gone goes up again.
      await enqueueAll(_db);
      await writeKey(_db, AccountStore.cursorsKey, null);
      if (error is CloudException) {
        throw const SignInException(SignInProblem.offline);
      }
      rethrow;
    }
    await leaveAccount(_db);
    return true;
  });
}
