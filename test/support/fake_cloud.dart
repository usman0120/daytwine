import 'dart:async';

import 'package:daytwine/data/remote/cloud.dart';

/// A cloud in memory. Every phone in a test uses the same one.
class FakeCloud implements Cloud {
  final docs = <String, CloudDoc>{};
  var _time = DateTime.utc(2027, 1, 26, 13);
  final _changes = StreamController<String>.broadcast(sync: true);

  int reads = 0;
  int writes = 0;

  /// Set to make every call fail.
  CloudProblem? problem;

  /// Paths that the rules refuse.
  bool Function(CloudWrite write) refuses = (_) => false;

  void _check() {
    if (problem case final problem?) throw CloudException(problem);
  }

  @override
  Future<CloudDoc?> read(String path) async {
    _check();
    reads++;
    return docs[path];
  }

  @override
  Future<List<CloudDoc>> spacesOf(String uid, {DateTime? after}) async => _some(
    (doc) =>
        doc.path.split('/').length == 2 &&
        doc.path.startsWith('spaces/') &&
        ((doc.data['memberIds'] as List?)?.contains(uid) ?? false),
    after,
  );

  @override
  Future<List<String>> invitesOf(String uid) async => [
    for (final doc in _some(
      (doc) => doc.path.startsWith('invites/') && doc.data['createdBy'] == uid,
      null,
    ))
      doc.path,
  ];

  @override
  Future<List<CloudDoc>> changed(String collection, {DateTime? after}) async =>
      _some(
        (doc) =>
            doc.path.startsWith('$collection/') &&
            !doc.path.substring(collection.length + 1).contains('/'),
        after,
      );

  List<CloudDoc> _some(bool Function(CloudDoc doc) which, DateTime? after) {
    _check();
    final found = [
      for (final doc in docs.values)
        if (which(doc) && (after == null || doc.updatedAt.isAfter(after))) doc,
    ]..sort((a, b) => a.updatedAt.compareTo(b.updatedAt));
    reads += found.isEmpty ? 1 : found.length;
    return found;
  }

  @override
  Future<void> write(List<CloudWrite> writes) async {
    _check();
    if (writes.any(refuses)) {
      throw const CloudException(CloudProblem.refused);
    }
    _time = _time.add(const Duration(milliseconds: 7));
    for (final write in writes) {
      this.writes++;
      switch (write) {
        case DeleteDoc():
          docs.remove(write.path);
        case PutDoc():
          final old = write.merge ? docs[write.path]?.data : null;
          docs[write.path] = (
            path: write.path,
            data: _merge(old ?? const {}, write.data),
            updatedAt: _time,
          );
      }
      _changes.add(write.path);
    }
  }

  Map<String, Object?> _merge(
    Map<String, Object?> old,
    Map<String, Object?> next,
  ) {
    final result = {...old};
    for (final MapEntry(:key, :value) in next.entries) {
      switch (value) {
        case NoValue():
          result.remove(key);
        case AddToList(value: final item):
          result[key] = {...?old[key] as List?, item}.toList();
        case TakeFromList(value: final item):
          result[key] = [...?old[key] as List?]..remove(item);
        case ServerTime():
          result[key] = _time;
        case final Map<String, Object?> map:
          final before = old[key];
          result[key] = _merge(
            before is Map<String, Object?> ? before : const {},
            map,
          );
        case _:
          result[key] = value;
      }
    }
    return result;
  }

  @override
  Stream<CloudDoc?> watch(String path) async* {
    yield docs[path];
    yield* _changes.stream.where((p) => p == path).map((p) => docs[p]);
  }
}
