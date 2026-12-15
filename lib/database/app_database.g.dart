// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UsersTable extends Users with TableInfo<$UsersTable, User> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _usernameMeta = const VerificationMeta(
    'username',
  );
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
    'username',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _passwordHashMeta = const VerificationMeta(
    'passwordHash',
  );
  @override
  late final GeneratedColumn<String> passwordHash = GeneratedColumn<String>(
    'password_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fullNameMeta = const VerificationMeta(
    'fullName',
  );
  @override
  late final GeneratedColumn<String> fullName = GeneratedColumn<String>(
    'full_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    username,
    passwordHash,
    fullName,
    role,
    active,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users';
  @override
  VerificationContext validateIntegrity(
    Insertable<User> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('username')) {
      context.handle(
        _usernameMeta,
        username.isAcceptableOrUnknown(data['username']!, _usernameMeta),
      );
    } else if (isInserting) {
      context.missing(_usernameMeta);
    }
    if (data.containsKey('password_hash')) {
      context.handle(
        _passwordHashMeta,
        passwordHash.isAcceptableOrUnknown(
          data['password_hash']!,
          _passwordHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_passwordHashMeta);
    }
    if (data.containsKey('full_name')) {
      context.handle(
        _fullNameMeta,
        fullName.isAcceptableOrUnknown(data['full_name']!, _fullNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fullNameMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  User map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return User(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username'],
      )!,
      passwordHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}password_hash'],
      )!,
      fullName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}full_name'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $UsersTable createAlias(String alias) {
    return $UsersTable(attachedDatabase, alias);
  }
}

class User extends DataClass implements Insertable<User> {
  final int id;
  final String username;
  final String passwordHash;
  final String fullName;

  /// ADMIN / GERANT / CAISSIER
  final String role;
  final bool active;
  final DateTime createdAt;
  const User({
    required this.id,
    required this.username,
    required this.passwordHash,
    required this.fullName,
    required this.role,
    required this.active,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['username'] = Variable<String>(username);
    map['password_hash'] = Variable<String>(passwordHash);
    map['full_name'] = Variable<String>(fullName);
    map['role'] = Variable<String>(role);
    map['active'] = Variable<bool>(active);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  UsersCompanion toCompanion(bool nullToAbsent) {
    return UsersCompanion(
      id: Value(id),
      username: Value(username),
      passwordHash: Value(passwordHash),
      fullName: Value(fullName),
      role: Value(role),
      active: Value(active),
      createdAt: Value(createdAt),
    );
  }

  factory User.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return User(
      id: serializer.fromJson<int>(json['id']),
      username: serializer.fromJson<String>(json['username']),
      passwordHash: serializer.fromJson<String>(json['passwordHash']),
      fullName: serializer.fromJson<String>(json['fullName']),
      role: serializer.fromJson<String>(json['role']),
      active: serializer.fromJson<bool>(json['active']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'username': serializer.toJson<String>(username),
      'passwordHash': serializer.toJson<String>(passwordHash),
      'fullName': serializer.toJson<String>(fullName),
      'role': serializer.toJson<String>(role),
      'active': serializer.toJson<bool>(active),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  User copyWith({
    int? id,
    String? username,
    String? passwordHash,
    String? fullName,
    String? role,
    bool? active,
    DateTime? createdAt,
  }) => User(
    id: id ?? this.id,
    username: username ?? this.username,
    passwordHash: passwordHash ?? this.passwordHash,
    fullName: fullName ?? this.fullName,
    role: role ?? this.role,
    active: active ?? this.active,
    createdAt: createdAt ?? this.createdAt,
  );
  User copyWithCompanion(UsersCompanion data) {
    return User(
      id: data.id.present ? data.id.value : this.id,
      username: data.username.present ? data.username.value : this.username,
      passwordHash: data.passwordHash.present
          ? data.passwordHash.value
          : this.passwordHash,
      fullName: data.fullName.present ? data.fullName.value : this.fullName,
      role: data.role.present ? data.role.value : this.role,
      active: data.active.present ? data.active.value : this.active,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('User(')
          ..write('id: $id, ')
          ..write('username: $username, ')
          ..write('passwordHash: $passwordHash, ')
          ..write('fullName: $fullName, ')
          ..write('role: $role, ')
          ..write('active: $active, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    username,
    passwordHash,
    fullName,
    role,
    active,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is User &&
          other.id == this.id &&
          other.username == this.username &&
          other.passwordHash == this.passwordHash &&
          other.fullName == this.fullName &&
          other.role == this.role &&
          other.active == this.active &&
          other.createdAt == this.createdAt);
}

class UsersCompanion extends UpdateCompanion<User> {
  final Value<int> id;
  final Value<String> username;
  final Value<String> passwordHash;
  final Value<String> fullName;
  final Value<String> role;
  final Value<bool> active;
  final Value<DateTime> createdAt;
  const UsersCompanion({
    this.id = const Value.absent(),
    this.username = const Value.absent(),
    this.passwordHash = const Value.absent(),
    this.fullName = const Value.absent(),
    this.role = const Value.absent(),
    this.active = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  UsersCompanion.insert({
    this.id = const Value.absent(),
    required String username,
    required String passwordHash,
    required String fullName,
    required String role,
    this.active = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : username = Value(username),
       passwordHash = Value(passwordHash),
       fullName = Value(fullName),
       role = Value(role);
  static Insertable<User> custom({
    Expression<int>? id,
    Expression<String>? username,
    Expression<String>? passwordHash,
    Expression<String>? fullName,
    Expression<String>? role,
    Expression<bool>? active,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (username != null) 'username': username,
      if (passwordHash != null) 'password_hash': passwordHash,
      if (fullName != null) 'full_name': fullName,
      if (role != null) 'role': role,
      if (active != null) 'active': active,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  UsersCompanion copyWith({
    Value<int>? id,
    Value<String>? username,
    Value<String>? passwordHash,
    Value<String>? fullName,
    Value<String>? role,
    Value<bool>? active,
    Value<DateTime>? createdAt,
  }) {
    return UsersCompanion(
      id: id ?? this.id,
      username: username ?? this.username,
      passwordHash: passwordHash ?? this.passwordHash,
      fullName: fullName ?? this.fullName,
      role: role ?? this.role,
      active: active ?? this.active,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (passwordHash.present) {
      map['password_hash'] = Variable<String>(passwordHash.value);
    }
    if (fullName.present) {
      map['full_name'] = Variable<String>(fullName.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersCompanion(')
          ..write('id: $id, ')
          ..write('username: $username, ')
          ..write('passwordHash: $passwordHash, ')
          ..write('fullName: $fullName, ')
          ..write('role: $role, ')
          ..write('active: $active, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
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
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      ),
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String? value;
  const Setting({required this.key, this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    if (!nullToAbsent || value != null) {
      map['value'] = Variable<String>(value);
    }
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(
      key: Value(key),
      value: value == null && nullToAbsent
          ? const Value.absent()
          : Value(value),
    );
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String?>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String?>(value),
    };
  }

  Setting copyWith({
    String? key,
    Value<String?> value = const Value.absent(),
  }) => Setting(
    key: key ?? this.key,
    value: value.present ? value.value : this.value,
  );
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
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
      (other is Setting && other.key == this.key && other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String?> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : key = Value(key);
  static Insertable<Setting> custom({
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

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String?>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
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
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TaxBracketsTable extends TaxBrackets
    with TableInfo<$TaxBracketsTable, TaxBracket> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TaxBracketsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minAmountMeta = const VerificationMeta(
    'minAmount',
  );
  @override
  late final GeneratedColumn<int> minAmount = GeneratedColumn<int>(
    'min_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _maxAmountMeta = const VerificationMeta(
    'maxAmount',
  );
  @override
  late final GeneratedColumn<int> maxAmount = GeneratedColumn<int>(
    'max_amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rateMeta = const VerificationMeta('rate');
  @override
  late final GeneratedColumn<double> rate = GeneratedColumn<double>(
    'rate',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, type, minAmount, maxAmount, rate];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tax_brackets';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaxBracket> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('min_amount')) {
      context.handle(
        _minAmountMeta,
        minAmount.isAcceptableOrUnknown(data['min_amount']!, _minAmountMeta),
      );
    } else if (isInserting) {
      context.missing(_minAmountMeta);
    }
    if (data.containsKey('max_amount')) {
      context.handle(
        _maxAmountMeta,
        maxAmount.isAcceptableOrUnknown(data['max_amount']!, _maxAmountMeta),
      );
    }
    if (data.containsKey('rate')) {
      context.handle(
        _rateMeta,
        rate.isAcceptableOrUnknown(data['rate']!, _rateMeta),
      );
    } else if (isInserting) {
      context.missing(_rateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TaxBracket map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaxBracket(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      minAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}min_amount'],
      )!,
      maxAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_amount'],
      ),
      rate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rate'],
      )!,
    );
  }

  @override
  $TaxBracketsTable createAlias(String alias) {
    return $TaxBracketsTable(attachedDatabase, alias);
  }
}

class TaxBracket extends DataClass implements Insertable<TaxBracket> {
  final int id;
  final String type;
  final int minAmount;
  final int? maxAmount;
  final double rate;
  const TaxBracket({
    required this.id,
    required this.type,
    required this.minAmount,
    this.maxAmount,
    required this.rate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['type'] = Variable<String>(type);
    map['min_amount'] = Variable<int>(minAmount);
    if (!nullToAbsent || maxAmount != null) {
      map['max_amount'] = Variable<int>(maxAmount);
    }
    map['rate'] = Variable<double>(rate);
    return map;
  }

  TaxBracketsCompanion toCompanion(bool nullToAbsent) {
    return TaxBracketsCompanion(
      id: Value(id),
      type: Value(type),
      minAmount: Value(minAmount),
      maxAmount: maxAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(maxAmount),
      rate: Value(rate),
    );
  }

  factory TaxBracket.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaxBracket(
      id: serializer.fromJson<int>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      minAmount: serializer.fromJson<int>(json['minAmount']),
      maxAmount: serializer.fromJson<int?>(json['maxAmount']),
      rate: serializer.fromJson<double>(json['rate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'type': serializer.toJson<String>(type),
      'minAmount': serializer.toJson<int>(minAmount),
      'maxAmount': serializer.toJson<int?>(maxAmount),
      'rate': serializer.toJson<double>(rate),
    };
  }

  TaxBracket copyWith({
    int? id,
    String? type,
    int? minAmount,
    Value<int?> maxAmount = const Value.absent(),
    double? rate,
  }) => TaxBracket(
    id: id ?? this.id,
    type: type ?? this.type,
    minAmount: minAmount ?? this.minAmount,
    maxAmount: maxAmount.present ? maxAmount.value : this.maxAmount,
    rate: rate ?? this.rate,
  );
  TaxBracket copyWithCompanion(TaxBracketsCompanion data) {
    return TaxBracket(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      minAmount: data.minAmount.present ? data.minAmount.value : this.minAmount,
      maxAmount: data.maxAmount.present ? data.maxAmount.value : this.maxAmount,
      rate: data.rate.present ? data.rate.value : this.rate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaxBracket(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('minAmount: $minAmount, ')
          ..write('maxAmount: $maxAmount, ')
          ..write('rate: $rate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, type, minAmount, maxAmount, rate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaxBracket &&
          other.id == this.id &&
          other.type == this.type &&
          other.minAmount == this.minAmount &&
          other.maxAmount == this.maxAmount &&
          other.rate == this.rate);
}

class TaxBracketsCompanion extends UpdateCompanion<TaxBracket> {
  final Value<int> id;
  final Value<String> type;
  final Value<int> minAmount;
  final Value<int?> maxAmount;
  final Value<double> rate;
  const TaxBracketsCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.minAmount = const Value.absent(),
    this.maxAmount = const Value.absent(),
    this.rate = const Value.absent(),
  });
  TaxBracketsCompanion.insert({
    this.id = const Value.absent(),
    required String type,
    required int minAmount,
    this.maxAmount = const Value.absent(),
    required double rate,
  }) : type = Value(type),
       minAmount = Value(minAmount),
       rate = Value(rate);
  static Insertable<TaxBracket> custom({
    Expression<int>? id,
    Expression<String>? type,
    Expression<int>? minAmount,
    Expression<int>? maxAmount,
    Expression<double>? rate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (minAmount != null) 'min_amount': minAmount,
      if (maxAmount != null) 'max_amount': maxAmount,
      if (rate != null) 'rate': rate,
    });
  }

  TaxBracketsCompanion copyWith({
    Value<int>? id,
    Value<String>? type,
    Value<int>? minAmount,
    Value<int?>? maxAmount,
    Value<double>? rate,
  }) {
    return TaxBracketsCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      minAmount: minAmount ?? this.minAmount,
      maxAmount: maxAmount ?? this.maxAmount,
      rate: rate ?? this.rate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (minAmount.present) {
      map['min_amount'] = Variable<int>(minAmount.value);
    }
    if (maxAmount.present) {
      map['max_amount'] = Variable<int>(maxAmount.value);
    }
    if (rate.present) {
      map['rate'] = Variable<double>(rate.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TaxBracketsCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('minAmount: $minAmount, ')
          ..write('maxAmount: $maxAmount, ')
          ..write('rate: $rate')
          ..write(')'))
        .toString();
  }
}

class $EleveursTable extends Eleveurs with TableInfo<$EleveursTable, Eleveur> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EleveursTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
    'nom',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prenomMeta = const VerificationMeta('prenom');
  @override
  late final GeneratedColumn<String> prenom = GeneratedColumn<String>(
    'prenom',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _carteFellahMeta = const VerificationMeta(
    'carteFellah',
  );
  @override
  late final GeneratedColumn<String> carteFellah = GeneratedColumn<String>(
    'carte_fellah',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nifMeta = const VerificationMeta('nif');
  @override
  late final GeneratedColumn<String> nif = GeneratedColumn<String>(
    'nif',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _articleMeta = const VerificationMeta(
    'article',
  );
  @override
  late final GeneratedColumn<String> article = GeneratedColumn<String>(
    'article',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _telephoneMeta = const VerificationMeta(
    'telephone',
  );
  @override
  late final GeneratedColumn<String> telephone = GeneratedColumn<String>(
    'telephone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _adresseMeta = const VerificationMeta(
    'adresse',
  );
  @override
  late final GeneratedColumn<String> adresse = GeneratedColumn<String>(
    'adresse',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _ribMeta = const VerificationMeta('rib');
  @override
  late final GeneratedColumn<String> rib = GeneratedColumn<String>(
    'rib',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _compteTypeMeta = const VerificationMeta(
    'compteType',
  );
  @override
  late final GeneratedColumn<String> compteType = GeneratedColumn<String>(
    'compte_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    code,
    nom,
    prenom,
    carteFellah,
    nif,
    article,
    telephone,
    adresse,
    active,
    rib,
    compteType,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'eleveurs';
  @override
  VerificationContext validateIntegrity(
    Insertable<Eleveur> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('nom')) {
      context.handle(
        _nomMeta,
        nom.isAcceptableOrUnknown(data['nom']!, _nomMeta),
      );
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    if (data.containsKey('prenom')) {
      context.handle(
        _prenomMeta,
        prenom.isAcceptableOrUnknown(data['prenom']!, _prenomMeta),
      );
    }
    if (data.containsKey('carte_fellah')) {
      context.handle(
        _carteFellahMeta,
        carteFellah.isAcceptableOrUnknown(
          data['carte_fellah']!,
          _carteFellahMeta,
        ),
      );
    }
    if (data.containsKey('nif')) {
      context.handle(
        _nifMeta,
        nif.isAcceptableOrUnknown(data['nif']!, _nifMeta),
      );
    }
    if (data.containsKey('article')) {
      context.handle(
        _articleMeta,
        article.isAcceptableOrUnknown(data['article']!, _articleMeta),
      );
    }
    if (data.containsKey('telephone')) {
      context.handle(
        _telephoneMeta,
        telephone.isAcceptableOrUnknown(data['telephone']!, _telephoneMeta),
      );
    }
    if (data.containsKey('adresse')) {
      context.handle(
        _adresseMeta,
        adresse.isAcceptableOrUnknown(data['adresse']!, _adresseMeta),
      );
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    if (data.containsKey('rib')) {
      context.handle(
        _ribMeta,
        rib.isAcceptableOrUnknown(data['rib']!, _ribMeta),
      );
    }
    if (data.containsKey('compte_type')) {
      context.handle(
        _compteTypeMeta,
        compteType.isAcceptableOrUnknown(data['compte_type']!, _compteTypeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Eleveur map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Eleveur(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      nom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom'],
      )!,
      prenom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prenom'],
      ),
      carteFellah: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}carte_fellah'],
      ),
      nif: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nif'],
      ),
      article: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}article'],
      ),
      telephone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}telephone'],
      ),
      adresse: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}adresse'],
      ),
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
      rib: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rib'],
      ),
      compteType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}compte_type'],
      ),
    );
  }

  @override
  $EleveursTable createAlias(String alias) {
    return $EleveursTable(attachedDatabase, alias);
  }
}

class Eleveur extends DataClass implements Insertable<Eleveur> {
  final int id;
  final String code;
  final String nom;
  final String? prenom;
  final String? carteFellah;
  final String? nif;
  final String? article;
  final String? telephone;
  final String? adresse;
  final bool active;

  /// Bank/postal account for CPA bank transfer payments (added in schema
  /// v2). Exactly 20 numeric digits when present — see
  /// `core/calculations/rib.dart`. Stored as text, never as an int, so
  /// leading zeros are preserved. Nullable: existing breeders are not
  /// required to have one, and it only becomes mandatory at the point
  /// they're selected for a bank transfer export.
  final String? rib;

  /// 'CCP' or 'CPA' (bank vs. postal account) — null means not yet set,
  /// same as [rib]. A free column rather than an enum type: Drift has no
  /// native enum column and the exporter only ever reads it as text.
  final String? compteType;
  const Eleveur({
    required this.id,
    required this.code,
    required this.nom,
    this.prenom,
    this.carteFellah,
    this.nif,
    this.article,
    this.telephone,
    this.adresse,
    required this.active,
    this.rib,
    this.compteType,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['code'] = Variable<String>(code);
    map['nom'] = Variable<String>(nom);
    if (!nullToAbsent || prenom != null) {
      map['prenom'] = Variable<String>(prenom);
    }
    if (!nullToAbsent || carteFellah != null) {
      map['carte_fellah'] = Variable<String>(carteFellah);
    }
    if (!nullToAbsent || nif != null) {
      map['nif'] = Variable<String>(nif);
    }
    if (!nullToAbsent || article != null) {
      map['article'] = Variable<String>(article);
    }
    if (!nullToAbsent || telephone != null) {
      map['telephone'] = Variable<String>(telephone);
    }
    if (!nullToAbsent || adresse != null) {
      map['adresse'] = Variable<String>(adresse);
    }
    map['active'] = Variable<bool>(active);
    if (!nullToAbsent || rib != null) {
      map['rib'] = Variable<String>(rib);
    }
    if (!nullToAbsent || compteType != null) {
      map['compte_type'] = Variable<String>(compteType);
    }
    return map;
  }

  EleveursCompanion toCompanion(bool nullToAbsent) {
    return EleveursCompanion(
      id: Value(id),
      code: Value(code),
      nom: Value(nom),
      prenom: prenom == null && nullToAbsent
          ? const Value.absent()
          : Value(prenom),
      carteFellah: carteFellah == null && nullToAbsent
          ? const Value.absent()
          : Value(carteFellah),
      nif: nif == null && nullToAbsent ? const Value.absent() : Value(nif),
      article: article == null && nullToAbsent
          ? const Value.absent()
          : Value(article),
      telephone: telephone == null && nullToAbsent
          ? const Value.absent()
          : Value(telephone),
      adresse: adresse == null && nullToAbsent
          ? const Value.absent()
          : Value(adresse),
      active: Value(active),
      rib: rib == null && nullToAbsent ? const Value.absent() : Value(rib),
      compteType: compteType == null && nullToAbsent
          ? const Value.absent()
          : Value(compteType),
    );
  }

  factory Eleveur.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Eleveur(
      id: serializer.fromJson<int>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      nom: serializer.fromJson<String>(json['nom']),
      prenom: serializer.fromJson<String?>(json['prenom']),
      carteFellah: serializer.fromJson<String?>(json['carteFellah']),
      nif: serializer.fromJson<String?>(json['nif']),
      article: serializer.fromJson<String?>(json['article']),
      telephone: serializer.fromJson<String?>(json['telephone']),
      adresse: serializer.fromJson<String?>(json['adresse']),
      active: serializer.fromJson<bool>(json['active']),
      rib: serializer.fromJson<String?>(json['rib']),
      compteType: serializer.fromJson<String?>(json['compteType']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'code': serializer.toJson<String>(code),
      'nom': serializer.toJson<String>(nom),
      'prenom': serializer.toJson<String?>(prenom),
      'carteFellah': serializer.toJson<String?>(carteFellah),
      'nif': serializer.toJson<String?>(nif),
      'article': serializer.toJson<String?>(article),
      'telephone': serializer.toJson<String?>(telephone),
      'adresse': serializer.toJson<String?>(adresse),
      'active': serializer.toJson<bool>(active),
      'rib': serializer.toJson<String?>(rib),
      'compteType': serializer.toJson<String?>(compteType),
    };
  }

  Eleveur copyWith({
    int? id,
    String? code,
    String? nom,
    Value<String?> prenom = const Value.absent(),
    Value<String?> carteFellah = const Value.absent(),
    Value<String?> nif = const Value.absent(),
    Value<String?> article = const Value.absent(),
    Value<String?> telephone = const Value.absent(),
    Value<String?> adresse = const Value.absent(),
    bool? active,
    Value<String?> rib = const Value.absent(),
    Value<String?> compteType = const Value.absent(),
  }) => Eleveur(
    id: id ?? this.id,
    code: code ?? this.code,
    nom: nom ?? this.nom,
    prenom: prenom.present ? prenom.value : this.prenom,
    carteFellah: carteFellah.present ? carteFellah.value : this.carteFellah,
    nif: nif.present ? nif.value : this.nif,
    article: article.present ? article.value : this.article,
    telephone: telephone.present ? telephone.value : this.telephone,
    adresse: adresse.present ? adresse.value : this.adresse,
    active: active ?? this.active,
    rib: rib.present ? rib.value : this.rib,
    compteType: compteType.present ? compteType.value : this.compteType,
  );
  Eleveur copyWithCompanion(EleveursCompanion data) {
    return Eleveur(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      nom: data.nom.present ? data.nom.value : this.nom,
      prenom: data.prenom.present ? data.prenom.value : this.prenom,
      carteFellah: data.carteFellah.present
          ? data.carteFellah.value
          : this.carteFellah,
      nif: data.nif.present ? data.nif.value : this.nif,
      article: data.article.present ? data.article.value : this.article,
      telephone: data.telephone.present ? data.telephone.value : this.telephone,
      adresse: data.adresse.present ? data.adresse.value : this.adresse,
      active: data.active.present ? data.active.value : this.active,
      rib: data.rib.present ? data.rib.value : this.rib,
      compteType: data.compteType.present
          ? data.compteType.value
          : this.compteType,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Eleveur(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('nom: $nom, ')
          ..write('prenom: $prenom, ')
          ..write('carteFellah: $carteFellah, ')
          ..write('nif: $nif, ')
          ..write('article: $article, ')
          ..write('telephone: $telephone, ')
          ..write('adresse: $adresse, ')
          ..write('active: $active, ')
          ..write('rib: $rib, ')
          ..write('compteType: $compteType')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    code,
    nom,
    prenom,
    carteFellah,
    nif,
    article,
    telephone,
    adresse,
    active,
    rib,
    compteType,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Eleveur &&
          other.id == this.id &&
          other.code == this.code &&
          other.nom == this.nom &&
          other.prenom == this.prenom &&
          other.carteFellah == this.carteFellah &&
          other.nif == this.nif &&
          other.article == this.article &&
          other.telephone == this.telephone &&
          other.adresse == this.adresse &&
          other.active == this.active &&
          other.rib == this.rib &&
          other.compteType == this.compteType);
}

class EleveursCompanion extends UpdateCompanion<Eleveur> {
  final Value<int> id;
  final Value<String> code;
  final Value<String> nom;
  final Value<String?> prenom;
  final Value<String?> carteFellah;
  final Value<String?> nif;
  final Value<String?> article;
  final Value<String?> telephone;
  final Value<String?> adresse;
  final Value<bool> active;
  final Value<String?> rib;
  final Value<String?> compteType;
  const EleveursCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.nom = const Value.absent(),
    this.prenom = const Value.absent(),
    this.carteFellah = const Value.absent(),
    this.nif = const Value.absent(),
    this.article = const Value.absent(),
    this.telephone = const Value.absent(),
    this.adresse = const Value.absent(),
    this.active = const Value.absent(),
    this.rib = const Value.absent(),
    this.compteType = const Value.absent(),
  });
  EleveursCompanion.insert({
    this.id = const Value.absent(),
    required String code,
    required String nom,
    this.prenom = const Value.absent(),
    this.carteFellah = const Value.absent(),
    this.nif = const Value.absent(),
    this.article = const Value.absent(),
    this.telephone = const Value.absent(),
    this.adresse = const Value.absent(),
    this.active = const Value.absent(),
    this.rib = const Value.absent(),
    this.compteType = const Value.absent(),
  }) : code = Value(code),
       nom = Value(nom);
  static Insertable<Eleveur> custom({
    Expression<int>? id,
    Expression<String>? code,
    Expression<String>? nom,
    Expression<String>? prenom,
    Expression<String>? carteFellah,
    Expression<String>? nif,
    Expression<String>? article,
    Expression<String>? telephone,
    Expression<String>? adresse,
    Expression<bool>? active,
    Expression<String>? rib,
    Expression<String>? compteType,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (nom != null) 'nom': nom,
      if (prenom != null) 'prenom': prenom,
      if (carteFellah != null) 'carte_fellah': carteFellah,
      if (nif != null) 'nif': nif,
      if (article != null) 'article': article,
      if (telephone != null) 'telephone': telephone,
      if (adresse != null) 'adresse': adresse,
      if (active != null) 'active': active,
      if (rib != null) 'rib': rib,
      if (compteType != null) 'compte_type': compteType,
    });
  }

  EleveursCompanion copyWith({
    Value<int>? id,
    Value<String>? code,
    Value<String>? nom,
    Value<String?>? prenom,
    Value<String?>? carteFellah,
    Value<String?>? nif,
    Value<String?>? article,
    Value<String?>? telephone,
    Value<String?>? adresse,
    Value<bool>? active,
    Value<String?>? rib,
    Value<String?>? compteType,
  }) {
    return EleveursCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      nom: nom ?? this.nom,
      prenom: prenom ?? this.prenom,
      carteFellah: carteFellah ?? this.carteFellah,
      nif: nif ?? this.nif,
      article: article ?? this.article,
      telephone: telephone ?? this.telephone,
      adresse: adresse ?? this.adresse,
      active: active ?? this.active,
      rib: rib ?? this.rib,
      compteType: compteType ?? this.compteType,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (prenom.present) {
      map['prenom'] = Variable<String>(prenom.value);
    }
    if (carteFellah.present) {
      map['carte_fellah'] = Variable<String>(carteFellah.value);
    }
    if (nif.present) {
      map['nif'] = Variable<String>(nif.value);
    }
    if (article.present) {
      map['article'] = Variable<String>(article.value);
    }
    if (telephone.present) {
      map['telephone'] = Variable<String>(telephone.value);
    }
    if (adresse.present) {
      map['adresse'] = Variable<String>(adresse.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (rib.present) {
      map['rib'] = Variable<String>(rib.value);
    }
    if (compteType.present) {
      map['compte_type'] = Variable<String>(compteType.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EleveursCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('nom: $nom, ')
          ..write('prenom: $prenom, ')
          ..write('carteFellah: $carteFellah, ')
          ..write('nif: $nif, ')
          ..write('article: $article, ')
          ..write('telephone: $telephone, ')
          ..write('adresse: $adresse, ')
          ..write('active: $active, ')
          ..write('rib: $rib, ')
          ..write('compteType: $compteType')
          ..write(')'))
        .toString();
  }
}

class $ClientsTable extends Clients with TableInfo<$ClientsTable, Client> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClientsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
    'nom',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _adresseMeta = const VerificationMeta(
    'adresse',
  );
  @override
  late final GeneratedColumn<String> adresse = GeneratedColumn<String>(
    'adresse',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _carteFellahMeta = const VerificationMeta(
    'carteFellah',
  );
  @override
  late final GeneratedColumn<String> carteFellah = GeneratedColumn<String>(
    'carte_fellah',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nifMeta = const VerificationMeta('nif');
  @override
  late final GeneratedColumn<String> nif = GeneratedColumn<String>(
    'nif',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nisMeta = const VerificationMeta('nis');
  @override
  late final GeneratedColumn<String> nis = GeneratedColumn<String>(
    'nis',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _articleMeta = const VerificationMeta(
    'article',
  );
  @override
  late final GeneratedColumn<String> article = GeneratedColumn<String>(
    'article',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activiteMeta = const VerificationMeta(
    'activite',
  );
  @override
  late final GeneratedColumn<String> activite = GeneratedColumn<String>(
    'activite',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _telephoneMeta = const VerificationMeta(
    'telephone',
  );
  @override
  late final GeneratedColumn<String> telephone = GeneratedColumn<String>(
    'telephone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isEleveurIdMeta = const VerificationMeta(
    'isEleveurId',
  );
  @override
  late final GeneratedColumn<int> isEleveurId = GeneratedColumn<int>(
    'is_eleveur_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES eleveurs (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    code,
    nom,
    adresse,
    carteFellah,
    nif,
    nis,
    article,
    activite,
    telephone,
    isEleveurId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'clients';
  @override
  VerificationContext validateIntegrity(
    Insertable<Client> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('nom')) {
      context.handle(
        _nomMeta,
        nom.isAcceptableOrUnknown(data['nom']!, _nomMeta),
      );
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    if (data.containsKey('adresse')) {
      context.handle(
        _adresseMeta,
        adresse.isAcceptableOrUnknown(data['adresse']!, _adresseMeta),
      );
    }
    if (data.containsKey('carte_fellah')) {
      context.handle(
        _carteFellahMeta,
        carteFellah.isAcceptableOrUnknown(
          data['carte_fellah']!,
          _carteFellahMeta,
        ),
      );
    }
    if (data.containsKey('nif')) {
      context.handle(
        _nifMeta,
        nif.isAcceptableOrUnknown(data['nif']!, _nifMeta),
      );
    }
    if (data.containsKey('nis')) {
      context.handle(
        _nisMeta,
        nis.isAcceptableOrUnknown(data['nis']!, _nisMeta),
      );
    }
    if (data.containsKey('article')) {
      context.handle(
        _articleMeta,
        article.isAcceptableOrUnknown(data['article']!, _articleMeta),
      );
    }
    if (data.containsKey('activite')) {
      context.handle(
        _activiteMeta,
        activite.isAcceptableOrUnknown(data['activite']!, _activiteMeta),
      );
    }
    if (data.containsKey('telephone')) {
      context.handle(
        _telephoneMeta,
        telephone.isAcceptableOrUnknown(data['telephone']!, _telephoneMeta),
      );
    }
    if (data.containsKey('is_eleveur_id')) {
      context.handle(
        _isEleveurIdMeta,
        isEleveurId.isAcceptableOrUnknown(
          data['is_eleveur_id']!,
          _isEleveurIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Client map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Client(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      nom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom'],
      )!,
      adresse: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}adresse'],
      ),
      carteFellah: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}carte_fellah'],
      ),
      nif: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nif'],
      ),
      nis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nis'],
      ),
      article: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}article'],
      ),
      activite: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activite'],
      ),
      telephone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}telephone'],
      ),
      isEleveurId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_eleveur_id'],
      ),
    );
  }

  @override
  $ClientsTable createAlias(String alias) {
    return $ClientsTable(attachedDatabase, alias);
  }
}

class Client extends DataClass implements Insertable<Client> {
  final int id;
  final String code;
  final String nom;
  final String? adresse;
  final String? carteFellah;
  final String? nif;
  final String? nis;
  final String? article;
  final String? activite;
  final String? telephone;
  final int? isEleveurId;
  const Client({
    required this.id,
    required this.code,
    required this.nom,
    this.adresse,
    this.carteFellah,
    this.nif,
    this.nis,
    this.article,
    this.activite,
    this.telephone,
    this.isEleveurId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['code'] = Variable<String>(code);
    map['nom'] = Variable<String>(nom);
    if (!nullToAbsent || adresse != null) {
      map['adresse'] = Variable<String>(adresse);
    }
    if (!nullToAbsent || carteFellah != null) {
      map['carte_fellah'] = Variable<String>(carteFellah);
    }
    if (!nullToAbsent || nif != null) {
      map['nif'] = Variable<String>(nif);
    }
    if (!nullToAbsent || nis != null) {
      map['nis'] = Variable<String>(nis);
    }
    if (!nullToAbsent || article != null) {
      map['article'] = Variable<String>(article);
    }
    if (!nullToAbsent || activite != null) {
      map['activite'] = Variable<String>(activite);
    }
    if (!nullToAbsent || telephone != null) {
      map['telephone'] = Variable<String>(telephone);
    }
    if (!nullToAbsent || isEleveurId != null) {
      map['is_eleveur_id'] = Variable<int>(isEleveurId);
    }
    return map;
  }

  ClientsCompanion toCompanion(bool nullToAbsent) {
    return ClientsCompanion(
      id: Value(id),
      code: Value(code),
      nom: Value(nom),
      adresse: adresse == null && nullToAbsent
          ? const Value.absent()
          : Value(adresse),
      carteFellah: carteFellah == null && nullToAbsent
          ? const Value.absent()
          : Value(carteFellah),
      nif: nif == null && nullToAbsent ? const Value.absent() : Value(nif),
      nis: nis == null && nullToAbsent ? const Value.absent() : Value(nis),
      article: article == null && nullToAbsent
          ? const Value.absent()
          : Value(article),
      activite: activite == null && nullToAbsent
          ? const Value.absent()
          : Value(activite),
      telephone: telephone == null && nullToAbsent
          ? const Value.absent()
          : Value(telephone),
      isEleveurId: isEleveurId == null && nullToAbsent
          ? const Value.absent()
          : Value(isEleveurId),
    );
  }

  factory Client.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Client(
      id: serializer.fromJson<int>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      nom: serializer.fromJson<String>(json['nom']),
      adresse: serializer.fromJson<String?>(json['adresse']),
      carteFellah: serializer.fromJson<String?>(json['carteFellah']),
      nif: serializer.fromJson<String?>(json['nif']),
      nis: serializer.fromJson<String?>(json['nis']),
      article: serializer.fromJson<String?>(json['article']),
      activite: serializer.fromJson<String?>(json['activite']),
      telephone: serializer.fromJson<String?>(json['telephone']),
      isEleveurId: serializer.fromJson<int?>(json['isEleveurId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'code': serializer.toJson<String>(code),
      'nom': serializer.toJson<String>(nom),
      'adresse': serializer.toJson<String?>(adresse),
      'carteFellah': serializer.toJson<String?>(carteFellah),
      'nif': serializer.toJson<String?>(nif),
      'nis': serializer.toJson<String?>(nis),
      'article': serializer.toJson<String?>(article),
      'activite': serializer.toJson<String?>(activite),
      'telephone': serializer.toJson<String?>(telephone),
      'isEleveurId': serializer.toJson<int?>(isEleveurId),
    };
  }

  Client copyWith({
    int? id,
    String? code,
    String? nom,
    Value<String?> adresse = const Value.absent(),
    Value<String?> carteFellah = const Value.absent(),
    Value<String?> nif = const Value.absent(),
    Value<String?> nis = const Value.absent(),
    Value<String?> article = const Value.absent(),
    Value<String?> activite = const Value.absent(),
    Value<String?> telephone = const Value.absent(),
    Value<int?> isEleveurId = const Value.absent(),
  }) => Client(
    id: id ?? this.id,
    code: code ?? this.code,
    nom: nom ?? this.nom,
    adresse: adresse.present ? adresse.value : this.adresse,
    carteFellah: carteFellah.present ? carteFellah.value : this.carteFellah,
    nif: nif.present ? nif.value : this.nif,
    nis: nis.present ? nis.value : this.nis,
    article: article.present ? article.value : this.article,
    activite: activite.present ? activite.value : this.activite,
    telephone: telephone.present ? telephone.value : this.telephone,
    isEleveurId: isEleveurId.present ? isEleveurId.value : this.isEleveurId,
  );
  Client copyWithCompanion(ClientsCompanion data) {
    return Client(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      nom: data.nom.present ? data.nom.value : this.nom,
      adresse: data.adresse.present ? data.adresse.value : this.adresse,
      carteFellah: data.carteFellah.present
          ? data.carteFellah.value
          : this.carteFellah,
      nif: data.nif.present ? data.nif.value : this.nif,
      nis: data.nis.present ? data.nis.value : this.nis,
      article: data.article.present ? data.article.value : this.article,
      activite: data.activite.present ? data.activite.value : this.activite,
      telephone: data.telephone.present ? data.telephone.value : this.telephone,
      isEleveurId: data.isEleveurId.present
          ? data.isEleveurId.value
          : this.isEleveurId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Client(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('nom: $nom, ')
          ..write('adresse: $adresse, ')
          ..write('carteFellah: $carteFellah, ')
          ..write('nif: $nif, ')
          ..write('nis: $nis, ')
          ..write('article: $article, ')
          ..write('activite: $activite, ')
          ..write('telephone: $telephone, ')
          ..write('isEleveurId: $isEleveurId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    code,
    nom,
    adresse,
    carteFellah,
    nif,
    nis,
    article,
    activite,
    telephone,
    isEleveurId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Client &&
          other.id == this.id &&
          other.code == this.code &&
          other.nom == this.nom &&
          other.adresse == this.adresse &&
          other.carteFellah == this.carteFellah &&
          other.nif == this.nif &&
          other.nis == this.nis &&
          other.article == this.article &&
          other.activite == this.activite &&
          other.telephone == this.telephone &&
          other.isEleveurId == this.isEleveurId);
}

class ClientsCompanion extends UpdateCompanion<Client> {
  final Value<int> id;
  final Value<String> code;
  final Value<String> nom;
  final Value<String?> adresse;
  final Value<String?> carteFellah;
  final Value<String?> nif;
  final Value<String?> nis;
  final Value<String?> article;
  final Value<String?> activite;
  final Value<String?> telephone;
  final Value<int?> isEleveurId;
  const ClientsCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.nom = const Value.absent(),
    this.adresse = const Value.absent(),
    this.carteFellah = const Value.absent(),
    this.nif = const Value.absent(),
    this.nis = const Value.absent(),
    this.article = const Value.absent(),
    this.activite = const Value.absent(),
    this.telephone = const Value.absent(),
    this.isEleveurId = const Value.absent(),
  });
  ClientsCompanion.insert({
    this.id = const Value.absent(),
    required String code,
    required String nom,
    this.adresse = const Value.absent(),
    this.carteFellah = const Value.absent(),
    this.nif = const Value.absent(),
    this.nis = const Value.absent(),
    this.article = const Value.absent(),
    this.activite = const Value.absent(),
    this.telephone = const Value.absent(),
    this.isEleveurId = const Value.absent(),
  }) : code = Value(code),
       nom = Value(nom);
  static Insertable<Client> custom({
    Expression<int>? id,
    Expression<String>? code,
    Expression<String>? nom,
    Expression<String>? adresse,
    Expression<String>? carteFellah,
    Expression<String>? nif,
    Expression<String>? nis,
    Expression<String>? article,
    Expression<String>? activite,
    Expression<String>? telephone,
    Expression<int>? isEleveurId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (nom != null) 'nom': nom,
      if (adresse != null) 'adresse': adresse,
      if (carteFellah != null) 'carte_fellah': carteFellah,
      if (nif != null) 'nif': nif,
      if (nis != null) 'nis': nis,
      if (article != null) 'article': article,
      if (activite != null) 'activite': activite,
      if (telephone != null) 'telephone': telephone,
      if (isEleveurId != null) 'is_eleveur_id': isEleveurId,
    });
  }

  ClientsCompanion copyWith({
    Value<int>? id,
    Value<String>? code,
    Value<String>? nom,
    Value<String?>? adresse,
    Value<String?>? carteFellah,
    Value<String?>? nif,
    Value<String?>? nis,
    Value<String?>? article,
    Value<String?>? activite,
    Value<String?>? telephone,
    Value<int?>? isEleveurId,
  }) {
    return ClientsCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      nom: nom ?? this.nom,
      adresse: adresse ?? this.adresse,
      carteFellah: carteFellah ?? this.carteFellah,
      nif: nif ?? this.nif,
      nis: nis ?? this.nis,
      article: article ?? this.article,
      activite: activite ?? this.activite,
      telephone: telephone ?? this.telephone,
      isEleveurId: isEleveurId ?? this.isEleveurId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (adresse.present) {
      map['adresse'] = Variable<String>(adresse.value);
    }
    if (carteFellah.present) {
      map['carte_fellah'] = Variable<String>(carteFellah.value);
    }
    if (nif.present) {
      map['nif'] = Variable<String>(nif.value);
    }
    if (nis.present) {
      map['nis'] = Variable<String>(nis.value);
    }
    if (article.present) {
      map['article'] = Variable<String>(article.value);
    }
    if (activite.present) {
      map['activite'] = Variable<String>(activite.value);
    }
    if (telephone.present) {
      map['telephone'] = Variable<String>(telephone.value);
    }
    if (isEleveurId.present) {
      map['is_eleveur_id'] = Variable<int>(isEleveurId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClientsCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('nom: $nom, ')
          ..write('adresse: $adresse, ')
          ..write('carteFellah: $carteFellah, ')
          ..write('nif: $nif, ')
          ..write('nis: $nis, ')
          ..write('article: $article, ')
          ..write('activite: $activite, ')
          ..write('telephone: $telephone, ')
          ..write('isEleveurId: $isEleveurId')
          ..write(')'))
        .toString();
  }
}

class $FournisseursTable extends Fournisseurs
    with TableInfo<$FournisseursTable, Fournisseur> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FournisseursTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
    'nom',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _adresseMeta = const VerificationMeta(
    'adresse',
  );
  @override
  late final GeneratedColumn<String> adresse = GeneratedColumn<String>(
    'adresse',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nifMeta = const VerificationMeta('nif');
  @override
  late final GeneratedColumn<String> nif = GeneratedColumn<String>(
    'nif',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nisMeta = const VerificationMeta('nis');
  @override
  late final GeneratedColumn<String> nis = GeneratedColumn<String>(
    'nis',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _articleMeta = const VerificationMeta(
    'article',
  );
  @override
  late final GeneratedColumn<String> article = GeneratedColumn<String>(
    'article',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rcMeta = const VerificationMeta('rc');
  @override
  late final GeneratedColumn<String> rc = GeneratedColumn<String>(
    'rc',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _telephoneMeta = const VerificationMeta(
    'telephone',
  );
  @override
  late final GeneratedColumn<String> telephone = GeneratedColumn<String>(
    'telephone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nom,
    adresse,
    nif,
    nis,
    article,
    rc,
    telephone,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fournisseurs';
  @override
  VerificationContext validateIntegrity(
    Insertable<Fournisseur> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nom')) {
      context.handle(
        _nomMeta,
        nom.isAcceptableOrUnknown(data['nom']!, _nomMeta),
      );
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    if (data.containsKey('adresse')) {
      context.handle(
        _adresseMeta,
        adresse.isAcceptableOrUnknown(data['adresse']!, _adresseMeta),
      );
    }
    if (data.containsKey('nif')) {
      context.handle(
        _nifMeta,
        nif.isAcceptableOrUnknown(data['nif']!, _nifMeta),
      );
    }
    if (data.containsKey('nis')) {
      context.handle(
        _nisMeta,
        nis.isAcceptableOrUnknown(data['nis']!, _nisMeta),
      );
    }
    if (data.containsKey('article')) {
      context.handle(
        _articleMeta,
        article.isAcceptableOrUnknown(data['article']!, _articleMeta),
      );
    }
    if (data.containsKey('rc')) {
      context.handle(_rcMeta, rc.isAcceptableOrUnknown(data['rc']!, _rcMeta));
    }
    if (data.containsKey('telephone')) {
      context.handle(
        _telephoneMeta,
        telephone.isAcceptableOrUnknown(data['telephone']!, _telephoneMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Fournisseur map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Fournisseur(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom'],
      )!,
      adresse: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}adresse'],
      ),
      nif: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nif'],
      ),
      nis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nis'],
      ),
      article: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}article'],
      ),
      rc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rc'],
      ),
      telephone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}telephone'],
      ),
    );
  }

  @override
  $FournisseursTable createAlias(String alias) {
    return $FournisseursTable(attachedDatabase, alias);
  }
}

class Fournisseur extends DataClass implements Insertable<Fournisseur> {
  final int id;
  final String nom;
  final String? adresse;
  final String? nif;
  final String? nis;
  final String? article;
  final String? rc;
  final String? telephone;
  const Fournisseur({
    required this.id,
    required this.nom,
    this.adresse,
    this.nif,
    this.nis,
    this.article,
    this.rc,
    this.telephone,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nom'] = Variable<String>(nom);
    if (!nullToAbsent || adresse != null) {
      map['adresse'] = Variable<String>(adresse);
    }
    if (!nullToAbsent || nif != null) {
      map['nif'] = Variable<String>(nif);
    }
    if (!nullToAbsent || nis != null) {
      map['nis'] = Variable<String>(nis);
    }
    if (!nullToAbsent || article != null) {
      map['article'] = Variable<String>(article);
    }
    if (!nullToAbsent || rc != null) {
      map['rc'] = Variable<String>(rc);
    }
    if (!nullToAbsent || telephone != null) {
      map['telephone'] = Variable<String>(telephone);
    }
    return map;
  }

  FournisseursCompanion toCompanion(bool nullToAbsent) {
    return FournisseursCompanion(
      id: Value(id),
      nom: Value(nom),
      adresse: adresse == null && nullToAbsent
          ? const Value.absent()
          : Value(adresse),
      nif: nif == null && nullToAbsent ? const Value.absent() : Value(nif),
      nis: nis == null && nullToAbsent ? const Value.absent() : Value(nis),
      article: article == null && nullToAbsent
          ? const Value.absent()
          : Value(article),
      rc: rc == null && nullToAbsent ? const Value.absent() : Value(rc),
      telephone: telephone == null && nullToAbsent
          ? const Value.absent()
          : Value(telephone),
    );
  }

  factory Fournisseur.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Fournisseur(
      id: serializer.fromJson<int>(json['id']),
      nom: serializer.fromJson<String>(json['nom']),
      adresse: serializer.fromJson<String?>(json['adresse']),
      nif: serializer.fromJson<String?>(json['nif']),
      nis: serializer.fromJson<String?>(json['nis']),
      article: serializer.fromJson<String?>(json['article']),
      rc: serializer.fromJson<String?>(json['rc']),
      telephone: serializer.fromJson<String?>(json['telephone']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nom': serializer.toJson<String>(nom),
      'adresse': serializer.toJson<String?>(adresse),
      'nif': serializer.toJson<String?>(nif),
      'nis': serializer.toJson<String?>(nis),
      'article': serializer.toJson<String?>(article),
      'rc': serializer.toJson<String?>(rc),
      'telephone': serializer.toJson<String?>(telephone),
    };
  }

  Fournisseur copyWith({
    int? id,
    String? nom,
    Value<String?> adresse = const Value.absent(),
    Value<String?> nif = const Value.absent(),
    Value<String?> nis = const Value.absent(),
    Value<String?> article = const Value.absent(),
    Value<String?> rc = const Value.absent(),
    Value<String?> telephone = const Value.absent(),
  }) => Fournisseur(
    id: id ?? this.id,
    nom: nom ?? this.nom,
    adresse: adresse.present ? adresse.value : this.adresse,
    nif: nif.present ? nif.value : this.nif,
    nis: nis.present ? nis.value : this.nis,
    article: article.present ? article.value : this.article,
    rc: rc.present ? rc.value : this.rc,
    telephone: telephone.present ? telephone.value : this.telephone,
  );
  Fournisseur copyWithCompanion(FournisseursCompanion data) {
    return Fournisseur(
      id: data.id.present ? data.id.value : this.id,
      nom: data.nom.present ? data.nom.value : this.nom,
      adresse: data.adresse.present ? data.adresse.value : this.adresse,
      nif: data.nif.present ? data.nif.value : this.nif,
      nis: data.nis.present ? data.nis.value : this.nis,
      article: data.article.present ? data.article.value : this.article,
      rc: data.rc.present ? data.rc.value : this.rc,
      telephone: data.telephone.present ? data.telephone.value : this.telephone,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Fournisseur(')
          ..write('id: $id, ')
          ..write('nom: $nom, ')
          ..write('adresse: $adresse, ')
          ..write('nif: $nif, ')
          ..write('nis: $nis, ')
          ..write('article: $article, ')
          ..write('rc: $rc, ')
          ..write('telephone: $telephone')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, nom, adresse, nif, nis, article, rc, telephone);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Fournisseur &&
          other.id == this.id &&
          other.nom == this.nom &&
          other.adresse == this.adresse &&
          other.nif == this.nif &&
          other.nis == this.nis &&
          other.article == this.article &&
          other.rc == this.rc &&
          other.telephone == this.telephone);
}

class FournisseursCompanion extends UpdateCompanion<Fournisseur> {
  final Value<int> id;
  final Value<String> nom;
  final Value<String?> adresse;
  final Value<String?> nif;
  final Value<String?> nis;
  final Value<String?> article;
  final Value<String?> rc;
  final Value<String?> telephone;
  const FournisseursCompanion({
    this.id = const Value.absent(),
    this.nom = const Value.absent(),
    this.adresse = const Value.absent(),
    this.nif = const Value.absent(),
    this.nis = const Value.absent(),
    this.article = const Value.absent(),
    this.rc = const Value.absent(),
    this.telephone = const Value.absent(),
  });
  FournisseursCompanion.insert({
    this.id = const Value.absent(),
    required String nom,
    this.adresse = const Value.absent(),
    this.nif = const Value.absent(),
    this.nis = const Value.absent(),
    this.article = const Value.absent(),
    this.rc = const Value.absent(),
    this.telephone = const Value.absent(),
  }) : nom = Value(nom);
  static Insertable<Fournisseur> custom({
    Expression<int>? id,
    Expression<String>? nom,
    Expression<String>? adresse,
    Expression<String>? nif,
    Expression<String>? nis,
    Expression<String>? article,
    Expression<String>? rc,
    Expression<String>? telephone,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nom != null) 'nom': nom,
      if (adresse != null) 'adresse': adresse,
      if (nif != null) 'nif': nif,
      if (nis != null) 'nis': nis,
      if (article != null) 'article': article,
      if (rc != null) 'rc': rc,
      if (telephone != null) 'telephone': telephone,
    });
  }

  FournisseursCompanion copyWith({
    Value<int>? id,
    Value<String>? nom,
    Value<String?>? adresse,
    Value<String?>? nif,
    Value<String?>? nis,
    Value<String?>? article,
    Value<String?>? rc,
    Value<String?>? telephone,
  }) {
    return FournisseursCompanion(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      adresse: adresse ?? this.adresse,
      nif: nif ?? this.nif,
      nis: nis ?? this.nis,
      article: article ?? this.article,
      rc: rc ?? this.rc,
      telephone: telephone ?? this.telephone,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (adresse.present) {
      map['adresse'] = Variable<String>(adresse.value);
    }
    if (nif.present) {
      map['nif'] = Variable<String>(nif.value);
    }
    if (nis.present) {
      map['nis'] = Variable<String>(nis.value);
    }
    if (article.present) {
      map['article'] = Variable<String>(article.value);
    }
    if (rc.present) {
      map['rc'] = Variable<String>(rc.value);
    }
    if (telephone.present) {
      map['telephone'] = Variable<String>(telephone.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FournisseursCompanion(')
          ..write('id: $id, ')
          ..write('nom: $nom, ')
          ..write('adresse: $adresse, ')
          ..write('nif: $nif, ')
          ..write('nis: $nis, ')
          ..write('article: $article, ')
          ..write('rc: $rc, ')
          ..write('telephone: $telephone')
          ..write(')'))
        .toString();
  }
}

class $LaiteriesTable extends Laiteries
    with TableInfo<$LaiteriesTable, Laiterie> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LaiteriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
    'nom',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _adresseMeta = const VerificationMeta(
    'adresse',
  );
  @override
  late final GeneratedColumn<String> adresse = GeneratedColumn<String>(
    'adresse',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _telephoneMeta = const VerificationMeta(
    'telephone',
  );
  @override
  late final GeneratedColumn<String> telephone = GeneratedColumn<String>(
    'telephone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, nom, adresse, telephone];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'laiteries';
  @override
  VerificationContext validateIntegrity(
    Insertable<Laiterie> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nom')) {
      context.handle(
        _nomMeta,
        nom.isAcceptableOrUnknown(data['nom']!, _nomMeta),
      );
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    if (data.containsKey('adresse')) {
      context.handle(
        _adresseMeta,
        adresse.isAcceptableOrUnknown(data['adresse']!, _adresseMeta),
      );
    }
    if (data.containsKey('telephone')) {
      context.handle(
        _telephoneMeta,
        telephone.isAcceptableOrUnknown(data['telephone']!, _telephoneMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Laiterie map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Laiterie(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom'],
      )!,
      adresse: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}adresse'],
      ),
      telephone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}telephone'],
      ),
    );
  }

  @override
  $LaiteriesTable createAlias(String alias) {
    return $LaiteriesTable(attachedDatabase, alias);
  }
}

class Laiterie extends DataClass implements Insertable<Laiterie> {
  final int id;
  final String nom;
  final String? adresse;
  final String? telephone;
  const Laiterie({
    required this.id,
    required this.nom,
    this.adresse,
    this.telephone,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nom'] = Variable<String>(nom);
    if (!nullToAbsent || adresse != null) {
      map['adresse'] = Variable<String>(adresse);
    }
    if (!nullToAbsent || telephone != null) {
      map['telephone'] = Variable<String>(telephone);
    }
    return map;
  }

  LaiteriesCompanion toCompanion(bool nullToAbsent) {
    return LaiteriesCompanion(
      id: Value(id),
      nom: Value(nom),
      adresse: adresse == null && nullToAbsent
          ? const Value.absent()
          : Value(adresse),
      telephone: telephone == null && nullToAbsent
          ? const Value.absent()
          : Value(telephone),
    );
  }

  factory Laiterie.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Laiterie(
      id: serializer.fromJson<int>(json['id']),
      nom: serializer.fromJson<String>(json['nom']),
      adresse: serializer.fromJson<String?>(json['adresse']),
      telephone: serializer.fromJson<String?>(json['telephone']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nom': serializer.toJson<String>(nom),
      'adresse': serializer.toJson<String?>(adresse),
      'telephone': serializer.toJson<String?>(telephone),
    };
  }

  Laiterie copyWith({
    int? id,
    String? nom,
    Value<String?> adresse = const Value.absent(),
    Value<String?> telephone = const Value.absent(),
  }) => Laiterie(
    id: id ?? this.id,
    nom: nom ?? this.nom,
    adresse: adresse.present ? adresse.value : this.adresse,
    telephone: telephone.present ? telephone.value : this.telephone,
  );
  Laiterie copyWithCompanion(LaiteriesCompanion data) {
    return Laiterie(
      id: data.id.present ? data.id.value : this.id,
      nom: data.nom.present ? data.nom.value : this.nom,
      adresse: data.adresse.present ? data.adresse.value : this.adresse,
      telephone: data.telephone.present ? data.telephone.value : this.telephone,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Laiterie(')
          ..write('id: $id, ')
          ..write('nom: $nom, ')
          ..write('adresse: $adresse, ')
          ..write('telephone: $telephone')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nom, adresse, telephone);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Laiterie &&
          other.id == this.id &&
          other.nom == this.nom &&
          other.adresse == this.adresse &&
          other.telephone == this.telephone);
}

class LaiteriesCompanion extends UpdateCompanion<Laiterie> {
  final Value<int> id;
  final Value<String> nom;
  final Value<String?> adresse;
  final Value<String?> telephone;
  const LaiteriesCompanion({
    this.id = const Value.absent(),
    this.nom = const Value.absent(),
    this.adresse = const Value.absent(),
    this.telephone = const Value.absent(),
  });
  LaiteriesCompanion.insert({
    this.id = const Value.absent(),
    required String nom,
    this.adresse = const Value.absent(),
    this.telephone = const Value.absent(),
  }) : nom = Value(nom);
  static Insertable<Laiterie> custom({
    Expression<int>? id,
    Expression<String>? nom,
    Expression<String>? adresse,
    Expression<String>? telephone,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nom != null) 'nom': nom,
      if (adresse != null) 'adresse': adresse,
      if (telephone != null) 'telephone': telephone,
    });
  }

  LaiteriesCompanion copyWith({
    Value<int>? id,
    Value<String>? nom,
    Value<String?>? adresse,
    Value<String?>? telephone,
  }) {
    return LaiteriesCompanion(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      adresse: adresse ?? this.adresse,
      telephone: telephone ?? this.telephone,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (adresse.present) {
      map['adresse'] = Variable<String>(adresse.value);
    }
    if (telephone.present) {
      map['telephone'] = Variable<String>(telephone.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LaiteriesCompanion(')
          ..write('id: $id, ')
          ..write('nom: $nom, ')
          ..write('adresse: $adresse, ')
          ..write('telephone: $telephone')
          ..write(')'))
        .toString();
  }
}

class $ProduitsTable extends Produits with TableInfo<$ProduitsTable, Produit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProduitsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _designationMeta = const VerificationMeta(
    'designation',
  );
  @override
  late final GeneratedColumn<String> designation = GeneratedColumn<String>(
    'designation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uniteMeta = const VerificationMeta('unite');
  @override
  late final GeneratedColumn<String> unite = GeneratedColumn<String>(
    'unite',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prixAchatMeta = const VerificationMeta(
    'prixAchat',
  );
  @override
  late final GeneratedColumn<int> prixAchat = GeneratedColumn<int>(
    'prix_achat',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prixVenteMeta = const VerificationMeta(
    'prixVente',
  );
  @override
  late final GeneratedColumn<int> prixVente = GeneratedColumn<int>(
    'prix_vente',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tvaRateMeta = const VerificationMeta(
    'tvaRate',
  );
  @override
  late final GeneratedColumn<double> tvaRate = GeneratedColumn<double>(
    'tva_rate',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stockInitialMeta = const VerificationMeta(
    'stockInitial',
  );
  @override
  late final GeneratedColumn<double> stockInitial = GeneratedColumn<double>(
    'stock_initial',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _stockMinMeta = const VerificationMeta(
    'stockMin',
  );
  @override
  late final GeneratedColumn<double> stockMin = GeneratedColumn<double>(
    'stock_min',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    code,
    designation,
    unite,
    prixAchat,
    prixVente,
    tvaRate,
    stockInitial,
    stockMin,
    active,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'produits';
  @override
  VerificationContext validateIntegrity(
    Insertable<Produit> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('designation')) {
      context.handle(
        _designationMeta,
        designation.isAcceptableOrUnknown(
          data['designation']!,
          _designationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_designationMeta);
    }
    if (data.containsKey('unite')) {
      context.handle(
        _uniteMeta,
        unite.isAcceptableOrUnknown(data['unite']!, _uniteMeta),
      );
    } else if (isInserting) {
      context.missing(_uniteMeta);
    }
    if (data.containsKey('prix_achat')) {
      context.handle(
        _prixAchatMeta,
        prixAchat.isAcceptableOrUnknown(data['prix_achat']!, _prixAchatMeta),
      );
    } else if (isInserting) {
      context.missing(_prixAchatMeta);
    }
    if (data.containsKey('prix_vente')) {
      context.handle(
        _prixVenteMeta,
        prixVente.isAcceptableOrUnknown(data['prix_vente']!, _prixVenteMeta),
      );
    } else if (isInserting) {
      context.missing(_prixVenteMeta);
    }
    if (data.containsKey('tva_rate')) {
      context.handle(
        _tvaRateMeta,
        tvaRate.isAcceptableOrUnknown(data['tva_rate']!, _tvaRateMeta),
      );
    } else if (isInserting) {
      context.missing(_tvaRateMeta);
    }
    if (data.containsKey('stock_initial')) {
      context.handle(
        _stockInitialMeta,
        stockInitial.isAcceptableOrUnknown(
          data['stock_initial']!,
          _stockInitialMeta,
        ),
      );
    }
    if (data.containsKey('stock_min')) {
      context.handle(
        _stockMinMeta,
        stockMin.isAcceptableOrUnknown(data['stock_min']!, _stockMinMeta),
      );
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Produit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Produit(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      designation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}designation'],
      )!,
      unite: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unite'],
      )!,
      prixAchat: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prix_achat'],
      )!,
      prixVente: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prix_vente'],
      )!,
      tvaRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}tva_rate'],
      )!,
      stockInitial: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stock_initial'],
      )!,
      stockMin: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stock_min'],
      )!,
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
    );
  }

  @override
  $ProduitsTable createAlias(String alias) {
    return $ProduitsTable(attachedDatabase, alias);
  }
}

class Produit extends DataClass implements Insertable<Produit> {
  final int id;
  final String code;
  final String designation;
  final String unite;
  final int prixAchat;
  final int prixVente;
  final double tvaRate;
  final double stockInitial;
  final double stockMin;
  final bool active;
  const Produit({
    required this.id,
    required this.code,
    required this.designation,
    required this.unite,
    required this.prixAchat,
    required this.prixVente,
    required this.tvaRate,
    required this.stockInitial,
    required this.stockMin,
    required this.active,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['code'] = Variable<String>(code);
    map['designation'] = Variable<String>(designation);
    map['unite'] = Variable<String>(unite);
    map['prix_achat'] = Variable<int>(prixAchat);
    map['prix_vente'] = Variable<int>(prixVente);
    map['tva_rate'] = Variable<double>(tvaRate);
    map['stock_initial'] = Variable<double>(stockInitial);
    map['stock_min'] = Variable<double>(stockMin);
    map['active'] = Variable<bool>(active);
    return map;
  }

  ProduitsCompanion toCompanion(bool nullToAbsent) {
    return ProduitsCompanion(
      id: Value(id),
      code: Value(code),
      designation: Value(designation),
      unite: Value(unite),
      prixAchat: Value(prixAchat),
      prixVente: Value(prixVente),
      tvaRate: Value(tvaRate),
      stockInitial: Value(stockInitial),
      stockMin: Value(stockMin),
      active: Value(active),
    );
  }

  factory Produit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Produit(
      id: serializer.fromJson<int>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      designation: serializer.fromJson<String>(json['designation']),
      unite: serializer.fromJson<String>(json['unite']),
      prixAchat: serializer.fromJson<int>(json['prixAchat']),
      prixVente: serializer.fromJson<int>(json['prixVente']),
      tvaRate: serializer.fromJson<double>(json['tvaRate']),
      stockInitial: serializer.fromJson<double>(json['stockInitial']),
      stockMin: serializer.fromJson<double>(json['stockMin']),
      active: serializer.fromJson<bool>(json['active']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'code': serializer.toJson<String>(code),
      'designation': serializer.toJson<String>(designation),
      'unite': serializer.toJson<String>(unite),
      'prixAchat': serializer.toJson<int>(prixAchat),
      'prixVente': serializer.toJson<int>(prixVente),
      'tvaRate': serializer.toJson<double>(tvaRate),
      'stockInitial': serializer.toJson<double>(stockInitial),
      'stockMin': serializer.toJson<double>(stockMin),
      'active': serializer.toJson<bool>(active),
    };
  }

  Produit copyWith({
    int? id,
    String? code,
    String? designation,
    String? unite,
    int? prixAchat,
    int? prixVente,
    double? tvaRate,
    double? stockInitial,
    double? stockMin,
    bool? active,
  }) => Produit(
    id: id ?? this.id,
    code: code ?? this.code,
    designation: designation ?? this.designation,
    unite: unite ?? this.unite,
    prixAchat: prixAchat ?? this.prixAchat,
    prixVente: prixVente ?? this.prixVente,
    tvaRate: tvaRate ?? this.tvaRate,
    stockInitial: stockInitial ?? this.stockInitial,
    stockMin: stockMin ?? this.stockMin,
    active: active ?? this.active,
  );
  Produit copyWithCompanion(ProduitsCompanion data) {
    return Produit(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      designation: data.designation.present
          ? data.designation.value
          : this.designation,
      unite: data.unite.present ? data.unite.value : this.unite,
      prixAchat: data.prixAchat.present ? data.prixAchat.value : this.prixAchat,
      prixVente: data.prixVente.present ? data.prixVente.value : this.prixVente,
      tvaRate: data.tvaRate.present ? data.tvaRate.value : this.tvaRate,
      stockInitial: data.stockInitial.present
          ? data.stockInitial.value
          : this.stockInitial,
      stockMin: data.stockMin.present ? data.stockMin.value : this.stockMin,
      active: data.active.present ? data.active.value : this.active,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Produit(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('designation: $designation, ')
          ..write('unite: $unite, ')
          ..write('prixAchat: $prixAchat, ')
          ..write('prixVente: $prixVente, ')
          ..write('tvaRate: $tvaRate, ')
          ..write('stockInitial: $stockInitial, ')
          ..write('stockMin: $stockMin, ')
          ..write('active: $active')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    code,
    designation,
    unite,
    prixAchat,
    prixVente,
    tvaRate,
    stockInitial,
    stockMin,
    active,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Produit &&
          other.id == this.id &&
          other.code == this.code &&
          other.designation == this.designation &&
          other.unite == this.unite &&
          other.prixAchat == this.prixAchat &&
          other.prixVente == this.prixVente &&
          other.tvaRate == this.tvaRate &&
          other.stockInitial == this.stockInitial &&
          other.stockMin == this.stockMin &&
          other.active == this.active);
}

class ProduitsCompanion extends UpdateCompanion<Produit> {
  final Value<int> id;
  final Value<String> code;
  final Value<String> designation;
  final Value<String> unite;
  final Value<int> prixAchat;
  final Value<int> prixVente;
  final Value<double> tvaRate;
  final Value<double> stockInitial;
  final Value<double> stockMin;
  final Value<bool> active;
  const ProduitsCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.designation = const Value.absent(),
    this.unite = const Value.absent(),
    this.prixAchat = const Value.absent(),
    this.prixVente = const Value.absent(),
    this.tvaRate = const Value.absent(),
    this.stockInitial = const Value.absent(),
    this.stockMin = const Value.absent(),
    this.active = const Value.absent(),
  });
  ProduitsCompanion.insert({
    this.id = const Value.absent(),
    required String code,
    required String designation,
    required String unite,
    required int prixAchat,
    required int prixVente,
    required double tvaRate,
    this.stockInitial = const Value.absent(),
    this.stockMin = const Value.absent(),
    this.active = const Value.absent(),
  }) : code = Value(code),
       designation = Value(designation),
       unite = Value(unite),
       prixAchat = Value(prixAchat),
       prixVente = Value(prixVente),
       tvaRate = Value(tvaRate);
  static Insertable<Produit> custom({
    Expression<int>? id,
    Expression<String>? code,
    Expression<String>? designation,
    Expression<String>? unite,
    Expression<int>? prixAchat,
    Expression<int>? prixVente,
    Expression<double>? tvaRate,
    Expression<double>? stockInitial,
    Expression<double>? stockMin,
    Expression<bool>? active,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (designation != null) 'designation': designation,
      if (unite != null) 'unite': unite,
      if (prixAchat != null) 'prix_achat': prixAchat,
      if (prixVente != null) 'prix_vente': prixVente,
      if (tvaRate != null) 'tva_rate': tvaRate,
      if (stockInitial != null) 'stock_initial': stockInitial,
      if (stockMin != null) 'stock_min': stockMin,
      if (active != null) 'active': active,
    });
  }

  ProduitsCompanion copyWith({
    Value<int>? id,
    Value<String>? code,
    Value<String>? designation,
    Value<String>? unite,
    Value<int>? prixAchat,
    Value<int>? prixVente,
    Value<double>? tvaRate,
    Value<double>? stockInitial,
    Value<double>? stockMin,
    Value<bool>? active,
  }) {
    return ProduitsCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      designation: designation ?? this.designation,
      unite: unite ?? this.unite,
      prixAchat: prixAchat ?? this.prixAchat,
      prixVente: prixVente ?? this.prixVente,
      tvaRate: tvaRate ?? this.tvaRate,
      stockInitial: stockInitial ?? this.stockInitial,
      stockMin: stockMin ?? this.stockMin,
      active: active ?? this.active,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (designation.present) {
      map['designation'] = Variable<String>(designation.value);
    }
    if (unite.present) {
      map['unite'] = Variable<String>(unite.value);
    }
    if (prixAchat.present) {
      map['prix_achat'] = Variable<int>(prixAchat.value);
    }
    if (prixVente.present) {
      map['prix_vente'] = Variable<int>(prixVente.value);
    }
    if (tvaRate.present) {
      map['tva_rate'] = Variable<double>(tvaRate.value);
    }
    if (stockInitial.present) {
      map['stock_initial'] = Variable<double>(stockInitial.value);
    }
    if (stockMin.present) {
      map['stock_min'] = Variable<double>(stockMin.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProduitsCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('designation: $designation, ')
          ..write('unite: $unite, ')
          ..write('prixAchat: $prixAchat, ')
          ..write('prixVente: $prixVente, ')
          ..write('tvaRate: $tvaRate, ')
          ..write('stockInitial: $stockInitial, ')
          ..write('stockMin: $stockMin, ')
          ..write('active: $active')
          ..write(')'))
        .toString();
  }
}

class $ProduitUnitesTable extends ProduitUnites
    with TableInfo<$ProduitUnitesTable, ProduitUnite> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProduitUnitesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
    'nom',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  List<GeneratedColumn> get $columns => [id, nom];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'produit_unites';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProduitUnite> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nom')) {
      context.handle(
        _nomMeta,
        nom.isAcceptableOrUnknown(data['nom']!, _nomMeta),
      );
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProduitUnite map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProduitUnite(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom'],
      )!,
    );
  }

  @override
  $ProduitUnitesTable createAlias(String alias) {
    return $ProduitUnitesTable(attachedDatabase, alias);
  }
}

class ProduitUnite extends DataClass implements Insertable<ProduitUnite> {
  final int id;
  final String nom;
  const ProduitUnite({required this.id, required this.nom});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nom'] = Variable<String>(nom);
    return map;
  }

  ProduitUnitesCompanion toCompanion(bool nullToAbsent) {
    return ProduitUnitesCompanion(id: Value(id), nom: Value(nom));
  }

  factory ProduitUnite.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProduitUnite(
      id: serializer.fromJson<int>(json['id']),
      nom: serializer.fromJson<String>(json['nom']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nom': serializer.toJson<String>(nom),
    };
  }

  ProduitUnite copyWith({int? id, String? nom}) =>
      ProduitUnite(id: id ?? this.id, nom: nom ?? this.nom);
  ProduitUnite copyWithCompanion(ProduitUnitesCompanion data) {
    return ProduitUnite(
      id: data.id.present ? data.id.value : this.id,
      nom: data.nom.present ? data.nom.value : this.nom,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProduitUnite(')
          ..write('id: $id, ')
          ..write('nom: $nom')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nom);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProduitUnite && other.id == this.id && other.nom == this.nom);
}

class ProduitUnitesCompanion extends UpdateCompanion<ProduitUnite> {
  final Value<int> id;
  final Value<String> nom;
  const ProduitUnitesCompanion({
    this.id = const Value.absent(),
    this.nom = const Value.absent(),
  });
  ProduitUnitesCompanion.insert({
    this.id = const Value.absent(),
    required String nom,
  }) : nom = Value(nom);
  static Insertable<ProduitUnite> custom({
    Expression<int>? id,
    Expression<String>? nom,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nom != null) 'nom': nom,
    });
  }

  ProduitUnitesCompanion copyWith({Value<int>? id, Value<String>? nom}) {
    return ProduitUnitesCompanion(id: id ?? this.id, nom: nom ?? this.nom);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProduitUnitesCompanion(')
          ..write('id: $id, ')
          ..write('nom: $nom')
          ..write(')'))
        .toString();
  }
}

class $DocumentsTable extends Documents
    with TableInfo<$DocumentsTable, Document> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DocumentsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numeroMeta = const VerificationMeta('numero');
  @override
  late final GeneratedColumn<int> numero = GeneratedColumn<int>(
    'numero',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _anneeMeta = const VerificationMeta('annee');
  @override
  late final GeneratedColumn<int> annee = GeneratedColumn<int>(
    'annee',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tiersTypeMeta = const VerificationMeta(
    'tiersType',
  );
  @override
  late final GeneratedColumn<String> tiersType = GeneratedColumn<String>(
    'tiers_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tiersIdMeta = const VerificationMeta(
    'tiersId',
  );
  @override
  late final GeneratedColumn<int> tiersId = GeneratedColumn<int>(
    'tiers_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statutMeta = const VerificationMeta('statut');
  @override
  late final GeneratedColumn<String> statut = GeneratedColumn<String>(
    'statut',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('DRAFT'),
  );
  static const VerificationMeta _paymentModeMeta = const VerificationMeta(
    'paymentMode',
  );
  @override
  late final GeneratedColumn<String> paymentMode = GeneratedColumn<String>(
    'payment_mode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalHtMeta = const VerificationMeta(
    'totalHt',
  );
  @override
  late final GeneratedColumn<int> totalHt = GeneratedColumn<int>(
    'total_ht',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalTvaMeta = const VerificationMeta(
    'totalTva',
  );
  @override
  late final GeneratedColumn<int> totalTva = GeneratedColumn<int>(
    'total_tva',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _timbreMeta = const VerificationMeta('timbre');
  @override
  late final GeneratedColumn<int> timbre = GeneratedColumn<int>(
    'timbre',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalTtcMeta = const VerificationMeta(
    'totalTtc',
  );
  @override
  late final GeneratedColumn<int> totalTtc = GeneratedColumn<int>(
    'total_ttc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _vehiculeMatriculeMeta = const VerificationMeta(
    'vehiculeMatricule',
  );
  @override
  late final GeneratedColumn<String> vehiculeMatricule =
      GeneratedColumn<String>(
        'vehicule_matricule',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _chauffeurMeta = const VerificationMeta(
    'chauffeur',
  );
  @override
  late final GeneratedColumn<String> chauffeur = GeneratedColumn<String>(
    'chauffeur',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _avoirOfIdMeta = const VerificationMeta(
    'avoirOfId',
  );
  @override
  late final GeneratedColumn<int> avoirOfId = GeneratedColumn<int>(
    'avoir_of_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES documents (id)',
    ),
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<int> createdBy = GeneratedColumn<int>(
    'created_by',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    numero,
    annee,
    date,
    tiersType,
    tiersId,
    statut,
    paymentMode,
    totalHt,
    totalTva,
    timbre,
    totalTtc,
    vehiculeMatricule,
    chauffeur,
    avoirOfId,
    createdBy,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'documents';
  @override
  VerificationContext validateIntegrity(
    Insertable<Document> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('numero')) {
      context.handle(
        _numeroMeta,
        numero.isAcceptableOrUnknown(data['numero']!, _numeroMeta),
      );
    }
    if (data.containsKey('annee')) {
      context.handle(
        _anneeMeta,
        annee.isAcceptableOrUnknown(data['annee']!, _anneeMeta),
      );
    } else if (isInserting) {
      context.missing(_anneeMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('tiers_type')) {
      context.handle(
        _tiersTypeMeta,
        tiersType.isAcceptableOrUnknown(data['tiers_type']!, _tiersTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_tiersTypeMeta);
    }
    if (data.containsKey('tiers_id')) {
      context.handle(
        _tiersIdMeta,
        tiersId.isAcceptableOrUnknown(data['tiers_id']!, _tiersIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tiersIdMeta);
    }
    if (data.containsKey('statut')) {
      context.handle(
        _statutMeta,
        statut.isAcceptableOrUnknown(data['statut']!, _statutMeta),
      );
    }
    if (data.containsKey('payment_mode')) {
      context.handle(
        _paymentModeMeta,
        paymentMode.isAcceptableOrUnknown(
          data['payment_mode']!,
          _paymentModeMeta,
        ),
      );
    }
    if (data.containsKey('total_ht')) {
      context.handle(
        _totalHtMeta,
        totalHt.isAcceptableOrUnknown(data['total_ht']!, _totalHtMeta),
      );
    }
    if (data.containsKey('total_tva')) {
      context.handle(
        _totalTvaMeta,
        totalTva.isAcceptableOrUnknown(data['total_tva']!, _totalTvaMeta),
      );
    }
    if (data.containsKey('timbre')) {
      context.handle(
        _timbreMeta,
        timbre.isAcceptableOrUnknown(data['timbre']!, _timbreMeta),
      );
    }
    if (data.containsKey('total_ttc')) {
      context.handle(
        _totalTtcMeta,
        totalTtc.isAcceptableOrUnknown(data['total_ttc']!, _totalTtcMeta),
      );
    }
    if (data.containsKey('vehicule_matricule')) {
      context.handle(
        _vehiculeMatriculeMeta,
        vehiculeMatricule.isAcceptableOrUnknown(
          data['vehicule_matricule']!,
          _vehiculeMatriculeMeta,
        ),
      );
    }
    if (data.containsKey('chauffeur')) {
      context.handle(
        _chauffeurMeta,
        chauffeur.isAcceptableOrUnknown(data['chauffeur']!, _chauffeurMeta),
      );
    }
    if (data.containsKey('avoir_of_id')) {
      context.handle(
        _avoirOfIdMeta,
        avoirOfId.isAcceptableOrUnknown(data['avoir_of_id']!, _avoirOfIdMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    } else if (isInserting) {
      context.missing(_createdByMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Document map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Document(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      numero: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}numero'],
      ),
      annee: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}annee'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      tiersType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tiers_type'],
      )!,
      tiersId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tiers_id'],
      )!,
      statut: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}statut'],
      )!,
      paymentMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_mode'],
      ),
      totalHt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_ht'],
      )!,
      totalTva: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_tva'],
      )!,
      timbre: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}timbre'],
      )!,
      totalTtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_ttc'],
      )!,
      vehiculeMatricule: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicule_matricule'],
      ),
      chauffeur: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chauffeur'],
      ),
      avoirOfId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}avoir_of_id'],
      ),
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_by'],
      )!,
    );
  }

  @override
  $DocumentsTable createAlias(String alias) {
    return $DocumentsTable(attachedDatabase, alias);
  }
}

class Document extends DataClass implements Insertable<Document> {
  final int id;

  /// FACTURE / BL / AVOIR / BON_ENTREE
  final String type;

  /// Sequential number within (type, annee). Null until validated.
  final int? numero;
  final int annee;
  final DateTime date;

  /// ELEVEUR / CLIENT / FOURNISSEUR / LAITERIE
  final String tiersType;
  final int tiersId;

  /// DRAFT / VALIDATED / CANCELLED
  final String statut;

  /// Espèces / Chèque / Virement / Crédit
  final String? paymentMode;
  final int totalHt;
  final int totalTva;
  final int timbre;
  final int totalTtc;
  final String? vehiculeMatricule;
  final String? chauffeur;

  /// Set on an AVOIR: the FACTURE it cancels.
  final int? avoirOfId;
  final int createdBy;
  const Document({
    required this.id,
    required this.type,
    this.numero,
    required this.annee,
    required this.date,
    required this.tiersType,
    required this.tiersId,
    required this.statut,
    this.paymentMode,
    required this.totalHt,
    required this.totalTva,
    required this.timbre,
    required this.totalTtc,
    this.vehiculeMatricule,
    this.chauffeur,
    this.avoirOfId,
    required this.createdBy,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || numero != null) {
      map['numero'] = Variable<int>(numero);
    }
    map['annee'] = Variable<int>(annee);
    map['date'] = Variable<DateTime>(date);
    map['tiers_type'] = Variable<String>(tiersType);
    map['tiers_id'] = Variable<int>(tiersId);
    map['statut'] = Variable<String>(statut);
    if (!nullToAbsent || paymentMode != null) {
      map['payment_mode'] = Variable<String>(paymentMode);
    }
    map['total_ht'] = Variable<int>(totalHt);
    map['total_tva'] = Variable<int>(totalTva);
    map['timbre'] = Variable<int>(timbre);
    map['total_ttc'] = Variable<int>(totalTtc);
    if (!nullToAbsent || vehiculeMatricule != null) {
      map['vehicule_matricule'] = Variable<String>(vehiculeMatricule);
    }
    if (!nullToAbsent || chauffeur != null) {
      map['chauffeur'] = Variable<String>(chauffeur);
    }
    if (!nullToAbsent || avoirOfId != null) {
      map['avoir_of_id'] = Variable<int>(avoirOfId);
    }
    map['created_by'] = Variable<int>(createdBy);
    return map;
  }

  DocumentsCompanion toCompanion(bool nullToAbsent) {
    return DocumentsCompanion(
      id: Value(id),
      type: Value(type),
      numero: numero == null && nullToAbsent
          ? const Value.absent()
          : Value(numero),
      annee: Value(annee),
      date: Value(date),
      tiersType: Value(tiersType),
      tiersId: Value(tiersId),
      statut: Value(statut),
      paymentMode: paymentMode == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentMode),
      totalHt: Value(totalHt),
      totalTva: Value(totalTva),
      timbre: Value(timbre),
      totalTtc: Value(totalTtc),
      vehiculeMatricule: vehiculeMatricule == null && nullToAbsent
          ? const Value.absent()
          : Value(vehiculeMatricule),
      chauffeur: chauffeur == null && nullToAbsent
          ? const Value.absent()
          : Value(chauffeur),
      avoirOfId: avoirOfId == null && nullToAbsent
          ? const Value.absent()
          : Value(avoirOfId),
      createdBy: Value(createdBy),
    );
  }

  factory Document.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Document(
      id: serializer.fromJson<int>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      numero: serializer.fromJson<int?>(json['numero']),
      annee: serializer.fromJson<int>(json['annee']),
      date: serializer.fromJson<DateTime>(json['date']),
      tiersType: serializer.fromJson<String>(json['tiersType']),
      tiersId: serializer.fromJson<int>(json['tiersId']),
      statut: serializer.fromJson<String>(json['statut']),
      paymentMode: serializer.fromJson<String?>(json['paymentMode']),
      totalHt: serializer.fromJson<int>(json['totalHt']),
      totalTva: serializer.fromJson<int>(json['totalTva']),
      timbre: serializer.fromJson<int>(json['timbre']),
      totalTtc: serializer.fromJson<int>(json['totalTtc']),
      vehiculeMatricule: serializer.fromJson<String?>(
        json['vehiculeMatricule'],
      ),
      chauffeur: serializer.fromJson<String?>(json['chauffeur']),
      avoirOfId: serializer.fromJson<int?>(json['avoirOfId']),
      createdBy: serializer.fromJson<int>(json['createdBy']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'type': serializer.toJson<String>(type),
      'numero': serializer.toJson<int?>(numero),
      'annee': serializer.toJson<int>(annee),
      'date': serializer.toJson<DateTime>(date),
      'tiersType': serializer.toJson<String>(tiersType),
      'tiersId': serializer.toJson<int>(tiersId),
      'statut': serializer.toJson<String>(statut),
      'paymentMode': serializer.toJson<String?>(paymentMode),
      'totalHt': serializer.toJson<int>(totalHt),
      'totalTva': serializer.toJson<int>(totalTva),
      'timbre': serializer.toJson<int>(timbre),
      'totalTtc': serializer.toJson<int>(totalTtc),
      'vehiculeMatricule': serializer.toJson<String?>(vehiculeMatricule),
      'chauffeur': serializer.toJson<String?>(chauffeur),
      'avoirOfId': serializer.toJson<int?>(avoirOfId),
      'createdBy': serializer.toJson<int>(createdBy),
    };
  }

  Document copyWith({
    int? id,
    String? type,
    Value<int?> numero = const Value.absent(),
    int? annee,
    DateTime? date,
    String? tiersType,
    int? tiersId,
    String? statut,
    Value<String?> paymentMode = const Value.absent(),
    int? totalHt,
    int? totalTva,
    int? timbre,
    int? totalTtc,
    Value<String?> vehiculeMatricule = const Value.absent(),
    Value<String?> chauffeur = const Value.absent(),
    Value<int?> avoirOfId = const Value.absent(),
    int? createdBy,
  }) => Document(
    id: id ?? this.id,
    type: type ?? this.type,
    numero: numero.present ? numero.value : this.numero,
    annee: annee ?? this.annee,
    date: date ?? this.date,
    tiersType: tiersType ?? this.tiersType,
    tiersId: tiersId ?? this.tiersId,
    statut: statut ?? this.statut,
    paymentMode: paymentMode.present ? paymentMode.value : this.paymentMode,
    totalHt: totalHt ?? this.totalHt,
    totalTva: totalTva ?? this.totalTva,
    timbre: timbre ?? this.timbre,
    totalTtc: totalTtc ?? this.totalTtc,
    vehiculeMatricule: vehiculeMatricule.present
        ? vehiculeMatricule.value
        : this.vehiculeMatricule,
    chauffeur: chauffeur.present ? chauffeur.value : this.chauffeur,
    avoirOfId: avoirOfId.present ? avoirOfId.value : this.avoirOfId,
    createdBy: createdBy ?? this.createdBy,
  );
  Document copyWithCompanion(DocumentsCompanion data) {
    return Document(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      numero: data.numero.present ? data.numero.value : this.numero,
      annee: data.annee.present ? data.annee.value : this.annee,
      date: data.date.present ? data.date.value : this.date,
      tiersType: data.tiersType.present ? data.tiersType.value : this.tiersType,
      tiersId: data.tiersId.present ? data.tiersId.value : this.tiersId,
      statut: data.statut.present ? data.statut.value : this.statut,
      paymentMode: data.paymentMode.present
          ? data.paymentMode.value
          : this.paymentMode,
      totalHt: data.totalHt.present ? data.totalHt.value : this.totalHt,
      totalTva: data.totalTva.present ? data.totalTva.value : this.totalTva,
      timbre: data.timbre.present ? data.timbre.value : this.timbre,
      totalTtc: data.totalTtc.present ? data.totalTtc.value : this.totalTtc,
      vehiculeMatricule: data.vehiculeMatricule.present
          ? data.vehiculeMatricule.value
          : this.vehiculeMatricule,
      chauffeur: data.chauffeur.present ? data.chauffeur.value : this.chauffeur,
      avoirOfId: data.avoirOfId.present ? data.avoirOfId.value : this.avoirOfId,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Document(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('numero: $numero, ')
          ..write('annee: $annee, ')
          ..write('date: $date, ')
          ..write('tiersType: $tiersType, ')
          ..write('tiersId: $tiersId, ')
          ..write('statut: $statut, ')
          ..write('paymentMode: $paymentMode, ')
          ..write('totalHt: $totalHt, ')
          ..write('totalTva: $totalTva, ')
          ..write('timbre: $timbre, ')
          ..write('totalTtc: $totalTtc, ')
          ..write('vehiculeMatricule: $vehiculeMatricule, ')
          ..write('chauffeur: $chauffeur, ')
          ..write('avoirOfId: $avoirOfId, ')
          ..write('createdBy: $createdBy')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    type,
    numero,
    annee,
    date,
    tiersType,
    tiersId,
    statut,
    paymentMode,
    totalHt,
    totalTva,
    timbre,
    totalTtc,
    vehiculeMatricule,
    chauffeur,
    avoirOfId,
    createdBy,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Document &&
          other.id == this.id &&
          other.type == this.type &&
          other.numero == this.numero &&
          other.annee == this.annee &&
          other.date == this.date &&
          other.tiersType == this.tiersType &&
          other.tiersId == this.tiersId &&
          other.statut == this.statut &&
          other.paymentMode == this.paymentMode &&
          other.totalHt == this.totalHt &&
          other.totalTva == this.totalTva &&
          other.timbre == this.timbre &&
          other.totalTtc == this.totalTtc &&
          other.vehiculeMatricule == this.vehiculeMatricule &&
          other.chauffeur == this.chauffeur &&
          other.avoirOfId == this.avoirOfId &&
          other.createdBy == this.createdBy);
}

class DocumentsCompanion extends UpdateCompanion<Document> {
  final Value<int> id;
  final Value<String> type;
  final Value<int?> numero;
  final Value<int> annee;
  final Value<DateTime> date;
  final Value<String> tiersType;
  final Value<int> tiersId;
  final Value<String> statut;
  final Value<String?> paymentMode;
  final Value<int> totalHt;
  final Value<int> totalTva;
  final Value<int> timbre;
  final Value<int> totalTtc;
  final Value<String?> vehiculeMatricule;
  final Value<String?> chauffeur;
  final Value<int?> avoirOfId;
  final Value<int> createdBy;
  const DocumentsCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.numero = const Value.absent(),
    this.annee = const Value.absent(),
    this.date = const Value.absent(),
    this.tiersType = const Value.absent(),
    this.tiersId = const Value.absent(),
    this.statut = const Value.absent(),
    this.paymentMode = const Value.absent(),
    this.totalHt = const Value.absent(),
    this.totalTva = const Value.absent(),
    this.timbre = const Value.absent(),
    this.totalTtc = const Value.absent(),
    this.vehiculeMatricule = const Value.absent(),
    this.chauffeur = const Value.absent(),
    this.avoirOfId = const Value.absent(),
    this.createdBy = const Value.absent(),
  });
  DocumentsCompanion.insert({
    this.id = const Value.absent(),
    required String type,
    this.numero = const Value.absent(),
    required int annee,
    required DateTime date,
    required String tiersType,
    required int tiersId,
    this.statut = const Value.absent(),
    this.paymentMode = const Value.absent(),
    this.totalHt = const Value.absent(),
    this.totalTva = const Value.absent(),
    this.timbre = const Value.absent(),
    this.totalTtc = const Value.absent(),
    this.vehiculeMatricule = const Value.absent(),
    this.chauffeur = const Value.absent(),
    this.avoirOfId = const Value.absent(),
    required int createdBy,
  }) : type = Value(type),
       annee = Value(annee),
       date = Value(date),
       tiersType = Value(tiersType),
       tiersId = Value(tiersId),
       createdBy = Value(createdBy);
  static Insertable<Document> custom({
    Expression<int>? id,
    Expression<String>? type,
    Expression<int>? numero,
    Expression<int>? annee,
    Expression<DateTime>? date,
    Expression<String>? tiersType,
    Expression<int>? tiersId,
    Expression<String>? statut,
    Expression<String>? paymentMode,
    Expression<int>? totalHt,
    Expression<int>? totalTva,
    Expression<int>? timbre,
    Expression<int>? totalTtc,
    Expression<String>? vehiculeMatricule,
    Expression<String>? chauffeur,
    Expression<int>? avoirOfId,
    Expression<int>? createdBy,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (numero != null) 'numero': numero,
      if (annee != null) 'annee': annee,
      if (date != null) 'date': date,
      if (tiersType != null) 'tiers_type': tiersType,
      if (tiersId != null) 'tiers_id': tiersId,
      if (statut != null) 'statut': statut,
      if (paymentMode != null) 'payment_mode': paymentMode,
      if (totalHt != null) 'total_ht': totalHt,
      if (totalTva != null) 'total_tva': totalTva,
      if (timbre != null) 'timbre': timbre,
      if (totalTtc != null) 'total_ttc': totalTtc,
      if (vehiculeMatricule != null) 'vehicule_matricule': vehiculeMatricule,
      if (chauffeur != null) 'chauffeur': chauffeur,
      if (avoirOfId != null) 'avoir_of_id': avoirOfId,
      if (createdBy != null) 'created_by': createdBy,
    });
  }

  DocumentsCompanion copyWith({
    Value<int>? id,
    Value<String>? type,
    Value<int?>? numero,
    Value<int>? annee,
    Value<DateTime>? date,
    Value<String>? tiersType,
    Value<int>? tiersId,
    Value<String>? statut,
    Value<String?>? paymentMode,
    Value<int>? totalHt,
    Value<int>? totalTva,
    Value<int>? timbre,
    Value<int>? totalTtc,
    Value<String?>? vehiculeMatricule,
    Value<String?>? chauffeur,
    Value<int?>? avoirOfId,
    Value<int>? createdBy,
  }) {
    return DocumentsCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      numero: numero ?? this.numero,
      annee: annee ?? this.annee,
      date: date ?? this.date,
      tiersType: tiersType ?? this.tiersType,
      tiersId: tiersId ?? this.tiersId,
      statut: statut ?? this.statut,
      paymentMode: paymentMode ?? this.paymentMode,
      totalHt: totalHt ?? this.totalHt,
      totalTva: totalTva ?? this.totalTva,
      timbre: timbre ?? this.timbre,
      totalTtc: totalTtc ?? this.totalTtc,
      vehiculeMatricule: vehiculeMatricule ?? this.vehiculeMatricule,
      chauffeur: chauffeur ?? this.chauffeur,
      avoirOfId: avoirOfId ?? this.avoirOfId,
      createdBy: createdBy ?? this.createdBy,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (numero.present) {
      map['numero'] = Variable<int>(numero.value);
    }
    if (annee.present) {
      map['annee'] = Variable<int>(annee.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (tiersType.present) {
      map['tiers_type'] = Variable<String>(tiersType.value);
    }
    if (tiersId.present) {
      map['tiers_id'] = Variable<int>(tiersId.value);
    }
    if (statut.present) {
      map['statut'] = Variable<String>(statut.value);
    }
    if (paymentMode.present) {
      map['payment_mode'] = Variable<String>(paymentMode.value);
    }
    if (totalHt.present) {
      map['total_ht'] = Variable<int>(totalHt.value);
    }
    if (totalTva.present) {
      map['total_tva'] = Variable<int>(totalTva.value);
    }
    if (timbre.present) {
      map['timbre'] = Variable<int>(timbre.value);
    }
    if (totalTtc.present) {
      map['total_ttc'] = Variable<int>(totalTtc.value);
    }
    if (vehiculeMatricule.present) {
      map['vehicule_matricule'] = Variable<String>(vehiculeMatricule.value);
    }
    if (chauffeur.present) {
      map['chauffeur'] = Variable<String>(chauffeur.value);
    }
    if (avoirOfId.present) {
      map['avoir_of_id'] = Variable<int>(avoirOfId.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<int>(createdBy.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DocumentsCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('numero: $numero, ')
          ..write('annee: $annee, ')
          ..write('date: $date, ')
          ..write('tiersType: $tiersType, ')
          ..write('tiersId: $tiersId, ')
          ..write('statut: $statut, ')
          ..write('paymentMode: $paymentMode, ')
          ..write('totalHt: $totalHt, ')
          ..write('totalTva: $totalTva, ')
          ..write('timbre: $timbre, ')
          ..write('totalTtc: $totalTtc, ')
          ..write('vehiculeMatricule: $vehiculeMatricule, ')
          ..write('chauffeur: $chauffeur, ')
          ..write('avoirOfId: $avoirOfId, ')
          ..write('createdBy: $createdBy')
          ..write(')'))
        .toString();
  }
}

class $StockMovementsTable extends StockMovements
    with TableInfo<$StockMovementsTable, StockMovement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StockMovementsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _produitIdMeta = const VerificationMeta(
    'produitId',
  );
  @override
  late final GeneratedColumn<int> produitId = GeneratedColumn<int>(
    'produit_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES produits (id)',
    ),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantiteMeta = const VerificationMeta(
    'quantite',
  );
  @override
  late final GeneratedColumn<double> quantite = GeneratedColumn<double>(
    'quantite',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _documentIdMeta = const VerificationMeta(
    'documentId',
  );
  @override
  late final GeneratedColumn<int> documentId = GeneratedColumn<int>(
    'document_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES documents (id)',
    ),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    produitId,
    type,
    quantite,
    date,
    documentId,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stock_movements';
  @override
  VerificationContext validateIntegrity(
    Insertable<StockMovement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('produit_id')) {
      context.handle(
        _produitIdMeta,
        produitId.isAcceptableOrUnknown(data['produit_id']!, _produitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_produitIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('quantite')) {
      context.handle(
        _quantiteMeta,
        quantite.isAcceptableOrUnknown(data['quantite']!, _quantiteMeta),
      );
    } else if (isInserting) {
      context.missing(_quantiteMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('document_id')) {
      context.handle(
        _documentIdMeta,
        documentId.isAcceptableOrUnknown(data['document_id']!, _documentIdMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StockMovement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StockMovement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      produitId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}produit_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      quantite: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantite'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      documentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}document_id'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $StockMovementsTable createAlias(String alias) {
    return $StockMovementsTable(attachedDatabase, alias);
  }
}

class StockMovement extends DataClass implements Insertable<StockMovement> {
  final int id;
  final int produitId;

  /// IN / OUT / ADJUST
  final String type;
  final double quantite;
  final DateTime date;

  /// Link to the document (sale, purchase...) that caused this movement,
  /// if any.
  final int? documentId;
  final String? note;
  const StockMovement({
    required this.id,
    required this.produitId,
    required this.type,
    required this.quantite,
    required this.date,
    this.documentId,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['produit_id'] = Variable<int>(produitId);
    map['type'] = Variable<String>(type);
    map['quantite'] = Variable<double>(quantite);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || documentId != null) {
      map['document_id'] = Variable<int>(documentId);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  StockMovementsCompanion toCompanion(bool nullToAbsent) {
    return StockMovementsCompanion(
      id: Value(id),
      produitId: Value(produitId),
      type: Value(type),
      quantite: Value(quantite),
      date: Value(date),
      documentId: documentId == null && nullToAbsent
          ? const Value.absent()
          : Value(documentId),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory StockMovement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StockMovement(
      id: serializer.fromJson<int>(json['id']),
      produitId: serializer.fromJson<int>(json['produitId']),
      type: serializer.fromJson<String>(json['type']),
      quantite: serializer.fromJson<double>(json['quantite']),
      date: serializer.fromJson<DateTime>(json['date']),
      documentId: serializer.fromJson<int?>(json['documentId']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'produitId': serializer.toJson<int>(produitId),
      'type': serializer.toJson<String>(type),
      'quantite': serializer.toJson<double>(quantite),
      'date': serializer.toJson<DateTime>(date),
      'documentId': serializer.toJson<int?>(documentId),
      'note': serializer.toJson<String?>(note),
    };
  }

  StockMovement copyWith({
    int? id,
    int? produitId,
    String? type,
    double? quantite,
    DateTime? date,
    Value<int?> documentId = const Value.absent(),
    Value<String?> note = const Value.absent(),
  }) => StockMovement(
    id: id ?? this.id,
    produitId: produitId ?? this.produitId,
    type: type ?? this.type,
    quantite: quantite ?? this.quantite,
    date: date ?? this.date,
    documentId: documentId.present ? documentId.value : this.documentId,
    note: note.present ? note.value : this.note,
  );
  StockMovement copyWithCompanion(StockMovementsCompanion data) {
    return StockMovement(
      id: data.id.present ? data.id.value : this.id,
      produitId: data.produitId.present ? data.produitId.value : this.produitId,
      type: data.type.present ? data.type.value : this.type,
      quantite: data.quantite.present ? data.quantite.value : this.quantite,
      date: data.date.present ? data.date.value : this.date,
      documentId: data.documentId.present
          ? data.documentId.value
          : this.documentId,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StockMovement(')
          ..write('id: $id, ')
          ..write('produitId: $produitId, ')
          ..write('type: $type, ')
          ..write('quantite: $quantite, ')
          ..write('date: $date, ')
          ..write('documentId: $documentId, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, produitId, type, quantite, date, documentId, note);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StockMovement &&
          other.id == this.id &&
          other.produitId == this.produitId &&
          other.type == this.type &&
          other.quantite == this.quantite &&
          other.date == this.date &&
          other.documentId == this.documentId &&
          other.note == this.note);
}

class StockMovementsCompanion extends UpdateCompanion<StockMovement> {
  final Value<int> id;
  final Value<int> produitId;
  final Value<String> type;
  final Value<double> quantite;
  final Value<DateTime> date;
  final Value<int?> documentId;
  final Value<String?> note;
  const StockMovementsCompanion({
    this.id = const Value.absent(),
    this.produitId = const Value.absent(),
    this.type = const Value.absent(),
    this.quantite = const Value.absent(),
    this.date = const Value.absent(),
    this.documentId = const Value.absent(),
    this.note = const Value.absent(),
  });
  StockMovementsCompanion.insert({
    this.id = const Value.absent(),
    required int produitId,
    required String type,
    required double quantite,
    required DateTime date,
    this.documentId = const Value.absent(),
    this.note = const Value.absent(),
  }) : produitId = Value(produitId),
       type = Value(type),
       quantite = Value(quantite),
       date = Value(date);
  static Insertable<StockMovement> custom({
    Expression<int>? id,
    Expression<int>? produitId,
    Expression<String>? type,
    Expression<double>? quantite,
    Expression<DateTime>? date,
    Expression<int>? documentId,
    Expression<String>? note,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (produitId != null) 'produit_id': produitId,
      if (type != null) 'type': type,
      if (quantite != null) 'quantite': quantite,
      if (date != null) 'date': date,
      if (documentId != null) 'document_id': documentId,
      if (note != null) 'note': note,
    });
  }

  StockMovementsCompanion copyWith({
    Value<int>? id,
    Value<int>? produitId,
    Value<String>? type,
    Value<double>? quantite,
    Value<DateTime>? date,
    Value<int?>? documentId,
    Value<String?>? note,
  }) {
    return StockMovementsCompanion(
      id: id ?? this.id,
      produitId: produitId ?? this.produitId,
      type: type ?? this.type,
      quantite: quantite ?? this.quantite,
      date: date ?? this.date,
      documentId: documentId ?? this.documentId,
      note: note ?? this.note,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (produitId.present) {
      map['produit_id'] = Variable<int>(produitId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (quantite.present) {
      map['quantite'] = Variable<double>(quantite.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (documentId.present) {
      map['document_id'] = Variable<int>(documentId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StockMovementsCompanion(')
          ..write('id: $id, ')
          ..write('produitId: $produitId, ')
          ..write('type: $type, ')
          ..write('quantite: $quantite, ')
          ..write('date: $date, ')
          ..write('documentId: $documentId, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }
}

class $DocumentLinesTable extends DocumentLines
    with TableInfo<$DocumentLinesTable, DocumentLine> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DocumentLinesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _documentIdMeta = const VerificationMeta(
    'documentId',
  );
  @override
  late final GeneratedColumn<int> documentId = GeneratedColumn<int>(
    'document_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES documents (id)',
    ),
  );
  static const VerificationMeta _produitIdMeta = const VerificationMeta(
    'produitId',
  );
  @override
  late final GeneratedColumn<int> produitId = GeneratedColumn<int>(
    'produit_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES produits (id)',
    ),
  );
  static const VerificationMeta _designationMeta = const VerificationMeta(
    'designation',
  );
  @override
  late final GeneratedColumn<String> designation = GeneratedColumn<String>(
    'designation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantiteMeta = const VerificationMeta(
    'quantite',
  );
  @override
  late final GeneratedColumn<double> quantite = GeneratedColumn<double>(
    'quantite',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prixUnitaireMeta = const VerificationMeta(
    'prixUnitaire',
  );
  @override
  late final GeneratedColumn<int> prixUnitaire = GeneratedColumn<int>(
    'prix_unitaire',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tvaRateMeta = const VerificationMeta(
    'tvaRate',
  );
  @override
  late final GeneratedColumn<double> tvaRate = GeneratedColumn<double>(
    'tva_rate',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalHtMeta = const VerificationMeta(
    'totalHt',
  );
  @override
  late final GeneratedColumn<int> totalHt = GeneratedColumn<int>(
    'total_ht',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    documentId,
    produitId,
    designation,
    quantite,
    prixUnitaire,
    tvaRate,
    totalHt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'document_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<DocumentLine> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('document_id')) {
      context.handle(
        _documentIdMeta,
        documentId.isAcceptableOrUnknown(data['document_id']!, _documentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_documentIdMeta);
    }
    if (data.containsKey('produit_id')) {
      context.handle(
        _produitIdMeta,
        produitId.isAcceptableOrUnknown(data['produit_id']!, _produitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_produitIdMeta);
    }
    if (data.containsKey('designation')) {
      context.handle(
        _designationMeta,
        designation.isAcceptableOrUnknown(
          data['designation']!,
          _designationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_designationMeta);
    }
    if (data.containsKey('quantite')) {
      context.handle(
        _quantiteMeta,
        quantite.isAcceptableOrUnknown(data['quantite']!, _quantiteMeta),
      );
    } else if (isInserting) {
      context.missing(_quantiteMeta);
    }
    if (data.containsKey('prix_unitaire')) {
      context.handle(
        _prixUnitaireMeta,
        prixUnitaire.isAcceptableOrUnknown(
          data['prix_unitaire']!,
          _prixUnitaireMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_prixUnitaireMeta);
    }
    if (data.containsKey('tva_rate')) {
      context.handle(
        _tvaRateMeta,
        tvaRate.isAcceptableOrUnknown(data['tva_rate']!, _tvaRateMeta),
      );
    } else if (isInserting) {
      context.missing(_tvaRateMeta);
    }
    if (data.containsKey('total_ht')) {
      context.handle(
        _totalHtMeta,
        totalHt.isAcceptableOrUnknown(data['total_ht']!, _totalHtMeta),
      );
    } else if (isInserting) {
      context.missing(_totalHtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DocumentLine map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DocumentLine(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      documentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}document_id'],
      )!,
      produitId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}produit_id'],
      )!,
      designation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}designation'],
      )!,
      quantite: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantite'],
      )!,
      prixUnitaire: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prix_unitaire'],
      )!,
      tvaRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}tva_rate'],
      )!,
      totalHt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_ht'],
      )!,
    );
  }

  @override
  $DocumentLinesTable createAlias(String alias) {
    return $DocumentLinesTable(attachedDatabase, alias);
  }
}

class DocumentLine extends DataClass implements Insertable<DocumentLine> {
  final int id;
  final int documentId;
  final int produitId;
  final String designation;
  final double quantite;
  final int prixUnitaire;
  final double tvaRate;
  final int totalHt;
  const DocumentLine({
    required this.id,
    required this.documentId,
    required this.produitId,
    required this.designation,
    required this.quantite,
    required this.prixUnitaire,
    required this.tvaRate,
    required this.totalHt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['document_id'] = Variable<int>(documentId);
    map['produit_id'] = Variable<int>(produitId);
    map['designation'] = Variable<String>(designation);
    map['quantite'] = Variable<double>(quantite);
    map['prix_unitaire'] = Variable<int>(prixUnitaire);
    map['tva_rate'] = Variable<double>(tvaRate);
    map['total_ht'] = Variable<int>(totalHt);
    return map;
  }

  DocumentLinesCompanion toCompanion(bool nullToAbsent) {
    return DocumentLinesCompanion(
      id: Value(id),
      documentId: Value(documentId),
      produitId: Value(produitId),
      designation: Value(designation),
      quantite: Value(quantite),
      prixUnitaire: Value(prixUnitaire),
      tvaRate: Value(tvaRate),
      totalHt: Value(totalHt),
    );
  }

  factory DocumentLine.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DocumentLine(
      id: serializer.fromJson<int>(json['id']),
      documentId: serializer.fromJson<int>(json['documentId']),
      produitId: serializer.fromJson<int>(json['produitId']),
      designation: serializer.fromJson<String>(json['designation']),
      quantite: serializer.fromJson<double>(json['quantite']),
      prixUnitaire: serializer.fromJson<int>(json['prixUnitaire']),
      tvaRate: serializer.fromJson<double>(json['tvaRate']),
      totalHt: serializer.fromJson<int>(json['totalHt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'documentId': serializer.toJson<int>(documentId),
      'produitId': serializer.toJson<int>(produitId),
      'designation': serializer.toJson<String>(designation),
      'quantite': serializer.toJson<double>(quantite),
      'prixUnitaire': serializer.toJson<int>(prixUnitaire),
      'tvaRate': serializer.toJson<double>(tvaRate),
      'totalHt': serializer.toJson<int>(totalHt),
    };
  }

  DocumentLine copyWith({
    int? id,
    int? documentId,
    int? produitId,
    String? designation,
    double? quantite,
    int? prixUnitaire,
    double? tvaRate,
    int? totalHt,
  }) => DocumentLine(
    id: id ?? this.id,
    documentId: documentId ?? this.documentId,
    produitId: produitId ?? this.produitId,
    designation: designation ?? this.designation,
    quantite: quantite ?? this.quantite,
    prixUnitaire: prixUnitaire ?? this.prixUnitaire,
    tvaRate: tvaRate ?? this.tvaRate,
    totalHt: totalHt ?? this.totalHt,
  );
  DocumentLine copyWithCompanion(DocumentLinesCompanion data) {
    return DocumentLine(
      id: data.id.present ? data.id.value : this.id,
      documentId: data.documentId.present
          ? data.documentId.value
          : this.documentId,
      produitId: data.produitId.present ? data.produitId.value : this.produitId,
      designation: data.designation.present
          ? data.designation.value
          : this.designation,
      quantite: data.quantite.present ? data.quantite.value : this.quantite,
      prixUnitaire: data.prixUnitaire.present
          ? data.prixUnitaire.value
          : this.prixUnitaire,
      tvaRate: data.tvaRate.present ? data.tvaRate.value : this.tvaRate,
      totalHt: data.totalHt.present ? data.totalHt.value : this.totalHt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DocumentLine(')
          ..write('id: $id, ')
          ..write('documentId: $documentId, ')
          ..write('produitId: $produitId, ')
          ..write('designation: $designation, ')
          ..write('quantite: $quantite, ')
          ..write('prixUnitaire: $prixUnitaire, ')
          ..write('tvaRate: $tvaRate, ')
          ..write('totalHt: $totalHt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    documentId,
    produitId,
    designation,
    quantite,
    prixUnitaire,
    tvaRate,
    totalHt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DocumentLine &&
          other.id == this.id &&
          other.documentId == this.documentId &&
          other.produitId == this.produitId &&
          other.designation == this.designation &&
          other.quantite == this.quantite &&
          other.prixUnitaire == this.prixUnitaire &&
          other.tvaRate == this.tvaRate &&
          other.totalHt == this.totalHt);
}

class DocumentLinesCompanion extends UpdateCompanion<DocumentLine> {
  final Value<int> id;
  final Value<int> documentId;
  final Value<int> produitId;
  final Value<String> designation;
  final Value<double> quantite;
  final Value<int> prixUnitaire;
  final Value<double> tvaRate;
  final Value<int> totalHt;
  const DocumentLinesCompanion({
    this.id = const Value.absent(),
    this.documentId = const Value.absent(),
    this.produitId = const Value.absent(),
    this.designation = const Value.absent(),
    this.quantite = const Value.absent(),
    this.prixUnitaire = const Value.absent(),
    this.tvaRate = const Value.absent(),
    this.totalHt = const Value.absent(),
  });
  DocumentLinesCompanion.insert({
    this.id = const Value.absent(),
    required int documentId,
    required int produitId,
    required String designation,
    required double quantite,
    required int prixUnitaire,
    required double tvaRate,
    required int totalHt,
  }) : documentId = Value(documentId),
       produitId = Value(produitId),
       designation = Value(designation),
       quantite = Value(quantite),
       prixUnitaire = Value(prixUnitaire),
       tvaRate = Value(tvaRate),
       totalHt = Value(totalHt);
  static Insertable<DocumentLine> custom({
    Expression<int>? id,
    Expression<int>? documentId,
    Expression<int>? produitId,
    Expression<String>? designation,
    Expression<double>? quantite,
    Expression<int>? prixUnitaire,
    Expression<double>? tvaRate,
    Expression<int>? totalHt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (documentId != null) 'document_id': documentId,
      if (produitId != null) 'produit_id': produitId,
      if (designation != null) 'designation': designation,
      if (quantite != null) 'quantite': quantite,
      if (prixUnitaire != null) 'prix_unitaire': prixUnitaire,
      if (tvaRate != null) 'tva_rate': tvaRate,
      if (totalHt != null) 'total_ht': totalHt,
    });
  }

  DocumentLinesCompanion copyWith({
    Value<int>? id,
    Value<int>? documentId,
    Value<int>? produitId,
    Value<String>? designation,
    Value<double>? quantite,
    Value<int>? prixUnitaire,
    Value<double>? tvaRate,
    Value<int>? totalHt,
  }) {
    return DocumentLinesCompanion(
      id: id ?? this.id,
      documentId: documentId ?? this.documentId,
      produitId: produitId ?? this.produitId,
      designation: designation ?? this.designation,
      quantite: quantite ?? this.quantite,
      prixUnitaire: prixUnitaire ?? this.prixUnitaire,
      tvaRate: tvaRate ?? this.tvaRate,
      totalHt: totalHt ?? this.totalHt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (documentId.present) {
      map['document_id'] = Variable<int>(documentId.value);
    }
    if (produitId.present) {
      map['produit_id'] = Variable<int>(produitId.value);
    }
    if (designation.present) {
      map['designation'] = Variable<String>(designation.value);
    }
    if (quantite.present) {
      map['quantite'] = Variable<double>(quantite.value);
    }
    if (prixUnitaire.present) {
      map['prix_unitaire'] = Variable<int>(prixUnitaire.value);
    }
    if (tvaRate.present) {
      map['tva_rate'] = Variable<double>(tvaRate.value);
    }
    if (totalHt.present) {
      map['total_ht'] = Variable<int>(totalHt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DocumentLinesCompanion(')
          ..write('id: $id, ')
          ..write('documentId: $documentId, ')
          ..write('produitId: $produitId, ')
          ..write('designation: $designation, ')
          ..write('quantite: $quantite, ')
          ..write('prixUnitaire: $prixUnitaire, ')
          ..write('tvaRate: $tvaRate, ')
          ..write('totalHt: $totalHt')
          ..write(')'))
        .toString();
  }
}

class $NumberingTable extends Numbering
    with TableInfo<$NumberingTable, NumberingData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NumberingTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _docTypeMeta = const VerificationMeta(
    'docType',
  );
  @override
  late final GeneratedColumn<String> docType = GeneratedColumn<String>(
    'doc_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _anneeMeta = const VerificationMeta('annee');
  @override
  late final GeneratedColumn<int> annee = GeneratedColumn<int>(
    'annee',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastNumberMeta = const VerificationMeta(
    'lastNumber',
  );
  @override
  late final GeneratedColumn<int> lastNumber = GeneratedColumn<int>(
    'last_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [docType, annee, lastNumber];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'numbering';
  @override
  VerificationContext validateIntegrity(
    Insertable<NumberingData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('doc_type')) {
      context.handle(
        _docTypeMeta,
        docType.isAcceptableOrUnknown(data['doc_type']!, _docTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_docTypeMeta);
    }
    if (data.containsKey('annee')) {
      context.handle(
        _anneeMeta,
        annee.isAcceptableOrUnknown(data['annee']!, _anneeMeta),
      );
    } else if (isInserting) {
      context.missing(_anneeMeta);
    }
    if (data.containsKey('last_number')) {
      context.handle(
        _lastNumberMeta,
        lastNumber.isAcceptableOrUnknown(data['last_number']!, _lastNumberMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {docType, annee};
  @override
  NumberingData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NumberingData(
      docType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}doc_type'],
      )!,
      annee: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}annee'],
      )!,
      lastNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_number'],
      )!,
    );
  }

  @override
  $NumberingTable createAlias(String alias) {
    return $NumberingTable(attachedDatabase, alias);
  }
}

class NumberingData extends DataClass implements Insertable<NumberingData> {
  final String docType;
  final int annee;
  final int lastNumber;
  const NumberingData({
    required this.docType,
    required this.annee,
    required this.lastNumber,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['doc_type'] = Variable<String>(docType);
    map['annee'] = Variable<int>(annee);
    map['last_number'] = Variable<int>(lastNumber);
    return map;
  }

  NumberingCompanion toCompanion(bool nullToAbsent) {
    return NumberingCompanion(
      docType: Value(docType),
      annee: Value(annee),
      lastNumber: Value(lastNumber),
    );
  }

  factory NumberingData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NumberingData(
      docType: serializer.fromJson<String>(json['docType']),
      annee: serializer.fromJson<int>(json['annee']),
      lastNumber: serializer.fromJson<int>(json['lastNumber']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'docType': serializer.toJson<String>(docType),
      'annee': serializer.toJson<int>(annee),
      'lastNumber': serializer.toJson<int>(lastNumber),
    };
  }

  NumberingData copyWith({String? docType, int? annee, int? lastNumber}) =>
      NumberingData(
        docType: docType ?? this.docType,
        annee: annee ?? this.annee,
        lastNumber: lastNumber ?? this.lastNumber,
      );
  NumberingData copyWithCompanion(NumberingCompanion data) {
    return NumberingData(
      docType: data.docType.present ? data.docType.value : this.docType,
      annee: data.annee.present ? data.annee.value : this.annee,
      lastNumber: data.lastNumber.present
          ? data.lastNumber.value
          : this.lastNumber,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NumberingData(')
          ..write('docType: $docType, ')
          ..write('annee: $annee, ')
          ..write('lastNumber: $lastNumber')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(docType, annee, lastNumber);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NumberingData &&
          other.docType == this.docType &&
          other.annee == this.annee &&
          other.lastNumber == this.lastNumber);
}

class NumberingCompanion extends UpdateCompanion<NumberingData> {
  final Value<String> docType;
  final Value<int> annee;
  final Value<int> lastNumber;
  final Value<int> rowid;
  const NumberingCompanion({
    this.docType = const Value.absent(),
    this.annee = const Value.absent(),
    this.lastNumber = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NumberingCompanion.insert({
    required String docType,
    required int annee,
    this.lastNumber = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : docType = Value(docType),
       annee = Value(annee);
  static Insertable<NumberingData> custom({
    Expression<String>? docType,
    Expression<int>? annee,
    Expression<int>? lastNumber,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (docType != null) 'doc_type': docType,
      if (annee != null) 'annee': annee,
      if (lastNumber != null) 'last_number': lastNumber,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NumberingCompanion copyWith({
    Value<String>? docType,
    Value<int>? annee,
    Value<int>? lastNumber,
    Value<int>? rowid,
  }) {
    return NumberingCompanion(
      docType: docType ?? this.docType,
      annee: annee ?? this.annee,
      lastNumber: lastNumber ?? this.lastNumber,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (docType.present) {
      map['doc_type'] = Variable<String>(docType.value);
    }
    if (annee.present) {
      map['annee'] = Variable<int>(annee.value);
    }
    if (lastNumber.present) {
      map['last_number'] = Variable<int>(lastNumber.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NumberingCompanion(')
          ..write('docType: $docType, ')
          ..write('annee: $annee, ')
          ..write('lastNumber: $lastNumber, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MilkCollectionsTable extends MilkCollections
    with TableInfo<$MilkCollectionsTable, MilkCollection> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MilkCollectionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _eleveurIdMeta = const VerificationMeta(
    'eleveurId',
  );
  @override
  late final GeneratedColumn<int> eleveurId = GeneratedColumn<int>(
    'eleveur_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES eleveurs (id)',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _litresMatinMeta = const VerificationMeta(
    'litresMatin',
  );
  @override
  late final GeneratedColumn<double> litresMatin = GeneratedColumn<double>(
    'litres_matin',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _litresSoirMeta = const VerificationMeta(
    'litresSoir',
  );
  @override
  late final GeneratedColumn<double> litresSoir = GeneratedColumn<double>(
    'litres_soir',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _densiteMeta = const VerificationMeta(
    'densite',
  );
  @override
  late final GeneratedColumn<double> densite = GeneratedColumn<double>(
    'densite',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _prixUnitaireMeta = const VerificationMeta(
    'prixUnitaire',
  );
  @override
  late final GeneratedColumn<int> prixUnitaire = GeneratedColumn<int>(
    'prix_unitaire',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    eleveurId,
    date,
    litresMatin,
    litresSoir,
    densite,
    prixUnitaire,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'milk_collections';
  @override
  VerificationContext validateIntegrity(
    Insertable<MilkCollection> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('eleveur_id')) {
      context.handle(
        _eleveurIdMeta,
        eleveurId.isAcceptableOrUnknown(data['eleveur_id']!, _eleveurIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eleveurIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('litres_matin')) {
      context.handle(
        _litresMatinMeta,
        litresMatin.isAcceptableOrUnknown(
          data['litres_matin']!,
          _litresMatinMeta,
        ),
      );
    }
    if (data.containsKey('litres_soir')) {
      context.handle(
        _litresSoirMeta,
        litresSoir.isAcceptableOrUnknown(data['litres_soir']!, _litresSoirMeta),
      );
    }
    if (data.containsKey('densite')) {
      context.handle(
        _densiteMeta,
        densite.isAcceptableOrUnknown(data['densite']!, _densiteMeta),
      );
    }
    if (data.containsKey('prix_unitaire')) {
      context.handle(
        _prixUnitaireMeta,
        prixUnitaire.isAcceptableOrUnknown(
          data['prix_unitaire']!,
          _prixUnitaireMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_prixUnitaireMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MilkCollection map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MilkCollection(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      eleveurId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}eleveur_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      litresMatin: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}litres_matin'],
      ),
      litresSoir: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}litres_soir'],
      ),
      densite: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}densite'],
      ),
      prixUnitaire: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prix_unitaire'],
      )!,
    );
  }

  @override
  $MilkCollectionsTable createAlias(String alias) {
    return $MilkCollectionsTable(attachedDatabase, alias);
  }
}

class MilkCollection extends DataClass implements Insertable<MilkCollection> {
  final int id;
  final int eleveurId;
  final DateTime date;
  final double? litresMatin;
  final double? litresSoir;
  final double? densite;
  final int prixUnitaire;
  const MilkCollection({
    required this.id,
    required this.eleveurId,
    required this.date,
    this.litresMatin,
    this.litresSoir,
    this.densite,
    required this.prixUnitaire,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['eleveur_id'] = Variable<int>(eleveurId);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || litresMatin != null) {
      map['litres_matin'] = Variable<double>(litresMatin);
    }
    if (!nullToAbsent || litresSoir != null) {
      map['litres_soir'] = Variable<double>(litresSoir);
    }
    if (!nullToAbsent || densite != null) {
      map['densite'] = Variable<double>(densite);
    }
    map['prix_unitaire'] = Variable<int>(prixUnitaire);
    return map;
  }

  MilkCollectionsCompanion toCompanion(bool nullToAbsent) {
    return MilkCollectionsCompanion(
      id: Value(id),
      eleveurId: Value(eleveurId),
      date: Value(date),
      litresMatin: litresMatin == null && nullToAbsent
          ? const Value.absent()
          : Value(litresMatin),
      litresSoir: litresSoir == null && nullToAbsent
          ? const Value.absent()
          : Value(litresSoir),
      densite: densite == null && nullToAbsent
          ? const Value.absent()
          : Value(densite),
      prixUnitaire: Value(prixUnitaire),
    );
  }

  factory MilkCollection.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MilkCollection(
      id: serializer.fromJson<int>(json['id']),
      eleveurId: serializer.fromJson<int>(json['eleveurId']),
      date: serializer.fromJson<DateTime>(json['date']),
      litresMatin: serializer.fromJson<double?>(json['litresMatin']),
      litresSoir: serializer.fromJson<double?>(json['litresSoir']),
      densite: serializer.fromJson<double?>(json['densite']),
      prixUnitaire: serializer.fromJson<int>(json['prixUnitaire']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'eleveurId': serializer.toJson<int>(eleveurId),
      'date': serializer.toJson<DateTime>(date),
      'litresMatin': serializer.toJson<double?>(litresMatin),
      'litresSoir': serializer.toJson<double?>(litresSoir),
      'densite': serializer.toJson<double?>(densite),
      'prixUnitaire': serializer.toJson<int>(prixUnitaire),
    };
  }

  MilkCollection copyWith({
    int? id,
    int? eleveurId,
    DateTime? date,
    Value<double?> litresMatin = const Value.absent(),
    Value<double?> litresSoir = const Value.absent(),
    Value<double?> densite = const Value.absent(),
    int? prixUnitaire,
  }) => MilkCollection(
    id: id ?? this.id,
    eleveurId: eleveurId ?? this.eleveurId,
    date: date ?? this.date,
    litresMatin: litresMatin.present ? litresMatin.value : this.litresMatin,
    litresSoir: litresSoir.present ? litresSoir.value : this.litresSoir,
    densite: densite.present ? densite.value : this.densite,
    prixUnitaire: prixUnitaire ?? this.prixUnitaire,
  );
  MilkCollection copyWithCompanion(MilkCollectionsCompanion data) {
    return MilkCollection(
      id: data.id.present ? data.id.value : this.id,
      eleveurId: data.eleveurId.present ? data.eleveurId.value : this.eleveurId,
      date: data.date.present ? data.date.value : this.date,
      litresMatin: data.litresMatin.present
          ? data.litresMatin.value
          : this.litresMatin,
      litresSoir: data.litresSoir.present
          ? data.litresSoir.value
          : this.litresSoir,
      densite: data.densite.present ? data.densite.value : this.densite,
      prixUnitaire: data.prixUnitaire.present
          ? data.prixUnitaire.value
          : this.prixUnitaire,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MilkCollection(')
          ..write('id: $id, ')
          ..write('eleveurId: $eleveurId, ')
          ..write('date: $date, ')
          ..write('litresMatin: $litresMatin, ')
          ..write('litresSoir: $litresSoir, ')
          ..write('densite: $densite, ')
          ..write('prixUnitaire: $prixUnitaire')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    eleveurId,
    date,
    litresMatin,
    litresSoir,
    densite,
    prixUnitaire,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MilkCollection &&
          other.id == this.id &&
          other.eleveurId == this.eleveurId &&
          other.date == this.date &&
          other.litresMatin == this.litresMatin &&
          other.litresSoir == this.litresSoir &&
          other.densite == this.densite &&
          other.prixUnitaire == this.prixUnitaire);
}

class MilkCollectionsCompanion extends UpdateCompanion<MilkCollection> {
  final Value<int> id;
  final Value<int> eleveurId;
  final Value<DateTime> date;
  final Value<double?> litresMatin;
  final Value<double?> litresSoir;
  final Value<double?> densite;
  final Value<int> prixUnitaire;
  const MilkCollectionsCompanion({
    this.id = const Value.absent(),
    this.eleveurId = const Value.absent(),
    this.date = const Value.absent(),
    this.litresMatin = const Value.absent(),
    this.litresSoir = const Value.absent(),
    this.densite = const Value.absent(),
    this.prixUnitaire = const Value.absent(),
  });
  MilkCollectionsCompanion.insert({
    this.id = const Value.absent(),
    required int eleveurId,
    required DateTime date,
    this.litresMatin = const Value.absent(),
    this.litresSoir = const Value.absent(),
    this.densite = const Value.absent(),
    required int prixUnitaire,
  }) : eleveurId = Value(eleveurId),
       date = Value(date),
       prixUnitaire = Value(prixUnitaire);
  static Insertable<MilkCollection> custom({
    Expression<int>? id,
    Expression<int>? eleveurId,
    Expression<DateTime>? date,
    Expression<double>? litresMatin,
    Expression<double>? litresSoir,
    Expression<double>? densite,
    Expression<int>? prixUnitaire,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (eleveurId != null) 'eleveur_id': eleveurId,
      if (date != null) 'date': date,
      if (litresMatin != null) 'litres_matin': litresMatin,
      if (litresSoir != null) 'litres_soir': litresSoir,
      if (densite != null) 'densite': densite,
      if (prixUnitaire != null) 'prix_unitaire': prixUnitaire,
    });
  }

  MilkCollectionsCompanion copyWith({
    Value<int>? id,
    Value<int>? eleveurId,
    Value<DateTime>? date,
    Value<double?>? litresMatin,
    Value<double?>? litresSoir,
    Value<double?>? densite,
    Value<int>? prixUnitaire,
  }) {
    return MilkCollectionsCompanion(
      id: id ?? this.id,
      eleveurId: eleveurId ?? this.eleveurId,
      date: date ?? this.date,
      litresMatin: litresMatin ?? this.litresMatin,
      litresSoir: litresSoir ?? this.litresSoir,
      densite: densite ?? this.densite,
      prixUnitaire: prixUnitaire ?? this.prixUnitaire,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (eleveurId.present) {
      map['eleveur_id'] = Variable<int>(eleveurId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (litresMatin.present) {
      map['litres_matin'] = Variable<double>(litresMatin.value);
    }
    if (litresSoir.present) {
      map['litres_soir'] = Variable<double>(litresSoir.value);
    }
    if (densite.present) {
      map['densite'] = Variable<double>(densite.value);
    }
    if (prixUnitaire.present) {
      map['prix_unitaire'] = Variable<int>(prixUnitaire.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MilkCollectionsCompanion(')
          ..write('id: $id, ')
          ..write('eleveurId: $eleveurId, ')
          ..write('date: $date, ')
          ..write('litresMatin: $litresMatin, ')
          ..write('litresSoir: $litresSoir, ')
          ..write('densite: $densite, ')
          ..write('prixUnitaire: $prixUnitaire')
          ..write(')'))
        .toString();
  }
}

class $MilkDeliveriesTable extends MilkDeliveries
    with TableInfo<$MilkDeliveriesTable, MilkDelivery> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MilkDeliveriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _laiterieIdMeta = const VerificationMeta(
    'laiterieId',
  );
  @override
  late final GeneratedColumn<int> laiterieId = GeneratedColumn<int>(
    'laiterie_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES laiteries (id)',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _litresMeta = const VerificationMeta('litres');
  @override
  late final GeneratedColumn<double> litres = GeneratedColumn<double>(
    'litres',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prixUnitaireMeta = const VerificationMeta(
    'prixUnitaire',
  );
  @override
  late final GeneratedColumn<int> prixUnitaire = GeneratedColumn<int>(
    'prix_unitaire',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    laiterieId,
    date,
    litres,
    prixUnitaire,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'milk_deliveries';
  @override
  VerificationContext validateIntegrity(
    Insertable<MilkDelivery> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('laiterie_id')) {
      context.handle(
        _laiterieIdMeta,
        laiterieId.isAcceptableOrUnknown(data['laiterie_id']!, _laiterieIdMeta),
      );
    } else if (isInserting) {
      context.missing(_laiterieIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('litres')) {
      context.handle(
        _litresMeta,
        litres.isAcceptableOrUnknown(data['litres']!, _litresMeta),
      );
    } else if (isInserting) {
      context.missing(_litresMeta);
    }
    if (data.containsKey('prix_unitaire')) {
      context.handle(
        _prixUnitaireMeta,
        prixUnitaire.isAcceptableOrUnknown(
          data['prix_unitaire']!,
          _prixUnitaireMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_prixUnitaireMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MilkDelivery map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MilkDelivery(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      laiterieId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}laiterie_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      litres: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}litres'],
      )!,
      prixUnitaire: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prix_unitaire'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $MilkDeliveriesTable createAlias(String alias) {
    return $MilkDeliveriesTable(attachedDatabase, alias);
  }
}

class MilkDelivery extends DataClass implements Insertable<MilkDelivery> {
  final int id;
  final int laiterieId;
  final DateTime date;
  final double litres;
  final int prixUnitaire;
  final String? note;
  const MilkDelivery({
    required this.id,
    required this.laiterieId,
    required this.date,
    required this.litres,
    required this.prixUnitaire,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['laiterie_id'] = Variable<int>(laiterieId);
    map['date'] = Variable<DateTime>(date);
    map['litres'] = Variable<double>(litres);
    map['prix_unitaire'] = Variable<int>(prixUnitaire);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  MilkDeliveriesCompanion toCompanion(bool nullToAbsent) {
    return MilkDeliveriesCompanion(
      id: Value(id),
      laiterieId: Value(laiterieId),
      date: Value(date),
      litres: Value(litres),
      prixUnitaire: Value(prixUnitaire),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory MilkDelivery.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MilkDelivery(
      id: serializer.fromJson<int>(json['id']),
      laiterieId: serializer.fromJson<int>(json['laiterieId']),
      date: serializer.fromJson<DateTime>(json['date']),
      litres: serializer.fromJson<double>(json['litres']),
      prixUnitaire: serializer.fromJson<int>(json['prixUnitaire']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'laiterieId': serializer.toJson<int>(laiterieId),
      'date': serializer.toJson<DateTime>(date),
      'litres': serializer.toJson<double>(litres),
      'prixUnitaire': serializer.toJson<int>(prixUnitaire),
      'note': serializer.toJson<String?>(note),
    };
  }

  MilkDelivery copyWith({
    int? id,
    int? laiterieId,
    DateTime? date,
    double? litres,
    int? prixUnitaire,
    Value<String?> note = const Value.absent(),
  }) => MilkDelivery(
    id: id ?? this.id,
    laiterieId: laiterieId ?? this.laiterieId,
    date: date ?? this.date,
    litres: litres ?? this.litres,
    prixUnitaire: prixUnitaire ?? this.prixUnitaire,
    note: note.present ? note.value : this.note,
  );
  MilkDelivery copyWithCompanion(MilkDeliveriesCompanion data) {
    return MilkDelivery(
      id: data.id.present ? data.id.value : this.id,
      laiterieId: data.laiterieId.present
          ? data.laiterieId.value
          : this.laiterieId,
      date: data.date.present ? data.date.value : this.date,
      litres: data.litres.present ? data.litres.value : this.litres,
      prixUnitaire: data.prixUnitaire.present
          ? data.prixUnitaire.value
          : this.prixUnitaire,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MilkDelivery(')
          ..write('id: $id, ')
          ..write('laiterieId: $laiterieId, ')
          ..write('date: $date, ')
          ..write('litres: $litres, ')
          ..write('prixUnitaire: $prixUnitaire, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, laiterieId, date, litres, prixUnitaire, note);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MilkDelivery &&
          other.id == this.id &&
          other.laiterieId == this.laiterieId &&
          other.date == this.date &&
          other.litres == this.litres &&
          other.prixUnitaire == this.prixUnitaire &&
          other.note == this.note);
}

class MilkDeliveriesCompanion extends UpdateCompanion<MilkDelivery> {
  final Value<int> id;
  final Value<int> laiterieId;
  final Value<DateTime> date;
  final Value<double> litres;
  final Value<int> prixUnitaire;
  final Value<String?> note;
  const MilkDeliveriesCompanion({
    this.id = const Value.absent(),
    this.laiterieId = const Value.absent(),
    this.date = const Value.absent(),
    this.litres = const Value.absent(),
    this.prixUnitaire = const Value.absent(),
    this.note = const Value.absent(),
  });
  MilkDeliveriesCompanion.insert({
    this.id = const Value.absent(),
    required int laiterieId,
    required DateTime date,
    required double litres,
    required int prixUnitaire,
    this.note = const Value.absent(),
  }) : laiterieId = Value(laiterieId),
       date = Value(date),
       litres = Value(litres),
       prixUnitaire = Value(prixUnitaire);
  static Insertable<MilkDelivery> custom({
    Expression<int>? id,
    Expression<int>? laiterieId,
    Expression<DateTime>? date,
    Expression<double>? litres,
    Expression<int>? prixUnitaire,
    Expression<String>? note,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (laiterieId != null) 'laiterie_id': laiterieId,
      if (date != null) 'date': date,
      if (litres != null) 'litres': litres,
      if (prixUnitaire != null) 'prix_unitaire': prixUnitaire,
      if (note != null) 'note': note,
    });
  }

  MilkDeliveriesCompanion copyWith({
    Value<int>? id,
    Value<int>? laiterieId,
    Value<DateTime>? date,
    Value<double>? litres,
    Value<int>? prixUnitaire,
    Value<String?>? note,
  }) {
    return MilkDeliveriesCompanion(
      id: id ?? this.id,
      laiterieId: laiterieId ?? this.laiterieId,
      date: date ?? this.date,
      litres: litres ?? this.litres,
      prixUnitaire: prixUnitaire ?? this.prixUnitaire,
      note: note ?? this.note,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (laiterieId.present) {
      map['laiterie_id'] = Variable<int>(laiterieId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (litres.present) {
      map['litres'] = Variable<double>(litres.value);
    }
    if (prixUnitaire.present) {
      map['prix_unitaire'] = Variable<int>(prixUnitaire.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MilkDeliveriesCompanion(')
          ..write('id: $id, ')
          ..write('laiterieId: $laiterieId, ')
          ..write('date: $date, ')
          ..write('litres: $litres, ')
          ..write('prixUnitaire: $prixUnitaire, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }
}

class $MilkStatementsTable extends MilkStatements
    with TableInfo<$MilkStatementsTable, MilkStatement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MilkStatementsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _eleveurIdMeta = const VerificationMeta(
    'eleveurId',
  );
  @override
  late final GeneratedColumn<int> eleveurId = GeneratedColumn<int>(
    'eleveur_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES eleveurs (id)',
    ),
  );
  static const VerificationMeta _periodStartMeta = const VerificationMeta(
    'periodStart',
  );
  @override
  late final GeneratedColumn<DateTime> periodStart = GeneratedColumn<DateTime>(
    'period_start',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodEndMeta = const VerificationMeta(
    'periodEnd',
  );
  @override
  late final GeneratedColumn<DateTime> periodEnd = GeneratedColumn<DateTime>(
    'period_end',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalLitresMeta = const VerificationMeta(
    'totalLitres',
  );
  @override
  late final GeneratedColumn<double> totalLitres = GeneratedColumn<double>(
    'total_litres',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _montantLaitMeta = const VerificationMeta(
    'montantLait',
  );
  @override
  late final GeneratedColumn<int> montantLait = GeneratedColumn<int>(
    'montant_lait',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _primesMeta = const VerificationMeta('primes');
  @override
  late final GeneratedColumn<int> primes = GeneratedColumn<int>(
    'primes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deductionAlimentsMeta = const VerificationMeta(
    'deductionAliments',
  );
  @override
  late final GeneratedColumn<int> deductionAliments = GeneratedColumn<int>(
    'deduction_aliments',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _netMeta = const VerificationMeta('net');
  @override
  late final GeneratedColumn<int> net = GeneratedColumn<int>(
    'net',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statutMeta = const VerificationMeta('statut');
  @override
  late final GeneratedColumn<String> statut = GeneratedColumn<String>(
    'statut',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('DRAFT'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    eleveurId,
    periodStart,
    periodEnd,
    totalLitres,
    montantLait,
    primes,
    deductionAliments,
    net,
    statut,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'milk_statements';
  @override
  VerificationContext validateIntegrity(
    Insertable<MilkStatement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('eleveur_id')) {
      context.handle(
        _eleveurIdMeta,
        eleveurId.isAcceptableOrUnknown(data['eleveur_id']!, _eleveurIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eleveurIdMeta);
    }
    if (data.containsKey('period_start')) {
      context.handle(
        _periodStartMeta,
        periodStart.isAcceptableOrUnknown(
          data['period_start']!,
          _periodStartMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_periodStartMeta);
    }
    if (data.containsKey('period_end')) {
      context.handle(
        _periodEndMeta,
        periodEnd.isAcceptableOrUnknown(data['period_end']!, _periodEndMeta),
      );
    } else if (isInserting) {
      context.missing(_periodEndMeta);
    }
    if (data.containsKey('total_litres')) {
      context.handle(
        _totalLitresMeta,
        totalLitres.isAcceptableOrUnknown(
          data['total_litres']!,
          _totalLitresMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalLitresMeta);
    }
    if (data.containsKey('montant_lait')) {
      context.handle(
        _montantLaitMeta,
        montantLait.isAcceptableOrUnknown(
          data['montant_lait']!,
          _montantLaitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_montantLaitMeta);
    }
    if (data.containsKey('primes')) {
      context.handle(
        _primesMeta,
        primes.isAcceptableOrUnknown(data['primes']!, _primesMeta),
      );
    }
    if (data.containsKey('deduction_aliments')) {
      context.handle(
        _deductionAlimentsMeta,
        deductionAliments.isAcceptableOrUnknown(
          data['deduction_aliments']!,
          _deductionAlimentsMeta,
        ),
      );
    }
    if (data.containsKey('net')) {
      context.handle(
        _netMeta,
        net.isAcceptableOrUnknown(data['net']!, _netMeta),
      );
    } else if (isInserting) {
      context.missing(_netMeta);
    }
    if (data.containsKey('statut')) {
      context.handle(
        _statutMeta,
        statut.isAcceptableOrUnknown(data['statut']!, _statutMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MilkStatement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MilkStatement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      eleveurId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}eleveur_id'],
      )!,
      periodStart: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}period_start'],
      )!,
      periodEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}period_end'],
      )!,
      totalLitres: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_litres'],
      )!,
      montantLait: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}montant_lait'],
      )!,
      primes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}primes'],
      )!,
      deductionAliments: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deduction_aliments'],
      )!,
      net: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}net'],
      )!,
      statut: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}statut'],
      )!,
    );
  }

  @override
  $MilkStatementsTable createAlias(String alias) {
    return $MilkStatementsTable(attachedDatabase, alias);
  }
}

class MilkStatement extends DataClass implements Insertable<MilkStatement> {
  final int id;
  final int eleveurId;
  final DateTime periodStart;
  final DateTime periodEnd;
  final double totalLitres;
  final int montantLait;
  final int primes;
  final int deductionAliments;
  final int net;

  /// DRAFT / VALIDATED / PAID
  final String statut;
  const MilkStatement({
    required this.id,
    required this.eleveurId,
    required this.periodStart,
    required this.periodEnd,
    required this.totalLitres,
    required this.montantLait,
    required this.primes,
    required this.deductionAliments,
    required this.net,
    required this.statut,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['eleveur_id'] = Variable<int>(eleveurId);
    map['period_start'] = Variable<DateTime>(periodStart);
    map['period_end'] = Variable<DateTime>(periodEnd);
    map['total_litres'] = Variable<double>(totalLitres);
    map['montant_lait'] = Variable<int>(montantLait);
    map['primes'] = Variable<int>(primes);
    map['deduction_aliments'] = Variable<int>(deductionAliments);
    map['net'] = Variable<int>(net);
    map['statut'] = Variable<String>(statut);
    return map;
  }

  MilkStatementsCompanion toCompanion(bool nullToAbsent) {
    return MilkStatementsCompanion(
      id: Value(id),
      eleveurId: Value(eleveurId),
      periodStart: Value(periodStart),
      periodEnd: Value(periodEnd),
      totalLitres: Value(totalLitres),
      montantLait: Value(montantLait),
      primes: Value(primes),
      deductionAliments: Value(deductionAliments),
      net: Value(net),
      statut: Value(statut),
    );
  }

  factory MilkStatement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MilkStatement(
      id: serializer.fromJson<int>(json['id']),
      eleveurId: serializer.fromJson<int>(json['eleveurId']),
      periodStart: serializer.fromJson<DateTime>(json['periodStart']),
      periodEnd: serializer.fromJson<DateTime>(json['periodEnd']),
      totalLitres: serializer.fromJson<double>(json['totalLitres']),
      montantLait: serializer.fromJson<int>(json['montantLait']),
      primes: serializer.fromJson<int>(json['primes']),
      deductionAliments: serializer.fromJson<int>(json['deductionAliments']),
      net: serializer.fromJson<int>(json['net']),
      statut: serializer.fromJson<String>(json['statut']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'eleveurId': serializer.toJson<int>(eleveurId),
      'periodStart': serializer.toJson<DateTime>(periodStart),
      'periodEnd': serializer.toJson<DateTime>(periodEnd),
      'totalLitres': serializer.toJson<double>(totalLitres),
      'montantLait': serializer.toJson<int>(montantLait),
      'primes': serializer.toJson<int>(primes),
      'deductionAliments': serializer.toJson<int>(deductionAliments),
      'net': serializer.toJson<int>(net),
      'statut': serializer.toJson<String>(statut),
    };
  }

  MilkStatement copyWith({
    int? id,
    int? eleveurId,
    DateTime? periodStart,
    DateTime? periodEnd,
    double? totalLitres,
    int? montantLait,
    int? primes,
    int? deductionAliments,
    int? net,
    String? statut,
  }) => MilkStatement(
    id: id ?? this.id,
    eleveurId: eleveurId ?? this.eleveurId,
    periodStart: periodStart ?? this.periodStart,
    periodEnd: periodEnd ?? this.periodEnd,
    totalLitres: totalLitres ?? this.totalLitres,
    montantLait: montantLait ?? this.montantLait,
    primes: primes ?? this.primes,
    deductionAliments: deductionAliments ?? this.deductionAliments,
    net: net ?? this.net,
    statut: statut ?? this.statut,
  );
  MilkStatement copyWithCompanion(MilkStatementsCompanion data) {
    return MilkStatement(
      id: data.id.present ? data.id.value : this.id,
      eleveurId: data.eleveurId.present ? data.eleveurId.value : this.eleveurId,
      periodStart: data.periodStart.present
          ? data.periodStart.value
          : this.periodStart,
      periodEnd: data.periodEnd.present ? data.periodEnd.value : this.periodEnd,
      totalLitres: data.totalLitres.present
          ? data.totalLitres.value
          : this.totalLitres,
      montantLait: data.montantLait.present
          ? data.montantLait.value
          : this.montantLait,
      primes: data.primes.present ? data.primes.value : this.primes,
      deductionAliments: data.deductionAliments.present
          ? data.deductionAliments.value
          : this.deductionAliments,
      net: data.net.present ? data.net.value : this.net,
      statut: data.statut.present ? data.statut.value : this.statut,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MilkStatement(')
          ..write('id: $id, ')
          ..write('eleveurId: $eleveurId, ')
          ..write('periodStart: $periodStart, ')
          ..write('periodEnd: $periodEnd, ')
          ..write('totalLitres: $totalLitres, ')
          ..write('montantLait: $montantLait, ')
          ..write('primes: $primes, ')
          ..write('deductionAliments: $deductionAliments, ')
          ..write('net: $net, ')
          ..write('statut: $statut')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    eleveurId,
    periodStart,
    periodEnd,
    totalLitres,
    montantLait,
    primes,
    deductionAliments,
    net,
    statut,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MilkStatement &&
          other.id == this.id &&
          other.eleveurId == this.eleveurId &&
          other.periodStart == this.periodStart &&
          other.periodEnd == this.periodEnd &&
          other.totalLitres == this.totalLitres &&
          other.montantLait == this.montantLait &&
          other.primes == this.primes &&
          other.deductionAliments == this.deductionAliments &&
          other.net == this.net &&
          other.statut == this.statut);
}

class MilkStatementsCompanion extends UpdateCompanion<MilkStatement> {
  final Value<int> id;
  final Value<int> eleveurId;
  final Value<DateTime> periodStart;
  final Value<DateTime> periodEnd;
  final Value<double> totalLitres;
  final Value<int> montantLait;
  final Value<int> primes;
  final Value<int> deductionAliments;
  final Value<int> net;
  final Value<String> statut;
  const MilkStatementsCompanion({
    this.id = const Value.absent(),
    this.eleveurId = const Value.absent(),
    this.periodStart = const Value.absent(),
    this.periodEnd = const Value.absent(),
    this.totalLitres = const Value.absent(),
    this.montantLait = const Value.absent(),
    this.primes = const Value.absent(),
    this.deductionAliments = const Value.absent(),
    this.net = const Value.absent(),
    this.statut = const Value.absent(),
  });
  MilkStatementsCompanion.insert({
    this.id = const Value.absent(),
    required int eleveurId,
    required DateTime periodStart,
    required DateTime periodEnd,
    required double totalLitres,
    required int montantLait,
    this.primes = const Value.absent(),
    this.deductionAliments = const Value.absent(),
    required int net,
    this.statut = const Value.absent(),
  }) : eleveurId = Value(eleveurId),
       periodStart = Value(periodStart),
       periodEnd = Value(periodEnd),
       totalLitres = Value(totalLitres),
       montantLait = Value(montantLait),
       net = Value(net);
  static Insertable<MilkStatement> custom({
    Expression<int>? id,
    Expression<int>? eleveurId,
    Expression<DateTime>? periodStart,
    Expression<DateTime>? periodEnd,
    Expression<double>? totalLitres,
    Expression<int>? montantLait,
    Expression<int>? primes,
    Expression<int>? deductionAliments,
    Expression<int>? net,
    Expression<String>? statut,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (eleveurId != null) 'eleveur_id': eleveurId,
      if (periodStart != null) 'period_start': periodStart,
      if (periodEnd != null) 'period_end': periodEnd,
      if (totalLitres != null) 'total_litres': totalLitres,
      if (montantLait != null) 'montant_lait': montantLait,
      if (primes != null) 'primes': primes,
      if (deductionAliments != null) 'deduction_aliments': deductionAliments,
      if (net != null) 'net': net,
      if (statut != null) 'statut': statut,
    });
  }

  MilkStatementsCompanion copyWith({
    Value<int>? id,
    Value<int>? eleveurId,
    Value<DateTime>? periodStart,
    Value<DateTime>? periodEnd,
    Value<double>? totalLitres,
    Value<int>? montantLait,
    Value<int>? primes,
    Value<int>? deductionAliments,
    Value<int>? net,
    Value<String>? statut,
  }) {
    return MilkStatementsCompanion(
      id: id ?? this.id,
      eleveurId: eleveurId ?? this.eleveurId,
      periodStart: periodStart ?? this.periodStart,
      periodEnd: periodEnd ?? this.periodEnd,
      totalLitres: totalLitres ?? this.totalLitres,
      montantLait: montantLait ?? this.montantLait,
      primes: primes ?? this.primes,
      deductionAliments: deductionAliments ?? this.deductionAliments,
      net: net ?? this.net,
      statut: statut ?? this.statut,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (eleveurId.present) {
      map['eleveur_id'] = Variable<int>(eleveurId.value);
    }
    if (periodStart.present) {
      map['period_start'] = Variable<DateTime>(periodStart.value);
    }
    if (periodEnd.present) {
      map['period_end'] = Variable<DateTime>(periodEnd.value);
    }
    if (totalLitres.present) {
      map['total_litres'] = Variable<double>(totalLitres.value);
    }
    if (montantLait.present) {
      map['montant_lait'] = Variable<int>(montantLait.value);
    }
    if (primes.present) {
      map['primes'] = Variable<int>(primes.value);
    }
    if (deductionAliments.present) {
      map['deduction_aliments'] = Variable<int>(deductionAliments.value);
    }
    if (net.present) {
      map['net'] = Variable<int>(net.value);
    }
    if (statut.present) {
      map['statut'] = Variable<String>(statut.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MilkStatementsCompanion(')
          ..write('id: $id, ')
          ..write('eleveurId: $eleveurId, ')
          ..write('periodStart: $periodStart, ')
          ..write('periodEnd: $periodEnd, ')
          ..write('totalLitres: $totalLitres, ')
          ..write('montantLait: $montantLait, ')
          ..write('primes: $primes, ')
          ..write('deductionAliments: $deductionAliments, ')
          ..write('net: $net, ')
          ..write('statut: $statut')
          ..write(')'))
        .toString();
  }
}

class $TiersMovementsTable extends TiersMovements
    with TableInfo<$TiersMovementsTable, TiersMovement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TiersMovementsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _tiersTypeMeta = const VerificationMeta(
    'tiersType',
  );
  @override
  late final GeneratedColumn<String> tiersType = GeneratedColumn<String>(
    'tiers_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tiersIdMeta = const VerificationMeta(
    'tiersId',
  );
  @override
  late final GeneratedColumn<int> tiersId = GeneratedColumn<int>(
    'tiers_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _debitMeta = const VerificationMeta('debit');
  @override
  late final GeneratedColumn<int> debit = GeneratedColumn<int>(
    'debit',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _creditMeta = const VerificationMeta('credit');
  @override
  late final GeneratedColumn<int> credit = GeneratedColumn<int>(
    'credit',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sourceTypeMeta = const VerificationMeta(
    'sourceType',
  );
  @override
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
    'source_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<int> sourceId = GeneratedColumn<int>(
    'source_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _libelleMeta = const VerificationMeta(
    'libelle',
  );
  @override
  late final GeneratedColumn<String> libelle = GeneratedColumn<String>(
    'libelle',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tiersType,
    tiersId,
    date,
    debit,
    credit,
    sourceType,
    sourceId,
    libelle,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tiers_movements';
  @override
  VerificationContext validateIntegrity(
    Insertable<TiersMovement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('tiers_type')) {
      context.handle(
        _tiersTypeMeta,
        tiersType.isAcceptableOrUnknown(data['tiers_type']!, _tiersTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_tiersTypeMeta);
    }
    if (data.containsKey('tiers_id')) {
      context.handle(
        _tiersIdMeta,
        tiersId.isAcceptableOrUnknown(data['tiers_id']!, _tiersIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tiersIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('debit')) {
      context.handle(
        _debitMeta,
        debit.isAcceptableOrUnknown(data['debit']!, _debitMeta),
      );
    }
    if (data.containsKey('credit')) {
      context.handle(
        _creditMeta,
        credit.isAcceptableOrUnknown(data['credit']!, _creditMeta),
      );
    }
    if (data.containsKey('source_type')) {
      context.handle(
        _sourceTypeMeta,
        sourceType.isAcceptableOrUnknown(data['source_type']!, _sourceTypeMeta),
      );
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    }
    if (data.containsKey('libelle')) {
      context.handle(
        _libelleMeta,
        libelle.isAcceptableOrUnknown(data['libelle']!, _libelleMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TiersMovement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TiersMovement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      tiersType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tiers_type'],
      )!,
      tiersId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tiers_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      debit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}debit'],
      )!,
      credit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credit'],
      )!,
      sourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_type'],
      ),
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_id'],
      ),
      libelle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}libelle'],
      ),
    );
  }

  @override
  $TiersMovementsTable createAlias(String alias) {
    return $TiersMovementsTable(attachedDatabase, alias);
  }
}

class TiersMovement extends DataClass implements Insertable<TiersMovement> {
  final int id;
  final String tiersType;
  final int tiersId;
  final DateTime date;
  final int debit;
  final int credit;

  /// e.g. VENTE / ACHAT / MILK_STATEMENT / PAIEMENT
  final String? sourceType;
  final int? sourceId;
  final String? libelle;
  const TiersMovement({
    required this.id,
    required this.tiersType,
    required this.tiersId,
    required this.date,
    required this.debit,
    required this.credit,
    this.sourceType,
    this.sourceId,
    this.libelle,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['tiers_type'] = Variable<String>(tiersType);
    map['tiers_id'] = Variable<int>(tiersId);
    map['date'] = Variable<DateTime>(date);
    map['debit'] = Variable<int>(debit);
    map['credit'] = Variable<int>(credit);
    if (!nullToAbsent || sourceType != null) {
      map['source_type'] = Variable<String>(sourceType);
    }
    if (!nullToAbsent || sourceId != null) {
      map['source_id'] = Variable<int>(sourceId);
    }
    if (!nullToAbsent || libelle != null) {
      map['libelle'] = Variable<String>(libelle);
    }
    return map;
  }

  TiersMovementsCompanion toCompanion(bool nullToAbsent) {
    return TiersMovementsCompanion(
      id: Value(id),
      tiersType: Value(tiersType),
      tiersId: Value(tiersId),
      date: Value(date),
      debit: Value(debit),
      credit: Value(credit),
      sourceType: sourceType == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceType),
      sourceId: sourceId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceId),
      libelle: libelle == null && nullToAbsent
          ? const Value.absent()
          : Value(libelle),
    );
  }

  factory TiersMovement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TiersMovement(
      id: serializer.fromJson<int>(json['id']),
      tiersType: serializer.fromJson<String>(json['tiersType']),
      tiersId: serializer.fromJson<int>(json['tiersId']),
      date: serializer.fromJson<DateTime>(json['date']),
      debit: serializer.fromJson<int>(json['debit']),
      credit: serializer.fromJson<int>(json['credit']),
      sourceType: serializer.fromJson<String?>(json['sourceType']),
      sourceId: serializer.fromJson<int?>(json['sourceId']),
      libelle: serializer.fromJson<String?>(json['libelle']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'tiersType': serializer.toJson<String>(tiersType),
      'tiersId': serializer.toJson<int>(tiersId),
      'date': serializer.toJson<DateTime>(date),
      'debit': serializer.toJson<int>(debit),
      'credit': serializer.toJson<int>(credit),
      'sourceType': serializer.toJson<String?>(sourceType),
      'sourceId': serializer.toJson<int?>(sourceId),
      'libelle': serializer.toJson<String?>(libelle),
    };
  }

  TiersMovement copyWith({
    int? id,
    String? tiersType,
    int? tiersId,
    DateTime? date,
    int? debit,
    int? credit,
    Value<String?> sourceType = const Value.absent(),
    Value<int?> sourceId = const Value.absent(),
    Value<String?> libelle = const Value.absent(),
  }) => TiersMovement(
    id: id ?? this.id,
    tiersType: tiersType ?? this.tiersType,
    tiersId: tiersId ?? this.tiersId,
    date: date ?? this.date,
    debit: debit ?? this.debit,
    credit: credit ?? this.credit,
    sourceType: sourceType.present ? sourceType.value : this.sourceType,
    sourceId: sourceId.present ? sourceId.value : this.sourceId,
    libelle: libelle.present ? libelle.value : this.libelle,
  );
  TiersMovement copyWithCompanion(TiersMovementsCompanion data) {
    return TiersMovement(
      id: data.id.present ? data.id.value : this.id,
      tiersType: data.tiersType.present ? data.tiersType.value : this.tiersType,
      tiersId: data.tiersId.present ? data.tiersId.value : this.tiersId,
      date: data.date.present ? data.date.value : this.date,
      debit: data.debit.present ? data.debit.value : this.debit,
      credit: data.credit.present ? data.credit.value : this.credit,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      libelle: data.libelle.present ? data.libelle.value : this.libelle,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TiersMovement(')
          ..write('id: $id, ')
          ..write('tiersType: $tiersType, ')
          ..write('tiersId: $tiersId, ')
          ..write('date: $date, ')
          ..write('debit: $debit, ')
          ..write('credit: $credit, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceId: $sourceId, ')
          ..write('libelle: $libelle')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tiersType,
    tiersId,
    date,
    debit,
    credit,
    sourceType,
    sourceId,
    libelle,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TiersMovement &&
          other.id == this.id &&
          other.tiersType == this.tiersType &&
          other.tiersId == this.tiersId &&
          other.date == this.date &&
          other.debit == this.debit &&
          other.credit == this.credit &&
          other.sourceType == this.sourceType &&
          other.sourceId == this.sourceId &&
          other.libelle == this.libelle);
}

class TiersMovementsCompanion extends UpdateCompanion<TiersMovement> {
  final Value<int> id;
  final Value<String> tiersType;
  final Value<int> tiersId;
  final Value<DateTime> date;
  final Value<int> debit;
  final Value<int> credit;
  final Value<String?> sourceType;
  final Value<int?> sourceId;
  final Value<String?> libelle;
  const TiersMovementsCompanion({
    this.id = const Value.absent(),
    this.tiersType = const Value.absent(),
    this.tiersId = const Value.absent(),
    this.date = const Value.absent(),
    this.debit = const Value.absent(),
    this.credit = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.libelle = const Value.absent(),
  });
  TiersMovementsCompanion.insert({
    this.id = const Value.absent(),
    required String tiersType,
    required int tiersId,
    required DateTime date,
    this.debit = const Value.absent(),
    this.credit = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.libelle = const Value.absent(),
  }) : tiersType = Value(tiersType),
       tiersId = Value(tiersId),
       date = Value(date);
  static Insertable<TiersMovement> custom({
    Expression<int>? id,
    Expression<String>? tiersType,
    Expression<int>? tiersId,
    Expression<DateTime>? date,
    Expression<int>? debit,
    Expression<int>? credit,
    Expression<String>? sourceType,
    Expression<int>? sourceId,
    Expression<String>? libelle,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tiersType != null) 'tiers_type': tiersType,
      if (tiersId != null) 'tiers_id': tiersId,
      if (date != null) 'date': date,
      if (debit != null) 'debit': debit,
      if (credit != null) 'credit': credit,
      if (sourceType != null) 'source_type': sourceType,
      if (sourceId != null) 'source_id': sourceId,
      if (libelle != null) 'libelle': libelle,
    });
  }

  TiersMovementsCompanion copyWith({
    Value<int>? id,
    Value<String>? tiersType,
    Value<int>? tiersId,
    Value<DateTime>? date,
    Value<int>? debit,
    Value<int>? credit,
    Value<String?>? sourceType,
    Value<int?>? sourceId,
    Value<String?>? libelle,
  }) {
    return TiersMovementsCompanion(
      id: id ?? this.id,
      tiersType: tiersType ?? this.tiersType,
      tiersId: tiersId ?? this.tiersId,
      date: date ?? this.date,
      debit: debit ?? this.debit,
      credit: credit ?? this.credit,
      sourceType: sourceType ?? this.sourceType,
      sourceId: sourceId ?? this.sourceId,
      libelle: libelle ?? this.libelle,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (tiersType.present) {
      map['tiers_type'] = Variable<String>(tiersType.value);
    }
    if (tiersId.present) {
      map['tiers_id'] = Variable<int>(tiersId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (debit.present) {
      map['debit'] = Variable<int>(debit.value);
    }
    if (credit.present) {
      map['credit'] = Variable<int>(credit.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<int>(sourceId.value);
    }
    if (libelle.present) {
      map['libelle'] = Variable<String>(libelle.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TiersMovementsCompanion(')
          ..write('id: $id, ')
          ..write('tiersType: $tiersType, ')
          ..write('tiersId: $tiersId, ')
          ..write('date: $date, ')
          ..write('debit: $debit, ')
          ..write('credit: $credit, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceId: $sourceId, ')
          ..write('libelle: $libelle')
          ..write(')'))
        .toString();
  }
}

class $CashMovementsTable extends CashMovements
    with TableInfo<$CashMovementsTable, CashMovement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CashMovementsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _montantMeta = const VerificationMeta(
    'montant',
  );
  @override
  late final GeneratedColumn<int> montant = GeneratedColumn<int>(
    'montant',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceTypeMeta = const VerificationMeta(
    'sourceType',
  );
  @override
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
    'source_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<int> sourceId = GeneratedColumn<int>(
    'source_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _libelleMeta = const VerificationMeta(
    'libelle',
  );
  @override
  late final GeneratedColumn<String> libelle = GeneratedColumn<String>(
    'libelle',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<int> userId = GeneratedColumn<int>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    date,
    type,
    montant,
    sourceType,
    sourceId,
    libelle,
    userId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cash_movements';
  @override
  VerificationContext validateIntegrity(
    Insertable<CashMovement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('montant')) {
      context.handle(
        _montantMeta,
        montant.isAcceptableOrUnknown(data['montant']!, _montantMeta),
      );
    } else if (isInserting) {
      context.missing(_montantMeta);
    }
    if (data.containsKey('source_type')) {
      context.handle(
        _sourceTypeMeta,
        sourceType.isAcceptableOrUnknown(data['source_type']!, _sourceTypeMeta),
      );
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    }
    if (data.containsKey('libelle')) {
      context.handle(
        _libelleMeta,
        libelle.isAcceptableOrUnknown(data['libelle']!, _libelleMeta),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CashMovement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CashMovement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      montant: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}montant'],
      )!,
      sourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_type'],
      ),
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_id'],
      ),
      libelle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}libelle'],
      ),
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_id'],
      )!,
    );
  }

  @override
  $CashMovementsTable createAlias(String alias) {
    return $CashMovementsTable(attachedDatabase, alias);
  }
}

class CashMovement extends DataClass implements Insertable<CashMovement> {
  final int id;
  final DateTime date;

  /// IN / OUT
  final String type;
  final int montant;

  /// e.g. VENTE / EXPENSE / MILK_PAYMENT / MANUAL
  final String? sourceType;
  final int? sourceId;
  final String? libelle;
  final int userId;
  const CashMovement({
    required this.id,
    required this.date,
    required this.type,
    required this.montant,
    this.sourceType,
    this.sourceId,
    this.libelle,
    required this.userId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<DateTime>(date);
    map['type'] = Variable<String>(type);
    map['montant'] = Variable<int>(montant);
    if (!nullToAbsent || sourceType != null) {
      map['source_type'] = Variable<String>(sourceType);
    }
    if (!nullToAbsent || sourceId != null) {
      map['source_id'] = Variable<int>(sourceId);
    }
    if (!nullToAbsent || libelle != null) {
      map['libelle'] = Variable<String>(libelle);
    }
    map['user_id'] = Variable<int>(userId);
    return map;
  }

  CashMovementsCompanion toCompanion(bool nullToAbsent) {
    return CashMovementsCompanion(
      id: Value(id),
      date: Value(date),
      type: Value(type),
      montant: Value(montant),
      sourceType: sourceType == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceType),
      sourceId: sourceId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceId),
      libelle: libelle == null && nullToAbsent
          ? const Value.absent()
          : Value(libelle),
      userId: Value(userId),
    );
  }

  factory CashMovement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CashMovement(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<DateTime>(json['date']),
      type: serializer.fromJson<String>(json['type']),
      montant: serializer.fromJson<int>(json['montant']),
      sourceType: serializer.fromJson<String?>(json['sourceType']),
      sourceId: serializer.fromJson<int?>(json['sourceId']),
      libelle: serializer.fromJson<String?>(json['libelle']),
      userId: serializer.fromJson<int>(json['userId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<DateTime>(date),
      'type': serializer.toJson<String>(type),
      'montant': serializer.toJson<int>(montant),
      'sourceType': serializer.toJson<String?>(sourceType),
      'sourceId': serializer.toJson<int?>(sourceId),
      'libelle': serializer.toJson<String?>(libelle),
      'userId': serializer.toJson<int>(userId),
    };
  }

  CashMovement copyWith({
    int? id,
    DateTime? date,
    String? type,
    int? montant,
    Value<String?> sourceType = const Value.absent(),
    Value<int?> sourceId = const Value.absent(),
    Value<String?> libelle = const Value.absent(),
    int? userId,
  }) => CashMovement(
    id: id ?? this.id,
    date: date ?? this.date,
    type: type ?? this.type,
    montant: montant ?? this.montant,
    sourceType: sourceType.present ? sourceType.value : this.sourceType,
    sourceId: sourceId.present ? sourceId.value : this.sourceId,
    libelle: libelle.present ? libelle.value : this.libelle,
    userId: userId ?? this.userId,
  );
  CashMovement copyWithCompanion(CashMovementsCompanion data) {
    return CashMovement(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      type: data.type.present ? data.type.value : this.type,
      montant: data.montant.present ? data.montant.value : this.montant,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      libelle: data.libelle.present ? data.libelle.value : this.libelle,
      userId: data.userId.present ? data.userId.value : this.userId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CashMovement(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('type: $type, ')
          ..write('montant: $montant, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceId: $sourceId, ')
          ..write('libelle: $libelle, ')
          ..write('userId: $userId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    date,
    type,
    montant,
    sourceType,
    sourceId,
    libelle,
    userId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CashMovement &&
          other.id == this.id &&
          other.date == this.date &&
          other.type == this.type &&
          other.montant == this.montant &&
          other.sourceType == this.sourceType &&
          other.sourceId == this.sourceId &&
          other.libelle == this.libelle &&
          other.userId == this.userId);
}

class CashMovementsCompanion extends UpdateCompanion<CashMovement> {
  final Value<int> id;
  final Value<DateTime> date;
  final Value<String> type;
  final Value<int> montant;
  final Value<String?> sourceType;
  final Value<int?> sourceId;
  final Value<String?> libelle;
  final Value<int> userId;
  const CashMovementsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.type = const Value.absent(),
    this.montant = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.libelle = const Value.absent(),
    this.userId = const Value.absent(),
  });
  CashMovementsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime date,
    required String type,
    required int montant,
    this.sourceType = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.libelle = const Value.absent(),
    required int userId,
  }) : date = Value(date),
       type = Value(type),
       montant = Value(montant),
       userId = Value(userId);
  static Insertable<CashMovement> custom({
    Expression<int>? id,
    Expression<DateTime>? date,
    Expression<String>? type,
    Expression<int>? montant,
    Expression<String>? sourceType,
    Expression<int>? sourceId,
    Expression<String>? libelle,
    Expression<int>? userId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (type != null) 'type': type,
      if (montant != null) 'montant': montant,
      if (sourceType != null) 'source_type': sourceType,
      if (sourceId != null) 'source_id': sourceId,
      if (libelle != null) 'libelle': libelle,
      if (userId != null) 'user_id': userId,
    });
  }

  CashMovementsCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? date,
    Value<String>? type,
    Value<int>? montant,
    Value<String?>? sourceType,
    Value<int?>? sourceId,
    Value<String?>? libelle,
    Value<int>? userId,
  }) {
    return CashMovementsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      type: type ?? this.type,
      montant: montant ?? this.montant,
      sourceType: sourceType ?? this.sourceType,
      sourceId: sourceId ?? this.sourceId,
      libelle: libelle ?? this.libelle,
      userId: userId ?? this.userId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (montant.present) {
      map['montant'] = Variable<int>(montant.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<int>(sourceId.value);
    }
    if (libelle.present) {
      map['libelle'] = Variable<String>(libelle.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<int>(userId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CashMovementsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('type: $type, ')
          ..write('montant: $montant, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceId: $sourceId, ')
          ..write('libelle: $libelle, ')
          ..write('userId: $userId')
          ..write(')'))
        .toString();
  }
}

class $ExpenseCategoriesTable extends ExpenseCategories
    with TableInfo<$ExpenseCategoriesTable, ExpenseCategory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpenseCategoriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
    'nom',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  List<GeneratedColumn> get $columns => [id, nom];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expense_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExpenseCategory> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nom')) {
      context.handle(
        _nomMeta,
        nom.isAcceptableOrUnknown(data['nom']!, _nomMeta),
      );
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExpenseCategory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpenseCategory(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom'],
      )!,
    );
  }

  @override
  $ExpenseCategoriesTable createAlias(String alias) {
    return $ExpenseCategoriesTable(attachedDatabase, alias);
  }
}

class ExpenseCategory extends DataClass implements Insertable<ExpenseCategory> {
  final int id;
  final String nom;
  const ExpenseCategory({required this.id, required this.nom});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nom'] = Variable<String>(nom);
    return map;
  }

  ExpenseCategoriesCompanion toCompanion(bool nullToAbsent) {
    return ExpenseCategoriesCompanion(id: Value(id), nom: Value(nom));
  }

  factory ExpenseCategory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpenseCategory(
      id: serializer.fromJson<int>(json['id']),
      nom: serializer.fromJson<String>(json['nom']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nom': serializer.toJson<String>(nom),
    };
  }

  ExpenseCategory copyWith({int? id, String? nom}) =>
      ExpenseCategory(id: id ?? this.id, nom: nom ?? this.nom);
  ExpenseCategory copyWithCompanion(ExpenseCategoriesCompanion data) {
    return ExpenseCategory(
      id: data.id.present ? data.id.value : this.id,
      nom: data.nom.present ? data.nom.value : this.nom,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseCategory(')
          ..write('id: $id, ')
          ..write('nom: $nom')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nom);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpenseCategory &&
          other.id == this.id &&
          other.nom == this.nom);
}

class ExpenseCategoriesCompanion extends UpdateCompanion<ExpenseCategory> {
  final Value<int> id;
  final Value<String> nom;
  const ExpenseCategoriesCompanion({
    this.id = const Value.absent(),
    this.nom = const Value.absent(),
  });
  ExpenseCategoriesCompanion.insert({
    this.id = const Value.absent(),
    required String nom,
  }) : nom = Value(nom);
  static Insertable<ExpenseCategory> custom({
    Expression<int>? id,
    Expression<String>? nom,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nom != null) 'nom': nom,
    });
  }

  ExpenseCategoriesCompanion copyWith({Value<int>? id, Value<String>? nom}) {
    return ExpenseCategoriesCompanion(id: id ?? this.id, nom: nom ?? this.nom);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseCategoriesCompanion(')
          ..write('id: $id, ')
          ..write('nom: $nom')
          ..write(')'))
        .toString();
  }
}

class $ExpensesTable extends Expenses with TableInfo<$ExpensesTable, Expense> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpensesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES expense_categories (id)',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _montantMeta = const VerificationMeta(
    'montant',
  );
  @override
  late final GeneratedColumn<int> montant = GeneratedColumn<int>(
    'montant',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _libelleMeta = const VerificationMeta(
    'libelle',
  );
  @override
  late final GeneratedColumn<String> libelle = GeneratedColumn<String>(
    'libelle',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _paymentModeMeta = const VerificationMeta(
    'paymentMode',
  );
  @override
  late final GeneratedColumn<String> paymentMode = GeneratedColumn<String>(
    'payment_mode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<int> userId = GeneratedColumn<int>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    categoryId,
    date,
    montant,
    libelle,
    paymentMode,
    userId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expenses';
  @override
  VerificationContext validateIntegrity(
    Insertable<Expense> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('montant')) {
      context.handle(
        _montantMeta,
        montant.isAcceptableOrUnknown(data['montant']!, _montantMeta),
      );
    } else if (isInserting) {
      context.missing(_montantMeta);
    }
    if (data.containsKey('libelle')) {
      context.handle(
        _libelleMeta,
        libelle.isAcceptableOrUnknown(data['libelle']!, _libelleMeta),
      );
    }
    if (data.containsKey('payment_mode')) {
      context.handle(
        _paymentModeMeta,
        paymentMode.isAcceptableOrUnknown(
          data['payment_mode']!,
          _paymentModeMeta,
        ),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Expense map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Expense(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      montant: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}montant'],
      )!,
      libelle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}libelle'],
      ),
      paymentMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_mode'],
      ),
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_id'],
      )!,
    );
  }

  @override
  $ExpensesTable createAlias(String alias) {
    return $ExpensesTable(attachedDatabase, alias);
  }
}

class Expense extends DataClass implements Insertable<Expense> {
  final int id;
  final int categoryId;
  final DateTime date;
  final int montant;
  final String? libelle;
  final String? paymentMode;
  final int userId;
  const Expense({
    required this.id,
    required this.categoryId,
    required this.date,
    required this.montant,
    this.libelle,
    this.paymentMode,
    required this.userId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['category_id'] = Variable<int>(categoryId);
    map['date'] = Variable<DateTime>(date);
    map['montant'] = Variable<int>(montant);
    if (!nullToAbsent || libelle != null) {
      map['libelle'] = Variable<String>(libelle);
    }
    if (!nullToAbsent || paymentMode != null) {
      map['payment_mode'] = Variable<String>(paymentMode);
    }
    map['user_id'] = Variable<int>(userId);
    return map;
  }

  ExpensesCompanion toCompanion(bool nullToAbsent) {
    return ExpensesCompanion(
      id: Value(id),
      categoryId: Value(categoryId),
      date: Value(date),
      montant: Value(montant),
      libelle: libelle == null && nullToAbsent
          ? const Value.absent()
          : Value(libelle),
      paymentMode: paymentMode == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentMode),
      userId: Value(userId),
    );
  }

  factory Expense.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Expense(
      id: serializer.fromJson<int>(json['id']),
      categoryId: serializer.fromJson<int>(json['categoryId']),
      date: serializer.fromJson<DateTime>(json['date']),
      montant: serializer.fromJson<int>(json['montant']),
      libelle: serializer.fromJson<String?>(json['libelle']),
      paymentMode: serializer.fromJson<String?>(json['paymentMode']),
      userId: serializer.fromJson<int>(json['userId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'categoryId': serializer.toJson<int>(categoryId),
      'date': serializer.toJson<DateTime>(date),
      'montant': serializer.toJson<int>(montant),
      'libelle': serializer.toJson<String?>(libelle),
      'paymentMode': serializer.toJson<String?>(paymentMode),
      'userId': serializer.toJson<int>(userId),
    };
  }

  Expense copyWith({
    int? id,
    int? categoryId,
    DateTime? date,
    int? montant,
    Value<String?> libelle = const Value.absent(),
    Value<String?> paymentMode = const Value.absent(),
    int? userId,
  }) => Expense(
    id: id ?? this.id,
    categoryId: categoryId ?? this.categoryId,
    date: date ?? this.date,
    montant: montant ?? this.montant,
    libelle: libelle.present ? libelle.value : this.libelle,
    paymentMode: paymentMode.present ? paymentMode.value : this.paymentMode,
    userId: userId ?? this.userId,
  );
  Expense copyWithCompanion(ExpensesCompanion data) {
    return Expense(
      id: data.id.present ? data.id.value : this.id,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      date: data.date.present ? data.date.value : this.date,
      montant: data.montant.present ? data.montant.value : this.montant,
      libelle: data.libelle.present ? data.libelle.value : this.libelle,
      paymentMode: data.paymentMode.present
          ? data.paymentMode.value
          : this.paymentMode,
      userId: data.userId.present ? data.userId.value : this.userId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Expense(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('date: $date, ')
          ..write('montant: $montant, ')
          ..write('libelle: $libelle, ')
          ..write('paymentMode: $paymentMode, ')
          ..write('userId: $userId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, categoryId, date, montant, libelle, paymentMode, userId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Expense &&
          other.id == this.id &&
          other.categoryId == this.categoryId &&
          other.date == this.date &&
          other.montant == this.montant &&
          other.libelle == this.libelle &&
          other.paymentMode == this.paymentMode &&
          other.userId == this.userId);
}

class ExpensesCompanion extends UpdateCompanion<Expense> {
  final Value<int> id;
  final Value<int> categoryId;
  final Value<DateTime> date;
  final Value<int> montant;
  final Value<String?> libelle;
  final Value<String?> paymentMode;
  final Value<int> userId;
  const ExpensesCompanion({
    this.id = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.date = const Value.absent(),
    this.montant = const Value.absent(),
    this.libelle = const Value.absent(),
    this.paymentMode = const Value.absent(),
    this.userId = const Value.absent(),
  });
  ExpensesCompanion.insert({
    this.id = const Value.absent(),
    required int categoryId,
    required DateTime date,
    required int montant,
    this.libelle = const Value.absent(),
    this.paymentMode = const Value.absent(),
    required int userId,
  }) : categoryId = Value(categoryId),
       date = Value(date),
       montant = Value(montant),
       userId = Value(userId);
  static Insertable<Expense> custom({
    Expression<int>? id,
    Expression<int>? categoryId,
    Expression<DateTime>? date,
    Expression<int>? montant,
    Expression<String>? libelle,
    Expression<String>? paymentMode,
    Expression<int>? userId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (categoryId != null) 'category_id': categoryId,
      if (date != null) 'date': date,
      if (montant != null) 'montant': montant,
      if (libelle != null) 'libelle': libelle,
      if (paymentMode != null) 'payment_mode': paymentMode,
      if (userId != null) 'user_id': userId,
    });
  }

  ExpensesCompanion copyWith({
    Value<int>? id,
    Value<int>? categoryId,
    Value<DateTime>? date,
    Value<int>? montant,
    Value<String?>? libelle,
    Value<String?>? paymentMode,
    Value<int>? userId,
  }) {
    return ExpensesCompanion(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      date: date ?? this.date,
      montant: montant ?? this.montant,
      libelle: libelle ?? this.libelle,
      paymentMode: paymentMode ?? this.paymentMode,
      userId: userId ?? this.userId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (montant.present) {
      map['montant'] = Variable<int>(montant.value);
    }
    if (libelle.present) {
      map['libelle'] = Variable<String>(libelle.value);
    }
    if (paymentMode.present) {
      map['payment_mode'] = Variable<String>(paymentMode.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<int>(userId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpensesCompanion(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('date: $date, ')
          ..write('montant: $montant, ')
          ..write('libelle: $libelle, ')
          ..write('paymentMode: $paymentMode, ')
          ..write('userId: $userId')
          ..write(')'))
        .toString();
  }
}

class $AuditLogTable extends AuditLog
    with TableInfo<$AuditLogTable, AuditLogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AuditLogTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<int> userId = GeneratedColumn<int>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (id)',
    ),
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityMeta = const VerificationMeta('entity');
  @override
  late final GeneratedColumn<String> entity = GeneratedColumn<String>(
    'entity',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<int> entityId = GeneratedColumn<int>(
    'entity_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _detailsMeta = const VerificationMeta(
    'details',
  );
  @override
  late final GeneratedColumn<String> details = GeneratedColumn<String>(
    'details',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    action,
    entity,
    entityId,
    details,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'audit_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<AuditLogData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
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
    if (data.containsKey('entity')) {
      context.handle(
        _entityMeta,
        entity.isAcceptableOrUnknown(data['entity']!, _entityMeta),
      );
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    }
    if (data.containsKey('details')) {
      context.handle(
        _detailsMeta,
        details.isAcceptableOrUnknown(data['details']!, _detailsMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AuditLogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AuditLogData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_id'],
      ),
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action'],
      )!,
      entity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity'],
      ),
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}entity_id'],
      ),
      details: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}details'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AuditLogTable createAlias(String alias) {
    return $AuditLogTable(attachedDatabase, alias);
  }
}

class AuditLogData extends DataClass implements Insertable<AuditLogData> {
  final int id;
  final int? userId;
  final String action;
  final String? entity;
  final int? entityId;
  final String? details;
  final DateTime createdAt;
  const AuditLogData({
    required this.id,
    this.userId,
    required this.action,
    this.entity,
    this.entityId,
    this.details,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<int>(userId);
    }
    map['action'] = Variable<String>(action);
    if (!nullToAbsent || entity != null) {
      map['entity'] = Variable<String>(entity);
    }
    if (!nullToAbsent || entityId != null) {
      map['entity_id'] = Variable<int>(entityId);
    }
    if (!nullToAbsent || details != null) {
      map['details'] = Variable<String>(details);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AuditLogCompanion toCompanion(bool nullToAbsent) {
    return AuditLogCompanion(
      id: Value(id),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      action: Value(action),
      entity: entity == null && nullToAbsent
          ? const Value.absent()
          : Value(entity),
      entityId: entityId == null && nullToAbsent
          ? const Value.absent()
          : Value(entityId),
      details: details == null && nullToAbsent
          ? const Value.absent()
          : Value(details),
      createdAt: Value(createdAt),
    );
  }

  factory AuditLogData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AuditLogData(
      id: serializer.fromJson<int>(json['id']),
      userId: serializer.fromJson<int?>(json['userId']),
      action: serializer.fromJson<String>(json['action']),
      entity: serializer.fromJson<String?>(json['entity']),
      entityId: serializer.fromJson<int?>(json['entityId']),
      details: serializer.fromJson<String?>(json['details']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'userId': serializer.toJson<int?>(userId),
      'action': serializer.toJson<String>(action),
      'entity': serializer.toJson<String?>(entity),
      'entityId': serializer.toJson<int?>(entityId),
      'details': serializer.toJson<String?>(details),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  AuditLogData copyWith({
    int? id,
    Value<int?> userId = const Value.absent(),
    String? action,
    Value<String?> entity = const Value.absent(),
    Value<int?> entityId = const Value.absent(),
    Value<String?> details = const Value.absent(),
    DateTime? createdAt,
  }) => AuditLogData(
    id: id ?? this.id,
    userId: userId.present ? userId.value : this.userId,
    action: action ?? this.action,
    entity: entity.present ? entity.value : this.entity,
    entityId: entityId.present ? entityId.value : this.entityId,
    details: details.present ? details.value : this.details,
    createdAt: createdAt ?? this.createdAt,
  );
  AuditLogData copyWithCompanion(AuditLogCompanion data) {
    return AuditLogData(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      action: data.action.present ? data.action.value : this.action,
      entity: data.entity.present ? data.entity.value : this.entity,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      details: data.details.present ? data.details.value : this.details,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AuditLogData(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('action: $action, ')
          ..write('entity: $entity, ')
          ..write('entityId: $entityId, ')
          ..write('details: $details, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, userId, action, entity, entityId, details, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AuditLogData &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.action == this.action &&
          other.entity == this.entity &&
          other.entityId == this.entityId &&
          other.details == this.details &&
          other.createdAt == this.createdAt);
}

class AuditLogCompanion extends UpdateCompanion<AuditLogData> {
  final Value<int> id;
  final Value<int?> userId;
  final Value<String> action;
  final Value<String?> entity;
  final Value<int?> entityId;
  final Value<String?> details;
  final Value<DateTime> createdAt;
  const AuditLogCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.action = const Value.absent(),
    this.entity = const Value.absent(),
    this.entityId = const Value.absent(),
    this.details = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  AuditLogCompanion.insert({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    required String action,
    this.entity = const Value.absent(),
    this.entityId = const Value.absent(),
    this.details = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : action = Value(action);
  static Insertable<AuditLogData> custom({
    Expression<int>? id,
    Expression<int>? userId,
    Expression<String>? action,
    Expression<String>? entity,
    Expression<int>? entityId,
    Expression<String>? details,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (action != null) 'action': action,
      if (entity != null) 'entity': entity,
      if (entityId != null) 'entity_id': entityId,
      if (details != null) 'details': details,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  AuditLogCompanion copyWith({
    Value<int>? id,
    Value<int?>? userId,
    Value<String>? action,
    Value<String?>? entity,
    Value<int?>? entityId,
    Value<String?>? details,
    Value<DateTime>? createdAt,
  }) {
    return AuditLogCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      action: action ?? this.action,
      entity: entity ?? this.entity,
      entityId: entityId ?? this.entityId,
      details: details ?? this.details,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<int>(userId.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (entity.present) {
      map['entity'] = Variable<String>(entity.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<int>(entityId.value);
    }
    if (details.present) {
      map['details'] = Variable<String>(details.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AuditLogCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('action: $action, ')
          ..write('entity: $entity, ')
          ..write('entityId: $entityId, ')
          ..write('details: $details, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $BankTransferExportsTable extends BankTransferExports
    with TableInfo<$BankTransferExportsTable, BankTransferExport> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BankTransferExportsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _referenceMeta = const VerificationMeta(
    'reference',
  );
  @override
  late final GeneratedColumn<String> reference = GeneratedColumn<String>(
    'reference',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _periodStartMeta = const VerificationMeta(
    'periodStart',
  );
  @override
  late final GeneratedColumn<DateTime> periodStart = GeneratedColumn<DateTime>(
    'period_start',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodEndMeta = const VerificationMeta(
    'periodEnd',
  );
  @override
  late final GeneratedColumn<DateTime> periodEnd = GeneratedColumn<DateTime>(
    'period_end',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<int> createdBy = GeneratedColumn<int>(
    'created_by',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (id)',
    ),
  );
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  @override
  late final GeneratedColumn<String> format = GeneratedColumn<String>(
    'format',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _beneficiaryCountMeta = const VerificationMeta(
    'beneficiaryCount',
  );
  @override
  late final GeneratedColumn<int> beneficiaryCount = GeneratedColumn<int>(
    'beneficiary_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalAmountMeta = const VerificationMeta(
    'totalAmount',
  );
  @override
  late final GeneratedColumn<int> totalAmount = GeneratedColumn<int>(
    'total_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statutMeta = const VerificationMeta('statut');
  @override
  late final GeneratedColumn<String> statut = GeneratedColumn<String>(
    'statut',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('GENERATED'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    reference,
    periodStart,
    periodEnd,
    createdAt,
    createdBy,
    format,
    beneficiaryCount,
    totalAmount,
    statut,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bank_transfer_exports';
  @override
  VerificationContext validateIntegrity(
    Insertable<BankTransferExport> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('reference')) {
      context.handle(
        _referenceMeta,
        reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta),
      );
    } else if (isInserting) {
      context.missing(_referenceMeta);
    }
    if (data.containsKey('period_start')) {
      context.handle(
        _periodStartMeta,
        periodStart.isAcceptableOrUnknown(
          data['period_start']!,
          _periodStartMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_periodStartMeta);
    }
    if (data.containsKey('period_end')) {
      context.handle(
        _periodEndMeta,
        periodEnd.isAcceptableOrUnknown(data['period_end']!, _periodEndMeta),
      );
    } else if (isInserting) {
      context.missing(_periodEndMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    } else if (isInserting) {
      context.missing(_createdByMeta);
    }
    if (data.containsKey('format')) {
      context.handle(
        _formatMeta,
        format.isAcceptableOrUnknown(data['format']!, _formatMeta),
      );
    } else if (isInserting) {
      context.missing(_formatMeta);
    }
    if (data.containsKey('beneficiary_count')) {
      context.handle(
        _beneficiaryCountMeta,
        beneficiaryCount.isAcceptableOrUnknown(
          data['beneficiary_count']!,
          _beneficiaryCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_beneficiaryCountMeta);
    }
    if (data.containsKey('total_amount')) {
      context.handle(
        _totalAmountMeta,
        totalAmount.isAcceptableOrUnknown(
          data['total_amount']!,
          _totalAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalAmountMeta);
    }
    if (data.containsKey('statut')) {
      context.handle(
        _statutMeta,
        statut.isAcceptableOrUnknown(data['statut']!, _statutMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BankTransferExport map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BankTransferExport(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      reference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference'],
      )!,
      periodStart: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}period_start'],
      )!,
      periodEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}period_end'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_by'],
      )!,
      format: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format'],
      )!,
      beneficiaryCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}beneficiary_count'],
      )!,
      totalAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_amount'],
      )!,
      statut: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}statut'],
      )!,
    );
  }

  @override
  $BankTransferExportsTable createAlias(String alias) {
    return $BankTransferExportsTable(attachedDatabase, alias);
  }
}

class BankTransferExport extends DataClass
    implements Insertable<BankTransferExport> {
  final int id;

  /// Human-readable export reference, e.g. "VIR-2026-03-0001".
  final String reference;
  final DateTime periodStart;
  final DateTime periodEnd;
  final DateTime createdAt;
  final int createdBy;

  /// 'CSV' or 'TXT' (provisional formats — see
  /// `core/exporters/bank_transfer_exporter.dart`; the official CPA EDI
  /// adapter will add its own value here once provided).
  final String format;
  final int beneficiaryCount;

  /// Total transfer amount, centimes.
  final int totalAmount;
  final String statut;
  const BankTransferExport({
    required this.id,
    required this.reference,
    required this.periodStart,
    required this.periodEnd,
    required this.createdAt,
    required this.createdBy,
    required this.format,
    required this.beneficiaryCount,
    required this.totalAmount,
    required this.statut,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['reference'] = Variable<String>(reference);
    map['period_start'] = Variable<DateTime>(periodStart);
    map['period_end'] = Variable<DateTime>(periodEnd);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['created_by'] = Variable<int>(createdBy);
    map['format'] = Variable<String>(format);
    map['beneficiary_count'] = Variable<int>(beneficiaryCount);
    map['total_amount'] = Variable<int>(totalAmount);
    map['statut'] = Variable<String>(statut);
    return map;
  }

  BankTransferExportsCompanion toCompanion(bool nullToAbsent) {
    return BankTransferExportsCompanion(
      id: Value(id),
      reference: Value(reference),
      periodStart: Value(periodStart),
      periodEnd: Value(periodEnd),
      createdAt: Value(createdAt),
      createdBy: Value(createdBy),
      format: Value(format),
      beneficiaryCount: Value(beneficiaryCount),
      totalAmount: Value(totalAmount),
      statut: Value(statut),
    );
  }

  factory BankTransferExport.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BankTransferExport(
      id: serializer.fromJson<int>(json['id']),
      reference: serializer.fromJson<String>(json['reference']),
      periodStart: serializer.fromJson<DateTime>(json['periodStart']),
      periodEnd: serializer.fromJson<DateTime>(json['periodEnd']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      createdBy: serializer.fromJson<int>(json['createdBy']),
      format: serializer.fromJson<String>(json['format']),
      beneficiaryCount: serializer.fromJson<int>(json['beneficiaryCount']),
      totalAmount: serializer.fromJson<int>(json['totalAmount']),
      statut: serializer.fromJson<String>(json['statut']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'reference': serializer.toJson<String>(reference),
      'periodStart': serializer.toJson<DateTime>(periodStart),
      'periodEnd': serializer.toJson<DateTime>(periodEnd),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'createdBy': serializer.toJson<int>(createdBy),
      'format': serializer.toJson<String>(format),
      'beneficiaryCount': serializer.toJson<int>(beneficiaryCount),
      'totalAmount': serializer.toJson<int>(totalAmount),
      'statut': serializer.toJson<String>(statut),
    };
  }

  BankTransferExport copyWith({
    int? id,
    String? reference,
    DateTime? periodStart,
    DateTime? periodEnd,
    DateTime? createdAt,
    int? createdBy,
    String? format,
    int? beneficiaryCount,
    int? totalAmount,
    String? statut,
  }) => BankTransferExport(
    id: id ?? this.id,
    reference: reference ?? this.reference,
    periodStart: periodStart ?? this.periodStart,
    periodEnd: periodEnd ?? this.periodEnd,
    createdAt: createdAt ?? this.createdAt,
    createdBy: createdBy ?? this.createdBy,
    format: format ?? this.format,
    beneficiaryCount: beneficiaryCount ?? this.beneficiaryCount,
    totalAmount: totalAmount ?? this.totalAmount,
    statut: statut ?? this.statut,
  );
  BankTransferExport copyWithCompanion(BankTransferExportsCompanion data) {
    return BankTransferExport(
      id: data.id.present ? data.id.value : this.id,
      reference: data.reference.present ? data.reference.value : this.reference,
      periodStart: data.periodStart.present
          ? data.periodStart.value
          : this.periodStart,
      periodEnd: data.periodEnd.present ? data.periodEnd.value : this.periodEnd,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      format: data.format.present ? data.format.value : this.format,
      beneficiaryCount: data.beneficiaryCount.present
          ? data.beneficiaryCount.value
          : this.beneficiaryCount,
      totalAmount: data.totalAmount.present
          ? data.totalAmount.value
          : this.totalAmount,
      statut: data.statut.present ? data.statut.value : this.statut,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BankTransferExport(')
          ..write('id: $id, ')
          ..write('reference: $reference, ')
          ..write('periodStart: $periodStart, ')
          ..write('periodEnd: $periodEnd, ')
          ..write('createdAt: $createdAt, ')
          ..write('createdBy: $createdBy, ')
          ..write('format: $format, ')
          ..write('beneficiaryCount: $beneficiaryCount, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('statut: $statut')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    reference,
    periodStart,
    periodEnd,
    createdAt,
    createdBy,
    format,
    beneficiaryCount,
    totalAmount,
    statut,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BankTransferExport &&
          other.id == this.id &&
          other.reference == this.reference &&
          other.periodStart == this.periodStart &&
          other.periodEnd == this.periodEnd &&
          other.createdAt == this.createdAt &&
          other.createdBy == this.createdBy &&
          other.format == this.format &&
          other.beneficiaryCount == this.beneficiaryCount &&
          other.totalAmount == this.totalAmount &&
          other.statut == this.statut);
}

class BankTransferExportsCompanion extends UpdateCompanion<BankTransferExport> {
  final Value<int> id;
  final Value<String> reference;
  final Value<DateTime> periodStart;
  final Value<DateTime> periodEnd;
  final Value<DateTime> createdAt;
  final Value<int> createdBy;
  final Value<String> format;
  final Value<int> beneficiaryCount;
  final Value<int> totalAmount;
  final Value<String> statut;
  const BankTransferExportsCompanion({
    this.id = const Value.absent(),
    this.reference = const Value.absent(),
    this.periodStart = const Value.absent(),
    this.periodEnd = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.format = const Value.absent(),
    this.beneficiaryCount = const Value.absent(),
    this.totalAmount = const Value.absent(),
    this.statut = const Value.absent(),
  });
  BankTransferExportsCompanion.insert({
    this.id = const Value.absent(),
    required String reference,
    required DateTime periodStart,
    required DateTime periodEnd,
    this.createdAt = const Value.absent(),
    required int createdBy,
    required String format,
    required int beneficiaryCount,
    required int totalAmount,
    this.statut = const Value.absent(),
  }) : reference = Value(reference),
       periodStart = Value(periodStart),
       periodEnd = Value(periodEnd),
       createdBy = Value(createdBy),
       format = Value(format),
       beneficiaryCount = Value(beneficiaryCount),
       totalAmount = Value(totalAmount);
  static Insertable<BankTransferExport> custom({
    Expression<int>? id,
    Expression<String>? reference,
    Expression<DateTime>? periodStart,
    Expression<DateTime>? periodEnd,
    Expression<DateTime>? createdAt,
    Expression<int>? createdBy,
    Expression<String>? format,
    Expression<int>? beneficiaryCount,
    Expression<int>? totalAmount,
    Expression<String>? statut,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (reference != null) 'reference': reference,
      if (periodStart != null) 'period_start': periodStart,
      if (periodEnd != null) 'period_end': periodEnd,
      if (createdAt != null) 'created_at': createdAt,
      if (createdBy != null) 'created_by': createdBy,
      if (format != null) 'format': format,
      if (beneficiaryCount != null) 'beneficiary_count': beneficiaryCount,
      if (totalAmount != null) 'total_amount': totalAmount,
      if (statut != null) 'statut': statut,
    });
  }

  BankTransferExportsCompanion copyWith({
    Value<int>? id,
    Value<String>? reference,
    Value<DateTime>? periodStart,
    Value<DateTime>? periodEnd,
    Value<DateTime>? createdAt,
    Value<int>? createdBy,
    Value<String>? format,
    Value<int>? beneficiaryCount,
    Value<int>? totalAmount,
    Value<String>? statut,
  }) {
    return BankTransferExportsCompanion(
      id: id ?? this.id,
      reference: reference ?? this.reference,
      periodStart: periodStart ?? this.periodStart,
      periodEnd: periodEnd ?? this.periodEnd,
      createdAt: createdAt ?? this.createdAt,
      createdBy: createdBy ?? this.createdBy,
      format: format ?? this.format,
      beneficiaryCount: beneficiaryCount ?? this.beneficiaryCount,
      totalAmount: totalAmount ?? this.totalAmount,
      statut: statut ?? this.statut,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (periodStart.present) {
      map['period_start'] = Variable<DateTime>(periodStart.value);
    }
    if (periodEnd.present) {
      map['period_end'] = Variable<DateTime>(periodEnd.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<int>(createdBy.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (beneficiaryCount.present) {
      map['beneficiary_count'] = Variable<int>(beneficiaryCount.value);
    }
    if (totalAmount.present) {
      map['total_amount'] = Variable<int>(totalAmount.value);
    }
    if (statut.present) {
      map['statut'] = Variable<String>(statut.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BankTransferExportsCompanion(')
          ..write('id: $id, ')
          ..write('reference: $reference, ')
          ..write('periodStart: $periodStart, ')
          ..write('periodEnd: $periodEnd, ')
          ..write('createdAt: $createdAt, ')
          ..write('createdBy: $createdBy, ')
          ..write('format: $format, ')
          ..write('beneficiaryCount: $beneficiaryCount, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('statut: $statut')
          ..write(')'))
        .toString();
  }
}

class $BankTransferExportLinesTable extends BankTransferExportLines
    with TableInfo<$BankTransferExportLinesTable, BankTransferExportLine> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BankTransferExportLinesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _exportIdMeta = const VerificationMeta(
    'exportId',
  );
  @override
  late final GeneratedColumn<int> exportId = GeneratedColumn<int>(
    'export_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES bank_transfer_exports (id)',
    ),
  );
  static const VerificationMeta _eleveurIdMeta = const VerificationMeta(
    'eleveurId',
  );
  @override
  late final GeneratedColumn<int> eleveurId = GeneratedColumn<int>(
    'eleveur_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES eleveurs (id)',
    ),
  );
  static const VerificationMeta _statementIdMeta = const VerificationMeta(
    'statementId',
  );
  @override
  late final GeneratedColumn<int> statementId = GeneratedColumn<int>(
    'statement_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES milk_statements (id)',
    ),
  );
  static const VerificationMeta _beneficiaireNomMeta = const VerificationMeta(
    'beneficiaireNom',
  );
  @override
  late final GeneratedColumn<String> beneficiaireNom = GeneratedColumn<String>(
    'beneficiaire_nom',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ribMeta = const VerificationMeta('rib');
  @override
  late final GeneratedColumn<String> rib = GeneratedColumn<String>(
    'rib',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _montantMeta = const VerificationMeta(
    'montant',
  );
  @override
  late final GeneratedColumn<int> montant = GeneratedColumn<int>(
    'montant',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    exportId,
    eleveurId,
    statementId,
    beneficiaireNom,
    rib,
    montant,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bank_transfer_export_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<BankTransferExportLine> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('export_id')) {
      context.handle(
        _exportIdMeta,
        exportId.isAcceptableOrUnknown(data['export_id']!, _exportIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exportIdMeta);
    }
    if (data.containsKey('eleveur_id')) {
      context.handle(
        _eleveurIdMeta,
        eleveurId.isAcceptableOrUnknown(data['eleveur_id']!, _eleveurIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eleveurIdMeta);
    }
    if (data.containsKey('statement_id')) {
      context.handle(
        _statementIdMeta,
        statementId.isAcceptableOrUnknown(
          data['statement_id']!,
          _statementIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_statementIdMeta);
    }
    if (data.containsKey('beneficiaire_nom')) {
      context.handle(
        _beneficiaireNomMeta,
        beneficiaireNom.isAcceptableOrUnknown(
          data['beneficiaire_nom']!,
          _beneficiaireNomMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_beneficiaireNomMeta);
    }
    if (data.containsKey('rib')) {
      context.handle(
        _ribMeta,
        rib.isAcceptableOrUnknown(data['rib']!, _ribMeta),
      );
    } else if (isInserting) {
      context.missing(_ribMeta);
    }
    if (data.containsKey('montant')) {
      context.handle(
        _montantMeta,
        montant.isAcceptableOrUnknown(data['montant']!, _montantMeta),
      );
    } else if (isInserting) {
      context.missing(_montantMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BankTransferExportLine map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BankTransferExportLine(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      exportId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}export_id'],
      )!,
      eleveurId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}eleveur_id'],
      )!,
      statementId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}statement_id'],
      )!,
      beneficiaireNom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}beneficiaire_nom'],
      )!,
      rib: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rib'],
      )!,
      montant: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}montant'],
      )!,
    );
  }

  @override
  $BankTransferExportLinesTable createAlias(String alias) {
    return $BankTransferExportLinesTable(attachedDatabase, alias);
  }
}

class BankTransferExportLine extends DataClass
    implements Insertable<BankTransferExportLine> {
  final int id;
  final int exportId;
  final int eleveurId;
  final int statementId;
  final String beneficiaireNom;
  final String rib;
  final int montant;
  const BankTransferExportLine({
    required this.id,
    required this.exportId,
    required this.eleveurId,
    required this.statementId,
    required this.beneficiaireNom,
    required this.rib,
    required this.montant,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['export_id'] = Variable<int>(exportId);
    map['eleveur_id'] = Variable<int>(eleveurId);
    map['statement_id'] = Variable<int>(statementId);
    map['beneficiaire_nom'] = Variable<String>(beneficiaireNom);
    map['rib'] = Variable<String>(rib);
    map['montant'] = Variable<int>(montant);
    return map;
  }

  BankTransferExportLinesCompanion toCompanion(bool nullToAbsent) {
    return BankTransferExportLinesCompanion(
      id: Value(id),
      exportId: Value(exportId),
      eleveurId: Value(eleveurId),
      statementId: Value(statementId),
      beneficiaireNom: Value(beneficiaireNom),
      rib: Value(rib),
      montant: Value(montant),
    );
  }

  factory BankTransferExportLine.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BankTransferExportLine(
      id: serializer.fromJson<int>(json['id']),
      exportId: serializer.fromJson<int>(json['exportId']),
      eleveurId: serializer.fromJson<int>(json['eleveurId']),
      statementId: serializer.fromJson<int>(json['statementId']),
      beneficiaireNom: serializer.fromJson<String>(json['beneficiaireNom']),
      rib: serializer.fromJson<String>(json['rib']),
      montant: serializer.fromJson<int>(json['montant']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'exportId': serializer.toJson<int>(exportId),
      'eleveurId': serializer.toJson<int>(eleveurId),
      'statementId': serializer.toJson<int>(statementId),
      'beneficiaireNom': serializer.toJson<String>(beneficiaireNom),
      'rib': serializer.toJson<String>(rib),
      'montant': serializer.toJson<int>(montant),
    };
  }

  BankTransferExportLine copyWith({
    int? id,
    int? exportId,
    int? eleveurId,
    int? statementId,
    String? beneficiaireNom,
    String? rib,
    int? montant,
  }) => BankTransferExportLine(
    id: id ?? this.id,
    exportId: exportId ?? this.exportId,
    eleveurId: eleveurId ?? this.eleveurId,
    statementId: statementId ?? this.statementId,
    beneficiaireNom: beneficiaireNom ?? this.beneficiaireNom,
    rib: rib ?? this.rib,
    montant: montant ?? this.montant,
  );
  BankTransferExportLine copyWithCompanion(
    BankTransferExportLinesCompanion data,
  ) {
    return BankTransferExportLine(
      id: data.id.present ? data.id.value : this.id,
      exportId: data.exportId.present ? data.exportId.value : this.exportId,
      eleveurId: data.eleveurId.present ? data.eleveurId.value : this.eleveurId,
      statementId: data.statementId.present
          ? data.statementId.value
          : this.statementId,
      beneficiaireNom: data.beneficiaireNom.present
          ? data.beneficiaireNom.value
          : this.beneficiaireNom,
      rib: data.rib.present ? data.rib.value : this.rib,
      montant: data.montant.present ? data.montant.value : this.montant,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BankTransferExportLine(')
          ..write('id: $id, ')
          ..write('exportId: $exportId, ')
          ..write('eleveurId: $eleveurId, ')
          ..write('statementId: $statementId, ')
          ..write('beneficiaireNom: $beneficiaireNom, ')
          ..write('rib: $rib, ')
          ..write('montant: $montant')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    exportId,
    eleveurId,
    statementId,
    beneficiaireNom,
    rib,
    montant,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BankTransferExportLine &&
          other.id == this.id &&
          other.exportId == this.exportId &&
          other.eleveurId == this.eleveurId &&
          other.statementId == this.statementId &&
          other.beneficiaireNom == this.beneficiaireNom &&
          other.rib == this.rib &&
          other.montant == this.montant);
}

class BankTransferExportLinesCompanion
    extends UpdateCompanion<BankTransferExportLine> {
  final Value<int> id;
  final Value<int> exportId;
  final Value<int> eleveurId;
  final Value<int> statementId;
  final Value<String> beneficiaireNom;
  final Value<String> rib;
  final Value<int> montant;
  const BankTransferExportLinesCompanion({
    this.id = const Value.absent(),
    this.exportId = const Value.absent(),
    this.eleveurId = const Value.absent(),
    this.statementId = const Value.absent(),
    this.beneficiaireNom = const Value.absent(),
    this.rib = const Value.absent(),
    this.montant = const Value.absent(),
  });
  BankTransferExportLinesCompanion.insert({
    this.id = const Value.absent(),
    required int exportId,
    required int eleveurId,
    required int statementId,
    required String beneficiaireNom,
    required String rib,
    required int montant,
  }) : exportId = Value(exportId),
       eleveurId = Value(eleveurId),
       statementId = Value(statementId),
       beneficiaireNom = Value(beneficiaireNom),
       rib = Value(rib),
       montant = Value(montant);
  static Insertable<BankTransferExportLine> custom({
    Expression<int>? id,
    Expression<int>? exportId,
    Expression<int>? eleveurId,
    Expression<int>? statementId,
    Expression<String>? beneficiaireNom,
    Expression<String>? rib,
    Expression<int>? montant,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (exportId != null) 'export_id': exportId,
      if (eleveurId != null) 'eleveur_id': eleveurId,
      if (statementId != null) 'statement_id': statementId,
      if (beneficiaireNom != null) 'beneficiaire_nom': beneficiaireNom,
      if (rib != null) 'rib': rib,
      if (montant != null) 'montant': montant,
    });
  }

  BankTransferExportLinesCompanion copyWith({
    Value<int>? id,
    Value<int>? exportId,
    Value<int>? eleveurId,
    Value<int>? statementId,
    Value<String>? beneficiaireNom,
    Value<String>? rib,
    Value<int>? montant,
  }) {
    return BankTransferExportLinesCompanion(
      id: id ?? this.id,
      exportId: exportId ?? this.exportId,
      eleveurId: eleveurId ?? this.eleveurId,
      statementId: statementId ?? this.statementId,
      beneficiaireNom: beneficiaireNom ?? this.beneficiaireNom,
      rib: rib ?? this.rib,
      montant: montant ?? this.montant,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (exportId.present) {
      map['export_id'] = Variable<int>(exportId.value);
    }
    if (eleveurId.present) {
      map['eleveur_id'] = Variable<int>(eleveurId.value);
    }
    if (statementId.present) {
      map['statement_id'] = Variable<int>(statementId.value);
    }
    if (beneficiaireNom.present) {
      map['beneficiaire_nom'] = Variable<String>(beneficiaireNom.value);
    }
    if (rib.present) {
      map['rib'] = Variable<String>(rib.value);
    }
    if (montant.present) {
      map['montant'] = Variable<int>(montant.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BankTransferExportLinesCompanion(')
          ..write('id: $id, ')
          ..write('exportId: $exportId, ')
          ..write('eleveurId: $eleveurId, ')
          ..write('statementId: $statementId, ')
          ..write('beneficiaireNom: $beneficiaireNom, ')
          ..write('rib: $rib, ')
          ..write('montant: $montant')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UsersTable users = $UsersTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $TaxBracketsTable taxBrackets = $TaxBracketsTable(this);
  late final $EleveursTable eleveurs = $EleveursTable(this);
  late final $ClientsTable clients = $ClientsTable(this);
  late final $FournisseursTable fournisseurs = $FournisseursTable(this);
  late final $LaiteriesTable laiteries = $LaiteriesTable(this);
  late final $ProduitsTable produits = $ProduitsTable(this);
  late final $ProduitUnitesTable produitUnites = $ProduitUnitesTable(this);
  late final $DocumentsTable documents = $DocumentsTable(this);
  late final $StockMovementsTable stockMovements = $StockMovementsTable(this);
  late final $DocumentLinesTable documentLines = $DocumentLinesTable(this);
  late final $NumberingTable numbering = $NumberingTable(this);
  late final $MilkCollectionsTable milkCollections = $MilkCollectionsTable(
    this,
  );
  late final $MilkDeliveriesTable milkDeliveries = $MilkDeliveriesTable(this);
  late final $MilkStatementsTable milkStatements = $MilkStatementsTable(this);
  late final $TiersMovementsTable tiersMovements = $TiersMovementsTable(this);
  late final $CashMovementsTable cashMovements = $CashMovementsTable(this);
  late final $ExpenseCategoriesTable expenseCategories =
      $ExpenseCategoriesTable(this);
  late final $ExpensesTable expenses = $ExpensesTable(this);
  late final $AuditLogTable auditLog = $AuditLogTable(this);
  late final $BankTransferExportsTable bankTransferExports =
      $BankTransferExportsTable(this);
  late final $BankTransferExportLinesTable bankTransferExportLines =
      $BankTransferExportLinesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    users,
    settings,
    taxBrackets,
    eleveurs,
    clients,
    fournisseurs,
    laiteries,
    produits,
    produitUnites,
    documents,
    stockMovements,
    documentLines,
    numbering,
    milkCollections,
    milkDeliveries,
    milkStatements,
    tiersMovements,
    cashMovements,
    expenseCategories,
    expenses,
    auditLog,
    bankTransferExports,
    bankTransferExportLines,
  ];
}

typedef $$UsersTableCreateCompanionBuilder =
    UsersCompanion Function({
      Value<int> id,
      required String username,
      required String passwordHash,
      required String fullName,
      required String role,
      Value<bool> active,
      Value<DateTime> createdAt,
    });
typedef $$UsersTableUpdateCompanionBuilder =
    UsersCompanion Function({
      Value<int> id,
      Value<String> username,
      Value<String> passwordHash,
      Value<String> fullName,
      Value<String> role,
      Value<bool> active,
      Value<DateTime> createdAt,
    });

final class $$UsersTableReferences
    extends BaseReferences<_$AppDatabase, $UsersTable, User> {
  $$UsersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$DocumentsTable, List<Document>>
  _documentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.documents,
    aliasName: 'users__id__documents__created_by',
  );

  $$DocumentsTableProcessedTableManager get documentsRefs {
    final manager = $$DocumentsTableTableManager(
      $_db,
      $_db.documents,
    ).filter((f) => f.createdBy.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_documentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CashMovementsTable, List<CashMovement>>
  _cashMovementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.cashMovements,
    aliasName: 'users__id__cash_movements__user_id',
  );

  $$CashMovementsTableProcessedTableManager get cashMovementsRefs {
    final manager = $$CashMovementsTableTableManager(
      $_db,
      $_db.cashMovements,
    ).filter((f) => f.userId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_cashMovementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ExpensesTable, List<Expense>> _expensesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.expenses,
    aliasName: 'users__id__expenses__user_id',
  );

  $$ExpensesTableProcessedTableManager get expensesRefs {
    final manager = $$ExpensesTableTableManager(
      $_db,
      $_db.expenses,
    ).filter((f) => f.userId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_expensesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AuditLogTable, List<AuditLogData>>
  _auditLogRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.auditLog,
    aliasName: 'users__id__audit_log__user_id',
  );

  $$AuditLogTableProcessedTableManager get auditLogRefs {
    final manager = $$AuditLogTableTableManager(
      $_db,
      $_db.auditLog,
    ).filter((f) => f.userId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_auditLogRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $BankTransferExportsTable,
    List<BankTransferExport>
  >
  _bankTransferExportsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.bankTransferExports,
        aliasName: 'users__id__bank_transfer_exports__created_by',
      );

  $$BankTransferExportsTableProcessedTableManager get bankTransferExportsRefs {
    final manager = $$BankTransferExportsTableTableManager(
      $_db,
      $_db.bankTransferExports,
    ).filter((f) => f.createdBy.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _bankTransferExportsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$UsersTableFilterComposer extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> documentsRefs(
    Expression<bool> Function($$DocumentsTableFilterComposer f) f,
  ) {
    final $$DocumentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.createdBy,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentsTableFilterComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cashMovementsRefs(
    Expression<bool> Function($$CashMovementsTableFilterComposer f) f,
  ) {
    final $$CashMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cashMovements,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashMovementsTableFilterComposer(
            $db: $db,
            $table: $db.cashMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> expensesRefs(
    Expression<bool> Function($$ExpensesTableFilterComposer f) f,
  ) {
    final $$ExpensesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensesTableFilterComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> auditLogRefs(
    Expression<bool> Function($$AuditLogTableFilterComposer f) f,
  ) {
    final $$AuditLogTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.auditLog,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AuditLogTableFilterComposer(
            $db: $db,
            $table: $db.auditLog,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> bankTransferExportsRefs(
    Expression<bool> Function($$BankTransferExportsTableFilterComposer f) f,
  ) {
    final $$BankTransferExportsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bankTransferExports,
      getReferencedColumn: (t) => t.createdBy,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BankTransferExportsTableFilterComposer(
            $db: $db,
            $table: $db.bankTransferExports,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UsersTableOrderingComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsersTableAnnotationComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fullName =>
      $composableBuilder(column: $table.fullName, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> documentsRefs<T extends Object>(
    Expression<T> Function($$DocumentsTableAnnotationComposer a) f,
  ) {
    final $$DocumentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.createdBy,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentsTableAnnotationComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> cashMovementsRefs<T extends Object>(
    Expression<T> Function($$CashMovementsTableAnnotationComposer a) f,
  ) {
    final $$CashMovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cashMovements,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashMovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.cashMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> expensesRefs<T extends Object>(
    Expression<T> Function($$ExpensesTableAnnotationComposer a) f,
  ) {
    final $$ExpensesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensesTableAnnotationComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> auditLogRefs<T extends Object>(
    Expression<T> Function($$AuditLogTableAnnotationComposer a) f,
  ) {
    final $$AuditLogTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.auditLog,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AuditLogTableAnnotationComposer(
            $db: $db,
            $table: $db.auditLog,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> bankTransferExportsRefs<T extends Object>(
    Expression<T> Function($$BankTransferExportsTableAnnotationComposer a) f,
  ) {
    final $$BankTransferExportsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.bankTransferExports,
          getReferencedColumn: (t) => t.createdBy,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BankTransferExportsTableAnnotationComposer(
                $db: $db,
                $table: $db.bankTransferExports,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$UsersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UsersTable,
          User,
          $$UsersTableFilterComposer,
          $$UsersTableOrderingComposer,
          $$UsersTableAnnotationComposer,
          $$UsersTableCreateCompanionBuilder,
          $$UsersTableUpdateCompanionBuilder,
          (User, $$UsersTableReferences),
          User,
          PrefetchHooks Function({
            bool documentsRefs,
            bool cashMovementsRefs,
            bool expensesRefs,
            bool auditLogRefs,
            bool bankTransferExportsRefs,
          })
        > {
  $$UsersTableTableManager(_$AppDatabase db, $UsersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> username = const Value.absent(),
                Value<String> passwordHash = const Value.absent(),
                Value<String> fullName = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => UsersCompanion(
                id: id,
                username: username,
                passwordHash: passwordHash,
                fullName: fullName,
                role: role,
                active: active,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String username,
                required String passwordHash,
                required String fullName,
                required String role,
                Value<bool> active = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => UsersCompanion.insert(
                id: id,
                username: username,
                passwordHash: passwordHash,
                fullName: fullName,
                role: role,
                active: active,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$UsersTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                documentsRefs = false,
                cashMovementsRefs = false,
                expensesRefs = false,
                auditLogRefs = false,
                bankTransferExportsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (documentsRefs) db.documents,
                    if (cashMovementsRefs) db.cashMovements,
                    if (expensesRefs) db.expenses,
                    if (auditLogRefs) db.auditLog,
                    if (bankTransferExportsRefs) db.bankTransferExports,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (documentsRefs)
                        await $_getPrefetchedData<User, $UsersTable, Document>(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._documentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(
                                db,
                                table,
                                p0,
                              ).documentsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.createdBy == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (cashMovementsRefs)
                        await $_getPrefetchedData<
                          User,
                          $UsersTable,
                          CashMovement
                        >(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._cashMovementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(
                                db,
                                table,
                                p0,
                              ).cashMovementsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.userId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (expensesRefs)
                        await $_getPrefetchedData<User, $UsersTable, Expense>(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._expensesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(
                                db,
                                table,
                                p0,
                              ).expensesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.userId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (auditLogRefs)
                        await $_getPrefetchedData<
                          User,
                          $UsersTable,
                          AuditLogData
                        >(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._auditLogRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(
                                db,
                                table,
                                p0,
                              ).auditLogRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.userId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (bankTransferExportsRefs)
                        await $_getPrefetchedData<
                          User,
                          $UsersTable,
                          BankTransferExport
                        >(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._bankTransferExportsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(
                                db,
                                table,
                                p0,
                              ).bankTransferExportsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.createdBy == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$UsersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UsersTable,
      User,
      $$UsersTableFilterComposer,
      $$UsersTableOrderingComposer,
      $$UsersTableAnnotationComposer,
      $$UsersTableCreateCompanionBuilder,
      $$UsersTableUpdateCompanionBuilder,
      (User, $$UsersTableReferences),
      User,
      PrefetchHooks Function({
        bool documentsRefs,
        bool cashMovementsRefs,
        bool expensesRefs,
        bool auditLogRefs,
        bool bankTransferExportsRefs,
      })
    >;
typedef $$SettingsTableCreateCompanionBuilder =
    SettingsCompanion Function({
      required String key,
      Value<String?> value,
      Value<int> rowid,
    });
typedef $$SettingsTableUpdateCompanionBuilder =
    SettingsCompanion Function({
      Value<String> key,
      Value<String?> value,
      Value<int> rowid,
    });

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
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

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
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

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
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

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String?> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                Value<String?> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;
typedef $$TaxBracketsTableCreateCompanionBuilder =
    TaxBracketsCompanion Function({
      Value<int> id,
      required String type,
      required int minAmount,
      Value<int?> maxAmount,
      required double rate,
    });
typedef $$TaxBracketsTableUpdateCompanionBuilder =
    TaxBracketsCompanion Function({
      Value<int> id,
      Value<String> type,
      Value<int> minAmount,
      Value<int?> maxAmount,
      Value<double> rate,
    });

class $$TaxBracketsTableFilterComposer
    extends Composer<_$AppDatabase, $TaxBracketsTable> {
  $$TaxBracketsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minAmount => $composableBuilder(
    column: $table.minAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxAmount => $composableBuilder(
    column: $table.maxAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rate => $composableBuilder(
    column: $table.rate,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TaxBracketsTableOrderingComposer
    extends Composer<_$AppDatabase, $TaxBracketsTable> {
  $$TaxBracketsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minAmount => $composableBuilder(
    column: $table.minAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxAmount => $composableBuilder(
    column: $table.maxAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rate => $composableBuilder(
    column: $table.rate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TaxBracketsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TaxBracketsTable> {
  $$TaxBracketsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get minAmount =>
      $composableBuilder(column: $table.minAmount, builder: (column) => column);

  GeneratedColumn<int> get maxAmount =>
      $composableBuilder(column: $table.maxAmount, builder: (column) => column);

  GeneratedColumn<double> get rate =>
      $composableBuilder(column: $table.rate, builder: (column) => column);
}

class $$TaxBracketsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TaxBracketsTable,
          TaxBracket,
          $$TaxBracketsTableFilterComposer,
          $$TaxBracketsTableOrderingComposer,
          $$TaxBracketsTableAnnotationComposer,
          $$TaxBracketsTableCreateCompanionBuilder,
          $$TaxBracketsTableUpdateCompanionBuilder,
          (
            TaxBracket,
            BaseReferences<_$AppDatabase, $TaxBracketsTable, TaxBracket>,
          ),
          TaxBracket,
          PrefetchHooks Function()
        > {
  $$TaxBracketsTableTableManager(_$AppDatabase db, $TaxBracketsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TaxBracketsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TaxBracketsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TaxBracketsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> minAmount = const Value.absent(),
                Value<int?> maxAmount = const Value.absent(),
                Value<double> rate = const Value.absent(),
              }) => TaxBracketsCompanion(
                id: id,
                type: type,
                minAmount: minAmount,
                maxAmount: maxAmount,
                rate: rate,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String type,
                required int minAmount,
                Value<int?> maxAmount = const Value.absent(),
                required double rate,
              }) => TaxBracketsCompanion.insert(
                id: id,
                type: type,
                minAmount: minAmount,
                maxAmount: maxAmount,
                rate: rate,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TaxBracketsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TaxBracketsTable,
      TaxBracket,
      $$TaxBracketsTableFilterComposer,
      $$TaxBracketsTableOrderingComposer,
      $$TaxBracketsTableAnnotationComposer,
      $$TaxBracketsTableCreateCompanionBuilder,
      $$TaxBracketsTableUpdateCompanionBuilder,
      (
        TaxBracket,
        BaseReferences<_$AppDatabase, $TaxBracketsTable, TaxBracket>,
      ),
      TaxBracket,
      PrefetchHooks Function()
    >;
typedef $$EleveursTableCreateCompanionBuilder =
    EleveursCompanion Function({
      Value<int> id,
      required String code,
      required String nom,
      Value<String?> prenom,
      Value<String?> carteFellah,
      Value<String?> nif,
      Value<String?> article,
      Value<String?> telephone,
      Value<String?> adresse,
      Value<bool> active,
      Value<String?> rib,
      Value<String?> compteType,
    });
typedef $$EleveursTableUpdateCompanionBuilder =
    EleveursCompanion Function({
      Value<int> id,
      Value<String> code,
      Value<String> nom,
      Value<String?> prenom,
      Value<String?> carteFellah,
      Value<String?> nif,
      Value<String?> article,
      Value<String?> telephone,
      Value<String?> adresse,
      Value<bool> active,
      Value<String?> rib,
      Value<String?> compteType,
    });

final class $$EleveursTableReferences
    extends BaseReferences<_$AppDatabase, $EleveursTable, Eleveur> {
  $$EleveursTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ClientsTable, List<Client>> _clientsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.clients,
    aliasName: 'eleveurs__id__clients__is_eleveur_id',
  );

  $$ClientsTableProcessedTableManager get clientsRefs {
    final manager = $$ClientsTableTableManager(
      $_db,
      $_db.clients,
    ).filter((f) => f.isEleveurId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_clientsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MilkCollectionsTable, List<MilkCollection>>
  _milkCollectionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.milkCollections,
    aliasName: 'eleveurs__id__milk_collections__eleveur_id',
  );

  $$MilkCollectionsTableProcessedTableManager get milkCollectionsRefs {
    final manager = $$MilkCollectionsTableTableManager(
      $_db,
      $_db.milkCollections,
    ).filter((f) => f.eleveurId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _milkCollectionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MilkStatementsTable, List<MilkStatement>>
  _milkStatementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.milkStatements,
    aliasName: 'eleveurs__id__milk_statements__eleveur_id',
  );

  $$MilkStatementsTableProcessedTableManager get milkStatementsRefs {
    final manager = $$MilkStatementsTableTableManager(
      $_db,
      $_db.milkStatements,
    ).filter((f) => f.eleveurId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_milkStatementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $BankTransferExportLinesTable,
    List<BankTransferExportLine>
  >
  _bankTransferExportLinesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.bankTransferExportLines,
        aliasName: 'eleveurs__id__bank_transfer_export_lines__eleveur_id',
      );

  $$BankTransferExportLinesTableProcessedTableManager
  get bankTransferExportLinesRefs {
    final manager = $$BankTransferExportLinesTableTableManager(
      $_db,
      $_db.bankTransferExportLines,
    ).filter((f) => f.eleveurId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _bankTransferExportLinesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$EleveursTableFilterComposer
    extends Composer<_$AppDatabase, $EleveursTable> {
  $$EleveursTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get prenom => $composableBuilder(
    column: $table.prenom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get carteFellah => $composableBuilder(
    column: $table.carteFellah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nif => $composableBuilder(
    column: $table.nif,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get article => $composableBuilder(
    column: $table.article,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get telephone => $composableBuilder(
    column: $table.telephone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get adresse => $composableBuilder(
    column: $table.adresse,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rib => $composableBuilder(
    column: $table.rib,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get compteType => $composableBuilder(
    column: $table.compteType,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> clientsRefs(
    Expression<bool> Function($$ClientsTableFilterComposer f) f,
  ) {
    final $$ClientsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.clients,
      getReferencedColumn: (t) => t.isEleveurId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientsTableFilterComposer(
            $db: $db,
            $table: $db.clients,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> milkCollectionsRefs(
    Expression<bool> Function($$MilkCollectionsTableFilterComposer f) f,
  ) {
    final $$MilkCollectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.milkCollections,
      getReferencedColumn: (t) => t.eleveurId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MilkCollectionsTableFilterComposer(
            $db: $db,
            $table: $db.milkCollections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> milkStatementsRefs(
    Expression<bool> Function($$MilkStatementsTableFilterComposer f) f,
  ) {
    final $$MilkStatementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.milkStatements,
      getReferencedColumn: (t) => t.eleveurId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MilkStatementsTableFilterComposer(
            $db: $db,
            $table: $db.milkStatements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> bankTransferExportLinesRefs(
    Expression<bool> Function($$BankTransferExportLinesTableFilterComposer f) f,
  ) {
    final $$BankTransferExportLinesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.bankTransferExportLines,
          getReferencedColumn: (t) => t.eleveurId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BankTransferExportLinesTableFilterComposer(
                $db: $db,
                $table: $db.bankTransferExportLines,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$EleveursTableOrderingComposer
    extends Composer<_$AppDatabase, $EleveursTable> {
  $$EleveursTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prenom => $composableBuilder(
    column: $table.prenom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get carteFellah => $composableBuilder(
    column: $table.carteFellah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nif => $composableBuilder(
    column: $table.nif,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get article => $composableBuilder(
    column: $table.article,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get telephone => $composableBuilder(
    column: $table.telephone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get adresse => $composableBuilder(
    column: $table.adresse,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rib => $composableBuilder(
    column: $table.rib,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get compteType => $composableBuilder(
    column: $table.compteType,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EleveursTableAnnotationComposer
    extends Composer<_$AppDatabase, $EleveursTable> {
  $$EleveursTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get nom =>
      $composableBuilder(column: $table.nom, builder: (column) => column);

  GeneratedColumn<String> get prenom =>
      $composableBuilder(column: $table.prenom, builder: (column) => column);

  GeneratedColumn<String> get carteFellah => $composableBuilder(
    column: $table.carteFellah,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nif =>
      $composableBuilder(column: $table.nif, builder: (column) => column);

  GeneratedColumn<String> get article =>
      $composableBuilder(column: $table.article, builder: (column) => column);

  GeneratedColumn<String> get telephone =>
      $composableBuilder(column: $table.telephone, builder: (column) => column);

  GeneratedColumn<String> get adresse =>
      $composableBuilder(column: $table.adresse, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumn<String> get rib =>
      $composableBuilder(column: $table.rib, builder: (column) => column);

  GeneratedColumn<String> get compteType => $composableBuilder(
    column: $table.compteType,
    builder: (column) => column,
  );

  Expression<T> clientsRefs<T extends Object>(
    Expression<T> Function($$ClientsTableAnnotationComposer a) f,
  ) {
    final $$ClientsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.clients,
      getReferencedColumn: (t) => t.isEleveurId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientsTableAnnotationComposer(
            $db: $db,
            $table: $db.clients,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> milkCollectionsRefs<T extends Object>(
    Expression<T> Function($$MilkCollectionsTableAnnotationComposer a) f,
  ) {
    final $$MilkCollectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.milkCollections,
      getReferencedColumn: (t) => t.eleveurId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MilkCollectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.milkCollections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> milkStatementsRefs<T extends Object>(
    Expression<T> Function($$MilkStatementsTableAnnotationComposer a) f,
  ) {
    final $$MilkStatementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.milkStatements,
      getReferencedColumn: (t) => t.eleveurId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MilkStatementsTableAnnotationComposer(
            $db: $db,
            $table: $db.milkStatements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> bankTransferExportLinesRefs<T extends Object>(
    Expression<T> Function($$BankTransferExportLinesTableAnnotationComposer a)
    f,
  ) {
    final $$BankTransferExportLinesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.bankTransferExportLines,
          getReferencedColumn: (t) => t.eleveurId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BankTransferExportLinesTableAnnotationComposer(
                $db: $db,
                $table: $db.bankTransferExportLines,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$EleveursTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EleveursTable,
          Eleveur,
          $$EleveursTableFilterComposer,
          $$EleveursTableOrderingComposer,
          $$EleveursTableAnnotationComposer,
          $$EleveursTableCreateCompanionBuilder,
          $$EleveursTableUpdateCompanionBuilder,
          (Eleveur, $$EleveursTableReferences),
          Eleveur,
          PrefetchHooks Function({
            bool clientsRefs,
            bool milkCollectionsRefs,
            bool milkStatementsRefs,
            bool bankTransferExportLinesRefs,
          })
        > {
  $$EleveursTableTableManager(_$AppDatabase db, $EleveursTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EleveursTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EleveursTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EleveursTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> nom = const Value.absent(),
                Value<String?> prenom = const Value.absent(),
                Value<String?> carteFellah = const Value.absent(),
                Value<String?> nif = const Value.absent(),
                Value<String?> article = const Value.absent(),
                Value<String?> telephone = const Value.absent(),
                Value<String?> adresse = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<String?> rib = const Value.absent(),
                Value<String?> compteType = const Value.absent(),
              }) => EleveursCompanion(
                id: id,
                code: code,
                nom: nom,
                prenom: prenom,
                carteFellah: carteFellah,
                nif: nif,
                article: article,
                telephone: telephone,
                adresse: adresse,
                active: active,
                rib: rib,
                compteType: compteType,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String code,
                required String nom,
                Value<String?> prenom = const Value.absent(),
                Value<String?> carteFellah = const Value.absent(),
                Value<String?> nif = const Value.absent(),
                Value<String?> article = const Value.absent(),
                Value<String?> telephone = const Value.absent(),
                Value<String?> adresse = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<String?> rib = const Value.absent(),
                Value<String?> compteType = const Value.absent(),
              }) => EleveursCompanion.insert(
                id: id,
                code: code,
                nom: nom,
                prenom: prenom,
                carteFellah: carteFellah,
                nif: nif,
                article: article,
                telephone: telephone,
                adresse: adresse,
                active: active,
                rib: rib,
                compteType: compteType,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$EleveursTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                clientsRefs = false,
                milkCollectionsRefs = false,
                milkStatementsRefs = false,
                bankTransferExportLinesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (clientsRefs) db.clients,
                    if (milkCollectionsRefs) db.milkCollections,
                    if (milkStatementsRefs) db.milkStatements,
                    if (bankTransferExportLinesRefs) db.bankTransferExportLines,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (clientsRefs)
                        await $_getPrefetchedData<
                          Eleveur,
                          $EleveursTable,
                          Client
                        >(
                          currentTable: table,
                          referencedTable: $$EleveursTableReferences
                              ._clientsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$EleveursTableReferences(
                                db,
                                table,
                                p0,
                              ).clientsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.isEleveurId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (milkCollectionsRefs)
                        await $_getPrefetchedData<
                          Eleveur,
                          $EleveursTable,
                          MilkCollection
                        >(
                          currentTable: table,
                          referencedTable: $$EleveursTableReferences
                              ._milkCollectionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$EleveursTableReferences(
                                db,
                                table,
                                p0,
                              ).milkCollectionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.eleveurId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (milkStatementsRefs)
                        await $_getPrefetchedData<
                          Eleveur,
                          $EleveursTable,
                          MilkStatement
                        >(
                          currentTable: table,
                          referencedTable: $$EleveursTableReferences
                              ._milkStatementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$EleveursTableReferences(
                                db,
                                table,
                                p0,
                              ).milkStatementsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.eleveurId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (bankTransferExportLinesRefs)
                        await $_getPrefetchedData<
                          Eleveur,
                          $EleveursTable,
                          BankTransferExportLine
                        >(
                          currentTable: table,
                          referencedTable: $$EleveursTableReferences
                              ._bankTransferExportLinesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$EleveursTableReferences(
                                db,
                                table,
                                p0,
                              ).bankTransferExportLinesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.eleveurId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$EleveursTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EleveursTable,
      Eleveur,
      $$EleveursTableFilterComposer,
      $$EleveursTableOrderingComposer,
      $$EleveursTableAnnotationComposer,
      $$EleveursTableCreateCompanionBuilder,
      $$EleveursTableUpdateCompanionBuilder,
      (Eleveur, $$EleveursTableReferences),
      Eleveur,
      PrefetchHooks Function({
        bool clientsRefs,
        bool milkCollectionsRefs,
        bool milkStatementsRefs,
        bool bankTransferExportLinesRefs,
      })
    >;
typedef $$ClientsTableCreateCompanionBuilder =
    ClientsCompanion Function({
      Value<int> id,
      required String code,
      required String nom,
      Value<String?> adresse,
      Value<String?> carteFellah,
      Value<String?> nif,
      Value<String?> nis,
      Value<String?> article,
      Value<String?> activite,
      Value<String?> telephone,
      Value<int?> isEleveurId,
    });
typedef $$ClientsTableUpdateCompanionBuilder =
    ClientsCompanion Function({
      Value<int> id,
      Value<String> code,
      Value<String> nom,
      Value<String?> adresse,
      Value<String?> carteFellah,
      Value<String?> nif,
      Value<String?> nis,
      Value<String?> article,
      Value<String?> activite,
      Value<String?> telephone,
      Value<int?> isEleveurId,
    });

final class $$ClientsTableReferences
    extends BaseReferences<_$AppDatabase, $ClientsTable, Client> {
  $$ClientsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $EleveursTable _isEleveurIdTable(_$AppDatabase db) =>
      db.eleveurs.createAlias('clients__is_eleveur_id__eleveurs__id');

  $$EleveursTableProcessedTableManager? get isEleveurId {
    final $_column = $_itemColumn<int>('is_eleveur_id');
    if ($_column == null) return null;
    final manager = $$EleveursTableTableManager(
      $_db,
      $_db.eleveurs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_isEleveurIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ClientsTableFilterComposer
    extends Composer<_$AppDatabase, $ClientsTable> {
  $$ClientsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get adresse => $composableBuilder(
    column: $table.adresse,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get carteFellah => $composableBuilder(
    column: $table.carteFellah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nif => $composableBuilder(
    column: $table.nif,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nis => $composableBuilder(
    column: $table.nis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get article => $composableBuilder(
    column: $table.article,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activite => $composableBuilder(
    column: $table.activite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get telephone => $composableBuilder(
    column: $table.telephone,
    builder: (column) => ColumnFilters(column),
  );

  $$EleveursTableFilterComposer get isEleveurId {
    final $$EleveursTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.isEleveurId,
      referencedTable: $db.eleveurs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EleveursTableFilterComposer(
            $db: $db,
            $table: $db.eleveurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ClientsTableOrderingComposer
    extends Composer<_$AppDatabase, $ClientsTable> {
  $$ClientsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get adresse => $composableBuilder(
    column: $table.adresse,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get carteFellah => $composableBuilder(
    column: $table.carteFellah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nif => $composableBuilder(
    column: $table.nif,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nis => $composableBuilder(
    column: $table.nis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get article => $composableBuilder(
    column: $table.article,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activite => $composableBuilder(
    column: $table.activite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get telephone => $composableBuilder(
    column: $table.telephone,
    builder: (column) => ColumnOrderings(column),
  );

  $$EleveursTableOrderingComposer get isEleveurId {
    final $$EleveursTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.isEleveurId,
      referencedTable: $db.eleveurs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EleveursTableOrderingComposer(
            $db: $db,
            $table: $db.eleveurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ClientsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ClientsTable> {
  $$ClientsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get nom =>
      $composableBuilder(column: $table.nom, builder: (column) => column);

  GeneratedColumn<String> get adresse =>
      $composableBuilder(column: $table.adresse, builder: (column) => column);

  GeneratedColumn<String> get carteFellah => $composableBuilder(
    column: $table.carteFellah,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nif =>
      $composableBuilder(column: $table.nif, builder: (column) => column);

  GeneratedColumn<String> get nis =>
      $composableBuilder(column: $table.nis, builder: (column) => column);

  GeneratedColumn<String> get article =>
      $composableBuilder(column: $table.article, builder: (column) => column);

  GeneratedColumn<String> get activite =>
      $composableBuilder(column: $table.activite, builder: (column) => column);

  GeneratedColumn<String> get telephone =>
      $composableBuilder(column: $table.telephone, builder: (column) => column);

  $$EleveursTableAnnotationComposer get isEleveurId {
    final $$EleveursTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.isEleveurId,
      referencedTable: $db.eleveurs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EleveursTableAnnotationComposer(
            $db: $db,
            $table: $db.eleveurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ClientsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ClientsTable,
          Client,
          $$ClientsTableFilterComposer,
          $$ClientsTableOrderingComposer,
          $$ClientsTableAnnotationComposer,
          $$ClientsTableCreateCompanionBuilder,
          $$ClientsTableUpdateCompanionBuilder,
          (Client, $$ClientsTableReferences),
          Client,
          PrefetchHooks Function({bool isEleveurId})
        > {
  $$ClientsTableTableManager(_$AppDatabase db, $ClientsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClientsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClientsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClientsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> nom = const Value.absent(),
                Value<String?> adresse = const Value.absent(),
                Value<String?> carteFellah = const Value.absent(),
                Value<String?> nif = const Value.absent(),
                Value<String?> nis = const Value.absent(),
                Value<String?> article = const Value.absent(),
                Value<String?> activite = const Value.absent(),
                Value<String?> telephone = const Value.absent(),
                Value<int?> isEleveurId = const Value.absent(),
              }) => ClientsCompanion(
                id: id,
                code: code,
                nom: nom,
                adresse: adresse,
                carteFellah: carteFellah,
                nif: nif,
                nis: nis,
                article: article,
                activite: activite,
                telephone: telephone,
                isEleveurId: isEleveurId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String code,
                required String nom,
                Value<String?> adresse = const Value.absent(),
                Value<String?> carteFellah = const Value.absent(),
                Value<String?> nif = const Value.absent(),
                Value<String?> nis = const Value.absent(),
                Value<String?> article = const Value.absent(),
                Value<String?> activite = const Value.absent(),
                Value<String?> telephone = const Value.absent(),
                Value<int?> isEleveurId = const Value.absent(),
              }) => ClientsCompanion.insert(
                id: id,
                code: code,
                nom: nom,
                adresse: adresse,
                carteFellah: carteFellah,
                nif: nif,
                nis: nis,
                article: article,
                activite: activite,
                telephone: telephone,
                isEleveurId: isEleveurId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ClientsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({isEleveurId = false}) {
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
                    if (isEleveurId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.isEleveurId,
                                referencedTable: $$ClientsTableReferences
                                    ._isEleveurIdTable(db),
                                referencedColumn: $$ClientsTableReferences
                                    ._isEleveurIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$ClientsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ClientsTable,
      Client,
      $$ClientsTableFilterComposer,
      $$ClientsTableOrderingComposer,
      $$ClientsTableAnnotationComposer,
      $$ClientsTableCreateCompanionBuilder,
      $$ClientsTableUpdateCompanionBuilder,
      (Client, $$ClientsTableReferences),
      Client,
      PrefetchHooks Function({bool isEleveurId})
    >;
typedef $$FournisseursTableCreateCompanionBuilder =
    FournisseursCompanion Function({
      Value<int> id,
      required String nom,
      Value<String?> adresse,
      Value<String?> nif,
      Value<String?> nis,
      Value<String?> article,
      Value<String?> rc,
      Value<String?> telephone,
    });
typedef $$FournisseursTableUpdateCompanionBuilder =
    FournisseursCompanion Function({
      Value<int> id,
      Value<String> nom,
      Value<String?> adresse,
      Value<String?> nif,
      Value<String?> nis,
      Value<String?> article,
      Value<String?> rc,
      Value<String?> telephone,
    });

class $$FournisseursTableFilterComposer
    extends Composer<_$AppDatabase, $FournisseursTable> {
  $$FournisseursTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get adresse => $composableBuilder(
    column: $table.adresse,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nif => $composableBuilder(
    column: $table.nif,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nis => $composableBuilder(
    column: $table.nis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get article => $composableBuilder(
    column: $table.article,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rc => $composableBuilder(
    column: $table.rc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get telephone => $composableBuilder(
    column: $table.telephone,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FournisseursTableOrderingComposer
    extends Composer<_$AppDatabase, $FournisseursTable> {
  $$FournisseursTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get adresse => $composableBuilder(
    column: $table.adresse,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nif => $composableBuilder(
    column: $table.nif,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nis => $composableBuilder(
    column: $table.nis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get article => $composableBuilder(
    column: $table.article,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rc => $composableBuilder(
    column: $table.rc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get telephone => $composableBuilder(
    column: $table.telephone,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FournisseursTableAnnotationComposer
    extends Composer<_$AppDatabase, $FournisseursTable> {
  $$FournisseursTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nom =>
      $composableBuilder(column: $table.nom, builder: (column) => column);

  GeneratedColumn<String> get adresse =>
      $composableBuilder(column: $table.adresse, builder: (column) => column);

  GeneratedColumn<String> get nif =>
      $composableBuilder(column: $table.nif, builder: (column) => column);

  GeneratedColumn<String> get nis =>
      $composableBuilder(column: $table.nis, builder: (column) => column);

  GeneratedColumn<String> get article =>
      $composableBuilder(column: $table.article, builder: (column) => column);

  GeneratedColumn<String> get rc =>
      $composableBuilder(column: $table.rc, builder: (column) => column);

  GeneratedColumn<String> get telephone =>
      $composableBuilder(column: $table.telephone, builder: (column) => column);
}

class $$FournisseursTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FournisseursTable,
          Fournisseur,
          $$FournisseursTableFilterComposer,
          $$FournisseursTableOrderingComposer,
          $$FournisseursTableAnnotationComposer,
          $$FournisseursTableCreateCompanionBuilder,
          $$FournisseursTableUpdateCompanionBuilder,
          (
            Fournisseur,
            BaseReferences<_$AppDatabase, $FournisseursTable, Fournisseur>,
          ),
          Fournisseur,
          PrefetchHooks Function()
        > {
  $$FournisseursTableTableManager(_$AppDatabase db, $FournisseursTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FournisseursTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FournisseursTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FournisseursTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nom = const Value.absent(),
                Value<String?> adresse = const Value.absent(),
                Value<String?> nif = const Value.absent(),
                Value<String?> nis = const Value.absent(),
                Value<String?> article = const Value.absent(),
                Value<String?> rc = const Value.absent(),
                Value<String?> telephone = const Value.absent(),
              }) => FournisseursCompanion(
                id: id,
                nom: nom,
                adresse: adresse,
                nif: nif,
                nis: nis,
                article: article,
                rc: rc,
                telephone: telephone,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nom,
                Value<String?> adresse = const Value.absent(),
                Value<String?> nif = const Value.absent(),
                Value<String?> nis = const Value.absent(),
                Value<String?> article = const Value.absent(),
                Value<String?> rc = const Value.absent(),
                Value<String?> telephone = const Value.absent(),
              }) => FournisseursCompanion.insert(
                id: id,
                nom: nom,
                adresse: adresse,
                nif: nif,
                nis: nis,
                article: article,
                rc: rc,
                telephone: telephone,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FournisseursTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FournisseursTable,
      Fournisseur,
      $$FournisseursTableFilterComposer,
      $$FournisseursTableOrderingComposer,
      $$FournisseursTableAnnotationComposer,
      $$FournisseursTableCreateCompanionBuilder,
      $$FournisseursTableUpdateCompanionBuilder,
      (
        Fournisseur,
        BaseReferences<_$AppDatabase, $FournisseursTable, Fournisseur>,
      ),
      Fournisseur,
      PrefetchHooks Function()
    >;
typedef $$LaiteriesTableCreateCompanionBuilder =
    LaiteriesCompanion Function({
      Value<int> id,
      required String nom,
      Value<String?> adresse,
      Value<String?> telephone,
    });
typedef $$LaiteriesTableUpdateCompanionBuilder =
    LaiteriesCompanion Function({
      Value<int> id,
      Value<String> nom,
      Value<String?> adresse,
      Value<String?> telephone,
    });

final class $$LaiteriesTableReferences
    extends BaseReferences<_$AppDatabase, $LaiteriesTable, Laiterie> {
  $$LaiteriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MilkDeliveriesTable, List<MilkDelivery>>
  _milkDeliveriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.milkDeliveries,
    aliasName: 'laiteries__id__milk_deliveries__laiterie_id',
  );

  $$MilkDeliveriesTableProcessedTableManager get milkDeliveriesRefs {
    final manager = $$MilkDeliveriesTableTableManager(
      $_db,
      $_db.milkDeliveries,
    ).filter((f) => f.laiterieId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_milkDeliveriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LaiteriesTableFilterComposer
    extends Composer<_$AppDatabase, $LaiteriesTable> {
  $$LaiteriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get adresse => $composableBuilder(
    column: $table.adresse,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get telephone => $composableBuilder(
    column: $table.telephone,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> milkDeliveriesRefs(
    Expression<bool> Function($$MilkDeliveriesTableFilterComposer f) f,
  ) {
    final $$MilkDeliveriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.milkDeliveries,
      getReferencedColumn: (t) => t.laiterieId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MilkDeliveriesTableFilterComposer(
            $db: $db,
            $table: $db.milkDeliveries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LaiteriesTableOrderingComposer
    extends Composer<_$AppDatabase, $LaiteriesTable> {
  $$LaiteriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get adresse => $composableBuilder(
    column: $table.adresse,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get telephone => $composableBuilder(
    column: $table.telephone,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LaiteriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LaiteriesTable> {
  $$LaiteriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nom =>
      $composableBuilder(column: $table.nom, builder: (column) => column);

  GeneratedColumn<String> get adresse =>
      $composableBuilder(column: $table.adresse, builder: (column) => column);

  GeneratedColumn<String> get telephone =>
      $composableBuilder(column: $table.telephone, builder: (column) => column);

  Expression<T> milkDeliveriesRefs<T extends Object>(
    Expression<T> Function($$MilkDeliveriesTableAnnotationComposer a) f,
  ) {
    final $$MilkDeliveriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.milkDeliveries,
      getReferencedColumn: (t) => t.laiterieId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MilkDeliveriesTableAnnotationComposer(
            $db: $db,
            $table: $db.milkDeliveries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LaiteriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LaiteriesTable,
          Laiterie,
          $$LaiteriesTableFilterComposer,
          $$LaiteriesTableOrderingComposer,
          $$LaiteriesTableAnnotationComposer,
          $$LaiteriesTableCreateCompanionBuilder,
          $$LaiteriesTableUpdateCompanionBuilder,
          (Laiterie, $$LaiteriesTableReferences),
          Laiterie,
          PrefetchHooks Function({bool milkDeliveriesRefs})
        > {
  $$LaiteriesTableTableManager(_$AppDatabase db, $LaiteriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LaiteriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LaiteriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LaiteriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nom = const Value.absent(),
                Value<String?> adresse = const Value.absent(),
                Value<String?> telephone = const Value.absent(),
              }) => LaiteriesCompanion(
                id: id,
                nom: nom,
                adresse: adresse,
                telephone: telephone,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nom,
                Value<String?> adresse = const Value.absent(),
                Value<String?> telephone = const Value.absent(),
              }) => LaiteriesCompanion.insert(
                id: id,
                nom: nom,
                adresse: adresse,
                telephone: telephone,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$LaiteriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({milkDeliveriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (milkDeliveriesRefs) db.milkDeliveries,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (milkDeliveriesRefs)
                    await $_getPrefetchedData<
                      Laiterie,
                      $LaiteriesTable,
                      MilkDelivery
                    >(
                      currentTable: table,
                      referencedTable: $$LaiteriesTableReferences
                          ._milkDeliveriesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$LaiteriesTableReferences(
                            db,
                            table,
                            p0,
                          ).milkDeliveriesRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.laiterieId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$LaiteriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LaiteriesTable,
      Laiterie,
      $$LaiteriesTableFilterComposer,
      $$LaiteriesTableOrderingComposer,
      $$LaiteriesTableAnnotationComposer,
      $$LaiteriesTableCreateCompanionBuilder,
      $$LaiteriesTableUpdateCompanionBuilder,
      (Laiterie, $$LaiteriesTableReferences),
      Laiterie,
      PrefetchHooks Function({bool milkDeliveriesRefs})
    >;
typedef $$ProduitsTableCreateCompanionBuilder =
    ProduitsCompanion Function({
      Value<int> id,
      required String code,
      required String designation,
      required String unite,
      required int prixAchat,
      required int prixVente,
      required double tvaRate,
      Value<double> stockInitial,
      Value<double> stockMin,
      Value<bool> active,
    });
typedef $$ProduitsTableUpdateCompanionBuilder =
    ProduitsCompanion Function({
      Value<int> id,
      Value<String> code,
      Value<String> designation,
      Value<String> unite,
      Value<int> prixAchat,
      Value<int> prixVente,
      Value<double> tvaRate,
      Value<double> stockInitial,
      Value<double> stockMin,
      Value<bool> active,
    });

final class $$ProduitsTableReferences
    extends BaseReferences<_$AppDatabase, $ProduitsTable, Produit> {
  $$ProduitsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$StockMovementsTable, List<StockMovement>>
  _stockMovementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.stockMovements,
    aliasName: 'produits__id__stock_movements__produit_id',
  );

  $$StockMovementsTableProcessedTableManager get stockMovementsRefs {
    final manager = $$StockMovementsTableTableManager(
      $_db,
      $_db.stockMovements,
    ).filter((f) => f.produitId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_stockMovementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DocumentLinesTable, List<DocumentLine>>
  _documentLinesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.documentLines,
    aliasName: 'produits__id__document_lines__produit_id',
  );

  $$DocumentLinesTableProcessedTableManager get documentLinesRefs {
    final manager = $$DocumentLinesTableTableManager(
      $_db,
      $_db.documentLines,
    ).filter((f) => f.produitId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_documentLinesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProduitsTableFilterComposer
    extends Composer<_$AppDatabase, $ProduitsTable> {
  $$ProduitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get designation => $composableBuilder(
    column: $table.designation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unite => $composableBuilder(
    column: $table.unite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get prixAchat => $composableBuilder(
    column: $table.prixAchat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get prixVente => $composableBuilder(
    column: $table.prixVente,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get tvaRate => $composableBuilder(
    column: $table.tvaRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stockInitial => $composableBuilder(
    column: $table.stockInitial,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stockMin => $composableBuilder(
    column: $table.stockMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> stockMovementsRefs(
    Expression<bool> Function($$StockMovementsTableFilterComposer f) f,
  ) {
    final $$StockMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.produitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableFilterComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> documentLinesRefs(
    Expression<bool> Function($$DocumentLinesTableFilterComposer f) f,
  ) {
    final $$DocumentLinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documentLines,
      getReferencedColumn: (t) => t.produitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentLinesTableFilterComposer(
            $db: $db,
            $table: $db.documentLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProduitsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProduitsTable> {
  $$ProduitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get designation => $composableBuilder(
    column: $table.designation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unite => $composableBuilder(
    column: $table.unite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get prixAchat => $composableBuilder(
    column: $table.prixAchat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get prixVente => $composableBuilder(
    column: $table.prixVente,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get tvaRate => $composableBuilder(
    column: $table.tvaRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stockInitial => $composableBuilder(
    column: $table.stockInitial,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stockMin => $composableBuilder(
    column: $table.stockMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProduitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProduitsTable> {
  $$ProduitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get designation => $composableBuilder(
    column: $table.designation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unite =>
      $composableBuilder(column: $table.unite, builder: (column) => column);

  GeneratedColumn<int> get prixAchat =>
      $composableBuilder(column: $table.prixAchat, builder: (column) => column);

  GeneratedColumn<int> get prixVente =>
      $composableBuilder(column: $table.prixVente, builder: (column) => column);

  GeneratedColumn<double> get tvaRate =>
      $composableBuilder(column: $table.tvaRate, builder: (column) => column);

  GeneratedColumn<double> get stockInitial => $composableBuilder(
    column: $table.stockInitial,
    builder: (column) => column,
  );

  GeneratedColumn<double> get stockMin =>
      $composableBuilder(column: $table.stockMin, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  Expression<T> stockMovementsRefs<T extends Object>(
    Expression<T> Function($$StockMovementsTableAnnotationComposer a) f,
  ) {
    final $$StockMovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.produitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> documentLinesRefs<T extends Object>(
    Expression<T> Function($$DocumentLinesTableAnnotationComposer a) f,
  ) {
    final $$DocumentLinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documentLines,
      getReferencedColumn: (t) => t.produitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentLinesTableAnnotationComposer(
            $db: $db,
            $table: $db.documentLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProduitsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProduitsTable,
          Produit,
          $$ProduitsTableFilterComposer,
          $$ProduitsTableOrderingComposer,
          $$ProduitsTableAnnotationComposer,
          $$ProduitsTableCreateCompanionBuilder,
          $$ProduitsTableUpdateCompanionBuilder,
          (Produit, $$ProduitsTableReferences),
          Produit,
          PrefetchHooks Function({
            bool stockMovementsRefs,
            bool documentLinesRefs,
          })
        > {
  $$ProduitsTableTableManager(_$AppDatabase db, $ProduitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProduitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProduitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProduitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> designation = const Value.absent(),
                Value<String> unite = const Value.absent(),
                Value<int> prixAchat = const Value.absent(),
                Value<int> prixVente = const Value.absent(),
                Value<double> tvaRate = const Value.absent(),
                Value<double> stockInitial = const Value.absent(),
                Value<double> stockMin = const Value.absent(),
                Value<bool> active = const Value.absent(),
              }) => ProduitsCompanion(
                id: id,
                code: code,
                designation: designation,
                unite: unite,
                prixAchat: prixAchat,
                prixVente: prixVente,
                tvaRate: tvaRate,
                stockInitial: stockInitial,
                stockMin: stockMin,
                active: active,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String code,
                required String designation,
                required String unite,
                required int prixAchat,
                required int prixVente,
                required double tvaRate,
                Value<double> stockInitial = const Value.absent(),
                Value<double> stockMin = const Value.absent(),
                Value<bool> active = const Value.absent(),
              }) => ProduitsCompanion.insert(
                id: id,
                code: code,
                designation: designation,
                unite: unite,
                prixAchat: prixAchat,
                prixVente: prixVente,
                tvaRate: tvaRate,
                stockInitial: stockInitial,
                stockMin: stockMin,
                active: active,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ProduitsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({stockMovementsRefs = false, documentLinesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (stockMovementsRefs) db.stockMovements,
                    if (documentLinesRefs) db.documentLines,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (stockMovementsRefs)
                        await $_getPrefetchedData<
                          Produit,
                          $ProduitsTable,
                          StockMovement
                        >(
                          currentTable: table,
                          referencedTable: $$ProduitsTableReferences
                              ._stockMovementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProduitsTableReferences(
                                db,
                                table,
                                p0,
                              ).stockMovementsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.produitId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (documentLinesRefs)
                        await $_getPrefetchedData<
                          Produit,
                          $ProduitsTable,
                          DocumentLine
                        >(
                          currentTable: table,
                          referencedTable: $$ProduitsTableReferences
                              ._documentLinesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProduitsTableReferences(
                                db,
                                table,
                                p0,
                              ).documentLinesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.produitId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ProduitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProduitsTable,
      Produit,
      $$ProduitsTableFilterComposer,
      $$ProduitsTableOrderingComposer,
      $$ProduitsTableAnnotationComposer,
      $$ProduitsTableCreateCompanionBuilder,
      $$ProduitsTableUpdateCompanionBuilder,
      (Produit, $$ProduitsTableReferences),
      Produit,
      PrefetchHooks Function({bool stockMovementsRefs, bool documentLinesRefs})
    >;
typedef $$ProduitUnitesTableCreateCompanionBuilder =
    ProduitUnitesCompanion Function({Value<int> id, required String nom});
typedef $$ProduitUnitesTableUpdateCompanionBuilder =
    ProduitUnitesCompanion Function({Value<int> id, Value<String> nom});

class $$ProduitUnitesTableFilterComposer
    extends Composer<_$AppDatabase, $ProduitUnitesTable> {
  $$ProduitUnitesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProduitUnitesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProduitUnitesTable> {
  $$ProduitUnitesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProduitUnitesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProduitUnitesTable> {
  $$ProduitUnitesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nom =>
      $composableBuilder(column: $table.nom, builder: (column) => column);
}

class $$ProduitUnitesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProduitUnitesTable,
          ProduitUnite,
          $$ProduitUnitesTableFilterComposer,
          $$ProduitUnitesTableOrderingComposer,
          $$ProduitUnitesTableAnnotationComposer,
          $$ProduitUnitesTableCreateCompanionBuilder,
          $$ProduitUnitesTableUpdateCompanionBuilder,
          (
            ProduitUnite,
            BaseReferences<_$AppDatabase, $ProduitUnitesTable, ProduitUnite>,
          ),
          ProduitUnite,
          PrefetchHooks Function()
        > {
  $$ProduitUnitesTableTableManager(_$AppDatabase db, $ProduitUnitesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProduitUnitesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProduitUnitesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProduitUnitesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nom = const Value.absent(),
              }) => ProduitUnitesCompanion(id: id, nom: nom),
          createCompanionCallback:
              ({Value<int> id = const Value.absent(), required String nom}) =>
                  ProduitUnitesCompanion.insert(id: id, nom: nom),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProduitUnitesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProduitUnitesTable,
      ProduitUnite,
      $$ProduitUnitesTableFilterComposer,
      $$ProduitUnitesTableOrderingComposer,
      $$ProduitUnitesTableAnnotationComposer,
      $$ProduitUnitesTableCreateCompanionBuilder,
      $$ProduitUnitesTableUpdateCompanionBuilder,
      (
        ProduitUnite,
        BaseReferences<_$AppDatabase, $ProduitUnitesTable, ProduitUnite>,
      ),
      ProduitUnite,
      PrefetchHooks Function()
    >;
typedef $$DocumentsTableCreateCompanionBuilder =
    DocumentsCompanion Function({
      Value<int> id,
      required String type,
      Value<int?> numero,
      required int annee,
      required DateTime date,
      required String tiersType,
      required int tiersId,
      Value<String> statut,
      Value<String?> paymentMode,
      Value<int> totalHt,
      Value<int> totalTva,
      Value<int> timbre,
      Value<int> totalTtc,
      Value<String?> vehiculeMatricule,
      Value<String?> chauffeur,
      Value<int?> avoirOfId,
      required int createdBy,
    });
typedef $$DocumentsTableUpdateCompanionBuilder =
    DocumentsCompanion Function({
      Value<int> id,
      Value<String> type,
      Value<int?> numero,
      Value<int> annee,
      Value<DateTime> date,
      Value<String> tiersType,
      Value<int> tiersId,
      Value<String> statut,
      Value<String?> paymentMode,
      Value<int> totalHt,
      Value<int> totalTva,
      Value<int> timbre,
      Value<int> totalTtc,
      Value<String?> vehiculeMatricule,
      Value<String?> chauffeur,
      Value<int?> avoirOfId,
      Value<int> createdBy,
    });

final class $$DocumentsTableReferences
    extends BaseReferences<_$AppDatabase, $DocumentsTable, Document> {
  $$DocumentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DocumentsTable _avoirOfIdTable(_$AppDatabase db) =>
      db.documents.createAlias('documents__avoir_of_id__documents__id');

  $$DocumentsTableProcessedTableManager? get avoirOfId {
    final $_column = $_itemColumn<int>('avoir_of_id');
    if ($_column == null) return null;
    final manager = $$DocumentsTableTableManager(
      $_db,
      $_db.documents,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_avoirOfIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $UsersTable _createdByTable(_$AppDatabase db) =>
      db.users.createAlias('documents__created_by__users__id');

  $$UsersTableProcessedTableManager get createdBy {
    final $_column = $_itemColumn<int>('created_by')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_createdByTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$StockMovementsTable, List<StockMovement>>
  _stockMovementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.stockMovements,
    aliasName: 'documents__id__stock_movements__document_id',
  );

  $$StockMovementsTableProcessedTableManager get stockMovementsRefs {
    final manager = $$StockMovementsTableTableManager(
      $_db,
      $_db.stockMovements,
    ).filter((f) => f.documentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_stockMovementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DocumentLinesTable, List<DocumentLine>>
  _documentLinesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.documentLines,
    aliasName: 'documents__id__document_lines__document_id',
  );

  $$DocumentLinesTableProcessedTableManager get documentLinesRefs {
    final manager = $$DocumentLinesTableTableManager(
      $_db,
      $_db.documentLines,
    ).filter((f) => f.documentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_documentLinesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DocumentsTableFilterComposer
    extends Composer<_$AppDatabase, $DocumentsTable> {
  $$DocumentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get numero => $composableBuilder(
    column: $table.numero,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get annee => $composableBuilder(
    column: $table.annee,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tiersType => $composableBuilder(
    column: $table.tiersType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tiersId => $composableBuilder(
    column: $table.tiersId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statut => $composableBuilder(
    column: $table.statut,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentMode => $composableBuilder(
    column: $table.paymentMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalHt => $composableBuilder(
    column: $table.totalHt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalTva => $composableBuilder(
    column: $table.totalTva,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timbre => $composableBuilder(
    column: $table.timbre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalTtc => $composableBuilder(
    column: $table.totalTtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vehiculeMatricule => $composableBuilder(
    column: $table.vehiculeMatricule,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chauffeur => $composableBuilder(
    column: $table.chauffeur,
    builder: (column) => ColumnFilters(column),
  );

  $$DocumentsTableFilterComposer get avoirOfId {
    final $$DocumentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.avoirOfId,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentsTableFilterComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$UsersTableFilterComposer get createdBy {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.createdBy,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> stockMovementsRefs(
    Expression<bool> Function($$StockMovementsTableFilterComposer f) f,
  ) {
    final $$StockMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.documentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableFilterComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> documentLinesRefs(
    Expression<bool> Function($$DocumentLinesTableFilterComposer f) f,
  ) {
    final $$DocumentLinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documentLines,
      getReferencedColumn: (t) => t.documentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentLinesTableFilterComposer(
            $db: $db,
            $table: $db.documentLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DocumentsTableOrderingComposer
    extends Composer<_$AppDatabase, $DocumentsTable> {
  $$DocumentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get numero => $composableBuilder(
    column: $table.numero,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get annee => $composableBuilder(
    column: $table.annee,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tiersType => $composableBuilder(
    column: $table.tiersType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tiersId => $composableBuilder(
    column: $table.tiersId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statut => $composableBuilder(
    column: $table.statut,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentMode => $composableBuilder(
    column: $table.paymentMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalHt => $composableBuilder(
    column: $table.totalHt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalTva => $composableBuilder(
    column: $table.totalTva,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timbre => $composableBuilder(
    column: $table.timbre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalTtc => $composableBuilder(
    column: $table.totalTtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vehiculeMatricule => $composableBuilder(
    column: $table.vehiculeMatricule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chauffeur => $composableBuilder(
    column: $table.chauffeur,
    builder: (column) => ColumnOrderings(column),
  );

  $$DocumentsTableOrderingComposer get avoirOfId {
    final $$DocumentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.avoirOfId,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentsTableOrderingComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$UsersTableOrderingComposer get createdBy {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.createdBy,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DocumentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DocumentsTable> {
  $$DocumentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get numero =>
      $composableBuilder(column: $table.numero, builder: (column) => column);

  GeneratedColumn<int> get annee =>
      $composableBuilder(column: $table.annee, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get tiersType =>
      $composableBuilder(column: $table.tiersType, builder: (column) => column);

  GeneratedColumn<int> get tiersId =>
      $composableBuilder(column: $table.tiersId, builder: (column) => column);

  GeneratedColumn<String> get statut =>
      $composableBuilder(column: $table.statut, builder: (column) => column);

  GeneratedColumn<String> get paymentMode => $composableBuilder(
    column: $table.paymentMode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalHt =>
      $composableBuilder(column: $table.totalHt, builder: (column) => column);

  GeneratedColumn<int> get totalTva =>
      $composableBuilder(column: $table.totalTva, builder: (column) => column);

  GeneratedColumn<int> get timbre =>
      $composableBuilder(column: $table.timbre, builder: (column) => column);

  GeneratedColumn<int> get totalTtc =>
      $composableBuilder(column: $table.totalTtc, builder: (column) => column);

  GeneratedColumn<String> get vehiculeMatricule => $composableBuilder(
    column: $table.vehiculeMatricule,
    builder: (column) => column,
  );

  GeneratedColumn<String> get chauffeur =>
      $composableBuilder(column: $table.chauffeur, builder: (column) => column);

  $$DocumentsTableAnnotationComposer get avoirOfId {
    final $$DocumentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.avoirOfId,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentsTableAnnotationComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$UsersTableAnnotationComposer get createdBy {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.createdBy,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> stockMovementsRefs<T extends Object>(
    Expression<T> Function($$StockMovementsTableAnnotationComposer a) f,
  ) {
    final $$StockMovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.documentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> documentLinesRefs<T extends Object>(
    Expression<T> Function($$DocumentLinesTableAnnotationComposer a) f,
  ) {
    final $$DocumentLinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documentLines,
      getReferencedColumn: (t) => t.documentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentLinesTableAnnotationComposer(
            $db: $db,
            $table: $db.documentLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DocumentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DocumentsTable,
          Document,
          $$DocumentsTableFilterComposer,
          $$DocumentsTableOrderingComposer,
          $$DocumentsTableAnnotationComposer,
          $$DocumentsTableCreateCompanionBuilder,
          $$DocumentsTableUpdateCompanionBuilder,
          (Document, $$DocumentsTableReferences),
          Document,
          PrefetchHooks Function({
            bool avoirOfId,
            bool createdBy,
            bool stockMovementsRefs,
            bool documentLinesRefs,
          })
        > {
  $$DocumentsTableTableManager(_$AppDatabase db, $DocumentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DocumentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DocumentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DocumentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int?> numero = const Value.absent(),
                Value<int> annee = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String> tiersType = const Value.absent(),
                Value<int> tiersId = const Value.absent(),
                Value<String> statut = const Value.absent(),
                Value<String?> paymentMode = const Value.absent(),
                Value<int> totalHt = const Value.absent(),
                Value<int> totalTva = const Value.absent(),
                Value<int> timbre = const Value.absent(),
                Value<int> totalTtc = const Value.absent(),
                Value<String?> vehiculeMatricule = const Value.absent(),
                Value<String?> chauffeur = const Value.absent(),
                Value<int?> avoirOfId = const Value.absent(),
                Value<int> createdBy = const Value.absent(),
              }) => DocumentsCompanion(
                id: id,
                type: type,
                numero: numero,
                annee: annee,
                date: date,
                tiersType: tiersType,
                tiersId: tiersId,
                statut: statut,
                paymentMode: paymentMode,
                totalHt: totalHt,
                totalTva: totalTva,
                timbre: timbre,
                totalTtc: totalTtc,
                vehiculeMatricule: vehiculeMatricule,
                chauffeur: chauffeur,
                avoirOfId: avoirOfId,
                createdBy: createdBy,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String type,
                Value<int?> numero = const Value.absent(),
                required int annee,
                required DateTime date,
                required String tiersType,
                required int tiersId,
                Value<String> statut = const Value.absent(),
                Value<String?> paymentMode = const Value.absent(),
                Value<int> totalHt = const Value.absent(),
                Value<int> totalTva = const Value.absent(),
                Value<int> timbre = const Value.absent(),
                Value<int> totalTtc = const Value.absent(),
                Value<String?> vehiculeMatricule = const Value.absent(),
                Value<String?> chauffeur = const Value.absent(),
                Value<int?> avoirOfId = const Value.absent(),
                required int createdBy,
              }) => DocumentsCompanion.insert(
                id: id,
                type: type,
                numero: numero,
                annee: annee,
                date: date,
                tiersType: tiersType,
                tiersId: tiersId,
                statut: statut,
                paymentMode: paymentMode,
                totalHt: totalHt,
                totalTva: totalTva,
                timbre: timbre,
                totalTtc: totalTtc,
                vehiculeMatricule: vehiculeMatricule,
                chauffeur: chauffeur,
                avoirOfId: avoirOfId,
                createdBy: createdBy,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$DocumentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                avoirOfId = false,
                createdBy = false,
                stockMovementsRefs = false,
                documentLinesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (stockMovementsRefs) db.stockMovements,
                    if (documentLinesRefs) db.documentLines,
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
                        if (avoirOfId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.avoirOfId,
                                    referencedTable: $$DocumentsTableReferences
                                        ._avoirOfIdTable(db),
                                    referencedColumn: $$DocumentsTableReferences
                                        ._avoirOfIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (createdBy) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.createdBy,
                                    referencedTable: $$DocumentsTableReferences
                                        ._createdByTable(db),
                                    referencedColumn: $$DocumentsTableReferences
                                        ._createdByTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (stockMovementsRefs)
                        await $_getPrefetchedData<
                          Document,
                          $DocumentsTable,
                          StockMovement
                        >(
                          currentTable: table,
                          referencedTable: $$DocumentsTableReferences
                              ._stockMovementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DocumentsTableReferences(
                                db,
                                table,
                                p0,
                              ).stockMovementsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.documentId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (documentLinesRefs)
                        await $_getPrefetchedData<
                          Document,
                          $DocumentsTable,
                          DocumentLine
                        >(
                          currentTable: table,
                          referencedTable: $$DocumentsTableReferences
                              ._documentLinesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DocumentsTableReferences(
                                db,
                                table,
                                p0,
                              ).documentLinesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.documentId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$DocumentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DocumentsTable,
      Document,
      $$DocumentsTableFilterComposer,
      $$DocumentsTableOrderingComposer,
      $$DocumentsTableAnnotationComposer,
      $$DocumentsTableCreateCompanionBuilder,
      $$DocumentsTableUpdateCompanionBuilder,
      (Document, $$DocumentsTableReferences),
      Document,
      PrefetchHooks Function({
        bool avoirOfId,
        bool createdBy,
        bool stockMovementsRefs,
        bool documentLinesRefs,
      })
    >;
typedef $$StockMovementsTableCreateCompanionBuilder =
    StockMovementsCompanion Function({
      Value<int> id,
      required int produitId,
      required String type,
      required double quantite,
      required DateTime date,
      Value<int?> documentId,
      Value<String?> note,
    });
typedef $$StockMovementsTableUpdateCompanionBuilder =
    StockMovementsCompanion Function({
      Value<int> id,
      Value<int> produitId,
      Value<String> type,
      Value<double> quantite,
      Value<DateTime> date,
      Value<int?> documentId,
      Value<String?> note,
    });

final class $$StockMovementsTableReferences
    extends BaseReferences<_$AppDatabase, $StockMovementsTable, StockMovement> {
  $$StockMovementsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProduitsTable _produitIdTable(_$AppDatabase db) =>
      db.produits.createAlias('stock_movements__produit_id__produits__id');

  $$ProduitsTableProcessedTableManager get produitId {
    final $_column = $_itemColumn<int>('produit_id')!;

    final manager = $$ProduitsTableTableManager(
      $_db,
      $_db.produits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_produitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DocumentsTable _documentIdTable(_$AppDatabase db) =>
      db.documents.createAlias('stock_movements__document_id__documents__id');

  $$DocumentsTableProcessedTableManager? get documentId {
    final $_column = $_itemColumn<int>('document_id');
    if ($_column == null) return null;
    final manager = $$DocumentsTableTableManager(
      $_db,
      $_db.documents,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_documentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StockMovementsTableFilterComposer
    extends Composer<_$AppDatabase, $StockMovementsTable> {
  $$StockMovementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantite => $composableBuilder(
    column: $table.quantite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  $$ProduitsTableFilterComposer get produitId {
    final $$ProduitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produitId,
      referencedTable: $db.produits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduitsTableFilterComposer(
            $db: $db,
            $table: $db.produits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DocumentsTableFilterComposer get documentId {
    final $$DocumentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentId,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentsTableFilterComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StockMovementsTableOrderingComposer
    extends Composer<_$AppDatabase, $StockMovementsTable> {
  $$StockMovementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantite => $composableBuilder(
    column: $table.quantite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProduitsTableOrderingComposer get produitId {
    final $$ProduitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produitId,
      referencedTable: $db.produits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduitsTableOrderingComposer(
            $db: $db,
            $table: $db.produits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DocumentsTableOrderingComposer get documentId {
    final $$DocumentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentId,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentsTableOrderingComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StockMovementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StockMovementsTable> {
  $$StockMovementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<double> get quantite =>
      $composableBuilder(column: $table.quantite, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  $$ProduitsTableAnnotationComposer get produitId {
    final $$ProduitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produitId,
      referencedTable: $db.produits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduitsTableAnnotationComposer(
            $db: $db,
            $table: $db.produits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DocumentsTableAnnotationComposer get documentId {
    final $$DocumentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentId,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentsTableAnnotationComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StockMovementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StockMovementsTable,
          StockMovement,
          $$StockMovementsTableFilterComposer,
          $$StockMovementsTableOrderingComposer,
          $$StockMovementsTableAnnotationComposer,
          $$StockMovementsTableCreateCompanionBuilder,
          $$StockMovementsTableUpdateCompanionBuilder,
          (StockMovement, $$StockMovementsTableReferences),
          StockMovement,
          PrefetchHooks Function({bool produitId, bool documentId})
        > {
  $$StockMovementsTableTableManager(
    _$AppDatabase db,
    $StockMovementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StockMovementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StockMovementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StockMovementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> produitId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<double> quantite = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int?> documentId = const Value.absent(),
                Value<String?> note = const Value.absent(),
              }) => StockMovementsCompanion(
                id: id,
                produitId: produitId,
                type: type,
                quantite: quantite,
                date: date,
                documentId: documentId,
                note: note,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int produitId,
                required String type,
                required double quantite,
                required DateTime date,
                Value<int?> documentId = const Value.absent(),
                Value<String?> note = const Value.absent(),
              }) => StockMovementsCompanion.insert(
                id: id,
                produitId: produitId,
                type: type,
                quantite: quantite,
                date: date,
                documentId: documentId,
                note: note,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$StockMovementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({produitId = false, documentId = false}) {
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
                    if (produitId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.produitId,
                                referencedTable: $$StockMovementsTableReferences
                                    ._produitIdTable(db),
                                referencedColumn:
                                    $$StockMovementsTableReferences
                                        ._produitIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (documentId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.documentId,
                                referencedTable: $$StockMovementsTableReferences
                                    ._documentIdTable(db),
                                referencedColumn:
                                    $$StockMovementsTableReferences
                                        ._documentIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$StockMovementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StockMovementsTable,
      StockMovement,
      $$StockMovementsTableFilterComposer,
      $$StockMovementsTableOrderingComposer,
      $$StockMovementsTableAnnotationComposer,
      $$StockMovementsTableCreateCompanionBuilder,
      $$StockMovementsTableUpdateCompanionBuilder,
      (StockMovement, $$StockMovementsTableReferences),
      StockMovement,
      PrefetchHooks Function({bool produitId, bool documentId})
    >;
typedef $$DocumentLinesTableCreateCompanionBuilder =
    DocumentLinesCompanion Function({
      Value<int> id,
      required int documentId,
      required int produitId,
      required String designation,
      required double quantite,
      required int prixUnitaire,
      required double tvaRate,
      required int totalHt,
    });
typedef $$DocumentLinesTableUpdateCompanionBuilder =
    DocumentLinesCompanion Function({
      Value<int> id,
      Value<int> documentId,
      Value<int> produitId,
      Value<String> designation,
      Value<double> quantite,
      Value<int> prixUnitaire,
      Value<double> tvaRate,
      Value<int> totalHt,
    });

final class $$DocumentLinesTableReferences
    extends BaseReferences<_$AppDatabase, $DocumentLinesTable, DocumentLine> {
  $$DocumentLinesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $DocumentsTable _documentIdTable(_$AppDatabase db) =>
      db.documents.createAlias('document_lines__document_id__documents__id');

  $$DocumentsTableProcessedTableManager get documentId {
    final $_column = $_itemColumn<int>('document_id')!;

    final manager = $$DocumentsTableTableManager(
      $_db,
      $_db.documents,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_documentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProduitsTable _produitIdTable(_$AppDatabase db) =>
      db.produits.createAlias('document_lines__produit_id__produits__id');

  $$ProduitsTableProcessedTableManager get produitId {
    final $_column = $_itemColumn<int>('produit_id')!;

    final manager = $$ProduitsTableTableManager(
      $_db,
      $_db.produits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_produitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DocumentLinesTableFilterComposer
    extends Composer<_$AppDatabase, $DocumentLinesTable> {
  $$DocumentLinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get designation => $composableBuilder(
    column: $table.designation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantite => $composableBuilder(
    column: $table.quantite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get prixUnitaire => $composableBuilder(
    column: $table.prixUnitaire,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get tvaRate => $composableBuilder(
    column: $table.tvaRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalHt => $composableBuilder(
    column: $table.totalHt,
    builder: (column) => ColumnFilters(column),
  );

  $$DocumentsTableFilterComposer get documentId {
    final $$DocumentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentId,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentsTableFilterComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProduitsTableFilterComposer get produitId {
    final $$ProduitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produitId,
      referencedTable: $db.produits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduitsTableFilterComposer(
            $db: $db,
            $table: $db.produits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DocumentLinesTableOrderingComposer
    extends Composer<_$AppDatabase, $DocumentLinesTable> {
  $$DocumentLinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get designation => $composableBuilder(
    column: $table.designation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantite => $composableBuilder(
    column: $table.quantite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get prixUnitaire => $composableBuilder(
    column: $table.prixUnitaire,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get tvaRate => $composableBuilder(
    column: $table.tvaRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalHt => $composableBuilder(
    column: $table.totalHt,
    builder: (column) => ColumnOrderings(column),
  );

  $$DocumentsTableOrderingComposer get documentId {
    final $$DocumentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentId,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentsTableOrderingComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProduitsTableOrderingComposer get produitId {
    final $$ProduitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produitId,
      referencedTable: $db.produits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduitsTableOrderingComposer(
            $db: $db,
            $table: $db.produits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DocumentLinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DocumentLinesTable> {
  $$DocumentLinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get designation => $composableBuilder(
    column: $table.designation,
    builder: (column) => column,
  );

  GeneratedColumn<double> get quantite =>
      $composableBuilder(column: $table.quantite, builder: (column) => column);

  GeneratedColumn<int> get prixUnitaire => $composableBuilder(
    column: $table.prixUnitaire,
    builder: (column) => column,
  );

  GeneratedColumn<double> get tvaRate =>
      $composableBuilder(column: $table.tvaRate, builder: (column) => column);

  GeneratedColumn<int> get totalHt =>
      $composableBuilder(column: $table.totalHt, builder: (column) => column);

  $$DocumentsTableAnnotationComposer get documentId {
    final $$DocumentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentId,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentsTableAnnotationComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProduitsTableAnnotationComposer get produitId {
    final $$ProduitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produitId,
      referencedTable: $db.produits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduitsTableAnnotationComposer(
            $db: $db,
            $table: $db.produits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DocumentLinesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DocumentLinesTable,
          DocumentLine,
          $$DocumentLinesTableFilterComposer,
          $$DocumentLinesTableOrderingComposer,
          $$DocumentLinesTableAnnotationComposer,
          $$DocumentLinesTableCreateCompanionBuilder,
          $$DocumentLinesTableUpdateCompanionBuilder,
          (DocumentLine, $$DocumentLinesTableReferences),
          DocumentLine,
          PrefetchHooks Function({bool documentId, bool produitId})
        > {
  $$DocumentLinesTableTableManager(_$AppDatabase db, $DocumentLinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DocumentLinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DocumentLinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DocumentLinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> documentId = const Value.absent(),
                Value<int> produitId = const Value.absent(),
                Value<String> designation = const Value.absent(),
                Value<double> quantite = const Value.absent(),
                Value<int> prixUnitaire = const Value.absent(),
                Value<double> tvaRate = const Value.absent(),
                Value<int> totalHt = const Value.absent(),
              }) => DocumentLinesCompanion(
                id: id,
                documentId: documentId,
                produitId: produitId,
                designation: designation,
                quantite: quantite,
                prixUnitaire: prixUnitaire,
                tvaRate: tvaRate,
                totalHt: totalHt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int documentId,
                required int produitId,
                required String designation,
                required double quantite,
                required int prixUnitaire,
                required double tvaRate,
                required int totalHt,
              }) => DocumentLinesCompanion.insert(
                id: id,
                documentId: documentId,
                produitId: produitId,
                designation: designation,
                quantite: quantite,
                prixUnitaire: prixUnitaire,
                tvaRate: tvaRate,
                totalHt: totalHt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$DocumentLinesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({documentId = false, produitId = false}) {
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
                    if (documentId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.documentId,
                                referencedTable: $$DocumentLinesTableReferences
                                    ._documentIdTable(db),
                                referencedColumn: $$DocumentLinesTableReferences
                                    ._documentIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (produitId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.produitId,
                                referencedTable: $$DocumentLinesTableReferences
                                    ._produitIdTable(db),
                                referencedColumn: $$DocumentLinesTableReferences
                                    ._produitIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$DocumentLinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DocumentLinesTable,
      DocumentLine,
      $$DocumentLinesTableFilterComposer,
      $$DocumentLinesTableOrderingComposer,
      $$DocumentLinesTableAnnotationComposer,
      $$DocumentLinesTableCreateCompanionBuilder,
      $$DocumentLinesTableUpdateCompanionBuilder,
      (DocumentLine, $$DocumentLinesTableReferences),
      DocumentLine,
      PrefetchHooks Function({bool documentId, bool produitId})
    >;
typedef $$NumberingTableCreateCompanionBuilder =
    NumberingCompanion Function({
      required String docType,
      required int annee,
      Value<int> lastNumber,
      Value<int> rowid,
    });
typedef $$NumberingTableUpdateCompanionBuilder =
    NumberingCompanion Function({
      Value<String> docType,
      Value<int> annee,
      Value<int> lastNumber,
      Value<int> rowid,
    });

class $$NumberingTableFilterComposer
    extends Composer<_$AppDatabase, $NumberingTable> {
  $$NumberingTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get docType => $composableBuilder(
    column: $table.docType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get annee => $composableBuilder(
    column: $table.annee,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastNumber => $composableBuilder(
    column: $table.lastNumber,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NumberingTableOrderingComposer
    extends Composer<_$AppDatabase, $NumberingTable> {
  $$NumberingTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get docType => $composableBuilder(
    column: $table.docType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get annee => $composableBuilder(
    column: $table.annee,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastNumber => $composableBuilder(
    column: $table.lastNumber,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NumberingTableAnnotationComposer
    extends Composer<_$AppDatabase, $NumberingTable> {
  $$NumberingTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get docType =>
      $composableBuilder(column: $table.docType, builder: (column) => column);

  GeneratedColumn<int> get annee =>
      $composableBuilder(column: $table.annee, builder: (column) => column);

  GeneratedColumn<int> get lastNumber => $composableBuilder(
    column: $table.lastNumber,
    builder: (column) => column,
  );
}

class $$NumberingTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NumberingTable,
          NumberingData,
          $$NumberingTableFilterComposer,
          $$NumberingTableOrderingComposer,
          $$NumberingTableAnnotationComposer,
          $$NumberingTableCreateCompanionBuilder,
          $$NumberingTableUpdateCompanionBuilder,
          (
            NumberingData,
            BaseReferences<_$AppDatabase, $NumberingTable, NumberingData>,
          ),
          NumberingData,
          PrefetchHooks Function()
        > {
  $$NumberingTableTableManager(_$AppDatabase db, $NumberingTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NumberingTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NumberingTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NumberingTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> docType = const Value.absent(),
                Value<int> annee = const Value.absent(),
                Value<int> lastNumber = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NumberingCompanion(
                docType: docType,
                annee: annee,
                lastNumber: lastNumber,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String docType,
                required int annee,
                Value<int> lastNumber = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NumberingCompanion.insert(
                docType: docType,
                annee: annee,
                lastNumber: lastNumber,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NumberingTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NumberingTable,
      NumberingData,
      $$NumberingTableFilterComposer,
      $$NumberingTableOrderingComposer,
      $$NumberingTableAnnotationComposer,
      $$NumberingTableCreateCompanionBuilder,
      $$NumberingTableUpdateCompanionBuilder,
      (
        NumberingData,
        BaseReferences<_$AppDatabase, $NumberingTable, NumberingData>,
      ),
      NumberingData,
      PrefetchHooks Function()
    >;
typedef $$MilkCollectionsTableCreateCompanionBuilder =
    MilkCollectionsCompanion Function({
      Value<int> id,
      required int eleveurId,
      required DateTime date,
      Value<double?> litresMatin,
      Value<double?> litresSoir,
      Value<double?> densite,
      required int prixUnitaire,
    });
typedef $$MilkCollectionsTableUpdateCompanionBuilder =
    MilkCollectionsCompanion Function({
      Value<int> id,
      Value<int> eleveurId,
      Value<DateTime> date,
      Value<double?> litresMatin,
      Value<double?> litresSoir,
      Value<double?> densite,
      Value<int> prixUnitaire,
    });

final class $$MilkCollectionsTableReferences
    extends
        BaseReferences<_$AppDatabase, $MilkCollectionsTable, MilkCollection> {
  $$MilkCollectionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $EleveursTable _eleveurIdTable(_$AppDatabase db) =>
      db.eleveurs.createAlias('milk_collections__eleveur_id__eleveurs__id');

  $$EleveursTableProcessedTableManager get eleveurId {
    final $_column = $_itemColumn<int>('eleveur_id')!;

    final manager = $$EleveursTableTableManager(
      $_db,
      $_db.eleveurs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_eleveurIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MilkCollectionsTableFilterComposer
    extends Composer<_$AppDatabase, $MilkCollectionsTable> {
  $$MilkCollectionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get litresMatin => $composableBuilder(
    column: $table.litresMatin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get litresSoir => $composableBuilder(
    column: $table.litresSoir,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get densite => $composableBuilder(
    column: $table.densite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get prixUnitaire => $composableBuilder(
    column: $table.prixUnitaire,
    builder: (column) => ColumnFilters(column),
  );

  $$EleveursTableFilterComposer get eleveurId {
    final $$EleveursTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eleveurId,
      referencedTable: $db.eleveurs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EleveursTableFilterComposer(
            $db: $db,
            $table: $db.eleveurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MilkCollectionsTableOrderingComposer
    extends Composer<_$AppDatabase, $MilkCollectionsTable> {
  $$MilkCollectionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get litresMatin => $composableBuilder(
    column: $table.litresMatin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get litresSoir => $composableBuilder(
    column: $table.litresSoir,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get densite => $composableBuilder(
    column: $table.densite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get prixUnitaire => $composableBuilder(
    column: $table.prixUnitaire,
    builder: (column) => ColumnOrderings(column),
  );

  $$EleveursTableOrderingComposer get eleveurId {
    final $$EleveursTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eleveurId,
      referencedTable: $db.eleveurs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EleveursTableOrderingComposer(
            $db: $db,
            $table: $db.eleveurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MilkCollectionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MilkCollectionsTable> {
  $$MilkCollectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get litresMatin => $composableBuilder(
    column: $table.litresMatin,
    builder: (column) => column,
  );

  GeneratedColumn<double> get litresSoir => $composableBuilder(
    column: $table.litresSoir,
    builder: (column) => column,
  );

  GeneratedColumn<double> get densite =>
      $composableBuilder(column: $table.densite, builder: (column) => column);

  GeneratedColumn<int> get prixUnitaire => $composableBuilder(
    column: $table.prixUnitaire,
    builder: (column) => column,
  );

  $$EleveursTableAnnotationComposer get eleveurId {
    final $$EleveursTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eleveurId,
      referencedTable: $db.eleveurs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EleveursTableAnnotationComposer(
            $db: $db,
            $table: $db.eleveurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MilkCollectionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MilkCollectionsTable,
          MilkCollection,
          $$MilkCollectionsTableFilterComposer,
          $$MilkCollectionsTableOrderingComposer,
          $$MilkCollectionsTableAnnotationComposer,
          $$MilkCollectionsTableCreateCompanionBuilder,
          $$MilkCollectionsTableUpdateCompanionBuilder,
          (MilkCollection, $$MilkCollectionsTableReferences),
          MilkCollection,
          PrefetchHooks Function({bool eleveurId})
        > {
  $$MilkCollectionsTableTableManager(
    _$AppDatabase db,
    $MilkCollectionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MilkCollectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MilkCollectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MilkCollectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> eleveurId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<double?> litresMatin = const Value.absent(),
                Value<double?> litresSoir = const Value.absent(),
                Value<double?> densite = const Value.absent(),
                Value<int> prixUnitaire = const Value.absent(),
              }) => MilkCollectionsCompanion(
                id: id,
                eleveurId: eleveurId,
                date: date,
                litresMatin: litresMatin,
                litresSoir: litresSoir,
                densite: densite,
                prixUnitaire: prixUnitaire,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int eleveurId,
                required DateTime date,
                Value<double?> litresMatin = const Value.absent(),
                Value<double?> litresSoir = const Value.absent(),
                Value<double?> densite = const Value.absent(),
                required int prixUnitaire,
              }) => MilkCollectionsCompanion.insert(
                id: id,
                eleveurId: eleveurId,
                date: date,
                litresMatin: litresMatin,
                litresSoir: litresSoir,
                densite: densite,
                prixUnitaire: prixUnitaire,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$MilkCollectionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({eleveurId = false}) {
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
                    if (eleveurId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.eleveurId,
                                referencedTable:
                                    $$MilkCollectionsTableReferences
                                        ._eleveurIdTable(db),
                                referencedColumn:
                                    $$MilkCollectionsTableReferences
                                        ._eleveurIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$MilkCollectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MilkCollectionsTable,
      MilkCollection,
      $$MilkCollectionsTableFilterComposer,
      $$MilkCollectionsTableOrderingComposer,
      $$MilkCollectionsTableAnnotationComposer,
      $$MilkCollectionsTableCreateCompanionBuilder,
      $$MilkCollectionsTableUpdateCompanionBuilder,
      (MilkCollection, $$MilkCollectionsTableReferences),
      MilkCollection,
      PrefetchHooks Function({bool eleveurId})
    >;
typedef $$MilkDeliveriesTableCreateCompanionBuilder =
    MilkDeliveriesCompanion Function({
      Value<int> id,
      required int laiterieId,
      required DateTime date,
      required double litres,
      required int prixUnitaire,
      Value<String?> note,
    });
typedef $$MilkDeliveriesTableUpdateCompanionBuilder =
    MilkDeliveriesCompanion Function({
      Value<int> id,
      Value<int> laiterieId,
      Value<DateTime> date,
      Value<double> litres,
      Value<int> prixUnitaire,
      Value<String?> note,
    });

final class $$MilkDeliveriesTableReferences
    extends BaseReferences<_$AppDatabase, $MilkDeliveriesTable, MilkDelivery> {
  $$MilkDeliveriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LaiteriesTable _laiterieIdTable(_$AppDatabase db) =>
      db.laiteries.createAlias('milk_deliveries__laiterie_id__laiteries__id');

  $$LaiteriesTableProcessedTableManager get laiterieId {
    final $_column = $_itemColumn<int>('laiterie_id')!;

    final manager = $$LaiteriesTableTableManager(
      $_db,
      $_db.laiteries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_laiterieIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MilkDeliveriesTableFilterComposer
    extends Composer<_$AppDatabase, $MilkDeliveriesTable> {
  $$MilkDeliveriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get litres => $composableBuilder(
    column: $table.litres,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get prixUnitaire => $composableBuilder(
    column: $table.prixUnitaire,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  $$LaiteriesTableFilterComposer get laiterieId {
    final $$LaiteriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.laiterieId,
      referencedTable: $db.laiteries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LaiteriesTableFilterComposer(
            $db: $db,
            $table: $db.laiteries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MilkDeliveriesTableOrderingComposer
    extends Composer<_$AppDatabase, $MilkDeliveriesTable> {
  $$MilkDeliveriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get litres => $composableBuilder(
    column: $table.litres,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get prixUnitaire => $composableBuilder(
    column: $table.prixUnitaire,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  $$LaiteriesTableOrderingComposer get laiterieId {
    final $$LaiteriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.laiterieId,
      referencedTable: $db.laiteries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LaiteriesTableOrderingComposer(
            $db: $db,
            $table: $db.laiteries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MilkDeliveriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MilkDeliveriesTable> {
  $$MilkDeliveriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get litres =>
      $composableBuilder(column: $table.litres, builder: (column) => column);

  GeneratedColumn<int> get prixUnitaire => $composableBuilder(
    column: $table.prixUnitaire,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  $$LaiteriesTableAnnotationComposer get laiterieId {
    final $$LaiteriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.laiterieId,
      referencedTable: $db.laiteries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LaiteriesTableAnnotationComposer(
            $db: $db,
            $table: $db.laiteries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MilkDeliveriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MilkDeliveriesTable,
          MilkDelivery,
          $$MilkDeliveriesTableFilterComposer,
          $$MilkDeliveriesTableOrderingComposer,
          $$MilkDeliveriesTableAnnotationComposer,
          $$MilkDeliveriesTableCreateCompanionBuilder,
          $$MilkDeliveriesTableUpdateCompanionBuilder,
          (MilkDelivery, $$MilkDeliveriesTableReferences),
          MilkDelivery,
          PrefetchHooks Function({bool laiterieId})
        > {
  $$MilkDeliveriesTableTableManager(
    _$AppDatabase db,
    $MilkDeliveriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MilkDeliveriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MilkDeliveriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MilkDeliveriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> laiterieId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<double> litres = const Value.absent(),
                Value<int> prixUnitaire = const Value.absent(),
                Value<String?> note = const Value.absent(),
              }) => MilkDeliveriesCompanion(
                id: id,
                laiterieId: laiterieId,
                date: date,
                litres: litres,
                prixUnitaire: prixUnitaire,
                note: note,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int laiterieId,
                required DateTime date,
                required double litres,
                required int prixUnitaire,
                Value<String?> note = const Value.absent(),
              }) => MilkDeliveriesCompanion.insert(
                id: id,
                laiterieId: laiterieId,
                date: date,
                litres: litres,
                prixUnitaire: prixUnitaire,
                note: note,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$MilkDeliveriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({laiterieId = false}) {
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
                    if (laiterieId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.laiterieId,
                                referencedTable: $$MilkDeliveriesTableReferences
                                    ._laiterieIdTable(db),
                                referencedColumn:
                                    $$MilkDeliveriesTableReferences
                                        ._laiterieIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$MilkDeliveriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MilkDeliveriesTable,
      MilkDelivery,
      $$MilkDeliveriesTableFilterComposer,
      $$MilkDeliveriesTableOrderingComposer,
      $$MilkDeliveriesTableAnnotationComposer,
      $$MilkDeliveriesTableCreateCompanionBuilder,
      $$MilkDeliveriesTableUpdateCompanionBuilder,
      (MilkDelivery, $$MilkDeliveriesTableReferences),
      MilkDelivery,
      PrefetchHooks Function({bool laiterieId})
    >;
typedef $$MilkStatementsTableCreateCompanionBuilder =
    MilkStatementsCompanion Function({
      Value<int> id,
      required int eleveurId,
      required DateTime periodStart,
      required DateTime periodEnd,
      required double totalLitres,
      required int montantLait,
      Value<int> primes,
      Value<int> deductionAliments,
      required int net,
      Value<String> statut,
    });
typedef $$MilkStatementsTableUpdateCompanionBuilder =
    MilkStatementsCompanion Function({
      Value<int> id,
      Value<int> eleveurId,
      Value<DateTime> periodStart,
      Value<DateTime> periodEnd,
      Value<double> totalLitres,
      Value<int> montantLait,
      Value<int> primes,
      Value<int> deductionAliments,
      Value<int> net,
      Value<String> statut,
    });

final class $$MilkStatementsTableReferences
    extends BaseReferences<_$AppDatabase, $MilkStatementsTable, MilkStatement> {
  $$MilkStatementsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $EleveursTable _eleveurIdTable(_$AppDatabase db) =>
      db.eleveurs.createAlias('milk_statements__eleveur_id__eleveurs__id');

  $$EleveursTableProcessedTableManager get eleveurId {
    final $_column = $_itemColumn<int>('eleveur_id')!;

    final manager = $$EleveursTableTableManager(
      $_db,
      $_db.eleveurs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_eleveurIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $BankTransferExportLinesTable,
    List<BankTransferExportLine>
  >
  _bankTransferExportLinesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.bankTransferExportLines,
        aliasName:
            'milk_statements__id__bank_transfer_export_lines__statement_id',
      );

  $$BankTransferExportLinesTableProcessedTableManager
  get bankTransferExportLinesRefs {
    final manager = $$BankTransferExportLinesTableTableManager(
      $_db,
      $_db.bankTransferExportLines,
    ).filter((f) => f.statementId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _bankTransferExportLinesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MilkStatementsTableFilterComposer
    extends Composer<_$AppDatabase, $MilkStatementsTable> {
  $$MilkStatementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get periodEnd => $composableBuilder(
    column: $table.periodEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalLitres => $composableBuilder(
    column: $table.totalLitres,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get montantLait => $composableBuilder(
    column: $table.montantLait,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get primes => $composableBuilder(
    column: $table.primes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deductionAliments => $composableBuilder(
    column: $table.deductionAliments,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get net => $composableBuilder(
    column: $table.net,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statut => $composableBuilder(
    column: $table.statut,
    builder: (column) => ColumnFilters(column),
  );

  $$EleveursTableFilterComposer get eleveurId {
    final $$EleveursTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eleveurId,
      referencedTable: $db.eleveurs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EleveursTableFilterComposer(
            $db: $db,
            $table: $db.eleveurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> bankTransferExportLinesRefs(
    Expression<bool> Function($$BankTransferExportLinesTableFilterComposer f) f,
  ) {
    final $$BankTransferExportLinesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.bankTransferExportLines,
          getReferencedColumn: (t) => t.statementId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BankTransferExportLinesTableFilterComposer(
                $db: $db,
                $table: $db.bankTransferExportLines,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$MilkStatementsTableOrderingComposer
    extends Composer<_$AppDatabase, $MilkStatementsTable> {
  $$MilkStatementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get periodEnd => $composableBuilder(
    column: $table.periodEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalLitres => $composableBuilder(
    column: $table.totalLitres,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get montantLait => $composableBuilder(
    column: $table.montantLait,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get primes => $composableBuilder(
    column: $table.primes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deductionAliments => $composableBuilder(
    column: $table.deductionAliments,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get net => $composableBuilder(
    column: $table.net,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statut => $composableBuilder(
    column: $table.statut,
    builder: (column) => ColumnOrderings(column),
  );

  $$EleveursTableOrderingComposer get eleveurId {
    final $$EleveursTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eleveurId,
      referencedTable: $db.eleveurs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EleveursTableOrderingComposer(
            $db: $db,
            $table: $db.eleveurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MilkStatementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MilkStatementsTable> {
  $$MilkStatementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get periodEnd =>
      $composableBuilder(column: $table.periodEnd, builder: (column) => column);

  GeneratedColumn<double> get totalLitres => $composableBuilder(
    column: $table.totalLitres,
    builder: (column) => column,
  );

  GeneratedColumn<int> get montantLait => $composableBuilder(
    column: $table.montantLait,
    builder: (column) => column,
  );

  GeneratedColumn<int> get primes =>
      $composableBuilder(column: $table.primes, builder: (column) => column);

  GeneratedColumn<int> get deductionAliments => $composableBuilder(
    column: $table.deductionAliments,
    builder: (column) => column,
  );

  GeneratedColumn<int> get net =>
      $composableBuilder(column: $table.net, builder: (column) => column);

  GeneratedColumn<String> get statut =>
      $composableBuilder(column: $table.statut, builder: (column) => column);

  $$EleveursTableAnnotationComposer get eleveurId {
    final $$EleveursTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eleveurId,
      referencedTable: $db.eleveurs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EleveursTableAnnotationComposer(
            $db: $db,
            $table: $db.eleveurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> bankTransferExportLinesRefs<T extends Object>(
    Expression<T> Function($$BankTransferExportLinesTableAnnotationComposer a)
    f,
  ) {
    final $$BankTransferExportLinesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.bankTransferExportLines,
          getReferencedColumn: (t) => t.statementId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BankTransferExportLinesTableAnnotationComposer(
                $db: $db,
                $table: $db.bankTransferExportLines,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$MilkStatementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MilkStatementsTable,
          MilkStatement,
          $$MilkStatementsTableFilterComposer,
          $$MilkStatementsTableOrderingComposer,
          $$MilkStatementsTableAnnotationComposer,
          $$MilkStatementsTableCreateCompanionBuilder,
          $$MilkStatementsTableUpdateCompanionBuilder,
          (MilkStatement, $$MilkStatementsTableReferences),
          MilkStatement,
          PrefetchHooks Function({
            bool eleveurId,
            bool bankTransferExportLinesRefs,
          })
        > {
  $$MilkStatementsTableTableManager(
    _$AppDatabase db,
    $MilkStatementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MilkStatementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MilkStatementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MilkStatementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> eleveurId = const Value.absent(),
                Value<DateTime> periodStart = const Value.absent(),
                Value<DateTime> periodEnd = const Value.absent(),
                Value<double> totalLitres = const Value.absent(),
                Value<int> montantLait = const Value.absent(),
                Value<int> primes = const Value.absent(),
                Value<int> deductionAliments = const Value.absent(),
                Value<int> net = const Value.absent(),
                Value<String> statut = const Value.absent(),
              }) => MilkStatementsCompanion(
                id: id,
                eleveurId: eleveurId,
                periodStart: periodStart,
                periodEnd: periodEnd,
                totalLitres: totalLitres,
                montantLait: montantLait,
                primes: primes,
                deductionAliments: deductionAliments,
                net: net,
                statut: statut,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int eleveurId,
                required DateTime periodStart,
                required DateTime periodEnd,
                required double totalLitres,
                required int montantLait,
                Value<int> primes = const Value.absent(),
                Value<int> deductionAliments = const Value.absent(),
                required int net,
                Value<String> statut = const Value.absent(),
              }) => MilkStatementsCompanion.insert(
                id: id,
                eleveurId: eleveurId,
                periodStart: periodStart,
                periodEnd: periodEnd,
                totalLitres: totalLitres,
                montantLait: montantLait,
                primes: primes,
                deductionAliments: deductionAliments,
                net: net,
                statut: statut,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$MilkStatementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({eleveurId = false, bankTransferExportLinesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (bankTransferExportLinesRefs) db.bankTransferExportLines,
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
                        if (eleveurId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.eleveurId,
                                    referencedTable:
                                        $$MilkStatementsTableReferences
                                            ._eleveurIdTable(db),
                                    referencedColumn:
                                        $$MilkStatementsTableReferences
                                            ._eleveurIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (bankTransferExportLinesRefs)
                        await $_getPrefetchedData<
                          MilkStatement,
                          $MilkStatementsTable,
                          BankTransferExportLine
                        >(
                          currentTable: table,
                          referencedTable: $$MilkStatementsTableReferences
                              ._bankTransferExportLinesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MilkStatementsTableReferences(
                                db,
                                table,
                                p0,
                              ).bankTransferExportLinesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.statementId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MilkStatementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MilkStatementsTable,
      MilkStatement,
      $$MilkStatementsTableFilterComposer,
      $$MilkStatementsTableOrderingComposer,
      $$MilkStatementsTableAnnotationComposer,
      $$MilkStatementsTableCreateCompanionBuilder,
      $$MilkStatementsTableUpdateCompanionBuilder,
      (MilkStatement, $$MilkStatementsTableReferences),
      MilkStatement,
      PrefetchHooks Function({bool eleveurId, bool bankTransferExportLinesRefs})
    >;
typedef $$TiersMovementsTableCreateCompanionBuilder =
    TiersMovementsCompanion Function({
      Value<int> id,
      required String tiersType,
      required int tiersId,
      required DateTime date,
      Value<int> debit,
      Value<int> credit,
      Value<String?> sourceType,
      Value<int?> sourceId,
      Value<String?> libelle,
    });
typedef $$TiersMovementsTableUpdateCompanionBuilder =
    TiersMovementsCompanion Function({
      Value<int> id,
      Value<String> tiersType,
      Value<int> tiersId,
      Value<DateTime> date,
      Value<int> debit,
      Value<int> credit,
      Value<String?> sourceType,
      Value<int?> sourceId,
      Value<String?> libelle,
    });

class $$TiersMovementsTableFilterComposer
    extends Composer<_$AppDatabase, $TiersMovementsTable> {
  $$TiersMovementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tiersType => $composableBuilder(
    column: $table.tiersType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tiersId => $composableBuilder(
    column: $table.tiersId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get debit => $composableBuilder(
    column: $table.debit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get credit => $composableBuilder(
    column: $table.credit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get libelle => $composableBuilder(
    column: $table.libelle,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TiersMovementsTableOrderingComposer
    extends Composer<_$AppDatabase, $TiersMovementsTable> {
  $$TiersMovementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tiersType => $composableBuilder(
    column: $table.tiersType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tiersId => $composableBuilder(
    column: $table.tiersId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get debit => $composableBuilder(
    column: $table.debit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get credit => $composableBuilder(
    column: $table.credit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get libelle => $composableBuilder(
    column: $table.libelle,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TiersMovementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TiersMovementsTable> {
  $$TiersMovementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tiersType =>
      $composableBuilder(column: $table.tiersType, builder: (column) => column);

  GeneratedColumn<int> get tiersId =>
      $composableBuilder(column: $table.tiersId, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get debit =>
      $composableBuilder(column: $table.debit, builder: (column) => column);

  GeneratedColumn<int> get credit =>
      $composableBuilder(column: $table.credit, builder: (column) => column);

  GeneratedColumn<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get libelle =>
      $composableBuilder(column: $table.libelle, builder: (column) => column);
}

class $$TiersMovementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TiersMovementsTable,
          TiersMovement,
          $$TiersMovementsTableFilterComposer,
          $$TiersMovementsTableOrderingComposer,
          $$TiersMovementsTableAnnotationComposer,
          $$TiersMovementsTableCreateCompanionBuilder,
          $$TiersMovementsTableUpdateCompanionBuilder,
          (
            TiersMovement,
            BaseReferences<_$AppDatabase, $TiersMovementsTable, TiersMovement>,
          ),
          TiersMovement,
          PrefetchHooks Function()
        > {
  $$TiersMovementsTableTableManager(
    _$AppDatabase db,
    $TiersMovementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TiersMovementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TiersMovementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TiersMovementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> tiersType = const Value.absent(),
                Value<int> tiersId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> debit = const Value.absent(),
                Value<int> credit = const Value.absent(),
                Value<String?> sourceType = const Value.absent(),
                Value<int?> sourceId = const Value.absent(),
                Value<String?> libelle = const Value.absent(),
              }) => TiersMovementsCompanion(
                id: id,
                tiersType: tiersType,
                tiersId: tiersId,
                date: date,
                debit: debit,
                credit: credit,
                sourceType: sourceType,
                sourceId: sourceId,
                libelle: libelle,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String tiersType,
                required int tiersId,
                required DateTime date,
                Value<int> debit = const Value.absent(),
                Value<int> credit = const Value.absent(),
                Value<String?> sourceType = const Value.absent(),
                Value<int?> sourceId = const Value.absent(),
                Value<String?> libelle = const Value.absent(),
              }) => TiersMovementsCompanion.insert(
                id: id,
                tiersType: tiersType,
                tiersId: tiersId,
                date: date,
                debit: debit,
                credit: credit,
                sourceType: sourceType,
                sourceId: sourceId,
                libelle: libelle,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TiersMovementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TiersMovementsTable,
      TiersMovement,
      $$TiersMovementsTableFilterComposer,
      $$TiersMovementsTableOrderingComposer,
      $$TiersMovementsTableAnnotationComposer,
      $$TiersMovementsTableCreateCompanionBuilder,
      $$TiersMovementsTableUpdateCompanionBuilder,
      (
        TiersMovement,
        BaseReferences<_$AppDatabase, $TiersMovementsTable, TiersMovement>,
      ),
      TiersMovement,
      PrefetchHooks Function()
    >;
typedef $$CashMovementsTableCreateCompanionBuilder =
    CashMovementsCompanion Function({
      Value<int> id,
      required DateTime date,
      required String type,
      required int montant,
      Value<String?> sourceType,
      Value<int?> sourceId,
      Value<String?> libelle,
      required int userId,
    });
typedef $$CashMovementsTableUpdateCompanionBuilder =
    CashMovementsCompanion Function({
      Value<int> id,
      Value<DateTime> date,
      Value<String> type,
      Value<int> montant,
      Value<String?> sourceType,
      Value<int?> sourceId,
      Value<String?> libelle,
      Value<int> userId,
    });

final class $$CashMovementsTableReferences
    extends BaseReferences<_$AppDatabase, $CashMovementsTable, CashMovement> {
  $$CashMovementsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UsersTable _userIdTable(_$AppDatabase db) =>
      db.users.createAlias('cash_movements__user_id__users__id');

  $$UsersTableProcessedTableManager get userId {
    final $_column = $_itemColumn<int>('user_id')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CashMovementsTableFilterComposer
    extends Composer<_$AppDatabase, $CashMovementsTable> {
  $$CashMovementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get montant => $composableBuilder(
    column: $table.montant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get libelle => $composableBuilder(
    column: $table.libelle,
    builder: (column) => ColumnFilters(column),
  );

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CashMovementsTableOrderingComposer
    extends Composer<_$AppDatabase, $CashMovementsTable> {
  $$CashMovementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get montant => $composableBuilder(
    column: $table.montant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get libelle => $composableBuilder(
    column: $table.libelle,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CashMovementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CashMovementsTable> {
  $$CashMovementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get montant =>
      $composableBuilder(column: $table.montant, builder: (column) => column);

  GeneratedColumn<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get libelle =>
      $composableBuilder(column: $table.libelle, builder: (column) => column);

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CashMovementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CashMovementsTable,
          CashMovement,
          $$CashMovementsTableFilterComposer,
          $$CashMovementsTableOrderingComposer,
          $$CashMovementsTableAnnotationComposer,
          $$CashMovementsTableCreateCompanionBuilder,
          $$CashMovementsTableUpdateCompanionBuilder,
          (CashMovement, $$CashMovementsTableReferences),
          CashMovement,
          PrefetchHooks Function({bool userId})
        > {
  $$CashMovementsTableTableManager(_$AppDatabase db, $CashMovementsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CashMovementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CashMovementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CashMovementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> montant = const Value.absent(),
                Value<String?> sourceType = const Value.absent(),
                Value<int?> sourceId = const Value.absent(),
                Value<String?> libelle = const Value.absent(),
                Value<int> userId = const Value.absent(),
              }) => CashMovementsCompanion(
                id: id,
                date: date,
                type: type,
                montant: montant,
                sourceType: sourceType,
                sourceId: sourceId,
                libelle: libelle,
                userId: userId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime date,
                required String type,
                required int montant,
                Value<String?> sourceType = const Value.absent(),
                Value<int?> sourceId = const Value.absent(),
                Value<String?> libelle = const Value.absent(),
                required int userId,
              }) => CashMovementsCompanion.insert(
                id: id,
                date: date,
                type: type,
                montant: montant,
                sourceType: sourceType,
                sourceId: sourceId,
                libelle: libelle,
                userId: userId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CashMovementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({userId = false}) {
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
                    if (userId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.userId,
                                referencedTable: $$CashMovementsTableReferences
                                    ._userIdTable(db),
                                referencedColumn: $$CashMovementsTableReferences
                                    ._userIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$CashMovementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CashMovementsTable,
      CashMovement,
      $$CashMovementsTableFilterComposer,
      $$CashMovementsTableOrderingComposer,
      $$CashMovementsTableAnnotationComposer,
      $$CashMovementsTableCreateCompanionBuilder,
      $$CashMovementsTableUpdateCompanionBuilder,
      (CashMovement, $$CashMovementsTableReferences),
      CashMovement,
      PrefetchHooks Function({bool userId})
    >;
typedef $$ExpenseCategoriesTableCreateCompanionBuilder =
    ExpenseCategoriesCompanion Function({Value<int> id, required String nom});
typedef $$ExpenseCategoriesTableUpdateCompanionBuilder =
    ExpenseCategoriesCompanion Function({Value<int> id, Value<String> nom});

final class $$ExpenseCategoriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ExpenseCategoriesTable,
          ExpenseCategory
        > {
  $$ExpenseCategoriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$ExpensesTable, List<Expense>> _expensesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.expenses,
    aliasName: 'expense_categories__id__expenses__category_id',
  );

  $$ExpensesTableProcessedTableManager get expensesRefs {
    final manager = $$ExpensesTableTableManager(
      $_db,
      $_db.expenses,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_expensesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ExpenseCategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $ExpenseCategoriesTable> {
  $$ExpenseCategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> expensesRefs(
    Expression<bool> Function($$ExpensesTableFilterComposer f) f,
  ) {
    final $$ExpensesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensesTableFilterComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExpenseCategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpenseCategoriesTable> {
  $$ExpenseCategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExpenseCategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpenseCategoriesTable> {
  $$ExpenseCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nom =>
      $composableBuilder(column: $table.nom, builder: (column) => column);

  Expression<T> expensesRefs<T extends Object>(
    Expression<T> Function($$ExpensesTableAnnotationComposer a) f,
  ) {
    final $$ExpensesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensesTableAnnotationComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExpenseCategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExpenseCategoriesTable,
          ExpenseCategory,
          $$ExpenseCategoriesTableFilterComposer,
          $$ExpenseCategoriesTableOrderingComposer,
          $$ExpenseCategoriesTableAnnotationComposer,
          $$ExpenseCategoriesTableCreateCompanionBuilder,
          $$ExpenseCategoriesTableUpdateCompanionBuilder,
          (ExpenseCategory, $$ExpenseCategoriesTableReferences),
          ExpenseCategory,
          PrefetchHooks Function({bool expensesRefs})
        > {
  $$ExpenseCategoriesTableTableManager(
    _$AppDatabase db,
    $ExpenseCategoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpenseCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpenseCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpenseCategoriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nom = const Value.absent(),
              }) => ExpenseCategoriesCompanion(id: id, nom: nom),
          createCompanionCallback:
              ({Value<int> id = const Value.absent(), required String nom}) =>
                  ExpenseCategoriesCompanion.insert(id: id, nom: nom),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ExpenseCategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({expensesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (expensesRefs) db.expenses],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (expensesRefs)
                    await $_getPrefetchedData<
                      ExpenseCategory,
                      $ExpenseCategoriesTable,
                      Expense
                    >(
                      currentTable: table,
                      referencedTable: $$ExpenseCategoriesTableReferences
                          ._expensesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ExpenseCategoriesTableReferences(
                            db,
                            table,
                            p0,
                          ).expensesRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.categoryId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ExpenseCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExpenseCategoriesTable,
      ExpenseCategory,
      $$ExpenseCategoriesTableFilterComposer,
      $$ExpenseCategoriesTableOrderingComposer,
      $$ExpenseCategoriesTableAnnotationComposer,
      $$ExpenseCategoriesTableCreateCompanionBuilder,
      $$ExpenseCategoriesTableUpdateCompanionBuilder,
      (ExpenseCategory, $$ExpenseCategoriesTableReferences),
      ExpenseCategory,
      PrefetchHooks Function({bool expensesRefs})
    >;
typedef $$ExpensesTableCreateCompanionBuilder =
    ExpensesCompanion Function({
      Value<int> id,
      required int categoryId,
      required DateTime date,
      required int montant,
      Value<String?> libelle,
      Value<String?> paymentMode,
      required int userId,
    });
typedef $$ExpensesTableUpdateCompanionBuilder =
    ExpensesCompanion Function({
      Value<int> id,
      Value<int> categoryId,
      Value<DateTime> date,
      Value<int> montant,
      Value<String?> libelle,
      Value<String?> paymentMode,
      Value<int> userId,
    });

final class $$ExpensesTableReferences
    extends BaseReferences<_$AppDatabase, $ExpensesTable, Expense> {
  $$ExpensesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ExpenseCategoriesTable _categoryIdTable(_$AppDatabase db) => db
      .expenseCategories
      .createAlias('expenses__category_id__expense_categories__id');

  $$ExpenseCategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<int>('category_id')!;

    final manager = $$ExpenseCategoriesTableTableManager(
      $_db,
      $_db.expenseCategories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $UsersTable _userIdTable(_$AppDatabase db) =>
      db.users.createAlias('expenses__user_id__users__id');

  $$UsersTableProcessedTableManager get userId {
    final $_column = $_itemColumn<int>('user_id')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ExpensesTableFilterComposer
    extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get montant => $composableBuilder(
    column: $table.montant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get libelle => $composableBuilder(
    column: $table.libelle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentMode => $composableBuilder(
    column: $table.paymentMode,
    builder: (column) => ColumnFilters(column),
  );

  $$ExpenseCategoriesTableFilterComposer get categoryId {
    final $$ExpenseCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.expenseCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpenseCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.expenseCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExpensesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get montant => $composableBuilder(
    column: $table.montant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get libelle => $composableBuilder(
    column: $table.libelle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentMode => $composableBuilder(
    column: $table.paymentMode,
    builder: (column) => ColumnOrderings(column),
  );

  $$ExpenseCategoriesTableOrderingComposer get categoryId {
    final $$ExpenseCategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.expenseCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpenseCategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.expenseCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExpensesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get montant =>
      $composableBuilder(column: $table.montant, builder: (column) => column);

  GeneratedColumn<String> get libelle =>
      $composableBuilder(column: $table.libelle, builder: (column) => column);

  GeneratedColumn<String> get paymentMode => $composableBuilder(
    column: $table.paymentMode,
    builder: (column) => column,
  );

  $$ExpenseCategoriesTableAnnotationComposer get categoryId {
    final $$ExpenseCategoriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.categoryId,
          referencedTable: $db.expenseCategories,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExpenseCategoriesTableAnnotationComposer(
                $db: $db,
                $table: $db.expenseCategories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExpensesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExpensesTable,
          Expense,
          $$ExpensesTableFilterComposer,
          $$ExpensesTableOrderingComposer,
          $$ExpensesTableAnnotationComposer,
          $$ExpensesTableCreateCompanionBuilder,
          $$ExpensesTableUpdateCompanionBuilder,
          (Expense, $$ExpensesTableReferences),
          Expense,
          PrefetchHooks Function({bool categoryId, bool userId})
        > {
  $$ExpensesTableTableManager(_$AppDatabase db, $ExpensesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpensesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> categoryId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> montant = const Value.absent(),
                Value<String?> libelle = const Value.absent(),
                Value<String?> paymentMode = const Value.absent(),
                Value<int> userId = const Value.absent(),
              }) => ExpensesCompanion(
                id: id,
                categoryId: categoryId,
                date: date,
                montant: montant,
                libelle: libelle,
                paymentMode: paymentMode,
                userId: userId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int categoryId,
                required DateTime date,
                required int montant,
                Value<String?> libelle = const Value.absent(),
                Value<String?> paymentMode = const Value.absent(),
                required int userId,
              }) => ExpensesCompanion.insert(
                id: id,
                categoryId: categoryId,
                date: date,
                montant: montant,
                libelle: libelle,
                paymentMode: paymentMode,
                userId: userId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ExpensesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({categoryId = false, userId = false}) {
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
                    if (categoryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.categoryId,
                                referencedTable: $$ExpensesTableReferences
                                    ._categoryIdTable(db),
                                referencedColumn: $$ExpensesTableReferences
                                    ._categoryIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (userId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.userId,
                                referencedTable: $$ExpensesTableReferences
                                    ._userIdTable(db),
                                referencedColumn: $$ExpensesTableReferences
                                    ._userIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$ExpensesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExpensesTable,
      Expense,
      $$ExpensesTableFilterComposer,
      $$ExpensesTableOrderingComposer,
      $$ExpensesTableAnnotationComposer,
      $$ExpensesTableCreateCompanionBuilder,
      $$ExpensesTableUpdateCompanionBuilder,
      (Expense, $$ExpensesTableReferences),
      Expense,
      PrefetchHooks Function({bool categoryId, bool userId})
    >;
typedef $$AuditLogTableCreateCompanionBuilder =
    AuditLogCompanion Function({
      Value<int> id,
      Value<int?> userId,
      required String action,
      Value<String?> entity,
      Value<int?> entityId,
      Value<String?> details,
      Value<DateTime> createdAt,
    });
typedef $$AuditLogTableUpdateCompanionBuilder =
    AuditLogCompanion Function({
      Value<int> id,
      Value<int?> userId,
      Value<String> action,
      Value<String?> entity,
      Value<int?> entityId,
      Value<String?> details,
      Value<DateTime> createdAt,
    });

final class $$AuditLogTableReferences
    extends BaseReferences<_$AppDatabase, $AuditLogTable, AuditLogData> {
  $$AuditLogTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UsersTable _userIdTable(_$AppDatabase db) =>
      db.users.createAlias('audit_log__user_id__users__id');

  $$UsersTableProcessedTableManager? get userId {
    final $_column = $_itemColumn<int>('user_id');
    if ($_column == null) return null;
    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AuditLogTableFilterComposer
    extends Composer<_$AppDatabase, $AuditLogTable> {
  $$AuditLogTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get details => $composableBuilder(
    column: $table.details,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AuditLogTableOrderingComposer
    extends Composer<_$AppDatabase, $AuditLogTable> {
  $$AuditLogTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get details => $composableBuilder(
    column: $table.details,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AuditLogTableAnnotationComposer
    extends Composer<_$AppDatabase, $AuditLogTable> {
  $$AuditLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => column);

  GeneratedColumn<int> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get details =>
      $composableBuilder(column: $table.details, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AuditLogTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AuditLogTable,
          AuditLogData,
          $$AuditLogTableFilterComposer,
          $$AuditLogTableOrderingComposer,
          $$AuditLogTableAnnotationComposer,
          $$AuditLogTableCreateCompanionBuilder,
          $$AuditLogTableUpdateCompanionBuilder,
          (AuditLogData, $$AuditLogTableReferences),
          AuditLogData,
          PrefetchHooks Function({bool userId})
        > {
  $$AuditLogTableTableManager(_$AppDatabase db, $AuditLogTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AuditLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AuditLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AuditLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> userId = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<String?> entity = const Value.absent(),
                Value<int?> entityId = const Value.absent(),
                Value<String?> details = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => AuditLogCompanion(
                id: id,
                userId: userId,
                action: action,
                entity: entity,
                entityId: entityId,
                details: details,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> userId = const Value.absent(),
                required String action,
                Value<String?> entity = const Value.absent(),
                Value<int?> entityId = const Value.absent(),
                Value<String?> details = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => AuditLogCompanion.insert(
                id: id,
                userId: userId,
                action: action,
                entity: entity,
                entityId: entityId,
                details: details,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$AuditLogTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({userId = false}) {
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
                    if (userId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.userId,
                                referencedTable: $$AuditLogTableReferences
                                    ._userIdTable(db),
                                referencedColumn: $$AuditLogTableReferences
                                    ._userIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$AuditLogTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AuditLogTable,
      AuditLogData,
      $$AuditLogTableFilterComposer,
      $$AuditLogTableOrderingComposer,
      $$AuditLogTableAnnotationComposer,
      $$AuditLogTableCreateCompanionBuilder,
      $$AuditLogTableUpdateCompanionBuilder,
      (AuditLogData, $$AuditLogTableReferences),
      AuditLogData,
      PrefetchHooks Function({bool userId})
    >;
typedef $$BankTransferExportsTableCreateCompanionBuilder =
    BankTransferExportsCompanion Function({
      Value<int> id,
      required String reference,
      required DateTime periodStart,
      required DateTime periodEnd,
      Value<DateTime> createdAt,
      required int createdBy,
      required String format,
      required int beneficiaryCount,
      required int totalAmount,
      Value<String> statut,
    });
typedef $$BankTransferExportsTableUpdateCompanionBuilder =
    BankTransferExportsCompanion Function({
      Value<int> id,
      Value<String> reference,
      Value<DateTime> periodStart,
      Value<DateTime> periodEnd,
      Value<DateTime> createdAt,
      Value<int> createdBy,
      Value<String> format,
      Value<int> beneficiaryCount,
      Value<int> totalAmount,
      Value<String> statut,
    });

final class $$BankTransferExportsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $BankTransferExportsTable,
          BankTransferExport
        > {
  $$BankTransferExportsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UsersTable _createdByTable(_$AppDatabase db) =>
      db.users.createAlias('bank_transfer_exports__created_by__users__id');

  $$UsersTableProcessedTableManager get createdBy {
    final $_column = $_itemColumn<int>('created_by')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_createdByTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $BankTransferExportLinesTable,
    List<BankTransferExportLine>
  >
  _bankTransferExportLinesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.bankTransferExportLines,
        aliasName:
            'bank_transfer_exports__id__bank_transfer_export_lines__export_id',
      );

  $$BankTransferExportLinesTableProcessedTableManager
  get bankTransferExportLinesRefs {
    final manager = $$BankTransferExportLinesTableTableManager(
      $_db,
      $_db.bankTransferExportLines,
    ).filter((f) => f.exportId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _bankTransferExportLinesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BankTransferExportsTableFilterComposer
    extends Composer<_$AppDatabase, $BankTransferExportsTable> {
  $$BankTransferExportsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get periodEnd => $composableBuilder(
    column: $table.periodEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get beneficiaryCount => $composableBuilder(
    column: $table.beneficiaryCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statut => $composableBuilder(
    column: $table.statut,
    builder: (column) => ColumnFilters(column),
  );

  $$UsersTableFilterComposer get createdBy {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.createdBy,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> bankTransferExportLinesRefs(
    Expression<bool> Function($$BankTransferExportLinesTableFilterComposer f) f,
  ) {
    final $$BankTransferExportLinesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.bankTransferExportLines,
          getReferencedColumn: (t) => t.exportId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BankTransferExportLinesTableFilterComposer(
                $db: $db,
                $table: $db.bankTransferExportLines,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$BankTransferExportsTableOrderingComposer
    extends Composer<_$AppDatabase, $BankTransferExportsTable> {
  $$BankTransferExportsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get periodEnd => $composableBuilder(
    column: $table.periodEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get beneficiaryCount => $composableBuilder(
    column: $table.beneficiaryCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statut => $composableBuilder(
    column: $table.statut,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get createdBy {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.createdBy,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BankTransferExportsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BankTransferExportsTable> {
  $$BankTransferExportsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => column);

  GeneratedColumn<DateTime> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get periodEnd =>
      $composableBuilder(column: $table.periodEnd, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumn<int> get beneficiaryCount => $composableBuilder(
    column: $table.beneficiaryCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get statut =>
      $composableBuilder(column: $table.statut, builder: (column) => column);

  $$UsersTableAnnotationComposer get createdBy {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.createdBy,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> bankTransferExportLinesRefs<T extends Object>(
    Expression<T> Function($$BankTransferExportLinesTableAnnotationComposer a)
    f,
  ) {
    final $$BankTransferExportLinesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.bankTransferExportLines,
          getReferencedColumn: (t) => t.exportId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BankTransferExportLinesTableAnnotationComposer(
                $db: $db,
                $table: $db.bankTransferExportLines,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$BankTransferExportsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BankTransferExportsTable,
          BankTransferExport,
          $$BankTransferExportsTableFilterComposer,
          $$BankTransferExportsTableOrderingComposer,
          $$BankTransferExportsTableAnnotationComposer,
          $$BankTransferExportsTableCreateCompanionBuilder,
          $$BankTransferExportsTableUpdateCompanionBuilder,
          (BankTransferExport, $$BankTransferExportsTableReferences),
          BankTransferExport,
          PrefetchHooks Function({
            bool createdBy,
            bool bankTransferExportLinesRefs,
          })
        > {
  $$BankTransferExportsTableTableManager(
    _$AppDatabase db,
    $BankTransferExportsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BankTransferExportsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BankTransferExportsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$BankTransferExportsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> reference = const Value.absent(),
                Value<DateTime> periodStart = const Value.absent(),
                Value<DateTime> periodEnd = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> createdBy = const Value.absent(),
                Value<String> format = const Value.absent(),
                Value<int> beneficiaryCount = const Value.absent(),
                Value<int> totalAmount = const Value.absent(),
                Value<String> statut = const Value.absent(),
              }) => BankTransferExportsCompanion(
                id: id,
                reference: reference,
                periodStart: periodStart,
                periodEnd: periodEnd,
                createdAt: createdAt,
                createdBy: createdBy,
                format: format,
                beneficiaryCount: beneficiaryCount,
                totalAmount: totalAmount,
                statut: statut,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String reference,
                required DateTime periodStart,
                required DateTime periodEnd,
                Value<DateTime> createdAt = const Value.absent(),
                required int createdBy,
                required String format,
                required int beneficiaryCount,
                required int totalAmount,
                Value<String> statut = const Value.absent(),
              }) => BankTransferExportsCompanion.insert(
                id: id,
                reference: reference,
                periodStart: periodStart,
                periodEnd: periodEnd,
                createdAt: createdAt,
                createdBy: createdBy,
                format: format,
                beneficiaryCount: beneficiaryCount,
                totalAmount: totalAmount,
                statut: statut,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$BankTransferExportsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({createdBy = false, bankTransferExportLinesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (bankTransferExportLinesRefs) db.bankTransferExportLines,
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
                        if (createdBy) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.createdBy,
                                    referencedTable:
                                        $$BankTransferExportsTableReferences
                                            ._createdByTable(db),
                                    referencedColumn:
                                        $$BankTransferExportsTableReferences
                                            ._createdByTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (bankTransferExportLinesRefs)
                        await $_getPrefetchedData<
                          BankTransferExport,
                          $BankTransferExportsTable,
                          BankTransferExportLine
                        >(
                          currentTable: table,
                          referencedTable: $$BankTransferExportsTableReferences
                              ._bankTransferExportLinesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BankTransferExportsTableReferences(
                                db,
                                table,
                                p0,
                              ).bankTransferExportLinesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.exportId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$BankTransferExportsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BankTransferExportsTable,
      BankTransferExport,
      $$BankTransferExportsTableFilterComposer,
      $$BankTransferExportsTableOrderingComposer,
      $$BankTransferExportsTableAnnotationComposer,
      $$BankTransferExportsTableCreateCompanionBuilder,
      $$BankTransferExportsTableUpdateCompanionBuilder,
      (BankTransferExport, $$BankTransferExportsTableReferences),
      BankTransferExport,
      PrefetchHooks Function({bool createdBy, bool bankTransferExportLinesRefs})
    >;
typedef $$BankTransferExportLinesTableCreateCompanionBuilder =
    BankTransferExportLinesCompanion Function({
      Value<int> id,
      required int exportId,
      required int eleveurId,
      required int statementId,
      required String beneficiaireNom,
      required String rib,
      required int montant,
    });
typedef $$BankTransferExportLinesTableUpdateCompanionBuilder =
    BankTransferExportLinesCompanion Function({
      Value<int> id,
      Value<int> exportId,
      Value<int> eleveurId,
      Value<int> statementId,
      Value<String> beneficiaireNom,
      Value<String> rib,
      Value<int> montant,
    });

final class $$BankTransferExportLinesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $BankTransferExportLinesTable,
          BankTransferExportLine
        > {
  $$BankTransferExportLinesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BankTransferExportsTable _exportIdTable(_$AppDatabase db) =>
      db.bankTransferExports.createAlias(
        'bank_transfer_export_lines__export_id__bank_transfer_exports__id',
      );

  $$BankTransferExportsTableProcessedTableManager get exportId {
    final $_column = $_itemColumn<int>('export_id')!;

    final manager = $$BankTransferExportsTableTableManager(
      $_db,
      $_db.bankTransferExports,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_exportIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $EleveursTable _eleveurIdTable(_$AppDatabase db) => db.eleveurs
      .createAlias('bank_transfer_export_lines__eleveur_id__eleveurs__id');

  $$EleveursTableProcessedTableManager get eleveurId {
    final $_column = $_itemColumn<int>('eleveur_id')!;

    final manager = $$EleveursTableTableManager(
      $_db,
      $_db.eleveurs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_eleveurIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MilkStatementsTable _statementIdTable(_$AppDatabase db) =>
      db.milkStatements.createAlias(
        'bank_transfer_export_lines__statement_id__milk_statements__id',
      );

  $$MilkStatementsTableProcessedTableManager get statementId {
    final $_column = $_itemColumn<int>('statement_id')!;

    final manager = $$MilkStatementsTableTableManager(
      $_db,
      $_db.milkStatements,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_statementIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BankTransferExportLinesTableFilterComposer
    extends Composer<_$AppDatabase, $BankTransferExportLinesTable> {
  $$BankTransferExportLinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get beneficiaireNom => $composableBuilder(
    column: $table.beneficiaireNom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rib => $composableBuilder(
    column: $table.rib,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get montant => $composableBuilder(
    column: $table.montant,
    builder: (column) => ColumnFilters(column),
  );

  $$BankTransferExportsTableFilterComposer get exportId {
    final $$BankTransferExportsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exportId,
      referencedTable: $db.bankTransferExports,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BankTransferExportsTableFilterComposer(
            $db: $db,
            $table: $db.bankTransferExports,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EleveursTableFilterComposer get eleveurId {
    final $$EleveursTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eleveurId,
      referencedTable: $db.eleveurs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EleveursTableFilterComposer(
            $db: $db,
            $table: $db.eleveurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MilkStatementsTableFilterComposer get statementId {
    final $$MilkStatementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.statementId,
      referencedTable: $db.milkStatements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MilkStatementsTableFilterComposer(
            $db: $db,
            $table: $db.milkStatements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BankTransferExportLinesTableOrderingComposer
    extends Composer<_$AppDatabase, $BankTransferExportLinesTable> {
  $$BankTransferExportLinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get beneficiaireNom => $composableBuilder(
    column: $table.beneficiaireNom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rib => $composableBuilder(
    column: $table.rib,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get montant => $composableBuilder(
    column: $table.montant,
    builder: (column) => ColumnOrderings(column),
  );

  $$BankTransferExportsTableOrderingComposer get exportId {
    final $$BankTransferExportsTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.exportId,
          referencedTable: $db.bankTransferExports,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BankTransferExportsTableOrderingComposer(
                $db: $db,
                $table: $db.bankTransferExports,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$EleveursTableOrderingComposer get eleveurId {
    final $$EleveursTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eleveurId,
      referencedTable: $db.eleveurs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EleveursTableOrderingComposer(
            $db: $db,
            $table: $db.eleveurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MilkStatementsTableOrderingComposer get statementId {
    final $$MilkStatementsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.statementId,
      referencedTable: $db.milkStatements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MilkStatementsTableOrderingComposer(
            $db: $db,
            $table: $db.milkStatements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BankTransferExportLinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BankTransferExportLinesTable> {
  $$BankTransferExportLinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get beneficiaireNom => $composableBuilder(
    column: $table.beneficiaireNom,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rib =>
      $composableBuilder(column: $table.rib, builder: (column) => column);

  GeneratedColumn<int> get montant =>
      $composableBuilder(column: $table.montant, builder: (column) => column);

  $$BankTransferExportsTableAnnotationComposer get exportId {
    final $$BankTransferExportsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.exportId,
          referencedTable: $db.bankTransferExports,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BankTransferExportsTableAnnotationComposer(
                $db: $db,
                $table: $db.bankTransferExports,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$EleveursTableAnnotationComposer get eleveurId {
    final $$EleveursTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eleveurId,
      referencedTable: $db.eleveurs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EleveursTableAnnotationComposer(
            $db: $db,
            $table: $db.eleveurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MilkStatementsTableAnnotationComposer get statementId {
    final $$MilkStatementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.statementId,
      referencedTable: $db.milkStatements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MilkStatementsTableAnnotationComposer(
            $db: $db,
            $table: $db.milkStatements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BankTransferExportLinesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BankTransferExportLinesTable,
          BankTransferExportLine,
          $$BankTransferExportLinesTableFilterComposer,
          $$BankTransferExportLinesTableOrderingComposer,
          $$BankTransferExportLinesTableAnnotationComposer,
          $$BankTransferExportLinesTableCreateCompanionBuilder,
          $$BankTransferExportLinesTableUpdateCompanionBuilder,
          (BankTransferExportLine, $$BankTransferExportLinesTableReferences),
          BankTransferExportLine,
          PrefetchHooks Function({
            bool exportId,
            bool eleveurId,
            bool statementId,
          })
        > {
  $$BankTransferExportLinesTableTableManager(
    _$AppDatabase db,
    $BankTransferExportLinesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BankTransferExportLinesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$BankTransferExportLinesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$BankTransferExportLinesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> exportId = const Value.absent(),
                Value<int> eleveurId = const Value.absent(),
                Value<int> statementId = const Value.absent(),
                Value<String> beneficiaireNom = const Value.absent(),
                Value<String> rib = const Value.absent(),
                Value<int> montant = const Value.absent(),
              }) => BankTransferExportLinesCompanion(
                id: id,
                exportId: exportId,
                eleveurId: eleveurId,
                statementId: statementId,
                beneficiaireNom: beneficiaireNom,
                rib: rib,
                montant: montant,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int exportId,
                required int eleveurId,
                required int statementId,
                required String beneficiaireNom,
                required String rib,
                required int montant,
              }) => BankTransferExportLinesCompanion.insert(
                id: id,
                exportId: exportId,
                eleveurId: eleveurId,
                statementId: statementId,
                beneficiaireNom: beneficiaireNom,
                rib: rib,
                montant: montant,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$BankTransferExportLinesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({exportId = false, eleveurId = false, statementId = false}) {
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
                        if (exportId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.exportId,
                                    referencedTable:
                                        $$BankTransferExportLinesTableReferences
                                            ._exportIdTable(db),
                                    referencedColumn:
                                        $$BankTransferExportLinesTableReferences
                                            ._exportIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (eleveurId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.eleveurId,
                                    referencedTable:
                                        $$BankTransferExportLinesTableReferences
                                            ._eleveurIdTable(db),
                                    referencedColumn:
                                        $$BankTransferExportLinesTableReferences
                                            ._eleveurIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (statementId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.statementId,
                                    referencedTable:
                                        $$BankTransferExportLinesTableReferences
                                            ._statementIdTable(db),
                                    referencedColumn:
                                        $$BankTransferExportLinesTableReferences
                                            ._statementIdTable(db)
                                            .id,
                                  )
                                  as T;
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

typedef $$BankTransferExportLinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BankTransferExportLinesTable,
      BankTransferExportLine,
      $$BankTransferExportLinesTableFilterComposer,
      $$BankTransferExportLinesTableOrderingComposer,
      $$BankTransferExportLinesTableAnnotationComposer,
      $$BankTransferExportLinesTableCreateCompanionBuilder,
      $$BankTransferExportLinesTableUpdateCompanionBuilder,
      (BankTransferExportLine, $$BankTransferExportLinesTableReferences),
      BankTransferExportLine,
      PrefetchHooks Function({bool exportId, bool eleveurId, bool statementId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db, _db.users);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$TaxBracketsTableTableManager get taxBrackets =>
      $$TaxBracketsTableTableManager(_db, _db.taxBrackets);
  $$EleveursTableTableManager get eleveurs =>
      $$EleveursTableTableManager(_db, _db.eleveurs);
  $$ClientsTableTableManager get clients =>
      $$ClientsTableTableManager(_db, _db.clients);
  $$FournisseursTableTableManager get fournisseurs =>
      $$FournisseursTableTableManager(_db, _db.fournisseurs);
  $$LaiteriesTableTableManager get laiteries =>
      $$LaiteriesTableTableManager(_db, _db.laiteries);
  $$ProduitsTableTableManager get produits =>
      $$ProduitsTableTableManager(_db, _db.produits);
  $$ProduitUnitesTableTableManager get produitUnites =>
      $$ProduitUnitesTableTableManager(_db, _db.produitUnites);
  $$DocumentsTableTableManager get documents =>
      $$DocumentsTableTableManager(_db, _db.documents);
  $$StockMovementsTableTableManager get stockMovements =>
      $$StockMovementsTableTableManager(_db, _db.stockMovements);
  $$DocumentLinesTableTableManager get documentLines =>
      $$DocumentLinesTableTableManager(_db, _db.documentLines);
  $$NumberingTableTableManager get numbering =>
      $$NumberingTableTableManager(_db, _db.numbering);
  $$MilkCollectionsTableTableManager get milkCollections =>
      $$MilkCollectionsTableTableManager(_db, _db.milkCollections);
  $$MilkDeliveriesTableTableManager get milkDeliveries =>
      $$MilkDeliveriesTableTableManager(_db, _db.milkDeliveries);
  $$MilkStatementsTableTableManager get milkStatements =>
      $$MilkStatementsTableTableManager(_db, _db.milkStatements);
  $$TiersMovementsTableTableManager get tiersMovements =>
      $$TiersMovementsTableTableManager(_db, _db.tiersMovements);
  $$CashMovementsTableTableManager get cashMovements =>
      $$CashMovementsTableTableManager(_db, _db.cashMovements);
  $$ExpenseCategoriesTableTableManager get expenseCategories =>
      $$ExpenseCategoriesTableTableManager(_db, _db.expenseCategories);
  $$ExpensesTableTableManager get expenses =>
      $$ExpensesTableTableManager(_db, _db.expenses);
  $$AuditLogTableTableManager get auditLog =>
      $$AuditLogTableTableManager(_db, _db.auditLog);
  $$BankTransferExportsTableTableManager get bankTransferExports =>
      $$BankTransferExportsTableTableManager(_db, _db.bankTransferExports);
  $$BankTransferExportLinesTableTableManager get bankTransferExportLines =>
      $$BankTransferExportLinesTableTableManager(
        _db,
        _db.bankTransferExportLines,
      );
}
