import 'dart:async';

import 'package:daytwine/data/remote/account_store.dart';
import 'package:daytwine/data/remote/accounts.dart';
import 'package:daytwine/data/remote/firebase_app.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Firebase behind [SignIn].
class FirebaseSignIn implements SignIn {
  FirebaseSignIn({required this._googleId});

  /// The web client of the project. Empty until Google sign-in is switched on
  /// in the Firebase console.
  final String _googleId;
  Future<void>? _google;

  FirebaseAuth get _auth => FirebaseAuth.instance;

  @override
  bool get hasGoogle => _googleId.isNotEmpty;

  Future<T> _ask<T>(Future<T> Function() ask) async {
    try {
      await startFirebase();
      return await ask().timeout(const Duration(seconds: 60));
    } on TimeoutException {
      throw const SignInException(SignInProblem.offline);
    } on FirebaseException catch (error) {
      throw SignInException(problemOf(error.code));
    }
  }

  static SignInProblem problemOf(String code) => switch (code) {
    'network-request-failed' => SignInProblem.offline,
    'wrong-password' ||
    'invalid-credential' ||
    'user-mismatch' ||
    'invalid-login-credentials' => SignInProblem.wrongPassword,
    'weak-password' ||
    'password-does-not-meet-requirements' => SignInProblem.weakPassword,
    'invalid-email' || 'missing-email' => SignInProblem.badEmail,
    'too-many-requests' || 'quota-exceeded' => SignInProblem.tooMany,
    'operation-not-allowed' => SignInProblem.notAvailable,
    _ => SignInProblem.other,
  };

  /// Null when the person closed Google's window. It has no time limit:
  /// choosing an account or typing its password can take a while.
  Future<AuthCredential?> _askGoogle() async {
    try {
      await (_google ??= GoogleSignIn.instance.initialize(
        serverClientId: _googleId,
      ));
    } on Object {
      // The next tap may try again.
      _google = null;
      throw const SignInException(SignInProblem.other);
    }
    try {
      final person = await GoogleSignIn.instance.authenticate();
      return GoogleAuthProvider.credential(
        idToken: person.authentication.idToken,
      );
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled ||
          error.code == GoogleSignInExceptionCode.interrupted) {
        return null;
      }
      throw const SignInException(SignInProblem.other);
    }
  }

  static SignedIn _person(UserCredential signedIn, SignInWay way) {
    final user = signedIn.user!;
    return (
      uid: user.uid,
      email: user.email ?? '',
      name: user.displayName ?? '',
      way: way,
    );
  }

  @override
  Future<SignedIn?> withGoogle() async {
    final google = await _askGoogle();
    return google == null
        ? null
        : await _ask(
            () async => _person(
              await _auth.signInWithCredential(google),
              SignInWay.google,
            ),
          );
  }

  @override
  Future<SignedIn> withEmail(String email, String password) => _ask(() async {
    UserCredential signedIn;
    try {
      signedIn = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (error) {
      if (error.code != 'email-already-in-use') rethrow;
      signedIn = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    }
    return _person(signedIn, SignInWay.email);
  });

  @override
  Future<void> sendPasswordMail(String email) =>
      _ask(() => _auth.sendPasswordResetEmail(email: email));

  @override
  Future<bool> again({String? password}) async {
    final google = password == null ? await _askGoogle() : null;
    if (password == null && google == null) return false;
    return await _ask(() async {
      final user = _auth.currentUser;
      if (user == null) throw const SignInException(SignInProblem.other);
      await user.reauthenticateWithCredential(
        google ??
            EmailAuthProvider.credential(
              email: user.email ?? '',
              password: password!,
            ),
      );
      return true;
    });
  }

  @override
  Future<void> signOut() => _ask(() async {
    await _auth.signOut();
    if (_google != null) await GoogleSignIn.instance.signOut();
  });

  @override
  Future<void> delete() => _ask(() async {
    await _auth.currentUser?.delete();
  });
}
