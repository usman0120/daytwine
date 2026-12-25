import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:daytwine/data/remote/cloud.dart';
import 'package:daytwine/data/remote/firebase_app.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Firestore behind [Cloud].
class FirestoreCloud implements Cloud {
  const FirestoreCloud();

  static const _patience = Duration(seconds: 30);

  FirebaseFirestore get _store => FirebaseFirestore.instance;

  Future<T> _ask<T>(Future<T> Function() ask) async {
    try {
      await startFirebase();
      if (FirebaseAuth.instance.currentUser == null) {
        throw const CloudException(CloudProblem.signedOut);
      }
      return await ask().timeout(_patience);
    } on TimeoutException {
      throw const CloudException(CloudProblem.offline);
    } on FirebaseException catch (error) {
      throw CloudException(problemOf(error.code));
    }
  }

  static CloudProblem problemOf(String code) => switch (code) {
    'permission-denied' ||
    'invalid-argument' ||
    'not-found' ||
    'failed-precondition' ||
    'out-of-range' => CloudProblem.refused,
    'unauthenticated' ||
    'user-disabled' ||
    'user-not-found' ||
    'user-token-expired' => CloudProblem.signedOut,
    // Also when the free daily amount is used up.
    _ => CloudProblem.offline,
  };

  static const _fresh = GetOptions(source: Source.server);

  @override
  Future<CloudDoc?> read(String path) =>
      _ask(() async => _doc(await _store.doc(path).get(_fresh)));

  @override
  Future<List<CloudDoc>> spacesOf(String uid, {DateTime? after}) => _list(
    () => _store.collection('spaces').where('memberIds', arrayContains: uid),
    after,
  );

  @override
  Future<List<String>> invitesOf(String uid) => _ask(() async {
    final found = await _store
        .collection('invites')
        .where('createdBy', isEqualTo: uid)
        .get(_fresh);
    return [for (final doc in found.docs) doc.reference.path];
  });

  @override
  Future<List<CloudDoc>> changed(String collection, {DateTime? after}) =>
      _list(() => _store.collection(collection), after);

  Future<List<CloudDoc>> _list(
    Query<Map<String, dynamic>> Function() from,
    DateTime? after,
  ) => _ask(() async {
    var query = from().orderBy('updatedAt');
    if (after != null) {
      query = query.where(
        'updatedAt',
        isGreaterThan: Timestamp.fromDate(after),
      );
    }
    final found = await query.get(_fresh);
    return [for (final doc in found.docs) ?_doc(doc)];
  });

  /// A transaction, because a plain write would wait without end when there is
  /// no connection.
  @override
  Future<void> write(List<CloudWrite> writes) => _ask(
    () => _store.runTransaction((transaction) async {
      for (final write in writes) {
        final doc = _store.doc(write.path);
        switch (write) {
          case PutDoc(:final data, :final merge):
            transaction.set(
              doc,
              _out(data)! as Map<String, dynamic>,
              SetOptions(merge: merge),
            );
          case DeleteDoc():
            transaction.delete(doc);
        }
      }
    }, maxAttempts: 1),
  );

  @override
  Stream<CloudDoc?> watch(String path) async* {
    await startFirebase();
    yield* _store
        .doc(path)
        .snapshots()
        .map(_doc)
        // The page keeps what it has. Sync tells why it cannot go on.
        .handleError((_) {}, test: (error) => error is FirebaseException);
  }

  static CloudDoc? _doc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    if (data == null) return null;
    final at = data['updatedAt'];
    return (
      path: doc.reference.path,
      data: _in(data)! as Map<String, Object?>,
      updatedAt: at is Timestamp
          ? at.toDate().toUtc()
          : DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }

  static Object? _out(Object? value) => switch (value) {
    ServerTime() => FieldValue.serverTimestamp(),
    NoValue() => FieldValue.delete(),
    AddToList(:final value) => FieldValue.arrayUnion([value]),
    TakeFromList(:final value) => FieldValue.arrayRemove([value]),
    final DateTime at => Timestamp.fromDate(at),
    final Map<String, Object?> map => <String, dynamic>{
      for (final MapEntry(:key, :value) in map.entries) key: _out(value),
    },
    final List<Object?> list => [for (final item in list) _out(item)],
    _ => value,
  };

  static Object? _in(Object? value) => switch (value) {
    final Timestamp at => at.toDate().toUtc(),
    final Map<Object?, Object?> map => <String, Object?>{
      for (final MapEntry(:key, :value) in map.entries) '$key': _in(value),
    },
    final List<Object?> list => <Object?>[for (final item in list) _in(item)],
    _ => value,
  };
}
