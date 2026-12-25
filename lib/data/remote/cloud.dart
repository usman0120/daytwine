/// A document as the cloud has it now.
typedef CloudDoc = ({
  String path,
  Map<String, Object?> data,
  DateTime updatedAt,
});

/// Put in place of a value: the moment the cloud saves it.
class ServerTime {
  const ServerTime();
}

/// Put in place of a value: the field goes away.
class NoValue {
  const NoValue();
}

/// Put in place of a list: only [value] joins it.
class AddToList {
  const AddToList(this.value);

  final String value;
}

/// Put in place of a list: only [value] leaves it.
class TakeFromList {
  const TakeFromList(this.value);

  final String value;
}

sealed class CloudWrite {
  const CloudWrite(this.path);

  final String path;
}

/// Saves a document. With [merge], what is not named stays, also inside maps.
class PutDoc extends CloudWrite {
  const PutDoc(super.path, this.data, {this.merge = false});

  final Map<String, Object?> data;
  final bool merge;
}

class DeleteDoc extends CloudWrite {
  const DeleteDoc(super.path);
}

enum CloudProblem {
  /// No connection, or the cloud is busy. Trying again later helps.
  offline,

  /// The rules said no. Trying again does not help by itself.
  refused,

  /// The person has to sign in again.
  signedOut,
}

class CloudException implements Exception {
  const CloudException(this.problem);

  final CloudProblem problem;

  // It never holds a name or a note, so it may appear in a crash report.
  @override
  String toString() => 'CloudException: ${problem.name}';
}

/// What sync needs from the cloud. The rest of the app never sees it.
abstract interface class Cloud {
  /// Null when there is none.
  Future<CloudDoc?> read(String path);

  /// The spaces of [uid] that changed after [after].
  Future<List<CloudDoc>> spacesOf(String uid, {DateTime? after});

  /// Where the invites that [uid] made are, from any phone.
  Future<List<String>> invitesOf(String uid);

  /// The documents of [collection] that changed after [after].
  Future<List<CloudDoc>> changed(String collection, {DateTime? after});

  /// All or none of them.
  Future<void> write(List<CloudWrite> writes);

  /// Follows a document while a page is open.
  Stream<CloudDoc?> watch(String path);
}
