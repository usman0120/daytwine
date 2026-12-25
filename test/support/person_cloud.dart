import 'package:daytwine/data/remote/cloud.dart';

import 'fake_cloud.dart';

/// What one person may read of a [FakeCloud]. The real rules are tested
/// against the emulator.
class PersonCloud implements Cloud {
  PersonCloud(this.all, this.uid);

  final FakeCloud all;
  final String uid;

  void _check(String path) {
    final parts = path.split('/');
    if (parts.first != 'spaces' || parts[1] == 'p_$uid') return;
    final space = all.docs['spaces/${parts[1]}'];
    if (!((space?.data['memberIds'] as List?)?.contains(uid) ?? false)) {
      throw const CloudException(CloudProblem.refused);
    }
  }

  @override
  Future<CloudDoc?> read(String path) {
    _check(path);
    return all.read(path);
  }

  @override
  Future<List<CloudDoc>> spacesOf(String uid, {DateTime? after}) =>
      all.spacesOf(uid, after: after);

  @override
  Future<List<String>> invitesOf(String uid) => all.invitesOf(uid);

  @override
  Future<List<CloudDoc>> changed(String collection, {DateTime? after}) async {
    _check(collection);
    return await all.changed(collection, after: after);
  }

  @override
  Future<void> write(List<CloudWrite> writes) => all.write(writes);

  @override
  Stream<CloudDoc?> watch(String path) => all.watch(path);
}
