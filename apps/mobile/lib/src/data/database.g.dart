// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ChildProfilesTable extends ChildProfiles
    with TableInfo<$ChildProfilesTable, ChildProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChildProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _avatarIdMeta = const VerificationMeta(
    'avatarId',
  );
  @override
  late final GeneratedColumn<String> avatarId = GeneratedColumn<String>(
    'avatar_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ageBandMeta = const VerificationMeta(
    'ageBand',
  );
  @override
  late final GeneratedColumn<String> ageBand = GeneratedColumn<String>(
    'age_band',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> interests =
      GeneratedColumn<String>(
        'interests',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<String>>($ChildProfilesTable.$converterinterests);
  static const VerificationMeta _leftHandedMeta = const VerificationMeta(
    'leftHanded',
  );
  @override
  late final GeneratedColumn<bool> leftHanded = GeneratedColumn<bool>(
    'left_handed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("left_handed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    avatarId,
    ageBand,
    interests,
    leftHanded,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'child_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChildProfile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('avatar_id')) {
      context.handle(
        _avatarIdMeta,
        avatarId.isAcceptableOrUnknown(data['avatar_id']!, _avatarIdMeta),
      );
    } else if (isInserting) {
      context.missing(_avatarIdMeta);
    }
    if (data.containsKey('age_band')) {
      context.handle(
        _ageBandMeta,
        ageBand.isAcceptableOrUnknown(data['age_band']!, _ageBandMeta),
      );
    } else if (isInserting) {
      context.missing(_ageBandMeta);
    }
    if (data.containsKey('left_handed')) {
      context.handle(
        _leftHandedMeta,
        leftHanded.isAcceptableOrUnknown(data['left_handed']!, _leftHandedMeta),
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
  ChildProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChildProfile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      avatarId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_id'],
      )!,
      ageBand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}age_band'],
      )!,
      interests: $ChildProfilesTable.$converterinterests.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}interests'],
        )!,
      ),
      leftHanded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}left_handed'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ChildProfilesTable createAlias(String alias) {
    return $ChildProfilesTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converterinterests =
      const StringListConverter();
}

class ChildProfile extends DataClass implements Insertable<ChildProfile> {
  final int id;
  final String name;
  final String avatarId;
  final String ageBand;
  final List<String> interests;
  final bool leftHanded;
  final DateTime createdAt;
  const ChildProfile({
    required this.id,
    required this.name,
    required this.avatarId,
    required this.ageBand,
    required this.interests,
    required this.leftHanded,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['avatar_id'] = Variable<String>(avatarId);
    map['age_band'] = Variable<String>(ageBand);
    {
      map['interests'] = Variable<String>(
        $ChildProfilesTable.$converterinterests.toSql(interests),
      );
    }
    map['left_handed'] = Variable<bool>(leftHanded);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ChildProfilesCompanion toCompanion(bool nullToAbsent) {
    return ChildProfilesCompanion(
      id: Value(id),
      name: Value(name),
      avatarId: Value(avatarId),
      ageBand: Value(ageBand),
      interests: Value(interests),
      leftHanded: Value(leftHanded),
      createdAt: Value(createdAt),
    );
  }

  factory ChildProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChildProfile(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      avatarId: serializer.fromJson<String>(json['avatarId']),
      ageBand: serializer.fromJson<String>(json['ageBand']),
      interests: serializer.fromJson<List<String>>(json['interests']),
      leftHanded: serializer.fromJson<bool>(json['leftHanded']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'avatarId': serializer.toJson<String>(avatarId),
      'ageBand': serializer.toJson<String>(ageBand),
      'interests': serializer.toJson<List<String>>(interests),
      'leftHanded': serializer.toJson<bool>(leftHanded),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ChildProfile copyWith({
    int? id,
    String? name,
    String? avatarId,
    String? ageBand,
    List<String>? interests,
    bool? leftHanded,
    DateTime? createdAt,
  }) => ChildProfile(
    id: id ?? this.id,
    name: name ?? this.name,
    avatarId: avatarId ?? this.avatarId,
    ageBand: ageBand ?? this.ageBand,
    interests: interests ?? this.interests,
    leftHanded: leftHanded ?? this.leftHanded,
    createdAt: createdAt ?? this.createdAt,
  );
  ChildProfile copyWithCompanion(ChildProfilesCompanion data) {
    return ChildProfile(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      avatarId: data.avatarId.present ? data.avatarId.value : this.avatarId,
      ageBand: data.ageBand.present ? data.ageBand.value : this.ageBand,
      interests: data.interests.present ? data.interests.value : this.interests,
      leftHanded: data.leftHanded.present
          ? data.leftHanded.value
          : this.leftHanded,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChildProfile(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('avatarId: $avatarId, ')
          ..write('ageBand: $ageBand, ')
          ..write('interests: $interests, ')
          ..write('leftHanded: $leftHanded, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    avatarId,
    ageBand,
    interests,
    leftHanded,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChildProfile &&
          other.id == this.id &&
          other.name == this.name &&
          other.avatarId == this.avatarId &&
          other.ageBand == this.ageBand &&
          other.interests == this.interests &&
          other.leftHanded == this.leftHanded &&
          other.createdAt == this.createdAt);
}

class ChildProfilesCompanion extends UpdateCompanion<ChildProfile> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> avatarId;
  final Value<String> ageBand;
  final Value<List<String>> interests;
  final Value<bool> leftHanded;
  final Value<DateTime> createdAt;
  const ChildProfilesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.avatarId = const Value.absent(),
    this.ageBand = const Value.absent(),
    this.interests = const Value.absent(),
    this.leftHanded = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ChildProfilesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String avatarId,
    required String ageBand,
    required List<String> interests,
    this.leftHanded = const Value.absent(),
    required DateTime createdAt,
  }) : name = Value(name),
       avatarId = Value(avatarId),
       ageBand = Value(ageBand),
       interests = Value(interests),
       createdAt = Value(createdAt);
  static Insertable<ChildProfile> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? avatarId,
    Expression<String>? ageBand,
    Expression<String>? interests,
    Expression<bool>? leftHanded,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (avatarId != null) 'avatar_id': avatarId,
      if (ageBand != null) 'age_band': ageBand,
      if (interests != null) 'interests': interests,
      if (leftHanded != null) 'left_handed': leftHanded,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ChildProfilesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? avatarId,
    Value<String>? ageBand,
    Value<List<String>>? interests,
    Value<bool>? leftHanded,
    Value<DateTime>? createdAt,
  }) {
    return ChildProfilesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      avatarId: avatarId ?? this.avatarId,
      ageBand: ageBand ?? this.ageBand,
      interests: interests ?? this.interests,
      leftHanded: leftHanded ?? this.leftHanded,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (avatarId.present) {
      map['avatar_id'] = Variable<String>(avatarId.value);
    }
    if (ageBand.present) {
      map['age_band'] = Variable<String>(ageBand.value);
    }
    if (interests.present) {
      map['interests'] = Variable<String>(
        $ChildProfilesTable.$converterinterests.toSql(interests.value),
      );
    }
    if (leftHanded.present) {
      map['left_handed'] = Variable<bool>(leftHanded.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChildProfilesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('avatarId: $avatarId, ')
          ..write('ageBand: $ageBand, ')
          ..write('interests: $interests, ')
          ..write('leftHanded: $leftHanded, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $LessonProgressEntriesTable extends LessonProgressEntries
    with TableInfo<$LessonProgressEntriesTable, LessonProgress> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LessonProgressEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES child_profiles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<String> lessonId = GeneratedColumn<String>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<LessonStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LessonStatus>(
        $LessonProgressEntriesTable.$converterstatus,
      );
  static const VerificationMeta _stepsDoneMeta = const VerificationMeta(
    'stepsDone',
  );
  @override
  late final GeneratedColumn<int> stepsDone = GeneratedColumn<int>(
    'steps_done',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    profileId,
    lessonId,
    status,
    stepsDone,
    completedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lesson_progress_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<LessonProgress> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('steps_done')) {
      context.handle(
        _stepsDoneMeta,
        stepsDone.isAcceptableOrUnknown(data['steps_done']!, _stepsDoneMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {profileId, lessonId};
  @override
  LessonProgress map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LessonProgress(
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}profile_id'],
      )!,
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_id'],
      )!,
      status: $LessonProgressEntriesTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      stepsDone: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}steps_done'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
    );
  }

  @override
  $LessonProgressEntriesTable createAlias(String alias) {
    return $LessonProgressEntriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<LessonStatus, String, String> $converterstatus =
      const EnumNameConverter<LessonStatus>(LessonStatus.values);
}

class LessonProgress extends DataClass implements Insertable<LessonProgress> {
  final int profileId;
  final String lessonId;
  final LessonStatus status;
  final int stepsDone;
  final DateTime? completedAt;
  const LessonProgress({
    required this.profileId,
    required this.lessonId,
    required this.status,
    required this.stepsDone,
    this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['profile_id'] = Variable<int>(profileId);
    map['lesson_id'] = Variable<String>(lessonId);
    {
      map['status'] = Variable<String>(
        $LessonProgressEntriesTable.$converterstatus.toSql(status),
      );
    }
    map['steps_done'] = Variable<int>(stepsDone);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    return map;
  }

  LessonProgressEntriesCompanion toCompanion(bool nullToAbsent) {
    return LessonProgressEntriesCompanion(
      profileId: Value(profileId),
      lessonId: Value(lessonId),
      status: Value(status),
      stepsDone: Value(stepsDone),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
    );
  }

  factory LessonProgress.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LessonProgress(
      profileId: serializer.fromJson<int>(json['profileId']),
      lessonId: serializer.fromJson<String>(json['lessonId']),
      status: $LessonProgressEntriesTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      stepsDone: serializer.fromJson<int>(json['stepsDone']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'profileId': serializer.toJson<int>(profileId),
      'lessonId': serializer.toJson<String>(lessonId),
      'status': serializer.toJson<String>(
        $LessonProgressEntriesTable.$converterstatus.toJson(status),
      ),
      'stepsDone': serializer.toJson<int>(stepsDone),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
    };
  }

  LessonProgress copyWith({
    int? profileId,
    String? lessonId,
    LessonStatus? status,
    int? stepsDone,
    Value<DateTime?> completedAt = const Value.absent(),
  }) => LessonProgress(
    profileId: profileId ?? this.profileId,
    lessonId: lessonId ?? this.lessonId,
    status: status ?? this.status,
    stepsDone: stepsDone ?? this.stepsDone,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
  );
  LessonProgress copyWithCompanion(LessonProgressEntriesCompanion data) {
    return LessonProgress(
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      status: data.status.present ? data.status.value : this.status,
      stepsDone: data.stepsDone.present ? data.stepsDone.value : this.stepsDone,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LessonProgress(')
          ..write('profileId: $profileId, ')
          ..write('lessonId: $lessonId, ')
          ..write('status: $status, ')
          ..write('stepsDone: $stepsDone, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(profileId, lessonId, status, stepsDone, completedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LessonProgress &&
          other.profileId == this.profileId &&
          other.lessonId == this.lessonId &&
          other.status == this.status &&
          other.stepsDone == this.stepsDone &&
          other.completedAt == this.completedAt);
}

class LessonProgressEntriesCompanion extends UpdateCompanion<LessonProgress> {
  final Value<int> profileId;
  final Value<String> lessonId;
  final Value<LessonStatus> status;
  final Value<int> stepsDone;
  final Value<DateTime?> completedAt;
  final Value<int> rowid;
  const LessonProgressEntriesCompanion({
    this.profileId = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.status = const Value.absent(),
    this.stepsDone = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LessonProgressEntriesCompanion.insert({
    required int profileId,
    required String lessonId,
    required LessonStatus status,
    this.stepsDone = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : profileId = Value(profileId),
       lessonId = Value(lessonId),
       status = Value(status);
  static Insertable<LessonProgress> custom({
    Expression<int>? profileId,
    Expression<String>? lessonId,
    Expression<String>? status,
    Expression<int>? stepsDone,
    Expression<DateTime>? completedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (profileId != null) 'profile_id': profileId,
      if (lessonId != null) 'lesson_id': lessonId,
      if (status != null) 'status': status,
      if (stepsDone != null) 'steps_done': stepsDone,
      if (completedAt != null) 'completed_at': completedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LessonProgressEntriesCompanion copyWith({
    Value<int>? profileId,
    Value<String>? lessonId,
    Value<LessonStatus>? status,
    Value<int>? stepsDone,
    Value<DateTime?>? completedAt,
    Value<int>? rowid,
  }) {
    return LessonProgressEntriesCompanion(
      profileId: profileId ?? this.profileId,
      lessonId: lessonId ?? this.lessonId,
      status: status ?? this.status,
      stepsDone: stepsDone ?? this.stepsDone,
      completedAt: completedAt ?? this.completedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<String>(lessonId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $LessonProgressEntriesTable.$converterstatus.toSql(status.value),
      );
    }
    if (stepsDone.present) {
      map['steps_done'] = Variable<int>(stepsDone.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LessonProgressEntriesCompanion(')
          ..write('profileId: $profileId, ')
          ..write('lessonId: $lessonId, ')
          ..write('status: $status, ')
          ..write('stepsDone: $stepsDone, ')
          ..write('completedAt: $completedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ArtworksTable extends Artworks with TableInfo<$ArtworksTable, Artwork> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ArtworksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES child_profiles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<String> lessonId = GeneratedColumn<String>(
    'lesson_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _texturePathMeta = const VerificationMeta(
    'texturePath',
  );
  @override
  late final GeneratedColumn<String> texturePath = GeneratedColumn<String>(
    'texture_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maskPathMeta = const VerificationMeta(
    'maskPath',
  );
  @override
  late final GeneratedColumn<String> maskPath = GeneratedColumn<String>(
    'mask_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _alignScoreMeta = const VerificationMeta(
    'alignScore',
  );
  @override
  late final GeneratedColumn<double> alignScore = GeneratedColumn<double>(
    'align_score',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _presetMeta = const VerificationMeta('preset');
  @override
  late final GeneratedColumn<String> preset = GeneratedColumn<String>(
    'preset',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _animTierMeta = const VerificationMeta(
    'animTier',
  );
  @override
  late final GeneratedColumn<String> animTier = GeneratedColumn<String>(
    'anim_tier',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<double>?, String>
  toTemplate = GeneratedColumn<String>(
    'to_template',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<List<double>?>($ArtworksTable.$convertertoTemplaten);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    lessonId,
    photoPath,
    texturePath,
    maskPath,
    alignScore,
    preset,
    animTier,
    toTemplate,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'artworks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Artwork> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    } else if (isInserting) {
      context.missing(_photoPathMeta);
    }
    if (data.containsKey('texture_path')) {
      context.handle(
        _texturePathMeta,
        texturePath.isAcceptableOrUnknown(
          data['texture_path']!,
          _texturePathMeta,
        ),
      );
    }
    if (data.containsKey('mask_path')) {
      context.handle(
        _maskPathMeta,
        maskPath.isAcceptableOrUnknown(data['mask_path']!, _maskPathMeta),
      );
    }
    if (data.containsKey('align_score')) {
      context.handle(
        _alignScoreMeta,
        alignScore.isAcceptableOrUnknown(data['align_score']!, _alignScoreMeta),
      );
    }
    if (data.containsKey('preset')) {
      context.handle(
        _presetMeta,
        preset.isAcceptableOrUnknown(data['preset']!, _presetMeta),
      );
    }
    if (data.containsKey('anim_tier')) {
      context.handle(
        _animTierMeta,
        animTier.isAcceptableOrUnknown(data['anim_tier']!, _animTierMeta),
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
  Artwork map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Artwork(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}profile_id'],
      )!,
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_id'],
      ),
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      )!,
      texturePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}texture_path'],
      ),
      maskPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mask_path'],
      ),
      alignScore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}align_score'],
      ),
      preset: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preset'],
      ),
      animTier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anim_tier'],
      ),
      toTemplate: $ArtworksTable.$convertertoTemplaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}to_template'],
        ),
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ArtworksTable createAlias(String alias) {
    return $ArtworksTable(attachedDatabase, alias);
  }

  static TypeConverter<List<double>, String> $convertertoTemplate =
      const DoubleListConverter();
  static TypeConverter<List<double>?, String?> $convertertoTemplaten =
      NullAwareTypeConverter.wrap($convertertoTemplate);
}

class Artwork extends DataClass implements Insertable<Artwork> {
  final int id;
  final int profileId;
  final String? lessonId;

  /// Relative to the photo store root: absolute app paths change on iOS.
  final String photoPath;
  final String? texturePath;
  final String? maskPath;
  final double? alignScore;
  final String? preset;

  /// `regions`, `wholeBody` or `sticker` (SPEC §5 step 9).
  final String? animTier;

  /// Texture pixels → lesson canvas affine (six numbers) for the `regions`
  /// tier.
  final List<double>? toTemplate;
  final DateTime createdAt;
  const Artwork({
    required this.id,
    required this.profileId,
    this.lessonId,
    required this.photoPath,
    this.texturePath,
    this.maskPath,
    this.alignScore,
    this.preset,
    this.animTier,
    this.toTemplate,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['profile_id'] = Variable<int>(profileId);
    if (!nullToAbsent || lessonId != null) {
      map['lesson_id'] = Variable<String>(lessonId);
    }
    map['photo_path'] = Variable<String>(photoPath);
    if (!nullToAbsent || texturePath != null) {
      map['texture_path'] = Variable<String>(texturePath);
    }
    if (!nullToAbsent || maskPath != null) {
      map['mask_path'] = Variable<String>(maskPath);
    }
    if (!nullToAbsent || alignScore != null) {
      map['align_score'] = Variable<double>(alignScore);
    }
    if (!nullToAbsent || preset != null) {
      map['preset'] = Variable<String>(preset);
    }
    if (!nullToAbsent || animTier != null) {
      map['anim_tier'] = Variable<String>(animTier);
    }
    if (!nullToAbsent || toTemplate != null) {
      map['to_template'] = Variable<String>(
        $ArtworksTable.$convertertoTemplaten.toSql(toTemplate),
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ArtworksCompanion toCompanion(bool nullToAbsent) {
    return ArtworksCompanion(
      id: Value(id),
      profileId: Value(profileId),
      lessonId: lessonId == null && nullToAbsent
          ? const Value.absent()
          : Value(lessonId),
      photoPath: Value(photoPath),
      texturePath: texturePath == null && nullToAbsent
          ? const Value.absent()
          : Value(texturePath),
      maskPath: maskPath == null && nullToAbsent
          ? const Value.absent()
          : Value(maskPath),
      alignScore: alignScore == null && nullToAbsent
          ? const Value.absent()
          : Value(alignScore),
      preset: preset == null && nullToAbsent
          ? const Value.absent()
          : Value(preset),
      animTier: animTier == null && nullToAbsent
          ? const Value.absent()
          : Value(animTier),
      toTemplate: toTemplate == null && nullToAbsent
          ? const Value.absent()
          : Value(toTemplate),
      createdAt: Value(createdAt),
    );
  }

  factory Artwork.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Artwork(
      id: serializer.fromJson<int>(json['id']),
      profileId: serializer.fromJson<int>(json['profileId']),
      lessonId: serializer.fromJson<String?>(json['lessonId']),
      photoPath: serializer.fromJson<String>(json['photoPath']),
      texturePath: serializer.fromJson<String?>(json['texturePath']),
      maskPath: serializer.fromJson<String?>(json['maskPath']),
      alignScore: serializer.fromJson<double?>(json['alignScore']),
      preset: serializer.fromJson<String?>(json['preset']),
      animTier: serializer.fromJson<String?>(json['animTier']),
      toTemplate: serializer.fromJson<List<double>?>(json['toTemplate']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'profileId': serializer.toJson<int>(profileId),
      'lessonId': serializer.toJson<String?>(lessonId),
      'photoPath': serializer.toJson<String>(photoPath),
      'texturePath': serializer.toJson<String?>(texturePath),
      'maskPath': serializer.toJson<String?>(maskPath),
      'alignScore': serializer.toJson<double?>(alignScore),
      'preset': serializer.toJson<String?>(preset),
      'animTier': serializer.toJson<String?>(animTier),
      'toTemplate': serializer.toJson<List<double>?>(toTemplate),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Artwork copyWith({
    int? id,
    int? profileId,
    Value<String?> lessonId = const Value.absent(),
    String? photoPath,
    Value<String?> texturePath = const Value.absent(),
    Value<String?> maskPath = const Value.absent(),
    Value<double?> alignScore = const Value.absent(),
    Value<String?> preset = const Value.absent(),
    Value<String?> animTier = const Value.absent(),
    Value<List<double>?> toTemplate = const Value.absent(),
    DateTime? createdAt,
  }) => Artwork(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    lessonId: lessonId.present ? lessonId.value : this.lessonId,
    photoPath: photoPath ?? this.photoPath,
    texturePath: texturePath.present ? texturePath.value : this.texturePath,
    maskPath: maskPath.present ? maskPath.value : this.maskPath,
    alignScore: alignScore.present ? alignScore.value : this.alignScore,
    preset: preset.present ? preset.value : this.preset,
    animTier: animTier.present ? animTier.value : this.animTier,
    toTemplate: toTemplate.present ? toTemplate.value : this.toTemplate,
    createdAt: createdAt ?? this.createdAt,
  );
  Artwork copyWithCompanion(ArtworksCompanion data) {
    return Artwork(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      texturePath: data.texturePath.present
          ? data.texturePath.value
          : this.texturePath,
      maskPath: data.maskPath.present ? data.maskPath.value : this.maskPath,
      alignScore: data.alignScore.present
          ? data.alignScore.value
          : this.alignScore,
      preset: data.preset.present ? data.preset.value : this.preset,
      animTier: data.animTier.present ? data.animTier.value : this.animTier,
      toTemplate: data.toTemplate.present
          ? data.toTemplate.value
          : this.toTemplate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Artwork(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('lessonId: $lessonId, ')
          ..write('photoPath: $photoPath, ')
          ..write('texturePath: $texturePath, ')
          ..write('maskPath: $maskPath, ')
          ..write('alignScore: $alignScore, ')
          ..write('preset: $preset, ')
          ..write('animTier: $animTier, ')
          ..write('toTemplate: $toTemplate, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    profileId,
    lessonId,
    photoPath,
    texturePath,
    maskPath,
    alignScore,
    preset,
    animTier,
    toTemplate,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Artwork &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.lessonId == this.lessonId &&
          other.photoPath == this.photoPath &&
          other.texturePath == this.texturePath &&
          other.maskPath == this.maskPath &&
          other.alignScore == this.alignScore &&
          other.preset == this.preset &&
          other.animTier == this.animTier &&
          other.toTemplate == this.toTemplate &&
          other.createdAt == this.createdAt);
}

class ArtworksCompanion extends UpdateCompanion<Artwork> {
  final Value<int> id;
  final Value<int> profileId;
  final Value<String?> lessonId;
  final Value<String> photoPath;
  final Value<String?> texturePath;
  final Value<String?> maskPath;
  final Value<double?> alignScore;
  final Value<String?> preset;
  final Value<String?> animTier;
  final Value<List<double>?> toTemplate;
  final Value<DateTime> createdAt;
  const ArtworksCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.texturePath = const Value.absent(),
    this.maskPath = const Value.absent(),
    this.alignScore = const Value.absent(),
    this.preset = const Value.absent(),
    this.animTier = const Value.absent(),
    this.toTemplate = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ArtworksCompanion.insert({
    this.id = const Value.absent(),
    required int profileId,
    this.lessonId = const Value.absent(),
    required String photoPath,
    this.texturePath = const Value.absent(),
    this.maskPath = const Value.absent(),
    this.alignScore = const Value.absent(),
    this.preset = const Value.absent(),
    this.animTier = const Value.absent(),
    this.toTemplate = const Value.absent(),
    required DateTime createdAt,
  }) : profileId = Value(profileId),
       photoPath = Value(photoPath),
       createdAt = Value(createdAt);
  static Insertable<Artwork> custom({
    Expression<int>? id,
    Expression<int>? profileId,
    Expression<String>? lessonId,
    Expression<String>? photoPath,
    Expression<String>? texturePath,
    Expression<String>? maskPath,
    Expression<double>? alignScore,
    Expression<String>? preset,
    Expression<String>? animTier,
    Expression<String>? toTemplate,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (lessonId != null) 'lesson_id': lessonId,
      if (photoPath != null) 'photo_path': photoPath,
      if (texturePath != null) 'texture_path': texturePath,
      if (maskPath != null) 'mask_path': maskPath,
      if (alignScore != null) 'align_score': alignScore,
      if (preset != null) 'preset': preset,
      if (animTier != null) 'anim_tier': animTier,
      if (toTemplate != null) 'to_template': toTemplate,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ArtworksCompanion copyWith({
    Value<int>? id,
    Value<int>? profileId,
    Value<String?>? lessonId,
    Value<String>? photoPath,
    Value<String?>? texturePath,
    Value<String?>? maskPath,
    Value<double?>? alignScore,
    Value<String?>? preset,
    Value<String?>? animTier,
    Value<List<double>?>? toTemplate,
    Value<DateTime>? createdAt,
  }) {
    return ArtworksCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      lessonId: lessonId ?? this.lessonId,
      photoPath: photoPath ?? this.photoPath,
      texturePath: texturePath ?? this.texturePath,
      maskPath: maskPath ?? this.maskPath,
      alignScore: alignScore ?? this.alignScore,
      preset: preset ?? this.preset,
      animTier: animTier ?? this.animTier,
      toTemplate: toTemplate ?? this.toTemplate,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<String>(lessonId.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (texturePath.present) {
      map['texture_path'] = Variable<String>(texturePath.value);
    }
    if (maskPath.present) {
      map['mask_path'] = Variable<String>(maskPath.value);
    }
    if (alignScore.present) {
      map['align_score'] = Variable<double>(alignScore.value);
    }
    if (preset.present) {
      map['preset'] = Variable<String>(preset.value);
    }
    if (animTier.present) {
      map['anim_tier'] = Variable<String>(animTier.value);
    }
    if (toTemplate.present) {
      map['to_template'] = Variable<String>(
        $ArtworksTable.$convertertoTemplaten.toSql(toTemplate.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ArtworksCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('lessonId: $lessonId, ')
          ..write('photoPath: $photoPath, ')
          ..write('texturePath: $texturePath, ')
          ..write('maskPath: $maskPath, ')
          ..write('alignScore: $alignScore, ')
          ..write('preset: $preset, ')
          ..write('animTier: $animTier, ')
          ..write('toTemplate: $toTemplate, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsEntriesTable extends AppSettingsEntries
    with TableInfo<$AppSettingsEntriesTable, AppSettings> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _localeMeta = const VerificationMeta('locale');
  @override
  late final GeneratedColumn<String> locale = GeneratedColumn<String>(
    'locale',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _soundOnMeta = const VerificationMeta(
    'soundOn',
  );
  @override
  late final GeneratedColumn<bool> soundOn = GeneratedColumn<bool>(
    'sound_on',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sound_on" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _notificationsOnMeta = const VerificationMeta(
    'notificationsOn',
  );
  @override
  late final GeneratedColumn<bool> notificationsOn = GeneratedColumn<bool>(
    'notifications_on',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notifications_on" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _onboardingDoneMeta = const VerificationMeta(
    'onboardingDone',
  );
  @override
  late final GeneratedColumn<bool> onboardingDone = GeneratedColumn<bool>(
    'onboarding_done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("onboarding_done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _cameraExplainedMeta = const VerificationMeta(
    'cameraExplained',
  );
  @override
  late final GeneratedColumn<bool> cameraExplained = GeneratedColumn<bool>(
    'camera_explained',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("camera_explained" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _paywallShownMeta = const VerificationMeta(
    'paywallShown',
  );
  @override
  late final GeneratedColumn<bool> paywallShown = GeneratedColumn<bool>(
    'paywall_shown',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("paywall_shown" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _reviewAskedMeta = const VerificationMeta(
    'reviewAsked',
  );
  @override
  late final GeneratedColumn<bool> reviewAsked = GeneratedColumn<bool>(
    'review_asked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("review_asked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    locale,
    soundOn,
    notificationsOn,
    onboardingDone,
    cameraExplained,
    paywallShown,
    reviewAsked,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettings> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('locale')) {
      context.handle(
        _localeMeta,
        locale.isAcceptableOrUnknown(data['locale']!, _localeMeta),
      );
    }
    if (data.containsKey('sound_on')) {
      context.handle(
        _soundOnMeta,
        soundOn.isAcceptableOrUnknown(data['sound_on']!, _soundOnMeta),
      );
    }
    if (data.containsKey('notifications_on')) {
      context.handle(
        _notificationsOnMeta,
        notificationsOn.isAcceptableOrUnknown(
          data['notifications_on']!,
          _notificationsOnMeta,
        ),
      );
    }
    if (data.containsKey('onboarding_done')) {
      context.handle(
        _onboardingDoneMeta,
        onboardingDone.isAcceptableOrUnknown(
          data['onboarding_done']!,
          _onboardingDoneMeta,
        ),
      );
    }
    if (data.containsKey('camera_explained')) {
      context.handle(
        _cameraExplainedMeta,
        cameraExplained.isAcceptableOrUnknown(
          data['camera_explained']!,
          _cameraExplainedMeta,
        ),
      );
    }
    if (data.containsKey('paywall_shown')) {
      context.handle(
        _paywallShownMeta,
        paywallShown.isAcceptableOrUnknown(
          data['paywall_shown']!,
          _paywallShownMeta,
        ),
      );
    }
    if (data.containsKey('review_asked')) {
      context.handle(
        _reviewAskedMeta,
        reviewAsked.isAcceptableOrUnknown(
          data['review_asked']!,
          _reviewAskedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSettings map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettings(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      locale: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locale'],
      ),
      soundOn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sound_on'],
      )!,
      notificationsOn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notifications_on'],
      )!,
      onboardingDone: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}onboarding_done'],
      )!,
      cameraExplained: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}camera_explained'],
      )!,
      paywallShown: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}paywall_shown'],
      )!,
      reviewAsked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}review_asked'],
      )!,
    );
  }

  @override
  $AppSettingsEntriesTable createAlias(String alias) {
    return $AppSettingsEntriesTable(attachedDatabase, alias);
  }
}

class AppSettings extends DataClass implements Insertable<AppSettings> {
  final int id;

  /// `null` until the language is chosen in onboarding.
  final String? locale;
  final bool soundOn;
  final bool notificationsOn;
  final bool onboardingDone;

  /// A parent has passed the gate and read why the camera is needed.
  final bool cameraExplained;

  /// The paywall after the first finished drawing has been offered once.
  final bool paywallShown;

  /// A parent has been asked once to rate the app (SPEC §11).
  final bool reviewAsked;
  const AppSettings({
    required this.id,
    this.locale,
    required this.soundOn,
    required this.notificationsOn,
    required this.onboardingDone,
    required this.cameraExplained,
    required this.paywallShown,
    required this.reviewAsked,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || locale != null) {
      map['locale'] = Variable<String>(locale);
    }
    map['sound_on'] = Variable<bool>(soundOn);
    map['notifications_on'] = Variable<bool>(notificationsOn);
    map['onboarding_done'] = Variable<bool>(onboardingDone);
    map['camera_explained'] = Variable<bool>(cameraExplained);
    map['paywall_shown'] = Variable<bool>(paywallShown);
    map['review_asked'] = Variable<bool>(reviewAsked);
    return map;
  }

  AppSettingsEntriesCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsEntriesCompanion(
      id: Value(id),
      locale: locale == null && nullToAbsent
          ? const Value.absent()
          : Value(locale),
      soundOn: Value(soundOn),
      notificationsOn: Value(notificationsOn),
      onboardingDone: Value(onboardingDone),
      cameraExplained: Value(cameraExplained),
      paywallShown: Value(paywallShown),
      reviewAsked: Value(reviewAsked),
    );
  }

  factory AppSettings.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettings(
      id: serializer.fromJson<int>(json['id']),
      locale: serializer.fromJson<String?>(json['locale']),
      soundOn: serializer.fromJson<bool>(json['soundOn']),
      notificationsOn: serializer.fromJson<bool>(json['notificationsOn']),
      onboardingDone: serializer.fromJson<bool>(json['onboardingDone']),
      cameraExplained: serializer.fromJson<bool>(json['cameraExplained']),
      paywallShown: serializer.fromJson<bool>(json['paywallShown']),
      reviewAsked: serializer.fromJson<bool>(json['reviewAsked']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'locale': serializer.toJson<String?>(locale),
      'soundOn': serializer.toJson<bool>(soundOn),
      'notificationsOn': serializer.toJson<bool>(notificationsOn),
      'onboardingDone': serializer.toJson<bool>(onboardingDone),
      'cameraExplained': serializer.toJson<bool>(cameraExplained),
      'paywallShown': serializer.toJson<bool>(paywallShown),
      'reviewAsked': serializer.toJson<bool>(reviewAsked),
    };
  }

  AppSettings copyWith({
    int? id,
    Value<String?> locale = const Value.absent(),
    bool? soundOn,
    bool? notificationsOn,
    bool? onboardingDone,
    bool? cameraExplained,
    bool? paywallShown,
    bool? reviewAsked,
  }) => AppSettings(
    id: id ?? this.id,
    locale: locale.present ? locale.value : this.locale,
    soundOn: soundOn ?? this.soundOn,
    notificationsOn: notificationsOn ?? this.notificationsOn,
    onboardingDone: onboardingDone ?? this.onboardingDone,
    cameraExplained: cameraExplained ?? this.cameraExplained,
    paywallShown: paywallShown ?? this.paywallShown,
    reviewAsked: reviewAsked ?? this.reviewAsked,
  );
  AppSettings copyWithCompanion(AppSettingsEntriesCompanion data) {
    return AppSettings(
      id: data.id.present ? data.id.value : this.id,
      locale: data.locale.present ? data.locale.value : this.locale,
      soundOn: data.soundOn.present ? data.soundOn.value : this.soundOn,
      notificationsOn: data.notificationsOn.present
          ? data.notificationsOn.value
          : this.notificationsOn,
      onboardingDone: data.onboardingDone.present
          ? data.onboardingDone.value
          : this.onboardingDone,
      cameraExplained: data.cameraExplained.present
          ? data.cameraExplained.value
          : this.cameraExplained,
      paywallShown: data.paywallShown.present
          ? data.paywallShown.value
          : this.paywallShown,
      reviewAsked: data.reviewAsked.present
          ? data.reviewAsked.value
          : this.reviewAsked,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettings(')
          ..write('id: $id, ')
          ..write('locale: $locale, ')
          ..write('soundOn: $soundOn, ')
          ..write('notificationsOn: $notificationsOn, ')
          ..write('onboardingDone: $onboardingDone, ')
          ..write('cameraExplained: $cameraExplained, ')
          ..write('paywallShown: $paywallShown, ')
          ..write('reviewAsked: $reviewAsked')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    locale,
    soundOn,
    notificationsOn,
    onboardingDone,
    cameraExplained,
    paywallShown,
    reviewAsked,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettings &&
          other.id == this.id &&
          other.locale == this.locale &&
          other.soundOn == this.soundOn &&
          other.notificationsOn == this.notificationsOn &&
          other.onboardingDone == this.onboardingDone &&
          other.cameraExplained == this.cameraExplained &&
          other.paywallShown == this.paywallShown &&
          other.reviewAsked == this.reviewAsked);
}

class AppSettingsEntriesCompanion extends UpdateCompanion<AppSettings> {
  final Value<int> id;
  final Value<String?> locale;
  final Value<bool> soundOn;
  final Value<bool> notificationsOn;
  final Value<bool> onboardingDone;
  final Value<bool> cameraExplained;
  final Value<bool> paywallShown;
  final Value<bool> reviewAsked;
  const AppSettingsEntriesCompanion({
    this.id = const Value.absent(),
    this.locale = const Value.absent(),
    this.soundOn = const Value.absent(),
    this.notificationsOn = const Value.absent(),
    this.onboardingDone = const Value.absent(),
    this.cameraExplained = const Value.absent(),
    this.paywallShown = const Value.absent(),
    this.reviewAsked = const Value.absent(),
  });
  AppSettingsEntriesCompanion.insert({
    this.id = const Value.absent(),
    this.locale = const Value.absent(),
    this.soundOn = const Value.absent(),
    this.notificationsOn = const Value.absent(),
    this.onboardingDone = const Value.absent(),
    this.cameraExplained = const Value.absent(),
    this.paywallShown = const Value.absent(),
    this.reviewAsked = const Value.absent(),
  });
  static Insertable<AppSettings> custom({
    Expression<int>? id,
    Expression<String>? locale,
    Expression<bool>? soundOn,
    Expression<bool>? notificationsOn,
    Expression<bool>? onboardingDone,
    Expression<bool>? cameraExplained,
    Expression<bool>? paywallShown,
    Expression<bool>? reviewAsked,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (locale != null) 'locale': locale,
      if (soundOn != null) 'sound_on': soundOn,
      if (notificationsOn != null) 'notifications_on': notificationsOn,
      if (onboardingDone != null) 'onboarding_done': onboardingDone,
      if (cameraExplained != null) 'camera_explained': cameraExplained,
      if (paywallShown != null) 'paywall_shown': paywallShown,
      if (reviewAsked != null) 'review_asked': reviewAsked,
    });
  }

  AppSettingsEntriesCompanion copyWith({
    Value<int>? id,
    Value<String?>? locale,
    Value<bool>? soundOn,
    Value<bool>? notificationsOn,
    Value<bool>? onboardingDone,
    Value<bool>? cameraExplained,
    Value<bool>? paywallShown,
    Value<bool>? reviewAsked,
  }) {
    return AppSettingsEntriesCompanion(
      id: id ?? this.id,
      locale: locale ?? this.locale,
      soundOn: soundOn ?? this.soundOn,
      notificationsOn: notificationsOn ?? this.notificationsOn,
      onboardingDone: onboardingDone ?? this.onboardingDone,
      cameraExplained: cameraExplained ?? this.cameraExplained,
      paywallShown: paywallShown ?? this.paywallShown,
      reviewAsked: reviewAsked ?? this.reviewAsked,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (locale.present) {
      map['locale'] = Variable<String>(locale.value);
    }
    if (soundOn.present) {
      map['sound_on'] = Variable<bool>(soundOn.value);
    }
    if (notificationsOn.present) {
      map['notifications_on'] = Variable<bool>(notificationsOn.value);
    }
    if (onboardingDone.present) {
      map['onboarding_done'] = Variable<bool>(onboardingDone.value);
    }
    if (cameraExplained.present) {
      map['camera_explained'] = Variable<bool>(cameraExplained.value);
    }
    if (paywallShown.present) {
      map['paywall_shown'] = Variable<bool>(paywallShown.value);
    }
    if (reviewAsked.present) {
      map['review_asked'] = Variable<bool>(reviewAsked.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsEntriesCompanion(')
          ..write('id: $id, ')
          ..write('locale: $locale, ')
          ..write('soundOn: $soundOn, ')
          ..write('notificationsOn: $notificationsOn, ')
          ..write('onboardingDone: $onboardingDone, ')
          ..write('cameraExplained: $cameraExplained, ')
          ..write('paywallShown: $paywallShown, ')
          ..write('reviewAsked: $reviewAsked')
          ..write(')'))
        .toString();
  }
}

class $WorldItemsTable extends WorldItems
    with TableInfo<$WorldItemsTable, WorldItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorldItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _artworkIdMeta = const VerificationMeta(
    'artworkId',
  );
  @override
  late final GeneratedColumn<int> artworkId = GeneratedColumn<int>(
    'artwork_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES artworks (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _sceneIdMeta = const VerificationMeta(
    'sceneId',
  );
  @override
  late final GeneratedColumn<String> sceneId = GeneratedColumn<String>(
    'scene_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _xMeta = const VerificationMeta('x');
  @override
  late final GeneratedColumn<double> x = GeneratedColumn<double>(
    'x',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _yMeta = const VerificationMeta('y');
  @override
  late final GeneratedColumn<double> y = GeneratedColumn<double>(
    'y',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scaleMeta = const VerificationMeta('scale');
  @override
  late final GeneratedColumn<double> scale = GeneratedColumn<double>(
    'scale',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [artworkId, sceneId, x, y, scale];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'world_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorldItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('artwork_id')) {
      context.handle(
        _artworkIdMeta,
        artworkId.isAcceptableOrUnknown(data['artwork_id']!, _artworkIdMeta),
      );
    }
    if (data.containsKey('scene_id')) {
      context.handle(
        _sceneIdMeta,
        sceneId.isAcceptableOrUnknown(data['scene_id']!, _sceneIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sceneIdMeta);
    }
    if (data.containsKey('x')) {
      context.handle(_xMeta, x.isAcceptableOrUnknown(data['x']!, _xMeta));
    } else if (isInserting) {
      context.missing(_xMeta);
    }
    if (data.containsKey('y')) {
      context.handle(_yMeta, y.isAcceptableOrUnknown(data['y']!, _yMeta));
    } else if (isInserting) {
      context.missing(_yMeta);
    }
    if (data.containsKey('scale')) {
      context.handle(
        _scaleMeta,
        scale.isAcceptableOrUnknown(data['scale']!, _scaleMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {artworkId};
  @override
  WorldItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorldItem(
      artworkId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}artwork_id'],
      )!,
      sceneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scene_id'],
      )!,
      x: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}x'],
      )!,
      y: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}y'],
      )!,
      scale: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}scale'],
      )!,
    );
  }

  @override
  $WorldItemsTable createAlias(String alias) {
    return $WorldItemsTable(attachedDatabase, alias);
  }
}

class WorldItem extends DataClass implements Insertable<WorldItem> {
  final int artworkId;
  final String sceneId;
  final double x;
  final double y;
  final double scale;
  const WorldItem({
    required this.artworkId,
    required this.sceneId,
    required this.x,
    required this.y,
    required this.scale,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['artwork_id'] = Variable<int>(artworkId);
    map['scene_id'] = Variable<String>(sceneId);
    map['x'] = Variable<double>(x);
    map['y'] = Variable<double>(y);
    map['scale'] = Variable<double>(scale);
    return map;
  }

  WorldItemsCompanion toCompanion(bool nullToAbsent) {
    return WorldItemsCompanion(
      artworkId: Value(artworkId),
      sceneId: Value(sceneId),
      x: Value(x),
      y: Value(y),
      scale: Value(scale),
    );
  }

  factory WorldItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorldItem(
      artworkId: serializer.fromJson<int>(json['artworkId']),
      sceneId: serializer.fromJson<String>(json['sceneId']),
      x: serializer.fromJson<double>(json['x']),
      y: serializer.fromJson<double>(json['y']),
      scale: serializer.fromJson<double>(json['scale']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'artworkId': serializer.toJson<int>(artworkId),
      'sceneId': serializer.toJson<String>(sceneId),
      'x': serializer.toJson<double>(x),
      'y': serializer.toJson<double>(y),
      'scale': serializer.toJson<double>(scale),
    };
  }

  WorldItem copyWith({
    int? artworkId,
    String? sceneId,
    double? x,
    double? y,
    double? scale,
  }) => WorldItem(
    artworkId: artworkId ?? this.artworkId,
    sceneId: sceneId ?? this.sceneId,
    x: x ?? this.x,
    y: y ?? this.y,
    scale: scale ?? this.scale,
  );
  WorldItem copyWithCompanion(WorldItemsCompanion data) {
    return WorldItem(
      artworkId: data.artworkId.present ? data.artworkId.value : this.artworkId,
      sceneId: data.sceneId.present ? data.sceneId.value : this.sceneId,
      x: data.x.present ? data.x.value : this.x,
      y: data.y.present ? data.y.value : this.y,
      scale: data.scale.present ? data.scale.value : this.scale,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorldItem(')
          ..write('artworkId: $artworkId, ')
          ..write('sceneId: $sceneId, ')
          ..write('x: $x, ')
          ..write('y: $y, ')
          ..write('scale: $scale')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(artworkId, sceneId, x, y, scale);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorldItem &&
          other.artworkId == this.artworkId &&
          other.sceneId == this.sceneId &&
          other.x == this.x &&
          other.y == this.y &&
          other.scale == this.scale);
}

class WorldItemsCompanion extends UpdateCompanion<WorldItem> {
  final Value<int> artworkId;
  final Value<String> sceneId;
  final Value<double> x;
  final Value<double> y;
  final Value<double> scale;
  const WorldItemsCompanion({
    this.artworkId = const Value.absent(),
    this.sceneId = const Value.absent(),
    this.x = const Value.absent(),
    this.y = const Value.absent(),
    this.scale = const Value.absent(),
  });
  WorldItemsCompanion.insert({
    this.artworkId = const Value.absent(),
    required String sceneId,
    required double x,
    required double y,
    this.scale = const Value.absent(),
  }) : sceneId = Value(sceneId),
       x = Value(x),
       y = Value(y);
  static Insertable<WorldItem> custom({
    Expression<int>? artworkId,
    Expression<String>? sceneId,
    Expression<double>? x,
    Expression<double>? y,
    Expression<double>? scale,
  }) {
    return RawValuesInsertable({
      if (artworkId != null) 'artwork_id': artworkId,
      if (sceneId != null) 'scene_id': sceneId,
      if (x != null) 'x': x,
      if (y != null) 'y': y,
      if (scale != null) 'scale': scale,
    });
  }

  WorldItemsCompanion copyWith({
    Value<int>? artworkId,
    Value<String>? sceneId,
    Value<double>? x,
    Value<double>? y,
    Value<double>? scale,
  }) {
    return WorldItemsCompanion(
      artworkId: artworkId ?? this.artworkId,
      sceneId: sceneId ?? this.sceneId,
      x: x ?? this.x,
      y: y ?? this.y,
      scale: scale ?? this.scale,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (artworkId.present) {
      map['artwork_id'] = Variable<int>(artworkId.value);
    }
    if (sceneId.present) {
      map['scene_id'] = Variable<String>(sceneId.value);
    }
    if (x.present) {
      map['x'] = Variable<double>(x.value);
    }
    if (y.present) {
      map['y'] = Variable<double>(y.value);
    }
    if (scale.present) {
      map['scale'] = Variable<double>(scale.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorldItemsCompanion(')
          ..write('artworkId: $artworkId, ')
          ..write('sceneId: $sceneId, ')
          ..write('x: $x, ')
          ..write('y: $y, ')
          ..write('scale: $scale')
          ..write(')'))
        .toString();
  }
}

class $ParentStatsTable extends ParentStats
    with TableInfo<$ParentStatsTable, ParentStat> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ParentStatsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES child_profiles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _secondsMeta = const VerificationMeta(
    'seconds',
  );
  @override
  late final GeneratedColumn<int> seconds = GeneratedColumn<int>(
    'seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lessonsDoneMeta = const VerificationMeta(
    'lessonsDone',
  );
  @override
  late final GeneratedColumn<int> lessonsDone = GeneratedColumn<int>(
    'lessons_done',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [profileId, date, seconds, lessonsDone];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'parent_stats';
  @override
  VerificationContext validateIntegrity(
    Insertable<ParentStat> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('seconds')) {
      context.handle(
        _secondsMeta,
        seconds.isAcceptableOrUnknown(data['seconds']!, _secondsMeta),
      );
    }
    if (data.containsKey('lessons_done')) {
      context.handle(
        _lessonsDoneMeta,
        lessonsDone.isAcceptableOrUnknown(
          data['lessons_done']!,
          _lessonsDoneMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {profileId, date};
  @override
  ParentStat map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ParentStat(
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}profile_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      seconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seconds'],
      )!,
      lessonsDone: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lessons_done'],
      )!,
    );
  }

  @override
  $ParentStatsTable createAlias(String alias) {
    return $ParentStatsTable(attachedDatabase, alias);
  }
}

class ParentStat extends DataClass implements Insertable<ParentStat> {
  final int profileId;

  /// Local date, `yyyy-mm-dd`.
  final String date;

  /// Time spent drawing along (player and trace mode).
  final int seconds;
  final int lessonsDone;
  const ParentStat({
    required this.profileId,
    required this.date,
    required this.seconds,
    required this.lessonsDone,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['profile_id'] = Variable<int>(profileId);
    map['date'] = Variable<String>(date);
    map['seconds'] = Variable<int>(seconds);
    map['lessons_done'] = Variable<int>(lessonsDone);
    return map;
  }

  ParentStatsCompanion toCompanion(bool nullToAbsent) {
    return ParentStatsCompanion(
      profileId: Value(profileId),
      date: Value(date),
      seconds: Value(seconds),
      lessonsDone: Value(lessonsDone),
    );
  }

  factory ParentStat.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ParentStat(
      profileId: serializer.fromJson<int>(json['profileId']),
      date: serializer.fromJson<String>(json['date']),
      seconds: serializer.fromJson<int>(json['seconds']),
      lessonsDone: serializer.fromJson<int>(json['lessonsDone']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'profileId': serializer.toJson<int>(profileId),
      'date': serializer.toJson<String>(date),
      'seconds': serializer.toJson<int>(seconds),
      'lessonsDone': serializer.toJson<int>(lessonsDone),
    };
  }

  ParentStat copyWith({
    int? profileId,
    String? date,
    int? seconds,
    int? lessonsDone,
  }) => ParentStat(
    profileId: profileId ?? this.profileId,
    date: date ?? this.date,
    seconds: seconds ?? this.seconds,
    lessonsDone: lessonsDone ?? this.lessonsDone,
  );
  ParentStat copyWithCompanion(ParentStatsCompanion data) {
    return ParentStat(
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      date: data.date.present ? data.date.value : this.date,
      seconds: data.seconds.present ? data.seconds.value : this.seconds,
      lessonsDone: data.lessonsDone.present
          ? data.lessonsDone.value
          : this.lessonsDone,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ParentStat(')
          ..write('profileId: $profileId, ')
          ..write('date: $date, ')
          ..write('seconds: $seconds, ')
          ..write('lessonsDone: $lessonsDone')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(profileId, date, seconds, lessonsDone);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ParentStat &&
          other.profileId == this.profileId &&
          other.date == this.date &&
          other.seconds == this.seconds &&
          other.lessonsDone == this.lessonsDone);
}

class ParentStatsCompanion extends UpdateCompanion<ParentStat> {
  final Value<int> profileId;
  final Value<String> date;
  final Value<int> seconds;
  final Value<int> lessonsDone;
  final Value<int> rowid;
  const ParentStatsCompanion({
    this.profileId = const Value.absent(),
    this.date = const Value.absent(),
    this.seconds = const Value.absent(),
    this.lessonsDone = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ParentStatsCompanion.insert({
    required int profileId,
    required String date,
    this.seconds = const Value.absent(),
    this.lessonsDone = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : profileId = Value(profileId),
       date = Value(date);
  static Insertable<ParentStat> custom({
    Expression<int>? profileId,
    Expression<String>? date,
    Expression<int>? seconds,
    Expression<int>? lessonsDone,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (profileId != null) 'profile_id': profileId,
      if (date != null) 'date': date,
      if (seconds != null) 'seconds': seconds,
      if (lessonsDone != null) 'lessons_done': lessonsDone,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ParentStatsCompanion copyWith({
    Value<int>? profileId,
    Value<String>? date,
    Value<int>? seconds,
    Value<int>? lessonsDone,
    Value<int>? rowid,
  }) {
    return ParentStatsCompanion(
      profileId: profileId ?? this.profileId,
      date: date ?? this.date,
      seconds: seconds ?? this.seconds,
      lessonsDone: lessonsDone ?? this.lessonsDone,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (seconds.present) {
      map['seconds'] = Variable<int>(seconds.value);
    }
    if (lessonsDone.present) {
      map['lessons_done'] = Variable<int>(lessonsDone.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ParentStatsCompanion(')
          ..write('profileId: $profileId, ')
          ..write('date: $date, ')
          ..write('seconds: $seconds, ')
          ..write('lessonsDone: $lessonsDone, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EntitlementsTable extends Entitlements
    with TableInfo<$EntitlementsTable, Entitlement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntitlementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<DateTime> expiresAt = GeneratedColumn<DateTime>(
    'expires_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastVerifiedAtMeta = const VerificationMeta(
    'lastVerifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastVerifiedAt =
      GeneratedColumn<DateTime>(
        'last_verified_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [
    productId,
    state,
    expiresAt,
    lastVerifiedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entitlements';
  @override
  VerificationContext validateIntegrity(
    Insertable<Entitlement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    }
    if (data.containsKey('last_verified_at')) {
      context.handle(
        _lastVerifiedAtMeta,
        lastVerifiedAt.isAcceptableOrUnknown(
          data['last_verified_at']!,
          _lastVerifiedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastVerifiedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {productId};
  @override
  Entitlement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Entitlement(
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expires_at'],
      ),
      lastVerifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_verified_at'],
      )!,
    );
  }

  @override
  $EntitlementsTable createAlias(String alias) {
    return $EntitlementsTable(attachedDatabase, alias);
  }
}

class Entitlement extends DataClass implements Insertable<Entitlement> {
  final String productId;

  /// `active` or `expired`.
  final String state;
  final DateTime? expiresAt;
  final DateTime lastVerifiedAt;
  const Entitlement({
    required this.productId,
    required this.state,
    this.expiresAt,
    required this.lastVerifiedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['product_id'] = Variable<String>(productId);
    map['state'] = Variable<String>(state);
    if (!nullToAbsent || expiresAt != null) {
      map['expires_at'] = Variable<DateTime>(expiresAt);
    }
    map['last_verified_at'] = Variable<DateTime>(lastVerifiedAt);
    return map;
  }

  EntitlementsCompanion toCompanion(bool nullToAbsent) {
    return EntitlementsCompanion(
      productId: Value(productId),
      state: Value(state),
      expiresAt: expiresAt == null && nullToAbsent
          ? const Value.absent()
          : Value(expiresAt),
      lastVerifiedAt: Value(lastVerifiedAt),
    );
  }

  factory Entitlement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Entitlement(
      productId: serializer.fromJson<String>(json['productId']),
      state: serializer.fromJson<String>(json['state']),
      expiresAt: serializer.fromJson<DateTime?>(json['expiresAt']),
      lastVerifiedAt: serializer.fromJson<DateTime>(json['lastVerifiedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'productId': serializer.toJson<String>(productId),
      'state': serializer.toJson<String>(state),
      'expiresAt': serializer.toJson<DateTime?>(expiresAt),
      'lastVerifiedAt': serializer.toJson<DateTime>(lastVerifiedAt),
    };
  }

  Entitlement copyWith({
    String? productId,
    String? state,
    Value<DateTime?> expiresAt = const Value.absent(),
    DateTime? lastVerifiedAt,
  }) => Entitlement(
    productId: productId ?? this.productId,
    state: state ?? this.state,
    expiresAt: expiresAt.present ? expiresAt.value : this.expiresAt,
    lastVerifiedAt: lastVerifiedAt ?? this.lastVerifiedAt,
  );
  Entitlement copyWithCompanion(EntitlementsCompanion data) {
    return Entitlement(
      productId: data.productId.present ? data.productId.value : this.productId,
      state: data.state.present ? data.state.value : this.state,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      lastVerifiedAt: data.lastVerifiedAt.present
          ? data.lastVerifiedAt.value
          : this.lastVerifiedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Entitlement(')
          ..write('productId: $productId, ')
          ..write('state: $state, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('lastVerifiedAt: $lastVerifiedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(productId, state, expiresAt, lastVerifiedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Entitlement &&
          other.productId == this.productId &&
          other.state == this.state &&
          other.expiresAt == this.expiresAt &&
          other.lastVerifiedAt == this.lastVerifiedAt);
}

class EntitlementsCompanion extends UpdateCompanion<Entitlement> {
  final Value<String> productId;
  final Value<String> state;
  final Value<DateTime?> expiresAt;
  final Value<DateTime> lastVerifiedAt;
  final Value<int> rowid;
  const EntitlementsCompanion({
    this.productId = const Value.absent(),
    this.state = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.lastVerifiedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EntitlementsCompanion.insert({
    required String productId,
    required String state,
    this.expiresAt = const Value.absent(),
    required DateTime lastVerifiedAt,
    this.rowid = const Value.absent(),
  }) : productId = Value(productId),
       state = Value(state),
       lastVerifiedAt = Value(lastVerifiedAt);
  static Insertable<Entitlement> custom({
    Expression<String>? productId,
    Expression<String>? state,
    Expression<DateTime>? expiresAt,
    Expression<DateTime>? lastVerifiedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (productId != null) 'product_id': productId,
      if (state != null) 'state': state,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (lastVerifiedAt != null) 'last_verified_at': lastVerifiedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EntitlementsCompanion copyWith({
    Value<String>? productId,
    Value<String>? state,
    Value<DateTime?>? expiresAt,
    Value<DateTime>? lastVerifiedAt,
    Value<int>? rowid,
  }) {
    return EntitlementsCompanion(
      productId: productId ?? this.productId,
      state: state ?? this.state,
      expiresAt: expiresAt ?? this.expiresAt,
      lastVerifiedAt: lastVerifiedAt ?? this.lastVerifiedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<DateTime>(expiresAt.value);
    }
    if (lastVerifiedAt.present) {
      map['last_verified_at'] = Variable<DateTime>(lastVerifiedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntitlementsCompanion(')
          ..write('productId: $productId, ')
          ..write('state: $state, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('lastVerifiedAt: $lastVerifiedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FreeLessonGrantsTable extends FreeLessonGrants
    with TableInfo<$FreeLessonGrantsTable, FreeLessonGrant> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FreeLessonGrantsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _weekKeyMeta = const VerificationMeta(
    'weekKey',
  );
  @override
  late final GeneratedColumn<String> weekKey = GeneratedColumn<String>(
    'week_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<String> lessonId = GeneratedColumn<String>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [weekKey, lessonId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'free_lesson_grants';
  @override
  VerificationContext validateIntegrity(
    Insertable<FreeLessonGrant> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('week_key')) {
      context.handle(
        _weekKeyMeta,
        weekKey.isAcceptableOrUnknown(data['week_key']!, _weekKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_weekKeyMeta);
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {weekKey};
  @override
  FreeLessonGrant map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FreeLessonGrant(
      weekKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}week_key'],
      )!,
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_id'],
      )!,
    );
  }

  @override
  $FreeLessonGrantsTable createAlias(String alias) {
    return $FreeLessonGrantsTable(attachedDatabase, alias);
  }
}

class FreeLessonGrant extends DataClass implements Insertable<FreeLessonGrant> {
  final String weekKey;
  final String lessonId;
  const FreeLessonGrant({required this.weekKey, required this.lessonId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['week_key'] = Variable<String>(weekKey);
    map['lesson_id'] = Variable<String>(lessonId);
    return map;
  }

  FreeLessonGrantsCompanion toCompanion(bool nullToAbsent) {
    return FreeLessonGrantsCompanion(
      weekKey: Value(weekKey),
      lessonId: Value(lessonId),
    );
  }

  factory FreeLessonGrant.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FreeLessonGrant(
      weekKey: serializer.fromJson<String>(json['weekKey']),
      lessonId: serializer.fromJson<String>(json['lessonId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'weekKey': serializer.toJson<String>(weekKey),
      'lessonId': serializer.toJson<String>(lessonId),
    };
  }

  FreeLessonGrant copyWith({String? weekKey, String? lessonId}) =>
      FreeLessonGrant(
        weekKey: weekKey ?? this.weekKey,
        lessonId: lessonId ?? this.lessonId,
      );
  FreeLessonGrant copyWithCompanion(FreeLessonGrantsCompanion data) {
    return FreeLessonGrant(
      weekKey: data.weekKey.present ? data.weekKey.value : this.weekKey,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FreeLessonGrant(')
          ..write('weekKey: $weekKey, ')
          ..write('lessonId: $lessonId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(weekKey, lessonId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FreeLessonGrant &&
          other.weekKey == this.weekKey &&
          other.lessonId == this.lessonId);
}

class FreeLessonGrantsCompanion extends UpdateCompanion<FreeLessonGrant> {
  final Value<String> weekKey;
  final Value<String> lessonId;
  final Value<int> rowid;
  const FreeLessonGrantsCompanion({
    this.weekKey = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FreeLessonGrantsCompanion.insert({
    required String weekKey,
    required String lessonId,
    this.rowid = const Value.absent(),
  }) : weekKey = Value(weekKey),
       lessonId = Value(lessonId);
  static Insertable<FreeLessonGrant> custom({
    Expression<String>? weekKey,
    Expression<String>? lessonId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (weekKey != null) 'week_key': weekKey,
      if (lessonId != null) 'lesson_id': lessonId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FreeLessonGrantsCompanion copyWith({
    Value<String>? weekKey,
    Value<String>? lessonId,
    Value<int>? rowid,
  }) {
    return FreeLessonGrantsCompanion(
      weekKey: weekKey ?? this.weekKey,
      lessonId: lessonId ?? this.lessonId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (weekKey.present) {
      map['week_key'] = Variable<String>(weekKey.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<String>(lessonId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FreeLessonGrantsCompanion(')
          ..write('weekKey: $weekKey, ')
          ..write('lessonId: $lessonId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyQuestsTable extends DailyQuests
    with TableInfo<$DailyQuestsTable, DailyQuest> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyQuestsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES child_profiles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<String> lessonId = GeneratedColumn<String>(
    'lesson_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _artworkIdMeta = const VerificationMeta(
    'artworkId',
  );
  @override
  late final GeneratedColumn<int> artworkId = GeneratedColumn<int>(
    'artwork_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [profileId, day, lessonId, artworkId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_quests';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyQuest> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    }
    if (data.containsKey('artwork_id')) {
      context.handle(
        _artworkIdMeta,
        artworkId.isAcceptableOrUnknown(data['artwork_id']!, _artworkIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {profileId, day};
  @override
  DailyQuest map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyQuest(
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}profile_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_id'],
      ),
      artworkId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}artwork_id'],
      ),
    );
  }

  @override
  $DailyQuestsTable createAlias(String alias) {
    return $DailyQuestsTable(attachedDatabase, alias);
  }
}

class DailyQuest extends DataClass implements Insertable<DailyQuest> {
  final int profileId;

  /// Local date, `yyyy-mm-dd`.
  final String day;

  /// The lesson to draw; `null`: a drawing of the child's own.
  final String? lessonId;

  /// The drawing that came alive and so completed the task.
  final int? artworkId;
  const DailyQuest({
    required this.profileId,
    required this.day,
    this.lessonId,
    this.artworkId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['profile_id'] = Variable<int>(profileId);
    map['day'] = Variable<String>(day);
    if (!nullToAbsent || lessonId != null) {
      map['lesson_id'] = Variable<String>(lessonId);
    }
    if (!nullToAbsent || artworkId != null) {
      map['artwork_id'] = Variable<int>(artworkId);
    }
    return map;
  }

  DailyQuestsCompanion toCompanion(bool nullToAbsent) {
    return DailyQuestsCompanion(
      profileId: Value(profileId),
      day: Value(day),
      lessonId: lessonId == null && nullToAbsent
          ? const Value.absent()
          : Value(lessonId),
      artworkId: artworkId == null && nullToAbsent
          ? const Value.absent()
          : Value(artworkId),
    );
  }

  factory DailyQuest.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyQuest(
      profileId: serializer.fromJson<int>(json['profileId']),
      day: serializer.fromJson<String>(json['day']),
      lessonId: serializer.fromJson<String?>(json['lessonId']),
      artworkId: serializer.fromJson<int?>(json['artworkId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'profileId': serializer.toJson<int>(profileId),
      'day': serializer.toJson<String>(day),
      'lessonId': serializer.toJson<String?>(lessonId),
      'artworkId': serializer.toJson<int?>(artworkId),
    };
  }

  DailyQuest copyWith({
    int? profileId,
    String? day,
    Value<String?> lessonId = const Value.absent(),
    Value<int?> artworkId = const Value.absent(),
  }) => DailyQuest(
    profileId: profileId ?? this.profileId,
    day: day ?? this.day,
    lessonId: lessonId.present ? lessonId.value : this.lessonId,
    artworkId: artworkId.present ? artworkId.value : this.artworkId,
  );
  DailyQuest copyWithCompanion(DailyQuestsCompanion data) {
    return DailyQuest(
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      day: data.day.present ? data.day.value : this.day,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      artworkId: data.artworkId.present ? data.artworkId.value : this.artworkId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyQuest(')
          ..write('profileId: $profileId, ')
          ..write('day: $day, ')
          ..write('lessonId: $lessonId, ')
          ..write('artworkId: $artworkId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(profileId, day, lessonId, artworkId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyQuest &&
          other.profileId == this.profileId &&
          other.day == this.day &&
          other.lessonId == this.lessonId &&
          other.artworkId == this.artworkId);
}

class DailyQuestsCompanion extends UpdateCompanion<DailyQuest> {
  final Value<int> profileId;
  final Value<String> day;
  final Value<String?> lessonId;
  final Value<int?> artworkId;
  final Value<int> rowid;
  const DailyQuestsCompanion({
    this.profileId = const Value.absent(),
    this.day = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.artworkId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyQuestsCompanion.insert({
    required int profileId,
    required String day,
    this.lessonId = const Value.absent(),
    this.artworkId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : profileId = Value(profileId),
       day = Value(day);
  static Insertable<DailyQuest> custom({
    Expression<int>? profileId,
    Expression<String>? day,
    Expression<String>? lessonId,
    Expression<int>? artworkId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (profileId != null) 'profile_id': profileId,
      if (day != null) 'day': day,
      if (lessonId != null) 'lesson_id': lessonId,
      if (artworkId != null) 'artwork_id': artworkId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyQuestsCompanion copyWith({
    Value<int>? profileId,
    Value<String>? day,
    Value<String?>? lessonId,
    Value<int?>? artworkId,
    Value<int>? rowid,
  }) {
    return DailyQuestsCompanion(
      profileId: profileId ?? this.profileId,
      day: day ?? this.day,
      lessonId: lessonId ?? this.lessonId,
      artworkId: artworkId ?? this.artworkId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<String>(lessonId.value);
    }
    if (artworkId.present) {
      map['artwork_id'] = Variable<int>(artworkId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyQuestsCompanion(')
          ..write('profileId: $profileId, ')
          ..write('day: $day, ')
          ..write('lessonId: $lessonId, ')
          ..write('artworkId: $artworkId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EarnedBadgesTable extends EarnedBadges
    with TableInfo<$EarnedBadgesTable, EarnedBadge> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EarnedBadgesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES child_profiles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _badgeIdMeta = const VerificationMeta(
    'badgeId',
  );
  @override
  late final GeneratedColumn<String> badgeId = GeneratedColumn<String>(
    'badge_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _artworkIdMeta = const VerificationMeta(
    'artworkId',
  );
  @override
  late final GeneratedColumn<int> artworkId = GeneratedColumn<int>(
    'artwork_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _earnedAtMeta = const VerificationMeta(
    'earnedAt',
  );
  @override
  late final GeneratedColumn<DateTime> earnedAt = GeneratedColumn<DateTime>(
    'earned_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    profileId,
    badgeId,
    artworkId,
    earnedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'earned_badges';
  @override
  VerificationContext validateIntegrity(
    Insertable<EarnedBadge> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('badge_id')) {
      context.handle(
        _badgeIdMeta,
        badgeId.isAcceptableOrUnknown(data['badge_id']!, _badgeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_badgeIdMeta);
    }
    if (data.containsKey('artwork_id')) {
      context.handle(
        _artworkIdMeta,
        artworkId.isAcceptableOrUnknown(data['artwork_id']!, _artworkIdMeta),
      );
    }
    if (data.containsKey('earned_at')) {
      context.handle(
        _earnedAtMeta,
        earnedAt.isAcceptableOrUnknown(data['earned_at']!, _earnedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_earnedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {profileId, badgeId};
  @override
  EarnedBadge map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EarnedBadge(
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}profile_id'],
      )!,
      badgeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}badge_id'],
      )!,
      artworkId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}artwork_id'],
      ),
      earnedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}earned_at'],
      )!,
    );
  }

  @override
  $EarnedBadgesTable createAlias(String alias) {
    return $EarnedBadgesTable(attachedDatabase, alias);
  }
}

class EarnedBadge extends DataClass implements Insertable<EarnedBadge> {
  final int profileId;
  final String badgeId;
  final int? artworkId;
  final DateTime earnedAt;
  const EarnedBadge({
    required this.profileId,
    required this.badgeId,
    this.artworkId,
    required this.earnedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['profile_id'] = Variable<int>(profileId);
    map['badge_id'] = Variable<String>(badgeId);
    if (!nullToAbsent || artworkId != null) {
      map['artwork_id'] = Variable<int>(artworkId);
    }
    map['earned_at'] = Variable<DateTime>(earnedAt);
    return map;
  }

  EarnedBadgesCompanion toCompanion(bool nullToAbsent) {
    return EarnedBadgesCompanion(
      profileId: Value(profileId),
      badgeId: Value(badgeId),
      artworkId: artworkId == null && nullToAbsent
          ? const Value.absent()
          : Value(artworkId),
      earnedAt: Value(earnedAt),
    );
  }

  factory EarnedBadge.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EarnedBadge(
      profileId: serializer.fromJson<int>(json['profileId']),
      badgeId: serializer.fromJson<String>(json['badgeId']),
      artworkId: serializer.fromJson<int?>(json['artworkId']),
      earnedAt: serializer.fromJson<DateTime>(json['earnedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'profileId': serializer.toJson<int>(profileId),
      'badgeId': serializer.toJson<String>(badgeId),
      'artworkId': serializer.toJson<int?>(artworkId),
      'earnedAt': serializer.toJson<DateTime>(earnedAt),
    };
  }

  EarnedBadge copyWith({
    int? profileId,
    String? badgeId,
    Value<int?> artworkId = const Value.absent(),
    DateTime? earnedAt,
  }) => EarnedBadge(
    profileId: profileId ?? this.profileId,
    badgeId: badgeId ?? this.badgeId,
    artworkId: artworkId.present ? artworkId.value : this.artworkId,
    earnedAt: earnedAt ?? this.earnedAt,
  );
  EarnedBadge copyWithCompanion(EarnedBadgesCompanion data) {
    return EarnedBadge(
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      badgeId: data.badgeId.present ? data.badgeId.value : this.badgeId,
      artworkId: data.artworkId.present ? data.artworkId.value : this.artworkId,
      earnedAt: data.earnedAt.present ? data.earnedAt.value : this.earnedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EarnedBadge(')
          ..write('profileId: $profileId, ')
          ..write('badgeId: $badgeId, ')
          ..write('artworkId: $artworkId, ')
          ..write('earnedAt: $earnedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(profileId, badgeId, artworkId, earnedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EarnedBadge &&
          other.profileId == this.profileId &&
          other.badgeId == this.badgeId &&
          other.artworkId == this.artworkId &&
          other.earnedAt == this.earnedAt);
}

class EarnedBadgesCompanion extends UpdateCompanion<EarnedBadge> {
  final Value<int> profileId;
  final Value<String> badgeId;
  final Value<int?> artworkId;
  final Value<DateTime> earnedAt;
  final Value<int> rowid;
  const EarnedBadgesCompanion({
    this.profileId = const Value.absent(),
    this.badgeId = const Value.absent(),
    this.artworkId = const Value.absent(),
    this.earnedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EarnedBadgesCompanion.insert({
    required int profileId,
    required String badgeId,
    this.artworkId = const Value.absent(),
    required DateTime earnedAt,
    this.rowid = const Value.absent(),
  }) : profileId = Value(profileId),
       badgeId = Value(badgeId),
       earnedAt = Value(earnedAt);
  static Insertable<EarnedBadge> custom({
    Expression<int>? profileId,
    Expression<String>? badgeId,
    Expression<int>? artworkId,
    Expression<DateTime>? earnedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (profileId != null) 'profile_id': profileId,
      if (badgeId != null) 'badge_id': badgeId,
      if (artworkId != null) 'artwork_id': artworkId,
      if (earnedAt != null) 'earned_at': earnedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EarnedBadgesCompanion copyWith({
    Value<int>? profileId,
    Value<String>? badgeId,
    Value<int?>? artworkId,
    Value<DateTime>? earnedAt,
    Value<int>? rowid,
  }) {
    return EarnedBadgesCompanion(
      profileId: profileId ?? this.profileId,
      badgeId: badgeId ?? this.badgeId,
      artworkId: artworkId ?? this.artworkId,
      earnedAt: earnedAt ?? this.earnedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (badgeId.present) {
      map['badge_id'] = Variable<String>(badgeId.value);
    }
    if (artworkId.present) {
      map['artwork_id'] = Variable<int>(artworkId.value);
    }
    if (earnedAt.present) {
      map['earned_at'] = Variable<DateTime>(earnedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EarnedBadgesCompanion(')
          ..write('profileId: $profileId, ')
          ..write('badgeId: $badgeId, ')
          ..write('artworkId: $artworkId, ')
          ..write('earnedAt: $earnedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  late final $ChildProfilesTable childProfiles = $ChildProfilesTable(this);
  late final $LessonProgressEntriesTable lessonProgressEntries =
      $LessonProgressEntriesTable(this);
  late final $ArtworksTable artworks = $ArtworksTable(this);
  late final $AppSettingsEntriesTable appSettingsEntries =
      $AppSettingsEntriesTable(this);
  late final $WorldItemsTable worldItems = $WorldItemsTable(this);
  late final $ParentStatsTable parentStats = $ParentStatsTable(this);
  late final $EntitlementsTable entitlements = $EntitlementsTable(this);
  late final $FreeLessonGrantsTable freeLessonGrants = $FreeLessonGrantsTable(
    this,
  );
  late final $DailyQuestsTable dailyQuests = $DailyQuestsTable(this);
  late final $EarnedBadgesTable earnedBadges = $EarnedBadgesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    childProfiles,
    lessonProgressEntries,
    artworks,
    appSettingsEntries,
    worldItems,
    parentStats,
    entitlements,
    freeLessonGrants,
    dailyQuests,
    earnedBadges,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'child_profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('lesson_progress_entries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'child_profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('artworks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'artworks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('world_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'child_profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('parent_stats', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'child_profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('daily_quests', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'child_profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('earned_badges', kind: UpdateKind.delete)],
    ),
  ]);
}
