import 'package:daytwine/data/database/app_database.dart';
import 'package:daytwine/data/remote/account_store.dart';
import 'package:daytwine/data/remote/outbox.dart';

/// Why signing in did not work.
enum SignInProblem {
  offline,
  wrongPassword,
  weakPassword,
  badEmail,
  tooMany,
  notAvailable,

  /// The phone still holds the routines of another account.
  otherOwner,
  other,
}

class SignInException implements Exception {
  const SignInException(this.problem);

  final SignInProblem problem;

  @override
  String toString() => 'SignInException: ${problem.name}';
}

/// Someone the sign-in service knows.
typedef SignedIn = ({String uid, String email, String name, SignInWay way});

/// Signing in and out. The password goes to the service and is never kept.
abstract interface class SignIn {
  /// Whether signing in with Google was set up for this app.
  bool get hasGoogle;

  /// Null when the person closed the window.
  Future<SignedIn?> withGoogle();

  /// Makes an account, or opens the one that has this email.
  Future<SignedIn> withEmail(String email, String password);

  Future<void> sendPasswordMail(String email);

  /// Asks once more who it is, which deleting needs. False when the person
  /// closed the window.
  Future<bool> again({String? password});

  Future<void> signOut();

  /// Deletes the account itself.
  Future<void> delete();
}

/// Puts [person] on this phone. What is here becomes part of the account.
///
/// Someone else's routines are never sent into this account.
Future<void> takeAccount(AppDatabase db, SignedIn person) =>
    db.transaction(() async {
      final store = AccountStore(db);
      final owner = await readKey(db, AccountStore.ownerKey);
      if (owner != null && owner != person.uid) {
        throw const SignInException(SignInProblem.otherOwner);
      }
      if (owner == null) {
        await writeKey(db, AccountStore.ownerKey, person.uid);
        await writeKey(db, AccountStore.cursorsKey, null);
        await enqueueAll(db, settings: false);
      }
      final name = person.name.length > Account.nameLength
          ? person.name.substring(0, Account.nameLength)
          : person.name;
      await store.save(
        Account(
          uid: person.uid,
          way: person.way,
          email: person.email,
          name: name,
        ),
      );
    });

/// Forgets who is signed in. The routines stay, and still belong to that
/// account when it comes back.
Future<void> leaveAccount(AppDatabase db) =>
    writeKey(db, AccountStore.accountKey, null);
