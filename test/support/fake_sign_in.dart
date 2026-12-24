import 'package:daytwine/data/remote/account_store.dart';
import 'package:daytwine/data/remote/accounts.dart';

/// Sign-in in memory. Every email is its own account.
class FakeSignIn implements SignIn {
  final passwords = <String, String>{};
  final mails = <String>[];
  String? now;
  SignInProblem? problem;
  bool google = false;

  /// Whether the person goes through with Google's window.
  bool goesOn = true;

  void _check() {
    if (problem case final problem?) throw SignInException(problem);
  }

  static SignedIn _person(String email, SignInWay way) =>
      (uid: email.split('@').first, email: email, name: '', way: way);

  @override
  bool get hasGoogle => google;

  @override
  Future<SignedIn?> withGoogle() async {
    _check();
    if (!goesOn) return null;
    now = 'sara@example.com';
    return _person(now!, SignInWay.google);
  }

  @override
  Future<SignedIn> withEmail(String email, String password) async {
    _check();
    if (passwords.putIfAbsent(email, () => password) != password) {
      throw const SignInException(SignInProblem.wrongPassword);
    }
    now = email;
    return _person(email, SignInWay.email);
  }

  @override
  Future<void> sendPasswordMail(String email) async {
    _check();
    mails.add(email);
  }

  @override
  Future<bool> again({String? password}) async {
    _check();
    if (password != null && passwords[now] != password) {
      throw const SignInException(SignInProblem.wrongPassword);
    }
    return goesOn;
  }

  @override
  Future<void> signOut() async => now = null;

  @override
  Future<void> delete() async {
    _check();
    passwords.remove(now);
    now = null;
  }
}
