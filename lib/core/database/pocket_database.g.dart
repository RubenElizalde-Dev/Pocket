// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pocket_database.dart';

// ignore_for_file: type=lint
class $PersonalPasswordsTable extends PersonalPasswords
    with TableInfo<$PersonalPasswordsTable, PasswordEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PersonalPasswordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _passwordMeta = const VerificationMeta(
    'password',
  );
  @override
  late final GeneratedColumn<String> password = GeneratedColumn<String>(
    'password',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _websiteMeta = const VerificationMeta(
    'website',
  );
  @override
  late final GeneratedColumn<String> website = GeneratedColumn<String>(
    'website',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<Uint8List> icon = GeneratedColumn<Uint8List>(
    'icon',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<PasswordCategory?, String>
  category =
      GeneratedColumn<String>(
        'category',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<PasswordCategory?>(
        $PersonalPasswordsTable.$convertercategoryn,
      );
  static const VerificationMeta _favoriteMeta = const VerificationMeta(
    'favorite',
  );
  @override
  late final GeneratedColumn<bool> favorite = GeneratedColumn<bool>(
    'favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _copyCountMeta = const VerificationMeta(
    'copyCount',
  );
  @override
  late final GeneratedColumn<int> copyCount = GeneratedColumn<int>(
    'copy_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastUsedAtMeta = const VerificationMeta(
    'lastUsedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastUsedAt = GeneratedColumn<DateTime>(
    'last_used_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<PasswordVault, String> vault =
      GeneratedColumn<String>(
        'vault',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(PasswordVault.personal.name),
      ).withConverter<PasswordVault>($PersonalPasswordsTable.$convertervault);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    username,
    password,
    website,
    notes,
    createdAt,
    updatedAt,
    icon,
    category,
    favorite,
    copyCount,
    lastUsedAt,
    deletedAt,
    vault,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'personal_passwords';
  @override
  VerificationContext validateIntegrity(
    Insertable<PasswordEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('username')) {
      context.handle(
        _usernameMeta,
        username.isAcceptableOrUnknown(data['username']!, _usernameMeta),
      );
    }
    if (data.containsKey('password')) {
      context.handle(
        _passwordMeta,
        password.isAcceptableOrUnknown(data['password']!, _passwordMeta),
      );
    } else if (isInserting) {
      context.missing(_passwordMeta);
    }
    if (data.containsKey('website')) {
      context.handle(
        _websiteMeta,
        website.isAcceptableOrUnknown(data['website']!, _websiteMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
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
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('favorite')) {
      context.handle(
        _favoriteMeta,
        favorite.isAcceptableOrUnknown(data['favorite']!, _favoriteMeta),
      );
    }
    if (data.containsKey('copy_count')) {
      context.handle(
        _copyCountMeta,
        copyCount.isAcceptableOrUnknown(data['copy_count']!, _copyCountMeta),
      );
    }
    if (data.containsKey('last_used_at')) {
      context.handle(
        _lastUsedAtMeta,
        lastUsedAt.isAcceptableOrUnknown(
          data['last_used_at']!,
          _lastUsedAtMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PasswordEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PasswordEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username'],
      )!,
      password: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}password'],
      )!,
      website: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}website'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}icon'],
      ),
      category: $PersonalPasswordsTable.$convertercategoryn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        ),
      ),
      favorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}favorite'],
      )!,
      copyCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}copy_count'],
      )!,
      lastUsedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_used_at'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      vault: $PersonalPasswordsTable.$convertervault.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}vault'],
        )!,
      ),
    );
  }

  @override
  $PersonalPasswordsTable createAlias(String alias) {
    return $PersonalPasswordsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PasswordCategory, String, String>
  $convertercategory = const EnumNameConverter<PasswordCategory>(
    PasswordCategory.values,
  );
  static JsonTypeConverter2<PasswordCategory?, String?, String?>
  $convertercategoryn = JsonTypeConverter2.asNullable($convertercategory);
  static JsonTypeConverter2<PasswordVault, String, String> $convertervault =
      const EnumNameConverter<PasswordVault>(PasswordVault.values);
}

class PersonalPasswordsCompanion extends UpdateCompanion<PasswordEntry> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> username;
  final Value<String> password;
  final Value<String> website;
  final Value<String> notes;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<Uint8List?> icon;
  final Value<PasswordCategory?> category;
  final Value<bool> favorite;
  final Value<int> copyCount;
  final Value<DateTime?> lastUsedAt;
  final Value<DateTime?> deletedAt;
  final Value<PasswordVault> vault;
  final Value<int> rowid;
  const PersonalPasswordsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.username = const Value.absent(),
    this.password = const Value.absent(),
    this.website = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.icon = const Value.absent(),
    this.category = const Value.absent(),
    this.favorite = const Value.absent(),
    this.copyCount = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.vault = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PersonalPasswordsCompanion.insert({
    required String id,
    required String title,
    this.username = const Value.absent(),
    required String password,
    this.website = const Value.absent(),
    this.notes = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.icon = const Value.absent(),
    this.category = const Value.absent(),
    this.favorite = const Value.absent(),
    this.copyCount = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.vault = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       password = Value(password),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PasswordEntry> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? username,
    Expression<String>? password,
    Expression<String>? website,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<Uint8List>? icon,
    Expression<String>? category,
    Expression<bool>? favorite,
    Expression<int>? copyCount,
    Expression<DateTime>? lastUsedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? vault,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (username != null) 'username': username,
      if (password != null) 'password': password,
      if (website != null) 'website': website,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (icon != null) 'icon': icon,
      if (category != null) 'category': category,
      if (favorite != null) 'favorite': favorite,
      if (copyCount != null) 'copy_count': copyCount,
      if (lastUsedAt != null) 'last_used_at': lastUsedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (vault != null) 'vault': vault,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PersonalPasswordsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? username,
    Value<String>? password,
    Value<String>? website,
    Value<String>? notes,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<Uint8List?>? icon,
    Value<PasswordCategory?>? category,
    Value<bool>? favorite,
    Value<int>? copyCount,
    Value<DateTime?>? lastUsedAt,
    Value<DateTime?>? deletedAt,
    Value<PasswordVault>? vault,
    Value<int>? rowid,
  }) {
    return PersonalPasswordsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      username: username ?? this.username,
      password: password ?? this.password,
      website: website ?? this.website,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      icon: icon ?? this.icon,
      category: category ?? this.category,
      favorite: favorite ?? this.favorite,
      copyCount: copyCount ?? this.copyCount,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      vault: vault ?? this.vault,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (password.present) {
      map['password'] = Variable<String>(password.value);
    }
    if (website.present) {
      map['website'] = Variable<String>(website.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (icon.present) {
      map['icon'] = Variable<Uint8List>(icon.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(
        $PersonalPasswordsTable.$convertercategoryn.toSql(category.value),
      );
    }
    if (favorite.present) {
      map['favorite'] = Variable<bool>(favorite.value);
    }
    if (copyCount.present) {
      map['copy_count'] = Variable<int>(copyCount.value);
    }
    if (lastUsedAt.present) {
      map['last_used_at'] = Variable<DateTime>(lastUsedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (vault.present) {
      map['vault'] = Variable<String>(
        $PersonalPasswordsTable.$convertervault.toSql(vault.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PersonalPasswordsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('username: $username, ')
          ..write('password: $password, ')
          ..write('website: $website, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('icon: $icon, ')
          ..write('category: $category, ')
          ..write('favorite: $favorite, ')
          ..write('copyCount: $copyCount, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('vault: $vault, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PasswordHistoryTable extends PasswordHistory
    with TableInfo<$PasswordHistoryTable, PasswordChange> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PasswordHistoryTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  @override
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<PasswordField, String> field =
      GeneratedColumn<String>(
        'field',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<PasswordField>($PasswordHistoryTable.$converterfield);
  static const VerificationMeta _oldValueMeta = const VerificationMeta(
    'oldValue',
  );
  @override
  late final GeneratedColumn<String> oldValue = GeneratedColumn<String>(
    'old_value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _changedAtMeta = const VerificationMeta(
    'changedAt',
  );
  @override
  late final GeneratedColumn<DateTime> changedAt = GeneratedColumn<DateTime>(
    'changed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    entryId,
    field,
    oldValue,
    changedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'password_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<PasswordChange> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('old_value')) {
      context.handle(
        _oldValueMeta,
        oldValue.isAcceptableOrUnknown(data['old_value']!, _oldValueMeta),
      );
    } else if (isInserting) {
      context.missing(_oldValueMeta);
    }
    if (data.containsKey('changed_at')) {
      context.handle(
        _changedAtMeta,
        changedAt.isAcceptableOrUnknown(data['changed_at']!, _changedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_changedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PasswordChange map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PasswordChange(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_id'],
      )!,
      field: $PasswordHistoryTable.$converterfield.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}field'],
        )!,
      ),
      oldValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}old_value'],
      )!,
      changedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}changed_at'],
      )!,
    );
  }

  @override
  $PasswordHistoryTable createAlias(String alias) {
    return $PasswordHistoryTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PasswordField, String, String> $converterfield =
      const EnumNameConverter<PasswordField>(PasswordField.values);
}

class PasswordChange extends DataClass implements Insertable<PasswordChange> {
  final int id;
  final String entryId;
  final PasswordField field;
  final String oldValue;
  final DateTime changedAt;
  const PasswordChange({
    required this.id,
    required this.entryId,
    required this.field,
    required this.oldValue,
    required this.changedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['entry_id'] = Variable<String>(entryId);
    {
      map['field'] = Variable<String>(
        $PasswordHistoryTable.$converterfield.toSql(field),
      );
    }
    map['old_value'] = Variable<String>(oldValue);
    map['changed_at'] = Variable<DateTime>(changedAt);
    return map;
  }

  PasswordHistoryCompanion toCompanion(bool nullToAbsent) {
    return PasswordHistoryCompanion(
      id: Value(id),
      entryId: Value(entryId),
      field: Value(field),
      oldValue: Value(oldValue),
      changedAt: Value(changedAt),
    );
  }

  factory PasswordChange.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PasswordChange(
      id: serializer.fromJson<int>(json['id']),
      entryId: serializer.fromJson<String>(json['entryId']),
      field: $PasswordHistoryTable.$converterfield.fromJson(
        serializer.fromJson<String>(json['field']),
      ),
      oldValue: serializer.fromJson<String>(json['oldValue']),
      changedAt: serializer.fromJson<DateTime>(json['changedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'entryId': serializer.toJson<String>(entryId),
      'field': serializer.toJson<String>(
        $PasswordHistoryTable.$converterfield.toJson(field),
      ),
      'oldValue': serializer.toJson<String>(oldValue),
      'changedAt': serializer.toJson<DateTime>(changedAt),
    };
  }

  PasswordChange copyWith({
    int? id,
    String? entryId,
    PasswordField? field,
    String? oldValue,
    DateTime? changedAt,
  }) => PasswordChange(
    id: id ?? this.id,
    entryId: entryId ?? this.entryId,
    field: field ?? this.field,
    oldValue: oldValue ?? this.oldValue,
    changedAt: changedAt ?? this.changedAt,
  );
  PasswordChange copyWithCompanion(PasswordHistoryCompanion data) {
    return PasswordChange(
      id: data.id.present ? data.id.value : this.id,
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      field: data.field.present ? data.field.value : this.field,
      oldValue: data.oldValue.present ? data.oldValue.value : this.oldValue,
      changedAt: data.changedAt.present ? data.changedAt.value : this.changedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PasswordChange(')
          ..write('id: $id, ')
          ..write('entryId: $entryId, ')
          ..write('field: $field, ')
          ..write('oldValue: $oldValue, ')
          ..write('changedAt: $changedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, entryId, field, oldValue, changedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PasswordChange &&
          other.id == this.id &&
          other.entryId == this.entryId &&
          other.field == this.field &&
          other.oldValue == this.oldValue &&
          other.changedAt == this.changedAt);
}

class PasswordHistoryCompanion extends UpdateCompanion<PasswordChange> {
  final Value<int> id;
  final Value<String> entryId;
  final Value<PasswordField> field;
  final Value<String> oldValue;
  final Value<DateTime> changedAt;
  const PasswordHistoryCompanion({
    this.id = const Value.absent(),
    this.entryId = const Value.absent(),
    this.field = const Value.absent(),
    this.oldValue = const Value.absent(),
    this.changedAt = const Value.absent(),
  });
  PasswordHistoryCompanion.insert({
    this.id = const Value.absent(),
    required String entryId,
    required PasswordField field,
    required String oldValue,
    required DateTime changedAt,
  }) : entryId = Value(entryId),
       field = Value(field),
       oldValue = Value(oldValue),
       changedAt = Value(changedAt);
  static Insertable<PasswordChange> custom({
    Expression<int>? id,
    Expression<String>? entryId,
    Expression<String>? field,
    Expression<String>? oldValue,
    Expression<DateTime>? changedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entryId != null) 'entry_id': entryId,
      if (field != null) 'field': field,
      if (oldValue != null) 'old_value': oldValue,
      if (changedAt != null) 'changed_at': changedAt,
    });
  }

  PasswordHistoryCompanion copyWith({
    Value<int>? id,
    Value<String>? entryId,
    Value<PasswordField>? field,
    Value<String>? oldValue,
    Value<DateTime>? changedAt,
  }) {
    return PasswordHistoryCompanion(
      id: id ?? this.id,
      entryId: entryId ?? this.entryId,
      field: field ?? this.field,
      oldValue: oldValue ?? this.oldValue,
      changedAt: changedAt ?? this.changedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (field.present) {
      map['field'] = Variable<String>(
        $PasswordHistoryTable.$converterfield.toSql(field.value),
      );
    }
    if (oldValue.present) {
      map['old_value'] = Variable<String>(oldValue.value);
    }
    if (changedAt.present) {
      map['changed_at'] = Variable<DateTime>(changedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PasswordHistoryCompanion(')
          ..write('id: $id, ')
          ..write('entryId: $entryId, ')
          ..write('field: $field, ')
          ..write('oldValue: $oldValue, ')
          ..write('changedAt: $changedAt')
          ..write(')'))
        .toString();
  }
}

class $PaymentCardsTable extends PaymentCards
    with TableInfo<$PaymentCardsTable, PaymentCard> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PaymentCardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _bankMeta = const VerificationMeta('bank');
  @override
  late final GeneratedColumn<String> bank = GeneratedColumn<String>(
    'bank',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _lastDigitsMeta = const VerificationMeta(
    'lastDigits',
  );
  @override
  late final GeneratedColumn<String> lastDigits = GeneratedColumn<String>(
    'last_digits',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  late final GeneratedColumnWithTypeConverter<CardKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CardKind>($PaymentCardsTable.$converterkind);
  @override
  late final GeneratedColumnWithTypeConverter<CardColor, String> color =
      GeneratedColumn<String>(
        'color',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CardColor>($PaymentCardsTable.$convertercolor);
  static const VerificationMeta _cutoffDayMeta = const VerificationMeta(
    'cutoffDay',
  );
  @override
  late final GeneratedColumn<int> cutoffDay = GeneratedColumn<int>(
    'cutoff_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _paymentDayMeta = const VerificationMeta(
    'paymentDay',
  );
  @override
  late final GeneratedColumn<int> paymentDay = GeneratedColumn<int>(
    'payment_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _monthlyBudgetMeta = const VerificationMeta(
    'monthlyBudget',
  );
  @override
  late final GeneratedColumn<int> monthlyBudget = GeneratedColumn<int>(
    'monthly_budget',
    aliasedName,
    true,
    type: DriftSqlType.int,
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    bank,
    lastDigits,
    kind,
    color,
    cutoffDay,
    paymentDay,
    monthlyBudget,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payment_cards';
  @override
  VerificationContext validateIntegrity(
    Insertable<PaymentCard> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('bank')) {
      context.handle(
        _bankMeta,
        bank.isAcceptableOrUnknown(data['bank']!, _bankMeta),
      );
    }
    if (data.containsKey('last_digits')) {
      context.handle(
        _lastDigitsMeta,
        lastDigits.isAcceptableOrUnknown(data['last_digits']!, _lastDigitsMeta),
      );
    }
    if (data.containsKey('cutoff_day')) {
      context.handle(
        _cutoffDayMeta,
        cutoffDay.isAcceptableOrUnknown(data['cutoff_day']!, _cutoffDayMeta),
      );
    }
    if (data.containsKey('payment_day')) {
      context.handle(
        _paymentDayMeta,
        paymentDay.isAcceptableOrUnknown(data['payment_day']!, _paymentDayMeta),
      );
    }
    if (data.containsKey('monthly_budget')) {
      context.handle(
        _monthlyBudgetMeta,
        monthlyBudget.isAcceptableOrUnknown(
          data['monthly_budget']!,
          _monthlyBudgetMeta,
        ),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PaymentCard map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PaymentCard(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      bank: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank'],
      )!,
      lastDigits: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_digits'],
      )!,
      kind: $PaymentCardsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      color: $PaymentCardsTable.$convertercolor.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}color'],
        )!,
      ),
      cutoffDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cutoff_day'],
      ),
      paymentDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}payment_day'],
      ),
      monthlyBudget: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_budget'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PaymentCardsTable createAlias(String alias) {
    return $PaymentCardsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CardKind, String, String> $converterkind =
      const EnumNameConverter<CardKind>(CardKind.values);
  static JsonTypeConverter2<CardColor, String, String> $convertercolor =
      const EnumNameConverter<CardColor>(CardColor.values);
}

class PaymentCard extends DataClass implements Insertable<PaymentCard> {
  final String id;
  final String name;
  final String bank;
  final String lastDigits;
  final CardKind kind;
  final CardColor color;
  final int? cutoffDay;
  final int? paymentDay;
  final int? monthlyBudget;
  final DateTime createdAt;
  final DateTime updatedAt;
  const PaymentCard({
    required this.id,
    required this.name,
    required this.bank,
    required this.lastDigits,
    required this.kind,
    required this.color,
    this.cutoffDay,
    this.paymentDay,
    this.monthlyBudget,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['bank'] = Variable<String>(bank);
    map['last_digits'] = Variable<String>(lastDigits);
    {
      map['kind'] = Variable<String>(
        $PaymentCardsTable.$converterkind.toSql(kind),
      );
    }
    {
      map['color'] = Variable<String>(
        $PaymentCardsTable.$convertercolor.toSql(color),
      );
    }
    if (!nullToAbsent || cutoffDay != null) {
      map['cutoff_day'] = Variable<int>(cutoffDay);
    }
    if (!nullToAbsent || paymentDay != null) {
      map['payment_day'] = Variable<int>(paymentDay);
    }
    if (!nullToAbsent || monthlyBudget != null) {
      map['monthly_budget'] = Variable<int>(monthlyBudget);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PaymentCardsCompanion toCompanion(bool nullToAbsent) {
    return PaymentCardsCompanion(
      id: Value(id),
      name: Value(name),
      bank: Value(bank),
      lastDigits: Value(lastDigits),
      kind: Value(kind),
      color: Value(color),
      cutoffDay: cutoffDay == null && nullToAbsent
          ? const Value.absent()
          : Value(cutoffDay),
      paymentDay: paymentDay == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentDay),
      monthlyBudget: monthlyBudget == null && nullToAbsent
          ? const Value.absent()
          : Value(monthlyBudget),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PaymentCard.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PaymentCard(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      bank: serializer.fromJson<String>(json['bank']),
      lastDigits: serializer.fromJson<String>(json['lastDigits']),
      kind: $PaymentCardsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      color: $PaymentCardsTable.$convertercolor.fromJson(
        serializer.fromJson<String>(json['color']),
      ),
      cutoffDay: serializer.fromJson<int?>(json['cutoffDay']),
      paymentDay: serializer.fromJson<int?>(json['paymentDay']),
      monthlyBudget: serializer.fromJson<int?>(json['monthlyBudget']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'bank': serializer.toJson<String>(bank),
      'lastDigits': serializer.toJson<String>(lastDigits),
      'kind': serializer.toJson<String>(
        $PaymentCardsTable.$converterkind.toJson(kind),
      ),
      'color': serializer.toJson<String>(
        $PaymentCardsTable.$convertercolor.toJson(color),
      ),
      'cutoffDay': serializer.toJson<int?>(cutoffDay),
      'paymentDay': serializer.toJson<int?>(paymentDay),
      'monthlyBudget': serializer.toJson<int?>(monthlyBudget),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PaymentCard copyWith({
    String? id,
    String? name,
    String? bank,
    String? lastDigits,
    CardKind? kind,
    CardColor? color,
    Value<int?> cutoffDay = const Value.absent(),
    Value<int?> paymentDay = const Value.absent(),
    Value<int?> monthlyBudget = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => PaymentCard(
    id: id ?? this.id,
    name: name ?? this.name,
    bank: bank ?? this.bank,
    lastDigits: lastDigits ?? this.lastDigits,
    kind: kind ?? this.kind,
    color: color ?? this.color,
    cutoffDay: cutoffDay.present ? cutoffDay.value : this.cutoffDay,
    paymentDay: paymentDay.present ? paymentDay.value : this.paymentDay,
    monthlyBudget: monthlyBudget.present
        ? monthlyBudget.value
        : this.monthlyBudget,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PaymentCard copyWithCompanion(PaymentCardsCompanion data) {
    return PaymentCard(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      bank: data.bank.present ? data.bank.value : this.bank,
      lastDigits: data.lastDigits.present
          ? data.lastDigits.value
          : this.lastDigits,
      kind: data.kind.present ? data.kind.value : this.kind,
      color: data.color.present ? data.color.value : this.color,
      cutoffDay: data.cutoffDay.present ? data.cutoffDay.value : this.cutoffDay,
      paymentDay: data.paymentDay.present
          ? data.paymentDay.value
          : this.paymentDay,
      monthlyBudget: data.monthlyBudget.present
          ? data.monthlyBudget.value
          : this.monthlyBudget,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PaymentCard(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('bank: $bank, ')
          ..write('lastDigits: $lastDigits, ')
          ..write('kind: $kind, ')
          ..write('color: $color, ')
          ..write('cutoffDay: $cutoffDay, ')
          ..write('paymentDay: $paymentDay, ')
          ..write('monthlyBudget: $monthlyBudget, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    bank,
    lastDigits,
    kind,
    color,
    cutoffDay,
    paymentDay,
    monthlyBudget,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PaymentCard &&
          other.id == this.id &&
          other.name == this.name &&
          other.bank == this.bank &&
          other.lastDigits == this.lastDigits &&
          other.kind == this.kind &&
          other.color == this.color &&
          other.cutoffDay == this.cutoffDay &&
          other.paymentDay == this.paymentDay &&
          other.monthlyBudget == this.monthlyBudget &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PaymentCardsCompanion extends UpdateCompanion<PaymentCard> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> bank;
  final Value<String> lastDigits;
  final Value<CardKind> kind;
  final Value<CardColor> color;
  final Value<int?> cutoffDay;
  final Value<int?> paymentDay;
  final Value<int?> monthlyBudget;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const PaymentCardsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.bank = const Value.absent(),
    this.lastDigits = const Value.absent(),
    this.kind = const Value.absent(),
    this.color = const Value.absent(),
    this.cutoffDay = const Value.absent(),
    this.paymentDay = const Value.absent(),
    this.monthlyBudget = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PaymentCardsCompanion.insert({
    required String id,
    required String name,
    this.bank = const Value.absent(),
    this.lastDigits = const Value.absent(),
    required CardKind kind,
    required CardColor color,
    this.cutoffDay = const Value.absent(),
    this.paymentDay = const Value.absent(),
    this.monthlyBudget = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       kind = Value(kind),
       color = Value(color),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PaymentCard> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? bank,
    Expression<String>? lastDigits,
    Expression<String>? kind,
    Expression<String>? color,
    Expression<int>? cutoffDay,
    Expression<int>? paymentDay,
    Expression<int>? monthlyBudget,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (bank != null) 'bank': bank,
      if (lastDigits != null) 'last_digits': lastDigits,
      if (kind != null) 'kind': kind,
      if (color != null) 'color': color,
      if (cutoffDay != null) 'cutoff_day': cutoffDay,
      if (paymentDay != null) 'payment_day': paymentDay,
      if (monthlyBudget != null) 'monthly_budget': monthlyBudget,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PaymentCardsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? bank,
    Value<String>? lastDigits,
    Value<CardKind>? kind,
    Value<CardColor>? color,
    Value<int?>? cutoffDay,
    Value<int?>? paymentDay,
    Value<int?>? monthlyBudget,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return PaymentCardsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      bank: bank ?? this.bank,
      lastDigits: lastDigits ?? this.lastDigits,
      kind: kind ?? this.kind,
      color: color ?? this.color,
      cutoffDay: cutoffDay ?? this.cutoffDay,
      paymentDay: paymentDay ?? this.paymentDay,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (bank.present) {
      map['bank'] = Variable<String>(bank.value);
    }
    if (lastDigits.present) {
      map['last_digits'] = Variable<String>(lastDigits.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $PaymentCardsTable.$converterkind.toSql(kind.value),
      );
    }
    if (color.present) {
      map['color'] = Variable<String>(
        $PaymentCardsTable.$convertercolor.toSql(color.value),
      );
    }
    if (cutoffDay.present) {
      map['cutoff_day'] = Variable<int>(cutoffDay.value);
    }
    if (paymentDay.present) {
      map['payment_day'] = Variable<int>(paymentDay.value);
    }
    if (monthlyBudget.present) {
      map['monthly_budget'] = Variable<int>(monthlyBudget.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaymentCardsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('bank: $bank, ')
          ..write('lastDigits: $lastDigits, ')
          ..write('kind: $kind, ')
          ..write('color: $color, ')
          ..write('cutoffDay: $cutoffDay, ')
          ..write('paymentDay: $paymentDay, ')
          ..write('monthlyBudget: $monthlyBudget, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CardExpensesTable extends CardExpenses
    with TableInfo<$CardExpensesTable, CardExpense> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardExpensesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<String> cardId = GeneratedColumn<String>(
    'card_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ExpenseCategory, String>
  category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<ExpenseCategory>($CardExpensesTable.$convertercategory);
  static const VerificationMeta _spentAtMeta = const VerificationMeta(
    'spentAt',
  );
  @override
  late final GeneratedColumn<DateTime> spentAt = GeneratedColumn<DateTime>(
    'spent_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _installmentsMeta = const VerificationMeta(
    'installments',
  );
  @override
  late final GeneratedColumn<int> installments = GeneratedColumn<int>(
    'installments',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    cardId,
    amount,
    description,
    category,
    spentAt,
    installments,
    notes,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'card_expenses';
  @override
  VerificationContext validateIntegrity(
    Insertable<CardExpense> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('spent_at')) {
      context.handle(
        _spentAtMeta,
        spentAt.isAcceptableOrUnknown(data['spent_at']!, _spentAtMeta),
      );
    } else if (isInserting) {
      context.missing(_spentAtMeta);
    }
    if (data.containsKey('installments')) {
      context.handle(
        _installmentsMeta,
        installments.isAcceptableOrUnknown(
          data['installments']!,
          _installmentsMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CardExpense map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardExpense(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}card_id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      category: $CardExpensesTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        )!,
      ),
      spentAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}spent_at'],
      )!,
      installments: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}installments'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CardExpensesTable createAlias(String alias) {
    return $CardExpensesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ExpenseCategory, String, String>
  $convertercategory = const EnumNameConverter<ExpenseCategory>(
    ExpenseCategory.values,
  );
}

class CardExpense extends DataClass implements Insertable<CardExpense> {
  final String id;
  final String cardId;
  final int amount;
  final String description;
  final ExpenseCategory category;
  final DateTime spentAt;
  final int installments;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  const CardExpense({
    required this.id,
    required this.cardId,
    required this.amount,
    required this.description,
    required this.category,
    required this.spentAt,
    required this.installments,
    required this.notes,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['card_id'] = Variable<String>(cardId);
    map['amount'] = Variable<int>(amount);
    map['description'] = Variable<String>(description);
    {
      map['category'] = Variable<String>(
        $CardExpensesTable.$convertercategory.toSql(category),
      );
    }
    map['spent_at'] = Variable<DateTime>(spentAt);
    map['installments'] = Variable<int>(installments);
    map['notes'] = Variable<String>(notes);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CardExpensesCompanion toCompanion(bool nullToAbsent) {
    return CardExpensesCompanion(
      id: Value(id),
      cardId: Value(cardId),
      amount: Value(amount),
      description: Value(description),
      category: Value(category),
      spentAt: Value(spentAt),
      installments: Value(installments),
      notes: Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory CardExpense.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardExpense(
      id: serializer.fromJson<String>(json['id']),
      cardId: serializer.fromJson<String>(json['cardId']),
      amount: serializer.fromJson<int>(json['amount']),
      description: serializer.fromJson<String>(json['description']),
      category: $CardExpensesTable.$convertercategory.fromJson(
        serializer.fromJson<String>(json['category']),
      ),
      spentAt: serializer.fromJson<DateTime>(json['spentAt']),
      installments: serializer.fromJson<int>(json['installments']),
      notes: serializer.fromJson<String>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'cardId': serializer.toJson<String>(cardId),
      'amount': serializer.toJson<int>(amount),
      'description': serializer.toJson<String>(description),
      'category': serializer.toJson<String>(
        $CardExpensesTable.$convertercategory.toJson(category),
      ),
      'spentAt': serializer.toJson<DateTime>(spentAt),
      'installments': serializer.toJson<int>(installments),
      'notes': serializer.toJson<String>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CardExpense copyWith({
    String? id,
    String? cardId,
    int? amount,
    String? description,
    ExpenseCategory? category,
    DateTime? spentAt,
    int? installments,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => CardExpense(
    id: id ?? this.id,
    cardId: cardId ?? this.cardId,
    amount: amount ?? this.amount,
    description: description ?? this.description,
    category: category ?? this.category,
    spentAt: spentAt ?? this.spentAt,
    installments: installments ?? this.installments,
    notes: notes ?? this.notes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CardExpense copyWithCompanion(CardExpensesCompanion data) {
    return CardExpense(
      id: data.id.present ? data.id.value : this.id,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      amount: data.amount.present ? data.amount.value : this.amount,
      description: data.description.present
          ? data.description.value
          : this.description,
      category: data.category.present ? data.category.value : this.category,
      spentAt: data.spentAt.present ? data.spentAt.value : this.spentAt,
      installments: data.installments.present
          ? data.installments.value
          : this.installments,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardExpense(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('amount: $amount, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('spentAt: $spentAt, ')
          ..write('installments: $installments, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    cardId,
    amount,
    description,
    category,
    spentAt,
    installments,
    notes,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardExpense &&
          other.id == this.id &&
          other.cardId == this.cardId &&
          other.amount == this.amount &&
          other.description == this.description &&
          other.category == this.category &&
          other.spentAt == this.spentAt &&
          other.installments == this.installments &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CardExpensesCompanion extends UpdateCompanion<CardExpense> {
  final Value<String> id;
  final Value<String> cardId;
  final Value<int> amount;
  final Value<String> description;
  final Value<ExpenseCategory> category;
  final Value<DateTime> spentAt;
  final Value<int> installments;
  final Value<String> notes;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CardExpensesCompanion({
    this.id = const Value.absent(),
    this.cardId = const Value.absent(),
    this.amount = const Value.absent(),
    this.description = const Value.absent(),
    this.category = const Value.absent(),
    this.spentAt = const Value.absent(),
    this.installments = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CardExpensesCompanion.insert({
    required String id,
    required String cardId,
    required int amount,
    required String description,
    required ExpenseCategory category,
    required DateTime spentAt,
    this.installments = const Value.absent(),
    this.notes = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       cardId = Value(cardId),
       amount = Value(amount),
       description = Value(description),
       category = Value(category),
       spentAt = Value(spentAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<CardExpense> custom({
    Expression<String>? id,
    Expression<String>? cardId,
    Expression<int>? amount,
    Expression<String>? description,
    Expression<String>? category,
    Expression<DateTime>? spentAt,
    Expression<int>? installments,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cardId != null) 'card_id': cardId,
      if (amount != null) 'amount': amount,
      if (description != null) 'description': description,
      if (category != null) 'category': category,
      if (spentAt != null) 'spent_at': spentAt,
      if (installments != null) 'installments': installments,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CardExpensesCompanion copyWith({
    Value<String>? id,
    Value<String>? cardId,
    Value<int>? amount,
    Value<String>? description,
    Value<ExpenseCategory>? category,
    Value<DateTime>? spentAt,
    Value<int>? installments,
    Value<String>? notes,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CardExpensesCompanion(
      id: id ?? this.id,
      cardId: cardId ?? this.cardId,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      category: category ?? this.category,
      spentAt: spentAt ?? this.spentAt,
      installments: installments ?? this.installments,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (cardId.present) {
      map['card_id'] = Variable<String>(cardId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(
        $CardExpensesTable.$convertercategory.toSql(category.value),
      );
    }
    if (spentAt.present) {
      map['spent_at'] = Variable<DateTime>(spentAt.value);
    }
    if (installments.present) {
      map['installments'] = Variable<int>(installments.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardExpensesCompanion(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('amount: $amount, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('spentAt: $spentAt, ')
          ..write('installments: $installments, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$PocketDatabase extends GeneratedDatabase {
  _$PocketDatabase(QueryExecutor e) : super(e);
  $PocketDatabaseManager get managers => $PocketDatabaseManager(this);
  late final $PersonalPasswordsTable personalPasswords =
      $PersonalPasswordsTable(this);
  late final $PasswordHistoryTable passwordHistory = $PasswordHistoryTable(
    this,
  );
  late final $PaymentCardsTable paymentCards = $PaymentCardsTable(this);
  late final $CardExpensesTable cardExpenses = $CardExpensesTable(this);
  late final Index personalPasswordsTitle = Index(
    'personal_passwords_title',
    'CREATE INDEX personal_passwords_title ON personal_passwords (title)',
  );
  late final Index passwordHistoryEntry = Index(
    'password_history_entry',
    'CREATE INDEX password_history_entry ON password_history (entry_id, changed_at)',
  );
  late final Index cardExpensesCard = Index(
    'card_expenses_card',
    'CREATE INDEX card_expenses_card ON card_expenses (card_id, spent_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    personalPasswords,
    passwordHistory,
    paymentCards,
    cardExpenses,
    personalPasswordsTitle,
    passwordHistoryEntry,
    cardExpensesCard,
  ];
}

typedef $$PersonalPasswordsTableCreateCompanionBuilder =
    PersonalPasswordsCompanion Function({
      required String id,
      required String title,
      Value<String> username,
      required String password,
      Value<String> website,
      Value<String> notes,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<Uint8List?> icon,
      Value<PasswordCategory?> category,
      Value<bool> favorite,
      Value<int> copyCount,
      Value<DateTime?> lastUsedAt,
      Value<DateTime?> deletedAt,
      Value<PasswordVault> vault,
      Value<int> rowid,
    });
typedef $$PersonalPasswordsTableUpdateCompanionBuilder =
    PersonalPasswordsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> username,
      Value<String> password,
      Value<String> website,
      Value<String> notes,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<Uint8List?> icon,
      Value<PasswordCategory?> category,
      Value<bool> favorite,
      Value<int> copyCount,
      Value<DateTime?> lastUsedAt,
      Value<DateTime?> deletedAt,
      Value<PasswordVault> vault,
      Value<int> rowid,
    });

class $$PersonalPasswordsTableFilterComposer
    extends Composer<_$PocketDatabase, $PersonalPasswordsTable> {
  $$PersonalPasswordsTableFilterComposer({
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

  ColumnFilters<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get password => $composableBuilder(
    column: $table.password,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get website => $composableBuilder(
    column: $table.website,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PasswordCategory?, PasswordCategory, String>
  get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get favorite => $composableBuilder(
    column: $table.favorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get copyCount => $composableBuilder(
    column: $table.copyCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PasswordVault, PasswordVault, String>
  get vault => $composableBuilder(
    column: $table.vault,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$PersonalPasswordsTableOrderingComposer
    extends Composer<_$PocketDatabase, $PersonalPasswordsTable> {
  $$PersonalPasswordsTableOrderingComposer({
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

  ColumnOrderings<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get password => $composableBuilder(
    column: $table.password,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get website => $composableBuilder(
    column: $table.website,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get favorite => $composableBuilder(
    column: $table.favorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get copyCount => $composableBuilder(
    column: $table.copyCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vault => $composableBuilder(
    column: $table.vault,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PersonalPasswordsTableAnnotationComposer
    extends Composer<_$PocketDatabase, $PersonalPasswordsTable> {
  $$PersonalPasswordsTableAnnotationComposer({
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

  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get password =>
      $composableBuilder(column: $table.password, builder: (column) => column);

  GeneratedColumn<String> get website =>
      $composableBuilder(column: $table.website, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<Uint8List> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PasswordCategory?, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<bool> get favorite =>
      $composableBuilder(column: $table.favorite, builder: (column) => column);

  GeneratedColumn<int> get copyCount =>
      $composableBuilder(column: $table.copyCount, builder: (column) => column);

  GeneratedColumn<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PasswordVault, String> get vault =>
      $composableBuilder(column: $table.vault, builder: (column) => column);
}

class $$PersonalPasswordsTableTableManager
    extends
        RootTableManager<
          _$PocketDatabase,
          $PersonalPasswordsTable,
          PasswordEntry,
          $$PersonalPasswordsTableFilterComposer,
          $$PersonalPasswordsTableOrderingComposer,
          $$PersonalPasswordsTableAnnotationComposer,
          $$PersonalPasswordsTableCreateCompanionBuilder,
          $$PersonalPasswordsTableUpdateCompanionBuilder,
          (
            PasswordEntry,
            BaseReferences<
              _$PocketDatabase,
              $PersonalPasswordsTable,
              PasswordEntry
            >,
          ),
          PasswordEntry,
          PrefetchHooks Function()
        > {
  $$PersonalPasswordsTableTableManager(
    _$PocketDatabase db,
    $PersonalPasswordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PersonalPasswordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PersonalPasswordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PersonalPasswordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> username = const Value.absent(),
                Value<String> password = const Value.absent(),
                Value<String> website = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<Uint8List?> icon = const Value.absent(),
                Value<PasswordCategory?> category = const Value.absent(),
                Value<bool> favorite = const Value.absent(),
                Value<int> copyCount = const Value.absent(),
                Value<DateTime?> lastUsedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<PasswordVault> vault = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PersonalPasswordsCompanion(
                id: id,
                title: title,
                username: username,
                password: password,
                website: website,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                icon: icon,
                category: category,
                favorite: favorite,
                copyCount: copyCount,
                lastUsedAt: lastUsedAt,
                deletedAt: deletedAt,
                vault: vault,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<String> username = const Value.absent(),
                required String password,
                Value<String> website = const Value.absent(),
                Value<String> notes = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<Uint8List?> icon = const Value.absent(),
                Value<PasswordCategory?> category = const Value.absent(),
                Value<bool> favorite = const Value.absent(),
                Value<int> copyCount = const Value.absent(),
                Value<DateTime?> lastUsedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<PasswordVault> vault = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PersonalPasswordsCompanion.insert(
                id: id,
                title: title,
                username: username,
                password: password,
                website: website,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                icon: icon,
                category: category,
                favorite: favorite,
                copyCount: copyCount,
                lastUsedAt: lastUsedAt,
                deletedAt: deletedAt,
                vault: vault,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PersonalPasswordsTable, PasswordEntry>(table),
                  BaseReferences<
                    _$PocketDatabase,
                    $PersonalPasswordsTable,
                    PasswordEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PersonalPasswordsTableProcessedTableManager =
    ProcessedTableManager<
      _$PocketDatabase,
      $PersonalPasswordsTable,
      PasswordEntry,
      $$PersonalPasswordsTableFilterComposer,
      $$PersonalPasswordsTableOrderingComposer,
      $$PersonalPasswordsTableAnnotationComposer,
      $$PersonalPasswordsTableCreateCompanionBuilder,
      $$PersonalPasswordsTableUpdateCompanionBuilder,
      (
        PasswordEntry,
        BaseReferences<
          _$PocketDatabase,
          $PersonalPasswordsTable,
          PasswordEntry
        >,
      ),
      PasswordEntry,
      PrefetchHooks Function()
    >;
typedef $$PasswordHistoryTableCreateCompanionBuilder =
    PasswordHistoryCompanion Function({
      Value<int> id,
      required String entryId,
      required PasswordField field,
      required String oldValue,
      required DateTime changedAt,
    });
typedef $$PasswordHistoryTableUpdateCompanionBuilder =
    PasswordHistoryCompanion Function({
      Value<int> id,
      Value<String> entryId,
      Value<PasswordField> field,
      Value<String> oldValue,
      Value<DateTime> changedAt,
    });

class $$PasswordHistoryTableFilterComposer
    extends Composer<_$PocketDatabase, $PasswordHistoryTable> {
  $$PasswordHistoryTableFilterComposer({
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

  ColumnFilters<String> get entryId => $composableBuilder(
    column: $table.entryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PasswordField, PasswordField, String>
  get field => $composableBuilder(
    column: $table.field,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get oldValue => $composableBuilder(
    column: $table.oldValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get changedAt => $composableBuilder(
    column: $table.changedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PasswordHistoryTableOrderingComposer
    extends Composer<_$PocketDatabase, $PasswordHistoryTable> {
  $$PasswordHistoryTableOrderingComposer({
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

  ColumnOrderings<String> get entryId => $composableBuilder(
    column: $table.entryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get field => $composableBuilder(
    column: $table.field,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get oldValue => $composableBuilder(
    column: $table.oldValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get changedAt => $composableBuilder(
    column: $table.changedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PasswordHistoryTableAnnotationComposer
    extends Composer<_$PocketDatabase, $PasswordHistoryTable> {
  $$PasswordHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entryId =>
      $composableBuilder(column: $table.entryId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PasswordField, String> get field =>
      $composableBuilder(column: $table.field, builder: (column) => column);

  GeneratedColumn<String> get oldValue =>
      $composableBuilder(column: $table.oldValue, builder: (column) => column);

  GeneratedColumn<DateTime> get changedAt =>
      $composableBuilder(column: $table.changedAt, builder: (column) => column);
}

class $$PasswordHistoryTableTableManager
    extends
        RootTableManager<
          _$PocketDatabase,
          $PasswordHistoryTable,
          PasswordChange,
          $$PasswordHistoryTableFilterComposer,
          $$PasswordHistoryTableOrderingComposer,
          $$PasswordHistoryTableAnnotationComposer,
          $$PasswordHistoryTableCreateCompanionBuilder,
          $$PasswordHistoryTableUpdateCompanionBuilder,
          (
            PasswordChange,
            BaseReferences<
              _$PocketDatabase,
              $PasswordHistoryTable,
              PasswordChange
            >,
          ),
          PasswordChange,
          PrefetchHooks Function()
        > {
  $$PasswordHistoryTableTableManager(
    _$PocketDatabase db,
    $PasswordHistoryTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PasswordHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PasswordHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PasswordHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> entryId = const Value.absent(),
                Value<PasswordField> field = const Value.absent(),
                Value<String> oldValue = const Value.absent(),
                Value<DateTime> changedAt = const Value.absent(),
              }) => PasswordHistoryCompanion(
                id: id,
                entryId: entryId,
                field: field,
                oldValue: oldValue,
                changedAt: changedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String entryId,
                required PasswordField field,
                required String oldValue,
                required DateTime changedAt,
              }) => PasswordHistoryCompanion.insert(
                id: id,
                entryId: entryId,
                field: field,
                oldValue: oldValue,
                changedAt: changedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PasswordHistoryTable, PasswordChange>(table),
                  BaseReferences<
                    _$PocketDatabase,
                    $PasswordHistoryTable,
                    PasswordChange
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PasswordHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$PocketDatabase,
      $PasswordHistoryTable,
      PasswordChange,
      $$PasswordHistoryTableFilterComposer,
      $$PasswordHistoryTableOrderingComposer,
      $$PasswordHistoryTableAnnotationComposer,
      $$PasswordHistoryTableCreateCompanionBuilder,
      $$PasswordHistoryTableUpdateCompanionBuilder,
      (
        PasswordChange,
        BaseReferences<_$PocketDatabase, $PasswordHistoryTable, PasswordChange>,
      ),
      PasswordChange,
      PrefetchHooks Function()
    >;
typedef $$PaymentCardsTableCreateCompanionBuilder =
    PaymentCardsCompanion Function({
      required String id,
      required String name,
      Value<String> bank,
      Value<String> lastDigits,
      required CardKind kind,
      required CardColor color,
      Value<int?> cutoffDay,
      Value<int?> paymentDay,
      Value<int?> monthlyBudget,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$PaymentCardsTableUpdateCompanionBuilder =
    PaymentCardsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> bank,
      Value<String> lastDigits,
      Value<CardKind> kind,
      Value<CardColor> color,
      Value<int?> cutoffDay,
      Value<int?> paymentDay,
      Value<int?> monthlyBudget,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$PaymentCardsTableFilterComposer
    extends Composer<_$PocketDatabase, $PaymentCardsTable> {
  $$PaymentCardsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bank => $composableBuilder(
    column: $table.bank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastDigits => $composableBuilder(
    column: $table.lastDigits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CardKind, CardKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<CardColor, CardColor, String> get color =>
      $composableBuilder(
        column: $table.color,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get cutoffDay => $composableBuilder(
    column: $table.cutoffDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get paymentDay => $composableBuilder(
    column: $table.paymentDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monthlyBudget => $composableBuilder(
    column: $table.monthlyBudget,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PaymentCardsTableOrderingComposer
    extends Composer<_$PocketDatabase, $PaymentCardsTable> {
  $$PaymentCardsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bank => $composableBuilder(
    column: $table.bank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastDigits => $composableBuilder(
    column: $table.lastDigits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cutoffDay => $composableBuilder(
    column: $table.cutoffDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get paymentDay => $composableBuilder(
    column: $table.paymentDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monthlyBudget => $composableBuilder(
    column: $table.monthlyBudget,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PaymentCardsTableAnnotationComposer
    extends Composer<_$PocketDatabase, $PaymentCardsTable> {
  $$PaymentCardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get bank =>
      $composableBuilder(column: $table.bank, builder: (column) => column);

  GeneratedColumn<String> get lastDigits => $composableBuilder(
    column: $table.lastDigits,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<CardKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CardColor, String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<int> get cutoffDay =>
      $composableBuilder(column: $table.cutoffDay, builder: (column) => column);

  GeneratedColumn<int> get paymentDay => $composableBuilder(
    column: $table.paymentDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get monthlyBudget => $composableBuilder(
    column: $table.monthlyBudget,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PaymentCardsTableTableManager
    extends
        RootTableManager<
          _$PocketDatabase,
          $PaymentCardsTable,
          PaymentCard,
          $$PaymentCardsTableFilterComposer,
          $$PaymentCardsTableOrderingComposer,
          $$PaymentCardsTableAnnotationComposer,
          $$PaymentCardsTableCreateCompanionBuilder,
          $$PaymentCardsTableUpdateCompanionBuilder,
          (
            PaymentCard,
            BaseReferences<_$PocketDatabase, $PaymentCardsTable, PaymentCard>,
          ),
          PaymentCard,
          PrefetchHooks Function()
        > {
  $$PaymentCardsTableTableManager(_$PocketDatabase db, $PaymentCardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PaymentCardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PaymentCardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PaymentCardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> bank = const Value.absent(),
                Value<String> lastDigits = const Value.absent(),
                Value<CardKind> kind = const Value.absent(),
                Value<CardColor> color = const Value.absent(),
                Value<int?> cutoffDay = const Value.absent(),
                Value<int?> paymentDay = const Value.absent(),
                Value<int?> monthlyBudget = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PaymentCardsCompanion(
                id: id,
                name: name,
                bank: bank,
                lastDigits: lastDigits,
                kind: kind,
                color: color,
                cutoffDay: cutoffDay,
                paymentDay: paymentDay,
                monthlyBudget: monthlyBudget,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String> bank = const Value.absent(),
                Value<String> lastDigits = const Value.absent(),
                required CardKind kind,
                required CardColor color,
                Value<int?> cutoffDay = const Value.absent(),
                Value<int?> paymentDay = const Value.absent(),
                Value<int?> monthlyBudget = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => PaymentCardsCompanion.insert(
                id: id,
                name: name,
                bank: bank,
                lastDigits: lastDigits,
                kind: kind,
                color: color,
                cutoffDay: cutoffDay,
                paymentDay: paymentDay,
                monthlyBudget: monthlyBudget,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PaymentCardsTable, PaymentCard>(table),
                  BaseReferences<
                    _$PocketDatabase,
                    $PaymentCardsTable,
                    PaymentCard
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PaymentCardsTableProcessedTableManager =
    ProcessedTableManager<
      _$PocketDatabase,
      $PaymentCardsTable,
      PaymentCard,
      $$PaymentCardsTableFilterComposer,
      $$PaymentCardsTableOrderingComposer,
      $$PaymentCardsTableAnnotationComposer,
      $$PaymentCardsTableCreateCompanionBuilder,
      $$PaymentCardsTableUpdateCompanionBuilder,
      (
        PaymentCard,
        BaseReferences<_$PocketDatabase, $PaymentCardsTable, PaymentCard>,
      ),
      PaymentCard,
      PrefetchHooks Function()
    >;
typedef $$CardExpensesTableCreateCompanionBuilder =
    CardExpensesCompanion Function({
      required String id,
      required String cardId,
      required int amount,
      required String description,
      required ExpenseCategory category,
      required DateTime spentAt,
      Value<int> installments,
      Value<String> notes,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$CardExpensesTableUpdateCompanionBuilder =
    CardExpensesCompanion Function({
      Value<String> id,
      Value<String> cardId,
      Value<int> amount,
      Value<String> description,
      Value<ExpenseCategory> category,
      Value<DateTime> spentAt,
      Value<int> installments,
      Value<String> notes,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$CardExpensesTableFilterComposer
    extends Composer<_$PocketDatabase, $CardExpensesTable> {
  $$CardExpensesTableFilterComposer({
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

  ColumnFilters<String> get cardId => $composableBuilder(
    column: $table.cardId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ExpenseCategory, ExpenseCategory, String>
  get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get spentAt => $composableBuilder(
    column: $table.spentAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get installments => $composableBuilder(
    column: $table.installments,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CardExpensesTableOrderingComposer
    extends Composer<_$PocketDatabase, $CardExpensesTable> {
  $$CardExpensesTableOrderingComposer({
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

  ColumnOrderings<String> get cardId => $composableBuilder(
    column: $table.cardId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get spentAt => $composableBuilder(
    column: $table.spentAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get installments => $composableBuilder(
    column: $table.installments,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CardExpensesTableAnnotationComposer
    extends Composer<_$PocketDatabase, $CardExpensesTable> {
  $$CardExpensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get cardId =>
      $composableBuilder(column: $table.cardId, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ExpenseCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<DateTime> get spentAt =>
      $composableBuilder(column: $table.spentAt, builder: (column) => column);

  GeneratedColumn<int> get installments => $composableBuilder(
    column: $table.installments,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CardExpensesTableTableManager
    extends
        RootTableManager<
          _$PocketDatabase,
          $CardExpensesTable,
          CardExpense,
          $$CardExpensesTableFilterComposer,
          $$CardExpensesTableOrderingComposer,
          $$CardExpensesTableAnnotationComposer,
          $$CardExpensesTableCreateCompanionBuilder,
          $$CardExpensesTableUpdateCompanionBuilder,
          (
            CardExpense,
            BaseReferences<_$PocketDatabase, $CardExpensesTable, CardExpense>,
          ),
          CardExpense,
          PrefetchHooks Function()
        > {
  $$CardExpensesTableTableManager(_$PocketDatabase db, $CardExpensesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardExpensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardExpensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CardExpensesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> cardId = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<ExpenseCategory> category = const Value.absent(),
                Value<DateTime> spentAt = const Value.absent(),
                Value<int> installments = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CardExpensesCompanion(
                id: id,
                cardId: cardId,
                amount: amount,
                description: description,
                category: category,
                spentAt: spentAt,
                installments: installments,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String cardId,
                required int amount,
                required String description,
                required ExpenseCategory category,
                required DateTime spentAt,
                Value<int> installments = const Value.absent(),
                Value<String> notes = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CardExpensesCompanion.insert(
                id: id,
                cardId: cardId,
                amount: amount,
                description: description,
                category: category,
                spentAt: spentAt,
                installments: installments,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CardExpensesTable, CardExpense>(table),
                  BaseReferences<
                    _$PocketDatabase,
                    $CardExpensesTable,
                    CardExpense
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CardExpensesTableProcessedTableManager =
    ProcessedTableManager<
      _$PocketDatabase,
      $CardExpensesTable,
      CardExpense,
      $$CardExpensesTableFilterComposer,
      $$CardExpensesTableOrderingComposer,
      $$CardExpensesTableAnnotationComposer,
      $$CardExpensesTableCreateCompanionBuilder,
      $$CardExpensesTableUpdateCompanionBuilder,
      (
        CardExpense,
        BaseReferences<_$PocketDatabase, $CardExpensesTable, CardExpense>,
      ),
      CardExpense,
      PrefetchHooks Function()
    >;

class $PocketDatabaseManager {
  final _$PocketDatabase _db;
  $PocketDatabaseManager(this._db);
  $$PersonalPasswordsTableTableManager get personalPasswords =>
      $$PersonalPasswordsTableTableManager(_db, _db.personalPasswords);
  $$PasswordHistoryTableTableManager get passwordHistory =>
      $$PasswordHistoryTableTableManager(_db, _db.passwordHistory);
  $$PaymentCardsTableTableManager get paymentCards =>
      $$PaymentCardsTableTableManager(_db, _db.paymentCards);
  $$CardExpensesTableTableManager get cardExpenses =>
      $$CardExpensesTableTableManager(_db, _db.cardExpenses);
}
