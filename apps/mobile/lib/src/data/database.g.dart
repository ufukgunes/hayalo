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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    locale,
    soundOn,
    notificationsOn,
    onboardingDone,
    cameraExplained,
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
  const AppSettings({
    required this.id,
    this.locale,
    required this.soundOn,
    required this.notificationsOn,
    required this.onboardingDone,
    required this.cameraExplained,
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
    };
  }

  AppSettings copyWith({
    int? id,
    Value<String?> locale = const Value.absent(),
    bool? soundOn,
    bool? notificationsOn,
    bool? onboardingDone,
    bool? cameraExplained,
  }) => AppSettings(
    id: id ?? this.id,
    locale: locale.present ? locale.value : this.locale,
    soundOn: soundOn ?? this.soundOn,
    notificationsOn: notificationsOn ?? this.notificationsOn,
    onboardingDone: onboardingDone ?? this.onboardingDone,
    cameraExplained: cameraExplained ?? this.cameraExplained,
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
          ..write('cameraExplained: $cameraExplained')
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
          other.cameraExplained == this.cameraExplained);
}

class AppSettingsEntriesCompanion extends UpdateCompanion<AppSettings> {
  final Value<int> id;
  final Value<String?> locale;
  final Value<bool> soundOn;
  final Value<bool> notificationsOn;
  final Value<bool> onboardingDone;
  final Value<bool> cameraExplained;
  const AppSettingsEntriesCompanion({
    this.id = const Value.absent(),
    this.locale = const Value.absent(),
    this.soundOn = const Value.absent(),
    this.notificationsOn = const Value.absent(),
    this.onboardingDone = const Value.absent(),
    this.cameraExplained = const Value.absent(),
  });
  AppSettingsEntriesCompanion.insert({
    this.id = const Value.absent(),
    this.locale = const Value.absent(),
    this.soundOn = const Value.absent(),
    this.notificationsOn = const Value.absent(),
    this.onboardingDone = const Value.absent(),
    this.cameraExplained = const Value.absent(),
  });
  static Insertable<AppSettings> custom({
    Expression<int>? id,
    Expression<String>? locale,
    Expression<bool>? soundOn,
    Expression<bool>? notificationsOn,
    Expression<bool>? onboardingDone,
    Expression<bool>? cameraExplained,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (locale != null) 'locale': locale,
      if (soundOn != null) 'sound_on': soundOn,
      if (notificationsOn != null) 'notifications_on': notificationsOn,
      if (onboardingDone != null) 'onboarding_done': onboardingDone,
      if (cameraExplained != null) 'camera_explained': cameraExplained,
    });
  }

  AppSettingsEntriesCompanion copyWith({
    Value<int>? id,
    Value<String?>? locale,
    Value<bool>? soundOn,
    Value<bool>? notificationsOn,
    Value<bool>? onboardingDone,
    Value<bool>? cameraExplained,
  }) {
    return AppSettingsEntriesCompanion(
      id: id ?? this.id,
      locale: locale ?? this.locale,
      soundOn: soundOn ?? this.soundOn,
      notificationsOn: notificationsOn ?? this.notificationsOn,
      onboardingDone: onboardingDone ?? this.onboardingDone,
      cameraExplained: cameraExplained ?? this.cameraExplained,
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
          ..write('cameraExplained: $cameraExplained')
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
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    childProfiles,
    lessonProgressEntries,
    artworks,
    appSettingsEntries,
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
  ]);
}
