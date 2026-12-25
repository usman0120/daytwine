import 'dart:convert';
import 'dart:io';

import 'package:daytwine/data/remote/cloud.dart';

/// The real rules in the Firestore emulator, without a phone. One for each
/// person.
class EmulatorCloud implements Cloud {
  EmulatorCloud(this.uid);

  static String? get host => Platform.environment['FIRESTORE_EMULATOR_HOST'];
  static const _project = 'demo-daytwine';
  static const _root = 'projects/$_project/databases/(default)/documents';

  final String uid;
  final _http = HttpClient();

  /// Puts the rules of this folder in, and empties the database.
  static Future<void> prepare() async {
    // Flutter's tests answer every request with 400 otherwise.
    HttpOverrides.global = null;
    await _send(
      HttpClient(),
      'PUT',
      '/emulator/v1/projects/$_project:securityRules',
      {
        'rules': {
          'files': [
            {
              'name': 'firestore.rules',
              'content': File('firebase/firestore.rules').readAsStringSync(),
            },
          ],
        },
      },
      null,
    );
    await _send(HttpClient(), 'DELETE', '/emulator/v1/$_root', null, null);
  }

  /// How many are left, past the rules.
  static Future<int> count(String collection) async {
    final found = await _send(
      HttpClient(),
      'GET',
      '/v1/$_root/$collection',
      null,
      null,
      isOwner: true,
    );
    return ((found as Map<String, Object?>?)?['documents'] as List?)?.length ??
        0;
  }

  static Future<Object?> _send(
    HttpClient http,
    String method,
    String path,
    Object? body,
    String? uid, {
    bool isOwner = false,
  }) async {
    final request = await http.openUrl(method, Uri.parse('http://$host$path'));
    if (uid != null) {
      String part(Object value) =>
          base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final token = [
        part({'alg': 'none', 'typ': 'JWT'}),
        part({
          'sub': uid,
          'user_id': uid,
          'iat': now,
          'exp': now + 3600,
          'aud': _project,
          'iss': 'https://securetoken.google.com/$_project',
        }),
        '',
      ].join('.');
      request.headers.set('authorization', 'Bearer $token');
    }
    if (isOwner) request.headers.set('authorization', 'Bearer owner');
    if (body != null) {
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(body));
    }
    final response = await request.close();
    final text = await response.transform(utf8.decoder).join();
    if (response.statusCode == 404 && method == 'GET') return null;
    if (response.statusCode != 200) {
      lastError = '$path: $text';
      stderr.writeln(lastError);
      throw const CloudException(CloudProblem.refused);
    }
    return text.isEmpty ? null : jsonDecode(text);
  }

  /// What the emulator said last, to make a failed test easy to read.
  static String lastError = '';

  @override
  Future<CloudDoc?> read(String path) async =>
      _doc(await _send(_http, 'GET', '/v1/$_root/$path', null, uid));

  @override
  Future<List<CloudDoc>> spacesOf(String uid, {DateTime? after}) =>
      _query('', 'spaces', after, member: uid);

  @override
  Future<List<String>> invitesOf(String uid) async {
    final found = await _send(_http, 'POST', '/v1/$_root:runQuery', {
      'structuredQuery': {
        'from': [
          {'collectionId': 'invites'},
        ],
        'where': {
          'fieldFilter': {
            'field': {'fieldPath': 'createdBy'},
            'op': 'EQUAL',
            'value': _value(uid),
          },
        },
      },
    }, this.uid);
    return [
      for (final row in found! as List)
        ?_doc((row as Map<String, Object?>)['document'])?.path,
    ];
  }

  @override
  Future<List<CloudDoc>> changed(String collection, {DateTime? after}) {
    final cut = collection.lastIndexOf('/');
    return _query(
      cut < 0 ? '' : '/${collection.substring(0, cut)}',
      collection.substring(cut + 1),
      after,
    );
  }

  Future<List<CloudDoc>> _query(
    String parent,
    String collection,
    DateTime? after, {
    String? member,
  }) async {
    Object filter(String field, String op, Object value) => {
      'fieldFilter': {
        'field': {'fieldPath': field},
        'op': op,
        'value': value,
      },
    };
    final filters = [
      if (member != null)
        filter('memberIds', 'ARRAY_CONTAINS', {'stringValue': member}),
      if (after != null) filter('updatedAt', 'GREATER_THAN', _value(after)),
    ];
    final found = await _send(_http, 'POST', '/v1/$_root$parent:runQuery', {
      'structuredQuery': {
        'from': [
          {'collectionId': collection},
        ],
        if (filters.isNotEmpty)
          'where': {
            'compositeFilter': {'op': 'AND', 'filters': filters},
          },
        'orderBy': [
          {
            'field': {'fieldPath': 'updatedAt'},
          },
        ],
      },
    }, uid);
    return [
      for (final row in found! as List)
        ?_doc((row as Map<String, Object?>)['document']),
    ];
  }

  @override
  Future<void> write(List<CloudWrite> writes) async {
    await _send(_http, 'POST', '/v1/$_root:commit', {
      'writes': [
        for (final write in writes)
          switch (write) {
            DeleteDoc() => {'delete': '$_root/${write.path}'},
            PutDoc() => _put(write),
          },
      ],
    }, uid);
  }

  Map<String, Object?> _put(PutDoc write) {
    final mask = <String>[];
    final times = <String>[];
    final lists = <Map<String, Object?>>[];
    Map<String, Object?> fields(Map<String, Object?> data, String at) {
      final result = <String, Object?>{};
      for (final MapEntry(:key, :value) in data.entries) {
        final path = '$at`$key`';
        switch (value) {
          case ServerTime():
            times.add(path);
          case AddToList(value: final item):
            lists.add({
              'fieldPath': path,
              'appendMissingElements': {
                'values': [_value(item)],
              },
            });
          case TakeFromList(value: final item):
            lists.add({
              'fieldPath': path,
              'removeAllFromArray': {
                'values': [_value(item)],
              },
            });
          case NoValue():
            mask.add(path);
          case final Map<String, Object?> map when map.isNotEmpty:
            result[key] = {
              'mapValue': {'fields': fields(map, '$path.')},
            };
          case _:
            mask.add(path);
            result[key] = _value(value);
        }
      }
      return result;
    }

    final content = fields(write.data, '');
    return {
      'update': {'name': '$_root/${write.path}', 'fields': content},
      if (write.merge) 'updateMask': {'fieldPaths': mask},
      'updateTransforms': [
        ...lists,
        for (final path in times)
          {'fieldPath': path, 'setToServerValue': 'REQUEST_TIME'},
      ],
    };
  }

  static Object _value(Object? value) => switch (value) {
    null => {'nullValue': null},
    final bool v => {'booleanValue': v},
    final int v => {'integerValue': '$v'},
    final double v => {'doubleValue': v},
    final String v => {'stringValue': v},
    final DateTime v => {'timestampValue': v.toUtc().toIso8601String()},
    final List<Object?> v => {
      'arrayValue': {
        'values': [for (final item in v) _value(item)],
      },
    },
    final Map<String, Object?> v => {
      'mapValue': {
        'fields': {
          for (final MapEntry(:key, :value) in v.entries) key: _value(value),
        },
      },
    },
    _ => throw ArgumentError('$value'),
  };

  static CloudDoc? _doc(Object? doc) {
    if (doc == null) return null;
    final map = doc as Map<String, Object?>;
    final data =
        _back({
              'mapValue': {'fields': map['fields'] ?? <String, Object?>{}},
            })!
            as Map<String, Object?>;
    return (
      path: (map['name']! as String).split('/documents/').last,
      data: data,
      updatedAt:
          data['updatedAt'] as DateTime? ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }

  static Object? _back(Object? value) {
    final entry = (value! as Map<String, Object?>).entries.single;
    return switch (entry.key) {
      'integerValue' => int.parse(entry.value! as String),
      'timestampValue' => DateTime.parse(entry.value! as String),
      'arrayValue' => [
        for (final item
            in (entry.value! as Map<String, Object?>)['values'] as List? ??
                const [])
          _back(item),
      ],
      'mapValue' => {
        for (final MapEntry(:key, :value)
            in ((entry.value! as Map<String, Object?>)['fields']
                        as Map<String, Object?>? ??
                    const {})
                .entries)
          key: _back(value),
      },
      _ => entry.value,
    };
  }

  @override
  Stream<CloudDoc?> watch(String path) => Stream.fromFuture(read(path));
}
