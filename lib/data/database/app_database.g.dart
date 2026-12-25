// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class Profiles extends Table with TableInfo<Profiles, ProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Profiles(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (kind IN (\'self\', \'child\', \'person\'))',
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _avatarMeta = const VerificationMeta('avatar');
  late final GeneratedColumn<String> avatar = GeneratedColumn<String>(
    'avatar',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _timeZoneMeta = const VerificationMeta(
    'timeZone',
  );
  late final GeneratedColumn<String> timeZone = GeneratedColumn<String>(
    'time_zone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _remoteUidMeta = const VerificationMeta(
    'remoteUid',
  );
  late final GeneratedColumn<String> remoteUid = GeneratedColumn<String>(
    'remote_uid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    displayName,
    avatar,
    timeZone,
    remoteUid,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProfileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('avatar')) {
      context.handle(
        _avatarMeta,
        avatar.isAcceptableOrUnknown(data['avatar']!, _avatarMeta),
      );
    }
    if (data.containsKey('time_zone')) {
      context.handle(
        _timeZoneMeta,
        timeZone.isAcceptableOrUnknown(data['time_zone']!, _timeZoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timeZoneMeta);
    }
    if (data.containsKey('remote_uid')) {
      context.handle(
        _remoteUidMeta,
        remoteUid.isAcceptableOrUnknown(data['remote_uid']!, _remoteUidMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProfileRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      avatar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar'],
      ),
      timeZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone'],
      )!,
      remoteUid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_uid'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  Profiles createAlias(String alias) {
    return Profiles(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class ProfileRow extends DataClass implements Insertable<ProfileRow> {
  final String id;
  final String kind;
  final String displayName;
  final String? avatar;
  final String timeZone;
  final String? remoteUid;
  final int createdAt;
  const ProfileRow({
    required this.id,
    required this.kind,
    required this.displayName,
    this.avatar,
    required this.timeZone,
    this.remoteUid,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['display_name'] = Variable<String>(displayName);
    if (!nullToAbsent || avatar != null) {
      map['avatar'] = Variable<String>(avatar);
    }
    map['time_zone'] = Variable<String>(timeZone);
    if (!nullToAbsent || remoteUid != null) {
      map['remote_uid'] = Variable<String>(remoteUid);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  ProfilesCompanion toCompanion(bool nullToAbsent) {
    return ProfilesCompanion(
      id: Value(id),
      kind: Value(kind),
      displayName: Value(displayName),
      avatar: avatar == null && nullToAbsent
          ? const Value.absent()
          : Value(avatar),
      timeZone: Value(timeZone),
      remoteUid: remoteUid == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteUid),
      createdAt: Value(createdAt),
    );
  }

  factory ProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProfileRow(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      displayName: serializer.fromJson<String>(json['display_name']),
      avatar: serializer.fromJson<String?>(json['avatar']),
      timeZone: serializer.fromJson<String>(json['time_zone']),
      remoteUid: serializer.fromJson<String?>(json['remote_uid']),
      createdAt: serializer.fromJson<int>(json['created_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'display_name': serializer.toJson<String>(displayName),
      'avatar': serializer.toJson<String?>(avatar),
      'time_zone': serializer.toJson<String>(timeZone),
      'remote_uid': serializer.toJson<String?>(remoteUid),
      'created_at': serializer.toJson<int>(createdAt),
    };
  }

  ProfileRow copyWith({
    String? id,
    String? kind,
    String? displayName,
    Value<String?> avatar = const Value.absent(),
    String? timeZone,
    Value<String?> remoteUid = const Value.absent(),
    int? createdAt,
  }) => ProfileRow(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    displayName: displayName ?? this.displayName,
    avatar: avatar.present ? avatar.value : this.avatar,
    timeZone: timeZone ?? this.timeZone,
    remoteUid: remoteUid.present ? remoteUid.value : this.remoteUid,
    createdAt: createdAt ?? this.createdAt,
  );
  ProfileRow copyWithCompanion(ProfilesCompanion data) {
    return ProfileRow(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      avatar: data.avatar.present ? data.avatar.value : this.avatar,
      timeZone: data.timeZone.present ? data.timeZone.value : this.timeZone,
      remoteUid: data.remoteUid.present ? data.remoteUid.value : this.remoteUid,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProfileRow(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('displayName: $displayName, ')
          ..write('avatar: $avatar, ')
          ..write('timeZone: $timeZone, ')
          ..write('remoteUid: $remoteUid, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    displayName,
    avatar,
    timeZone,
    remoteUid,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProfileRow &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.displayName == this.displayName &&
          other.avatar == this.avatar &&
          other.timeZone == this.timeZone &&
          other.remoteUid == this.remoteUid &&
          other.createdAt == this.createdAt);
}

class ProfilesCompanion extends UpdateCompanion<ProfileRow> {
  final Value<String> id;
  final Value<String> kind;
  final Value<String> displayName;
  final Value<String?> avatar;
  final Value<String> timeZone;
  final Value<String?> remoteUid;
  final Value<int> createdAt;
  final Value<int> rowid;
  const ProfilesCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.displayName = const Value.absent(),
    this.avatar = const Value.absent(),
    this.timeZone = const Value.absent(),
    this.remoteUid = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProfilesCompanion.insert({
    required String id,
    required String kind,
    required String displayName,
    this.avatar = const Value.absent(),
    required String timeZone,
    this.remoteUid = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       displayName = Value(displayName),
       timeZone = Value(timeZone),
       createdAt = Value(createdAt);
  static Insertable<ProfileRow> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? displayName,
    Expression<String>? avatar,
    Expression<String>? timeZone,
    Expression<String>? remoteUid,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (displayName != null) 'display_name': displayName,
      if (avatar != null) 'avatar': avatar,
      if (timeZone != null) 'time_zone': timeZone,
      if (remoteUid != null) 'remote_uid': remoteUid,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProfilesCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<String>? displayName,
    Value<String?>? avatar,
    Value<String>? timeZone,
    Value<String?>? remoteUid,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return ProfilesCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      displayName: displayName ?? this.displayName,
      avatar: avatar ?? this.avatar,
      timeZone: timeZone ?? this.timeZone,
      remoteUid: remoteUid ?? this.remoteUid,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (avatar.present) {
      map['avatar'] = Variable<String>(avatar.value);
    }
    if (timeZone.present) {
      map['time_zone'] = Variable<String>(timeZone.value);
    }
    if (remoteUid.present) {
      map['remote_uid'] = Variable<String>(remoteUid.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfilesCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('displayName: $displayName, ')
          ..write('avatar: $avatar, ')
          ..write('timeZone: $timeZone, ')
          ..write('remoteUid: $remoteUid, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Spaces extends Table with TableInfo<Spaces, SpaceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Spaces(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (type IN (\'personal\', \'shared\', \'managed\'))',
  );
  static const VerificationMeta _doerProfileIdMeta = const VerificationMeta(
    'doerProfileId',
  );
  late final GeneratedColumn<String> doerProfileId = GeneratedColumn<String>(
    'doer_profile_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES profiles(id)',
  );
  static const VerificationMeta _ownerUidMeta = const VerificationMeta(
    'ownerUid',
  );
  late final GeneratedColumn<String> ownerUid = GeneratedColumn<String>(
    'owner_uid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _myRoleMeta = const VerificationMeta('myRole');
  late final GeneratedColumn<String> myRole = GeneratedColumn<String>(
    'my_role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (my_role IN (\'doer\', \'helper\', \'parent\'))',
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _pairIdMeta = const VerificationMeta('pairId');
  late final GeneratedColumn<String> pairId = GeneratedColumn<String>(
    'pair_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _parentConfirmsMeta = const VerificationMeta(
    'parentConfirms',
  );
  late final GeneratedColumn<int> parentConfirms = GeneratedColumn<int>(
    'parent_confirms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  late final GeneratedColumn<int> syncedAt = GeneratedColumn<int>(
    'synced_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  late final GeneratedColumn<int> endedAt = GeneratedColumn<int>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _pausedMeta = const VerificationMeta('paused');
  late final GeneratedColumn<int> paused = GeneratedColumn<int>(
    'paused',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _tellUpdatesMeta = const VerificationMeta(
    'tellUpdates',
  );
  late final GeneratedColumn<int> tellUpdates = GeneratedColumn<int>(
    'tell_updates',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _summaryAtMeta = const VerificationMeta(
    'summaryAt',
  );
  late final GeneratedColumn<int> summaryAt = GeneratedColumn<int>(
    'summary_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    doerProfileId,
    ownerUid,
    myRole,
    title,
    pairId,
    parentConfirms,
    syncedAt,
    endedAt,
    paused,
    tellUpdates,
    summaryAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'spaces';
  @override
  VerificationContext validateIntegrity(
    Insertable<SpaceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('doer_profile_id')) {
      context.handle(
        _doerProfileIdMeta,
        doerProfileId.isAcceptableOrUnknown(
          data['doer_profile_id']!,
          _doerProfileIdMeta,
        ),
      );
    }
    if (data.containsKey('owner_uid')) {
      context.handle(
        _ownerUidMeta,
        ownerUid.isAcceptableOrUnknown(data['owner_uid']!, _ownerUidMeta),
      );
    }
    if (data.containsKey('my_role')) {
      context.handle(
        _myRoleMeta,
        myRole.isAcceptableOrUnknown(data['my_role']!, _myRoleMeta),
      );
    } else if (isInserting) {
      context.missing(_myRoleMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('pair_id')) {
      context.handle(
        _pairIdMeta,
        pairId.isAcceptableOrUnknown(data['pair_id']!, _pairIdMeta),
      );
    }
    if (data.containsKey('parent_confirms')) {
      context.handle(
        _parentConfirmsMeta,
        parentConfirms.isAcceptableOrUnknown(
          data['parent_confirms']!,
          _parentConfirmsMeta,
        ),
      );
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    if (data.containsKey('paused')) {
      context.handle(
        _pausedMeta,
        paused.isAcceptableOrUnknown(data['paused']!, _pausedMeta),
      );
    }
    if (data.containsKey('tell_updates')) {
      context.handle(
        _tellUpdatesMeta,
        tellUpdates.isAcceptableOrUnknown(
          data['tell_updates']!,
          _tellUpdatesMeta,
        ),
      );
    }
    if (data.containsKey('summary_at')) {
      context.handle(
        _summaryAtMeta,
        summaryAt.isAcceptableOrUnknown(data['summary_at']!, _summaryAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SpaceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SpaceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      doerProfileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}doer_profile_id'],
      ),
      ownerUid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_uid'],
      ),
      myRole: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}my_role'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      pairId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pair_id'],
      ),
      parentConfirms: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}parent_confirms'],
      )!,
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}synced_at'],
      ),
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ended_at'],
      ),
      paused: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paused'],
      )!,
      tellUpdates: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tell_updates'],
      )!,
      summaryAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}summary_at'],
      ),
    );
  }

  @override
  Spaces createAlias(String alias) {
    return Spaces(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class SpaceRow extends DataClass implements Insertable<SpaceRow> {
  final String id;
  final String type;
  final String? doerProfileId;
  final String? ownerUid;
  final String myRole;
  final String title;
  final String? pairId;
  final int parentConfirms;
  final int? syncedAt;
  final int? endedAt;

  /// Sharing rests. The last two are choices of this phone only.
  final int paused;
  final int tellUpdates;
  final int? summaryAt;
  const SpaceRow({
    required this.id,
    required this.type,
    this.doerProfileId,
    this.ownerUid,
    required this.myRole,
    required this.title,
    this.pairId,
    required this.parentConfirms,
    this.syncedAt,
    this.endedAt,
    required this.paused,
    required this.tellUpdates,
    this.summaryAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || doerProfileId != null) {
      map['doer_profile_id'] = Variable<String>(doerProfileId);
    }
    if (!nullToAbsent || ownerUid != null) {
      map['owner_uid'] = Variable<String>(ownerUid);
    }
    map['my_role'] = Variable<String>(myRole);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || pairId != null) {
      map['pair_id'] = Variable<String>(pairId);
    }
    map['parent_confirms'] = Variable<int>(parentConfirms);
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<int>(syncedAt);
    }
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<int>(endedAt);
    }
    map['paused'] = Variable<int>(paused);
    map['tell_updates'] = Variable<int>(tellUpdates);
    if (!nullToAbsent || summaryAt != null) {
      map['summary_at'] = Variable<int>(summaryAt);
    }
    return map;
  }

  SpacesCompanion toCompanion(bool nullToAbsent) {
    return SpacesCompanion(
      id: Value(id),
      type: Value(type),
      doerProfileId: doerProfileId == null && nullToAbsent
          ? const Value.absent()
          : Value(doerProfileId),
      ownerUid: ownerUid == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerUid),
      myRole: Value(myRole),
      title: Value(title),
      pairId: pairId == null && nullToAbsent
          ? const Value.absent()
          : Value(pairId),
      parentConfirms: Value(parentConfirms),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      paused: Value(paused),
      tellUpdates: Value(tellUpdates),
      summaryAt: summaryAt == null && nullToAbsent
          ? const Value.absent()
          : Value(summaryAt),
    );
  }

  factory SpaceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SpaceRow(
      id: serializer.fromJson<String>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      doerProfileId: serializer.fromJson<String?>(json['doer_profile_id']),
      ownerUid: serializer.fromJson<String?>(json['owner_uid']),
      myRole: serializer.fromJson<String>(json['my_role']),
      title: serializer.fromJson<String>(json['title']),
      pairId: serializer.fromJson<String?>(json['pair_id']),
      parentConfirms: serializer.fromJson<int>(json['parent_confirms']),
      syncedAt: serializer.fromJson<int?>(json['synced_at']),
      endedAt: serializer.fromJson<int?>(json['ended_at']),
      paused: serializer.fromJson<int>(json['paused']),
      tellUpdates: serializer.fromJson<int>(json['tell_updates']),
      summaryAt: serializer.fromJson<int?>(json['summary_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'type': serializer.toJson<String>(type),
      'doer_profile_id': serializer.toJson<String?>(doerProfileId),
      'owner_uid': serializer.toJson<String?>(ownerUid),
      'my_role': serializer.toJson<String>(myRole),
      'title': serializer.toJson<String>(title),
      'pair_id': serializer.toJson<String?>(pairId),
      'parent_confirms': serializer.toJson<int>(parentConfirms),
      'synced_at': serializer.toJson<int?>(syncedAt),
      'ended_at': serializer.toJson<int?>(endedAt),
      'paused': serializer.toJson<int>(paused),
      'tell_updates': serializer.toJson<int>(tellUpdates),
      'summary_at': serializer.toJson<int?>(summaryAt),
    };
  }

  SpaceRow copyWith({
    String? id,
    String? type,
    Value<String?> doerProfileId = const Value.absent(),
    Value<String?> ownerUid = const Value.absent(),
    String? myRole,
    String? title,
    Value<String?> pairId = const Value.absent(),
    int? parentConfirms,
    Value<int?> syncedAt = const Value.absent(),
    Value<int?> endedAt = const Value.absent(),
    int? paused,
    int? tellUpdates,
    Value<int?> summaryAt = const Value.absent(),
  }) => SpaceRow(
    id: id ?? this.id,
    type: type ?? this.type,
    doerProfileId: doerProfileId.present
        ? doerProfileId.value
        : this.doerProfileId,
    ownerUid: ownerUid.present ? ownerUid.value : this.ownerUid,
    myRole: myRole ?? this.myRole,
    title: title ?? this.title,
    pairId: pairId.present ? pairId.value : this.pairId,
    parentConfirms: parentConfirms ?? this.parentConfirms,
    syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    paused: paused ?? this.paused,
    tellUpdates: tellUpdates ?? this.tellUpdates,
    summaryAt: summaryAt.present ? summaryAt.value : this.summaryAt,
  );
  SpaceRow copyWithCompanion(SpacesCompanion data) {
    return SpaceRow(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      doerProfileId: data.doerProfileId.present
          ? data.doerProfileId.value
          : this.doerProfileId,
      ownerUid: data.ownerUid.present ? data.ownerUid.value : this.ownerUid,
      myRole: data.myRole.present ? data.myRole.value : this.myRole,
      title: data.title.present ? data.title.value : this.title,
      pairId: data.pairId.present ? data.pairId.value : this.pairId,
      parentConfirms: data.parentConfirms.present
          ? data.parentConfirms.value
          : this.parentConfirms,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      paused: data.paused.present ? data.paused.value : this.paused,
      tellUpdates: data.tellUpdates.present
          ? data.tellUpdates.value
          : this.tellUpdates,
      summaryAt: data.summaryAt.present ? data.summaryAt.value : this.summaryAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SpaceRow(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('doerProfileId: $doerProfileId, ')
          ..write('ownerUid: $ownerUid, ')
          ..write('myRole: $myRole, ')
          ..write('title: $title, ')
          ..write('pairId: $pairId, ')
          ..write('parentConfirms: $parentConfirms, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('paused: $paused, ')
          ..write('tellUpdates: $tellUpdates, ')
          ..write('summaryAt: $summaryAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    type,
    doerProfileId,
    ownerUid,
    myRole,
    title,
    pairId,
    parentConfirms,
    syncedAt,
    endedAt,
    paused,
    tellUpdates,
    summaryAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SpaceRow &&
          other.id == this.id &&
          other.type == this.type &&
          other.doerProfileId == this.doerProfileId &&
          other.ownerUid == this.ownerUid &&
          other.myRole == this.myRole &&
          other.title == this.title &&
          other.pairId == this.pairId &&
          other.parentConfirms == this.parentConfirms &&
          other.syncedAt == this.syncedAt &&
          other.endedAt == this.endedAt &&
          other.paused == this.paused &&
          other.tellUpdates == this.tellUpdates &&
          other.summaryAt == this.summaryAt);
}

class SpacesCompanion extends UpdateCompanion<SpaceRow> {
  final Value<String> id;
  final Value<String> type;
  final Value<String?> doerProfileId;
  final Value<String?> ownerUid;
  final Value<String> myRole;
  final Value<String> title;
  final Value<String?> pairId;
  final Value<int> parentConfirms;
  final Value<int?> syncedAt;
  final Value<int?> endedAt;
  final Value<int> paused;
  final Value<int> tellUpdates;
  final Value<int?> summaryAt;
  final Value<int> rowid;
  const SpacesCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.doerProfileId = const Value.absent(),
    this.ownerUid = const Value.absent(),
    this.myRole = const Value.absent(),
    this.title = const Value.absent(),
    this.pairId = const Value.absent(),
    this.parentConfirms = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.paused = const Value.absent(),
    this.tellUpdates = const Value.absent(),
    this.summaryAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SpacesCompanion.insert({
    required String id,
    required String type,
    this.doerProfileId = const Value.absent(),
    this.ownerUid = const Value.absent(),
    required String myRole,
    required String title,
    this.pairId = const Value.absent(),
    this.parentConfirms = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.paused = const Value.absent(),
    this.tellUpdates = const Value.absent(),
    this.summaryAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       type = Value(type),
       myRole = Value(myRole),
       title = Value(title);
  static Insertable<SpaceRow> custom({
    Expression<String>? id,
    Expression<String>? type,
    Expression<String>? doerProfileId,
    Expression<String>? ownerUid,
    Expression<String>? myRole,
    Expression<String>? title,
    Expression<String>? pairId,
    Expression<int>? parentConfirms,
    Expression<int>? syncedAt,
    Expression<int>? endedAt,
    Expression<int>? paused,
    Expression<int>? tellUpdates,
    Expression<int>? summaryAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (doerProfileId != null) 'doer_profile_id': doerProfileId,
      if (ownerUid != null) 'owner_uid': ownerUid,
      if (myRole != null) 'my_role': myRole,
      if (title != null) 'title': title,
      if (pairId != null) 'pair_id': pairId,
      if (parentConfirms != null) 'parent_confirms': parentConfirms,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (paused != null) 'paused': paused,
      if (tellUpdates != null) 'tell_updates': tellUpdates,
      if (summaryAt != null) 'summary_at': summaryAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SpacesCompanion copyWith({
    Value<String>? id,
    Value<String>? type,
    Value<String?>? doerProfileId,
    Value<String?>? ownerUid,
    Value<String>? myRole,
    Value<String>? title,
    Value<String?>? pairId,
    Value<int>? parentConfirms,
    Value<int?>? syncedAt,
    Value<int?>? endedAt,
    Value<int>? paused,
    Value<int>? tellUpdates,
    Value<int?>? summaryAt,
    Value<int>? rowid,
  }) {
    return SpacesCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      doerProfileId: doerProfileId ?? this.doerProfileId,
      ownerUid: ownerUid ?? this.ownerUid,
      myRole: myRole ?? this.myRole,
      title: title ?? this.title,
      pairId: pairId ?? this.pairId,
      parentConfirms: parentConfirms ?? this.parentConfirms,
      syncedAt: syncedAt ?? this.syncedAt,
      endedAt: endedAt ?? this.endedAt,
      paused: paused ?? this.paused,
      tellUpdates: tellUpdates ?? this.tellUpdates,
      summaryAt: summaryAt ?? this.summaryAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (doerProfileId.present) {
      map['doer_profile_id'] = Variable<String>(doerProfileId.value);
    }
    if (ownerUid.present) {
      map['owner_uid'] = Variable<String>(ownerUid.value);
    }
    if (myRole.present) {
      map['my_role'] = Variable<String>(myRole.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (pairId.present) {
      map['pair_id'] = Variable<String>(pairId.value);
    }
    if (parentConfirms.present) {
      map['parent_confirms'] = Variable<int>(parentConfirms.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<int>(syncedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<int>(endedAt.value);
    }
    if (paused.present) {
      map['paused'] = Variable<int>(paused.value);
    }
    if (tellUpdates.present) {
      map['tell_updates'] = Variable<int>(tellUpdates.value);
    }
    if (summaryAt.present) {
      map['summary_at'] = Variable<int>(summaryAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SpacesCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('doerProfileId: $doerProfileId, ')
          ..write('ownerUid: $ownerUid, ')
          ..write('myRole: $myRole, ')
          ..write('title: $title, ')
          ..write('pairId: $pairId, ')
          ..write('parentConfirms: $parentConfirms, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('paused: $paused, ')
          ..write('tellUpdates: $tellUpdates, ')
          ..write('summaryAt: $summaryAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class SpaceMembers extends Table with TableInfo<SpaceMembers, SpaceMemberRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  SpaceMembers(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _spaceIdMeta = const VerificationMeta(
    'spaceId',
  );
  late final GeneratedColumn<String> spaceId = GeneratedColumn<String>(
    'space_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES spaces(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _cheerMeta = const VerificationMeta('cheer');
  late final GeneratedColumn<String> cheer = GeneratedColumn<String>(
    'cheer',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _sinceMeta = const VerificationMeta('since');
  late final GeneratedColumn<int> since = GeneratedColumn<int>(
    'since',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    spaceId,
    uid,
    role,
    name,
    cheer,
    since,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'space_members';
  @override
  VerificationContext validateIntegrity(
    Insertable<SpaceMemberRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('space_id')) {
      context.handle(
        _spaceIdMeta,
        spaceId.isAcceptableOrUnknown(data['space_id']!, _spaceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_spaceIdMeta);
    }
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('cheer')) {
      context.handle(
        _cheerMeta,
        cheer.isAcceptableOrUnknown(data['cheer']!, _cheerMeta),
      );
    }
    if (data.containsKey('since')) {
      context.handle(
        _sinceMeta,
        since.isAcceptableOrUnknown(data['since']!, _sinceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {spaceId, uid};
  @override
  SpaceMemberRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SpaceMemberRow(
      spaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}space_id'],
      )!,
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      cheer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cheer'],
      ),
      since: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}since'],
      ),
    );
  }

  @override
  SpaceMembers createAlias(String alias) {
    return SpaceMembers(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const ['PRIMARY KEY (space_id, uid)'];
  @override
  bool get dontWriteConstraints => true;
}

class SpaceMemberRow extends DataClass implements Insertable<SpaceMemberRow> {
  final String spaceId;
  final String uid;
  final String role;
  final String name;
  final String? cheer;
  final int? since;
  const SpaceMemberRow({
    required this.spaceId,
    required this.uid,
    required this.role,
    required this.name,
    this.cheer,
    this.since,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['space_id'] = Variable<String>(spaceId);
    map['uid'] = Variable<String>(uid);
    map['role'] = Variable<String>(role);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || cheer != null) {
      map['cheer'] = Variable<String>(cheer);
    }
    if (!nullToAbsent || since != null) {
      map['since'] = Variable<int>(since);
    }
    return map;
  }

  SpaceMembersCompanion toCompanion(bool nullToAbsent) {
    return SpaceMembersCompanion(
      spaceId: Value(spaceId),
      uid: Value(uid),
      role: Value(role),
      name: Value(name),
      cheer: cheer == null && nullToAbsent
          ? const Value.absent()
          : Value(cheer),
      since: since == null && nullToAbsent
          ? const Value.absent()
          : Value(since),
    );
  }

  factory SpaceMemberRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SpaceMemberRow(
      spaceId: serializer.fromJson<String>(json['space_id']),
      uid: serializer.fromJson<String>(json['uid']),
      role: serializer.fromJson<String>(json['role']),
      name: serializer.fromJson<String>(json['name']),
      cheer: serializer.fromJson<String?>(json['cheer']),
      since: serializer.fromJson<int?>(json['since']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'space_id': serializer.toJson<String>(spaceId),
      'uid': serializer.toJson<String>(uid),
      'role': serializer.toJson<String>(role),
      'name': serializer.toJson<String>(name),
      'cheer': serializer.toJson<String?>(cheer),
      'since': serializer.toJson<int?>(since),
    };
  }

  SpaceMemberRow copyWith({
    String? spaceId,
    String? uid,
    String? role,
    String? name,
    Value<String?> cheer = const Value.absent(),
    Value<int?> since = const Value.absent(),
  }) => SpaceMemberRow(
    spaceId: spaceId ?? this.spaceId,
    uid: uid ?? this.uid,
    role: role ?? this.role,
    name: name ?? this.name,
    cheer: cheer.present ? cheer.value : this.cheer,
    since: since.present ? since.value : this.since,
  );
  SpaceMemberRow copyWithCompanion(SpaceMembersCompanion data) {
    return SpaceMemberRow(
      spaceId: data.spaceId.present ? data.spaceId.value : this.spaceId,
      uid: data.uid.present ? data.uid.value : this.uid,
      role: data.role.present ? data.role.value : this.role,
      name: data.name.present ? data.name.value : this.name,
      cheer: data.cheer.present ? data.cheer.value : this.cheer,
      since: data.since.present ? data.since.value : this.since,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SpaceMemberRow(')
          ..write('spaceId: $spaceId, ')
          ..write('uid: $uid, ')
          ..write('role: $role, ')
          ..write('name: $name, ')
          ..write('cheer: $cheer, ')
          ..write('since: $since')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(spaceId, uid, role, name, cheer, since);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SpaceMemberRow &&
          other.spaceId == this.spaceId &&
          other.uid == this.uid &&
          other.role == this.role &&
          other.name == this.name &&
          other.cheer == this.cheer &&
          other.since == this.since);
}

class SpaceMembersCompanion extends UpdateCompanion<SpaceMemberRow> {
  final Value<String> spaceId;
  final Value<String> uid;
  final Value<String> role;
  final Value<String> name;
  final Value<String?> cheer;
  final Value<int?> since;
  final Value<int> rowid;
  const SpaceMembersCompanion({
    this.spaceId = const Value.absent(),
    this.uid = const Value.absent(),
    this.role = const Value.absent(),
    this.name = const Value.absent(),
    this.cheer = const Value.absent(),
    this.since = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SpaceMembersCompanion.insert({
    required String spaceId,
    required String uid,
    required String role,
    required String name,
    this.cheer = const Value.absent(),
    this.since = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : spaceId = Value(spaceId),
       uid = Value(uid),
       role = Value(role),
       name = Value(name);
  static Insertable<SpaceMemberRow> custom({
    Expression<String>? spaceId,
    Expression<String>? uid,
    Expression<String>? role,
    Expression<String>? name,
    Expression<String>? cheer,
    Expression<int>? since,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (spaceId != null) 'space_id': spaceId,
      if (uid != null) 'uid': uid,
      if (role != null) 'role': role,
      if (name != null) 'name': name,
      if (cheer != null) 'cheer': cheer,
      if (since != null) 'since': since,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SpaceMembersCompanion copyWith({
    Value<String>? spaceId,
    Value<String>? uid,
    Value<String>? role,
    Value<String>? name,
    Value<String?>? cheer,
    Value<int?>? since,
    Value<int>? rowid,
  }) {
    return SpaceMembersCompanion(
      spaceId: spaceId ?? this.spaceId,
      uid: uid ?? this.uid,
      role: role ?? this.role,
      name: name ?? this.name,
      cheer: cheer ?? this.cheer,
      since: since ?? this.since,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (spaceId.present) {
      map['space_id'] = Variable<String>(spaceId.value);
    }
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (cheer.present) {
      map['cheer'] = Variable<String>(cheer.value);
    }
    if (since.present) {
      map['since'] = Variable<int>(since.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SpaceMembersCompanion(')
          ..write('spaceId: $spaceId, ')
          ..write('uid: $uid, ')
          ..write('role: $role, ')
          ..write('name: $name, ')
          ..write('cheer: $cheer, ')
          ..write('since: $since, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Invites extends Table with TableInfo<Invites, InviteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Invites(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _spaceIdMeta = const VerificationMeta(
    'spaceId',
  );
  late final GeneratedColumn<String> spaceId = GeneratedColumn<String>(
    'space_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES spaces(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _pairCodeMeta = const VerificationMeta(
    'pairCode',
  );
  late final GeneratedColumn<String> pairCode = GeneratedColumn<String>(
    'pair_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  late final GeneratedColumn<int> expiresAt = GeneratedColumn<int>(
    'expires_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    code,
    spaceId,
    role,
    note,
    pairCode,
    expiresAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'invites';
  @override
  VerificationContext validateIntegrity(
    Insertable<InviteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('space_id')) {
      context.handle(
        _spaceIdMeta,
        spaceId.isAcceptableOrUnknown(data['space_id']!, _spaceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_spaceIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('pair_code')) {
      context.handle(
        _pairCodeMeta,
        pairCode.isAcceptableOrUnknown(data['pair_code']!, _pairCodeMeta),
      );
    }
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    } else if (isInserting) {
      context.missing(_expiresAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  InviteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InviteRow(
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      spaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}space_id'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      pairCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pair_code'],
      ),
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expires_at'],
      )!,
    );
  }

  @override
  Invites createAlias(String alias) {
    return Invites(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class InviteRow extends DataClass implements Insertable<InviteRow> {
  final String code;
  final String spaceId;
  final String role;
  final String? note;
  final String? pairCode;
  final int expiresAt;
  const InviteRow({
    required this.code,
    required this.spaceId,
    required this.role,
    this.note,
    this.pairCode,
    required this.expiresAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code'] = Variable<String>(code);
    map['space_id'] = Variable<String>(spaceId);
    map['role'] = Variable<String>(role);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || pairCode != null) {
      map['pair_code'] = Variable<String>(pairCode);
    }
    map['expires_at'] = Variable<int>(expiresAt);
    return map;
  }

  InvitesCompanion toCompanion(bool nullToAbsent) {
    return InvitesCompanion(
      code: Value(code),
      spaceId: Value(spaceId),
      role: Value(role),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      pairCode: pairCode == null && nullToAbsent
          ? const Value.absent()
          : Value(pairCode),
      expiresAt: Value(expiresAt),
    );
  }

  factory InviteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InviteRow(
      code: serializer.fromJson<String>(json['code']),
      spaceId: serializer.fromJson<String>(json['space_id']),
      role: serializer.fromJson<String>(json['role']),
      note: serializer.fromJson<String?>(json['note']),
      pairCode: serializer.fromJson<String?>(json['pair_code']),
      expiresAt: serializer.fromJson<int>(json['expires_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<String>(code),
      'space_id': serializer.toJson<String>(spaceId),
      'role': serializer.toJson<String>(role),
      'note': serializer.toJson<String?>(note),
      'pair_code': serializer.toJson<String?>(pairCode),
      'expires_at': serializer.toJson<int>(expiresAt),
    };
  }

  InviteRow copyWith({
    String? code,
    String? spaceId,
    String? role,
    Value<String?> note = const Value.absent(),
    Value<String?> pairCode = const Value.absent(),
    int? expiresAt,
  }) => InviteRow(
    code: code ?? this.code,
    spaceId: spaceId ?? this.spaceId,
    role: role ?? this.role,
    note: note.present ? note.value : this.note,
    pairCode: pairCode.present ? pairCode.value : this.pairCode,
    expiresAt: expiresAt ?? this.expiresAt,
  );
  InviteRow copyWithCompanion(InvitesCompanion data) {
    return InviteRow(
      code: data.code.present ? data.code.value : this.code,
      spaceId: data.spaceId.present ? data.spaceId.value : this.spaceId,
      role: data.role.present ? data.role.value : this.role,
      note: data.note.present ? data.note.value : this.note,
      pairCode: data.pairCode.present ? data.pairCode.value : this.pairCode,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InviteRow(')
          ..write('code: $code, ')
          ..write('spaceId: $spaceId, ')
          ..write('role: $role, ')
          ..write('note: $note, ')
          ..write('pairCode: $pairCode, ')
          ..write('expiresAt: $expiresAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(code, spaceId, role, note, pairCode, expiresAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InviteRow &&
          other.code == this.code &&
          other.spaceId == this.spaceId &&
          other.role == this.role &&
          other.note == this.note &&
          other.pairCode == this.pairCode &&
          other.expiresAt == this.expiresAt);
}

class InvitesCompanion extends UpdateCompanion<InviteRow> {
  final Value<String> code;
  final Value<String> spaceId;
  final Value<String> role;
  final Value<String?> note;
  final Value<String?> pairCode;
  final Value<int> expiresAt;
  final Value<int> rowid;
  const InvitesCompanion({
    this.code = const Value.absent(),
    this.spaceId = const Value.absent(),
    this.role = const Value.absent(),
    this.note = const Value.absent(),
    this.pairCode = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InvitesCompanion.insert({
    required String code,
    required String spaceId,
    required String role,
    this.note = const Value.absent(),
    this.pairCode = const Value.absent(),
    required int expiresAt,
    this.rowid = const Value.absent(),
  }) : code = Value(code),
       spaceId = Value(spaceId),
       role = Value(role),
       expiresAt = Value(expiresAt);
  static Insertable<InviteRow> custom({
    Expression<String>? code,
    Expression<String>? spaceId,
    Expression<String>? role,
    Expression<String>? note,
    Expression<String>? pairCode,
    Expression<int>? expiresAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (spaceId != null) 'space_id': spaceId,
      if (role != null) 'role': role,
      if (note != null) 'note': note,
      if (pairCode != null) 'pair_code': pairCode,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InvitesCompanion copyWith({
    Value<String>? code,
    Value<String>? spaceId,
    Value<String>? role,
    Value<String?>? note,
    Value<String?>? pairCode,
    Value<int>? expiresAt,
    Value<int>? rowid,
  }) {
    return InvitesCompanion(
      code: code ?? this.code,
      spaceId: spaceId ?? this.spaceId,
      role: role ?? this.role,
      note: note ?? this.note,
      pairCode: pairCode ?? this.pairCode,
      expiresAt: expiresAt ?? this.expiresAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (spaceId.present) {
      map['space_id'] = Variable<String>(spaceId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (pairCode.present) {
      map['pair_code'] = Variable<String>(pairCode.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<int>(expiresAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvitesCompanion(')
          ..write('code: $code, ')
          ..write('spaceId: $spaceId, ')
          ..write('role: $role, ')
          ..write('note: $note, ')
          ..write('pairCode: $pairCode, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Routines extends Table with TableInfo<Routines, RoutineRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Routines(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _spaceIdMeta = const VerificationMeta(
    'spaceId',
  );
  late final GeneratedColumn<String> spaceId = GeneratedColumn<String>(
    'space_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES spaces(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _packMeta = const VerificationMeta('pack');
  late final GeneratedColumn<String> pack = GeneratedColumn<String>(
    'pack',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _prayerMeta = const VerificationMeta('prayer');
  late final GeneratedColumn<String> prayer = GeneratedColumn<String>(
    'prayer',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (kind IN (\'tick\', \'count\', \'timer\', \'clock\', \'steps\', \'rating\'))',
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (status IN (\'proposed\', \'active\', \'archived\'))',
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _colourMeta = const VerificationMeta('colour');
  late final GeneratedColumn<String> colour = GeneratedColumn<String>(
    'colour',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'indigo\'',
    defaultValue: const CustomExpression('\'indigo\''),
  );
  static const VerificationMeta _timeZoneMeta = const VerificationMeta(
    'timeZone',
  );
  late final GeneratedColumn<String> timeZone = GeneratedColumn<String>(
    'time_zone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _changedByMeta = const VerificationMeta(
    'changedBy',
  );
  late final GeneratedColumn<String> changedBy = GeneratedColumn<String>(
    'changed_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _whyMeta = const VerificationMeta('why');
  late final GeneratedColumn<String> why = GeneratedColumn<String>(
    'why',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (length(why) <= 140)',
  );
  static const VerificationMeta _sharedFromMeta = const VerificationMeta(
    'sharedFrom',
  );
  late final GeneratedColumn<String> sharedFrom = GeneratedColumn<String>(
    'shared_from',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    spaceId,
    title,
    icon,
    pack,
    prayer,
    kind,
    unit,
    status,
    sortOrder,
    createdBy,
    createdAt,
    updatedAt,
    colour,
    timeZone,
    changedBy,
    why,
    sharedFrom,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routines';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoutineRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('space_id')) {
      context.handle(
        _spaceIdMeta,
        spaceId.isAcceptableOrUnknown(data['space_id']!, _spaceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_spaceIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    } else if (isInserting) {
      context.missing(_iconMeta);
    }
    if (data.containsKey('pack')) {
      context.handle(
        _packMeta,
        pack.isAcceptableOrUnknown(data['pack']!, _packMeta),
      );
    }
    if (data.containsKey('prayer')) {
      context.handle(
        _prayerMeta,
        prayer.isAcceptableOrUnknown(data['prayer']!, _prayerMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('colour')) {
      context.handle(
        _colourMeta,
        colour.isAcceptableOrUnknown(data['colour']!, _colourMeta),
      );
    }
    if (data.containsKey('time_zone')) {
      context.handle(
        _timeZoneMeta,
        timeZone.isAcceptableOrUnknown(data['time_zone']!, _timeZoneMeta),
      );
    }
    if (data.containsKey('changed_by')) {
      context.handle(
        _changedByMeta,
        changedBy.isAcceptableOrUnknown(data['changed_by']!, _changedByMeta),
      );
    }
    if (data.containsKey('why')) {
      context.handle(
        _whyMeta,
        why.isAcceptableOrUnknown(data['why']!, _whyMeta),
      );
    }
    if (data.containsKey('shared_from')) {
      context.handle(
        _sharedFromMeta,
        sharedFrom.isAcceptableOrUnknown(data['shared_from']!, _sharedFromMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RoutineRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoutineRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      spaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}space_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      pack: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pack'],
      ),
      prayer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prayer'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      colour: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}colour'],
      )!,
      timeZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone'],
      ),
      changedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}changed_by'],
      ),
      why: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}why'],
      ),
      sharedFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shared_from'],
      ),
    );
  }

  @override
  Routines createAlias(String alias) {
    return Routines(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class RoutineRow extends DataClass implements Insertable<RoutineRow> {
  final String id;
  final String spaceId;
  final String title;
  final String icon;
  final String? pack;
  final String? prayer;
  final String kind;
  final String? unit;
  final String status;
  final int sortOrder;
  final String? createdBy;
  final int createdAt;
  final int updatedAt;

  /// A name from design/tokens.json. The zone is null when it follows the doer.
  final String colour;
  final String? timeZone;

  /// Who changed it last, why it was suggested, and since when others see it.
  final String? changedBy;
  final String? why;
  final String? sharedFrom;
  const RoutineRow({
    required this.id,
    required this.spaceId,
    required this.title,
    required this.icon,
    this.pack,
    this.prayer,
    required this.kind,
    this.unit,
    required this.status,
    required this.sortOrder,
    this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    required this.colour,
    this.timeZone,
    this.changedBy,
    this.why,
    this.sharedFrom,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['space_id'] = Variable<String>(spaceId);
    map['title'] = Variable<String>(title);
    map['icon'] = Variable<String>(icon);
    if (!nullToAbsent || pack != null) {
      map['pack'] = Variable<String>(pack);
    }
    if (!nullToAbsent || prayer != null) {
      map['prayer'] = Variable<String>(prayer);
    }
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || unit != null) {
      map['unit'] = Variable<String>(unit);
    }
    map['status'] = Variable<String>(status);
    map['sort_order'] = Variable<int>(sortOrder);
    if (!nullToAbsent || createdBy != null) {
      map['created_by'] = Variable<String>(createdBy);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['colour'] = Variable<String>(colour);
    if (!nullToAbsent || timeZone != null) {
      map['time_zone'] = Variable<String>(timeZone);
    }
    if (!nullToAbsent || changedBy != null) {
      map['changed_by'] = Variable<String>(changedBy);
    }
    if (!nullToAbsent || why != null) {
      map['why'] = Variable<String>(why);
    }
    if (!nullToAbsent || sharedFrom != null) {
      map['shared_from'] = Variable<String>(sharedFrom);
    }
    return map;
  }

  RoutinesCompanion toCompanion(bool nullToAbsent) {
    return RoutinesCompanion(
      id: Value(id),
      spaceId: Value(spaceId),
      title: Value(title),
      icon: Value(icon),
      pack: pack == null && nullToAbsent ? const Value.absent() : Value(pack),
      prayer: prayer == null && nullToAbsent
          ? const Value.absent()
          : Value(prayer),
      kind: Value(kind),
      unit: unit == null && nullToAbsent ? const Value.absent() : Value(unit),
      status: Value(status),
      sortOrder: Value(sortOrder),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      colour: Value(colour),
      timeZone: timeZone == null && nullToAbsent
          ? const Value.absent()
          : Value(timeZone),
      changedBy: changedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(changedBy),
      why: why == null && nullToAbsent ? const Value.absent() : Value(why),
      sharedFrom: sharedFrom == null && nullToAbsent
          ? const Value.absent()
          : Value(sharedFrom),
    );
  }

  factory RoutineRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoutineRow(
      id: serializer.fromJson<String>(json['id']),
      spaceId: serializer.fromJson<String>(json['space_id']),
      title: serializer.fromJson<String>(json['title']),
      icon: serializer.fromJson<String>(json['icon']),
      pack: serializer.fromJson<String?>(json['pack']),
      prayer: serializer.fromJson<String?>(json['prayer']),
      kind: serializer.fromJson<String>(json['kind']),
      unit: serializer.fromJson<String?>(json['unit']),
      status: serializer.fromJson<String>(json['status']),
      sortOrder: serializer.fromJson<int>(json['sort_order']),
      createdBy: serializer.fromJson<String?>(json['created_by']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      colour: serializer.fromJson<String>(json['colour']),
      timeZone: serializer.fromJson<String?>(json['time_zone']),
      changedBy: serializer.fromJson<String?>(json['changed_by']),
      why: serializer.fromJson<String?>(json['why']),
      sharedFrom: serializer.fromJson<String?>(json['shared_from']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'space_id': serializer.toJson<String>(spaceId),
      'title': serializer.toJson<String>(title),
      'icon': serializer.toJson<String>(icon),
      'pack': serializer.toJson<String?>(pack),
      'prayer': serializer.toJson<String?>(prayer),
      'kind': serializer.toJson<String>(kind),
      'unit': serializer.toJson<String?>(unit),
      'status': serializer.toJson<String>(status),
      'sort_order': serializer.toJson<int>(sortOrder),
      'created_by': serializer.toJson<String?>(createdBy),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'colour': serializer.toJson<String>(colour),
      'time_zone': serializer.toJson<String?>(timeZone),
      'changed_by': serializer.toJson<String?>(changedBy),
      'why': serializer.toJson<String?>(why),
      'shared_from': serializer.toJson<String?>(sharedFrom),
    };
  }

  RoutineRow copyWith({
    String? id,
    String? spaceId,
    String? title,
    String? icon,
    Value<String?> pack = const Value.absent(),
    Value<String?> prayer = const Value.absent(),
    String? kind,
    Value<String?> unit = const Value.absent(),
    String? status,
    int? sortOrder,
    Value<String?> createdBy = const Value.absent(),
    int? createdAt,
    int? updatedAt,
    String? colour,
    Value<String?> timeZone = const Value.absent(),
    Value<String?> changedBy = const Value.absent(),
    Value<String?> why = const Value.absent(),
    Value<String?> sharedFrom = const Value.absent(),
  }) => RoutineRow(
    id: id ?? this.id,
    spaceId: spaceId ?? this.spaceId,
    title: title ?? this.title,
    icon: icon ?? this.icon,
    pack: pack.present ? pack.value : this.pack,
    prayer: prayer.present ? prayer.value : this.prayer,
    kind: kind ?? this.kind,
    unit: unit.present ? unit.value : this.unit,
    status: status ?? this.status,
    sortOrder: sortOrder ?? this.sortOrder,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    colour: colour ?? this.colour,
    timeZone: timeZone.present ? timeZone.value : this.timeZone,
    changedBy: changedBy.present ? changedBy.value : this.changedBy,
    why: why.present ? why.value : this.why,
    sharedFrom: sharedFrom.present ? sharedFrom.value : this.sharedFrom,
  );
  RoutineRow copyWithCompanion(RoutinesCompanion data) {
    return RoutineRow(
      id: data.id.present ? data.id.value : this.id,
      spaceId: data.spaceId.present ? data.spaceId.value : this.spaceId,
      title: data.title.present ? data.title.value : this.title,
      icon: data.icon.present ? data.icon.value : this.icon,
      pack: data.pack.present ? data.pack.value : this.pack,
      prayer: data.prayer.present ? data.prayer.value : this.prayer,
      kind: data.kind.present ? data.kind.value : this.kind,
      unit: data.unit.present ? data.unit.value : this.unit,
      status: data.status.present ? data.status.value : this.status,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      colour: data.colour.present ? data.colour.value : this.colour,
      timeZone: data.timeZone.present ? data.timeZone.value : this.timeZone,
      changedBy: data.changedBy.present ? data.changedBy.value : this.changedBy,
      why: data.why.present ? data.why.value : this.why,
      sharedFrom: data.sharedFrom.present
          ? data.sharedFrom.value
          : this.sharedFrom,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoutineRow(')
          ..write('id: $id, ')
          ..write('spaceId: $spaceId, ')
          ..write('title: $title, ')
          ..write('icon: $icon, ')
          ..write('pack: $pack, ')
          ..write('prayer: $prayer, ')
          ..write('kind: $kind, ')
          ..write('unit: $unit, ')
          ..write('status: $status, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('colour: $colour, ')
          ..write('timeZone: $timeZone, ')
          ..write('changedBy: $changedBy, ')
          ..write('why: $why, ')
          ..write('sharedFrom: $sharedFrom')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    spaceId,
    title,
    icon,
    pack,
    prayer,
    kind,
    unit,
    status,
    sortOrder,
    createdBy,
    createdAt,
    updatedAt,
    colour,
    timeZone,
    changedBy,
    why,
    sharedFrom,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoutineRow &&
          other.id == this.id &&
          other.spaceId == this.spaceId &&
          other.title == this.title &&
          other.icon == this.icon &&
          other.pack == this.pack &&
          other.prayer == this.prayer &&
          other.kind == this.kind &&
          other.unit == this.unit &&
          other.status == this.status &&
          other.sortOrder == this.sortOrder &&
          other.createdBy == this.createdBy &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.colour == this.colour &&
          other.timeZone == this.timeZone &&
          other.changedBy == this.changedBy &&
          other.why == this.why &&
          other.sharedFrom == this.sharedFrom);
}

class RoutinesCompanion extends UpdateCompanion<RoutineRow> {
  final Value<String> id;
  final Value<String> spaceId;
  final Value<String> title;
  final Value<String> icon;
  final Value<String?> pack;
  final Value<String?> prayer;
  final Value<String> kind;
  final Value<String?> unit;
  final Value<String> status;
  final Value<int> sortOrder;
  final Value<String?> createdBy;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<String> colour;
  final Value<String?> timeZone;
  final Value<String?> changedBy;
  final Value<String?> why;
  final Value<String?> sharedFrom;
  final Value<int> rowid;
  const RoutinesCompanion({
    this.id = const Value.absent(),
    this.spaceId = const Value.absent(),
    this.title = const Value.absent(),
    this.icon = const Value.absent(),
    this.pack = const Value.absent(),
    this.prayer = const Value.absent(),
    this.kind = const Value.absent(),
    this.unit = const Value.absent(),
    this.status = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.colour = const Value.absent(),
    this.timeZone = const Value.absent(),
    this.changedBy = const Value.absent(),
    this.why = const Value.absent(),
    this.sharedFrom = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoutinesCompanion.insert({
    required String id,
    required String spaceId,
    required String title,
    required String icon,
    this.pack = const Value.absent(),
    this.prayer = const Value.absent(),
    required String kind,
    this.unit = const Value.absent(),
    required String status,
    this.sortOrder = const Value.absent(),
    this.createdBy = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.colour = const Value.absent(),
    this.timeZone = const Value.absent(),
    this.changedBy = const Value.absent(),
    this.why = const Value.absent(),
    this.sharedFrom = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       spaceId = Value(spaceId),
       title = Value(title),
       icon = Value(icon),
       kind = Value(kind),
       status = Value(status),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<RoutineRow> custom({
    Expression<String>? id,
    Expression<String>? spaceId,
    Expression<String>? title,
    Expression<String>? icon,
    Expression<String>? pack,
    Expression<String>? prayer,
    Expression<String>? kind,
    Expression<String>? unit,
    Expression<String>? status,
    Expression<int>? sortOrder,
    Expression<String>? createdBy,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? colour,
    Expression<String>? timeZone,
    Expression<String>? changedBy,
    Expression<String>? why,
    Expression<String>? sharedFrom,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (spaceId != null) 'space_id': spaceId,
      if (title != null) 'title': title,
      if (icon != null) 'icon': icon,
      if (pack != null) 'pack': pack,
      if (prayer != null) 'prayer': prayer,
      if (kind != null) 'kind': kind,
      if (unit != null) 'unit': unit,
      if (status != null) 'status': status,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdBy != null) 'created_by': createdBy,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (colour != null) 'colour': colour,
      if (timeZone != null) 'time_zone': timeZone,
      if (changedBy != null) 'changed_by': changedBy,
      if (why != null) 'why': why,
      if (sharedFrom != null) 'shared_from': sharedFrom,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoutinesCompanion copyWith({
    Value<String>? id,
    Value<String>? spaceId,
    Value<String>? title,
    Value<String>? icon,
    Value<String?>? pack,
    Value<String?>? prayer,
    Value<String>? kind,
    Value<String?>? unit,
    Value<String>? status,
    Value<int>? sortOrder,
    Value<String?>? createdBy,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<String>? colour,
    Value<String?>? timeZone,
    Value<String?>? changedBy,
    Value<String?>? why,
    Value<String?>? sharedFrom,
    Value<int>? rowid,
  }) {
    return RoutinesCompanion(
      id: id ?? this.id,
      spaceId: spaceId ?? this.spaceId,
      title: title ?? this.title,
      icon: icon ?? this.icon,
      pack: pack ?? this.pack,
      prayer: prayer ?? this.prayer,
      kind: kind ?? this.kind,
      unit: unit ?? this.unit,
      status: status ?? this.status,
      sortOrder: sortOrder ?? this.sortOrder,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      colour: colour ?? this.colour,
      timeZone: timeZone ?? this.timeZone,
      changedBy: changedBy ?? this.changedBy,
      why: why ?? this.why,
      sharedFrom: sharedFrom ?? this.sharedFrom,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (spaceId.present) {
      map['space_id'] = Variable<String>(spaceId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (pack.present) {
      map['pack'] = Variable<String>(pack.value);
    }
    if (prayer.present) {
      map['prayer'] = Variable<String>(prayer.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (colour.present) {
      map['colour'] = Variable<String>(colour.value);
    }
    if (timeZone.present) {
      map['time_zone'] = Variable<String>(timeZone.value);
    }
    if (changedBy.present) {
      map['changed_by'] = Variable<String>(changedBy.value);
    }
    if (why.present) {
      map['why'] = Variable<String>(why.value);
    }
    if (sharedFrom.present) {
      map['shared_from'] = Variable<String>(sharedFrom.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutinesCompanion(')
          ..write('id: $id, ')
          ..write('spaceId: $spaceId, ')
          ..write('title: $title, ')
          ..write('icon: $icon, ')
          ..write('pack: $pack, ')
          ..write('prayer: $prayer, ')
          ..write('kind: $kind, ')
          ..write('unit: $unit, ')
          ..write('status: $status, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('colour: $colour, ')
          ..write('timeZone: $timeZone, ')
          ..write('changedBy: $changedBy, ')
          ..write('why: $why, ')
          ..write('sharedFrom: $sharedFrom, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class RoutineVersions extends Table
    with TableInfo<RoutineVersions, RoutineVersionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  RoutineVersions(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  late final GeneratedColumn<String> routineId = GeneratedColumn<String>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES routines(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _fromDayMeta = const VerificationMeta(
    'fromDay',
  );
  late final GeneratedColumn<String> fromDay = GeneratedColumn<String>(
    'from_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _repeatMeta = const VerificationMeta('repeat');
  late final GeneratedColumn<String> repeat = GeneratedColumn<String>(
    'repeat',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  late final GeneratedColumn<double> target = GeneratedColumn<double>(
    'target',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1',
    defaultValue: const CustomExpression('1'),
  );
  static const VerificationMeta _slotsMeta = const VerificationMeta('slots');
  late final GeneratedColumn<String> slots = GeneratedColumn<String>(
    'slots',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _stepsMeta = const VerificationMeta('steps');
  late final GeneratedColumn<String> steps = GeneratedColumn<String>(
    'steps',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _quickAddMeta = const VerificationMeta(
    'quickAdd',
  );
  late final GeneratedColumn<String> quickAdd = GeneratedColumn<String>(
    'quick_add',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _untilDayMeta = const VerificationMeta(
    'untilDay',
  );
  late final GeneratedColumn<String> untilDay = GeneratedColumn<String>(
    'until_day',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    routineId,
    fromDay,
    repeat,
    target,
    slots,
    steps,
    quickAdd,
    untilDay,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routine_versions';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoutineVersionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('from_day')) {
      context.handle(
        _fromDayMeta,
        fromDay.isAcceptableOrUnknown(data['from_day']!, _fromDayMeta),
      );
    } else if (isInserting) {
      context.missing(_fromDayMeta);
    }
    if (data.containsKey('repeat')) {
      context.handle(
        _repeatMeta,
        repeat.isAcceptableOrUnknown(data['repeat']!, _repeatMeta),
      );
    } else if (isInserting) {
      context.missing(_repeatMeta);
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    }
    if (data.containsKey('slots')) {
      context.handle(
        _slotsMeta,
        slots.isAcceptableOrUnknown(data['slots']!, _slotsMeta),
      );
    } else if (isInserting) {
      context.missing(_slotsMeta);
    }
    if (data.containsKey('steps')) {
      context.handle(
        _stepsMeta,
        steps.isAcceptableOrUnknown(data['steps']!, _stepsMeta),
      );
    }
    if (data.containsKey('quick_add')) {
      context.handle(
        _quickAddMeta,
        quickAdd.isAcceptableOrUnknown(data['quick_add']!, _quickAddMeta),
      );
    }
    if (data.containsKey('until_day')) {
      context.handle(
        _untilDayMeta,
        untilDay.isAcceptableOrUnknown(data['until_day']!, _untilDayMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {routineId, fromDay};
  @override
  RoutineVersionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoutineVersionRow(
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}routine_id'],
      )!,
      fromDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_day'],
      )!,
      repeat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repeat'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target'],
      )!,
      slots: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slots'],
      )!,
      steps: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}steps'],
      ),
      quickAdd: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quick_add'],
      ),
      untilDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}until_day'],
      ),
    );
  }

  @override
  RoutineVersions createAlias(String alias) {
    return RoutineVersions(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY (routine_id, from_day)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class RoutineVersionRow extends DataClass
    implements Insertable<RoutineVersionRow> {
  final String routineId;
  final String fromDay;
  final String repeat;
  final double target;
  final String slots;
  final String? steps;
  final String? quickAdd;
  final String? untilDay;
  const RoutineVersionRow({
    required this.routineId,
    required this.fromDay,
    required this.repeat,
    required this.target,
    required this.slots,
    this.steps,
    this.quickAdd,
    this.untilDay,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['routine_id'] = Variable<String>(routineId);
    map['from_day'] = Variable<String>(fromDay);
    map['repeat'] = Variable<String>(repeat);
    map['target'] = Variable<double>(target);
    map['slots'] = Variable<String>(slots);
    if (!nullToAbsent || steps != null) {
      map['steps'] = Variable<String>(steps);
    }
    if (!nullToAbsent || quickAdd != null) {
      map['quick_add'] = Variable<String>(quickAdd);
    }
    if (!nullToAbsent || untilDay != null) {
      map['until_day'] = Variable<String>(untilDay);
    }
    return map;
  }

  RoutineVersionsCompanion toCompanion(bool nullToAbsent) {
    return RoutineVersionsCompanion(
      routineId: Value(routineId),
      fromDay: Value(fromDay),
      repeat: Value(repeat),
      target: Value(target),
      slots: Value(slots),
      steps: steps == null && nullToAbsent
          ? const Value.absent()
          : Value(steps),
      quickAdd: quickAdd == null && nullToAbsent
          ? const Value.absent()
          : Value(quickAdd),
      untilDay: untilDay == null && nullToAbsent
          ? const Value.absent()
          : Value(untilDay),
    );
  }

  factory RoutineVersionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoutineVersionRow(
      routineId: serializer.fromJson<String>(json['routine_id']),
      fromDay: serializer.fromJson<String>(json['from_day']),
      repeat: serializer.fromJson<String>(json['repeat']),
      target: serializer.fromJson<double>(json['target']),
      slots: serializer.fromJson<String>(json['slots']),
      steps: serializer.fromJson<String?>(json['steps']),
      quickAdd: serializer.fromJson<String?>(json['quick_add']),
      untilDay: serializer.fromJson<String?>(json['until_day']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'routine_id': serializer.toJson<String>(routineId),
      'from_day': serializer.toJson<String>(fromDay),
      'repeat': serializer.toJson<String>(repeat),
      'target': serializer.toJson<double>(target),
      'slots': serializer.toJson<String>(slots),
      'steps': serializer.toJson<String?>(steps),
      'quick_add': serializer.toJson<String?>(quickAdd),
      'until_day': serializer.toJson<String?>(untilDay),
    };
  }

  RoutineVersionRow copyWith({
    String? routineId,
    String? fromDay,
    String? repeat,
    double? target,
    String? slots,
    Value<String?> steps = const Value.absent(),
    Value<String?> quickAdd = const Value.absent(),
    Value<String?> untilDay = const Value.absent(),
  }) => RoutineVersionRow(
    routineId: routineId ?? this.routineId,
    fromDay: fromDay ?? this.fromDay,
    repeat: repeat ?? this.repeat,
    target: target ?? this.target,
    slots: slots ?? this.slots,
    steps: steps.present ? steps.value : this.steps,
    quickAdd: quickAdd.present ? quickAdd.value : this.quickAdd,
    untilDay: untilDay.present ? untilDay.value : this.untilDay,
  );
  RoutineVersionRow copyWithCompanion(RoutineVersionsCompanion data) {
    return RoutineVersionRow(
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      fromDay: data.fromDay.present ? data.fromDay.value : this.fromDay,
      repeat: data.repeat.present ? data.repeat.value : this.repeat,
      target: data.target.present ? data.target.value : this.target,
      slots: data.slots.present ? data.slots.value : this.slots,
      steps: data.steps.present ? data.steps.value : this.steps,
      quickAdd: data.quickAdd.present ? data.quickAdd.value : this.quickAdd,
      untilDay: data.untilDay.present ? data.untilDay.value : this.untilDay,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoutineVersionRow(')
          ..write('routineId: $routineId, ')
          ..write('fromDay: $fromDay, ')
          ..write('repeat: $repeat, ')
          ..write('target: $target, ')
          ..write('slots: $slots, ')
          ..write('steps: $steps, ')
          ..write('quickAdd: $quickAdd, ')
          ..write('untilDay: $untilDay')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    routineId,
    fromDay,
    repeat,
    target,
    slots,
    steps,
    quickAdd,
    untilDay,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoutineVersionRow &&
          other.routineId == this.routineId &&
          other.fromDay == this.fromDay &&
          other.repeat == this.repeat &&
          other.target == this.target &&
          other.slots == this.slots &&
          other.steps == this.steps &&
          other.quickAdd == this.quickAdd &&
          other.untilDay == this.untilDay);
}

class RoutineVersionsCompanion extends UpdateCompanion<RoutineVersionRow> {
  final Value<String> routineId;
  final Value<String> fromDay;
  final Value<String> repeat;
  final Value<double> target;
  final Value<String> slots;
  final Value<String?> steps;
  final Value<String?> quickAdd;
  final Value<String?> untilDay;
  final Value<int> rowid;
  const RoutineVersionsCompanion({
    this.routineId = const Value.absent(),
    this.fromDay = const Value.absent(),
    this.repeat = const Value.absent(),
    this.target = const Value.absent(),
    this.slots = const Value.absent(),
    this.steps = const Value.absent(),
    this.quickAdd = const Value.absent(),
    this.untilDay = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoutineVersionsCompanion.insert({
    required String routineId,
    required String fromDay,
    required String repeat,
    this.target = const Value.absent(),
    required String slots,
    this.steps = const Value.absent(),
    this.quickAdd = const Value.absent(),
    this.untilDay = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : routineId = Value(routineId),
       fromDay = Value(fromDay),
       repeat = Value(repeat),
       slots = Value(slots);
  static Insertable<RoutineVersionRow> custom({
    Expression<String>? routineId,
    Expression<String>? fromDay,
    Expression<String>? repeat,
    Expression<double>? target,
    Expression<String>? slots,
    Expression<String>? steps,
    Expression<String>? quickAdd,
    Expression<String>? untilDay,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (routineId != null) 'routine_id': routineId,
      if (fromDay != null) 'from_day': fromDay,
      if (repeat != null) 'repeat': repeat,
      if (target != null) 'target': target,
      if (slots != null) 'slots': slots,
      if (steps != null) 'steps': steps,
      if (quickAdd != null) 'quick_add': quickAdd,
      if (untilDay != null) 'until_day': untilDay,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoutineVersionsCompanion copyWith({
    Value<String>? routineId,
    Value<String>? fromDay,
    Value<String>? repeat,
    Value<double>? target,
    Value<String>? slots,
    Value<String?>? steps,
    Value<String?>? quickAdd,
    Value<String?>? untilDay,
    Value<int>? rowid,
  }) {
    return RoutineVersionsCompanion(
      routineId: routineId ?? this.routineId,
      fromDay: fromDay ?? this.fromDay,
      repeat: repeat ?? this.repeat,
      target: target ?? this.target,
      slots: slots ?? this.slots,
      steps: steps ?? this.steps,
      quickAdd: quickAdd ?? this.quickAdd,
      untilDay: untilDay ?? this.untilDay,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (routineId.present) {
      map['routine_id'] = Variable<String>(routineId.value);
    }
    if (fromDay.present) {
      map['from_day'] = Variable<String>(fromDay.value);
    }
    if (repeat.present) {
      map['repeat'] = Variable<String>(repeat.value);
    }
    if (target.present) {
      map['target'] = Variable<double>(target.value);
    }
    if (slots.present) {
      map['slots'] = Variable<String>(slots.value);
    }
    if (steps.present) {
      map['steps'] = Variable<String>(steps.value);
    }
    if (quickAdd.present) {
      map['quick_add'] = Variable<String>(quickAdd.value);
    }
    if (untilDay.present) {
      map['until_day'] = Variable<String>(untilDay.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutineVersionsCompanion(')
          ..write('routineId: $routineId, ')
          ..write('fromDay: $fromDay, ')
          ..write('repeat: $repeat, ')
          ..write('target: $target, ')
          ..write('slots: $slots, ')
          ..write('steps: $steps, ')
          ..write('quickAdd: $quickAdd, ')
          ..write('untilDay: $untilDay, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Events extends Table with TableInfo<Events, EventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Events(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _spaceIdMeta = const VerificationMeta(
    'spaceId',
  );
  late final GeneratedColumn<String> spaceId = GeneratedColumn<String>(
    'space_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES spaces(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  late final GeneratedColumn<String> routineId = GeneratedColumn<String>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES routines(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  late final GeneratedColumn<int> slot = GeneratedColumn<int>(
    'slot',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK ("action" IN (\'done\', \'skip\', \'excuse\', \'void\', \'confirm\'))',
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1',
    defaultValue: const CustomExpression('1'),
  );
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
    'detail',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _targetEventMeta = const VerificationMeta(
    'targetEvent',
  );
  late final GeneratedColumn<String> targetEvent = GeneratedColumn<String>(
    'target_event',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _doneAtMeta = const VerificationMeta('doneAt');
  late final GeneratedColumn<int> doneAt = GeneratedColumn<int>(
    'done_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _loggedAtMeta = const VerificationMeta(
    'loggedAt',
  );
  late final GeneratedColumn<int> loggedAt = GeneratedColumn<int>(
    'logged_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _zoneMeta = const VerificationMeta('zone');
  late final GeneratedColumn<String> zone = GeneratedColumn<String>(
    'zone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (source IN (\'app\', \'reminder\', \'widget\', \'later\'))',
  );
  static const VerificationMeta _actorUidMeta = const VerificationMeta(
    'actorUid',
  );
  late final GeneratedColumn<String> actorUid = GeneratedColumn<String>(
    'actor_uid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    spaceId,
    routineId,
    day,
    slot,
    action,
    amount,
    detail,
    targetEvent,
    doneAt,
    loggedAt,
    zone,
    source,
    actorUid,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'events';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('space_id')) {
      context.handle(
        _spaceIdMeta,
        spaceId.isAcceptableOrUnknown(data['space_id']!, _spaceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_spaceIdMeta);
    }
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    }
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    if (data.containsKey('detail')) {
      context.handle(
        _detailMeta,
        detail.isAcceptableOrUnknown(data['detail']!, _detailMeta),
      );
    }
    if (data.containsKey('target_event')) {
      context.handle(
        _targetEventMeta,
        targetEvent.isAcceptableOrUnknown(
          data['target_event']!,
          _targetEventMeta,
        ),
      );
    }
    if (data.containsKey('done_at')) {
      context.handle(
        _doneAtMeta,
        doneAt.isAcceptableOrUnknown(data['done_at']!, _doneAtMeta),
      );
    } else if (isInserting) {
      context.missing(_doneAtMeta);
    }
    if (data.containsKey('logged_at')) {
      context.handle(
        _loggedAtMeta,
        loggedAt.isAcceptableOrUnknown(data['logged_at']!, _loggedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_loggedAtMeta);
    }
    if (data.containsKey('zone')) {
      context.handle(
        _zoneMeta,
        zone.isAcceptableOrUnknown(data['zone']!, _zoneMeta),
      );
    } else if (isInserting) {
      context.missing(_zoneMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('actor_uid')) {
      context.handle(
        _actorUidMeta,
        actorUid.isAcceptableOrUnknown(data['actor_uid']!, _actorUidMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      spaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}space_id'],
      )!,
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}routine_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}slot'],
      )!,
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      detail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail'],
      ),
      targetEvent: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_event'],
      ),
      doneAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}done_at'],
      )!,
      loggedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}logged_at'],
      )!,
      zone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}zone'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      actorUid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actor_uid'],
      ),
    );
  }

  @override
  Events createAlias(String alias) {
    return Events(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class EventRow extends DataClass implements Insertable<EventRow> {
  final String id;
  final String spaceId;
  final String routineId;
  final String day;
  final int slot;
  final String action;
  final double amount;
  final String? detail;
  final String? targetEvent;
  final int doneAt;
  final int loggedAt;
  final String zone;
  final String source;
  final String? actorUid;
  const EventRow({
    required this.id,
    required this.spaceId,
    required this.routineId,
    required this.day,
    required this.slot,
    required this.action,
    required this.amount,
    this.detail,
    this.targetEvent,
    required this.doneAt,
    required this.loggedAt,
    required this.zone,
    required this.source,
    this.actorUid,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['space_id'] = Variable<String>(spaceId);
    map['routine_id'] = Variable<String>(routineId);
    map['day'] = Variable<String>(day);
    map['slot'] = Variable<int>(slot);
    map['action'] = Variable<String>(action);
    map['amount'] = Variable<double>(amount);
    if (!nullToAbsent || detail != null) {
      map['detail'] = Variable<String>(detail);
    }
    if (!nullToAbsent || targetEvent != null) {
      map['target_event'] = Variable<String>(targetEvent);
    }
    map['done_at'] = Variable<int>(doneAt);
    map['logged_at'] = Variable<int>(loggedAt);
    map['zone'] = Variable<String>(zone);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || actorUid != null) {
      map['actor_uid'] = Variable<String>(actorUid);
    }
    return map;
  }

  EventsCompanion toCompanion(bool nullToAbsent) {
    return EventsCompanion(
      id: Value(id),
      spaceId: Value(spaceId),
      routineId: Value(routineId),
      day: Value(day),
      slot: Value(slot),
      action: Value(action),
      amount: Value(amount),
      detail: detail == null && nullToAbsent
          ? const Value.absent()
          : Value(detail),
      targetEvent: targetEvent == null && nullToAbsent
          ? const Value.absent()
          : Value(targetEvent),
      doneAt: Value(doneAt),
      loggedAt: Value(loggedAt),
      zone: Value(zone),
      source: Value(source),
      actorUid: actorUid == null && nullToAbsent
          ? const Value.absent()
          : Value(actorUid),
    );
  }

  factory EventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventRow(
      id: serializer.fromJson<String>(json['id']),
      spaceId: serializer.fromJson<String>(json['space_id']),
      routineId: serializer.fromJson<String>(json['routine_id']),
      day: serializer.fromJson<String>(json['day']),
      slot: serializer.fromJson<int>(json['slot']),
      action: serializer.fromJson<String>(json['action']),
      amount: serializer.fromJson<double>(json['amount']),
      detail: serializer.fromJson<String?>(json['detail']),
      targetEvent: serializer.fromJson<String?>(json['target_event']),
      doneAt: serializer.fromJson<int>(json['done_at']),
      loggedAt: serializer.fromJson<int>(json['logged_at']),
      zone: serializer.fromJson<String>(json['zone']),
      source: serializer.fromJson<String>(json['source']),
      actorUid: serializer.fromJson<String?>(json['actor_uid']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'space_id': serializer.toJson<String>(spaceId),
      'routine_id': serializer.toJson<String>(routineId),
      'day': serializer.toJson<String>(day),
      'slot': serializer.toJson<int>(slot),
      'action': serializer.toJson<String>(action),
      'amount': serializer.toJson<double>(amount),
      'detail': serializer.toJson<String?>(detail),
      'target_event': serializer.toJson<String?>(targetEvent),
      'done_at': serializer.toJson<int>(doneAt),
      'logged_at': serializer.toJson<int>(loggedAt),
      'zone': serializer.toJson<String>(zone),
      'source': serializer.toJson<String>(source),
      'actor_uid': serializer.toJson<String?>(actorUid),
    };
  }

  EventRow copyWith({
    String? id,
    String? spaceId,
    String? routineId,
    String? day,
    int? slot,
    String? action,
    double? amount,
    Value<String?> detail = const Value.absent(),
    Value<String?> targetEvent = const Value.absent(),
    int? doneAt,
    int? loggedAt,
    String? zone,
    String? source,
    Value<String?> actorUid = const Value.absent(),
  }) => EventRow(
    id: id ?? this.id,
    spaceId: spaceId ?? this.spaceId,
    routineId: routineId ?? this.routineId,
    day: day ?? this.day,
    slot: slot ?? this.slot,
    action: action ?? this.action,
    amount: amount ?? this.amount,
    detail: detail.present ? detail.value : this.detail,
    targetEvent: targetEvent.present ? targetEvent.value : this.targetEvent,
    doneAt: doneAt ?? this.doneAt,
    loggedAt: loggedAt ?? this.loggedAt,
    zone: zone ?? this.zone,
    source: source ?? this.source,
    actorUid: actorUid.present ? actorUid.value : this.actorUid,
  );
  EventRow copyWithCompanion(EventsCompanion data) {
    return EventRow(
      id: data.id.present ? data.id.value : this.id,
      spaceId: data.spaceId.present ? data.spaceId.value : this.spaceId,
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      day: data.day.present ? data.day.value : this.day,
      slot: data.slot.present ? data.slot.value : this.slot,
      action: data.action.present ? data.action.value : this.action,
      amount: data.amount.present ? data.amount.value : this.amount,
      detail: data.detail.present ? data.detail.value : this.detail,
      targetEvent: data.targetEvent.present
          ? data.targetEvent.value
          : this.targetEvent,
      doneAt: data.doneAt.present ? data.doneAt.value : this.doneAt,
      loggedAt: data.loggedAt.present ? data.loggedAt.value : this.loggedAt,
      zone: data.zone.present ? data.zone.value : this.zone,
      source: data.source.present ? data.source.value : this.source,
      actorUid: data.actorUid.present ? data.actorUid.value : this.actorUid,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventRow(')
          ..write('id: $id, ')
          ..write('spaceId: $spaceId, ')
          ..write('routineId: $routineId, ')
          ..write('day: $day, ')
          ..write('slot: $slot, ')
          ..write('action: $action, ')
          ..write('amount: $amount, ')
          ..write('detail: $detail, ')
          ..write('targetEvent: $targetEvent, ')
          ..write('doneAt: $doneAt, ')
          ..write('loggedAt: $loggedAt, ')
          ..write('zone: $zone, ')
          ..write('source: $source, ')
          ..write('actorUid: $actorUid')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    spaceId,
    routineId,
    day,
    slot,
    action,
    amount,
    detail,
    targetEvent,
    doneAt,
    loggedAt,
    zone,
    source,
    actorUid,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventRow &&
          other.id == this.id &&
          other.spaceId == this.spaceId &&
          other.routineId == this.routineId &&
          other.day == this.day &&
          other.slot == this.slot &&
          other.action == this.action &&
          other.amount == this.amount &&
          other.detail == this.detail &&
          other.targetEvent == this.targetEvent &&
          other.doneAt == this.doneAt &&
          other.loggedAt == this.loggedAt &&
          other.zone == this.zone &&
          other.source == this.source &&
          other.actorUid == this.actorUid);
}

class EventsCompanion extends UpdateCompanion<EventRow> {
  final Value<String> id;
  final Value<String> spaceId;
  final Value<String> routineId;
  final Value<String> day;
  final Value<int> slot;
  final Value<String> action;
  final Value<double> amount;
  final Value<String?> detail;
  final Value<String?> targetEvent;
  final Value<int> doneAt;
  final Value<int> loggedAt;
  final Value<String> zone;
  final Value<String> source;
  final Value<String?> actorUid;
  final Value<int> rowid;
  const EventsCompanion({
    this.id = const Value.absent(),
    this.spaceId = const Value.absent(),
    this.routineId = const Value.absent(),
    this.day = const Value.absent(),
    this.slot = const Value.absent(),
    this.action = const Value.absent(),
    this.amount = const Value.absent(),
    this.detail = const Value.absent(),
    this.targetEvent = const Value.absent(),
    this.doneAt = const Value.absent(),
    this.loggedAt = const Value.absent(),
    this.zone = const Value.absent(),
    this.source = const Value.absent(),
    this.actorUid = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EventsCompanion.insert({
    required String id,
    required String spaceId,
    required String routineId,
    required String day,
    this.slot = const Value.absent(),
    required String action,
    this.amount = const Value.absent(),
    this.detail = const Value.absent(),
    this.targetEvent = const Value.absent(),
    required int doneAt,
    required int loggedAt,
    required String zone,
    required String source,
    this.actorUid = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       spaceId = Value(spaceId),
       routineId = Value(routineId),
       day = Value(day),
       action = Value(action),
       doneAt = Value(doneAt),
       loggedAt = Value(loggedAt),
       zone = Value(zone),
       source = Value(source);
  static Insertable<EventRow> custom({
    Expression<String>? id,
    Expression<String>? spaceId,
    Expression<String>? routineId,
    Expression<String>? day,
    Expression<int>? slot,
    Expression<String>? action,
    Expression<double>? amount,
    Expression<String>? detail,
    Expression<String>? targetEvent,
    Expression<int>? doneAt,
    Expression<int>? loggedAt,
    Expression<String>? zone,
    Expression<String>? source,
    Expression<String>? actorUid,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (spaceId != null) 'space_id': spaceId,
      if (routineId != null) 'routine_id': routineId,
      if (day != null) 'day': day,
      if (slot != null) 'slot': slot,
      if (action != null) 'action': action,
      if (amount != null) 'amount': amount,
      if (detail != null) 'detail': detail,
      if (targetEvent != null) 'target_event': targetEvent,
      if (doneAt != null) 'done_at': doneAt,
      if (loggedAt != null) 'logged_at': loggedAt,
      if (zone != null) 'zone': zone,
      if (source != null) 'source': source,
      if (actorUid != null) 'actor_uid': actorUid,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EventsCompanion copyWith({
    Value<String>? id,
    Value<String>? spaceId,
    Value<String>? routineId,
    Value<String>? day,
    Value<int>? slot,
    Value<String>? action,
    Value<double>? amount,
    Value<String?>? detail,
    Value<String?>? targetEvent,
    Value<int>? doneAt,
    Value<int>? loggedAt,
    Value<String>? zone,
    Value<String>? source,
    Value<String?>? actorUid,
    Value<int>? rowid,
  }) {
    return EventsCompanion(
      id: id ?? this.id,
      spaceId: spaceId ?? this.spaceId,
      routineId: routineId ?? this.routineId,
      day: day ?? this.day,
      slot: slot ?? this.slot,
      action: action ?? this.action,
      amount: amount ?? this.amount,
      detail: detail ?? this.detail,
      targetEvent: targetEvent ?? this.targetEvent,
      doneAt: doneAt ?? this.doneAt,
      loggedAt: loggedAt ?? this.loggedAt,
      zone: zone ?? this.zone,
      source: source ?? this.source,
      actorUid: actorUid ?? this.actorUid,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (spaceId.present) {
      map['space_id'] = Variable<String>(spaceId.value);
    }
    if (routineId.present) {
      map['routine_id'] = Variable<String>(routineId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (slot.present) {
      map['slot'] = Variable<int>(slot.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    if (targetEvent.present) {
      map['target_event'] = Variable<String>(targetEvent.value);
    }
    if (doneAt.present) {
      map['done_at'] = Variable<int>(doneAt.value);
    }
    if (loggedAt.present) {
      map['logged_at'] = Variable<int>(loggedAt.value);
    }
    if (zone.present) {
      map['zone'] = Variable<String>(zone.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (actorUid.present) {
      map['actor_uid'] = Variable<String>(actorUid.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventsCompanion(')
          ..write('id: $id, ')
          ..write('spaceId: $spaceId, ')
          ..write('routineId: $routineId, ')
          ..write('day: $day, ')
          ..write('slot: $slot, ')
          ..write('action: $action, ')
          ..write('amount: $amount, ')
          ..write('detail: $detail, ')
          ..write('targetEvent: $targetEvent, ')
          ..write('doneAt: $doneAt, ')
          ..write('loggedAt: $loggedAt, ')
          ..write('zone: $zone, ')
          ..write('source: $source, ')
          ..write('actorUid: $actorUid, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Pauses extends Table with TableInfo<Pauses, PauseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Pauses(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _spaceIdMeta = const VerificationMeta(
    'spaceId',
  );
  late final GeneratedColumn<String> spaceId = GeneratedColumn<String>(
    'space_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES spaces(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _fromDayMeta = const VerificationMeta(
    'fromDay',
  );
  late final GeneratedColumn<String> fromDay = GeneratedColumn<String>(
    'from_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _toDayMeta = const VerificationMeta('toDay');
  late final GeneratedColumn<String> toDay = GeneratedColumn<String>(
    'to_day',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  late final GeneratedColumn<String> routineId = GeneratedColumn<String>(
    'routine_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES routines(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _onlyPrayersMeta = const VerificationMeta(
    'onlyPrayers',
  );
  late final GeneratedColumn<int> onlyPrayers = GeneratedColumn<int>(
    'only_prayers',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    spaceId,
    fromDay,
    toDay,
    reason,
    routineId,
    onlyPrayers,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pauses';
  @override
  VerificationContext validateIntegrity(
    Insertable<PauseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('space_id')) {
      context.handle(
        _spaceIdMeta,
        spaceId.isAcceptableOrUnknown(data['space_id']!, _spaceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_spaceIdMeta);
    }
    if (data.containsKey('from_day')) {
      context.handle(
        _fromDayMeta,
        fromDay.isAcceptableOrUnknown(data['from_day']!, _fromDayMeta),
      );
    } else if (isInserting) {
      context.missing(_fromDayMeta);
    }
    if (data.containsKey('to_day')) {
      context.handle(
        _toDayMeta,
        toDay.isAcceptableOrUnknown(data['to_day']!, _toDayMeta),
      );
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    }
    if (data.containsKey('only_prayers')) {
      context.handle(
        _onlyPrayersMeta,
        onlyPrayers.isAcceptableOrUnknown(
          data['only_prayers']!,
          _onlyPrayersMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PauseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PauseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      spaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}space_id'],
      )!,
      fromDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_day'],
      )!,
      toDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_day'],
      ),
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}routine_id'],
      ),
      onlyPrayers: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}only_prayers'],
      )!,
    );
  }

  @override
  Pauses createAlias(String alias) {
    return Pauses(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class PauseRow extends DataClass implements Insertable<PauseRow> {
  final String id;
  final String spaceId;
  final String fromDay;
  final String? toDay;
  final String? reason;

  /// Everything in the space, unless one of these narrows it.
  final String? routineId;
  final int onlyPrayers;
  const PauseRow({
    required this.id,
    required this.spaceId,
    required this.fromDay,
    this.toDay,
    this.reason,
    this.routineId,
    required this.onlyPrayers,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['space_id'] = Variable<String>(spaceId);
    map['from_day'] = Variable<String>(fromDay);
    if (!nullToAbsent || toDay != null) {
      map['to_day'] = Variable<String>(toDay);
    }
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    if (!nullToAbsent || routineId != null) {
      map['routine_id'] = Variable<String>(routineId);
    }
    map['only_prayers'] = Variable<int>(onlyPrayers);
    return map;
  }

  PausesCompanion toCompanion(bool nullToAbsent) {
    return PausesCompanion(
      id: Value(id),
      spaceId: Value(spaceId),
      fromDay: Value(fromDay),
      toDay: toDay == null && nullToAbsent
          ? const Value.absent()
          : Value(toDay),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
      routineId: routineId == null && nullToAbsent
          ? const Value.absent()
          : Value(routineId),
      onlyPrayers: Value(onlyPrayers),
    );
  }

  factory PauseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PauseRow(
      id: serializer.fromJson<String>(json['id']),
      spaceId: serializer.fromJson<String>(json['space_id']),
      fromDay: serializer.fromJson<String>(json['from_day']),
      toDay: serializer.fromJson<String?>(json['to_day']),
      reason: serializer.fromJson<String?>(json['reason']),
      routineId: serializer.fromJson<String?>(json['routine_id']),
      onlyPrayers: serializer.fromJson<int>(json['only_prayers']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'space_id': serializer.toJson<String>(spaceId),
      'from_day': serializer.toJson<String>(fromDay),
      'to_day': serializer.toJson<String?>(toDay),
      'reason': serializer.toJson<String?>(reason),
      'routine_id': serializer.toJson<String?>(routineId),
      'only_prayers': serializer.toJson<int>(onlyPrayers),
    };
  }

  PauseRow copyWith({
    String? id,
    String? spaceId,
    String? fromDay,
    Value<String?> toDay = const Value.absent(),
    Value<String?> reason = const Value.absent(),
    Value<String?> routineId = const Value.absent(),
    int? onlyPrayers,
  }) => PauseRow(
    id: id ?? this.id,
    spaceId: spaceId ?? this.spaceId,
    fromDay: fromDay ?? this.fromDay,
    toDay: toDay.present ? toDay.value : this.toDay,
    reason: reason.present ? reason.value : this.reason,
    routineId: routineId.present ? routineId.value : this.routineId,
    onlyPrayers: onlyPrayers ?? this.onlyPrayers,
  );
  PauseRow copyWithCompanion(PausesCompanion data) {
    return PauseRow(
      id: data.id.present ? data.id.value : this.id,
      spaceId: data.spaceId.present ? data.spaceId.value : this.spaceId,
      fromDay: data.fromDay.present ? data.fromDay.value : this.fromDay,
      toDay: data.toDay.present ? data.toDay.value : this.toDay,
      reason: data.reason.present ? data.reason.value : this.reason,
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      onlyPrayers: data.onlyPrayers.present
          ? data.onlyPrayers.value
          : this.onlyPrayers,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PauseRow(')
          ..write('id: $id, ')
          ..write('spaceId: $spaceId, ')
          ..write('fromDay: $fromDay, ')
          ..write('toDay: $toDay, ')
          ..write('reason: $reason, ')
          ..write('routineId: $routineId, ')
          ..write('onlyPrayers: $onlyPrayers')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, spaceId, fromDay, toDay, reason, routineId, onlyPrayers);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PauseRow &&
          other.id == this.id &&
          other.spaceId == this.spaceId &&
          other.fromDay == this.fromDay &&
          other.toDay == this.toDay &&
          other.reason == this.reason &&
          other.routineId == this.routineId &&
          other.onlyPrayers == this.onlyPrayers);
}

class PausesCompanion extends UpdateCompanion<PauseRow> {
  final Value<String> id;
  final Value<String> spaceId;
  final Value<String> fromDay;
  final Value<String?> toDay;
  final Value<String?> reason;
  final Value<String?> routineId;
  final Value<int> onlyPrayers;
  final Value<int> rowid;
  const PausesCompanion({
    this.id = const Value.absent(),
    this.spaceId = const Value.absent(),
    this.fromDay = const Value.absent(),
    this.toDay = const Value.absent(),
    this.reason = const Value.absent(),
    this.routineId = const Value.absent(),
    this.onlyPrayers = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PausesCompanion.insert({
    required String id,
    required String spaceId,
    required String fromDay,
    this.toDay = const Value.absent(),
    this.reason = const Value.absent(),
    this.routineId = const Value.absent(),
    this.onlyPrayers = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       spaceId = Value(spaceId),
       fromDay = Value(fromDay);
  static Insertable<PauseRow> custom({
    Expression<String>? id,
    Expression<String>? spaceId,
    Expression<String>? fromDay,
    Expression<String>? toDay,
    Expression<String>? reason,
    Expression<String>? routineId,
    Expression<int>? onlyPrayers,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (spaceId != null) 'space_id': spaceId,
      if (fromDay != null) 'from_day': fromDay,
      if (toDay != null) 'to_day': toDay,
      if (reason != null) 'reason': reason,
      if (routineId != null) 'routine_id': routineId,
      if (onlyPrayers != null) 'only_prayers': onlyPrayers,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PausesCompanion copyWith({
    Value<String>? id,
    Value<String>? spaceId,
    Value<String>? fromDay,
    Value<String?>? toDay,
    Value<String?>? reason,
    Value<String?>? routineId,
    Value<int>? onlyPrayers,
    Value<int>? rowid,
  }) {
    return PausesCompanion(
      id: id ?? this.id,
      spaceId: spaceId ?? this.spaceId,
      fromDay: fromDay ?? this.fromDay,
      toDay: toDay ?? this.toDay,
      reason: reason ?? this.reason,
      routineId: routineId ?? this.routineId,
      onlyPrayers: onlyPrayers ?? this.onlyPrayers,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (spaceId.present) {
      map['space_id'] = Variable<String>(spaceId.value);
    }
    if (fromDay.present) {
      map['from_day'] = Variable<String>(fromDay.value);
    }
    if (toDay.present) {
      map['to_day'] = Variable<String>(toDay.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (routineId.present) {
      map['routine_id'] = Variable<String>(routineId.value);
    }
    if (onlyPrayers.present) {
      map['only_prayers'] = Variable<int>(onlyPrayers.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PausesCompanion(')
          ..write('id: $id, ')
          ..write('spaceId: $spaceId, ')
          ..write('fromDay: $fromDay, ')
          ..write('toDay: $toDay, ')
          ..write('reason: $reason, ')
          ..write('routineId: $routineId, ')
          ..write('onlyPrayers: $onlyPrayers, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Goals extends Table with TableInfo<Goals, GoalRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Goals(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  late final GeneratedColumn<String> routineId = GeneratedColumn<String>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES routines(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _fromDayMeta = const VerificationMeta(
    'fromDay',
  );
  late final GeneratedColumn<String> fromDay = GeneratedColumn<String>(
    'from_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _toDayMeta = const VerificationMeta('toDay');
  late final GeneratedColumn<String> toDay = GeneratedColumn<String>(
    'to_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [id, routineId, amount, fromDay, toDay];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<GoalRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('from_day')) {
      context.handle(
        _fromDayMeta,
        fromDay.isAcceptableOrUnknown(data['from_day']!, _fromDayMeta),
      );
    } else if (isInserting) {
      context.missing(_fromDayMeta);
    }
    if (data.containsKey('to_day')) {
      context.handle(
        _toDayMeta,
        toDay.isAcceptableOrUnknown(data['to_day']!, _toDayMeta),
      );
    } else if (isInserting) {
      context.missing(_toDayMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GoalRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GoalRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}routine_id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      fromDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_day'],
      )!,
      toDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_day'],
      )!,
    );
  }

  @override
  Goals createAlias(String alias) {
    return Goals(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class GoalRow extends DataClass implements Insertable<GoalRow> {
  final String id;
  final String routineId;
  final double amount;
  final String fromDay;
  final String toDay;
  const GoalRow({
    required this.id,
    required this.routineId,
    required this.amount,
    required this.fromDay,
    required this.toDay,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['routine_id'] = Variable<String>(routineId);
    map['amount'] = Variable<double>(amount);
    map['from_day'] = Variable<String>(fromDay);
    map['to_day'] = Variable<String>(toDay);
    return map;
  }

  GoalsCompanion toCompanion(bool nullToAbsent) {
    return GoalsCompanion(
      id: Value(id),
      routineId: Value(routineId),
      amount: Value(amount),
      fromDay: Value(fromDay),
      toDay: Value(toDay),
    );
  }

  factory GoalRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GoalRow(
      id: serializer.fromJson<String>(json['id']),
      routineId: serializer.fromJson<String>(json['routine_id']),
      amount: serializer.fromJson<double>(json['amount']),
      fromDay: serializer.fromJson<String>(json['from_day']),
      toDay: serializer.fromJson<String>(json['to_day']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'routine_id': serializer.toJson<String>(routineId),
      'amount': serializer.toJson<double>(amount),
      'from_day': serializer.toJson<String>(fromDay),
      'to_day': serializer.toJson<String>(toDay),
    };
  }

  GoalRow copyWith({
    String? id,
    String? routineId,
    double? amount,
    String? fromDay,
    String? toDay,
  }) => GoalRow(
    id: id ?? this.id,
    routineId: routineId ?? this.routineId,
    amount: amount ?? this.amount,
    fromDay: fromDay ?? this.fromDay,
    toDay: toDay ?? this.toDay,
  );
  GoalRow copyWithCompanion(GoalsCompanion data) {
    return GoalRow(
      id: data.id.present ? data.id.value : this.id,
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      amount: data.amount.present ? data.amount.value : this.amount,
      fromDay: data.fromDay.present ? data.fromDay.value : this.fromDay,
      toDay: data.toDay.present ? data.toDay.value : this.toDay,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GoalRow(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('amount: $amount, ')
          ..write('fromDay: $fromDay, ')
          ..write('toDay: $toDay')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, routineId, amount, fromDay, toDay);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GoalRow &&
          other.id == this.id &&
          other.routineId == this.routineId &&
          other.amount == this.amount &&
          other.fromDay == this.fromDay &&
          other.toDay == this.toDay);
}

class GoalsCompanion extends UpdateCompanion<GoalRow> {
  final Value<String> id;
  final Value<String> routineId;
  final Value<double> amount;
  final Value<String> fromDay;
  final Value<String> toDay;
  final Value<int> rowid;
  const GoalsCompanion({
    this.id = const Value.absent(),
    this.routineId = const Value.absent(),
    this.amount = const Value.absent(),
    this.fromDay = const Value.absent(),
    this.toDay = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GoalsCompanion.insert({
    required String id,
    required String routineId,
    required double amount,
    required String fromDay,
    required String toDay,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       routineId = Value(routineId),
       amount = Value(amount),
       fromDay = Value(fromDay),
       toDay = Value(toDay);
  static Insertable<GoalRow> custom({
    Expression<String>? id,
    Expression<String>? routineId,
    Expression<double>? amount,
    Expression<String>? fromDay,
    Expression<String>? toDay,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (routineId != null) 'routine_id': routineId,
      if (amount != null) 'amount': amount,
      if (fromDay != null) 'from_day': fromDay,
      if (toDay != null) 'to_day': toDay,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GoalsCompanion copyWith({
    Value<String>? id,
    Value<String>? routineId,
    Value<double>? amount,
    Value<String>? fromDay,
    Value<String>? toDay,
    Value<int>? rowid,
  }) {
    return GoalsCompanion(
      id: id ?? this.id,
      routineId: routineId ?? this.routineId,
      amount: amount ?? this.amount,
      fromDay: fromDay ?? this.fromDay,
      toDay: toDay ?? this.toDay,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (routineId.present) {
      map['routine_id'] = Variable<String>(routineId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (fromDay.present) {
      map['from_day'] = Variable<String>(fromDay.value);
    }
    if (toDay.present) {
      map['to_day'] = Variable<String>(toDay.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalsCompanion(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('amount: $amount, ')
          ..write('fromDay: $fromDay, ')
          ..write('toDay: $toDay, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class MakeupOpening extends Table
    with TableInfo<MakeupOpening, MakeupOpeningRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  MakeupOpening(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _prayerMeta = const VerificationMeta('prayer');
  late final GeneratedColumn<String> prayer = GeneratedColumn<String>(
    'prayer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _countMeta = const VerificationMeta('count');
  late final GeneratedColumn<int> count = GeneratedColumn<int>(
    'count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _asOfMeta = const VerificationMeta('asOf');
  late final GeneratedColumn<String> asOf = GeneratedColumn<String>(
    'as_of',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [prayer, count, asOf];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'makeup_opening';
  @override
  VerificationContext validateIntegrity(
    Insertable<MakeupOpeningRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('prayer')) {
      context.handle(
        _prayerMeta,
        prayer.isAcceptableOrUnknown(data['prayer']!, _prayerMeta),
      );
    } else if (isInserting) {
      context.missing(_prayerMeta);
    }
    if (data.containsKey('count')) {
      context.handle(
        _countMeta,
        count.isAcceptableOrUnknown(data['count']!, _countMeta),
      );
    } else if (isInserting) {
      context.missing(_countMeta);
    }
    if (data.containsKey('as_of')) {
      context.handle(
        _asOfMeta,
        asOf.isAcceptableOrUnknown(data['as_of']!, _asOfMeta),
      );
    } else if (isInserting) {
      context.missing(_asOfMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {prayer};
  @override
  MakeupOpeningRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MakeupOpeningRow(
      prayer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prayer'],
      )!,
      count: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}count'],
      )!,
      asOf: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}as_of'],
      )!,
    );
  }

  @override
  MakeupOpening createAlias(String alias) {
    return MakeupOpening(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class MakeupOpeningRow extends DataClass
    implements Insertable<MakeupOpeningRow> {
  final String prayer;
  final int count;
  final String asOf;
  const MakeupOpeningRow({
    required this.prayer,
    required this.count,
    required this.asOf,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['prayer'] = Variable<String>(prayer);
    map['count'] = Variable<int>(count);
    map['as_of'] = Variable<String>(asOf);
    return map;
  }

  MakeupOpeningCompanion toCompanion(bool nullToAbsent) {
    return MakeupOpeningCompanion(
      prayer: Value(prayer),
      count: Value(count),
      asOf: Value(asOf),
    );
  }

  factory MakeupOpeningRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MakeupOpeningRow(
      prayer: serializer.fromJson<String>(json['prayer']),
      count: serializer.fromJson<int>(json['count']),
      asOf: serializer.fromJson<String>(json['as_of']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'prayer': serializer.toJson<String>(prayer),
      'count': serializer.toJson<int>(count),
      'as_of': serializer.toJson<String>(asOf),
    };
  }

  MakeupOpeningRow copyWith({String? prayer, int? count, String? asOf}) =>
      MakeupOpeningRow(
        prayer: prayer ?? this.prayer,
        count: count ?? this.count,
        asOf: asOf ?? this.asOf,
      );
  MakeupOpeningRow copyWithCompanion(MakeupOpeningCompanion data) {
    return MakeupOpeningRow(
      prayer: data.prayer.present ? data.prayer.value : this.prayer,
      count: data.count.present ? data.count.value : this.count,
      asOf: data.asOf.present ? data.asOf.value : this.asOf,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MakeupOpeningRow(')
          ..write('prayer: $prayer, ')
          ..write('count: $count, ')
          ..write('asOf: $asOf')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(prayer, count, asOf);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MakeupOpeningRow &&
          other.prayer == this.prayer &&
          other.count == this.count &&
          other.asOf == this.asOf);
}

class MakeupOpeningCompanion extends UpdateCompanion<MakeupOpeningRow> {
  final Value<String> prayer;
  final Value<int> count;
  final Value<String> asOf;
  final Value<int> rowid;
  const MakeupOpeningCompanion({
    this.prayer = const Value.absent(),
    this.count = const Value.absent(),
    this.asOf = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MakeupOpeningCompanion.insert({
    required String prayer,
    required int count,
    required String asOf,
    this.rowid = const Value.absent(),
  }) : prayer = Value(prayer),
       count = Value(count),
       asOf = Value(asOf);
  static Insertable<MakeupOpeningRow> custom({
    Expression<String>? prayer,
    Expression<int>? count,
    Expression<String>? asOf,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (prayer != null) 'prayer': prayer,
      if (count != null) 'count': count,
      if (asOf != null) 'as_of': asOf,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MakeupOpeningCompanion copyWith({
    Value<String>? prayer,
    Value<int>? count,
    Value<String>? asOf,
    Value<int>? rowid,
  }) {
    return MakeupOpeningCompanion(
      prayer: prayer ?? this.prayer,
      count: count ?? this.count,
      asOf: asOf ?? this.asOf,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (prayer.present) {
      map['prayer'] = Variable<String>(prayer.value);
    }
    if (count.present) {
      map['count'] = Variable<int>(count.value);
    }
    if (asOf.present) {
      map['as_of'] = Variable<String>(asOf.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MakeupOpeningCompanion(')
          ..write('prayer: $prayer, ')
          ..write('count: $count, ')
          ..write('asOf: $asOf, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class DayResults extends Table with TableInfo<DayResults, DayResultRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  DayResults(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  late final GeneratedColumn<String> routineId = GeneratedColumn<String>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES routines(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  late final GeneratedColumn<double> target = GeneratedColumn<double>(
    'target',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    routineId,
    day,
    status,
    amount,
    target,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'day_results';
  @override
  VerificationContext validateIntegrity(
    Insertable<DayResultRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {routineId, day};
  @override
  DayResultRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DayResultRow(
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}routine_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target'],
      )!,
    );
  }

  @override
  DayResults createAlias(String alias) {
    return DayResults(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  List<String> get customConstraints => const ['PRIMARY KEY (routine_id, day)'];
  @override
  bool get dontWriteConstraints => true;
}

class DayResultRow extends DataClass implements Insertable<DayResultRow> {
  final String routineId;
  final String day;
  final String status;
  final double amount;
  final double target;
  const DayResultRow({
    required this.routineId,
    required this.day,
    required this.status,
    required this.amount,
    required this.target,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['routine_id'] = Variable<String>(routineId);
    map['day'] = Variable<String>(day);
    map['status'] = Variable<String>(status);
    map['amount'] = Variable<double>(amount);
    map['target'] = Variable<double>(target);
    return map;
  }

  DayResultsCompanion toCompanion(bool nullToAbsent) {
    return DayResultsCompanion(
      routineId: Value(routineId),
      day: Value(day),
      status: Value(status),
      amount: Value(amount),
      target: Value(target),
    );
  }

  factory DayResultRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DayResultRow(
      routineId: serializer.fromJson<String>(json['routine_id']),
      day: serializer.fromJson<String>(json['day']),
      status: serializer.fromJson<String>(json['status']),
      amount: serializer.fromJson<double>(json['amount']),
      target: serializer.fromJson<double>(json['target']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'routine_id': serializer.toJson<String>(routineId),
      'day': serializer.toJson<String>(day),
      'status': serializer.toJson<String>(status),
      'amount': serializer.toJson<double>(amount),
      'target': serializer.toJson<double>(target),
    };
  }

  DayResultRow copyWith({
    String? routineId,
    String? day,
    String? status,
    double? amount,
    double? target,
  }) => DayResultRow(
    routineId: routineId ?? this.routineId,
    day: day ?? this.day,
    status: status ?? this.status,
    amount: amount ?? this.amount,
    target: target ?? this.target,
  );
  DayResultRow copyWithCompanion(DayResultsCompanion data) {
    return DayResultRow(
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      day: data.day.present ? data.day.value : this.day,
      status: data.status.present ? data.status.value : this.status,
      amount: data.amount.present ? data.amount.value : this.amount,
      target: data.target.present ? data.target.value : this.target,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DayResultRow(')
          ..write('routineId: $routineId, ')
          ..write('day: $day, ')
          ..write('status: $status, ')
          ..write('amount: $amount, ')
          ..write('target: $target')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(routineId, day, status, amount, target);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DayResultRow &&
          other.routineId == this.routineId &&
          other.day == this.day &&
          other.status == this.status &&
          other.amount == this.amount &&
          other.target == this.target);
}

class DayResultsCompanion extends UpdateCompanion<DayResultRow> {
  final Value<String> routineId;
  final Value<String> day;
  final Value<String> status;
  final Value<double> amount;
  final Value<double> target;
  const DayResultsCompanion({
    this.routineId = const Value.absent(),
    this.day = const Value.absent(),
    this.status = const Value.absent(),
    this.amount = const Value.absent(),
    this.target = const Value.absent(),
  });
  DayResultsCompanion.insert({
    required String routineId,
    required String day,
    required String status,
    required double amount,
    required double target,
  }) : routineId = Value(routineId),
       day = Value(day),
       status = Value(status),
       amount = Value(amount),
       target = Value(target);
  static Insertable<DayResultRow> custom({
    Expression<String>? routineId,
    Expression<String>? day,
    Expression<String>? status,
    Expression<double>? amount,
    Expression<double>? target,
  }) {
    return RawValuesInsertable({
      if (routineId != null) 'routine_id': routineId,
      if (day != null) 'day': day,
      if (status != null) 'status': status,
      if (amount != null) 'amount': amount,
      if (target != null) 'target': target,
    });
  }

  DayResultsCompanion copyWith({
    Value<String>? routineId,
    Value<String>? day,
    Value<String>? status,
    Value<double>? amount,
    Value<double>? target,
  }) {
    return DayResultsCompanion(
      routineId: routineId ?? this.routineId,
      day: day ?? this.day,
      status: status ?? this.status,
      amount: amount ?? this.amount,
      target: target ?? this.target,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (routineId.present) {
      map['routine_id'] = Variable<String>(routineId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (target.present) {
      map['target'] = Variable<double>(target.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DayResultsCompanion(')
          ..write('routineId: $routineId, ')
          ..write('day: $day, ')
          ..write('status: $status, ')
          ..write('amount: $amount, ')
          ..write('target: $target')
          ..write(')'))
        .toString();
  }
}

class Reminders extends Table with TableInfo<Reminders, ReminderRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Reminders(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  late final GeneratedColumn<String> routineId = GeneratedColumn<String>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES routines(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  late final GeneratedColumn<int> slot = GeneratedColumn<int>(
    'slot',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _offsetMinMeta = const VerificationMeta(
    'offsetMin',
  );
  late final GeneratedColumn<int> offsetMin = GeneratedColumn<int>(
    'offset_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  late final GeneratedColumn<int> enabled = GeneratedColumn<int>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1',
    defaultValue: const CustomExpression('1'),
  );
  static const VerificationMeta _importantMeta = const VerificationMeta(
    'important',
  );
  late final GeneratedColumn<int> important = GeneratedColumn<int>(
    'important',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _everyMinMeta = const VerificationMeta(
    'everyMin',
  );
  late final GeneratedColumn<int> everyMin = GeneratedColumn<int>(
    'every_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    routineId,
    slot,
    offsetMin,
    enabled,
    important,
    everyMin,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminders';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReminderRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    } else if (isInserting) {
      context.missing(_slotMeta);
    }
    if (data.containsKey('offset_min')) {
      context.handle(
        _offsetMinMeta,
        offsetMin.isAcceptableOrUnknown(data['offset_min']!, _offsetMinMeta),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('important')) {
      context.handle(
        _importantMeta,
        important.isAcceptableOrUnknown(data['important']!, _importantMeta),
      );
    }
    if (data.containsKey('every_min')) {
      context.handle(
        _everyMinMeta,
        everyMin.isAcceptableOrUnknown(data['every_min']!, _everyMinMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {routineId, slot};
  @override
  ReminderRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReminderRow(
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}routine_id'],
      )!,
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}slot'],
      )!,
      offsetMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}offset_min'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}enabled'],
      )!,
      important: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}important'],
      )!,
      everyMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}every_min'],
      ),
    );
  }

  @override
  Reminders createAlias(String alias) {
    return Reminders(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY (routine_id, slot)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class ReminderRow extends DataClass implements Insertable<ReminderRow> {
  final String routineId;
  final int slot;
  final int offsetMin;
  final int enabled;
  final int important;

  /// Minutes between reminders that go on until the evening. Null is once.
  final int? everyMin;
  const ReminderRow({
    required this.routineId,
    required this.slot,
    required this.offsetMin,
    required this.enabled,
    required this.important,
    this.everyMin,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['routine_id'] = Variable<String>(routineId);
    map['slot'] = Variable<int>(slot);
    map['offset_min'] = Variable<int>(offsetMin);
    map['enabled'] = Variable<int>(enabled);
    map['important'] = Variable<int>(important);
    if (!nullToAbsent || everyMin != null) {
      map['every_min'] = Variable<int>(everyMin);
    }
    return map;
  }

  RemindersCompanion toCompanion(bool nullToAbsent) {
    return RemindersCompanion(
      routineId: Value(routineId),
      slot: Value(slot),
      offsetMin: Value(offsetMin),
      enabled: Value(enabled),
      important: Value(important),
      everyMin: everyMin == null && nullToAbsent
          ? const Value.absent()
          : Value(everyMin),
    );
  }

  factory ReminderRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReminderRow(
      routineId: serializer.fromJson<String>(json['routine_id']),
      slot: serializer.fromJson<int>(json['slot']),
      offsetMin: serializer.fromJson<int>(json['offset_min']),
      enabled: serializer.fromJson<int>(json['enabled']),
      important: serializer.fromJson<int>(json['important']),
      everyMin: serializer.fromJson<int?>(json['every_min']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'routine_id': serializer.toJson<String>(routineId),
      'slot': serializer.toJson<int>(slot),
      'offset_min': serializer.toJson<int>(offsetMin),
      'enabled': serializer.toJson<int>(enabled),
      'important': serializer.toJson<int>(important),
      'every_min': serializer.toJson<int?>(everyMin),
    };
  }

  ReminderRow copyWith({
    String? routineId,
    int? slot,
    int? offsetMin,
    int? enabled,
    int? important,
    Value<int?> everyMin = const Value.absent(),
  }) => ReminderRow(
    routineId: routineId ?? this.routineId,
    slot: slot ?? this.slot,
    offsetMin: offsetMin ?? this.offsetMin,
    enabled: enabled ?? this.enabled,
    important: important ?? this.important,
    everyMin: everyMin.present ? everyMin.value : this.everyMin,
  );
  ReminderRow copyWithCompanion(RemindersCompanion data) {
    return ReminderRow(
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      slot: data.slot.present ? data.slot.value : this.slot,
      offsetMin: data.offsetMin.present ? data.offsetMin.value : this.offsetMin,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      important: data.important.present ? data.important.value : this.important,
      everyMin: data.everyMin.present ? data.everyMin.value : this.everyMin,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReminderRow(')
          ..write('routineId: $routineId, ')
          ..write('slot: $slot, ')
          ..write('offsetMin: $offsetMin, ')
          ..write('enabled: $enabled, ')
          ..write('important: $important, ')
          ..write('everyMin: $everyMin')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(routineId, slot, offsetMin, enabled, important, everyMin);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReminderRow &&
          other.routineId == this.routineId &&
          other.slot == this.slot &&
          other.offsetMin == this.offsetMin &&
          other.enabled == this.enabled &&
          other.important == this.important &&
          other.everyMin == this.everyMin);
}

class RemindersCompanion extends UpdateCompanion<ReminderRow> {
  final Value<String> routineId;
  final Value<int> slot;
  final Value<int> offsetMin;
  final Value<int> enabled;
  final Value<int> important;
  final Value<int?> everyMin;
  final Value<int> rowid;
  const RemindersCompanion({
    this.routineId = const Value.absent(),
    this.slot = const Value.absent(),
    this.offsetMin = const Value.absent(),
    this.enabled = const Value.absent(),
    this.important = const Value.absent(),
    this.everyMin = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RemindersCompanion.insert({
    required String routineId,
    required int slot,
    this.offsetMin = const Value.absent(),
    this.enabled = const Value.absent(),
    this.important = const Value.absent(),
    this.everyMin = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : routineId = Value(routineId),
       slot = Value(slot);
  static Insertable<ReminderRow> custom({
    Expression<String>? routineId,
    Expression<int>? slot,
    Expression<int>? offsetMin,
    Expression<int>? enabled,
    Expression<int>? important,
    Expression<int>? everyMin,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (routineId != null) 'routine_id': routineId,
      if (slot != null) 'slot': slot,
      if (offsetMin != null) 'offset_min': offsetMin,
      if (enabled != null) 'enabled': enabled,
      if (important != null) 'important': important,
      if (everyMin != null) 'every_min': everyMin,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RemindersCompanion copyWith({
    Value<String>? routineId,
    Value<int>? slot,
    Value<int>? offsetMin,
    Value<int>? enabled,
    Value<int>? important,
    Value<int?>? everyMin,
    Value<int>? rowid,
  }) {
    return RemindersCompanion(
      routineId: routineId ?? this.routineId,
      slot: slot ?? this.slot,
      offsetMin: offsetMin ?? this.offsetMin,
      enabled: enabled ?? this.enabled,
      important: important ?? this.important,
      everyMin: everyMin ?? this.everyMin,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (routineId.present) {
      map['routine_id'] = Variable<String>(routineId.value);
    }
    if (slot.present) {
      map['slot'] = Variable<int>(slot.value);
    }
    if (offsetMin.present) {
      map['offset_min'] = Variable<int>(offsetMin.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<int>(enabled.value);
    }
    if (important.present) {
      map['important'] = Variable<int>(important.value);
    }
    if (everyMin.present) {
      map['every_min'] = Variable<int>(everyMin.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RemindersCompanion(')
          ..write('routineId: $routineId, ')
          ..write('slot: $slot, ')
          ..write('offsetMin: $offsetMin, ')
          ..write('enabled: $enabled, ')
          ..write('important: $important, ')
          ..write('everyMin: $everyMin, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Alarms extends Table with TableInfo<Alarms, AlarmRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Alarms(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _notificationIdMeta = const VerificationMeta(
    'notificationId',
  );
  late final GeneratedColumn<int> notificationId = GeneratedColumn<int>(
    'notification_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'PRIMARY KEY',
  );
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  late final GeneratedColumn<String> routineId = GeneratedColumn<String>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  late final GeneratedColumn<int> slot = GeneratedColumn<int>(
    'slot',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _fireAtMeta = const VerificationMeta('fireAt');
  late final GeneratedColumn<int> fireAt = GeneratedColumn<int>(
    'fire_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    notificationId,
    routineId,
    day,
    slot,
    fireAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'alarms';
  @override
  VerificationContext validateIntegrity(
    Insertable<AlarmRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('notification_id')) {
      context.handle(
        _notificationIdMeta,
        notificationId.isAcceptableOrUnknown(
          data['notification_id']!,
          _notificationIdMeta,
        ),
      );
    }
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    } else if (isInserting) {
      context.missing(_slotMeta);
    }
    if (data.containsKey('fire_at')) {
      context.handle(
        _fireAtMeta,
        fireAt.isAcceptableOrUnknown(data['fire_at']!, _fireAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fireAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {notificationId};
  @override
  AlarmRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AlarmRow(
      notificationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}notification_id'],
      )!,
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}routine_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}slot'],
      )!,
      fireAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fire_at'],
      )!,
    );
  }

  @override
  Alarms createAlias(String alias) {
    return Alarms(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class AlarmRow extends DataClass implements Insertable<AlarmRow> {
  final int notificationId;
  final String routineId;
  final String day;
  final int slot;
  final int fireAt;
  const AlarmRow({
    required this.notificationId,
    required this.routineId,
    required this.day,
    required this.slot,
    required this.fireAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['notification_id'] = Variable<int>(notificationId);
    map['routine_id'] = Variable<String>(routineId);
    map['day'] = Variable<String>(day);
    map['slot'] = Variable<int>(slot);
    map['fire_at'] = Variable<int>(fireAt);
    return map;
  }

  AlarmsCompanion toCompanion(bool nullToAbsent) {
    return AlarmsCompanion(
      notificationId: Value(notificationId),
      routineId: Value(routineId),
      day: Value(day),
      slot: Value(slot),
      fireAt: Value(fireAt),
    );
  }

  factory AlarmRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AlarmRow(
      notificationId: serializer.fromJson<int>(json['notification_id']),
      routineId: serializer.fromJson<String>(json['routine_id']),
      day: serializer.fromJson<String>(json['day']),
      slot: serializer.fromJson<int>(json['slot']),
      fireAt: serializer.fromJson<int>(json['fire_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'notification_id': serializer.toJson<int>(notificationId),
      'routine_id': serializer.toJson<String>(routineId),
      'day': serializer.toJson<String>(day),
      'slot': serializer.toJson<int>(slot),
      'fire_at': serializer.toJson<int>(fireAt),
    };
  }

  AlarmRow copyWith({
    int? notificationId,
    String? routineId,
    String? day,
    int? slot,
    int? fireAt,
  }) => AlarmRow(
    notificationId: notificationId ?? this.notificationId,
    routineId: routineId ?? this.routineId,
    day: day ?? this.day,
    slot: slot ?? this.slot,
    fireAt: fireAt ?? this.fireAt,
  );
  AlarmRow copyWithCompanion(AlarmsCompanion data) {
    return AlarmRow(
      notificationId: data.notificationId.present
          ? data.notificationId.value
          : this.notificationId,
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      day: data.day.present ? data.day.value : this.day,
      slot: data.slot.present ? data.slot.value : this.slot,
      fireAt: data.fireAt.present ? data.fireAt.value : this.fireAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AlarmRow(')
          ..write('notificationId: $notificationId, ')
          ..write('routineId: $routineId, ')
          ..write('day: $day, ')
          ..write('slot: $slot, ')
          ..write('fireAt: $fireAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(notificationId, routineId, day, slot, fireAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AlarmRow &&
          other.notificationId == this.notificationId &&
          other.routineId == this.routineId &&
          other.day == this.day &&
          other.slot == this.slot &&
          other.fireAt == this.fireAt);
}

class AlarmsCompanion extends UpdateCompanion<AlarmRow> {
  final Value<int> notificationId;
  final Value<String> routineId;
  final Value<String> day;
  final Value<int> slot;
  final Value<int> fireAt;
  const AlarmsCompanion({
    this.notificationId = const Value.absent(),
    this.routineId = const Value.absent(),
    this.day = const Value.absent(),
    this.slot = const Value.absent(),
    this.fireAt = const Value.absent(),
  });
  AlarmsCompanion.insert({
    this.notificationId = const Value.absent(),
    required String routineId,
    required String day,
    required int slot,
    required int fireAt,
  }) : routineId = Value(routineId),
       day = Value(day),
       slot = Value(slot),
       fireAt = Value(fireAt);
  static Insertable<AlarmRow> custom({
    Expression<int>? notificationId,
    Expression<String>? routineId,
    Expression<String>? day,
    Expression<int>? slot,
    Expression<int>? fireAt,
  }) {
    return RawValuesInsertable({
      if (notificationId != null) 'notification_id': notificationId,
      if (routineId != null) 'routine_id': routineId,
      if (day != null) 'day': day,
      if (slot != null) 'slot': slot,
      if (fireAt != null) 'fire_at': fireAt,
    });
  }

  AlarmsCompanion copyWith({
    Value<int>? notificationId,
    Value<String>? routineId,
    Value<String>? day,
    Value<int>? slot,
    Value<int>? fireAt,
  }) {
    return AlarmsCompanion(
      notificationId: notificationId ?? this.notificationId,
      routineId: routineId ?? this.routineId,
      day: day ?? this.day,
      slot: slot ?? this.slot,
      fireAt: fireAt ?? this.fireAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (notificationId.present) {
      map['notification_id'] = Variable<int>(notificationId.value);
    }
    if (routineId.present) {
      map['routine_id'] = Variable<String>(routineId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (slot.present) {
      map['slot'] = Variable<int>(slot.value);
    }
    if (fireAt.present) {
      map['fire_at'] = Variable<int>(fireAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlarmsCompanion(')
          ..write('notificationId: $notificationId, ')
          ..write('routineId: $routineId, ')
          ..write('day: $day, ')
          ..write('slot: $slot, ')
          ..write('fireAt: $fireAt')
          ..write(')'))
        .toString();
  }
}

class DailyUpdates extends Table with TableInfo<DailyUpdates, DailyUpdateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  DailyUpdates(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _spaceIdMeta = const VerificationMeta(
    'spaceId',
  );
  late final GeneratedColumn<String> spaceId = GeneratedColumn<String>(
    'space_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES spaces(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (state IN (\'draft\', \'queued\', \'sent\'))',
  );
  static const VerificationMeta _autoMeta = const VerificationMeta('auto');
  late final GeneratedColumn<int> auto = GeneratedColumn<int>(
    'auto',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _moodMeta = const VerificationMeta('mood');
  late final GeneratedColumn<int> mood = GeneratedColumn<int>(
    'mood',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (mood BETWEEN 1 AND 5)',
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (length(note) <= 140)',
  );
  static const VerificationMeta _doneMeta = const VerificationMeta('done');
  late final GeneratedColumn<int> done = GeneratedColumn<int>(
    'done',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  late final GeneratedColumn<int> total = GeneratedColumn<int>(
    'total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _itemsMeta = const VerificationMeta('items');
  late final GeneratedColumn<String> items = GeneratedColumn<String>(
    'items',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sentAtMeta = const VerificationMeta('sentAt');
  late final GeneratedColumn<int> sentAt = GeneratedColumn<int>(
    'sent_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    spaceId,
    day,
    state,
    auto,
    mood,
    note,
    done,
    total,
    items,
    sentAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_updates';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyUpdateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('space_id')) {
      context.handle(
        _spaceIdMeta,
        spaceId.isAcceptableOrUnknown(data['space_id']!, _spaceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_spaceIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('auto')) {
      context.handle(
        _autoMeta,
        auto.isAcceptableOrUnknown(data['auto']!, _autoMeta),
      );
    }
    if (data.containsKey('mood')) {
      context.handle(
        _moodMeta,
        mood.isAcceptableOrUnknown(data['mood']!, _moodMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('done')) {
      context.handle(
        _doneMeta,
        done.isAcceptableOrUnknown(data['done']!, _doneMeta),
      );
    } else if (isInserting) {
      context.missing(_doneMeta);
    }
    if (data.containsKey('total')) {
      context.handle(
        _totalMeta,
        total.isAcceptableOrUnknown(data['total']!, _totalMeta),
      );
    } else if (isInserting) {
      context.missing(_totalMeta);
    }
    if (data.containsKey('items')) {
      context.handle(
        _itemsMeta,
        items.isAcceptableOrUnknown(data['items']!, _itemsMeta),
      );
    } else if (isInserting) {
      context.missing(_itemsMeta);
    }
    if (data.containsKey('sent_at')) {
      context.handle(
        _sentAtMeta,
        sentAt.isAcceptableOrUnknown(data['sent_at']!, _sentAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {spaceId, day};
  @override
  DailyUpdateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyUpdateRow(
      spaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}space_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      auto: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}auto'],
      )!,
      mood: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mood'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      done: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}done'],
      )!,
      total: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total'],
      )!,
      items: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}items'],
      )!,
      sentAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sent_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  DailyUpdates createAlias(String alias) {
    return DailyUpdates(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const ['PRIMARY KEY (space_id, day)'];
  @override
  bool get dontWriteConstraints => true;
}

class DailyUpdateRow extends DataClass implements Insertable<DailyUpdateRow> {
  final String spaceId;
  final String day;
  final String state;
  final int auto;
  final int? mood;
  final String? note;
  final int done;
  final int total;
  final String items;
  final int? sentAt;
  final int updatedAt;
  const DailyUpdateRow({
    required this.spaceId,
    required this.day,
    required this.state,
    required this.auto,
    this.mood,
    this.note,
    required this.done,
    required this.total,
    required this.items,
    this.sentAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['space_id'] = Variable<String>(spaceId);
    map['day'] = Variable<String>(day);
    map['state'] = Variable<String>(state);
    map['auto'] = Variable<int>(auto);
    if (!nullToAbsent || mood != null) {
      map['mood'] = Variable<int>(mood);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['done'] = Variable<int>(done);
    map['total'] = Variable<int>(total);
    map['items'] = Variable<String>(items);
    if (!nullToAbsent || sentAt != null) {
      map['sent_at'] = Variable<int>(sentAt);
    }
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  DailyUpdatesCompanion toCompanion(bool nullToAbsent) {
    return DailyUpdatesCompanion(
      spaceId: Value(spaceId),
      day: Value(day),
      state: Value(state),
      auto: Value(auto),
      mood: mood == null && nullToAbsent ? const Value.absent() : Value(mood),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      done: Value(done),
      total: Value(total),
      items: Value(items),
      sentAt: sentAt == null && nullToAbsent
          ? const Value.absent()
          : Value(sentAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory DailyUpdateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyUpdateRow(
      spaceId: serializer.fromJson<String>(json['space_id']),
      day: serializer.fromJson<String>(json['day']),
      state: serializer.fromJson<String>(json['state']),
      auto: serializer.fromJson<int>(json['auto']),
      mood: serializer.fromJson<int?>(json['mood']),
      note: serializer.fromJson<String?>(json['note']),
      done: serializer.fromJson<int>(json['done']),
      total: serializer.fromJson<int>(json['total']),
      items: serializer.fromJson<String>(json['items']),
      sentAt: serializer.fromJson<int?>(json['sent_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'space_id': serializer.toJson<String>(spaceId),
      'day': serializer.toJson<String>(day),
      'state': serializer.toJson<String>(state),
      'auto': serializer.toJson<int>(auto),
      'mood': serializer.toJson<int?>(mood),
      'note': serializer.toJson<String?>(note),
      'done': serializer.toJson<int>(done),
      'total': serializer.toJson<int>(total),
      'items': serializer.toJson<String>(items),
      'sent_at': serializer.toJson<int?>(sentAt),
      'updated_at': serializer.toJson<int>(updatedAt),
    };
  }

  DailyUpdateRow copyWith({
    String? spaceId,
    String? day,
    String? state,
    int? auto,
    Value<int?> mood = const Value.absent(),
    Value<String?> note = const Value.absent(),
    int? done,
    int? total,
    String? items,
    Value<int?> sentAt = const Value.absent(),
    int? updatedAt,
  }) => DailyUpdateRow(
    spaceId: spaceId ?? this.spaceId,
    day: day ?? this.day,
    state: state ?? this.state,
    auto: auto ?? this.auto,
    mood: mood.present ? mood.value : this.mood,
    note: note.present ? note.value : this.note,
    done: done ?? this.done,
    total: total ?? this.total,
    items: items ?? this.items,
    sentAt: sentAt.present ? sentAt.value : this.sentAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DailyUpdateRow copyWithCompanion(DailyUpdatesCompanion data) {
    return DailyUpdateRow(
      spaceId: data.spaceId.present ? data.spaceId.value : this.spaceId,
      day: data.day.present ? data.day.value : this.day,
      state: data.state.present ? data.state.value : this.state,
      auto: data.auto.present ? data.auto.value : this.auto,
      mood: data.mood.present ? data.mood.value : this.mood,
      note: data.note.present ? data.note.value : this.note,
      done: data.done.present ? data.done.value : this.done,
      total: data.total.present ? data.total.value : this.total,
      items: data.items.present ? data.items.value : this.items,
      sentAt: data.sentAt.present ? data.sentAt.value : this.sentAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyUpdateRow(')
          ..write('spaceId: $spaceId, ')
          ..write('day: $day, ')
          ..write('state: $state, ')
          ..write('auto: $auto, ')
          ..write('mood: $mood, ')
          ..write('note: $note, ')
          ..write('done: $done, ')
          ..write('total: $total, ')
          ..write('items: $items, ')
          ..write('sentAt: $sentAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    spaceId,
    day,
    state,
    auto,
    mood,
    note,
    done,
    total,
    items,
    sentAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyUpdateRow &&
          other.spaceId == this.spaceId &&
          other.day == this.day &&
          other.state == this.state &&
          other.auto == this.auto &&
          other.mood == this.mood &&
          other.note == this.note &&
          other.done == this.done &&
          other.total == this.total &&
          other.items == this.items &&
          other.sentAt == this.sentAt &&
          other.updatedAt == this.updatedAt);
}

class DailyUpdatesCompanion extends UpdateCompanion<DailyUpdateRow> {
  final Value<String> spaceId;
  final Value<String> day;
  final Value<String> state;
  final Value<int> auto;
  final Value<int?> mood;
  final Value<String?> note;
  final Value<int> done;
  final Value<int> total;
  final Value<String> items;
  final Value<int?> sentAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const DailyUpdatesCompanion({
    this.spaceId = const Value.absent(),
    this.day = const Value.absent(),
    this.state = const Value.absent(),
    this.auto = const Value.absent(),
    this.mood = const Value.absent(),
    this.note = const Value.absent(),
    this.done = const Value.absent(),
    this.total = const Value.absent(),
    this.items = const Value.absent(),
    this.sentAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyUpdatesCompanion.insert({
    required String spaceId,
    required String day,
    required String state,
    this.auto = const Value.absent(),
    this.mood = const Value.absent(),
    this.note = const Value.absent(),
    required int done,
    required int total,
    required String items,
    this.sentAt = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : spaceId = Value(spaceId),
       day = Value(day),
       state = Value(state),
       done = Value(done),
       total = Value(total),
       items = Value(items),
       updatedAt = Value(updatedAt);
  static Insertable<DailyUpdateRow> custom({
    Expression<String>? spaceId,
    Expression<String>? day,
    Expression<String>? state,
    Expression<int>? auto,
    Expression<int>? mood,
    Expression<String>? note,
    Expression<int>? done,
    Expression<int>? total,
    Expression<String>? items,
    Expression<int>? sentAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (spaceId != null) 'space_id': spaceId,
      if (day != null) 'day': day,
      if (state != null) 'state': state,
      if (auto != null) 'auto': auto,
      if (mood != null) 'mood': mood,
      if (note != null) 'note': note,
      if (done != null) 'done': done,
      if (total != null) 'total': total,
      if (items != null) 'items': items,
      if (sentAt != null) 'sent_at': sentAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyUpdatesCompanion copyWith({
    Value<String>? spaceId,
    Value<String>? day,
    Value<String>? state,
    Value<int>? auto,
    Value<int?>? mood,
    Value<String?>? note,
    Value<int>? done,
    Value<int>? total,
    Value<String>? items,
    Value<int?>? sentAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return DailyUpdatesCompanion(
      spaceId: spaceId ?? this.spaceId,
      day: day ?? this.day,
      state: state ?? this.state,
      auto: auto ?? this.auto,
      mood: mood ?? this.mood,
      note: note ?? this.note,
      done: done ?? this.done,
      total: total ?? this.total,
      items: items ?? this.items,
      sentAt: sentAt ?? this.sentAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (spaceId.present) {
      map['space_id'] = Variable<String>(spaceId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (auto.present) {
      map['auto'] = Variable<int>(auto.value);
    }
    if (mood.present) {
      map['mood'] = Variable<int>(mood.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (done.present) {
      map['done'] = Variable<int>(done.value);
    }
    if (total.present) {
      map['total'] = Variable<int>(total.value);
    }
    if (items.present) {
      map['items'] = Variable<String>(items.value);
    }
    if (sentAt.present) {
      map['sent_at'] = Variable<int>(sentAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyUpdatesCompanion(')
          ..write('spaceId: $spaceId, ')
          ..write('day: $day, ')
          ..write('state: $state, ')
          ..write('auto: $auto, ')
          ..write('mood: $mood, ')
          ..write('note: $note, ')
          ..write('done: $done, ')
          ..write('total: $total, ')
          ..write('items: $items, ')
          ..write('sentAt: $sentAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class UpdateReplies extends Table
    with TableInfo<UpdateReplies, UpdateReplyRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  UpdateReplies(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _spaceIdMeta = const VerificationMeta(
    'spaceId',
  );
  late final GeneratedColumn<String> spaceId = GeneratedColumn<String>(
    'space_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _emojiMeta = const VerificationMeta('emoji');
  late final GeneratedColumn<String> emoji = GeneratedColumn<String>(
    'emoji',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _text$Meta = const VerificationMeta('text\$');
  late final GeneratedColumn<String> text$ = GeneratedColumn<String>(
    'text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (length(text) <= 140)',
  );
  static const VerificationMeta _seenAtMeta = const VerificationMeta('seenAt');
  late final GeneratedColumn<int> seenAt = GeneratedColumn<int>(
    'seen_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _repliedAtMeta = const VerificationMeta(
    'repliedAt',
  );
  late final GeneratedColumn<int> repliedAt = GeneratedColumn<int>(
    'replied_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    spaceId,
    day,
    uid,
    emoji,
    text$,
    seenAt,
    repliedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'update_replies';
  @override
  VerificationContext validateIntegrity(
    Insertable<UpdateReplyRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('space_id')) {
      context.handle(
        _spaceIdMeta,
        spaceId.isAcceptableOrUnknown(data['space_id']!, _spaceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_spaceIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('emoji')) {
      context.handle(
        _emojiMeta,
        emoji.isAcceptableOrUnknown(data['emoji']!, _emojiMeta),
      );
    }
    if (data.containsKey('text')) {
      context.handle(
        _text$Meta,
        text$.isAcceptableOrUnknown(data['text']!, _text$Meta),
      );
    }
    if (data.containsKey('seen_at')) {
      context.handle(
        _seenAtMeta,
        seenAt.isAcceptableOrUnknown(data['seen_at']!, _seenAtMeta),
      );
    }
    if (data.containsKey('replied_at')) {
      context.handle(
        _repliedAtMeta,
        repliedAt.isAcceptableOrUnknown(data['replied_at']!, _repliedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {spaceId, day, uid};
  @override
  UpdateReplyRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UpdateReplyRow(
      spaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}space_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      )!,
      emoji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}emoji'],
      ),
      text$: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      ),
      seenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seen_at'],
      ),
      repliedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}replied_at'],
      ),
    );
  }

  @override
  UpdateReplies createAlias(String alias) {
    return UpdateReplies(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY (space_id, day, uid)',
    'FOREIGN KEY (space_id, day) REFERENCES daily_updates(space_id, day) ON DELETE CASCADE',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class UpdateReplyRow extends DataClass implements Insertable<UpdateReplyRow> {
  final String spaceId;
  final String day;
  final String uid;
  final String? emoji;
  final String? text$;
  final int? seenAt;
  final int? repliedAt;
  const UpdateReplyRow({
    required this.spaceId,
    required this.day,
    required this.uid,
    this.emoji,
    this.text$,
    this.seenAt,
    this.repliedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['space_id'] = Variable<String>(spaceId);
    map['day'] = Variable<String>(day);
    map['uid'] = Variable<String>(uid);
    if (!nullToAbsent || emoji != null) {
      map['emoji'] = Variable<String>(emoji);
    }
    if (!nullToAbsent || text$ != null) {
      map['text'] = Variable<String>(text$);
    }
    if (!nullToAbsent || seenAt != null) {
      map['seen_at'] = Variable<int>(seenAt);
    }
    if (!nullToAbsent || repliedAt != null) {
      map['replied_at'] = Variable<int>(repliedAt);
    }
    return map;
  }

  UpdateRepliesCompanion toCompanion(bool nullToAbsent) {
    return UpdateRepliesCompanion(
      spaceId: Value(spaceId),
      day: Value(day),
      uid: Value(uid),
      emoji: emoji == null && nullToAbsent
          ? const Value.absent()
          : Value(emoji),
      text$: text$ == null && nullToAbsent
          ? const Value.absent()
          : Value(text$),
      seenAt: seenAt == null && nullToAbsent
          ? const Value.absent()
          : Value(seenAt),
      repliedAt: repliedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(repliedAt),
    );
  }

  factory UpdateReplyRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UpdateReplyRow(
      spaceId: serializer.fromJson<String>(json['space_id']),
      day: serializer.fromJson<String>(json['day']),
      uid: serializer.fromJson<String>(json['uid']),
      emoji: serializer.fromJson<String?>(json['emoji']),
      text$: serializer.fromJson<String?>(json['text']),
      seenAt: serializer.fromJson<int?>(json['seen_at']),
      repliedAt: serializer.fromJson<int?>(json['replied_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'space_id': serializer.toJson<String>(spaceId),
      'day': serializer.toJson<String>(day),
      'uid': serializer.toJson<String>(uid),
      'emoji': serializer.toJson<String?>(emoji),
      'text': serializer.toJson<String?>(text$),
      'seen_at': serializer.toJson<int?>(seenAt),
      'replied_at': serializer.toJson<int?>(repliedAt),
    };
  }

  UpdateReplyRow copyWith({
    String? spaceId,
    String? day,
    String? uid,
    Value<String?> emoji = const Value.absent(),
    Value<String?> text$ = const Value.absent(),
    Value<int?> seenAt = const Value.absent(),
    Value<int?> repliedAt = const Value.absent(),
  }) => UpdateReplyRow(
    spaceId: spaceId ?? this.spaceId,
    day: day ?? this.day,
    uid: uid ?? this.uid,
    emoji: emoji.present ? emoji.value : this.emoji,
    text$: text$.present ? text$.value : this.text$,
    seenAt: seenAt.present ? seenAt.value : this.seenAt,
    repliedAt: repliedAt.present ? repliedAt.value : this.repliedAt,
  );
  UpdateReplyRow copyWithCompanion(UpdateRepliesCompanion data) {
    return UpdateReplyRow(
      spaceId: data.spaceId.present ? data.spaceId.value : this.spaceId,
      day: data.day.present ? data.day.value : this.day,
      uid: data.uid.present ? data.uid.value : this.uid,
      emoji: data.emoji.present ? data.emoji.value : this.emoji,
      text$: data.text$.present ? data.text$.value : this.text$,
      seenAt: data.seenAt.present ? data.seenAt.value : this.seenAt,
      repliedAt: data.repliedAt.present ? data.repliedAt.value : this.repliedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UpdateReplyRow(')
          ..write('spaceId: $spaceId, ')
          ..write('day: $day, ')
          ..write('uid: $uid, ')
          ..write('emoji: $emoji, ')
          ..write('text\$: ${text$}, ')
          ..write('seenAt: $seenAt, ')
          ..write('repliedAt: $repliedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(spaceId, day, uid, emoji, text$, seenAt, repliedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UpdateReplyRow &&
          other.spaceId == this.spaceId &&
          other.day == this.day &&
          other.uid == this.uid &&
          other.emoji == this.emoji &&
          other.text$ == this.text$ &&
          other.seenAt == this.seenAt &&
          other.repliedAt == this.repliedAt);
}

class UpdateRepliesCompanion extends UpdateCompanion<UpdateReplyRow> {
  final Value<String> spaceId;
  final Value<String> day;
  final Value<String> uid;
  final Value<String?> emoji;
  final Value<String?> text$;
  final Value<int?> seenAt;
  final Value<int?> repliedAt;
  final Value<int> rowid;
  const UpdateRepliesCompanion({
    this.spaceId = const Value.absent(),
    this.day = const Value.absent(),
    this.uid = const Value.absent(),
    this.emoji = const Value.absent(),
    this.text$ = const Value.absent(),
    this.seenAt = const Value.absent(),
    this.repliedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UpdateRepliesCompanion.insert({
    required String spaceId,
    required String day,
    required String uid,
    this.emoji = const Value.absent(),
    this.text$ = const Value.absent(),
    this.seenAt = const Value.absent(),
    this.repliedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : spaceId = Value(spaceId),
       day = Value(day),
       uid = Value(uid);
  static Insertable<UpdateReplyRow> custom({
    Expression<String>? spaceId,
    Expression<String>? day,
    Expression<String>? uid,
    Expression<String>? emoji,
    Expression<String>? text$,
    Expression<int>? seenAt,
    Expression<int>? repliedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (spaceId != null) 'space_id': spaceId,
      if (day != null) 'day': day,
      if (uid != null) 'uid': uid,
      if (emoji != null) 'emoji': emoji,
      if (text$ != null) 'text': text$,
      if (seenAt != null) 'seen_at': seenAt,
      if (repliedAt != null) 'replied_at': repliedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UpdateRepliesCompanion copyWith({
    Value<String>? spaceId,
    Value<String>? day,
    Value<String>? uid,
    Value<String?>? emoji,
    Value<String?>? text$,
    Value<int?>? seenAt,
    Value<int?>? repliedAt,
    Value<int>? rowid,
  }) {
    return UpdateRepliesCompanion(
      spaceId: spaceId ?? this.spaceId,
      day: day ?? this.day,
      uid: uid ?? this.uid,
      emoji: emoji ?? this.emoji,
      text$: text$ ?? this.text$,
      seenAt: seenAt ?? this.seenAt,
      repliedAt: repliedAt ?? this.repliedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (spaceId.present) {
      map['space_id'] = Variable<String>(spaceId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (emoji.present) {
      map['emoji'] = Variable<String>(emoji.value);
    }
    if (text$.present) {
      map['text'] = Variable<String>(text$.value);
    }
    if (seenAt.present) {
      map['seen_at'] = Variable<int>(seenAt.value);
    }
    if (repliedAt.present) {
      map['replied_at'] = Variable<int>(repliedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UpdateRepliesCompanion(')
          ..write('spaceId: $spaceId, ')
          ..write('day: $day, ')
          ..write('uid: $uid, ')
          ..write('emoji: $emoji, ')
          ..write('text\$: ${text$}, ')
          ..write('seenAt: $seenAt, ')
          ..write('repliedAt: $repliedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class DayNotes extends Table with TableInfo<DayNotes, DayNoteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  DayNotes(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _moodMeta = const VerificationMeta('mood');
  late final GeneratedColumn<int> mood = GeneratedColumn<int>(
    'mood',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (mood BETWEEN 1 AND 5)',
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (length(note) <= 140)',
  );
  static const VerificationMeta _reasonsMeta = const VerificationMeta(
    'reasons',
  );
  late final GeneratedColumn<String> reasons = GeneratedColumn<String>(
    'reasons',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'{}\'',
    defaultValue: const CustomExpression('\'{}\''),
  );
  static const VerificationMeta _closedAtMeta = const VerificationMeta(
    'closedAt',
  );
  late final GeneratedColumn<int> closedAt = GeneratedColumn<int>(
    'closed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [day, mood, note, reasons, closedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'day_notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<DayNoteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('mood')) {
      context.handle(
        _moodMeta,
        mood.isAcceptableOrUnknown(data['mood']!, _moodMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('reasons')) {
      context.handle(
        _reasonsMeta,
        reasons.isAcceptableOrUnknown(data['reasons']!, _reasonsMeta),
      );
    }
    if (data.containsKey('closed_at')) {
      context.handle(
        _closedAtMeta,
        closedAt.isAcceptableOrUnknown(data['closed_at']!, _closedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day};
  @override
  DayNoteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DayNoteRow(
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      mood: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mood'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      reasons: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reasons'],
      )!,
      closedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}closed_at'],
      ),
    );
  }

  @override
  DayNotes createAlias(String alias) {
    return DayNotes(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class DayNoteRow extends DataClass implements Insertable<DayNoteRow> {
  final String day;
  final int? mood;
  final String? note;
  final String reasons;
  final int? closedAt;
  const DayNoteRow({
    required this.day,
    this.mood,
    this.note,
    required this.reasons,
    this.closedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    if (!nullToAbsent || mood != null) {
      map['mood'] = Variable<int>(mood);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['reasons'] = Variable<String>(reasons);
    if (!nullToAbsent || closedAt != null) {
      map['closed_at'] = Variable<int>(closedAt);
    }
    return map;
  }

  DayNotesCompanion toCompanion(bool nullToAbsent) {
    return DayNotesCompanion(
      day: Value(day),
      mood: mood == null && nullToAbsent ? const Value.absent() : Value(mood),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      reasons: Value(reasons),
      closedAt: closedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(closedAt),
    );
  }

  factory DayNoteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DayNoteRow(
      day: serializer.fromJson<String>(json['day']),
      mood: serializer.fromJson<int?>(json['mood']),
      note: serializer.fromJson<String?>(json['note']),
      reasons: serializer.fromJson<String>(json['reasons']),
      closedAt: serializer.fromJson<int?>(json['closed_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'mood': serializer.toJson<int?>(mood),
      'note': serializer.toJson<String?>(note),
      'reasons': serializer.toJson<String>(reasons),
      'closed_at': serializer.toJson<int?>(closedAt),
    };
  }

  DayNoteRow copyWith({
    String? day,
    Value<int?> mood = const Value.absent(),
    Value<String?> note = const Value.absent(),
    String? reasons,
    Value<int?> closedAt = const Value.absent(),
  }) => DayNoteRow(
    day: day ?? this.day,
    mood: mood.present ? mood.value : this.mood,
    note: note.present ? note.value : this.note,
    reasons: reasons ?? this.reasons,
    closedAt: closedAt.present ? closedAt.value : this.closedAt,
  );
  DayNoteRow copyWithCompanion(DayNotesCompanion data) {
    return DayNoteRow(
      day: data.day.present ? data.day.value : this.day,
      mood: data.mood.present ? data.mood.value : this.mood,
      note: data.note.present ? data.note.value : this.note,
      reasons: data.reasons.present ? data.reasons.value : this.reasons,
      closedAt: data.closedAt.present ? data.closedAt.value : this.closedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DayNoteRow(')
          ..write('day: $day, ')
          ..write('mood: $mood, ')
          ..write('note: $note, ')
          ..write('reasons: $reasons, ')
          ..write('closedAt: $closedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, mood, note, reasons, closedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DayNoteRow &&
          other.day == this.day &&
          other.mood == this.mood &&
          other.note == this.note &&
          other.reasons == this.reasons &&
          other.closedAt == this.closedAt);
}

class DayNotesCompanion extends UpdateCompanion<DayNoteRow> {
  final Value<String> day;
  final Value<int?> mood;
  final Value<String?> note;
  final Value<String> reasons;
  final Value<int?> closedAt;
  final Value<int> rowid;
  const DayNotesCompanion({
    this.day = const Value.absent(),
    this.mood = const Value.absent(),
    this.note = const Value.absent(),
    this.reasons = const Value.absent(),
    this.closedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DayNotesCompanion.insert({
    required String day,
    this.mood = const Value.absent(),
    this.note = const Value.absent(),
    this.reasons = const Value.absent(),
    this.closedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : day = Value(day);
  static Insertable<DayNoteRow> custom({
    Expression<String>? day,
    Expression<int>? mood,
    Expression<String>? note,
    Expression<String>? reasons,
    Expression<int>? closedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (mood != null) 'mood': mood,
      if (note != null) 'note': note,
      if (reasons != null) 'reasons': reasons,
      if (closedAt != null) 'closed_at': closedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DayNotesCompanion copyWith({
    Value<String>? day,
    Value<int?>? mood,
    Value<String?>? note,
    Value<String>? reasons,
    Value<int?>? closedAt,
    Value<int>? rowid,
  }) {
    return DayNotesCompanion(
      day: day ?? this.day,
      mood: mood ?? this.mood,
      note: note ?? this.note,
      reasons: reasons ?? this.reasons,
      closedAt: closedAt ?? this.closedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (mood.present) {
      map['mood'] = Variable<int>(mood.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (reasons.present) {
      map['reasons'] = Variable<String>(reasons.value);
    }
    if (closedAt.present) {
      map['closed_at'] = Variable<int>(closedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DayNotesCompanion(')
          ..write('day: $day, ')
          ..write('mood: $mood, ')
          ..write('note: $note, ')
          ..write('reasons: $reasons, ')
          ..write('closedAt: $closedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Milestones extends Table with TableInfo<Milestones, MilestoneRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Milestones(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _reachedOnMeta = const VerificationMeta(
    'reachedOn',
  );
  late final GeneratedColumn<String> reachedOn = GeneratedColumn<String>(
    'reached_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _seenMeta = const VerificationMeta('seen');
  late final GeneratedColumn<int> seen = GeneratedColumn<int>(
    'seen',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  @override
  List<GeneratedColumn> get $columns => [key, reachedOn, seen];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'milestones';
  @override
  VerificationContext validateIntegrity(
    Insertable<MilestoneRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('reached_on')) {
      context.handle(
        _reachedOnMeta,
        reachedOn.isAcceptableOrUnknown(data['reached_on']!, _reachedOnMeta),
      );
    } else if (isInserting) {
      context.missing(_reachedOnMeta);
    }
    if (data.containsKey('seen')) {
      context.handle(
        _seenMeta,
        seen.isAcceptableOrUnknown(data['seen']!, _seenMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  MilestoneRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MilestoneRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      reachedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reached_on'],
      )!,
      seen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seen'],
      )!,
    );
  }

  @override
  Milestones createAlias(String alias) {
    return Milestones(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class MilestoneRow extends DataClass implements Insertable<MilestoneRow> {
  final String key;
  final String reachedOn;
  final int seen;
  const MilestoneRow({
    required this.key,
    required this.reachedOn,
    required this.seen,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['reached_on'] = Variable<String>(reachedOn);
    map['seen'] = Variable<int>(seen);
    return map;
  }

  MilestonesCompanion toCompanion(bool nullToAbsent) {
    return MilestonesCompanion(
      key: Value(key),
      reachedOn: Value(reachedOn),
      seen: Value(seen),
    );
  }

  factory MilestoneRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MilestoneRow(
      key: serializer.fromJson<String>(json['key']),
      reachedOn: serializer.fromJson<String>(json['reached_on']),
      seen: serializer.fromJson<int>(json['seen']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'reached_on': serializer.toJson<String>(reachedOn),
      'seen': serializer.toJson<int>(seen),
    };
  }

  MilestoneRow copyWith({String? key, String? reachedOn, int? seen}) =>
      MilestoneRow(
        key: key ?? this.key,
        reachedOn: reachedOn ?? this.reachedOn,
        seen: seen ?? this.seen,
      );
  MilestoneRow copyWithCompanion(MilestonesCompanion data) {
    return MilestoneRow(
      key: data.key.present ? data.key.value : this.key,
      reachedOn: data.reachedOn.present ? data.reachedOn.value : this.reachedOn,
      seen: data.seen.present ? data.seen.value : this.seen,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MilestoneRow(')
          ..write('key: $key, ')
          ..write('reachedOn: $reachedOn, ')
          ..write('seen: $seen')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, reachedOn, seen);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MilestoneRow &&
          other.key == this.key &&
          other.reachedOn == this.reachedOn &&
          other.seen == this.seen);
}

class MilestonesCompanion extends UpdateCompanion<MilestoneRow> {
  final Value<String> key;
  final Value<String> reachedOn;
  final Value<int> seen;
  final Value<int> rowid;
  const MilestonesCompanion({
    this.key = const Value.absent(),
    this.reachedOn = const Value.absent(),
    this.seen = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MilestonesCompanion.insert({
    required String key,
    required String reachedOn,
    this.seen = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       reachedOn = Value(reachedOn);
  static Insertable<MilestoneRow> custom({
    Expression<String>? key,
    Expression<String>? reachedOn,
    Expression<int>? seen,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (reachedOn != null) 'reached_on': reachedOn,
      if (seen != null) 'seen': seen,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MilestonesCompanion copyWith({
    Value<String>? key,
    Value<String>? reachedOn,
    Value<int>? seen,
    Value<int>? rowid,
  }) {
    return MilestonesCompanion(
      key: key ?? this.key,
      reachedOn: reachedOn ?? this.reachedOn,
      seen: seen ?? this.seen,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (reachedOn.present) {
      map['reached_on'] = Variable<String>(reachedOn.value);
    }
    if (seen.present) {
      map['seen'] = Variable<int>(seen.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MilestonesCompanion(')
          ..write('key: $key, ')
          ..write('reachedOn: $reachedOn, ')
          ..write('seen: $seen, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Inbox extends Table with TableInfo<Inbox, InboxRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Inbox(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _spaceIdMeta = const VerificationMeta(
    'spaceId',
  );
  late final GeneratedColumn<String> spaceId = GeneratedColumn<String>(
    'space_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _refMeta = const VerificationMeta('ref');
  late final GeneratedColumn<String> ref = GeneratedColumn<String>(
    'ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  late final GeneratedColumn<int> at = GeneratedColumn<int>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _readAtMeta = const VerificationMeta('readAt');
  late final GeneratedColumn<int> readAt = GeneratedColumn<int>(
    'read_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [id, kind, spaceId, ref, at, readAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<InboxRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('space_id')) {
      context.handle(
        _spaceIdMeta,
        spaceId.isAcceptableOrUnknown(data['space_id']!, _spaceIdMeta),
      );
    }
    if (data.containsKey('ref')) {
      context.handle(
        _refMeta,
        ref.isAcceptableOrUnknown(data['ref']!, _refMeta),
      );
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('read_at')) {
      context.handle(
        _readAtMeta,
        readAt.isAcceptableOrUnknown(data['read_at']!, _readAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InboxRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InboxRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      spaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}space_id'],
      ),
      ref: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref'],
      ),
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at'],
      )!,
      readAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}read_at'],
      ),
    );
  }

  @override
  Inbox createAlias(String alias) {
    return Inbox(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class InboxRow extends DataClass implements Insertable<InboxRow> {
  final String id;
  final String kind;
  final String? spaceId;
  final String? ref;
  final int at;
  final int? readAt;
  const InboxRow({
    required this.id,
    required this.kind,
    this.spaceId,
    this.ref,
    required this.at,
    this.readAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || spaceId != null) {
      map['space_id'] = Variable<String>(spaceId);
    }
    if (!nullToAbsent || ref != null) {
      map['ref'] = Variable<String>(ref);
    }
    map['at'] = Variable<int>(at);
    if (!nullToAbsent || readAt != null) {
      map['read_at'] = Variable<int>(readAt);
    }
    return map;
  }

  InboxCompanion toCompanion(bool nullToAbsent) {
    return InboxCompanion(
      id: Value(id),
      kind: Value(kind),
      spaceId: spaceId == null && nullToAbsent
          ? const Value.absent()
          : Value(spaceId),
      ref: ref == null && nullToAbsent ? const Value.absent() : Value(ref),
      at: Value(at),
      readAt: readAt == null && nullToAbsent
          ? const Value.absent()
          : Value(readAt),
    );
  }

  factory InboxRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InboxRow(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      spaceId: serializer.fromJson<String?>(json['space_id']),
      ref: serializer.fromJson<String?>(json['ref']),
      at: serializer.fromJson<int>(json['at']),
      readAt: serializer.fromJson<int?>(json['read_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'space_id': serializer.toJson<String?>(spaceId),
      'ref': serializer.toJson<String?>(ref),
      'at': serializer.toJson<int>(at),
      'read_at': serializer.toJson<int?>(readAt),
    };
  }

  InboxRow copyWith({
    String? id,
    String? kind,
    Value<String?> spaceId = const Value.absent(),
    Value<String?> ref = const Value.absent(),
    int? at,
    Value<int?> readAt = const Value.absent(),
  }) => InboxRow(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    spaceId: spaceId.present ? spaceId.value : this.spaceId,
    ref: ref.present ? ref.value : this.ref,
    at: at ?? this.at,
    readAt: readAt.present ? readAt.value : this.readAt,
  );
  InboxRow copyWithCompanion(InboxCompanion data) {
    return InboxRow(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      spaceId: data.spaceId.present ? data.spaceId.value : this.spaceId,
      ref: data.ref.present ? data.ref.value : this.ref,
      at: data.at.present ? data.at.value : this.at,
      readAt: data.readAt.present ? data.readAt.value : this.readAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InboxRow(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('spaceId: $spaceId, ')
          ..write('ref: $ref, ')
          ..write('at: $at, ')
          ..write('readAt: $readAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, kind, spaceId, ref, at, readAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InboxRow &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.spaceId == this.spaceId &&
          other.ref == this.ref &&
          other.at == this.at &&
          other.readAt == this.readAt);
}

class InboxCompanion extends UpdateCompanion<InboxRow> {
  final Value<String> id;
  final Value<String> kind;
  final Value<String?> spaceId;
  final Value<String?> ref;
  final Value<int> at;
  final Value<int?> readAt;
  final Value<int> rowid;
  const InboxCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.spaceId = const Value.absent(),
    this.ref = const Value.absent(),
    this.at = const Value.absent(),
    this.readAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InboxCompanion.insert({
    required String id,
    required String kind,
    this.spaceId = const Value.absent(),
    this.ref = const Value.absent(),
    required int at,
    this.readAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       at = Value(at);
  static Insertable<InboxRow> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? spaceId,
    Expression<String>? ref,
    Expression<int>? at,
    Expression<int>? readAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (spaceId != null) 'space_id': spaceId,
      if (ref != null) 'ref': ref,
      if (at != null) 'at': at,
      if (readAt != null) 'read_at': readAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InboxCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<String?>? spaceId,
    Value<String?>? ref,
    Value<int>? at,
    Value<int?>? readAt,
    Value<int>? rowid,
  }) {
    return InboxCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      spaceId: spaceId ?? this.spaceId,
      ref: ref ?? this.ref,
      at: at ?? this.at,
      readAt: readAt ?? this.readAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (spaceId.present) {
      map['space_id'] = Variable<String>(spaceId.value);
    }
    if (ref.present) {
      map['ref'] = Variable<String>(ref.value);
    }
    if (at.present) {
      map['at'] = Variable<int>(at.value);
    }
    if (readAt.present) {
      map['read_at'] = Variable<int>(readAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InboxCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('spaceId: $spaceId, ')
          ..write('ref: $ref, ')
          ..write('at: $at, ')
          ..write('readAt: $readAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Blocked extends Table with TableInfo<Blocked, BlockedRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Blocked(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  late final GeneratedColumn<int> at = GeneratedColumn<int>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [uid, name, at];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'blocked';
  @override
  VerificationContext validateIntegrity(
    Insertable<BlockedRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uid};
  @override
  BlockedRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BlockedRow(
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      ),
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at'],
      )!,
    );
  }

  @override
  Blocked createAlias(String alias) {
    return Blocked(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class BlockedRow extends DataClass implements Insertable<BlockedRow> {
  final String uid;
  final String? name;
  final int at;
  const BlockedRow({required this.uid, this.name, required this.at});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uid'] = Variable<String>(uid);
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    map['at'] = Variable<int>(at);
    return map;
  }

  BlockedCompanion toCompanion(bool nullToAbsent) {
    return BlockedCompanion(
      uid: Value(uid),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      at: Value(at),
    );
  }

  factory BlockedRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BlockedRow(
      uid: serializer.fromJson<String>(json['uid']),
      name: serializer.fromJson<String?>(json['name']),
      at: serializer.fromJson<int>(json['at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uid': serializer.toJson<String>(uid),
      'name': serializer.toJson<String?>(name),
      'at': serializer.toJson<int>(at),
    };
  }

  BlockedRow copyWith({
    String? uid,
    Value<String?> name = const Value.absent(),
    int? at,
  }) => BlockedRow(
    uid: uid ?? this.uid,
    name: name.present ? name.value : this.name,
    at: at ?? this.at,
  );
  BlockedRow copyWithCompanion(BlockedCompanion data) {
    return BlockedRow(
      uid: data.uid.present ? data.uid.value : this.uid,
      name: data.name.present ? data.name.value : this.name,
      at: data.at.present ? data.at.value : this.at,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BlockedRow(')
          ..write('uid: $uid, ')
          ..write('name: $name, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(uid, name, at);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BlockedRow &&
          other.uid == this.uid &&
          other.name == this.name &&
          other.at == this.at);
}

class BlockedCompanion extends UpdateCompanion<BlockedRow> {
  final Value<String> uid;
  final Value<String?> name;
  final Value<int> at;
  final Value<int> rowid;
  const BlockedCompanion({
    this.uid = const Value.absent(),
    this.name = const Value.absent(),
    this.at = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BlockedCompanion.insert({
    required String uid,
    this.name = const Value.absent(),
    required int at,
    this.rowid = const Value.absent(),
  }) : uid = Value(uid),
       at = Value(at);
  static Insertable<BlockedRow> custom({
    Expression<String>? uid,
    Expression<String>? name,
    Expression<int>? at,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uid != null) 'uid': uid,
      if (name != null) 'name': name,
      if (at != null) 'at': at,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BlockedCompanion copyWith({
    Value<String>? uid,
    Value<String?>? name,
    Value<int>? at,
    Value<int>? rowid,
  }) {
    return BlockedCompanion(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      at: at ?? this.at,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (at.present) {
      map['at'] = Variable<int>(at.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BlockedCompanion(')
          ..write('uid: $uid, ')
          ..write('name: $name, ')
          ..write('at: $at, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Outbox extends Table with TableInfo<Outbox, OutboxRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Outbox(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'PRIMARY KEY AUTOINCREMENT',
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _nextTryAtMeta = const VerificationMeta(
    'nextTryAt',
  );
  late final GeneratedColumn<int> nextTryAt = GeneratedColumn<int>(
    'next_try_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    seq,
    path,
    payload,
    attempts,
    nextTryAt,
    lastError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('next_try_at')) {
      context.handle(
        _nextTryAtMeta,
        nextTryAt.isAcceptableOrUnknown(data['next_try_at']!, _nextTryAtMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  OutboxRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxRow(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      nextTryAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}next_try_at'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
    );
  }

  @override
  Outbox createAlias(String alias) {
    return Outbox(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class OutboxRow extends DataClass implements Insertable<OutboxRow> {
  final int seq;
  final String path;
  final String payload;
  final int attempts;
  final int nextTryAt;
  final String? lastError;
  const OutboxRow({
    required this.seq,
    required this.path,
    required this.payload,
    required this.attempts,
    required this.nextTryAt,
    this.lastError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['path'] = Variable<String>(path);
    map['payload'] = Variable<String>(payload);
    map['attempts'] = Variable<int>(attempts);
    map['next_try_at'] = Variable<int>(nextTryAt);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(
      seq: Value(seq),
      path: Value(path),
      payload: Value(payload),
      attempts: Value(attempts),
      nextTryAt: Value(nextTryAt),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
    );
  }

  factory OutboxRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxRow(
      seq: serializer.fromJson<int>(json['seq']),
      path: serializer.fromJson<String>(json['path']),
      payload: serializer.fromJson<String>(json['payload']),
      attempts: serializer.fromJson<int>(json['attempts']),
      nextTryAt: serializer.fromJson<int>(json['next_try_at']),
      lastError: serializer.fromJson<String?>(json['last_error']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'path': serializer.toJson<String>(path),
      'payload': serializer.toJson<String>(payload),
      'attempts': serializer.toJson<int>(attempts),
      'next_try_at': serializer.toJson<int>(nextTryAt),
      'last_error': serializer.toJson<String?>(lastError),
    };
  }

  OutboxRow copyWith({
    int? seq,
    String? path,
    String? payload,
    int? attempts,
    int? nextTryAt,
    Value<String?> lastError = const Value.absent(),
  }) => OutboxRow(
    seq: seq ?? this.seq,
    path: path ?? this.path,
    payload: payload ?? this.payload,
    attempts: attempts ?? this.attempts,
    nextTryAt: nextTryAt ?? this.nextTryAt,
    lastError: lastError.present ? lastError.value : this.lastError,
  );
  OutboxRow copyWithCompanion(OutboxCompanion data) {
    return OutboxRow(
      seq: data.seq.present ? data.seq.value : this.seq,
      path: data.path.present ? data.path.value : this.path,
      payload: data.payload.present ? data.payload.value : this.payload,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      nextTryAt: data.nextTryAt.present ? data.nextTryAt.value : this.nextTryAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxRow(')
          ..write('seq: $seq, ')
          ..write('path: $path, ')
          ..write('payload: $payload, ')
          ..write('attempts: $attempts, ')
          ..write('nextTryAt: $nextTryAt, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(seq, path, payload, attempts, nextTryAt, lastError);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxRow &&
          other.seq == this.seq &&
          other.path == this.path &&
          other.payload == this.payload &&
          other.attempts == this.attempts &&
          other.nextTryAt == this.nextTryAt &&
          other.lastError == this.lastError);
}

class OutboxCompanion extends UpdateCompanion<OutboxRow> {
  final Value<int> seq;
  final Value<String> path;
  final Value<String> payload;
  final Value<int> attempts;
  final Value<int> nextTryAt;
  final Value<String?> lastError;
  const OutboxCompanion({
    this.seq = const Value.absent(),
    this.path = const Value.absent(),
    this.payload = const Value.absent(),
    this.attempts = const Value.absent(),
    this.nextTryAt = const Value.absent(),
    this.lastError = const Value.absent(),
  });
  OutboxCompanion.insert({
    this.seq = const Value.absent(),
    required String path,
    required String payload,
    this.attempts = const Value.absent(),
    this.nextTryAt = const Value.absent(),
    this.lastError = const Value.absent(),
  }) : path = Value(path),
       payload = Value(payload);
  static Insertable<OutboxRow> custom({
    Expression<int>? seq,
    Expression<String>? path,
    Expression<String>? payload,
    Expression<int>? attempts,
    Expression<int>? nextTryAt,
    Expression<String>? lastError,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (path != null) 'path': path,
      if (payload != null) 'payload': payload,
      if (attempts != null) 'attempts': attempts,
      if (nextTryAt != null) 'next_try_at': nextTryAt,
      if (lastError != null) 'last_error': lastError,
    });
  }

  OutboxCompanion copyWith({
    Value<int>? seq,
    Value<String>? path,
    Value<String>? payload,
    Value<int>? attempts,
    Value<int>? nextTryAt,
    Value<String?>? lastError,
  }) {
    return OutboxCompanion(
      seq: seq ?? this.seq,
      path: path ?? this.path,
      payload: payload ?? this.payload,
      attempts: attempts ?? this.attempts,
      nextTryAt: nextTryAt ?? this.nextTryAt,
      lastError: lastError ?? this.lastError,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (nextTryAt.present) {
      map['next_try_at'] = Variable<int>(nextTryAt.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('seq: $seq, ')
          ..write('path: $path, ')
          ..write('payload: $payload, ')
          ..write('attempts: $attempts, ')
          ..write('nextTryAt: $nextTryAt, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }
}

class Kv extends Table with TableInfo<Kv, KvRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Kv(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kv';
  @override
  VerificationContext validateIntegrity(
    Insertable<KvRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  KvRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KvRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  Kv createAlias(String alias) {
    return Kv(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class KvRow extends DataClass implements Insertable<KvRow> {
  final String key;
  final String value;
  const KvRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  KvCompanion toCompanion(bool nullToAbsent) {
    return KvCompanion(key: Value(key), value: Value(value));
  }

  factory KvRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KvRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  KvRow copyWith({String? key, String? value}) =>
      KvRow(key: key ?? this.key, value: value ?? this.value);
  KvRow copyWithCompanion(KvCompanion data) {
    return KvRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KvRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KvRow && other.key == this.key && other.value == this.value);
}

class KvCompanion extends UpdateCompanion<KvRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const KvCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KvCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<KvRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KvCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return KvCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KvCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final Profiles profiles = Profiles(this);
  late final Spaces spaces = Spaces(this);
  late final SpaceMembers spaceMembers = SpaceMembers(this);
  late final Invites invites = Invites(this);
  late final Routines routines = Routines(this);
  late final RoutineVersions routineVersions = RoutineVersions(this);
  late final Events events = Events(this);
  late final Index eventsByRoutine = Index(
    'events_by_routine',
    'CREATE INDEX events_by_routine ON events (routine_id, day)',
  );
  late final Index eventsBySpace = Index(
    'events_by_space',
    'CREATE INDEX events_by_space ON events (space_id, day)',
  );
  late final Pauses pauses = Pauses(this);
  late final Goals goals = Goals(this);
  late final MakeupOpening makeupOpening = MakeupOpening(this);
  late final DayResults dayResults = DayResults(this);
  late final Reminders reminders = Reminders(this);
  late final Alarms alarms = Alarms(this);
  late final DailyUpdates dailyUpdates = DailyUpdates(this);
  late final UpdateReplies updateReplies = UpdateReplies(this);
  late final DayNotes dayNotes = DayNotes(this);
  late final Milestones milestones = Milestones(this);
  late final Inbox inbox = Inbox(this);
  late final Blocked blocked = Blocked(this);
  late final Outbox outbox = Outbox(this);
  late final Kv kv = Kv(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    profiles,
    spaces,
    spaceMembers,
    invites,
    routines,
    routineVersions,
    events,
    eventsByRoutine,
    eventsBySpace,
    pauses,
    goals,
    makeupOpening,
    dayResults,
    reminders,
    alarms,
    dailyUpdates,
    updateReplies,
    dayNotes,
    milestones,
    inbox,
    blocked,
    outbox,
    kv,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'spaces',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('space_members', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'spaces',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('invites', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'spaces',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('routines', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'routines',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('routine_versions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'spaces',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('events', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'routines',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('events', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'spaces',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pauses', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'routines',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pauses', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'routines',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('goals', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'routines',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('day_results', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'routines',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reminders', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'spaces',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('daily_updates', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'daily_updates',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('update_replies', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $ProfilesCreateCompanionBuilder = ProfilesCompanion Function({
  required String id,
  required String kind,
  required String displayName,
  Value<String?> avatar,
  required String timeZone,
  Value<String?> remoteUid,
  required int createdAt,
  Value<int> rowid,
});
typedef $ProfilesUpdateCompanionBuilder = ProfilesCompanion Function({
  Value<String> id,
  Value<String> kind,
  Value<String> displayName,
  Value<String?> avatar,
  Value<String> timeZone,
  Value<String?> remoteUid,
  Value<int> createdAt,
  Value<int> rowid,
});

final class $ProfilesReferences
    extends BaseReferences<_$AppDatabase, Profiles, ProfileRow> {
  $ProfilesReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<Spaces, List<SpaceRow>> _spacesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.spaces,
    aliasName: 'profiles__id__spaces__doer_profile_id',
  );

  $SpacesProcessedTableManager get spacesRefs {
    final manager = $SpacesTableManager(
      $_db,
      $_db.spaces,
    ).filter((f) => f.doerProfileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_spacesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $ProfilesFilterComposer extends Composer<_$AppDatabase, Profiles> {
  $ProfilesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatar => $composableBuilder(
    column: $table.avatar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteUid => $composableBuilder(
    column: $table.remoteUid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> spacesRefs(
    Expression<bool> Function($SpacesFilterComposer f) f,
  ) {
    final $SpacesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.spaces,
      getReferencedColumn: (t) => t.doerProfileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SpacesFilterComposer(
            $db: $db,
            $table: $db.spaces,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $ProfilesOrderingComposer extends Composer<_$AppDatabase, Profiles> {
  $ProfilesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatar => $composableBuilder(
    column: $table.avatar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteUid => $composableBuilder(
    column: $table.remoteUid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $ProfilesAnnotationComposer extends Composer<_$AppDatabase, Profiles> {
  $ProfilesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatar =>
      $composableBuilder(column: $table.avatar, builder: (column) => column);

  GeneratedColumn<String> get timeZone =>
      $composableBuilder(column: $table.timeZone, builder: (column) => column);

  GeneratedColumn<String> get remoteUid =>
      $composableBuilder(column: $table.remoteUid, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> spacesRefs<T extends Object>(
    Expression<T> Function($SpacesAnnotationComposer a) f,
  ) {
    final $SpacesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.spaces,
      getReferencedColumn: (t) => t.doerProfileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SpacesAnnotationComposer(
            $db: $db,
            $table: $db.spaces,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $ProfilesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Profiles,
          ProfileRow,
          $ProfilesFilterComposer,
          $ProfilesOrderingComposer,
          $ProfilesAnnotationComposer,
          $ProfilesCreateCompanionBuilder,
          $ProfilesUpdateCompanionBuilder,
          (ProfileRow, $ProfilesReferences),
          ProfileRow,
          PrefetchHooks Function({bool spacesRefs})
        > {
  $ProfilesTableManager(_$AppDatabase db, Profiles table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ProfilesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ProfilesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ProfilesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String?> avatar = const Value.absent(),
                Value<String> timeZone = const Value.absent(),
                Value<String?> remoteUid = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProfilesCompanion(
                id: id,
                kind: kind,
                displayName: displayName,
                avatar: avatar,
                timeZone: timeZone,
                remoteUid: remoteUid,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kind,
                required String displayName,
                Value<String?> avatar = const Value.absent(),
                required String timeZone,
                Value<String?> remoteUid = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ProfilesCompanion.insert(
                id: id,
                kind: kind,
                displayName: displayName,
                avatar: avatar,
                timeZone: timeZone,
                remoteUid: remoteUid,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Profiles, ProfileRow>(table),
                  $ProfilesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({spacesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (spacesRefs) db.spaces],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (spacesRefs)
                    await $_getPrefetchedDataByColumns<
                      ProfileRow,
                      Profiles,
                      SpaceRow,
                      Spaces
                    >(
                      currentTable: table,
                      referencedTable: $ProfilesReferences._spacesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $ProfilesReferences(db, table, p0).spacesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'doer_profile_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $ProfilesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Profiles,
      ProfileRow,
      $ProfilesFilterComposer,
      $ProfilesOrderingComposer,
      $ProfilesAnnotationComposer,
      $ProfilesCreateCompanionBuilder,
      $ProfilesUpdateCompanionBuilder,
      (ProfileRow, $ProfilesReferences),
      ProfileRow,
      PrefetchHooks Function({bool spacesRefs})
    >;
typedef $SpacesCreateCompanionBuilder = SpacesCompanion Function({
  required String id,
  required String type,
  Value<String?> doerProfileId,
  Value<String?> ownerUid,
  required String myRole,
  required String title,
  Value<String?> pairId,
  Value<int> parentConfirms,
  Value<int?> syncedAt,
  Value<int?> endedAt,
  Value<int> paused,
  Value<int> tellUpdates,
  Value<int?> summaryAt,
  Value<int> rowid,
});
typedef $SpacesUpdateCompanionBuilder = SpacesCompanion Function({
  Value<String> id,
  Value<String> type,
  Value<String?> doerProfileId,
  Value<String?> ownerUid,
  Value<String> myRole,
  Value<String> title,
  Value<String?> pairId,
  Value<int> parentConfirms,
  Value<int?> syncedAt,
  Value<int?> endedAt,
  Value<int> paused,
  Value<int> tellUpdates,
  Value<int?> summaryAt,
  Value<int> rowid,
});

final class $SpacesReferences
    extends BaseReferences<_$AppDatabase, Spaces, SpaceRow> {
  $SpacesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Profiles _doerProfileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('spaces__doer_profile_id__profiles__id');

  $ProfilesProcessedTableManager? get doerProfileId {
    final $_column = $_itemColumn<String>('doer_profile_id');
    if ($_column == null) return null;
    final manager = $ProfilesTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_doerProfileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<SpaceMembers, List<SpaceMemberRow>>
  _spaceMembersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.spaceMembers,
    aliasName: 'spaces__id__space_members__space_id',
  );

  $SpaceMembersProcessedTableManager get spaceMembersRefs {
    final manager = $SpaceMembersTableManager(
      $_db,
      $_db.spaceMembers,
    ).filter((f) => f.spaceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_spaceMembersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Invites, List<InviteRow>> _invitesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.invites,
    aliasName: 'spaces__id__invites__space_id',
  );

  $InvitesProcessedTableManager get invitesRefs {
    final manager = $InvitesTableManager(
      $_db,
      $_db.invites,
    ).filter((f) => f.spaceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_invitesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Routines, List<RoutineRow>> _routinesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.routines,
    aliasName: 'spaces__id__routines__space_id',
  );

  $RoutinesProcessedTableManager get routinesRefs {
    final manager = $RoutinesTableManager(
      $_db,
      $_db.routines,
    ).filter((f) => f.spaceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_routinesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Events, List<EventRow>> _eventsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.events,
    aliasName: 'spaces__id__events__space_id',
  );

  $EventsProcessedTableManager get eventsRefs {
    final manager = $EventsTableManager(
      $_db,
      $_db.events,
    ).filter((f) => f.spaceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_eventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Pauses, List<PauseRow>> _pausesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.pauses,
    aliasName: 'spaces__id__pauses__space_id',
  );

  $PausesProcessedTableManager get pausesRefs {
    final manager = $PausesTableManager(
      $_db,
      $_db.pauses,
    ).filter((f) => f.spaceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_pausesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<DailyUpdates, List<DailyUpdateRow>>
  _dailyUpdatesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.dailyUpdates,
    aliasName: 'spaces__id__daily_updates__space_id',
  );

  $DailyUpdatesProcessedTableManager get dailyUpdatesRefs {
    final manager = $DailyUpdatesTableManager(
      $_db,
      $_db.dailyUpdates,
    ).filter((f) => f.spaceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_dailyUpdatesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $SpacesFilterComposer extends Composer<_$AppDatabase, Spaces> {
  $SpacesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerUid => $composableBuilder(
    column: $table.ownerUid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get myRole => $composableBuilder(
    column: $table.myRole,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pairId => $composableBuilder(
    column: $table.pairId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get parentConfirms => $composableBuilder(
    column: $table.parentConfirms,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get paused => $composableBuilder(
    column: $table.paused,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tellUpdates => $composableBuilder(
    column: $table.tellUpdates,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get summaryAt => $composableBuilder(
    column: $table.summaryAt,
    builder: (column) => ColumnFilters(column),
  );

  $ProfilesFilterComposer get doerProfileId {
    final $ProfilesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.doerProfileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProfilesFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> spaceMembersRefs(
    Expression<bool> Function($SpaceMembersFilterComposer f) f,
  ) {
    final $SpaceMembersFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.spaceMembers,
      getReferencedColumn: (t) => t.spaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SpaceMembersFilterComposer(
            $db: $db,
            $table: $db.spaceMembers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> invitesRefs(
    Expression<bool> Function($InvitesFilterComposer f) f,
  ) {
    final $InvitesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.invites,
      getReferencedColumn: (t) => t.spaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $InvitesFilterComposer(
            $db: $db,
            $table: $db.invites,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> routinesRefs(
    Expression<bool> Function($RoutinesFilterComposer f) f,
  ) {
    final $RoutinesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.spaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RoutinesFilterComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> eventsRefs(
    Expression<bool> Function($EventsFilterComposer f) f,
  ) {
    final $EventsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.spaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EventsFilterComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pausesRefs(
    Expression<bool> Function($PausesFilterComposer f) f,
  ) {
    final $PausesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pauses,
      getReferencedColumn: (t) => t.spaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PausesFilterComposer(
            $db: $db,
            $table: $db.pauses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> dailyUpdatesRefs(
    Expression<bool> Function($DailyUpdatesFilterComposer f) f,
  ) {
    final $DailyUpdatesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dailyUpdates,
      getReferencedColumn: (t) => t.spaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $DailyUpdatesFilterComposer(
            $db: $db,
            $table: $db.dailyUpdates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $SpacesOrderingComposer extends Composer<_$AppDatabase, Spaces> {
  $SpacesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerUid => $composableBuilder(
    column: $table.ownerUid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get myRole => $composableBuilder(
    column: $table.myRole,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pairId => $composableBuilder(
    column: $table.pairId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get parentConfirms => $composableBuilder(
    column: $table.parentConfirms,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get paused => $composableBuilder(
    column: $table.paused,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tellUpdates => $composableBuilder(
    column: $table.tellUpdates,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get summaryAt => $composableBuilder(
    column: $table.summaryAt,
    builder: (column) => ColumnOrderings(column),
  );

  $ProfilesOrderingComposer get doerProfileId {
    final $ProfilesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.doerProfileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProfilesOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $SpacesAnnotationComposer extends Composer<_$AppDatabase, Spaces> {
  $SpacesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get ownerUid =>
      $composableBuilder(column: $table.ownerUid, builder: (column) => column);

  GeneratedColumn<String> get myRole =>
      $composableBuilder(column: $table.myRole, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get pairId =>
      $composableBuilder(column: $table.pairId, builder: (column) => column);

  GeneratedColumn<int> get parentConfirms => $composableBuilder(
    column: $table.parentConfirms,
    builder: (column) => column,
  );

  GeneratedColumn<int> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);

  GeneratedColumn<int> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<int> get paused =>
      $composableBuilder(column: $table.paused, builder: (column) => column);

  GeneratedColumn<int> get tellUpdates => $composableBuilder(
    column: $table.tellUpdates,
    builder: (column) => column,
  );

  GeneratedColumn<int> get summaryAt =>
      $composableBuilder(column: $table.summaryAt, builder: (column) => column);

  $ProfilesAnnotationComposer get doerProfileId {
    final $ProfilesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.doerProfileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProfilesAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> spaceMembersRefs<T extends Object>(
    Expression<T> Function($SpaceMembersAnnotationComposer a) f,
  ) {
    final $SpaceMembersAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.spaceMembers,
      getReferencedColumn: (t) => t.spaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SpaceMembersAnnotationComposer(
            $db: $db,
            $table: $db.spaceMembers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> invitesRefs<T extends Object>(
    Expression<T> Function($InvitesAnnotationComposer a) f,
  ) {
    final $InvitesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.invites,
      getReferencedColumn: (t) => t.spaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $InvitesAnnotationComposer(
            $db: $db,
            $table: $db.invites,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> routinesRefs<T extends Object>(
    Expression<T> Function($RoutinesAnnotationComposer a) f,
  ) {
    final $RoutinesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.spaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RoutinesAnnotationComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> eventsRefs<T extends Object>(
    Expression<T> Function($EventsAnnotationComposer a) f,
  ) {
    final $EventsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.spaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EventsAnnotationComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> pausesRefs<T extends Object>(
    Expression<T> Function($PausesAnnotationComposer a) f,
  ) {
    final $PausesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pauses,
      getReferencedColumn: (t) => t.spaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PausesAnnotationComposer(
            $db: $db,
            $table: $db.pauses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> dailyUpdatesRefs<T extends Object>(
    Expression<T> Function($DailyUpdatesAnnotationComposer a) f,
  ) {
    final $DailyUpdatesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dailyUpdates,
      getReferencedColumn: (t) => t.spaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $DailyUpdatesAnnotationComposer(
            $db: $db,
            $table: $db.dailyUpdates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $SpacesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Spaces,
          SpaceRow,
          $SpacesFilterComposer,
          $SpacesOrderingComposer,
          $SpacesAnnotationComposer,
          $SpacesCreateCompanionBuilder,
          $SpacesUpdateCompanionBuilder,
          (SpaceRow, $SpacesReferences),
          SpaceRow,
          PrefetchHooks Function({
            bool doerProfileId,
            bool spaceMembersRefs,
            bool invitesRefs,
            bool routinesRefs,
            bool eventsRefs,
            bool pausesRefs,
            bool dailyUpdatesRefs,
          })
        > {
  $SpacesTableManager(_$AppDatabase db, Spaces table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SpacesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SpacesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SpacesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String?> doerProfileId = const Value.absent(),
                Value<String?> ownerUid = const Value.absent(),
                Value<String> myRole = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> pairId = const Value.absent(),
                Value<int> parentConfirms = const Value.absent(),
                Value<int?> syncedAt = const Value.absent(),
                Value<int?> endedAt = const Value.absent(),
                Value<int> paused = const Value.absent(),
                Value<int> tellUpdates = const Value.absent(),
                Value<int?> summaryAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SpacesCompanion(
                id: id,
                type: type,
                doerProfileId: doerProfileId,
                ownerUid: ownerUid,
                myRole: myRole,
                title: title,
                pairId: pairId,
                parentConfirms: parentConfirms,
                syncedAt: syncedAt,
                endedAt: endedAt,
                paused: paused,
                tellUpdates: tellUpdates,
                summaryAt: summaryAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String type,
                Value<String?> doerProfileId = const Value.absent(),
                Value<String?> ownerUid = const Value.absent(),
                required String myRole,
                required String title,
                Value<String?> pairId = const Value.absent(),
                Value<int> parentConfirms = const Value.absent(),
                Value<int?> syncedAt = const Value.absent(),
                Value<int?> endedAt = const Value.absent(),
                Value<int> paused = const Value.absent(),
                Value<int> tellUpdates = const Value.absent(),
                Value<int?> summaryAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SpacesCompanion.insert(
                id: id,
                type: type,
                doerProfileId: doerProfileId,
                ownerUid: ownerUid,
                myRole: myRole,
                title: title,
                pairId: pairId,
                parentConfirms: parentConfirms,
                syncedAt: syncedAt,
                endedAt: endedAt,
                paused: paused,
                tellUpdates: tellUpdates,
                summaryAt: summaryAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Spaces, SpaceRow>(table),
                  $SpacesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                doerProfileId = false,
                spaceMembersRefs = false,
                invitesRefs = false,
                routinesRefs = false,
                eventsRefs = false,
                pausesRefs = false,
                dailyUpdatesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (spaceMembersRefs) db.spaceMembers,
                    if (invitesRefs) db.invites,
                    if (routinesRefs) db.routines,
                    if (eventsRefs) db.events,
                    if (pausesRefs) db.pauses,
                    if (dailyUpdatesRefs) db.dailyUpdates,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (doerProfileId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.doerProfileId,
                            referencedTable: $SpacesReferences
                                ._doerProfileIdTable(db),
                            referencedColumn: $SpacesReferences
                                ._doerProfileIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (spaceMembersRefs)
                        await $_getPrefetchedDataByColumns<
                          SpaceRow,
                          Spaces,
                          SpaceMemberRow,
                          SpaceMembers
                        >(
                          currentTable: table,
                          referencedTable: $SpacesReferences
                              ._spaceMembersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $SpacesReferences(db, table, p0).spaceMembersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'space_id',
                          typedResults: items,
                        ),
                      if (invitesRefs)
                        await $_getPrefetchedDataByColumns<
                          SpaceRow,
                          Spaces,
                          InviteRow,
                          Invites
                        >(
                          currentTable: table,
                          referencedTable: $SpacesReferences._invitesRefsTable(
                            db,
                          ),
                          managerFromTypedResult: (p0) =>
                              $SpacesReferences(db, table, p0).invitesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'space_id',
                          typedResults: items,
                        ),
                      if (routinesRefs)
                        await $_getPrefetchedDataByColumns<
                          SpaceRow,
                          Spaces,
                          RoutineRow,
                          Routines
                        >(
                          currentTable: table,
                          referencedTable: $SpacesReferences._routinesRefsTable(
                            db,
                          ),
                          managerFromTypedResult: (p0) =>
                              $SpacesReferences(db, table, p0).routinesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'space_id',
                          typedResults: items,
                        ),
                      if (eventsRefs)
                        await $_getPrefetchedDataByColumns<
                          SpaceRow,
                          Spaces,
                          EventRow,
                          Events
                        >(
                          currentTable: table,
                          referencedTable: $SpacesReferences._eventsRefsTable(
                            db,
                          ),
                          managerFromTypedResult: (p0) =>
                              $SpacesReferences(db, table, p0).eventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'space_id',
                          typedResults: items,
                        ),
                      if (pausesRefs)
                        await $_getPrefetchedDataByColumns<
                          SpaceRow,
                          Spaces,
                          PauseRow,
                          Pauses
                        >(
                          currentTable: table,
                          referencedTable: $SpacesReferences._pausesRefsTable(
                            db,
                          ),
                          managerFromTypedResult: (p0) =>
                              $SpacesReferences(db, table, p0).pausesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'space_id',
                          typedResults: items,
                        ),
                      if (dailyUpdatesRefs)
                        await $_getPrefetchedDataByColumns<
                          SpaceRow,
                          Spaces,
                          DailyUpdateRow,
                          DailyUpdates
                        >(
                          currentTable: table,
                          referencedTable: $SpacesReferences
                              ._dailyUpdatesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $SpacesReferences(db, table, p0).dailyUpdatesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'space_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $SpacesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Spaces,
      SpaceRow,
      $SpacesFilterComposer,
      $SpacesOrderingComposer,
      $SpacesAnnotationComposer,
      $SpacesCreateCompanionBuilder,
      $SpacesUpdateCompanionBuilder,
      (SpaceRow, $SpacesReferences),
      SpaceRow,
      PrefetchHooks Function({
        bool doerProfileId,
        bool spaceMembersRefs,
        bool invitesRefs,
        bool routinesRefs,
        bool eventsRefs,
        bool pausesRefs,
        bool dailyUpdatesRefs,
      })
    >;
typedef $SpaceMembersCreateCompanionBuilder = SpaceMembersCompanion Function({
  required String spaceId,
  required String uid,
  required String role,
  required String name,
  Value<String?> cheer,
  Value<int?> since,
  Value<int> rowid,
});
typedef $SpaceMembersUpdateCompanionBuilder = SpaceMembersCompanion Function({
  Value<String> spaceId,
  Value<String> uid,
  Value<String> role,
  Value<String> name,
  Value<String?> cheer,
  Value<int?> since,
  Value<int> rowid,
});

final class $SpaceMembersReferences
    extends BaseReferences<_$AppDatabase, SpaceMembers, SpaceMemberRow> {
  $SpaceMembersReferences(super.$_db, super.$_table, super.$_typedResult);

  static Spaces _spaceIdTable(_$AppDatabase db) =>
      db.spaces.createAlias('space_members__space_id__spaces__id');

  $SpacesProcessedTableManager get spaceId {
    final $_column = $_itemColumn<String>('space_id')!;

    final manager = $SpacesTableManager(
      $_db,
      $_db.spaces,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_spaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $SpaceMembersFilterComposer
    extends Composer<_$AppDatabase, SpaceMembers> {
  $SpaceMembersFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cheer => $composableBuilder(
    column: $table.cheer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get since => $composableBuilder(
    column: $table.since,
    builder: (column) => ColumnFilters(column),
  );

  $SpacesFilterComposer get spaceId {
    final $SpacesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.spaceId,
      referencedTable: $db.spaces,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SpacesFilterComposer(
            $db: $db,
            $table: $db.spaces,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $SpaceMembersOrderingComposer
    extends Composer<_$AppDatabase, SpaceMembers> {
  $SpaceMembersOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cheer => $composableBuilder(
    column: $table.cheer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get since => $composableBuilder(
    column: $table.since,
    builder: (column) => ColumnOrderings(column),
  );

  $SpacesOrderingComposer get spaceId {
    final $SpacesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.spaceId,
      referencedTable: $db.spaces,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SpacesOrderingComposer(
            $db: $db,
            $table: $db.spaces,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $SpaceMembersAnnotationComposer
    extends Composer<_$AppDatabase, SpaceMembers> {
  $SpaceMembersAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get cheer =>
      $composableBuilder(column: $table.cheer, builder: (column) => column);

  GeneratedColumn<int> get since =>
      $composableBuilder(column: $table.since, builder: (column) => column);

  $SpacesAnnotationComposer get spaceId {
    final $SpacesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.spaceId,
      referencedTable: $db.spaces,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SpacesAnnotationComposer(
            $db: $db,
            $table: $db.spaces,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $SpaceMembersTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          SpaceMembers,
          SpaceMemberRow,
          $SpaceMembersFilterComposer,
          $SpaceMembersOrderingComposer,
          $SpaceMembersAnnotationComposer,
          $SpaceMembersCreateCompanionBuilder,
          $SpaceMembersUpdateCompanionBuilder,
          (SpaceMemberRow, $SpaceMembersReferences),
          SpaceMemberRow,
          PrefetchHooks Function({bool spaceId})
        > {
  $SpaceMembersTableManager(_$AppDatabase db, SpaceMembers table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SpaceMembersFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SpaceMembersOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SpaceMembersAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> spaceId = const Value.absent(),
                Value<String> uid = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> cheer = const Value.absent(),
                Value<int?> since = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SpaceMembersCompanion(
                spaceId: spaceId,
                uid: uid,
                role: role,
                name: name,
                cheer: cheer,
                since: since,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String spaceId,
                required String uid,
                required String role,
                required String name,
                Value<String?> cheer = const Value.absent(),
                Value<int?> since = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SpaceMembersCompanion.insert(
                spaceId: spaceId,
                uid: uid,
                role: role,
                name: name,
                cheer: cheer,
                since: since,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<SpaceMembers, SpaceMemberRow>(table),
                  $SpaceMembersReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({spaceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (spaceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.spaceId,
                        referencedTable: $SpaceMembersReferences._spaceIdTable(
                          db,
                        ),
                        referencedColumn: $SpaceMembersReferences
                            ._spaceIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $SpaceMembersProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      SpaceMembers,
      SpaceMemberRow,
      $SpaceMembersFilterComposer,
      $SpaceMembersOrderingComposer,
      $SpaceMembersAnnotationComposer,
      $SpaceMembersCreateCompanionBuilder,
      $SpaceMembersUpdateCompanionBuilder,
      (SpaceMemberRow, $SpaceMembersReferences),
      SpaceMemberRow,
      PrefetchHooks Function({bool spaceId})
    >;
typedef $InvitesCreateCompanionBuilder = InvitesCompanion Function({
  required String code,
  required String spaceId,
  required String role,
  Value<String?> note,
  Value<String?> pairCode,
  required int expiresAt,
  Value<int> rowid,
});
typedef $InvitesUpdateCompanionBuilder = InvitesCompanion Function({
  Value<String> code,
  Value<String> spaceId,
  Value<String> role,
  Value<String?> note,
  Value<String?> pairCode,
  Value<int> expiresAt,
  Value<int> rowid,
});

final class $InvitesReferences
    extends BaseReferences<_$AppDatabase, Invites, InviteRow> {
  $InvitesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Spaces _spaceIdTable(_$AppDatabase db) =>
      db.spaces.createAlias('invites__space_id__spaces__id');

  $SpacesProcessedTableManager get spaceId {
    final $_column = $_itemColumn<String>('space_id')!;

    final manager = $SpacesTableManager(
      $_db,
      $_db.spaces,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_spaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $InvitesFilterComposer extends Composer<_$AppDatabase, Invites> {
  $InvitesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pairCode => $composableBuilder(
    column: $table.pairCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );

  $SpacesFilterComposer get spaceId {
    final $SpacesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.spaceId,
      referencedTable: $db.spaces,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SpacesFilterComposer(
            $db: $db,
            $table: $db.spaces,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $InvitesOrderingComposer extends Composer<_$AppDatabase, Invites> {
  $InvitesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pairCode => $composableBuilder(
    column: $table.pairCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  $SpacesOrderingComposer get spaceId {
    final $SpacesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.spaceId,
      referencedTable: $db.spaces,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SpacesOrderingComposer(
            $db: $db,
            $table: $db.spaces,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $InvitesAnnotationComposer extends Composer<_$AppDatabase, Invites> {
  $InvitesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get pairCode =>
      $composableBuilder(column: $table.pairCode, builder: (column) => column);

  GeneratedColumn<int> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  $SpacesAnnotationComposer get spaceId {
    final $SpacesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.spaceId,
      referencedTable: $db.spaces,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SpacesAnnotationComposer(
            $db: $db,
            $table: $db.spaces,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $InvitesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Invites,
          InviteRow,
          $InvitesFilterComposer,
          $InvitesOrderingComposer,
          $InvitesAnnotationComposer,
          $InvitesCreateCompanionBuilder,
          $InvitesUpdateCompanionBuilder,
          (InviteRow, $InvitesReferences),
          InviteRow,
          PrefetchHooks Function({bool spaceId})
        > {
  $InvitesTableManager(_$AppDatabase db, Invites table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $InvitesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $InvitesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $InvitesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> code = const Value.absent(),
                Value<String> spaceId = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> pairCode = const Value.absent(),
                Value<int> expiresAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InvitesCompanion(
                code: code,
                spaceId: spaceId,
                role: role,
                note: note,
                pairCode: pairCode,
                expiresAt: expiresAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String code,
                required String spaceId,
                required String role,
                Value<String?> note = const Value.absent(),
                Value<String?> pairCode = const Value.absent(),
                required int expiresAt,
                Value<int> rowid = const Value.absent(),
              }) => InvitesCompanion.insert(
                code: code,
                spaceId: spaceId,
                role: role,
                note: note,
                pairCode: pairCode,
                expiresAt: expiresAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Invites, InviteRow>(table),
                  $InvitesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({spaceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (spaceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.spaceId,
                        referencedTable: $InvitesReferences._spaceIdTable(db),
                        referencedColumn: $InvitesReferences
                            ._spaceIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $InvitesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Invites,
      InviteRow,
      $InvitesFilterComposer,
      $InvitesOrderingComposer,
      $InvitesAnnotationComposer,
      $InvitesCreateCompanionBuilder,
      $InvitesUpdateCompanionBuilder,
      (InviteRow, $InvitesReferences),
      InviteRow,
      PrefetchHooks Function({bool spaceId})
    >;
typedef $RoutinesCreateCompanionBuilder = RoutinesCompanion Function({
  required String id,
  required String spaceId,
  required String title,
  required String icon,
  Value<String?> pack,
  Value<String?> prayer,
  required String kind,
  Value<String?> unit,
  required String status,
  Value<int> sortOrder,
  Value<String?> createdBy,
  required int createdAt,
  required int updatedAt,
  Value<String> colour,
  Value<String?> timeZone,
  Value<String?> changedBy,
  Value<String?> why,
  Value<String?> sharedFrom,
  Value<int> rowid,
});
typedef $RoutinesUpdateCompanionBuilder = RoutinesCompanion Function({
  Value<String> id,
  Value<String> spaceId,
  Value<String> title,
  Value<String> icon,
  Value<String?> pack,
  Value<String?> prayer,
  Value<String> kind,
  Value<String?> unit,
  Value<String> status,
  Value<int> sortOrder,
  Value<String?> createdBy,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<String> colour,
  Value<String?> timeZone,
  Value<String?> changedBy,
  Value<String?> why,
  Value<String?> sharedFrom,
  Value<int> rowid,
});

final class $RoutinesReferences
    extends BaseReferences<_$AppDatabase, Routines, RoutineRow> {
  $RoutinesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Spaces _spaceIdTable(_$AppDatabase db) =>
      db.spaces.createAlias('routines__space_id__spaces__id');

  $SpacesProcessedTableManager get spaceId {
    final $_column = $_itemColumn<String>('space_id')!;

    final manager = $SpacesTableManager(
      $_db,
      $_db.spaces,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_spaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<RoutineVersions, List<RoutineVersionRow>>
  _routineVersionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.routineVersions,
    aliasName: 'routines__id__routine_versions__routine_id',
  );

  $RoutineVersionsProcessedTableManager get routineVersionsRefs {
    final manager = $RoutineVersionsTableManager(
      $_db,
      $_db.routineVersions,
    ).filter((f) => f.routineId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _routineVersionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Events, List<EventRow>> _eventsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.events,
    aliasName: 'routines__id__events__routine_id',
  );

  $EventsProcessedTableManager get eventsRefs {
    final manager = $EventsTableManager(
      $_db,
      $_db.events,
    ).filter((f) => f.routineId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_eventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Pauses, List<PauseRow>> _pausesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.pauses,
    aliasName: 'routines__id__pauses__routine_id',
  );

  $PausesProcessedTableManager get pausesRefs {
    final manager = $PausesTableManager(
      $_db,
      $_db.pauses,
    ).filter((f) => f.routineId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_pausesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Goals, List<GoalRow>> _goalsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.goals,
    aliasName: 'routines__id__goals__routine_id',
  );

  $GoalsProcessedTableManager get goalsRefs {
    final manager = $GoalsTableManager(
      $_db,
      $_db.goals,
    ).filter((f) => f.routineId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_goalsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<DayResults, List<DayResultRow>>
  _dayResultsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.dayResults,
    aliasName: 'routines__id__day_results__routine_id',
  );

  $DayResultsProcessedTableManager get dayResultsRefs {
    final manager = $DayResultsTableManager(
      $_db,
      $_db.dayResults,
    ).filter((f) => f.routineId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_dayResultsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Reminders, List<ReminderRow>> _remindersRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.reminders,
    aliasName: 'routines__id__reminders__routine_id',
  );

  $RemindersProcessedTableManager get remindersRefs {
    final manager = $RemindersTableManager(
      $_db,
      $_db.reminders,
    ).filter((f) => f.routineId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_remindersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $RoutinesFilterComposer extends Composer<_$AppDatabase, Routines> {
  $RoutinesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pack => $composableBuilder(
    column: $table.pack,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get prayer => $composableBuilder(
    column: $table.prayer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get changedBy => $composableBuilder(
    column: $table.changedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get why => $composableBuilder(
    column: $table.why,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sharedFrom => $composableBuilder(
    column: $table.sharedFrom,
    builder: (column) => ColumnFilters(column),
  );

  $SpacesFilterComposer get spaceId {
    final $SpacesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.spaceId,
      referencedTable: $db.spaces,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SpacesFilterComposer(
            $db: $db,
            $table: $db.spaces,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> routineVersionsRefs(
    Expression<bool> Function($RoutineVersionsFilterComposer f) f,
  ) {
    final $RoutineVersionsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.routineVersions,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RoutineVersionsFilterComposer(
            $db: $db,
            $table: $db.routineVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> eventsRefs(
    Expression<bool> Function($EventsFilterComposer f) f,
  ) {
    final $EventsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EventsFilterComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pausesRefs(
    Expression<bool> Function($PausesFilterComposer f) f,
  ) {
    final $PausesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pauses,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PausesFilterComposer(
            $db: $db,
            $table: $db.pauses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> goalsRefs(
    Expression<bool> Function($GoalsFilterComposer f) f,
  ) {
    final $GoalsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $GoalsFilterComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> dayResultsRefs(
    Expression<bool> Function($DayResultsFilterComposer f) f,
  ) {
    final $DayResultsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dayResults,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $DayResultsFilterComposer(
            $db: $db,
            $table: $db.dayResults,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> remindersRefs(
    Expression<bool> Function($RemindersFilterComposer f) f,
  ) {
    final $RemindersFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RemindersFilterComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $RoutinesOrderingComposer extends Composer<_$AppDatabase, Routines> {
  $RoutinesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pack => $composableBuilder(
    column: $table.pack,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prayer => $composableBuilder(
    column: $table.prayer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get changedBy => $composableBuilder(
    column: $table.changedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get why => $composableBuilder(
    column: $table.why,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sharedFrom => $composableBuilder(
    column: $table.sharedFrom,
    builder: (column) => ColumnOrderings(column),
  );

  $SpacesOrderingComposer get spaceId {
    final $SpacesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.spaceId,
      referencedTable: $db.spaces,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SpacesOrderingComposer(
            $db: $db,
            $table: $db.spaces,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $RoutinesAnnotationComposer extends Composer<_$AppDatabase, Routines> {
  $RoutinesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<String> get pack =>
      $composableBuilder(column: $table.pack, builder: (column) => column);

  GeneratedColumn<String> get prayer =>
      $composableBuilder(column: $table.prayer, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get colour =>
      $composableBuilder(column: $table.colour, builder: (column) => column);

  GeneratedColumn<String> get timeZone =>
      $composableBuilder(column: $table.timeZone, builder: (column) => column);

  GeneratedColumn<String> get changedBy =>
      $composableBuilder(column: $table.changedBy, builder: (column) => column);

  GeneratedColumn<String> get why =>
      $composableBuilder(column: $table.why, builder: (column) => column);

  GeneratedColumn<String> get sharedFrom => $composableBuilder(
    column: $table.sharedFrom,
    builder: (column) => column,
  );

  $SpacesAnnotationComposer get spaceId {
    final $SpacesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.spaceId,
      referencedTable: $db.spaces,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SpacesAnnotationComposer(
            $db: $db,
            $table: $db.spaces,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> routineVersionsRefs<T extends Object>(
    Expression<T> Function($RoutineVersionsAnnotationComposer a) f,
  ) {
    final $RoutineVersionsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.routineVersions,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RoutineVersionsAnnotationComposer(
            $db: $db,
            $table: $db.routineVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> eventsRefs<T extends Object>(
    Expression<T> Function($EventsAnnotationComposer a) f,
  ) {
    final $EventsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EventsAnnotationComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> pausesRefs<T extends Object>(
    Expression<T> Function($PausesAnnotationComposer a) f,
  ) {
    final $PausesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pauses,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PausesAnnotationComposer(
            $db: $db,
            $table: $db.pauses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> goalsRefs<T extends Object>(
    Expression<T> Function($GoalsAnnotationComposer a) f,
  ) {
    final $GoalsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $GoalsAnnotationComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> dayResultsRefs<T extends Object>(
    Expression<T> Function($DayResultsAnnotationComposer a) f,
  ) {
    final $DayResultsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dayResults,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $DayResultsAnnotationComposer(
            $db: $db,
            $table: $db.dayResults,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> remindersRefs<T extends Object>(
    Expression<T> Function($RemindersAnnotationComposer a) f,
  ) {
    final $RemindersAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RemindersAnnotationComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $RoutinesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Routines,
          RoutineRow,
          $RoutinesFilterComposer,
          $RoutinesOrderingComposer,
          $RoutinesAnnotationComposer,
          $RoutinesCreateCompanionBuilder,
          $RoutinesUpdateCompanionBuilder,
          (RoutineRow, $RoutinesReferences),
          RoutineRow,
          PrefetchHooks Function({
            bool spaceId,
            bool routineVersionsRefs,
            bool eventsRefs,
            bool pausesRefs,
            bool goalsRefs,
            bool dayResultsRefs,
            bool remindersRefs,
          })
        > {
  $RoutinesTableManager(_$AppDatabase db, Routines table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $RoutinesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $RoutinesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $RoutinesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> spaceId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<String?> pack = const Value.absent(),
                Value<String?> prayer = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> colour = const Value.absent(),
                Value<String?> timeZone = const Value.absent(),
                Value<String?> changedBy = const Value.absent(),
                Value<String?> why = const Value.absent(),
                Value<String?> sharedFrom = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutinesCompanion(
                id: id,
                spaceId: spaceId,
                title: title,
                icon: icon,
                pack: pack,
                prayer: prayer,
                kind: kind,
                unit: unit,
                status: status,
                sortOrder: sortOrder,
                createdBy: createdBy,
                createdAt: createdAt,
                updatedAt: updatedAt,
                colour: colour,
                timeZone: timeZone,
                changedBy: changedBy,
                why: why,
                sharedFrom: sharedFrom,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String spaceId,
                required String title,
                required String icon,
                Value<String?> pack = const Value.absent(),
                Value<String?> prayer = const Value.absent(),
                required String kind,
                Value<String?> unit = const Value.absent(),
                required String status,
                Value<int> sortOrder = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<String> colour = const Value.absent(),
                Value<String?> timeZone = const Value.absent(),
                Value<String?> changedBy = const Value.absent(),
                Value<String?> why = const Value.absent(),
                Value<String?> sharedFrom = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutinesCompanion.insert(
                id: id,
                spaceId: spaceId,
                title: title,
                icon: icon,
                pack: pack,
                prayer: prayer,
                kind: kind,
                unit: unit,
                status: status,
                sortOrder: sortOrder,
                createdBy: createdBy,
                createdAt: createdAt,
                updatedAt: updatedAt,
                colour: colour,
                timeZone: timeZone,
                changedBy: changedBy,
                why: why,
                sharedFrom: sharedFrom,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Routines, RoutineRow>(table),
                  $RoutinesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                spaceId = false,
                routineVersionsRefs = false,
                eventsRefs = false,
                pausesRefs = false,
                goalsRefs = false,
                dayResultsRefs = false,
                remindersRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (routineVersionsRefs) db.routineVersions,
                    if (eventsRefs) db.events,
                    if (pausesRefs) db.pauses,
                    if (goalsRefs) db.goals,
                    if (dayResultsRefs) db.dayResults,
                    if (remindersRefs) db.reminders,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (spaceId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.spaceId,
                            referencedTable: $RoutinesReferences._spaceIdTable(
                              db,
                            ),
                            referencedColumn: $RoutinesReferences
                                ._spaceIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (routineVersionsRefs)
                        await $_getPrefetchedDataByColumns<
                          RoutineRow,
                          Routines,
                          RoutineVersionRow,
                          RoutineVersions
                        >(
                          currentTable: table,
                          referencedTable: $RoutinesReferences
                              ._routineVersionsRefsTable(db),
                          managerFromTypedResult: (p0) => $RoutinesReferences(
                            db,
                            table,
                            p0,
                          ).routineVersionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'routine_id',
                          typedResults: items,
                        ),
                      if (eventsRefs)
                        await $_getPrefetchedDataByColumns<
                          RoutineRow,
                          Routines,
                          EventRow,
                          Events
                        >(
                          currentTable: table,
                          referencedTable: $RoutinesReferences._eventsRefsTable(
                            db,
                          ),
                          managerFromTypedResult: (p0) =>
                              $RoutinesReferences(db, table, p0).eventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'routine_id',
                          typedResults: items,
                        ),
                      if (pausesRefs)
                        await $_getPrefetchedDataByColumns<
                          RoutineRow,
                          Routines,
                          PauseRow,
                          Pauses
                        >(
                          currentTable: table,
                          referencedTable: $RoutinesReferences._pausesRefsTable(
                            db,
                          ),
                          managerFromTypedResult: (p0) =>
                              $RoutinesReferences(db, table, p0).pausesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'routine_id',
                          typedResults: items,
                        ),
                      if (goalsRefs)
                        await $_getPrefetchedDataByColumns<
                          RoutineRow,
                          Routines,
                          GoalRow,
                          Goals
                        >(
                          currentTable: table,
                          referencedTable: $RoutinesReferences._goalsRefsTable(
                            db,
                          ),
                          managerFromTypedResult: (p0) =>
                              $RoutinesReferences(db, table, p0).goalsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'routine_id',
                          typedResults: items,
                        ),
                      if (dayResultsRefs)
                        await $_getPrefetchedDataByColumns<
                          RoutineRow,
                          Routines,
                          DayResultRow,
                          DayResults
                        >(
                          currentTable: table,
                          referencedTable: $RoutinesReferences
                              ._dayResultsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $RoutinesReferences(db, table, p0).dayResultsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'routine_id',
                          typedResults: items,
                        ),
                      if (remindersRefs)
                        await $_getPrefetchedDataByColumns<
                          RoutineRow,
                          Routines,
                          ReminderRow,
                          Reminders
                        >(
                          currentTable: table,
                          referencedTable: $RoutinesReferences
                              ._remindersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $RoutinesReferences(db, table, p0).remindersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'routine_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $RoutinesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Routines,
      RoutineRow,
      $RoutinesFilterComposer,
      $RoutinesOrderingComposer,
      $RoutinesAnnotationComposer,
      $RoutinesCreateCompanionBuilder,
      $RoutinesUpdateCompanionBuilder,
      (RoutineRow, $RoutinesReferences),
      RoutineRow,
      PrefetchHooks Function({
        bool spaceId,
        bool routineVersionsRefs,
        bool eventsRefs,
        bool pausesRefs,
        bool goalsRefs,
        bool dayResultsRefs,
        bool remindersRefs,
      })
    >;
typedef $RoutineVersionsCreateCompanionBuilder =
    RoutineVersionsCompanion Function({
      required String routineId,
      required String fromDay,
      required String repeat,
      Value<double> target,
      required String slots,
      Value<String?> steps,
      Value<String?> quickAdd,
      Value<String?> untilDay,
      Value<int> rowid,
    });
typedef $RoutineVersionsUpdateCompanionBuilder =
    RoutineVersionsCompanion Function({
      Value<String> routineId,
      Value<String> fromDay,
      Value<String> repeat,
      Value<double> target,
      Value<String> slots,
      Value<String?> steps,
      Value<String?> quickAdd,
      Value<String?> untilDay,
      Value<int> rowid,
    });

final class $RoutineVersionsReferences
    extends BaseReferences<_$AppDatabase, RoutineVersions, RoutineVersionRow> {
  $RoutineVersionsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Routines _routineIdTable(_$AppDatabase db) =>
      db.routines.createAlias('routine_versions__routine_id__routines__id');

  $RoutinesProcessedTableManager get routineId {
    final $_column = $_itemColumn<String>('routine_id')!;

    final manager = $RoutinesTableManager(
      $_db,
      $_db.routines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_routineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $RoutineVersionsFilterComposer
    extends Composer<_$AppDatabase, RoutineVersions> {
  $RoutineVersionsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get fromDay => $composableBuilder(
    column: $table.fromDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get repeat => $composableBuilder(
    column: $table.repeat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slots => $composableBuilder(
    column: $table.slots,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get steps => $composableBuilder(
    column: $table.steps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quickAdd => $composableBuilder(
    column: $table.quickAdd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get untilDay => $composableBuilder(
    column: $table.untilDay,
    builder: (column) => ColumnFilters(column),
  );

  $RoutinesFilterComposer get routineId {
    final $RoutinesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RoutinesFilterComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $RoutineVersionsOrderingComposer
    extends Composer<_$AppDatabase, RoutineVersions> {
  $RoutineVersionsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get fromDay => $composableBuilder(
    column: $table.fromDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repeat => $composableBuilder(
    column: $table.repeat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slots => $composableBuilder(
    column: $table.slots,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get steps => $composableBuilder(
    column: $table.steps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quickAdd => $composableBuilder(
    column: $table.quickAdd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get untilDay => $composableBuilder(
    column: $table.untilDay,
    builder: (column) => ColumnOrderings(column),
  );

  $RoutinesOrderingComposer get routineId {
    final $RoutinesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RoutinesOrderingComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $RoutineVersionsAnnotationComposer
    extends Composer<_$AppDatabase, RoutineVersions> {
  $RoutineVersionsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get fromDay =>
      $composableBuilder(column: $table.fromDay, builder: (column) => column);

  GeneratedColumn<String> get repeat =>
      $composableBuilder(column: $table.repeat, builder: (column) => column);

  GeneratedColumn<double> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<String> get slots =>
      $composableBuilder(column: $table.slots, builder: (column) => column);

  GeneratedColumn<String> get steps =>
      $composableBuilder(column: $table.steps, builder: (column) => column);

  GeneratedColumn<String> get quickAdd =>
      $composableBuilder(column: $table.quickAdd, builder: (column) => column);

  GeneratedColumn<String> get untilDay =>
      $composableBuilder(column: $table.untilDay, builder: (column) => column);

  $RoutinesAnnotationComposer get routineId {
    final $RoutinesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RoutinesAnnotationComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $RoutineVersionsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          RoutineVersions,
          RoutineVersionRow,
          $RoutineVersionsFilterComposer,
          $RoutineVersionsOrderingComposer,
          $RoutineVersionsAnnotationComposer,
          $RoutineVersionsCreateCompanionBuilder,
          $RoutineVersionsUpdateCompanionBuilder,
          (RoutineVersionRow, $RoutineVersionsReferences),
          RoutineVersionRow,
          PrefetchHooks Function({bool routineId})
        > {
  $RoutineVersionsTableManager(_$AppDatabase db, RoutineVersions table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $RoutineVersionsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $RoutineVersionsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $RoutineVersionsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> routineId = const Value.absent(),
                Value<String> fromDay = const Value.absent(),
                Value<String> repeat = const Value.absent(),
                Value<double> target = const Value.absent(),
                Value<String> slots = const Value.absent(),
                Value<String?> steps = const Value.absent(),
                Value<String?> quickAdd = const Value.absent(),
                Value<String?> untilDay = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutineVersionsCompanion(
                routineId: routineId,
                fromDay: fromDay,
                repeat: repeat,
                target: target,
                slots: slots,
                steps: steps,
                quickAdd: quickAdd,
                untilDay: untilDay,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String routineId,
                required String fromDay,
                required String repeat,
                Value<double> target = const Value.absent(),
                required String slots,
                Value<String?> steps = const Value.absent(),
                Value<String?> quickAdd = const Value.absent(),
                Value<String?> untilDay = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutineVersionsCompanion.insert(
                routineId: routineId,
                fromDay: fromDay,
                repeat: repeat,
                target: target,
                slots: slots,
                steps: steps,
                quickAdd: quickAdd,
                untilDay: untilDay,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<RoutineVersions, RoutineVersionRow>(table),
                  $RoutineVersionsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({routineId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (routineId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.routineId,
                        referencedTable: $RoutineVersionsReferences
                            ._routineIdTable(db),
                        referencedColumn: $RoutineVersionsReferences
                            ._routineIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $RoutineVersionsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      RoutineVersions,
      RoutineVersionRow,
      $RoutineVersionsFilterComposer,
      $RoutineVersionsOrderingComposer,
      $RoutineVersionsAnnotationComposer,
      $RoutineVersionsCreateCompanionBuilder,
      $RoutineVersionsUpdateCompanionBuilder,
      (RoutineVersionRow, $RoutineVersionsReferences),
      RoutineVersionRow,
      PrefetchHooks Function({bool routineId})
    >;
typedef $EventsCreateCompanionBuilder = EventsCompanion Function({
  required String id,
  required String spaceId,
  required String routineId,
  required String day,
  Value<int> slot,
  required String action,
  Value<double> amount,
  Value<String?> detail,
  Value<String?> targetEvent,
  required int doneAt,
  required int loggedAt,
  required String zone,
  required String source,
  Value<String?> actorUid,
  Value<int> rowid,
});
typedef $EventsUpdateCompanionBuilder = EventsCompanion Function({
  Value<String> id,
  Value<String> spaceId,
  Value<String> routineId,
  Value<String> day,
  Value<int> slot,
  Value<String> action,
  Value<double> amount,
  Value<String?> detail,
  Value<String?> targetEvent,
  Value<int> doneAt,
  Value<int> loggedAt,
  Value<String> zone,
  Value<String> source,
  Value<String?> actorUid,
  Value<int> rowid,
});

final class $EventsReferences
    extends BaseReferences<_$AppDatabase, Events, EventRow> {
  $EventsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Spaces _spaceIdTable(_$AppDatabase db) =>
      db.spaces.createAlias('events__space_id__spaces__id');

  $SpacesProcessedTableManager get spaceId {
    final $_column = $_itemColumn<String>('space_id')!;

    final manager = $SpacesTableManager(
      $_db,
      $_db.spaces,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_spaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Routines _routineIdTable(_$AppDatabase db) =>
      db.routines.createAlias('events__routine_id__routines__id');

  $RoutinesProcessedTableManager get routineId {
    final $_column = $_itemColumn<String>('routine_id')!;

    final manager = $RoutinesTableManager(
      $_db,
      $_db.routines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_routineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $EventsFilterComposer extends Composer<_$AppDatabase, Events> {
  $EventsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetEvent => $composableBuilder(
    column: $table.targetEvent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get doneAt => $composableBuilder(
    column: $table.doneAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get loggedAt => $composableBuilder(
    column: $table.loggedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get zone => $composableBuilder(
    column: $table.zone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actorUid => $composableBuilder(
    column: $table.actorUid,
    builder: (column) => ColumnFilters(column),
  );

  $SpacesFilterComposer get spaceId {
    final $SpacesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.spaceId,
      referencedTable: $db.spaces,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SpacesFilterComposer(
            $db: $db,
            $table: $db.spaces,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $RoutinesFilterComposer get routineId {
    final $RoutinesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RoutinesFilterComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $EventsOrderingComposer extends Composer<_$AppDatabase, Events> {
  $EventsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetEvent => $composableBuilder(
    column: $table.targetEvent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get doneAt => $composableBuilder(
    column: $table.doneAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get loggedAt => $composableBuilder(
    column: $table.loggedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get zone => $composableBuilder(
    column: $table.zone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actorUid => $composableBuilder(
    column: $table.actorUid,
    builder: (column) => ColumnOrderings(column),
  );

  $SpacesOrderingComposer get spaceId {
    final $SpacesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.spaceId,
      referencedTable: $db.spaces,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SpacesOrderingComposer(
            $db: $db,
            $table: $db.spaces,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $RoutinesOrderingComposer get routineId {
    final $RoutinesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RoutinesOrderingComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $EventsAnnotationComposer extends Composer<_$AppDatabase, Events> {
  $EventsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);

  GeneratedColumn<String> get targetEvent => $composableBuilder(
    column: $table.targetEvent,
    builder: (column) => column,
  );

  GeneratedColumn<int> get doneAt =>
      $composableBuilder(column: $table.doneAt, builder: (column) => column);

  GeneratedColumn<int> get loggedAt =>
      $composableBuilder(column: $table.loggedAt, builder: (column) => column);

  GeneratedColumn<String> get zone =>
      $composableBuilder(column: $table.zone, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get actorUid =>
      $composableBuilder(column: $table.actorUid, builder: (column) => column);

  $SpacesAnnotationComposer get spaceId {
    final $SpacesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.spaceId,
      referencedTable: $db.spaces,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SpacesAnnotationComposer(
            $db: $db,
            $table: $db.spaces,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $RoutinesAnnotationComposer get routineId {
    final $RoutinesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RoutinesAnnotationComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $EventsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Events,
          EventRow,
          $EventsFilterComposer,
          $EventsOrderingComposer,
          $EventsAnnotationComposer,
          $EventsCreateCompanionBuilder,
          $EventsUpdateCompanionBuilder,
          (EventRow, $EventsReferences),
          EventRow,
          PrefetchHooks Function({bool spaceId, bool routineId})
        > {
  $EventsTableManager(_$AppDatabase db, Events table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $EventsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $EventsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $EventsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> spaceId = const Value.absent(),
                Value<String> routineId = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<int> slot = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<String?> detail = const Value.absent(),
                Value<String?> targetEvent = const Value.absent(),
                Value<int> doneAt = const Value.absent(),
                Value<int> loggedAt = const Value.absent(),
                Value<String> zone = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> actorUid = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventsCompanion(
                id: id,
                spaceId: spaceId,
                routineId: routineId,
                day: day,
                slot: slot,
                action: action,
                amount: amount,
                detail: detail,
                targetEvent: targetEvent,
                doneAt: doneAt,
                loggedAt: loggedAt,
                zone: zone,
                source: source,
                actorUid: actorUid,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String spaceId,
                required String routineId,
                required String day,
                Value<int> slot = const Value.absent(),
                required String action,
                Value<double> amount = const Value.absent(),
                Value<String?> detail = const Value.absent(),
                Value<String?> targetEvent = const Value.absent(),
                required int doneAt,
                required int loggedAt,
                required String zone,
                required String source,
                Value<String?> actorUid = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventsCompanion.insert(
                id: id,
                spaceId: spaceId,
                routineId: routineId,
                day: day,
                slot: slot,
                action: action,
                amount: amount,
                detail: detail,
                targetEvent: targetEvent,
                doneAt: doneAt,
                loggedAt: loggedAt,
                zone: zone,
                source: source,
                actorUid: actorUid,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Events, EventRow>(table),
                  $EventsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({spaceId = false, routineId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (spaceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.spaceId,
                        referencedTable: $EventsReferences._spaceIdTable(db),
                        referencedColumn: $EventsReferences
                            ._spaceIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (routineId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.routineId,
                        referencedTable: $EventsReferences._routineIdTable(db),
                        referencedColumn: $EventsReferences
                            ._routineIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $EventsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Events,
      EventRow,
      $EventsFilterComposer,
      $EventsOrderingComposer,
      $EventsAnnotationComposer,
      $EventsCreateCompanionBuilder,
      $EventsUpdateCompanionBuilder,
      (EventRow, $EventsReferences),
      EventRow,
      PrefetchHooks Function({bool spaceId, bool routineId})
    >;
typedef $PausesCreateCompanionBuilder = PausesCompanion Function({
  required String id,
  required String spaceId,
  required String fromDay,
  Value<String?> toDay,
  Value<String?> reason,
  Value<String?> routineId,
  Value<int> onlyPrayers,
  Value<int> rowid,
});
typedef $PausesUpdateCompanionBuilder = PausesCompanion Function({
  Value<String> id,
  Value<String> spaceId,
  Value<String> fromDay,
  Value<String?> toDay,
  Value<String?> reason,
  Value<String?> routineId,
  Value<int> onlyPrayers,
  Value<int> rowid,
});

final class $PausesReferences
    extends BaseReferences<_$AppDatabase, Pauses, PauseRow> {
  $PausesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Spaces _spaceIdTable(_$AppDatabase db) =>
      db.spaces.createAlias('pauses__space_id__spaces__id');

  $SpacesProcessedTableManager get spaceId {
    final $_column = $_itemColumn<String>('space_id')!;

    final manager = $SpacesTableManager(
      $_db,
      $_db.spaces,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_spaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Routines _routineIdTable(_$AppDatabase db) =>
      db.routines.createAlias('pauses__routine_id__routines__id');

  $RoutinesProcessedTableManager? get routineId {
    final $_column = $_itemColumn<String>('routine_id');
    if ($_column == null) return null;
    final manager = $RoutinesTableManager(
      $_db,
      $_db.routines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_routineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $PausesFilterComposer extends Composer<_$AppDatabase, Pauses> {
  $PausesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromDay => $composableBuilder(
    column: $table.fromDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toDay => $composableBuilder(
    column: $table.toDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get onlyPrayers => $composableBuilder(
    column: $table.onlyPrayers,
    builder: (column) => ColumnFilters(column),
  );

  $SpacesFilterComposer get spaceId {
    final $SpacesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.spaceId,
      referencedTable: $db.spaces,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SpacesFilterComposer(
            $db: $db,
            $table: $db.spaces,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $RoutinesFilterComposer get routineId {
    final $RoutinesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RoutinesFilterComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PausesOrderingComposer extends Composer<_$AppDatabase, Pauses> {
  $PausesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromDay => $composableBuilder(
    column: $table.fromDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toDay => $composableBuilder(
    column: $table.toDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get onlyPrayers => $composableBuilder(
    column: $table.onlyPrayers,
    builder: (column) => ColumnOrderings(column),
  );

  $SpacesOrderingComposer get spaceId {
    final $SpacesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.spaceId,
      referencedTable: $db.spaces,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SpacesOrderingComposer(
            $db: $db,
            $table: $db.spaces,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $RoutinesOrderingComposer get routineId {
    final $RoutinesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RoutinesOrderingComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PausesAnnotationComposer extends Composer<_$AppDatabase, Pauses> {
  $PausesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fromDay =>
      $composableBuilder(column: $table.fromDay, builder: (column) => column);

  GeneratedColumn<String> get toDay =>
      $composableBuilder(column: $table.toDay, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<int> get onlyPrayers => $composableBuilder(
    column: $table.onlyPrayers,
    builder: (column) => column,
  );

  $SpacesAnnotationComposer get spaceId {
    final $SpacesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.spaceId,
      referencedTable: $db.spaces,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SpacesAnnotationComposer(
            $db: $db,
            $table: $db.spaces,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $RoutinesAnnotationComposer get routineId {
    final $RoutinesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RoutinesAnnotationComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PausesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Pauses,
          PauseRow,
          $PausesFilterComposer,
          $PausesOrderingComposer,
          $PausesAnnotationComposer,
          $PausesCreateCompanionBuilder,
          $PausesUpdateCompanionBuilder,
          (PauseRow, $PausesReferences),
          PauseRow,
          PrefetchHooks Function({bool spaceId, bool routineId})
        > {
  $PausesTableManager(_$AppDatabase db, Pauses table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PausesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PausesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PausesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> spaceId = const Value.absent(),
                Value<String> fromDay = const Value.absent(),
                Value<String?> toDay = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String?> routineId = const Value.absent(),
                Value<int> onlyPrayers = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PausesCompanion(
                id: id,
                spaceId: spaceId,
                fromDay: fromDay,
                toDay: toDay,
                reason: reason,
                routineId: routineId,
                onlyPrayers: onlyPrayers,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String spaceId,
                required String fromDay,
                Value<String?> toDay = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String?> routineId = const Value.absent(),
                Value<int> onlyPrayers = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PausesCompanion.insert(
                id: id,
                spaceId: spaceId,
                fromDay: fromDay,
                toDay: toDay,
                reason: reason,
                routineId: routineId,
                onlyPrayers: onlyPrayers,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Pauses, PauseRow>(table),
                  $PausesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({spaceId = false, routineId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (spaceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.spaceId,
                        referencedTable: $PausesReferences._spaceIdTable(db),
                        referencedColumn: $PausesReferences
                            ._spaceIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (routineId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.routineId,
                        referencedTable: $PausesReferences._routineIdTable(db),
                        referencedColumn: $PausesReferences
                            ._routineIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $PausesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Pauses,
      PauseRow,
      $PausesFilterComposer,
      $PausesOrderingComposer,
      $PausesAnnotationComposer,
      $PausesCreateCompanionBuilder,
      $PausesUpdateCompanionBuilder,
      (PauseRow, $PausesReferences),
      PauseRow,
      PrefetchHooks Function({bool spaceId, bool routineId})
    >;
typedef $GoalsCreateCompanionBuilder = GoalsCompanion Function({
  required String id,
  required String routineId,
  required double amount,
  required String fromDay,
  required String toDay,
  Value<int> rowid,
});
typedef $GoalsUpdateCompanionBuilder = GoalsCompanion Function({
  Value<String> id,
  Value<String> routineId,
  Value<double> amount,
  Value<String> fromDay,
  Value<String> toDay,
  Value<int> rowid,
});

final class $GoalsReferences
    extends BaseReferences<_$AppDatabase, Goals, GoalRow> {
  $GoalsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Routines _routineIdTable(_$AppDatabase db) =>
      db.routines.createAlias('goals__routine_id__routines__id');

  $RoutinesProcessedTableManager get routineId {
    final $_column = $_itemColumn<String>('routine_id')!;

    final manager = $RoutinesTableManager(
      $_db,
      $_db.routines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_routineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $GoalsFilterComposer extends Composer<_$AppDatabase, Goals> {
  $GoalsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromDay => $composableBuilder(
    column: $table.fromDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toDay => $composableBuilder(
    column: $table.toDay,
    builder: (column) => ColumnFilters(column),
  );

  $RoutinesFilterComposer get routineId {
    final $RoutinesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RoutinesFilterComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $GoalsOrderingComposer extends Composer<_$AppDatabase, Goals> {
  $GoalsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromDay => $composableBuilder(
    column: $table.fromDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toDay => $composableBuilder(
    column: $table.toDay,
    builder: (column) => ColumnOrderings(column),
  );

  $RoutinesOrderingComposer get routineId {
    final $RoutinesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RoutinesOrderingComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $GoalsAnnotationComposer extends Composer<_$AppDatabase, Goals> {
  $GoalsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get fromDay =>
      $composableBuilder(column: $table.fromDay, builder: (column) => column);

  GeneratedColumn<String> get toDay =>
      $composableBuilder(column: $table.toDay, builder: (column) => column);

  $RoutinesAnnotationComposer get routineId {
    final $RoutinesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RoutinesAnnotationComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $GoalsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Goals,
          GoalRow,
          $GoalsFilterComposer,
          $GoalsOrderingComposer,
          $GoalsAnnotationComposer,
          $GoalsCreateCompanionBuilder,
          $GoalsUpdateCompanionBuilder,
          (GoalRow, $GoalsReferences),
          GoalRow,
          PrefetchHooks Function({bool routineId})
        > {
  $GoalsTableManager(_$AppDatabase db, Goals table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $GoalsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $GoalsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $GoalsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> routineId = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<String> fromDay = const Value.absent(),
                Value<String> toDay = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GoalsCompanion(
                id: id,
                routineId: routineId,
                amount: amount,
                fromDay: fromDay,
                toDay: toDay,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String routineId,
                required double amount,
                required String fromDay,
                required String toDay,
                Value<int> rowid = const Value.absent(),
              }) => GoalsCompanion.insert(
                id: id,
                routineId: routineId,
                amount: amount,
                fromDay: fromDay,
                toDay: toDay,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Goals, GoalRow>(table),
                  $GoalsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({routineId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (routineId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.routineId,
                        referencedTable: $GoalsReferences._routineIdTable(db),
                        referencedColumn: $GoalsReferences
                            ._routineIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $GoalsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Goals,
      GoalRow,
      $GoalsFilterComposer,
      $GoalsOrderingComposer,
      $GoalsAnnotationComposer,
      $GoalsCreateCompanionBuilder,
      $GoalsUpdateCompanionBuilder,
      (GoalRow, $GoalsReferences),
      GoalRow,
      PrefetchHooks Function({bool routineId})
    >;
typedef $MakeupOpeningCreateCompanionBuilder = MakeupOpeningCompanion Function({
  required String prayer,
  required int count,
  required String asOf,
  Value<int> rowid,
});
typedef $MakeupOpeningUpdateCompanionBuilder = MakeupOpeningCompanion Function({
  Value<String> prayer,
  Value<int> count,
  Value<String> asOf,
  Value<int> rowid,
});

class $MakeupOpeningFilterComposer
    extends Composer<_$AppDatabase, MakeupOpening> {
  $MakeupOpeningFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get prayer => $composableBuilder(
    column: $table.prayer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get asOf => $composableBuilder(
    column: $table.asOf,
    builder: (column) => ColumnFilters(column),
  );
}

class $MakeupOpeningOrderingComposer
    extends Composer<_$AppDatabase, MakeupOpening> {
  $MakeupOpeningOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get prayer => $composableBuilder(
    column: $table.prayer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get asOf => $composableBuilder(
    column: $table.asOf,
    builder: (column) => ColumnOrderings(column),
  );
}

class $MakeupOpeningAnnotationComposer
    extends Composer<_$AppDatabase, MakeupOpening> {
  $MakeupOpeningAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get prayer =>
      $composableBuilder(column: $table.prayer, builder: (column) => column);

  GeneratedColumn<int> get count =>
      $composableBuilder(column: $table.count, builder: (column) => column);

  GeneratedColumn<String> get asOf =>
      $composableBuilder(column: $table.asOf, builder: (column) => column);
}

class $MakeupOpeningTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          MakeupOpening,
          MakeupOpeningRow,
          $MakeupOpeningFilterComposer,
          $MakeupOpeningOrderingComposer,
          $MakeupOpeningAnnotationComposer,
          $MakeupOpeningCreateCompanionBuilder,
          $MakeupOpeningUpdateCompanionBuilder,
          (
            MakeupOpeningRow,
            BaseReferences<_$AppDatabase, MakeupOpening, MakeupOpeningRow>,
          ),
          MakeupOpeningRow,
          PrefetchHooks Function()
        > {
  $MakeupOpeningTableManager(_$AppDatabase db, MakeupOpening table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $MakeupOpeningFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $MakeupOpeningOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $MakeupOpeningAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> prayer = const Value.absent(),
                Value<int> count = const Value.absent(),
                Value<String> asOf = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MakeupOpeningCompanion(
                prayer: prayer,
                count: count,
                asOf: asOf,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String prayer,
                required int count,
                required String asOf,
                Value<int> rowid = const Value.absent(),
              }) => MakeupOpeningCompanion.insert(
                prayer: prayer,
                count: count,
                asOf: asOf,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<MakeupOpening, MakeupOpeningRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    MakeupOpening,
                    MakeupOpeningRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $MakeupOpeningProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      MakeupOpening,
      MakeupOpeningRow,
      $MakeupOpeningFilterComposer,
      $MakeupOpeningOrderingComposer,
      $MakeupOpeningAnnotationComposer,
      $MakeupOpeningCreateCompanionBuilder,
      $MakeupOpeningUpdateCompanionBuilder,
      (
        MakeupOpeningRow,
        BaseReferences<_$AppDatabase, MakeupOpening, MakeupOpeningRow>,
      ),
      MakeupOpeningRow,
      PrefetchHooks Function()
    >;
typedef $DayResultsCreateCompanionBuilder = DayResultsCompanion Function({
  required String routineId,
  required String day,
  required String status,
  required double amount,
  required double target,
});
typedef $DayResultsUpdateCompanionBuilder = DayResultsCompanion Function({
  Value<String> routineId,
  Value<String> day,
  Value<String> status,
  Value<double> amount,
  Value<double> target,
});

final class $DayResultsReferences
    extends BaseReferences<_$AppDatabase, DayResults, DayResultRow> {
  $DayResultsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Routines _routineIdTable(_$AppDatabase db) =>
      db.routines.createAlias('day_results__routine_id__routines__id');

  $RoutinesProcessedTableManager get routineId {
    final $_column = $_itemColumn<String>('routine_id')!;

    final manager = $RoutinesTableManager(
      $_db,
      $_db.routines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_routineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $DayResultsFilterComposer extends Composer<_$AppDatabase, DayResults> {
  $DayResultsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  $RoutinesFilterComposer get routineId {
    final $RoutinesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RoutinesFilterComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $DayResultsOrderingComposer extends Composer<_$AppDatabase, DayResults> {
  $DayResultsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  $RoutinesOrderingComposer get routineId {
    final $RoutinesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RoutinesOrderingComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $DayResultsAnnotationComposer
    extends Composer<_$AppDatabase, DayResults> {
  $DayResultsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<double> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  $RoutinesAnnotationComposer get routineId {
    final $RoutinesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RoutinesAnnotationComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $DayResultsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          DayResults,
          DayResultRow,
          $DayResultsFilterComposer,
          $DayResultsOrderingComposer,
          $DayResultsAnnotationComposer,
          $DayResultsCreateCompanionBuilder,
          $DayResultsUpdateCompanionBuilder,
          (DayResultRow, $DayResultsReferences),
          DayResultRow,
          PrefetchHooks Function({bool routineId})
        > {
  $DayResultsTableManager(_$AppDatabase db, DayResults table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $DayResultsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $DayResultsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $DayResultsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> routineId = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<double> target = const Value.absent(),
              }) => DayResultsCompanion(
                routineId: routineId,
                day: day,
                status: status,
                amount: amount,
                target: target,
              ),
          createCompanionCallback:
              ({
                required String routineId,
                required String day,
                required String status,
                required double amount,
                required double target,
              }) => DayResultsCompanion.insert(
                routineId: routineId,
                day: day,
                status: status,
                amount: amount,
                target: target,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<DayResults, DayResultRow>(table),
                  $DayResultsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({routineId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (routineId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.routineId,
                        referencedTable: $DayResultsReferences._routineIdTable(
                          db,
                        ),
                        referencedColumn: $DayResultsReferences
                            ._routineIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $DayResultsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      DayResults,
      DayResultRow,
      $DayResultsFilterComposer,
      $DayResultsOrderingComposer,
      $DayResultsAnnotationComposer,
      $DayResultsCreateCompanionBuilder,
      $DayResultsUpdateCompanionBuilder,
      (DayResultRow, $DayResultsReferences),
      DayResultRow,
      PrefetchHooks Function({bool routineId})
    >;
typedef $RemindersCreateCompanionBuilder = RemindersCompanion Function({
  required String routineId,
  required int slot,
  Value<int> offsetMin,
  Value<int> enabled,
  Value<int> important,
  Value<int?> everyMin,
  Value<int> rowid,
});
typedef $RemindersUpdateCompanionBuilder = RemindersCompanion Function({
  Value<String> routineId,
  Value<int> slot,
  Value<int> offsetMin,
  Value<int> enabled,
  Value<int> important,
  Value<int?> everyMin,
  Value<int> rowid,
});

final class $RemindersReferences
    extends BaseReferences<_$AppDatabase, Reminders, ReminderRow> {
  $RemindersReferences(super.$_db, super.$_table, super.$_typedResult);

  static Routines _routineIdTable(_$AppDatabase db) =>
      db.routines.createAlias('reminders__routine_id__routines__id');

  $RoutinesProcessedTableManager get routineId {
    final $_column = $_itemColumn<String>('routine_id')!;

    final manager = $RoutinesTableManager(
      $_db,
      $_db.routines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_routineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $RemindersFilterComposer extends Composer<_$AppDatabase, Reminders> {
  $RemindersFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get offsetMin => $composableBuilder(
    column: $table.offsetMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get important => $composableBuilder(
    column: $table.important,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get everyMin => $composableBuilder(
    column: $table.everyMin,
    builder: (column) => ColumnFilters(column),
  );

  $RoutinesFilterComposer get routineId {
    final $RoutinesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RoutinesFilterComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $RemindersOrderingComposer extends Composer<_$AppDatabase, Reminders> {
  $RemindersOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get offsetMin => $composableBuilder(
    column: $table.offsetMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get important => $composableBuilder(
    column: $table.important,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get everyMin => $composableBuilder(
    column: $table.everyMin,
    builder: (column) => ColumnOrderings(column),
  );

  $RoutinesOrderingComposer get routineId {
    final $RoutinesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RoutinesOrderingComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $RemindersAnnotationComposer extends Composer<_$AppDatabase, Reminders> {
  $RemindersAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => column);

  GeneratedColumn<int> get offsetMin =>
      $composableBuilder(column: $table.offsetMin, builder: (column) => column);

  GeneratedColumn<int> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<int> get important =>
      $composableBuilder(column: $table.important, builder: (column) => column);

  GeneratedColumn<int> get everyMin =>
      $composableBuilder(column: $table.everyMin, builder: (column) => column);

  $RoutinesAnnotationComposer get routineId {
    final $RoutinesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $RoutinesAnnotationComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $RemindersTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Reminders,
          ReminderRow,
          $RemindersFilterComposer,
          $RemindersOrderingComposer,
          $RemindersAnnotationComposer,
          $RemindersCreateCompanionBuilder,
          $RemindersUpdateCompanionBuilder,
          (ReminderRow, $RemindersReferences),
          ReminderRow,
          PrefetchHooks Function({bool routineId})
        > {
  $RemindersTableManager(_$AppDatabase db, Reminders table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $RemindersFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $RemindersOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $RemindersAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> routineId = const Value.absent(),
                Value<int> slot = const Value.absent(),
                Value<int> offsetMin = const Value.absent(),
                Value<int> enabled = const Value.absent(),
                Value<int> important = const Value.absent(),
                Value<int?> everyMin = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RemindersCompanion(
                routineId: routineId,
                slot: slot,
                offsetMin: offsetMin,
                enabled: enabled,
                important: important,
                everyMin: everyMin,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String routineId,
                required int slot,
                Value<int> offsetMin = const Value.absent(),
                Value<int> enabled = const Value.absent(),
                Value<int> important = const Value.absent(),
                Value<int?> everyMin = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RemindersCompanion.insert(
                routineId: routineId,
                slot: slot,
                offsetMin: offsetMin,
                enabled: enabled,
                important: important,
                everyMin: everyMin,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Reminders, ReminderRow>(table),
                  $RemindersReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({routineId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (routineId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.routineId,
                        referencedTable: $RemindersReferences._routineIdTable(
                          db,
                        ),
                        referencedColumn: $RemindersReferences
                            ._routineIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $RemindersProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Reminders,
      ReminderRow,
      $RemindersFilterComposer,
      $RemindersOrderingComposer,
      $RemindersAnnotationComposer,
      $RemindersCreateCompanionBuilder,
      $RemindersUpdateCompanionBuilder,
      (ReminderRow, $RemindersReferences),
      ReminderRow,
      PrefetchHooks Function({bool routineId})
    >;
typedef $AlarmsCreateCompanionBuilder = AlarmsCompanion Function({
  Value<int> notificationId,
  required String routineId,
  required String day,
  required int slot,
  required int fireAt,
});
typedef $AlarmsUpdateCompanionBuilder = AlarmsCompanion Function({
  Value<int> notificationId,
  Value<String> routineId,
  Value<String> day,
  Value<int> slot,
  Value<int> fireAt,
});

class $AlarmsFilterComposer extends Composer<_$AppDatabase, Alarms> {
  $AlarmsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get routineId => $composableBuilder(
    column: $table.routineId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fireAt => $composableBuilder(
    column: $table.fireAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $AlarmsOrderingComposer extends Composer<_$AppDatabase, Alarms> {
  $AlarmsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get routineId => $composableBuilder(
    column: $table.routineId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fireAt => $composableBuilder(
    column: $table.fireAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $AlarmsAnnotationComposer extends Composer<_$AppDatabase, Alarms> {
  $AlarmsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get routineId =>
      $composableBuilder(column: $table.routineId, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => column);

  GeneratedColumn<int> get fireAt =>
      $composableBuilder(column: $table.fireAt, builder: (column) => column);
}

class $AlarmsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Alarms,
          AlarmRow,
          $AlarmsFilterComposer,
          $AlarmsOrderingComposer,
          $AlarmsAnnotationComposer,
          $AlarmsCreateCompanionBuilder,
          $AlarmsUpdateCompanionBuilder,
          (AlarmRow, BaseReferences<_$AppDatabase, Alarms, AlarmRow>),
          AlarmRow,
          PrefetchHooks Function()
        > {
  $AlarmsTableManager(_$AppDatabase db, Alarms table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AlarmsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AlarmsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AlarmsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> notificationId = const Value.absent(),
                Value<String> routineId = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<int> slot = const Value.absent(),
                Value<int> fireAt = const Value.absent(),
              }) => AlarmsCompanion(
                notificationId: notificationId,
                routineId: routineId,
                day: day,
                slot: slot,
                fireAt: fireAt,
              ),
          createCompanionCallback:
              ({
                Value<int> notificationId = const Value.absent(),
                required String routineId,
                required String day,
                required int slot,
                required int fireAt,
              }) => AlarmsCompanion.insert(
                notificationId: notificationId,
                routineId: routineId,
                day: day,
                slot: slot,
                fireAt: fireAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Alarms, AlarmRow>(table),
                  BaseReferences<_$AppDatabase, Alarms, AlarmRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $AlarmsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Alarms,
      AlarmRow,
      $AlarmsFilterComposer,
      $AlarmsOrderingComposer,
      $AlarmsAnnotationComposer,
      $AlarmsCreateCompanionBuilder,
      $AlarmsUpdateCompanionBuilder,
      (AlarmRow, BaseReferences<_$AppDatabase, Alarms, AlarmRow>),
      AlarmRow,
      PrefetchHooks Function()
    >;
typedef $DailyUpdatesCreateCompanionBuilder = DailyUpdatesCompanion Function({
  required String spaceId,
  required String day,
  required String state,
  Value<int> auto,
  Value<int?> mood,
  Value<String?> note,
  required int done,
  required int total,
  required String items,
  Value<int?> sentAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $DailyUpdatesUpdateCompanionBuilder = DailyUpdatesCompanion Function({
  Value<String> spaceId,
  Value<String> day,
  Value<String> state,
  Value<int> auto,
  Value<int?> mood,
  Value<String?> note,
  Value<int> done,
  Value<int> total,
  Value<String> items,
  Value<int?> sentAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

final class $DailyUpdatesReferences
    extends BaseReferences<_$AppDatabase, DailyUpdates, DailyUpdateRow> {
  $DailyUpdatesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Spaces _spaceIdTable(_$AppDatabase db) =>
      db.spaces.createAlias('daily_updates__space_id__spaces__id');

  $SpacesProcessedTableManager get spaceId {
    final $_column = $_itemColumn<String>('space_id')!;

    final manager = $SpacesTableManager(
      $_db,
      $_db.spaces,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_spaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $DailyUpdatesFilterComposer
    extends Composer<_$AppDatabase, DailyUpdates> {
  $DailyUpdatesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get auto => $composableBuilder(
    column: $table.auto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get items => $composableBuilder(
    column: $table.items,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sentAt => $composableBuilder(
    column: $table.sentAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $SpacesFilterComposer get spaceId {
    final $SpacesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.spaceId,
      referencedTable: $db.spaces,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SpacesFilterComposer(
            $db: $db,
            $table: $db.spaces,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $DailyUpdatesOrderingComposer
    extends Composer<_$AppDatabase, DailyUpdates> {
  $DailyUpdatesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get auto => $composableBuilder(
    column: $table.auto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get items => $composableBuilder(
    column: $table.items,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sentAt => $composableBuilder(
    column: $table.sentAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $SpacesOrderingComposer get spaceId {
    final $SpacesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.spaceId,
      referencedTable: $db.spaces,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SpacesOrderingComposer(
            $db: $db,
            $table: $db.spaces,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $DailyUpdatesAnnotationComposer
    extends Composer<_$AppDatabase, DailyUpdates> {
  $DailyUpdatesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get auto =>
      $composableBuilder(column: $table.auto, builder: (column) => column);

  GeneratedColumn<int> get mood =>
      $composableBuilder(column: $table.mood, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get done =>
      $composableBuilder(column: $table.done, builder: (column) => column);

  GeneratedColumn<int> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);

  GeneratedColumn<String> get items =>
      $composableBuilder(column: $table.items, builder: (column) => column);

  GeneratedColumn<int> get sentAt =>
      $composableBuilder(column: $table.sentAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $SpacesAnnotationComposer get spaceId {
    final $SpacesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.spaceId,
      referencedTable: $db.spaces,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SpacesAnnotationComposer(
            $db: $db,
            $table: $db.spaces,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $DailyUpdatesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          DailyUpdates,
          DailyUpdateRow,
          $DailyUpdatesFilterComposer,
          $DailyUpdatesOrderingComposer,
          $DailyUpdatesAnnotationComposer,
          $DailyUpdatesCreateCompanionBuilder,
          $DailyUpdatesUpdateCompanionBuilder,
          (DailyUpdateRow, $DailyUpdatesReferences),
          DailyUpdateRow,
          PrefetchHooks Function({bool spaceId})
        > {
  $DailyUpdatesTableManager(_$AppDatabase db, DailyUpdates table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $DailyUpdatesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $DailyUpdatesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $DailyUpdatesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> spaceId = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<int> auto = const Value.absent(),
                Value<int?> mood = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> done = const Value.absent(),
                Value<int> total = const Value.absent(),
                Value<String> items = const Value.absent(),
                Value<int?> sentAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyUpdatesCompanion(
                spaceId: spaceId,
                day: day,
                state: state,
                auto: auto,
                mood: mood,
                note: note,
                done: done,
                total: total,
                items: items,
                sentAt: sentAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String spaceId,
                required String day,
                required String state,
                Value<int> auto = const Value.absent(),
                Value<int?> mood = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required int done,
                required int total,
                required String items,
                Value<int?> sentAt = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => DailyUpdatesCompanion.insert(
                spaceId: spaceId,
                day: day,
                state: state,
                auto: auto,
                mood: mood,
                note: note,
                done: done,
                total: total,
                items: items,
                sentAt: sentAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<DailyUpdates, DailyUpdateRow>(table),
                  $DailyUpdatesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({spaceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (spaceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.spaceId,
                        referencedTable: $DailyUpdatesReferences._spaceIdTable(
                          db,
                        ),
                        referencedColumn: $DailyUpdatesReferences
                            ._spaceIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $DailyUpdatesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      DailyUpdates,
      DailyUpdateRow,
      $DailyUpdatesFilterComposer,
      $DailyUpdatesOrderingComposer,
      $DailyUpdatesAnnotationComposer,
      $DailyUpdatesCreateCompanionBuilder,
      $DailyUpdatesUpdateCompanionBuilder,
      (DailyUpdateRow, $DailyUpdatesReferences),
      DailyUpdateRow,
      PrefetchHooks Function({bool spaceId})
    >;
typedef $UpdateRepliesCreateCompanionBuilder = UpdateRepliesCompanion Function({
  required String spaceId,
  required String day,
  required String uid,
  Value<String?> emoji,
  Value<String?> text$,
  Value<int?> seenAt,
  Value<int?> repliedAt,
  Value<int> rowid,
});
typedef $UpdateRepliesUpdateCompanionBuilder = UpdateRepliesCompanion Function({
  Value<String> spaceId,
  Value<String> day,
  Value<String> uid,
  Value<String?> emoji,
  Value<String?> text$,
  Value<int?> seenAt,
  Value<int?> repliedAt,
  Value<int> rowid,
});

class $UpdateRepliesFilterComposer
    extends Composer<_$AppDatabase, UpdateReplies> {
  $UpdateRepliesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get spaceId => $composableBuilder(
    column: $table.spaceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get text$ => $composableBuilder(
    column: $table.text$,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seenAt => $composableBuilder(
    column: $table.seenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repliedAt => $composableBuilder(
    column: $table.repliedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $UpdateRepliesOrderingComposer
    extends Composer<_$AppDatabase, UpdateReplies> {
  $UpdateRepliesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get spaceId => $composableBuilder(
    column: $table.spaceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get text$ => $composableBuilder(
    column: $table.text$,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seenAt => $composableBuilder(
    column: $table.seenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repliedAt => $composableBuilder(
    column: $table.repliedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $UpdateRepliesAnnotationComposer
    extends Composer<_$AppDatabase, UpdateReplies> {
  $UpdateRepliesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get spaceId =>
      $composableBuilder(column: $table.spaceId, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<String> get emoji =>
      $composableBuilder(column: $table.emoji, builder: (column) => column);

  GeneratedColumn<String> get text$ =>
      $composableBuilder(column: $table.text$, builder: (column) => column);

  GeneratedColumn<int> get seenAt =>
      $composableBuilder(column: $table.seenAt, builder: (column) => column);

  GeneratedColumn<int> get repliedAt =>
      $composableBuilder(column: $table.repliedAt, builder: (column) => column);
}

class $UpdateRepliesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          UpdateReplies,
          UpdateReplyRow,
          $UpdateRepliesFilterComposer,
          $UpdateRepliesOrderingComposer,
          $UpdateRepliesAnnotationComposer,
          $UpdateRepliesCreateCompanionBuilder,
          $UpdateRepliesUpdateCompanionBuilder,
          (
            UpdateReplyRow,
            BaseReferences<_$AppDatabase, UpdateReplies, UpdateReplyRow>,
          ),
          UpdateReplyRow,
          PrefetchHooks Function()
        > {
  $UpdateRepliesTableManager(_$AppDatabase db, UpdateReplies table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $UpdateRepliesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $UpdateRepliesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $UpdateRepliesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> spaceId = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<String> uid = const Value.absent(),
                Value<String?> emoji = const Value.absent(),
                Value<String?> text$ = const Value.absent(),
                Value<int?> seenAt = const Value.absent(),
                Value<int?> repliedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UpdateRepliesCompanion(
                spaceId: spaceId,
                day: day,
                uid: uid,
                emoji: emoji,
                text$: text$,
                seenAt: seenAt,
                repliedAt: repliedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String spaceId,
                required String day,
                required String uid,
                Value<String?> emoji = const Value.absent(),
                Value<String?> text$ = const Value.absent(),
                Value<int?> seenAt = const Value.absent(),
                Value<int?> repliedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UpdateRepliesCompanion.insert(
                spaceId: spaceId,
                day: day,
                uid: uid,
                emoji: emoji,
                text$: text$,
                seenAt: seenAt,
                repliedAt: repliedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<UpdateReplies, UpdateReplyRow>(table),
                  BaseReferences<_$AppDatabase, UpdateReplies, UpdateReplyRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $UpdateRepliesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      UpdateReplies,
      UpdateReplyRow,
      $UpdateRepliesFilterComposer,
      $UpdateRepliesOrderingComposer,
      $UpdateRepliesAnnotationComposer,
      $UpdateRepliesCreateCompanionBuilder,
      $UpdateRepliesUpdateCompanionBuilder,
      (
        UpdateReplyRow,
        BaseReferences<_$AppDatabase, UpdateReplies, UpdateReplyRow>,
      ),
      UpdateReplyRow,
      PrefetchHooks Function()
    >;
typedef $DayNotesCreateCompanionBuilder = DayNotesCompanion Function({
  required String day,
  Value<int?> mood,
  Value<String?> note,
  Value<String> reasons,
  Value<int?> closedAt,
  Value<int> rowid,
});
typedef $DayNotesUpdateCompanionBuilder = DayNotesCompanion Function({
  Value<String> day,
  Value<int?> mood,
  Value<String?> note,
  Value<String> reasons,
  Value<int?> closedAt,
  Value<int> rowid,
});

class $DayNotesFilterComposer extends Composer<_$AppDatabase, DayNotes> {
  $DayNotesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reasons => $composableBuilder(
    column: $table.reasons,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $DayNotesOrderingComposer extends Composer<_$AppDatabase, DayNotes> {
  $DayNotesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reasons => $composableBuilder(
    column: $table.reasons,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $DayNotesAnnotationComposer extends Composer<_$AppDatabase, DayNotes> {
  $DayNotesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get mood =>
      $composableBuilder(column: $table.mood, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get reasons =>
      $composableBuilder(column: $table.reasons, builder: (column) => column);

  GeneratedColumn<int> get closedAt =>
      $composableBuilder(column: $table.closedAt, builder: (column) => column);
}

class $DayNotesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          DayNotes,
          DayNoteRow,
          $DayNotesFilterComposer,
          $DayNotesOrderingComposer,
          $DayNotesAnnotationComposer,
          $DayNotesCreateCompanionBuilder,
          $DayNotesUpdateCompanionBuilder,
          (DayNoteRow, BaseReferences<_$AppDatabase, DayNotes, DayNoteRow>),
          DayNoteRow,
          PrefetchHooks Function()
        > {
  $DayNotesTableManager(_$AppDatabase db, DayNotes table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $DayNotesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $DayNotesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $DayNotesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<int?> mood = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String> reasons = const Value.absent(),
                Value<int?> closedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DayNotesCompanion(
                day: day,
                mood: mood,
                note: note,
                reasons: reasons,
                closedAt: closedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                Value<int?> mood = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String> reasons = const Value.absent(),
                Value<int?> closedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DayNotesCompanion.insert(
                day: day,
                mood: mood,
                note: note,
                reasons: reasons,
                closedAt: closedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<DayNotes, DayNoteRow>(table),
                  BaseReferences<_$AppDatabase, DayNotes, DayNoteRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $DayNotesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      DayNotes,
      DayNoteRow,
      $DayNotesFilterComposer,
      $DayNotesOrderingComposer,
      $DayNotesAnnotationComposer,
      $DayNotesCreateCompanionBuilder,
      $DayNotesUpdateCompanionBuilder,
      (DayNoteRow, BaseReferences<_$AppDatabase, DayNotes, DayNoteRow>),
      DayNoteRow,
      PrefetchHooks Function()
    >;
typedef $MilestonesCreateCompanionBuilder = MilestonesCompanion Function({
  required String key,
  required String reachedOn,
  Value<int> seen,
  Value<int> rowid,
});
typedef $MilestonesUpdateCompanionBuilder = MilestonesCompanion Function({
  Value<String> key,
  Value<String> reachedOn,
  Value<int> seen,
  Value<int> rowid,
});

class $MilestonesFilterComposer extends Composer<_$AppDatabase, Milestones> {
  $MilestonesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reachedOn => $composableBuilder(
    column: $table.reachedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seen => $composableBuilder(
    column: $table.seen,
    builder: (column) => ColumnFilters(column),
  );
}

class $MilestonesOrderingComposer extends Composer<_$AppDatabase, Milestones> {
  $MilestonesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reachedOn => $composableBuilder(
    column: $table.reachedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seen => $composableBuilder(
    column: $table.seen,
    builder: (column) => ColumnOrderings(column),
  );
}

class $MilestonesAnnotationComposer
    extends Composer<_$AppDatabase, Milestones> {
  $MilestonesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get reachedOn =>
      $composableBuilder(column: $table.reachedOn, builder: (column) => column);

  GeneratedColumn<int> get seen =>
      $composableBuilder(column: $table.seen, builder: (column) => column);
}

class $MilestonesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Milestones,
          MilestoneRow,
          $MilestonesFilterComposer,
          $MilestonesOrderingComposer,
          $MilestonesAnnotationComposer,
          $MilestonesCreateCompanionBuilder,
          $MilestonesUpdateCompanionBuilder,
          (
            MilestoneRow,
            BaseReferences<_$AppDatabase, Milestones, MilestoneRow>,
          ),
          MilestoneRow,
          PrefetchHooks Function()
        > {
  $MilestonesTableManager(_$AppDatabase db, Milestones table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $MilestonesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $MilestonesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $MilestonesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> reachedOn = const Value.absent(),
                Value<int> seen = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MilestonesCompanion(
                key: key,
                reachedOn: reachedOn,
                seen: seen,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String reachedOn,
                Value<int> seen = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MilestonesCompanion.insert(
                key: key,
                reachedOn: reachedOn,
                seen: seen,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Milestones, MilestoneRow>(table),
                  BaseReferences<_$AppDatabase, Milestones, MilestoneRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $MilestonesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Milestones,
      MilestoneRow,
      $MilestonesFilterComposer,
      $MilestonesOrderingComposer,
      $MilestonesAnnotationComposer,
      $MilestonesCreateCompanionBuilder,
      $MilestonesUpdateCompanionBuilder,
      (MilestoneRow, BaseReferences<_$AppDatabase, Milestones, MilestoneRow>),
      MilestoneRow,
      PrefetchHooks Function()
    >;
typedef $InboxCreateCompanionBuilder = InboxCompanion Function({
  required String id,
  required String kind,
  Value<String?> spaceId,
  Value<String?> ref,
  required int at,
  Value<int?> readAt,
  Value<int> rowid,
});
typedef $InboxUpdateCompanionBuilder = InboxCompanion Function({
  Value<String> id,
  Value<String> kind,
  Value<String?> spaceId,
  Value<String?> ref,
  Value<int> at,
  Value<int?> readAt,
  Value<int> rowid,
});

class $InboxFilterComposer extends Composer<_$AppDatabase, Inbox> {
  $InboxFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get spaceId => $composableBuilder(
    column: $table.spaceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ref => $composableBuilder(
    column: $table.ref,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get readAt => $composableBuilder(
    column: $table.readAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $InboxOrderingComposer extends Composer<_$AppDatabase, Inbox> {
  $InboxOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get spaceId => $composableBuilder(
    column: $table.spaceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ref => $composableBuilder(
    column: $table.ref,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get readAt => $composableBuilder(
    column: $table.readAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $InboxAnnotationComposer extends Composer<_$AppDatabase, Inbox> {
  $InboxAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get spaceId =>
      $composableBuilder(column: $table.spaceId, builder: (column) => column);

  GeneratedColumn<String> get ref =>
      $composableBuilder(column: $table.ref, builder: (column) => column);

  GeneratedColumn<int> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<int> get readAt =>
      $composableBuilder(column: $table.readAt, builder: (column) => column);
}

class $InboxTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Inbox,
          InboxRow,
          $InboxFilterComposer,
          $InboxOrderingComposer,
          $InboxAnnotationComposer,
          $InboxCreateCompanionBuilder,
          $InboxUpdateCompanionBuilder,
          (InboxRow, BaseReferences<_$AppDatabase, Inbox, InboxRow>),
          InboxRow,
          PrefetchHooks Function()
        > {
  $InboxTableManager(_$AppDatabase db, Inbox table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $InboxFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $InboxOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $InboxAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> spaceId = const Value.absent(),
                Value<String?> ref = const Value.absent(),
                Value<int> at = const Value.absent(),
                Value<int?> readAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InboxCompanion(
                id: id,
                kind: kind,
                spaceId: spaceId,
                ref: ref,
                at: at,
                readAt: readAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kind,
                Value<String?> spaceId = const Value.absent(),
                Value<String?> ref = const Value.absent(),
                required int at,
                Value<int?> readAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InboxCompanion.insert(
                id: id,
                kind: kind,
                spaceId: spaceId,
                ref: ref,
                at: at,
                readAt: readAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Inbox, InboxRow>(table),
                  BaseReferences<_$AppDatabase, Inbox, InboxRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $InboxProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Inbox,
      InboxRow,
      $InboxFilterComposer,
      $InboxOrderingComposer,
      $InboxAnnotationComposer,
      $InboxCreateCompanionBuilder,
      $InboxUpdateCompanionBuilder,
      (InboxRow, BaseReferences<_$AppDatabase, Inbox, InboxRow>),
      InboxRow,
      PrefetchHooks Function()
    >;
typedef $BlockedCreateCompanionBuilder = BlockedCompanion Function({
  required String uid,
  Value<String?> name,
  required int at,
  Value<int> rowid,
});
typedef $BlockedUpdateCompanionBuilder = BlockedCompanion Function({
  Value<String> uid,
  Value<String?> name,
  Value<int> at,
  Value<int> rowid,
});

class $BlockedFilterComposer extends Composer<_$AppDatabase, Blocked> {
  $BlockedFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );
}

class $BlockedOrderingComposer extends Composer<_$AppDatabase, Blocked> {
  $BlockedOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );
}

class $BlockedAnnotationComposer extends Composer<_$AppDatabase, Blocked> {
  $BlockedAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);
}

class $BlockedTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Blocked,
          BlockedRow,
          $BlockedFilterComposer,
          $BlockedOrderingComposer,
          $BlockedAnnotationComposer,
          $BlockedCreateCompanionBuilder,
          $BlockedUpdateCompanionBuilder,
          (BlockedRow, BaseReferences<_$AppDatabase, Blocked, BlockedRow>),
          BlockedRow,
          PrefetchHooks Function()
        > {
  $BlockedTableManager(_$AppDatabase db, Blocked table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $BlockedFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $BlockedOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $BlockedAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> uid = const Value.absent(),
            Value<String?> name = const Value.absent(),
            Value<int> at = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => BlockedCompanion(uid: uid, name: name, at: at, rowid: rowid),
          createCompanionCallback:
              ({
                required String uid,
                Value<String?> name = const Value.absent(),
                required int at,
                Value<int> rowid = const Value.absent(),
              }) => BlockedCompanion.insert(
                uid: uid,
                name: name,
                at: at,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Blocked, BlockedRow>(table),
                  BaseReferences<_$AppDatabase, Blocked, BlockedRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $BlockedProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Blocked,
      BlockedRow,
      $BlockedFilterComposer,
      $BlockedOrderingComposer,
      $BlockedAnnotationComposer,
      $BlockedCreateCompanionBuilder,
      $BlockedUpdateCompanionBuilder,
      (BlockedRow, BaseReferences<_$AppDatabase, Blocked, BlockedRow>),
      BlockedRow,
      PrefetchHooks Function()
    >;
typedef $OutboxCreateCompanionBuilder = OutboxCompanion Function({
  Value<int> seq,
  required String path,
  required String payload,
  Value<int> attempts,
  Value<int> nextTryAt,
  Value<String?> lastError,
});
typedef $OutboxUpdateCompanionBuilder = OutboxCompanion Function({
  Value<int> seq,
  Value<String> path,
  Value<String> payload,
  Value<int> attempts,
  Value<int> nextTryAt,
  Value<String?> lastError,
});

class $OutboxFilterComposer extends Composer<_$AppDatabase, Outbox> {
  $OutboxFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nextTryAt => $composableBuilder(
    column: $table.nextTryAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );
}

class $OutboxOrderingComposer extends Composer<_$AppDatabase, Outbox> {
  $OutboxOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nextTryAt => $composableBuilder(
    column: $table.nextTryAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );
}

class $OutboxAnnotationComposer extends Composer<_$AppDatabase, Outbox> {
  $OutboxAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<int> get nextTryAt =>
      $composableBuilder(column: $table.nextTryAt, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);
}

class $OutboxTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Outbox,
          OutboxRow,
          $OutboxFilterComposer,
          $OutboxOrderingComposer,
          $OutboxAnnotationComposer,
          $OutboxCreateCompanionBuilder,
          $OutboxUpdateCompanionBuilder,
          (OutboxRow, BaseReferences<_$AppDatabase, Outbox, OutboxRow>),
          OutboxRow,
          PrefetchHooks Function()
        > {
  $OutboxTableManager(_$AppDatabase db, Outbox table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $OutboxFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $OutboxOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $OutboxAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<int> nextTryAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
              }) => OutboxCompanion(
                seq: seq,
                path: path,
                payload: payload,
                attempts: attempts,
                nextTryAt: nextTryAt,
                lastError: lastError,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String path,
                required String payload,
                Value<int> attempts = const Value.absent(),
                Value<int> nextTryAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
              }) => OutboxCompanion.insert(
                seq: seq,
                path: path,
                payload: payload,
                attempts: attempts,
                nextTryAt: nextTryAt,
                lastError: lastError,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Outbox, OutboxRow>(table),
                  BaseReferences<_$AppDatabase, Outbox, OutboxRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $OutboxProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Outbox,
      OutboxRow,
      $OutboxFilterComposer,
      $OutboxOrderingComposer,
      $OutboxAnnotationComposer,
      $OutboxCreateCompanionBuilder,
      $OutboxUpdateCompanionBuilder,
      (OutboxRow, BaseReferences<_$AppDatabase, Outbox, OutboxRow>),
      OutboxRow,
      PrefetchHooks Function()
    >;
typedef $KvCreateCompanionBuilder = KvCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $KvUpdateCompanionBuilder = KvCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $KvFilterComposer extends Composer<_$AppDatabase, Kv> {
  $KvFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $KvOrderingComposer extends Composer<_$AppDatabase, Kv> {
  $KvOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $KvAnnotationComposer extends Composer<_$AppDatabase, Kv> {
  $KvAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $KvTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Kv,
          KvRow,
          $KvFilterComposer,
          $KvOrderingComposer,
          $KvAnnotationComposer,
          $KvCreateCompanionBuilder,
          $KvUpdateCompanionBuilder,
          (KvRow, BaseReferences<_$AppDatabase, Kv, KvRow>),
          KvRow,
          PrefetchHooks Function()
        > {
  $KvTableManager(_$AppDatabase db, Kv table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $KvFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $KvOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $KvAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => KvCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => KvCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Kv, KvRow>(table),
                  BaseReferences<_$AppDatabase, Kv, KvRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $KvProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Kv,
      KvRow,
      $KvFilterComposer,
      $KvOrderingComposer,
      $KvAnnotationComposer,
      $KvCreateCompanionBuilder,
      $KvUpdateCompanionBuilder,
      (KvRow, BaseReferences<_$AppDatabase, Kv, KvRow>),
      KvRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $ProfilesTableManager get profiles =>
      $ProfilesTableManager(_db, _db.profiles);
  $SpacesTableManager get spaces => $SpacesTableManager(_db, _db.spaces);
  $SpaceMembersTableManager get spaceMembers =>
      $SpaceMembersTableManager(_db, _db.spaceMembers);
  $InvitesTableManager get invites => $InvitesTableManager(_db, _db.invites);
  $RoutinesTableManager get routines =>
      $RoutinesTableManager(_db, _db.routines);
  $RoutineVersionsTableManager get routineVersions =>
      $RoutineVersionsTableManager(_db, _db.routineVersions);
  $EventsTableManager get events => $EventsTableManager(_db, _db.events);
  $PausesTableManager get pauses => $PausesTableManager(_db, _db.pauses);
  $GoalsTableManager get goals => $GoalsTableManager(_db, _db.goals);
  $MakeupOpeningTableManager get makeupOpening =>
      $MakeupOpeningTableManager(_db, _db.makeupOpening);
  $DayResultsTableManager get dayResults =>
      $DayResultsTableManager(_db, _db.dayResults);
  $RemindersTableManager get reminders =>
      $RemindersTableManager(_db, _db.reminders);
  $AlarmsTableManager get alarms => $AlarmsTableManager(_db, _db.alarms);
  $DailyUpdatesTableManager get dailyUpdates =>
      $DailyUpdatesTableManager(_db, _db.dailyUpdates);
  $UpdateRepliesTableManager get updateReplies =>
      $UpdateRepliesTableManager(_db, _db.updateReplies);
  $DayNotesTableManager get dayNotes =>
      $DayNotesTableManager(_db, _db.dayNotes);
  $MilestonesTableManager get milestones =>
      $MilestonesTableManager(_db, _db.milestones);
  $InboxTableManager get inbox => $InboxTableManager(_db, _db.inbox);
  $BlockedTableManager get blocked => $BlockedTableManager(_db, _db.blocked);
  $OutboxTableManager get outbox => $OutboxTableManager(_db, _db.outbox);
  $KvTableManager get kv => $KvTableManager(_db, _db.kv);
}
