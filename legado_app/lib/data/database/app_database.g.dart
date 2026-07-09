// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AppMetadataTable extends AppMetadata
    with TableInfo<$AppMetadataTable, AppMetadataData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppMetadataTable(this.attachedDatabase, [this._alias]);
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
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($AppMetadataTable.$converterupdatedAt);
  @override
  List<GeneratedColumn> get $columns => [key, value, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_metadata';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppMetadataData> instance, {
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
  AppMetadataData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppMetadataData(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      ),
      updatedAt: $AppMetadataTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
    );
  }

  @override
  $AppMetadataTable createAlias(String alias) {
    return $AppMetadataTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterupdatedAt =
      const DateTimeMillisecondsConverter();
}

class AppMetadataData extends DataClass implements Insertable<AppMetadataData> {
  final String key;
  final String? value;
  final DateTime updatedAt;
  const AppMetadataData({
    required this.key,
    this.value,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    if (!nullToAbsent || value != null) {
      map['value'] = Variable<String>(value);
    }
    {
      map['updated_at'] = Variable<int>(
        $AppMetadataTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    return map;
  }

  AppMetadataCompanion toCompanion(bool nullToAbsent) {
    return AppMetadataCompanion(
      key: Value(key),
      value: value == null && nullToAbsent
          ? const Value.absent()
          : Value(value),
      updatedAt: Value(updatedAt),
    );
  }

  factory AppMetadataData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppMetadataData(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String?>(json['value']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String?>(value),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AppMetadataData copyWith({
    String? key,
    Value<String?> value = const Value.absent(),
    DateTime? updatedAt,
  }) => AppMetadataData(
    key: key ?? this.key,
    value: value.present ? value.value : this.value,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AppMetadataData copyWithCompanion(AppMetadataCompanion data) {
    return AppMetadataData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppMetadataData(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppMetadataData &&
          other.key == this.key &&
          other.value == this.value &&
          other.updatedAt == this.updatedAt);
}

class AppMetadataCompanion extends UpdateCompanion<AppMetadataData> {
  final Value<String> key;
  final Value<String?> value;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const AppMetadataCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppMetadataCompanion.insert({
    required String key,
    this.value = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       updatedAt = Value(updatedAt);
  static Insertable<AppMetadataData> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppMetadataCompanion copyWith({
    Value<String>? key,
    Value<String?>? value,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return AppMetadataCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $AppMetadataTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppMetadataCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BookSourcesTable extends BookSources
    with TableInfo<$BookSourcesTable, BookSource> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookSourcesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta(
    'sourceUrl',
  );
  @override
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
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
  static const VerificationMeta _sourceGroupMeta = const VerificationMeta(
    'sourceGroup',
  );
  @override
  late final GeneratedColumn<String> sourceGroup = GeneratedColumn<String>(
    'source_group',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceTypeMeta = const VerificationMeta(
    'sourceType',
  );
  @override
  late final GeneratedColumn<int> sourceType = GeneratedColumn<int>(
    'source_type',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<bool, int> enabled =
      GeneratedColumn<int>(
        'enabled',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant<int>(1),
      ).withConverter<bool>($BookSourcesTable.$converterenabled);
  static const VerificationMeta _sourceOrderMeta = const VerificationMeta(
    'sourceOrder',
  );
  @override
  late final GeneratedColumn<int> sourceOrder = GeneratedColumn<int>(
    'source_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _loginUrlMeta = const VerificationMeta(
    'loginUrl',
  );
  @override
  late final GeneratedColumn<String> loginUrl = GeneratedColumn<String>(
    'login_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _headerMeta = const VerificationMeta('header');
  @override
  late final GeneratedColumn<String> header = GeneratedColumn<String>(
    'header',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _variableCommentMeta = const VerificationMeta(
    'variableComment',
  );
  @override
  late final GeneratedColumn<String> variableComment = GeneratedColumn<String>(
    'variable_comment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _searchUrlMeta = const VerificationMeta(
    'searchUrl',
  );
  @override
  late final GeneratedColumn<String> searchUrl = GeneratedColumn<String>(
    'search_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, Object?>?, String>
  ruleSearch =
      GeneratedColumn<String>(
        'rule_search',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Map<String, Object?>?>(
        $BookSourcesTable.$converterruleSearchn,
      );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, Object?>?, String>
  ruleBookInfo =
      GeneratedColumn<String>(
        'rule_book_info',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Map<String, Object?>?>(
        $BookSourcesTable.$converterruleBookInfon,
      );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, Object?>?, String>
  ruleToc = GeneratedColumn<String>(
    'rule_toc',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<Map<String, Object?>?>($BookSourcesTable.$converterruleTocn);
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, Object?>?, String>
  ruleContent =
      GeneratedColumn<String>(
        'rule_content',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Map<String, Object?>?>(
        $BookSourcesTable.$converterruleContentn,
      );
  static const VerificationMeta _exploreUrlMeta = const VerificationMeta(
    'exploreUrl',
  );
  @override
  late final GeneratedColumn<String> exploreUrl = GeneratedColumn<String>(
    'explore_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<bool, int> enabledExplore =
      GeneratedColumn<int>(
        'enabled_explore',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant<int>(1),
      ).withConverter<bool>($BookSourcesTable.$converterenabledExplore);
  static const VerificationMeta _customOrderMeta = const VerificationMeta(
    'customOrder',
  );
  @override
  late final GeneratedColumn<int> customOrder = GeneratedColumn<int>(
    'custom_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> lastUpdateTime =
      GeneratedColumn<int>(
        'last_update_time',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($BookSourcesTable.$converterlastUpdateTime);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($BookSourcesTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($BookSourcesTable.$converterupdatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sourceUrl,
    name,
    sourceGroup,
    sourceType,
    enabled,
    sourceOrder,
    loginUrl,
    header,
    variableComment,
    searchUrl,
    ruleSearch,
    ruleBookInfo,
    ruleToc,
    ruleContent,
    exploreUrl,
    enabledExplore,
    customOrder,
    lastUpdateTime,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'book_sources';
  @override
  VerificationContext validateIntegrity(
    Insertable<BookSource> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceUrlMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('source_group')) {
      context.handle(
        _sourceGroupMeta,
        sourceGroup.isAcceptableOrUnknown(
          data['source_group']!,
          _sourceGroupMeta,
        ),
      );
    }
    if (data.containsKey('source_type')) {
      context.handle(
        _sourceTypeMeta,
        sourceType.isAcceptableOrUnknown(data['source_type']!, _sourceTypeMeta),
      );
    }
    if (data.containsKey('source_order')) {
      context.handle(
        _sourceOrderMeta,
        sourceOrder.isAcceptableOrUnknown(
          data['source_order']!,
          _sourceOrderMeta,
        ),
      );
    }
    if (data.containsKey('login_url')) {
      context.handle(
        _loginUrlMeta,
        loginUrl.isAcceptableOrUnknown(data['login_url']!, _loginUrlMeta),
      );
    }
    if (data.containsKey('header')) {
      context.handle(
        _headerMeta,
        header.isAcceptableOrUnknown(data['header']!, _headerMeta),
      );
    }
    if (data.containsKey('variable_comment')) {
      context.handle(
        _variableCommentMeta,
        variableComment.isAcceptableOrUnknown(
          data['variable_comment']!,
          _variableCommentMeta,
        ),
      );
    }
    if (data.containsKey('search_url')) {
      context.handle(
        _searchUrlMeta,
        searchUrl.isAcceptableOrUnknown(data['search_url']!, _searchUrlMeta),
      );
    }
    if (data.containsKey('explore_url')) {
      context.handle(
        _exploreUrlMeta,
        exploreUrl.isAcceptableOrUnknown(data['explore_url']!, _exploreUrlMeta),
      );
    }
    if (data.containsKey('custom_order')) {
      context.handle(
        _customOrderMeta,
        customOrder.isAcceptableOrUnknown(
          data['custom_order']!,
          _customOrderMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BookSource map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookSource(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sourceGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_group'],
      ),
      sourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_type'],
      )!,
      enabled: $BookSourcesTable.$converterenabled.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}enabled'],
        )!,
      ),
      sourceOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_order'],
      )!,
      loginUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}login_url'],
      ),
      header: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}header'],
      ),
      variableComment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variable_comment'],
      ),
      searchUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}search_url'],
      ),
      ruleSearch: $BookSourcesTable.$converterruleSearchn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}rule_search'],
        ),
      ),
      ruleBookInfo: $BookSourcesTable.$converterruleBookInfon.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}rule_book_info'],
        ),
      ),
      ruleToc: $BookSourcesTable.$converterruleTocn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}rule_toc'],
        ),
      ),
      ruleContent: $BookSourcesTable.$converterruleContentn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}rule_content'],
        ),
      ),
      exploreUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}explore_url'],
      ),
      enabledExplore: $BookSourcesTable.$converterenabledExplore.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}enabled_explore'],
        )!,
      ),
      customOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}custom_order'],
      )!,
      lastUpdateTime: $BookSourcesTable.$converterlastUpdateTime.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}last_update_time'],
        )!,
      ),
      createdAt: $BookSourcesTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $BookSourcesTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
    );
  }

  @override
  $BookSourcesTable createAlias(String alias) {
    return $BookSourcesTable(attachedDatabase, alias);
  }

  static TypeConverter<bool, int> $converterenabled = const BoolIntConverter();
  static TypeConverter<Map<String, Object?>, String> $converterruleSearch =
      const JsonMapConverter();
  static TypeConverter<Map<String, Object?>?, String?> $converterruleSearchn =
      NullAwareTypeConverter.wrap($converterruleSearch);
  static TypeConverter<Map<String, Object?>, String> $converterruleBookInfo =
      const JsonMapConverter();
  static TypeConverter<Map<String, Object?>?, String?> $converterruleBookInfon =
      NullAwareTypeConverter.wrap($converterruleBookInfo);
  static TypeConverter<Map<String, Object?>, String> $converterruleToc =
      const JsonMapConverter();
  static TypeConverter<Map<String, Object?>?, String?> $converterruleTocn =
      NullAwareTypeConverter.wrap($converterruleToc);
  static TypeConverter<Map<String, Object?>, String> $converterruleContent =
      const JsonMapConverter();
  static TypeConverter<Map<String, Object?>?, String?> $converterruleContentn =
      NullAwareTypeConverter.wrap($converterruleContent);
  static TypeConverter<bool, int> $converterenabledExplore =
      const BoolIntConverter();
  static TypeConverter<DateTime, int> $converterlastUpdateTime =
      const DateTimeMillisecondsConverter();
  static TypeConverter<DateTime, int> $convertercreatedAt =
      const DateTimeMillisecondsConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const DateTimeMillisecondsConverter();
}

class BookSource extends DataClass implements Insertable<BookSource> {
  final int id;
  final String sourceUrl;
  final String name;
  final String? sourceGroup;
  final int sourceType;
  final bool enabled;
  final int sourceOrder;
  final String? loginUrl;
  final String? header;
  final String? variableComment;
  final String? searchUrl;
  final Map<String, Object?>? ruleSearch;
  final Map<String, Object?>? ruleBookInfo;
  final Map<String, Object?>? ruleToc;
  final Map<String, Object?>? ruleContent;
  final String? exploreUrl;
  final bool enabledExplore;
  final int customOrder;
  final DateTime lastUpdateTime;
  final DateTime createdAt;
  final DateTime updatedAt;
  const BookSource({
    required this.id,
    required this.sourceUrl,
    required this.name,
    this.sourceGroup,
    required this.sourceType,
    required this.enabled,
    required this.sourceOrder,
    this.loginUrl,
    this.header,
    this.variableComment,
    this.searchUrl,
    this.ruleSearch,
    this.ruleBookInfo,
    this.ruleToc,
    this.ruleContent,
    this.exploreUrl,
    required this.enabledExplore,
    required this.customOrder,
    required this.lastUpdateTime,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['source_url'] = Variable<String>(sourceUrl);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || sourceGroup != null) {
      map['source_group'] = Variable<String>(sourceGroup);
    }
    map['source_type'] = Variable<int>(sourceType);
    {
      map['enabled'] = Variable<int>(
        $BookSourcesTable.$converterenabled.toSql(enabled),
      );
    }
    map['source_order'] = Variable<int>(sourceOrder);
    if (!nullToAbsent || loginUrl != null) {
      map['login_url'] = Variable<String>(loginUrl);
    }
    if (!nullToAbsent || header != null) {
      map['header'] = Variable<String>(header);
    }
    if (!nullToAbsent || variableComment != null) {
      map['variable_comment'] = Variable<String>(variableComment);
    }
    if (!nullToAbsent || searchUrl != null) {
      map['search_url'] = Variable<String>(searchUrl);
    }
    if (!nullToAbsent || ruleSearch != null) {
      map['rule_search'] = Variable<String>(
        $BookSourcesTable.$converterruleSearchn.toSql(ruleSearch),
      );
    }
    if (!nullToAbsent || ruleBookInfo != null) {
      map['rule_book_info'] = Variable<String>(
        $BookSourcesTable.$converterruleBookInfon.toSql(ruleBookInfo),
      );
    }
    if (!nullToAbsent || ruleToc != null) {
      map['rule_toc'] = Variable<String>(
        $BookSourcesTable.$converterruleTocn.toSql(ruleToc),
      );
    }
    if (!nullToAbsent || ruleContent != null) {
      map['rule_content'] = Variable<String>(
        $BookSourcesTable.$converterruleContentn.toSql(ruleContent),
      );
    }
    if (!nullToAbsent || exploreUrl != null) {
      map['explore_url'] = Variable<String>(exploreUrl);
    }
    {
      map['enabled_explore'] = Variable<int>(
        $BookSourcesTable.$converterenabledExplore.toSql(enabledExplore),
      );
    }
    map['custom_order'] = Variable<int>(customOrder);
    {
      map['last_update_time'] = Variable<int>(
        $BookSourcesTable.$converterlastUpdateTime.toSql(lastUpdateTime),
      );
    }
    {
      map['created_at'] = Variable<int>(
        $BookSourcesTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $BookSourcesTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    return map;
  }

  BookSourcesCompanion toCompanion(bool nullToAbsent) {
    return BookSourcesCompanion(
      id: Value(id),
      sourceUrl: Value(sourceUrl),
      name: Value(name),
      sourceGroup: sourceGroup == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceGroup),
      sourceType: Value(sourceType),
      enabled: Value(enabled),
      sourceOrder: Value(sourceOrder),
      loginUrl: loginUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(loginUrl),
      header: header == null && nullToAbsent
          ? const Value.absent()
          : Value(header),
      variableComment: variableComment == null && nullToAbsent
          ? const Value.absent()
          : Value(variableComment),
      searchUrl: searchUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(searchUrl),
      ruleSearch: ruleSearch == null && nullToAbsent
          ? const Value.absent()
          : Value(ruleSearch),
      ruleBookInfo: ruleBookInfo == null && nullToAbsent
          ? const Value.absent()
          : Value(ruleBookInfo),
      ruleToc: ruleToc == null && nullToAbsent
          ? const Value.absent()
          : Value(ruleToc),
      ruleContent: ruleContent == null && nullToAbsent
          ? const Value.absent()
          : Value(ruleContent),
      exploreUrl: exploreUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(exploreUrl),
      enabledExplore: Value(enabledExplore),
      customOrder: Value(customOrder),
      lastUpdateTime: Value(lastUpdateTime),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory BookSource.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookSource(
      id: serializer.fromJson<int>(json['id']),
      sourceUrl: serializer.fromJson<String>(json['sourceUrl']),
      name: serializer.fromJson<String>(json['name']),
      sourceGroup: serializer.fromJson<String?>(json['sourceGroup']),
      sourceType: serializer.fromJson<int>(json['sourceType']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      sourceOrder: serializer.fromJson<int>(json['sourceOrder']),
      loginUrl: serializer.fromJson<String?>(json['loginUrl']),
      header: serializer.fromJson<String?>(json['header']),
      variableComment: serializer.fromJson<String?>(json['variableComment']),
      searchUrl: serializer.fromJson<String?>(json['searchUrl']),
      ruleSearch: serializer.fromJson<Map<String, Object?>?>(
        json['ruleSearch'],
      ),
      ruleBookInfo: serializer.fromJson<Map<String, Object?>?>(
        json['ruleBookInfo'],
      ),
      ruleToc: serializer.fromJson<Map<String, Object?>?>(json['ruleToc']),
      ruleContent: serializer.fromJson<Map<String, Object?>?>(
        json['ruleContent'],
      ),
      exploreUrl: serializer.fromJson<String?>(json['exploreUrl']),
      enabledExplore: serializer.fromJson<bool>(json['enabledExplore']),
      customOrder: serializer.fromJson<int>(json['customOrder']),
      lastUpdateTime: serializer.fromJson<DateTime>(json['lastUpdateTime']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sourceUrl': serializer.toJson<String>(sourceUrl),
      'name': serializer.toJson<String>(name),
      'sourceGroup': serializer.toJson<String?>(sourceGroup),
      'sourceType': serializer.toJson<int>(sourceType),
      'enabled': serializer.toJson<bool>(enabled),
      'sourceOrder': serializer.toJson<int>(sourceOrder),
      'loginUrl': serializer.toJson<String?>(loginUrl),
      'header': serializer.toJson<String?>(header),
      'variableComment': serializer.toJson<String?>(variableComment),
      'searchUrl': serializer.toJson<String?>(searchUrl),
      'ruleSearch': serializer.toJson<Map<String, Object?>?>(ruleSearch),
      'ruleBookInfo': serializer.toJson<Map<String, Object?>?>(ruleBookInfo),
      'ruleToc': serializer.toJson<Map<String, Object?>?>(ruleToc),
      'ruleContent': serializer.toJson<Map<String, Object?>?>(ruleContent),
      'exploreUrl': serializer.toJson<String?>(exploreUrl),
      'enabledExplore': serializer.toJson<bool>(enabledExplore),
      'customOrder': serializer.toJson<int>(customOrder),
      'lastUpdateTime': serializer.toJson<DateTime>(lastUpdateTime),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  BookSource copyWith({
    int? id,
    String? sourceUrl,
    String? name,
    Value<String?> sourceGroup = const Value.absent(),
    int? sourceType,
    bool? enabled,
    int? sourceOrder,
    Value<String?> loginUrl = const Value.absent(),
    Value<String?> header = const Value.absent(),
    Value<String?> variableComment = const Value.absent(),
    Value<String?> searchUrl = const Value.absent(),
    Value<Map<String, Object?>?> ruleSearch = const Value.absent(),
    Value<Map<String, Object?>?> ruleBookInfo = const Value.absent(),
    Value<Map<String, Object?>?> ruleToc = const Value.absent(),
    Value<Map<String, Object?>?> ruleContent = const Value.absent(),
    Value<String?> exploreUrl = const Value.absent(),
    bool? enabledExplore,
    int? customOrder,
    DateTime? lastUpdateTime,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => BookSource(
    id: id ?? this.id,
    sourceUrl: sourceUrl ?? this.sourceUrl,
    name: name ?? this.name,
    sourceGroup: sourceGroup.present ? sourceGroup.value : this.sourceGroup,
    sourceType: sourceType ?? this.sourceType,
    enabled: enabled ?? this.enabled,
    sourceOrder: sourceOrder ?? this.sourceOrder,
    loginUrl: loginUrl.present ? loginUrl.value : this.loginUrl,
    header: header.present ? header.value : this.header,
    variableComment: variableComment.present
        ? variableComment.value
        : this.variableComment,
    searchUrl: searchUrl.present ? searchUrl.value : this.searchUrl,
    ruleSearch: ruleSearch.present ? ruleSearch.value : this.ruleSearch,
    ruleBookInfo: ruleBookInfo.present ? ruleBookInfo.value : this.ruleBookInfo,
    ruleToc: ruleToc.present ? ruleToc.value : this.ruleToc,
    ruleContent: ruleContent.present ? ruleContent.value : this.ruleContent,
    exploreUrl: exploreUrl.present ? exploreUrl.value : this.exploreUrl,
    enabledExplore: enabledExplore ?? this.enabledExplore,
    customOrder: customOrder ?? this.customOrder,
    lastUpdateTime: lastUpdateTime ?? this.lastUpdateTime,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  BookSource copyWithCompanion(BookSourcesCompanion data) {
    return BookSource(
      id: data.id.present ? data.id.value : this.id,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      name: data.name.present ? data.name.value : this.name,
      sourceGroup: data.sourceGroup.present
          ? data.sourceGroup.value
          : this.sourceGroup,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      sourceOrder: data.sourceOrder.present
          ? data.sourceOrder.value
          : this.sourceOrder,
      loginUrl: data.loginUrl.present ? data.loginUrl.value : this.loginUrl,
      header: data.header.present ? data.header.value : this.header,
      variableComment: data.variableComment.present
          ? data.variableComment.value
          : this.variableComment,
      searchUrl: data.searchUrl.present ? data.searchUrl.value : this.searchUrl,
      ruleSearch: data.ruleSearch.present
          ? data.ruleSearch.value
          : this.ruleSearch,
      ruleBookInfo: data.ruleBookInfo.present
          ? data.ruleBookInfo.value
          : this.ruleBookInfo,
      ruleToc: data.ruleToc.present ? data.ruleToc.value : this.ruleToc,
      ruleContent: data.ruleContent.present
          ? data.ruleContent.value
          : this.ruleContent,
      exploreUrl: data.exploreUrl.present
          ? data.exploreUrl.value
          : this.exploreUrl,
      enabledExplore: data.enabledExplore.present
          ? data.enabledExplore.value
          : this.enabledExplore,
      customOrder: data.customOrder.present
          ? data.customOrder.value
          : this.customOrder,
      lastUpdateTime: data.lastUpdateTime.present
          ? data.lastUpdateTime.value
          : this.lastUpdateTime,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookSource(')
          ..write('id: $id, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('name: $name, ')
          ..write('sourceGroup: $sourceGroup, ')
          ..write('sourceType: $sourceType, ')
          ..write('enabled: $enabled, ')
          ..write('sourceOrder: $sourceOrder, ')
          ..write('loginUrl: $loginUrl, ')
          ..write('header: $header, ')
          ..write('variableComment: $variableComment, ')
          ..write('searchUrl: $searchUrl, ')
          ..write('ruleSearch: $ruleSearch, ')
          ..write('ruleBookInfo: $ruleBookInfo, ')
          ..write('ruleToc: $ruleToc, ')
          ..write('ruleContent: $ruleContent, ')
          ..write('exploreUrl: $exploreUrl, ')
          ..write('enabledExplore: $enabledExplore, ')
          ..write('customOrder: $customOrder, ')
          ..write('lastUpdateTime: $lastUpdateTime, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    sourceUrl,
    name,
    sourceGroup,
    sourceType,
    enabled,
    sourceOrder,
    loginUrl,
    header,
    variableComment,
    searchUrl,
    ruleSearch,
    ruleBookInfo,
    ruleToc,
    ruleContent,
    exploreUrl,
    enabledExplore,
    customOrder,
    lastUpdateTime,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookSource &&
          other.id == this.id &&
          other.sourceUrl == this.sourceUrl &&
          other.name == this.name &&
          other.sourceGroup == this.sourceGroup &&
          other.sourceType == this.sourceType &&
          other.enabled == this.enabled &&
          other.sourceOrder == this.sourceOrder &&
          other.loginUrl == this.loginUrl &&
          other.header == this.header &&
          other.variableComment == this.variableComment &&
          other.searchUrl == this.searchUrl &&
          other.ruleSearch == this.ruleSearch &&
          other.ruleBookInfo == this.ruleBookInfo &&
          other.ruleToc == this.ruleToc &&
          other.ruleContent == this.ruleContent &&
          other.exploreUrl == this.exploreUrl &&
          other.enabledExplore == this.enabledExplore &&
          other.customOrder == this.customOrder &&
          other.lastUpdateTime == this.lastUpdateTime &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class BookSourcesCompanion extends UpdateCompanion<BookSource> {
  final Value<int> id;
  final Value<String> sourceUrl;
  final Value<String> name;
  final Value<String?> sourceGroup;
  final Value<int> sourceType;
  final Value<bool> enabled;
  final Value<int> sourceOrder;
  final Value<String?> loginUrl;
  final Value<String?> header;
  final Value<String?> variableComment;
  final Value<String?> searchUrl;
  final Value<Map<String, Object?>?> ruleSearch;
  final Value<Map<String, Object?>?> ruleBookInfo;
  final Value<Map<String, Object?>?> ruleToc;
  final Value<Map<String, Object?>?> ruleContent;
  final Value<String?> exploreUrl;
  final Value<bool> enabledExplore;
  final Value<int> customOrder;
  final Value<DateTime> lastUpdateTime;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const BookSourcesCompanion({
    this.id = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.name = const Value.absent(),
    this.sourceGroup = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.enabled = const Value.absent(),
    this.sourceOrder = const Value.absent(),
    this.loginUrl = const Value.absent(),
    this.header = const Value.absent(),
    this.variableComment = const Value.absent(),
    this.searchUrl = const Value.absent(),
    this.ruleSearch = const Value.absent(),
    this.ruleBookInfo = const Value.absent(),
    this.ruleToc = const Value.absent(),
    this.ruleContent = const Value.absent(),
    this.exploreUrl = const Value.absent(),
    this.enabledExplore = const Value.absent(),
    this.customOrder = const Value.absent(),
    this.lastUpdateTime = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  BookSourcesCompanion.insert({
    this.id = const Value.absent(),
    required String sourceUrl,
    required String name,
    this.sourceGroup = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.enabled = const Value.absent(),
    this.sourceOrder = const Value.absent(),
    this.loginUrl = const Value.absent(),
    this.header = const Value.absent(),
    this.variableComment = const Value.absent(),
    this.searchUrl = const Value.absent(),
    this.ruleSearch = const Value.absent(),
    this.ruleBookInfo = const Value.absent(),
    this.ruleToc = const Value.absent(),
    this.ruleContent = const Value.absent(),
    this.exploreUrl = const Value.absent(),
    this.enabledExplore = const Value.absent(),
    this.customOrder = const Value.absent(),
    required DateTime lastUpdateTime,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : sourceUrl = Value(sourceUrl),
       name = Value(name),
       lastUpdateTime = Value(lastUpdateTime),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<BookSource> custom({
    Expression<int>? id,
    Expression<String>? sourceUrl,
    Expression<String>? name,
    Expression<String>? sourceGroup,
    Expression<int>? sourceType,
    Expression<int>? enabled,
    Expression<int>? sourceOrder,
    Expression<String>? loginUrl,
    Expression<String>? header,
    Expression<String>? variableComment,
    Expression<String>? searchUrl,
    Expression<String>? ruleSearch,
    Expression<String>? ruleBookInfo,
    Expression<String>? ruleToc,
    Expression<String>? ruleContent,
    Expression<String>? exploreUrl,
    Expression<int>? enabledExplore,
    Expression<int>? customOrder,
    Expression<int>? lastUpdateTime,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (name != null) 'name': name,
      if (sourceGroup != null) 'source_group': sourceGroup,
      if (sourceType != null) 'source_type': sourceType,
      if (enabled != null) 'enabled': enabled,
      if (sourceOrder != null) 'source_order': sourceOrder,
      if (loginUrl != null) 'login_url': loginUrl,
      if (header != null) 'header': header,
      if (variableComment != null) 'variable_comment': variableComment,
      if (searchUrl != null) 'search_url': searchUrl,
      if (ruleSearch != null) 'rule_search': ruleSearch,
      if (ruleBookInfo != null) 'rule_book_info': ruleBookInfo,
      if (ruleToc != null) 'rule_toc': ruleToc,
      if (ruleContent != null) 'rule_content': ruleContent,
      if (exploreUrl != null) 'explore_url': exploreUrl,
      if (enabledExplore != null) 'enabled_explore': enabledExplore,
      if (customOrder != null) 'custom_order': customOrder,
      if (lastUpdateTime != null) 'last_update_time': lastUpdateTime,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  BookSourcesCompanion copyWith({
    Value<int>? id,
    Value<String>? sourceUrl,
    Value<String>? name,
    Value<String?>? sourceGroup,
    Value<int>? sourceType,
    Value<bool>? enabled,
    Value<int>? sourceOrder,
    Value<String?>? loginUrl,
    Value<String?>? header,
    Value<String?>? variableComment,
    Value<String?>? searchUrl,
    Value<Map<String, Object?>?>? ruleSearch,
    Value<Map<String, Object?>?>? ruleBookInfo,
    Value<Map<String, Object?>?>? ruleToc,
    Value<Map<String, Object?>?>? ruleContent,
    Value<String?>? exploreUrl,
    Value<bool>? enabledExplore,
    Value<int>? customOrder,
    Value<DateTime>? lastUpdateTime,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return BookSourcesCompanion(
      id: id ?? this.id,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      name: name ?? this.name,
      sourceGroup: sourceGroup ?? this.sourceGroup,
      sourceType: sourceType ?? this.sourceType,
      enabled: enabled ?? this.enabled,
      sourceOrder: sourceOrder ?? this.sourceOrder,
      loginUrl: loginUrl ?? this.loginUrl,
      header: header ?? this.header,
      variableComment: variableComment ?? this.variableComment,
      searchUrl: searchUrl ?? this.searchUrl,
      ruleSearch: ruleSearch ?? this.ruleSearch,
      ruleBookInfo: ruleBookInfo ?? this.ruleBookInfo,
      ruleToc: ruleToc ?? this.ruleToc,
      ruleContent: ruleContent ?? this.ruleContent,
      exploreUrl: exploreUrl ?? this.exploreUrl,
      enabledExplore: enabledExplore ?? this.enabledExplore,
      customOrder: customOrder ?? this.customOrder,
      lastUpdateTime: lastUpdateTime ?? this.lastUpdateTime,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sourceGroup.present) {
      map['source_group'] = Variable<String>(sourceGroup.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<int>(sourceType.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<int>(
        $BookSourcesTable.$converterenabled.toSql(enabled.value),
      );
    }
    if (sourceOrder.present) {
      map['source_order'] = Variable<int>(sourceOrder.value);
    }
    if (loginUrl.present) {
      map['login_url'] = Variable<String>(loginUrl.value);
    }
    if (header.present) {
      map['header'] = Variable<String>(header.value);
    }
    if (variableComment.present) {
      map['variable_comment'] = Variable<String>(variableComment.value);
    }
    if (searchUrl.present) {
      map['search_url'] = Variable<String>(searchUrl.value);
    }
    if (ruleSearch.present) {
      map['rule_search'] = Variable<String>(
        $BookSourcesTable.$converterruleSearchn.toSql(ruleSearch.value),
      );
    }
    if (ruleBookInfo.present) {
      map['rule_book_info'] = Variable<String>(
        $BookSourcesTable.$converterruleBookInfon.toSql(ruleBookInfo.value),
      );
    }
    if (ruleToc.present) {
      map['rule_toc'] = Variable<String>(
        $BookSourcesTable.$converterruleTocn.toSql(ruleToc.value),
      );
    }
    if (ruleContent.present) {
      map['rule_content'] = Variable<String>(
        $BookSourcesTable.$converterruleContentn.toSql(ruleContent.value),
      );
    }
    if (exploreUrl.present) {
      map['explore_url'] = Variable<String>(exploreUrl.value);
    }
    if (enabledExplore.present) {
      map['enabled_explore'] = Variable<int>(
        $BookSourcesTable.$converterenabledExplore.toSql(enabledExplore.value),
      );
    }
    if (customOrder.present) {
      map['custom_order'] = Variable<int>(customOrder.value);
    }
    if (lastUpdateTime.present) {
      map['last_update_time'] = Variable<int>(
        $BookSourcesTable.$converterlastUpdateTime.toSql(lastUpdateTime.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $BookSourcesTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $BookSourcesTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookSourcesCompanion(')
          ..write('id: $id, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('name: $name, ')
          ..write('sourceGroup: $sourceGroup, ')
          ..write('sourceType: $sourceType, ')
          ..write('enabled: $enabled, ')
          ..write('sourceOrder: $sourceOrder, ')
          ..write('loginUrl: $loginUrl, ')
          ..write('header: $header, ')
          ..write('variableComment: $variableComment, ')
          ..write('searchUrl: $searchUrl, ')
          ..write('ruleSearch: $ruleSearch, ')
          ..write('ruleBookInfo: $ruleBookInfo, ')
          ..write('ruleToc: $ruleToc, ')
          ..write('ruleContent: $ruleContent, ')
          ..write('exploreUrl: $exploreUrl, ')
          ..write('enabledExplore: $enabledExplore, ')
          ..write('customOrder: $customOrder, ')
          ..write('lastUpdateTime: $lastUpdateTime, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $BooksTable extends Books with TableInfo<$BooksTable, Book> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BooksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookUrlMeta = const VerificationMeta(
    'bookUrl',
  );
  @override
  late final GeneratedColumn<String> bookUrl = GeneratedColumn<String>(
    'book_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tocUrlMeta = const VerificationMeta('tocUrl');
  @override
  late final GeneratedColumn<String> tocUrl = GeneratedColumn<String>(
    'toc_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('local'),
  );
  static const VerificationMeta _originNameMeta = const VerificationMeta(
    'originName',
  );
  @override
  late final GeneratedColumn<String> originName = GeneratedColumn<String>(
    'origin_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
  );
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  @override
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
    'author',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _coverUrlMeta = const VerificationMeta(
    'coverUrl',
  );
  @override
  late final GeneratedColumn<String> coverUrl = GeneratedColumn<String>(
    'cover_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _introMeta = const VerificationMeta('intro');
  @override
  late final GeneratedColumn<String> intro = GeneratedColumn<String>(
    'intro',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latestChapterTitleMeta =
      const VerificationMeta('latestChapterTitle');
  @override
  late final GeneratedColumn<String> latestChapterTitle =
      GeneratedColumn<String>(
        'latest_chapter_title',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> latestChapterTime =
      GeneratedColumn<int>(
        'latest_chapter_time',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($BooksTable.$converterlatestChapterTime);
  static const VerificationMeta _totalChapterNumMeta = const VerificationMeta(
    'totalChapterNum',
  );
  @override
  late final GeneratedColumn<int> totalChapterNum = GeneratedColumn<int>(
    'total_chapter_num',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _durChapterTitleMeta = const VerificationMeta(
    'durChapterTitle',
  );
  @override
  late final GeneratedColumn<String> durChapterTitle = GeneratedColumn<String>(
    'dur_chapter_title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durChapterIndexMeta = const VerificationMeta(
    'durChapterIndex',
  );
  @override
  late final GeneratedColumn<int> durChapterIndex = GeneratedColumn<int>(
    'dur_chapter_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _durChapterPosMeta = const VerificationMeta(
    'durChapterPos',
  );
  @override
  late final GeneratedColumn<int> durChapterPos = GeneratedColumn<int>(
    'dur_chapter_pos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> lastCheckTime =
      GeneratedColumn<int>(
        'last_check_time',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($BooksTable.$converterlastCheckTime);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> lastReadTime =
      GeneratedColumn<int>(
        'last_read_time',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($BooksTable.$converterlastReadTime);
  @override
  late final GeneratedColumnWithTypeConverter<bool, int> canUpdate =
      GeneratedColumn<int>(
        'can_update',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant<int>(1),
      ).withConverter<bool>($BooksTable.$convertercanUpdate);
  static const VerificationMeta _bookOrderMeta = const VerificationMeta(
    'bookOrder',
  );
  @override
  late final GeneratedColumn<int> bookOrder = GeneratedColumn<int>(
    'book_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<int> type = GeneratedColumn<int>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<BigInt> groupId = GeneratedColumn<BigInt>(
    'group_id',
    aliasedName,
    true,
    type: DriftSqlType.bigInt,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($BooksTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($BooksTable.$converterupdatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    bookUrl,
    tocUrl,
    origin,
    originName,
    name,
    author,
    kind,
    coverUrl,
    intro,
    latestChapterTitle,
    latestChapterTime,
    totalChapterNum,
    durChapterTitle,
    durChapterIndex,
    durChapterPos,
    lastCheckTime,
    lastReadTime,
    canUpdate,
    bookOrder,
    type,
    groupId,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'books';
  @override
  VerificationContext validateIntegrity(
    Insertable<Book> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_url')) {
      context.handle(
        _bookUrlMeta,
        bookUrl.isAcceptableOrUnknown(data['book_url']!, _bookUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_bookUrlMeta);
    }
    if (data.containsKey('toc_url')) {
      context.handle(
        _tocUrlMeta,
        tocUrl.isAcceptableOrUnknown(data['toc_url']!, _tocUrlMeta),
      );
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    }
    if (data.containsKey('origin_name')) {
      context.handle(
        _originNameMeta,
        originName.isAcceptableOrUnknown(data['origin_name']!, _originNameMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('cover_url')) {
      context.handle(
        _coverUrlMeta,
        coverUrl.isAcceptableOrUnknown(data['cover_url']!, _coverUrlMeta),
      );
    }
    if (data.containsKey('intro')) {
      context.handle(
        _introMeta,
        intro.isAcceptableOrUnknown(data['intro']!, _introMeta),
      );
    }
    if (data.containsKey('latest_chapter_title')) {
      context.handle(
        _latestChapterTitleMeta,
        latestChapterTitle.isAcceptableOrUnknown(
          data['latest_chapter_title']!,
          _latestChapterTitleMeta,
        ),
      );
    }
    if (data.containsKey('total_chapter_num')) {
      context.handle(
        _totalChapterNumMeta,
        totalChapterNum.isAcceptableOrUnknown(
          data['total_chapter_num']!,
          _totalChapterNumMeta,
        ),
      );
    }
    if (data.containsKey('dur_chapter_title')) {
      context.handle(
        _durChapterTitleMeta,
        durChapterTitle.isAcceptableOrUnknown(
          data['dur_chapter_title']!,
          _durChapterTitleMeta,
        ),
      );
    }
    if (data.containsKey('dur_chapter_index')) {
      context.handle(
        _durChapterIndexMeta,
        durChapterIndex.isAcceptableOrUnknown(
          data['dur_chapter_index']!,
          _durChapterIndexMeta,
        ),
      );
    }
    if (data.containsKey('dur_chapter_pos')) {
      context.handle(
        _durChapterPosMeta,
        durChapterPos.isAcceptableOrUnknown(
          data['dur_chapter_pos']!,
          _durChapterPosMeta,
        ),
      );
    }
    if (data.containsKey('book_order')) {
      context.handle(
        _bookOrderMeta,
        bookOrder.isAcceptableOrUnknown(data['book_order']!, _bookOrderMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookUrl};
  @override
  Book map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Book(
      bookUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_url'],
      )!,
      tocUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}toc_url'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      )!,
      originName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_name'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      ),
      coverUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_url'],
      ),
      intro: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}intro'],
      ),
      latestChapterTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}latest_chapter_title'],
      ),
      latestChapterTime: $BooksTable.$converterlatestChapterTime.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}latest_chapter_time'],
        )!,
      ),
      totalChapterNum: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_chapter_num'],
      )!,
      durChapterTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dur_chapter_title'],
      ),
      durChapterIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dur_chapter_index'],
      )!,
      durChapterPos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dur_chapter_pos'],
      )!,
      lastCheckTime: $BooksTable.$converterlastCheckTime.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}last_check_time'],
        )!,
      ),
      lastReadTime: $BooksTable.$converterlastReadTime.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}last_read_time'],
        )!,
      ),
      canUpdate: $BooksTable.$convertercanUpdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}can_update'],
        )!,
      ),
      bookOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}book_order'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}type'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.bigInt,
        data['${effectivePrefix}group_id'],
      ),
      createdAt: $BooksTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $BooksTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
    );
  }

  @override
  $BooksTable createAlias(String alias) {
    return $BooksTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterlatestChapterTime =
      const DateTimeMillisecondsConverter();
  static TypeConverter<DateTime, int> $converterlastCheckTime =
      const DateTimeMillisecondsConverter();
  static TypeConverter<DateTime, int> $converterlastReadTime =
      const DateTimeMillisecondsConverter();
  static TypeConverter<bool, int> $convertercanUpdate =
      const BoolIntConverter();
  static TypeConverter<DateTime, int> $convertercreatedAt =
      const DateTimeMillisecondsConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const DateTimeMillisecondsConverter();
}

class Book extends DataClass implements Insertable<Book> {
  final String bookUrl;
  final String tocUrl;
  final String origin;
  final String originName;
  final String name;
  final String author;
  final String? kind;
  final String? coverUrl;
  final String? intro;
  final String? latestChapterTitle;
  final DateTime latestChapterTime;
  final int totalChapterNum;
  final String? durChapterTitle;
  final int durChapterIndex;
  final int durChapterPos;
  final DateTime lastCheckTime;
  final DateTime lastReadTime;
  final bool canUpdate;
  final int bookOrder;
  final int type;
  final BigInt? groupId;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Book({
    required this.bookUrl,
    required this.tocUrl,
    required this.origin,
    required this.originName,
    required this.name,
    required this.author,
    this.kind,
    this.coverUrl,
    this.intro,
    this.latestChapterTitle,
    required this.latestChapterTime,
    required this.totalChapterNum,
    this.durChapterTitle,
    required this.durChapterIndex,
    required this.durChapterPos,
    required this.lastCheckTime,
    required this.lastReadTime,
    required this.canUpdate,
    required this.bookOrder,
    required this.type,
    this.groupId,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_url'] = Variable<String>(bookUrl);
    map['toc_url'] = Variable<String>(tocUrl);
    map['origin'] = Variable<String>(origin);
    map['origin_name'] = Variable<String>(originName);
    map['name'] = Variable<String>(name);
    map['author'] = Variable<String>(author);
    if (!nullToAbsent || kind != null) {
      map['kind'] = Variable<String>(kind);
    }
    if (!nullToAbsent || coverUrl != null) {
      map['cover_url'] = Variable<String>(coverUrl);
    }
    if (!nullToAbsent || intro != null) {
      map['intro'] = Variable<String>(intro);
    }
    if (!nullToAbsent || latestChapterTitle != null) {
      map['latest_chapter_title'] = Variable<String>(latestChapterTitle);
    }
    {
      map['latest_chapter_time'] = Variable<int>(
        $BooksTable.$converterlatestChapterTime.toSql(latestChapterTime),
      );
    }
    map['total_chapter_num'] = Variable<int>(totalChapterNum);
    if (!nullToAbsent || durChapterTitle != null) {
      map['dur_chapter_title'] = Variable<String>(durChapterTitle);
    }
    map['dur_chapter_index'] = Variable<int>(durChapterIndex);
    map['dur_chapter_pos'] = Variable<int>(durChapterPos);
    {
      map['last_check_time'] = Variable<int>(
        $BooksTable.$converterlastCheckTime.toSql(lastCheckTime),
      );
    }
    {
      map['last_read_time'] = Variable<int>(
        $BooksTable.$converterlastReadTime.toSql(lastReadTime),
      );
    }
    {
      map['can_update'] = Variable<int>(
        $BooksTable.$convertercanUpdate.toSql(canUpdate),
      );
    }
    map['book_order'] = Variable<int>(bookOrder);
    map['type'] = Variable<int>(type);
    if (!nullToAbsent || groupId != null) {
      map['group_id'] = Variable<BigInt>(groupId);
    }
    {
      map['created_at'] = Variable<int>(
        $BooksTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $BooksTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    return map;
  }

  BooksCompanion toCompanion(bool nullToAbsent) {
    return BooksCompanion(
      bookUrl: Value(bookUrl),
      tocUrl: Value(tocUrl),
      origin: Value(origin),
      originName: Value(originName),
      name: Value(name),
      author: Value(author),
      kind: kind == null && nullToAbsent ? const Value.absent() : Value(kind),
      coverUrl: coverUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(coverUrl),
      intro: intro == null && nullToAbsent
          ? const Value.absent()
          : Value(intro),
      latestChapterTitle: latestChapterTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(latestChapterTitle),
      latestChapterTime: Value(latestChapterTime),
      totalChapterNum: Value(totalChapterNum),
      durChapterTitle: durChapterTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(durChapterTitle),
      durChapterIndex: Value(durChapterIndex),
      durChapterPos: Value(durChapterPos),
      lastCheckTime: Value(lastCheckTime),
      lastReadTime: Value(lastReadTime),
      canUpdate: Value(canUpdate),
      bookOrder: Value(bookOrder),
      type: Value(type),
      groupId: groupId == null && nullToAbsent
          ? const Value.absent()
          : Value(groupId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Book.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Book(
      bookUrl: serializer.fromJson<String>(json['bookUrl']),
      tocUrl: serializer.fromJson<String>(json['tocUrl']),
      origin: serializer.fromJson<String>(json['origin']),
      originName: serializer.fromJson<String>(json['originName']),
      name: serializer.fromJson<String>(json['name']),
      author: serializer.fromJson<String>(json['author']),
      kind: serializer.fromJson<String?>(json['kind']),
      coverUrl: serializer.fromJson<String?>(json['coverUrl']),
      intro: serializer.fromJson<String?>(json['intro']),
      latestChapterTitle: serializer.fromJson<String?>(
        json['latestChapterTitle'],
      ),
      latestChapterTime: serializer.fromJson<DateTime>(
        json['latestChapterTime'],
      ),
      totalChapterNum: serializer.fromJson<int>(json['totalChapterNum']),
      durChapterTitle: serializer.fromJson<String?>(json['durChapterTitle']),
      durChapterIndex: serializer.fromJson<int>(json['durChapterIndex']),
      durChapterPos: serializer.fromJson<int>(json['durChapterPos']),
      lastCheckTime: serializer.fromJson<DateTime>(json['lastCheckTime']),
      lastReadTime: serializer.fromJson<DateTime>(json['lastReadTime']),
      canUpdate: serializer.fromJson<bool>(json['canUpdate']),
      bookOrder: serializer.fromJson<int>(json['bookOrder']),
      type: serializer.fromJson<int>(json['type']),
      groupId: serializer.fromJson<BigInt?>(json['groupId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bookUrl': serializer.toJson<String>(bookUrl),
      'tocUrl': serializer.toJson<String>(tocUrl),
      'origin': serializer.toJson<String>(origin),
      'originName': serializer.toJson<String>(originName),
      'name': serializer.toJson<String>(name),
      'author': serializer.toJson<String>(author),
      'kind': serializer.toJson<String?>(kind),
      'coverUrl': serializer.toJson<String?>(coverUrl),
      'intro': serializer.toJson<String?>(intro),
      'latestChapterTitle': serializer.toJson<String?>(latestChapterTitle),
      'latestChapterTime': serializer.toJson<DateTime>(latestChapterTime),
      'totalChapterNum': serializer.toJson<int>(totalChapterNum),
      'durChapterTitle': serializer.toJson<String?>(durChapterTitle),
      'durChapterIndex': serializer.toJson<int>(durChapterIndex),
      'durChapterPos': serializer.toJson<int>(durChapterPos),
      'lastCheckTime': serializer.toJson<DateTime>(lastCheckTime),
      'lastReadTime': serializer.toJson<DateTime>(lastReadTime),
      'canUpdate': serializer.toJson<bool>(canUpdate),
      'bookOrder': serializer.toJson<int>(bookOrder),
      'type': serializer.toJson<int>(type),
      'groupId': serializer.toJson<BigInt?>(groupId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Book copyWith({
    String? bookUrl,
    String? tocUrl,
    String? origin,
    String? originName,
    String? name,
    String? author,
    Value<String?> kind = const Value.absent(),
    Value<String?> coverUrl = const Value.absent(),
    Value<String?> intro = const Value.absent(),
    Value<String?> latestChapterTitle = const Value.absent(),
    DateTime? latestChapterTime,
    int? totalChapterNum,
    Value<String?> durChapterTitle = const Value.absent(),
    int? durChapterIndex,
    int? durChapterPos,
    DateTime? lastCheckTime,
    DateTime? lastReadTime,
    bool? canUpdate,
    int? bookOrder,
    int? type,
    Value<BigInt?> groupId = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Book(
    bookUrl: bookUrl ?? this.bookUrl,
    tocUrl: tocUrl ?? this.tocUrl,
    origin: origin ?? this.origin,
    originName: originName ?? this.originName,
    name: name ?? this.name,
    author: author ?? this.author,
    kind: kind.present ? kind.value : this.kind,
    coverUrl: coverUrl.present ? coverUrl.value : this.coverUrl,
    intro: intro.present ? intro.value : this.intro,
    latestChapterTitle: latestChapterTitle.present
        ? latestChapterTitle.value
        : this.latestChapterTitle,
    latestChapterTime: latestChapterTime ?? this.latestChapterTime,
    totalChapterNum: totalChapterNum ?? this.totalChapterNum,
    durChapterTitle: durChapterTitle.present
        ? durChapterTitle.value
        : this.durChapterTitle,
    durChapterIndex: durChapterIndex ?? this.durChapterIndex,
    durChapterPos: durChapterPos ?? this.durChapterPos,
    lastCheckTime: lastCheckTime ?? this.lastCheckTime,
    lastReadTime: lastReadTime ?? this.lastReadTime,
    canUpdate: canUpdate ?? this.canUpdate,
    bookOrder: bookOrder ?? this.bookOrder,
    type: type ?? this.type,
    groupId: groupId.present ? groupId.value : this.groupId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Book copyWithCompanion(BooksCompanion data) {
    return Book(
      bookUrl: data.bookUrl.present ? data.bookUrl.value : this.bookUrl,
      tocUrl: data.tocUrl.present ? data.tocUrl.value : this.tocUrl,
      origin: data.origin.present ? data.origin.value : this.origin,
      originName: data.originName.present
          ? data.originName.value
          : this.originName,
      name: data.name.present ? data.name.value : this.name,
      author: data.author.present ? data.author.value : this.author,
      kind: data.kind.present ? data.kind.value : this.kind,
      coverUrl: data.coverUrl.present ? data.coverUrl.value : this.coverUrl,
      intro: data.intro.present ? data.intro.value : this.intro,
      latestChapterTitle: data.latestChapterTitle.present
          ? data.latestChapterTitle.value
          : this.latestChapterTitle,
      latestChapterTime: data.latestChapterTime.present
          ? data.latestChapterTime.value
          : this.latestChapterTime,
      totalChapterNum: data.totalChapterNum.present
          ? data.totalChapterNum.value
          : this.totalChapterNum,
      durChapterTitle: data.durChapterTitle.present
          ? data.durChapterTitle.value
          : this.durChapterTitle,
      durChapterIndex: data.durChapterIndex.present
          ? data.durChapterIndex.value
          : this.durChapterIndex,
      durChapterPos: data.durChapterPos.present
          ? data.durChapterPos.value
          : this.durChapterPos,
      lastCheckTime: data.lastCheckTime.present
          ? data.lastCheckTime.value
          : this.lastCheckTime,
      lastReadTime: data.lastReadTime.present
          ? data.lastReadTime.value
          : this.lastReadTime,
      canUpdate: data.canUpdate.present ? data.canUpdate.value : this.canUpdate,
      bookOrder: data.bookOrder.present ? data.bookOrder.value : this.bookOrder,
      type: data.type.present ? data.type.value : this.type,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Book(')
          ..write('bookUrl: $bookUrl, ')
          ..write('tocUrl: $tocUrl, ')
          ..write('origin: $origin, ')
          ..write('originName: $originName, ')
          ..write('name: $name, ')
          ..write('author: $author, ')
          ..write('kind: $kind, ')
          ..write('coverUrl: $coverUrl, ')
          ..write('intro: $intro, ')
          ..write('latestChapterTitle: $latestChapterTitle, ')
          ..write('latestChapterTime: $latestChapterTime, ')
          ..write('totalChapterNum: $totalChapterNum, ')
          ..write('durChapterTitle: $durChapterTitle, ')
          ..write('durChapterIndex: $durChapterIndex, ')
          ..write('durChapterPos: $durChapterPos, ')
          ..write('lastCheckTime: $lastCheckTime, ')
          ..write('lastReadTime: $lastReadTime, ')
          ..write('canUpdate: $canUpdate, ')
          ..write('bookOrder: $bookOrder, ')
          ..write('type: $type, ')
          ..write('groupId: $groupId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    bookUrl,
    tocUrl,
    origin,
    originName,
    name,
    author,
    kind,
    coverUrl,
    intro,
    latestChapterTitle,
    latestChapterTime,
    totalChapterNum,
    durChapterTitle,
    durChapterIndex,
    durChapterPos,
    lastCheckTime,
    lastReadTime,
    canUpdate,
    bookOrder,
    type,
    groupId,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Book &&
          other.bookUrl == this.bookUrl &&
          other.tocUrl == this.tocUrl &&
          other.origin == this.origin &&
          other.originName == this.originName &&
          other.name == this.name &&
          other.author == this.author &&
          other.kind == this.kind &&
          other.coverUrl == this.coverUrl &&
          other.intro == this.intro &&
          other.latestChapterTitle == this.latestChapterTitle &&
          other.latestChapterTime == this.latestChapterTime &&
          other.totalChapterNum == this.totalChapterNum &&
          other.durChapterTitle == this.durChapterTitle &&
          other.durChapterIndex == this.durChapterIndex &&
          other.durChapterPos == this.durChapterPos &&
          other.lastCheckTime == this.lastCheckTime &&
          other.lastReadTime == this.lastReadTime &&
          other.canUpdate == this.canUpdate &&
          other.bookOrder == this.bookOrder &&
          other.type == this.type &&
          other.groupId == this.groupId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class BooksCompanion extends UpdateCompanion<Book> {
  final Value<String> bookUrl;
  final Value<String> tocUrl;
  final Value<String> origin;
  final Value<String> originName;
  final Value<String> name;
  final Value<String> author;
  final Value<String?> kind;
  final Value<String?> coverUrl;
  final Value<String?> intro;
  final Value<String?> latestChapterTitle;
  final Value<DateTime> latestChapterTime;
  final Value<int> totalChapterNum;
  final Value<String?> durChapterTitle;
  final Value<int> durChapterIndex;
  final Value<int> durChapterPos;
  final Value<DateTime> lastCheckTime;
  final Value<DateTime> lastReadTime;
  final Value<bool> canUpdate;
  final Value<int> bookOrder;
  final Value<int> type;
  final Value<BigInt?> groupId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const BooksCompanion({
    this.bookUrl = const Value.absent(),
    this.tocUrl = const Value.absent(),
    this.origin = const Value.absent(),
    this.originName = const Value.absent(),
    this.name = const Value.absent(),
    this.author = const Value.absent(),
    this.kind = const Value.absent(),
    this.coverUrl = const Value.absent(),
    this.intro = const Value.absent(),
    this.latestChapterTitle = const Value.absent(),
    this.latestChapterTime = const Value.absent(),
    this.totalChapterNum = const Value.absent(),
    this.durChapterTitle = const Value.absent(),
    this.durChapterIndex = const Value.absent(),
    this.durChapterPos = const Value.absent(),
    this.lastCheckTime = const Value.absent(),
    this.lastReadTime = const Value.absent(),
    this.canUpdate = const Value.absent(),
    this.bookOrder = const Value.absent(),
    this.type = const Value.absent(),
    this.groupId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BooksCompanion.insert({
    required String bookUrl,
    this.tocUrl = const Value.absent(),
    this.origin = const Value.absent(),
    this.originName = const Value.absent(),
    this.name = const Value.absent(),
    this.author = const Value.absent(),
    this.kind = const Value.absent(),
    this.coverUrl = const Value.absent(),
    this.intro = const Value.absent(),
    this.latestChapterTitle = const Value.absent(),
    required DateTime latestChapterTime,
    this.totalChapterNum = const Value.absent(),
    this.durChapterTitle = const Value.absent(),
    this.durChapterIndex = const Value.absent(),
    this.durChapterPos = const Value.absent(),
    required DateTime lastCheckTime,
    required DateTime lastReadTime,
    this.canUpdate = const Value.absent(),
    this.bookOrder = const Value.absent(),
    this.type = const Value.absent(),
    this.groupId = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : bookUrl = Value(bookUrl),
       latestChapterTime = Value(latestChapterTime),
       lastCheckTime = Value(lastCheckTime),
       lastReadTime = Value(lastReadTime),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Book> custom({
    Expression<String>? bookUrl,
    Expression<String>? tocUrl,
    Expression<String>? origin,
    Expression<String>? originName,
    Expression<String>? name,
    Expression<String>? author,
    Expression<String>? kind,
    Expression<String>? coverUrl,
    Expression<String>? intro,
    Expression<String>? latestChapterTitle,
    Expression<int>? latestChapterTime,
    Expression<int>? totalChapterNum,
    Expression<String>? durChapterTitle,
    Expression<int>? durChapterIndex,
    Expression<int>? durChapterPos,
    Expression<int>? lastCheckTime,
    Expression<int>? lastReadTime,
    Expression<int>? canUpdate,
    Expression<int>? bookOrder,
    Expression<int>? type,
    Expression<BigInt>? groupId,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookUrl != null) 'book_url': bookUrl,
      if (tocUrl != null) 'toc_url': tocUrl,
      if (origin != null) 'origin': origin,
      if (originName != null) 'origin_name': originName,
      if (name != null) 'name': name,
      if (author != null) 'author': author,
      if (kind != null) 'kind': kind,
      if (coverUrl != null) 'cover_url': coverUrl,
      if (intro != null) 'intro': intro,
      if (latestChapterTitle != null)
        'latest_chapter_title': latestChapterTitle,
      if (latestChapterTime != null) 'latest_chapter_time': latestChapterTime,
      if (totalChapterNum != null) 'total_chapter_num': totalChapterNum,
      if (durChapterTitle != null) 'dur_chapter_title': durChapterTitle,
      if (durChapterIndex != null) 'dur_chapter_index': durChapterIndex,
      if (durChapterPos != null) 'dur_chapter_pos': durChapterPos,
      if (lastCheckTime != null) 'last_check_time': lastCheckTime,
      if (lastReadTime != null) 'last_read_time': lastReadTime,
      if (canUpdate != null) 'can_update': canUpdate,
      if (bookOrder != null) 'book_order': bookOrder,
      if (type != null) 'type': type,
      if (groupId != null) 'group_id': groupId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BooksCompanion copyWith({
    Value<String>? bookUrl,
    Value<String>? tocUrl,
    Value<String>? origin,
    Value<String>? originName,
    Value<String>? name,
    Value<String>? author,
    Value<String?>? kind,
    Value<String?>? coverUrl,
    Value<String?>? intro,
    Value<String?>? latestChapterTitle,
    Value<DateTime>? latestChapterTime,
    Value<int>? totalChapterNum,
    Value<String?>? durChapterTitle,
    Value<int>? durChapterIndex,
    Value<int>? durChapterPos,
    Value<DateTime>? lastCheckTime,
    Value<DateTime>? lastReadTime,
    Value<bool>? canUpdate,
    Value<int>? bookOrder,
    Value<int>? type,
    Value<BigInt?>? groupId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return BooksCompanion(
      bookUrl: bookUrl ?? this.bookUrl,
      tocUrl: tocUrl ?? this.tocUrl,
      origin: origin ?? this.origin,
      originName: originName ?? this.originName,
      name: name ?? this.name,
      author: author ?? this.author,
      kind: kind ?? this.kind,
      coverUrl: coverUrl ?? this.coverUrl,
      intro: intro ?? this.intro,
      latestChapterTitle: latestChapterTitle ?? this.latestChapterTitle,
      latestChapterTime: latestChapterTime ?? this.latestChapterTime,
      totalChapterNum: totalChapterNum ?? this.totalChapterNum,
      durChapterTitle: durChapterTitle ?? this.durChapterTitle,
      durChapterIndex: durChapterIndex ?? this.durChapterIndex,
      durChapterPos: durChapterPos ?? this.durChapterPos,
      lastCheckTime: lastCheckTime ?? this.lastCheckTime,
      lastReadTime: lastReadTime ?? this.lastReadTime,
      canUpdate: canUpdate ?? this.canUpdate,
      bookOrder: bookOrder ?? this.bookOrder,
      type: type ?? this.type,
      groupId: groupId ?? this.groupId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookUrl.present) {
      map['book_url'] = Variable<String>(bookUrl.value);
    }
    if (tocUrl.present) {
      map['toc_url'] = Variable<String>(tocUrl.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (originName.present) {
      map['origin_name'] = Variable<String>(originName.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (coverUrl.present) {
      map['cover_url'] = Variable<String>(coverUrl.value);
    }
    if (intro.present) {
      map['intro'] = Variable<String>(intro.value);
    }
    if (latestChapterTitle.present) {
      map['latest_chapter_title'] = Variable<String>(latestChapterTitle.value);
    }
    if (latestChapterTime.present) {
      map['latest_chapter_time'] = Variable<int>(
        $BooksTable.$converterlatestChapterTime.toSql(latestChapterTime.value),
      );
    }
    if (totalChapterNum.present) {
      map['total_chapter_num'] = Variable<int>(totalChapterNum.value);
    }
    if (durChapterTitle.present) {
      map['dur_chapter_title'] = Variable<String>(durChapterTitle.value);
    }
    if (durChapterIndex.present) {
      map['dur_chapter_index'] = Variable<int>(durChapterIndex.value);
    }
    if (durChapterPos.present) {
      map['dur_chapter_pos'] = Variable<int>(durChapterPos.value);
    }
    if (lastCheckTime.present) {
      map['last_check_time'] = Variable<int>(
        $BooksTable.$converterlastCheckTime.toSql(lastCheckTime.value),
      );
    }
    if (lastReadTime.present) {
      map['last_read_time'] = Variable<int>(
        $BooksTable.$converterlastReadTime.toSql(lastReadTime.value),
      );
    }
    if (canUpdate.present) {
      map['can_update'] = Variable<int>(
        $BooksTable.$convertercanUpdate.toSql(canUpdate.value),
      );
    }
    if (bookOrder.present) {
      map['book_order'] = Variable<int>(bookOrder.value);
    }
    if (type.present) {
      map['type'] = Variable<int>(type.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<BigInt>(groupId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $BooksTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $BooksTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BooksCompanion(')
          ..write('bookUrl: $bookUrl, ')
          ..write('tocUrl: $tocUrl, ')
          ..write('origin: $origin, ')
          ..write('originName: $originName, ')
          ..write('name: $name, ')
          ..write('author: $author, ')
          ..write('kind: $kind, ')
          ..write('coverUrl: $coverUrl, ')
          ..write('intro: $intro, ')
          ..write('latestChapterTitle: $latestChapterTitle, ')
          ..write('latestChapterTime: $latestChapterTime, ')
          ..write('totalChapterNum: $totalChapterNum, ')
          ..write('durChapterTitle: $durChapterTitle, ')
          ..write('durChapterIndex: $durChapterIndex, ')
          ..write('durChapterPos: $durChapterPos, ')
          ..write('lastCheckTime: $lastCheckTime, ')
          ..write('lastReadTime: $lastReadTime, ')
          ..write('canUpdate: $canUpdate, ')
          ..write('bookOrder: $bookOrder, ')
          ..write('type: $type, ')
          ..write('groupId: $groupId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BookGroupsTable extends BookGroups
    with TableInfo<$BookGroupsTable, BookGroup> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookGroupsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<BigInt> id = GeneratedColumn<BigInt>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.bigInt,
    requiredDuringInsert: false,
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
  static const VerificationMeta _coverMeta = const VerificationMeta('cover');
  @override
  late final GeneratedColumn<String> cover = GeneratedColumn<String>(
    'cover',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _groupOrderMeta = const VerificationMeta(
    'groupOrder',
  );
  @override
  late final GeneratedColumn<int> groupOrder = GeneratedColumn<int>(
    'group_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<bool, int> enableRefresh =
      GeneratedColumn<int>(
        'enable_refresh',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant<int>(1),
      ).withConverter<bool>($BookGroupsTable.$converterenableRefresh);
  @override
  late final GeneratedColumnWithTypeConverter<bool, int> show =
      GeneratedColumn<int>(
        'show',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant<int>(1),
      ).withConverter<bool>($BookGroupsTable.$convertershow);
  static const VerificationMeta _bookSortMeta = const VerificationMeta(
    'bookSort',
  );
  @override
  late final GeneratedColumn<int> bookSort = GeneratedColumn<int>(
    'book_sort',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(-1),
  );
  @override
  late final GeneratedColumnWithTypeConverter<bool, int> onlyUpdateRead =
      GeneratedColumn<int>(
        'only_update_read',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant<int>(0),
      ).withConverter<bool>($BookGroupsTable.$converteronlyUpdateRead);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($BookGroupsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($BookGroupsTable.$converterupdatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    cover,
    groupOrder,
    enableRefresh,
    show,
    bookSort,
    onlyUpdateRead,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'book_groups';
  @override
  VerificationContext validateIntegrity(
    Insertable<BookGroup> instance, {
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
    if (data.containsKey('cover')) {
      context.handle(
        _coverMeta,
        cover.isAcceptableOrUnknown(data['cover']!, _coverMeta),
      );
    }
    if (data.containsKey('group_order')) {
      context.handle(
        _groupOrderMeta,
        groupOrder.isAcceptableOrUnknown(data['group_order']!, _groupOrderMeta),
      );
    }
    if (data.containsKey('book_sort')) {
      context.handle(
        _bookSortMeta,
        bookSort.isAcceptableOrUnknown(data['book_sort']!, _bookSortMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BookGroup map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookGroup(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.bigInt,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      cover: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover'],
      ),
      groupOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}group_order'],
      )!,
      enableRefresh: $BookGroupsTable.$converterenableRefresh.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}enable_refresh'],
        )!,
      ),
      show: $BookGroupsTable.$convertershow.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}show'],
        )!,
      ),
      bookSort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}book_sort'],
      )!,
      onlyUpdateRead: $BookGroupsTable.$converteronlyUpdateRead.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}only_update_read'],
        )!,
      ),
      createdAt: $BookGroupsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $BookGroupsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
    );
  }

  @override
  $BookGroupsTable createAlias(String alias) {
    return $BookGroupsTable(attachedDatabase, alias);
  }

  static TypeConverter<bool, int> $converterenableRefresh =
      const BoolIntConverter();
  static TypeConverter<bool, int> $convertershow = const BoolIntConverter();
  static TypeConverter<bool, int> $converteronlyUpdateRead =
      const BoolIntConverter();
  static TypeConverter<DateTime, int> $convertercreatedAt =
      const DateTimeMillisecondsConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const DateTimeMillisecondsConverter();
}

class BookGroup extends DataClass implements Insertable<BookGroup> {
  final BigInt id;
  final String name;
  final String? cover;
  final int groupOrder;
  final bool enableRefresh;
  final bool show;
  final int bookSort;
  final bool onlyUpdateRead;
  final DateTime createdAt;
  final DateTime updatedAt;
  const BookGroup({
    required this.id,
    required this.name,
    this.cover,
    required this.groupOrder,
    required this.enableRefresh,
    required this.show,
    required this.bookSort,
    required this.onlyUpdateRead,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<BigInt>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || cover != null) {
      map['cover'] = Variable<String>(cover);
    }
    map['group_order'] = Variable<int>(groupOrder);
    {
      map['enable_refresh'] = Variable<int>(
        $BookGroupsTable.$converterenableRefresh.toSql(enableRefresh),
      );
    }
    {
      map['show'] = Variable<int>($BookGroupsTable.$convertershow.toSql(show));
    }
    map['book_sort'] = Variable<int>(bookSort);
    {
      map['only_update_read'] = Variable<int>(
        $BookGroupsTable.$converteronlyUpdateRead.toSql(onlyUpdateRead),
      );
    }
    {
      map['created_at'] = Variable<int>(
        $BookGroupsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $BookGroupsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    return map;
  }

  BookGroupsCompanion toCompanion(bool nullToAbsent) {
    return BookGroupsCompanion(
      id: Value(id),
      name: Value(name),
      cover: cover == null && nullToAbsent
          ? const Value.absent()
          : Value(cover),
      groupOrder: Value(groupOrder),
      enableRefresh: Value(enableRefresh),
      show: Value(show),
      bookSort: Value(bookSort),
      onlyUpdateRead: Value(onlyUpdateRead),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory BookGroup.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookGroup(
      id: serializer.fromJson<BigInt>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      cover: serializer.fromJson<String?>(json['cover']),
      groupOrder: serializer.fromJson<int>(json['groupOrder']),
      enableRefresh: serializer.fromJson<bool>(json['enableRefresh']),
      show: serializer.fromJson<bool>(json['show']),
      bookSort: serializer.fromJson<int>(json['bookSort']),
      onlyUpdateRead: serializer.fromJson<bool>(json['onlyUpdateRead']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<BigInt>(id),
      'name': serializer.toJson<String>(name),
      'cover': serializer.toJson<String?>(cover),
      'groupOrder': serializer.toJson<int>(groupOrder),
      'enableRefresh': serializer.toJson<bool>(enableRefresh),
      'show': serializer.toJson<bool>(show),
      'bookSort': serializer.toJson<int>(bookSort),
      'onlyUpdateRead': serializer.toJson<bool>(onlyUpdateRead),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  BookGroup copyWith({
    BigInt? id,
    String? name,
    Value<String?> cover = const Value.absent(),
    int? groupOrder,
    bool? enableRefresh,
    bool? show,
    int? bookSort,
    bool? onlyUpdateRead,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => BookGroup(
    id: id ?? this.id,
    name: name ?? this.name,
    cover: cover.present ? cover.value : this.cover,
    groupOrder: groupOrder ?? this.groupOrder,
    enableRefresh: enableRefresh ?? this.enableRefresh,
    show: show ?? this.show,
    bookSort: bookSort ?? this.bookSort,
    onlyUpdateRead: onlyUpdateRead ?? this.onlyUpdateRead,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  BookGroup copyWithCompanion(BookGroupsCompanion data) {
    return BookGroup(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      cover: data.cover.present ? data.cover.value : this.cover,
      groupOrder: data.groupOrder.present
          ? data.groupOrder.value
          : this.groupOrder,
      enableRefresh: data.enableRefresh.present
          ? data.enableRefresh.value
          : this.enableRefresh,
      show: data.show.present ? data.show.value : this.show,
      bookSort: data.bookSort.present ? data.bookSort.value : this.bookSort,
      onlyUpdateRead: data.onlyUpdateRead.present
          ? data.onlyUpdateRead.value
          : this.onlyUpdateRead,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookGroup(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('cover: $cover, ')
          ..write('groupOrder: $groupOrder, ')
          ..write('enableRefresh: $enableRefresh, ')
          ..write('show: $show, ')
          ..write('bookSort: $bookSort, ')
          ..write('onlyUpdateRead: $onlyUpdateRead, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    cover,
    groupOrder,
    enableRefresh,
    show,
    bookSort,
    onlyUpdateRead,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookGroup &&
          other.id == this.id &&
          other.name == this.name &&
          other.cover == this.cover &&
          other.groupOrder == this.groupOrder &&
          other.enableRefresh == this.enableRefresh &&
          other.show == this.show &&
          other.bookSort == this.bookSort &&
          other.onlyUpdateRead == this.onlyUpdateRead &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class BookGroupsCompanion extends UpdateCompanion<BookGroup> {
  final Value<BigInt> id;
  final Value<String> name;
  final Value<String?> cover;
  final Value<int> groupOrder;
  final Value<bool> enableRefresh;
  final Value<bool> show;
  final Value<int> bookSort;
  final Value<bool> onlyUpdateRead;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const BookGroupsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.cover = const Value.absent(),
    this.groupOrder = const Value.absent(),
    this.enableRefresh = const Value.absent(),
    this.show = const Value.absent(),
    this.bookSort = const Value.absent(),
    this.onlyUpdateRead = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  BookGroupsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.cover = const Value.absent(),
    this.groupOrder = const Value.absent(),
    this.enableRefresh = const Value.absent(),
    this.show = const Value.absent(),
    this.bookSort = const Value.absent(),
    this.onlyUpdateRead = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<BookGroup> custom({
    Expression<BigInt>? id,
    Expression<String>? name,
    Expression<String>? cover,
    Expression<int>? groupOrder,
    Expression<int>? enableRefresh,
    Expression<int>? show,
    Expression<int>? bookSort,
    Expression<int>? onlyUpdateRead,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (cover != null) 'cover': cover,
      if (groupOrder != null) 'group_order': groupOrder,
      if (enableRefresh != null) 'enable_refresh': enableRefresh,
      if (show != null) 'show': show,
      if (bookSort != null) 'book_sort': bookSort,
      if (onlyUpdateRead != null) 'only_update_read': onlyUpdateRead,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  BookGroupsCompanion copyWith({
    Value<BigInt>? id,
    Value<String>? name,
    Value<String?>? cover,
    Value<int>? groupOrder,
    Value<bool>? enableRefresh,
    Value<bool>? show,
    Value<int>? bookSort,
    Value<bool>? onlyUpdateRead,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return BookGroupsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      cover: cover ?? this.cover,
      groupOrder: groupOrder ?? this.groupOrder,
      enableRefresh: enableRefresh ?? this.enableRefresh,
      show: show ?? this.show,
      bookSort: bookSort ?? this.bookSort,
      onlyUpdateRead: onlyUpdateRead ?? this.onlyUpdateRead,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<BigInt>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (cover.present) {
      map['cover'] = Variable<String>(cover.value);
    }
    if (groupOrder.present) {
      map['group_order'] = Variable<int>(groupOrder.value);
    }
    if (enableRefresh.present) {
      map['enable_refresh'] = Variable<int>(
        $BookGroupsTable.$converterenableRefresh.toSql(enableRefresh.value),
      );
    }
    if (show.present) {
      map['show'] = Variable<int>(
        $BookGroupsTable.$convertershow.toSql(show.value),
      );
    }
    if (bookSort.present) {
      map['book_sort'] = Variable<int>(bookSort.value);
    }
    if (onlyUpdateRead.present) {
      map['only_update_read'] = Variable<int>(
        $BookGroupsTable.$converteronlyUpdateRead.toSql(onlyUpdateRead.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $BookGroupsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $BookGroupsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookGroupsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('cover: $cover, ')
          ..write('groupOrder: $groupOrder, ')
          ..write('enableRefresh: $enableRefresh, ')
          ..write('show: $show, ')
          ..write('bookSort: $bookSort, ')
          ..write('onlyUpdateRead: $onlyUpdateRead, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $BookGroupMembersTable extends BookGroupMembers
    with TableInfo<$BookGroupMembersTable, BookGroupMember> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookGroupMembersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookUrlMeta = const VerificationMeta(
    'bookUrl',
  );
  @override
  late final GeneratedColumn<String> bookUrl = GeneratedColumn<String>(
    'book_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES books (book_url) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<BigInt> groupId = GeneratedColumn<BigInt>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.bigInt,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES book_groups (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($BookGroupMembersTable.$convertercreatedAt);
  @override
  List<GeneratedColumn> get $columns => [bookUrl, groupId, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'book_group_members';
  @override
  VerificationContext validateIntegrity(
    Insertable<BookGroupMember> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_url')) {
      context.handle(
        _bookUrlMeta,
        bookUrl.isAcceptableOrUnknown(data['book_url']!, _bookUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_bookUrlMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookUrl, groupId};
  @override
  BookGroupMember map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookGroupMember(
      bookUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_url'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.bigInt,
        data['${effectivePrefix}group_id'],
      )!,
      createdAt: $BookGroupMembersTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
    );
  }

  @override
  $BookGroupMembersTable createAlias(String alias) {
    return $BookGroupMembersTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const DateTimeMillisecondsConverter();
}

class BookGroupMember extends DataClass implements Insertable<BookGroupMember> {
  final String bookUrl;
  final BigInt groupId;
  final DateTime createdAt;
  const BookGroupMember({
    required this.bookUrl,
    required this.groupId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_url'] = Variable<String>(bookUrl);
    map['group_id'] = Variable<BigInt>(groupId);
    {
      map['created_at'] = Variable<int>(
        $BookGroupMembersTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    return map;
  }

  BookGroupMembersCompanion toCompanion(bool nullToAbsent) {
    return BookGroupMembersCompanion(
      bookUrl: Value(bookUrl),
      groupId: Value(groupId),
      createdAt: Value(createdAt),
    );
  }

  factory BookGroupMember.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookGroupMember(
      bookUrl: serializer.fromJson<String>(json['bookUrl']),
      groupId: serializer.fromJson<BigInt>(json['groupId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bookUrl': serializer.toJson<String>(bookUrl),
      'groupId': serializer.toJson<BigInt>(groupId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  BookGroupMember copyWith({
    String? bookUrl,
    BigInt? groupId,
    DateTime? createdAt,
  }) => BookGroupMember(
    bookUrl: bookUrl ?? this.bookUrl,
    groupId: groupId ?? this.groupId,
    createdAt: createdAt ?? this.createdAt,
  );
  BookGroupMember copyWithCompanion(BookGroupMembersCompanion data) {
    return BookGroupMember(
      bookUrl: data.bookUrl.present ? data.bookUrl.value : this.bookUrl,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookGroupMember(')
          ..write('bookUrl: $bookUrl, ')
          ..write('groupId: $groupId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(bookUrl, groupId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookGroupMember &&
          other.bookUrl == this.bookUrl &&
          other.groupId == this.groupId &&
          other.createdAt == this.createdAt);
}

class BookGroupMembersCompanion extends UpdateCompanion<BookGroupMember> {
  final Value<String> bookUrl;
  final Value<BigInt> groupId;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const BookGroupMembersCompanion({
    this.bookUrl = const Value.absent(),
    this.groupId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BookGroupMembersCompanion.insert({
    required String bookUrl,
    required BigInt groupId,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : bookUrl = Value(bookUrl),
       groupId = Value(groupId),
       createdAt = Value(createdAt);
  static Insertable<BookGroupMember> custom({
    Expression<String>? bookUrl,
    Expression<BigInt>? groupId,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookUrl != null) 'book_url': bookUrl,
      if (groupId != null) 'group_id': groupId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BookGroupMembersCompanion copyWith({
    Value<String>? bookUrl,
    Value<BigInt>? groupId,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return BookGroupMembersCompanion(
      bookUrl: bookUrl ?? this.bookUrl,
      groupId: groupId ?? this.groupId,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookUrl.present) {
      map['book_url'] = Variable<String>(bookUrl.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<BigInt>(groupId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $BookGroupMembersTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookGroupMembersCompanion(')
          ..write('bookUrl: $bookUrl, ')
          ..write('groupId: $groupId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BookChaptersTable extends BookChapters
    with TableInfo<$BookChaptersTable, BookChapter> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookChaptersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _bookUrlMeta = const VerificationMeta(
    'bookUrl',
  );
  @override
  late final GeneratedColumn<String> bookUrl = GeneratedColumn<String>(
    'book_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES books (book_url) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _chapterUrlMeta = const VerificationMeta(
    'chapterUrl',
  );
  @override
  late final GeneratedColumn<String> chapterUrl = GeneratedColumn<String>(
    'chapter_url',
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
  static const VerificationMeta _chapterIndexMeta = const VerificationMeta(
    'chapterIndex',
  );
  @override
  late final GeneratedColumn<int> chapterIndex = GeneratedColumn<int>(
    'chapter_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _baseUrlMeta = const VerificationMeta(
    'baseUrl',
  );
  @override
  late final GeneratedColumn<String> baseUrl = GeneratedColumn<String>(
    'base_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
  );
  @override
  late final GeneratedColumnWithTypeConverter<bool, int> isVolume =
      GeneratedColumn<int>(
        'is_volume',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant<int>(0),
      ).withConverter<bool>($BookChaptersTable.$converterisVolume);
  @override
  late final GeneratedColumnWithTypeConverter<bool, int> isVip =
      GeneratedColumn<int>(
        'is_vip',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant<int>(0),
      ).withConverter<bool>($BookChaptersTable.$converterisVip);
  @override
  late final GeneratedColumnWithTypeConverter<bool, int> isPay =
      GeneratedColumn<int>(
        'is_pay',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant<int>(0),
      ).withConverter<bool>($BookChaptersTable.$converterisPay);
  static const VerificationMeta _wordCountMeta = const VerificationMeta(
    'wordCount',
  );
  @override
  late final GeneratedColumn<String> wordCount = GeneratedColumn<String>(
    'word_count',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _resourceUrlMeta = const VerificationMeta(
    'resourceUrl',
  );
  @override
  late final GeneratedColumn<String> resourceUrl = GeneratedColumn<String>(
    'resource_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($BookChaptersTable.$converterupdatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bookUrl,
    chapterUrl,
    title,
    chapterIndex,
    baseUrl,
    isVolume,
    isVip,
    isPay,
    wordCount,
    resourceUrl,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'book_chapters';
  @override
  VerificationContext validateIntegrity(
    Insertable<BookChapter> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('book_url')) {
      context.handle(
        _bookUrlMeta,
        bookUrl.isAcceptableOrUnknown(data['book_url']!, _bookUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_bookUrlMeta);
    }
    if (data.containsKey('chapter_url')) {
      context.handle(
        _chapterUrlMeta,
        chapterUrl.isAcceptableOrUnknown(data['chapter_url']!, _chapterUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterUrlMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('chapter_index')) {
      context.handle(
        _chapterIndexMeta,
        chapterIndex.isAcceptableOrUnknown(
          data['chapter_index']!,
          _chapterIndexMeta,
        ),
      );
    }
    if (data.containsKey('base_url')) {
      context.handle(
        _baseUrlMeta,
        baseUrl.isAcceptableOrUnknown(data['base_url']!, _baseUrlMeta),
      );
    }
    if (data.containsKey('word_count')) {
      context.handle(
        _wordCountMeta,
        wordCount.isAcceptableOrUnknown(data['word_count']!, _wordCountMeta),
      );
    }
    if (data.containsKey('resource_url')) {
      context.handle(
        _resourceUrlMeta,
        resourceUrl.isAcceptableOrUnknown(
          data['resource_url']!,
          _resourceUrlMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BookChapter map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookChapter(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      bookUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_url'],
      )!,
      chapterUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_url'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      chapterIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter_index'],
      )!,
      baseUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}base_url'],
      )!,
      isVolume: $BookChaptersTable.$converterisVolume.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}is_volume'],
        )!,
      ),
      isVip: $BookChaptersTable.$converterisVip.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}is_vip'],
        )!,
      ),
      isPay: $BookChaptersTable.$converterisPay.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}is_pay'],
        )!,
      ),
      wordCount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word_count'],
      ),
      resourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resource_url'],
      ),
      updatedAt: $BookChaptersTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
    );
  }

  @override
  $BookChaptersTable createAlias(String alias) {
    return $BookChaptersTable(attachedDatabase, alias);
  }

  static TypeConverter<bool, int> $converterisVolume = const BoolIntConverter();
  static TypeConverter<bool, int> $converterisVip = const BoolIntConverter();
  static TypeConverter<bool, int> $converterisPay = const BoolIntConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const DateTimeMillisecondsConverter();
}

class BookChapter extends DataClass implements Insertable<BookChapter> {
  final int id;
  final String bookUrl;
  final String chapterUrl;
  final String title;
  final int chapterIndex;
  final String baseUrl;
  final bool isVolume;
  final bool isVip;
  final bool isPay;
  final String? wordCount;
  final String? resourceUrl;
  final DateTime updatedAt;
  const BookChapter({
    required this.id,
    required this.bookUrl,
    required this.chapterUrl,
    required this.title,
    required this.chapterIndex,
    required this.baseUrl,
    required this.isVolume,
    required this.isVip,
    required this.isPay,
    this.wordCount,
    this.resourceUrl,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['book_url'] = Variable<String>(bookUrl);
    map['chapter_url'] = Variable<String>(chapterUrl);
    map['title'] = Variable<String>(title);
    map['chapter_index'] = Variable<int>(chapterIndex);
    map['base_url'] = Variable<String>(baseUrl);
    {
      map['is_volume'] = Variable<int>(
        $BookChaptersTable.$converterisVolume.toSql(isVolume),
      );
    }
    {
      map['is_vip'] = Variable<int>(
        $BookChaptersTable.$converterisVip.toSql(isVip),
      );
    }
    {
      map['is_pay'] = Variable<int>(
        $BookChaptersTable.$converterisPay.toSql(isPay),
      );
    }
    if (!nullToAbsent || wordCount != null) {
      map['word_count'] = Variable<String>(wordCount);
    }
    if (!nullToAbsent || resourceUrl != null) {
      map['resource_url'] = Variable<String>(resourceUrl);
    }
    {
      map['updated_at'] = Variable<int>(
        $BookChaptersTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    return map;
  }

  BookChaptersCompanion toCompanion(bool nullToAbsent) {
    return BookChaptersCompanion(
      id: Value(id),
      bookUrl: Value(bookUrl),
      chapterUrl: Value(chapterUrl),
      title: Value(title),
      chapterIndex: Value(chapterIndex),
      baseUrl: Value(baseUrl),
      isVolume: Value(isVolume),
      isVip: Value(isVip),
      isPay: Value(isPay),
      wordCount: wordCount == null && nullToAbsent
          ? const Value.absent()
          : Value(wordCount),
      resourceUrl: resourceUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(resourceUrl),
      updatedAt: Value(updatedAt),
    );
  }

  factory BookChapter.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookChapter(
      id: serializer.fromJson<int>(json['id']),
      bookUrl: serializer.fromJson<String>(json['bookUrl']),
      chapterUrl: serializer.fromJson<String>(json['chapterUrl']),
      title: serializer.fromJson<String>(json['title']),
      chapterIndex: serializer.fromJson<int>(json['chapterIndex']),
      baseUrl: serializer.fromJson<String>(json['baseUrl']),
      isVolume: serializer.fromJson<bool>(json['isVolume']),
      isVip: serializer.fromJson<bool>(json['isVip']),
      isPay: serializer.fromJson<bool>(json['isPay']),
      wordCount: serializer.fromJson<String?>(json['wordCount']),
      resourceUrl: serializer.fromJson<String?>(json['resourceUrl']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'bookUrl': serializer.toJson<String>(bookUrl),
      'chapterUrl': serializer.toJson<String>(chapterUrl),
      'title': serializer.toJson<String>(title),
      'chapterIndex': serializer.toJson<int>(chapterIndex),
      'baseUrl': serializer.toJson<String>(baseUrl),
      'isVolume': serializer.toJson<bool>(isVolume),
      'isVip': serializer.toJson<bool>(isVip),
      'isPay': serializer.toJson<bool>(isPay),
      'wordCount': serializer.toJson<String?>(wordCount),
      'resourceUrl': serializer.toJson<String?>(resourceUrl),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  BookChapter copyWith({
    int? id,
    String? bookUrl,
    String? chapterUrl,
    String? title,
    int? chapterIndex,
    String? baseUrl,
    bool? isVolume,
    bool? isVip,
    bool? isPay,
    Value<String?> wordCount = const Value.absent(),
    Value<String?> resourceUrl = const Value.absent(),
    DateTime? updatedAt,
  }) => BookChapter(
    id: id ?? this.id,
    bookUrl: bookUrl ?? this.bookUrl,
    chapterUrl: chapterUrl ?? this.chapterUrl,
    title: title ?? this.title,
    chapterIndex: chapterIndex ?? this.chapterIndex,
    baseUrl: baseUrl ?? this.baseUrl,
    isVolume: isVolume ?? this.isVolume,
    isVip: isVip ?? this.isVip,
    isPay: isPay ?? this.isPay,
    wordCount: wordCount.present ? wordCount.value : this.wordCount,
    resourceUrl: resourceUrl.present ? resourceUrl.value : this.resourceUrl,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  BookChapter copyWithCompanion(BookChaptersCompanion data) {
    return BookChapter(
      id: data.id.present ? data.id.value : this.id,
      bookUrl: data.bookUrl.present ? data.bookUrl.value : this.bookUrl,
      chapterUrl: data.chapterUrl.present
          ? data.chapterUrl.value
          : this.chapterUrl,
      title: data.title.present ? data.title.value : this.title,
      chapterIndex: data.chapterIndex.present
          ? data.chapterIndex.value
          : this.chapterIndex,
      baseUrl: data.baseUrl.present ? data.baseUrl.value : this.baseUrl,
      isVolume: data.isVolume.present ? data.isVolume.value : this.isVolume,
      isVip: data.isVip.present ? data.isVip.value : this.isVip,
      isPay: data.isPay.present ? data.isPay.value : this.isPay,
      wordCount: data.wordCount.present ? data.wordCount.value : this.wordCount,
      resourceUrl: data.resourceUrl.present
          ? data.resourceUrl.value
          : this.resourceUrl,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookChapter(')
          ..write('id: $id, ')
          ..write('bookUrl: $bookUrl, ')
          ..write('chapterUrl: $chapterUrl, ')
          ..write('title: $title, ')
          ..write('chapterIndex: $chapterIndex, ')
          ..write('baseUrl: $baseUrl, ')
          ..write('isVolume: $isVolume, ')
          ..write('isVip: $isVip, ')
          ..write('isPay: $isPay, ')
          ..write('wordCount: $wordCount, ')
          ..write('resourceUrl: $resourceUrl, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    bookUrl,
    chapterUrl,
    title,
    chapterIndex,
    baseUrl,
    isVolume,
    isVip,
    isPay,
    wordCount,
    resourceUrl,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookChapter &&
          other.id == this.id &&
          other.bookUrl == this.bookUrl &&
          other.chapterUrl == this.chapterUrl &&
          other.title == this.title &&
          other.chapterIndex == this.chapterIndex &&
          other.baseUrl == this.baseUrl &&
          other.isVolume == this.isVolume &&
          other.isVip == this.isVip &&
          other.isPay == this.isPay &&
          other.wordCount == this.wordCount &&
          other.resourceUrl == this.resourceUrl &&
          other.updatedAt == this.updatedAt);
}

class BookChaptersCompanion extends UpdateCompanion<BookChapter> {
  final Value<int> id;
  final Value<String> bookUrl;
  final Value<String> chapterUrl;
  final Value<String> title;
  final Value<int> chapterIndex;
  final Value<String> baseUrl;
  final Value<bool> isVolume;
  final Value<bool> isVip;
  final Value<bool> isPay;
  final Value<String?> wordCount;
  final Value<String?> resourceUrl;
  final Value<DateTime> updatedAt;
  const BookChaptersCompanion({
    this.id = const Value.absent(),
    this.bookUrl = const Value.absent(),
    this.chapterUrl = const Value.absent(),
    this.title = const Value.absent(),
    this.chapterIndex = const Value.absent(),
    this.baseUrl = const Value.absent(),
    this.isVolume = const Value.absent(),
    this.isVip = const Value.absent(),
    this.isPay = const Value.absent(),
    this.wordCount = const Value.absent(),
    this.resourceUrl = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  BookChaptersCompanion.insert({
    this.id = const Value.absent(),
    required String bookUrl,
    required String chapterUrl,
    required String title,
    this.chapterIndex = const Value.absent(),
    this.baseUrl = const Value.absent(),
    this.isVolume = const Value.absent(),
    this.isVip = const Value.absent(),
    this.isPay = const Value.absent(),
    this.wordCount = const Value.absent(),
    this.resourceUrl = const Value.absent(),
    required DateTime updatedAt,
  }) : bookUrl = Value(bookUrl),
       chapterUrl = Value(chapterUrl),
       title = Value(title),
       updatedAt = Value(updatedAt);
  static Insertable<BookChapter> custom({
    Expression<int>? id,
    Expression<String>? bookUrl,
    Expression<String>? chapterUrl,
    Expression<String>? title,
    Expression<int>? chapterIndex,
    Expression<String>? baseUrl,
    Expression<int>? isVolume,
    Expression<int>? isVip,
    Expression<int>? isPay,
    Expression<String>? wordCount,
    Expression<String>? resourceUrl,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookUrl != null) 'book_url': bookUrl,
      if (chapterUrl != null) 'chapter_url': chapterUrl,
      if (title != null) 'title': title,
      if (chapterIndex != null) 'chapter_index': chapterIndex,
      if (baseUrl != null) 'base_url': baseUrl,
      if (isVolume != null) 'is_volume': isVolume,
      if (isVip != null) 'is_vip': isVip,
      if (isPay != null) 'is_pay': isPay,
      if (wordCount != null) 'word_count': wordCount,
      if (resourceUrl != null) 'resource_url': resourceUrl,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  BookChaptersCompanion copyWith({
    Value<int>? id,
    Value<String>? bookUrl,
    Value<String>? chapterUrl,
    Value<String>? title,
    Value<int>? chapterIndex,
    Value<String>? baseUrl,
    Value<bool>? isVolume,
    Value<bool>? isVip,
    Value<bool>? isPay,
    Value<String?>? wordCount,
    Value<String?>? resourceUrl,
    Value<DateTime>? updatedAt,
  }) {
    return BookChaptersCompanion(
      id: id ?? this.id,
      bookUrl: bookUrl ?? this.bookUrl,
      chapterUrl: chapterUrl ?? this.chapterUrl,
      title: title ?? this.title,
      chapterIndex: chapterIndex ?? this.chapterIndex,
      baseUrl: baseUrl ?? this.baseUrl,
      isVolume: isVolume ?? this.isVolume,
      isVip: isVip ?? this.isVip,
      isPay: isPay ?? this.isPay,
      wordCount: wordCount ?? this.wordCount,
      resourceUrl: resourceUrl ?? this.resourceUrl,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bookUrl.present) {
      map['book_url'] = Variable<String>(bookUrl.value);
    }
    if (chapterUrl.present) {
      map['chapter_url'] = Variable<String>(chapterUrl.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (chapterIndex.present) {
      map['chapter_index'] = Variable<int>(chapterIndex.value);
    }
    if (baseUrl.present) {
      map['base_url'] = Variable<String>(baseUrl.value);
    }
    if (isVolume.present) {
      map['is_volume'] = Variable<int>(
        $BookChaptersTable.$converterisVolume.toSql(isVolume.value),
      );
    }
    if (isVip.present) {
      map['is_vip'] = Variable<int>(
        $BookChaptersTable.$converterisVip.toSql(isVip.value),
      );
    }
    if (isPay.present) {
      map['is_pay'] = Variable<int>(
        $BookChaptersTable.$converterisPay.toSql(isPay.value),
      );
    }
    if (wordCount.present) {
      map['word_count'] = Variable<String>(wordCount.value);
    }
    if (resourceUrl.present) {
      map['resource_url'] = Variable<String>(resourceUrl.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $BookChaptersTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookChaptersCompanion(')
          ..write('id: $id, ')
          ..write('bookUrl: $bookUrl, ')
          ..write('chapterUrl: $chapterUrl, ')
          ..write('title: $title, ')
          ..write('chapterIndex: $chapterIndex, ')
          ..write('baseUrl: $baseUrl, ')
          ..write('isVolume: $isVolume, ')
          ..write('isVip: $isVip, ')
          ..write('isPay: $isPay, ')
          ..write('wordCount: $wordCount, ')
          ..write('resourceUrl: $resourceUrl, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $BookChapterContentsTable extends BookChapterContents
    with TableInfo<$BookChapterContentsTable, BookChapterContent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookChapterContentsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _bookUrlMeta = const VerificationMeta(
    'bookUrl',
  );
  @override
  late final GeneratedColumn<String> bookUrl = GeneratedColumn<String>(
    'book_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES books (book_url) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _chapterUrlMeta = const VerificationMeta(
    'chapterUrl',
  );
  @override
  late final GeneratedColumn<String> chapterUrl = GeneratedColumn<String>(
    'chapter_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterIndexMeta = const VerificationMeta(
    'chapterIndex',
  );
  @override
  late final GeneratedColumn<int> chapterIndex = GeneratedColumn<int>(
    'chapter_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceHashMeta = const VerificationMeta(
    'sourceHash',
  );
  @override
  late final GeneratedColumn<String> sourceHash = GeneratedColumn<String>(
    'source_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($BookChapterContentsTable.$converterupdatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bookUrl,
    chapterUrl,
    chapterIndex,
    content,
    sourceHash,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'book_chapter_contents';
  @override
  VerificationContext validateIntegrity(
    Insertable<BookChapterContent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('book_url')) {
      context.handle(
        _bookUrlMeta,
        bookUrl.isAcceptableOrUnknown(data['book_url']!, _bookUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_bookUrlMeta);
    }
    if (data.containsKey('chapter_url')) {
      context.handle(
        _chapterUrlMeta,
        chapterUrl.isAcceptableOrUnknown(data['chapter_url']!, _chapterUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterUrlMeta);
    }
    if (data.containsKey('chapter_index')) {
      context.handle(
        _chapterIndexMeta,
        chapterIndex.isAcceptableOrUnknown(
          data['chapter_index']!,
          _chapterIndexMeta,
        ),
      );
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('source_hash')) {
      context.handle(
        _sourceHashMeta,
        sourceHash.isAcceptableOrUnknown(data['source_hash']!, _sourceHashMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BookChapterContent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookChapterContent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      bookUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_url'],
      )!,
      chapterUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_url'],
      )!,
      chapterIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter_index'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      sourceHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_hash'],
      ),
      updatedAt: $BookChapterContentsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
    );
  }

  @override
  $BookChapterContentsTable createAlias(String alias) {
    return $BookChapterContentsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterupdatedAt =
      const DateTimeMillisecondsConverter();
}

class BookChapterContent extends DataClass
    implements Insertable<BookChapterContent> {
  final int id;
  final String bookUrl;
  final String chapterUrl;
  final int chapterIndex;
  final String content;
  final String? sourceHash;
  final DateTime updatedAt;
  const BookChapterContent({
    required this.id,
    required this.bookUrl,
    required this.chapterUrl,
    required this.chapterIndex,
    required this.content,
    this.sourceHash,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['book_url'] = Variable<String>(bookUrl);
    map['chapter_url'] = Variable<String>(chapterUrl);
    map['chapter_index'] = Variable<int>(chapterIndex);
    map['content'] = Variable<String>(content);
    if (!nullToAbsent || sourceHash != null) {
      map['source_hash'] = Variable<String>(sourceHash);
    }
    {
      map['updated_at'] = Variable<int>(
        $BookChapterContentsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    return map;
  }

  BookChapterContentsCompanion toCompanion(bool nullToAbsent) {
    return BookChapterContentsCompanion(
      id: Value(id),
      bookUrl: Value(bookUrl),
      chapterUrl: Value(chapterUrl),
      chapterIndex: Value(chapterIndex),
      content: Value(content),
      sourceHash: sourceHash == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceHash),
      updatedAt: Value(updatedAt),
    );
  }

  factory BookChapterContent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookChapterContent(
      id: serializer.fromJson<int>(json['id']),
      bookUrl: serializer.fromJson<String>(json['bookUrl']),
      chapterUrl: serializer.fromJson<String>(json['chapterUrl']),
      chapterIndex: serializer.fromJson<int>(json['chapterIndex']),
      content: serializer.fromJson<String>(json['content']),
      sourceHash: serializer.fromJson<String?>(json['sourceHash']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'bookUrl': serializer.toJson<String>(bookUrl),
      'chapterUrl': serializer.toJson<String>(chapterUrl),
      'chapterIndex': serializer.toJson<int>(chapterIndex),
      'content': serializer.toJson<String>(content),
      'sourceHash': serializer.toJson<String?>(sourceHash),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  BookChapterContent copyWith({
    int? id,
    String? bookUrl,
    String? chapterUrl,
    int? chapterIndex,
    String? content,
    Value<String?> sourceHash = const Value.absent(),
    DateTime? updatedAt,
  }) => BookChapterContent(
    id: id ?? this.id,
    bookUrl: bookUrl ?? this.bookUrl,
    chapterUrl: chapterUrl ?? this.chapterUrl,
    chapterIndex: chapterIndex ?? this.chapterIndex,
    content: content ?? this.content,
    sourceHash: sourceHash.present ? sourceHash.value : this.sourceHash,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  BookChapterContent copyWithCompanion(BookChapterContentsCompanion data) {
    return BookChapterContent(
      id: data.id.present ? data.id.value : this.id,
      bookUrl: data.bookUrl.present ? data.bookUrl.value : this.bookUrl,
      chapterUrl: data.chapterUrl.present
          ? data.chapterUrl.value
          : this.chapterUrl,
      chapterIndex: data.chapterIndex.present
          ? data.chapterIndex.value
          : this.chapterIndex,
      content: data.content.present ? data.content.value : this.content,
      sourceHash: data.sourceHash.present
          ? data.sourceHash.value
          : this.sourceHash,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookChapterContent(')
          ..write('id: $id, ')
          ..write('bookUrl: $bookUrl, ')
          ..write('chapterUrl: $chapterUrl, ')
          ..write('chapterIndex: $chapterIndex, ')
          ..write('content: $content, ')
          ..write('sourceHash: $sourceHash, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    bookUrl,
    chapterUrl,
    chapterIndex,
    content,
    sourceHash,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookChapterContent &&
          other.id == this.id &&
          other.bookUrl == this.bookUrl &&
          other.chapterUrl == this.chapterUrl &&
          other.chapterIndex == this.chapterIndex &&
          other.content == this.content &&
          other.sourceHash == this.sourceHash &&
          other.updatedAt == this.updatedAt);
}

class BookChapterContentsCompanion extends UpdateCompanion<BookChapterContent> {
  final Value<int> id;
  final Value<String> bookUrl;
  final Value<String> chapterUrl;
  final Value<int> chapterIndex;
  final Value<String> content;
  final Value<String?> sourceHash;
  final Value<DateTime> updatedAt;
  const BookChapterContentsCompanion({
    this.id = const Value.absent(),
    this.bookUrl = const Value.absent(),
    this.chapterUrl = const Value.absent(),
    this.chapterIndex = const Value.absent(),
    this.content = const Value.absent(),
    this.sourceHash = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  BookChapterContentsCompanion.insert({
    this.id = const Value.absent(),
    required String bookUrl,
    required String chapterUrl,
    this.chapterIndex = const Value.absent(),
    required String content,
    this.sourceHash = const Value.absent(),
    required DateTime updatedAt,
  }) : bookUrl = Value(bookUrl),
       chapterUrl = Value(chapterUrl),
       content = Value(content),
       updatedAt = Value(updatedAt);
  static Insertable<BookChapterContent> custom({
    Expression<int>? id,
    Expression<String>? bookUrl,
    Expression<String>? chapterUrl,
    Expression<int>? chapterIndex,
    Expression<String>? content,
    Expression<String>? sourceHash,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookUrl != null) 'book_url': bookUrl,
      if (chapterUrl != null) 'chapter_url': chapterUrl,
      if (chapterIndex != null) 'chapter_index': chapterIndex,
      if (content != null) 'content': content,
      if (sourceHash != null) 'source_hash': sourceHash,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  BookChapterContentsCompanion copyWith({
    Value<int>? id,
    Value<String>? bookUrl,
    Value<String>? chapterUrl,
    Value<int>? chapterIndex,
    Value<String>? content,
    Value<String?>? sourceHash,
    Value<DateTime>? updatedAt,
  }) {
    return BookChapterContentsCompanion(
      id: id ?? this.id,
      bookUrl: bookUrl ?? this.bookUrl,
      chapterUrl: chapterUrl ?? this.chapterUrl,
      chapterIndex: chapterIndex ?? this.chapterIndex,
      content: content ?? this.content,
      sourceHash: sourceHash ?? this.sourceHash,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bookUrl.present) {
      map['book_url'] = Variable<String>(bookUrl.value);
    }
    if (chapterUrl.present) {
      map['chapter_url'] = Variable<String>(chapterUrl.value);
    }
    if (chapterIndex.present) {
      map['chapter_index'] = Variable<int>(chapterIndex.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (sourceHash.present) {
      map['source_hash'] = Variable<String>(sourceHash.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $BookChapterContentsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookChapterContentsCompanion(')
          ..write('id: $id, ')
          ..write('bookUrl: $bookUrl, ')
          ..write('chapterUrl: $chapterUrl, ')
          ..write('chapterIndex: $chapterIndex, ')
          ..write('content: $content, ')
          ..write('sourceHash: $sourceHash, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $BookmarksTable extends Bookmarks
    with TableInfo<$BookmarksTable, Bookmark> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookmarksTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _bookUrlMeta = const VerificationMeta(
    'bookUrl',
  );
  @override
  late final GeneratedColumn<String> bookUrl = GeneratedColumn<String>(
    'book_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES books (book_url) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _chapterUrlMeta = const VerificationMeta(
    'chapterUrl',
  );
  @override
  late final GeneratedColumn<String> chapterUrl = GeneratedColumn<String>(
    'chapter_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chapterIndexMeta = const VerificationMeta(
    'chapterIndex',
  );
  @override
  late final GeneratedColumn<int> chapterIndex = GeneratedColumn<int>(
    'chapter_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _chapterTitleMeta = const VerificationMeta(
    'chapterTitle',
  );
  @override
  late final GeneratedColumn<String> chapterTitle = GeneratedColumn<String>(
    'chapter_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _contentPreviewMeta = const VerificationMeta(
    'contentPreview',
  );
  @override
  late final GeneratedColumn<String> contentPreview = GeneratedColumn<String>(
    'content_preview',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($BookmarksTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($BookmarksTable.$converterupdatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bookUrl,
    chapterUrl,
    chapterIndex,
    chapterTitle,
    position,
    contentPreview,
    note,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bookmarks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Bookmark> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('book_url')) {
      context.handle(
        _bookUrlMeta,
        bookUrl.isAcceptableOrUnknown(data['book_url']!, _bookUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_bookUrlMeta);
    }
    if (data.containsKey('chapter_url')) {
      context.handle(
        _chapterUrlMeta,
        chapterUrl.isAcceptableOrUnknown(data['chapter_url']!, _chapterUrlMeta),
      );
    }
    if (data.containsKey('chapter_index')) {
      context.handle(
        _chapterIndexMeta,
        chapterIndex.isAcceptableOrUnknown(
          data['chapter_index']!,
          _chapterIndexMeta,
        ),
      );
    }
    if (data.containsKey('chapter_title')) {
      context.handle(
        _chapterTitleMeta,
        chapterTitle.isAcceptableOrUnknown(
          data['chapter_title']!,
          _chapterTitleMeta,
        ),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    if (data.containsKey('content_preview')) {
      context.handle(
        _contentPreviewMeta,
        contentPreview.isAcceptableOrUnknown(
          data['content_preview']!,
          _contentPreviewMeta,
        ),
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
  Bookmark map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Bookmark(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      bookUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_url'],
      )!,
      chapterUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_url'],
      ),
      chapterIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter_index'],
      )!,
      chapterTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_title'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      contentPreview: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_preview'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: $BookmarksTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $BookmarksTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
    );
  }

  @override
  $BookmarksTable createAlias(String alias) {
    return $BookmarksTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const DateTimeMillisecondsConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const DateTimeMillisecondsConverter();
}

class Bookmark extends DataClass implements Insertable<Bookmark> {
  final int id;
  final String bookUrl;
  final String? chapterUrl;
  final int chapterIndex;
  final String chapterTitle;
  final int position;
  final String? contentPreview;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Bookmark({
    required this.id,
    required this.bookUrl,
    this.chapterUrl,
    required this.chapterIndex,
    required this.chapterTitle,
    required this.position,
    this.contentPreview,
    this.note,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['book_url'] = Variable<String>(bookUrl);
    if (!nullToAbsent || chapterUrl != null) {
      map['chapter_url'] = Variable<String>(chapterUrl);
    }
    map['chapter_index'] = Variable<int>(chapterIndex);
    map['chapter_title'] = Variable<String>(chapterTitle);
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || contentPreview != null) {
      map['content_preview'] = Variable<String>(contentPreview);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    {
      map['created_at'] = Variable<int>(
        $BookmarksTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $BookmarksTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    return map;
  }

  BookmarksCompanion toCompanion(bool nullToAbsent) {
    return BookmarksCompanion(
      id: Value(id),
      bookUrl: Value(bookUrl),
      chapterUrl: chapterUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(chapterUrl),
      chapterIndex: Value(chapterIndex),
      chapterTitle: Value(chapterTitle),
      position: Value(position),
      contentPreview: contentPreview == null && nullToAbsent
          ? const Value.absent()
          : Value(contentPreview),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Bookmark.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Bookmark(
      id: serializer.fromJson<int>(json['id']),
      bookUrl: serializer.fromJson<String>(json['bookUrl']),
      chapterUrl: serializer.fromJson<String?>(json['chapterUrl']),
      chapterIndex: serializer.fromJson<int>(json['chapterIndex']),
      chapterTitle: serializer.fromJson<String>(json['chapterTitle']),
      position: serializer.fromJson<int>(json['position']),
      contentPreview: serializer.fromJson<String?>(json['contentPreview']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'bookUrl': serializer.toJson<String>(bookUrl),
      'chapterUrl': serializer.toJson<String?>(chapterUrl),
      'chapterIndex': serializer.toJson<int>(chapterIndex),
      'chapterTitle': serializer.toJson<String>(chapterTitle),
      'position': serializer.toJson<int>(position),
      'contentPreview': serializer.toJson<String?>(contentPreview),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Bookmark copyWith({
    int? id,
    String? bookUrl,
    Value<String?> chapterUrl = const Value.absent(),
    int? chapterIndex,
    String? chapterTitle,
    int? position,
    Value<String?> contentPreview = const Value.absent(),
    Value<String?> note = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Bookmark(
    id: id ?? this.id,
    bookUrl: bookUrl ?? this.bookUrl,
    chapterUrl: chapterUrl.present ? chapterUrl.value : this.chapterUrl,
    chapterIndex: chapterIndex ?? this.chapterIndex,
    chapterTitle: chapterTitle ?? this.chapterTitle,
    position: position ?? this.position,
    contentPreview: contentPreview.present
        ? contentPreview.value
        : this.contentPreview,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Bookmark copyWithCompanion(BookmarksCompanion data) {
    return Bookmark(
      id: data.id.present ? data.id.value : this.id,
      bookUrl: data.bookUrl.present ? data.bookUrl.value : this.bookUrl,
      chapterUrl: data.chapterUrl.present
          ? data.chapterUrl.value
          : this.chapterUrl,
      chapterIndex: data.chapterIndex.present
          ? data.chapterIndex.value
          : this.chapterIndex,
      chapterTitle: data.chapterTitle.present
          ? data.chapterTitle.value
          : this.chapterTitle,
      position: data.position.present ? data.position.value : this.position,
      contentPreview: data.contentPreview.present
          ? data.contentPreview.value
          : this.contentPreview,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Bookmark(')
          ..write('id: $id, ')
          ..write('bookUrl: $bookUrl, ')
          ..write('chapterUrl: $chapterUrl, ')
          ..write('chapterIndex: $chapterIndex, ')
          ..write('chapterTitle: $chapterTitle, ')
          ..write('position: $position, ')
          ..write('contentPreview: $contentPreview, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    bookUrl,
    chapterUrl,
    chapterIndex,
    chapterTitle,
    position,
    contentPreview,
    note,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Bookmark &&
          other.id == this.id &&
          other.bookUrl == this.bookUrl &&
          other.chapterUrl == this.chapterUrl &&
          other.chapterIndex == this.chapterIndex &&
          other.chapterTitle == this.chapterTitle &&
          other.position == this.position &&
          other.contentPreview == this.contentPreview &&
          other.note == this.note &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class BookmarksCompanion extends UpdateCompanion<Bookmark> {
  final Value<int> id;
  final Value<String> bookUrl;
  final Value<String?> chapterUrl;
  final Value<int> chapterIndex;
  final Value<String> chapterTitle;
  final Value<int> position;
  final Value<String?> contentPreview;
  final Value<String?> note;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const BookmarksCompanion({
    this.id = const Value.absent(),
    this.bookUrl = const Value.absent(),
    this.chapterUrl = const Value.absent(),
    this.chapterIndex = const Value.absent(),
    this.chapterTitle = const Value.absent(),
    this.position = const Value.absent(),
    this.contentPreview = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  BookmarksCompanion.insert({
    this.id = const Value.absent(),
    required String bookUrl,
    this.chapterUrl = const Value.absent(),
    this.chapterIndex = const Value.absent(),
    this.chapterTitle = const Value.absent(),
    this.position = const Value.absent(),
    this.contentPreview = const Value.absent(),
    this.note = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : bookUrl = Value(bookUrl),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Bookmark> custom({
    Expression<int>? id,
    Expression<String>? bookUrl,
    Expression<String>? chapterUrl,
    Expression<int>? chapterIndex,
    Expression<String>? chapterTitle,
    Expression<int>? position,
    Expression<String>? contentPreview,
    Expression<String>? note,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookUrl != null) 'book_url': bookUrl,
      if (chapterUrl != null) 'chapter_url': chapterUrl,
      if (chapterIndex != null) 'chapter_index': chapterIndex,
      if (chapterTitle != null) 'chapter_title': chapterTitle,
      if (position != null) 'position': position,
      if (contentPreview != null) 'content_preview': contentPreview,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  BookmarksCompanion copyWith({
    Value<int>? id,
    Value<String>? bookUrl,
    Value<String?>? chapterUrl,
    Value<int>? chapterIndex,
    Value<String>? chapterTitle,
    Value<int>? position,
    Value<String?>? contentPreview,
    Value<String?>? note,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return BookmarksCompanion(
      id: id ?? this.id,
      bookUrl: bookUrl ?? this.bookUrl,
      chapterUrl: chapterUrl ?? this.chapterUrl,
      chapterIndex: chapterIndex ?? this.chapterIndex,
      chapterTitle: chapterTitle ?? this.chapterTitle,
      position: position ?? this.position,
      contentPreview: contentPreview ?? this.contentPreview,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bookUrl.present) {
      map['book_url'] = Variable<String>(bookUrl.value);
    }
    if (chapterUrl.present) {
      map['chapter_url'] = Variable<String>(chapterUrl.value);
    }
    if (chapterIndex.present) {
      map['chapter_index'] = Variable<int>(chapterIndex.value);
    }
    if (chapterTitle.present) {
      map['chapter_title'] = Variable<String>(chapterTitle.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (contentPreview.present) {
      map['content_preview'] = Variable<String>(contentPreview.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $BookmarksTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $BookmarksTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookmarksCompanion(')
          ..write('id: $id, ')
          ..write('bookUrl: $bookUrl, ')
          ..write('chapterUrl: $chapterUrl, ')
          ..write('chapterIndex: $chapterIndex, ')
          ..write('chapterTitle: $chapterTitle, ')
          ..write('position: $position, ')
          ..write('contentPreview: $contentPreview, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ReadingProgressTable extends ReadingProgress
    with TableInfo<$ReadingProgressTable, ReadingProgressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookUrlMeta = const VerificationMeta(
    'bookUrl',
  );
  @override
  late final GeneratedColumn<String> bookUrl = GeneratedColumn<String>(
    'book_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES books (book_url) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _chapterUrlMeta = const VerificationMeta(
    'chapterUrl',
  );
  @override
  late final GeneratedColumn<String> chapterUrl = GeneratedColumn<String>(
    'chapter_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chapterIndexMeta = const VerificationMeta(
    'chapterIndex',
  );
  @override
  late final GeneratedColumn<int> chapterIndex = GeneratedColumn<int>(
    'chapter_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _pageIndexMeta = const VerificationMeta(
    'pageIndex',
  );
  @override
  late final GeneratedColumn<int> pageIndex = GeneratedColumn<int>(
    'page_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _pageCountMeta = const VerificationMeta(
    'pageCount',
  );
  @override
  late final GeneratedColumn<int> pageCount = GeneratedColumn<int>(
    'page_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _progressMeta = const VerificationMeta(
    'progress',
  );
  @override
  late final GeneratedColumn<double> progress = GeneratedColumn<double>(
    'progress',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant<double>(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ReadingProgressTable.$converterupdatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    bookUrl,
    chapterUrl,
    chapterIndex,
    position,
    pageIndex,
    pageCount,
    progress,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadingProgressData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_url')) {
      context.handle(
        _bookUrlMeta,
        bookUrl.isAcceptableOrUnknown(data['book_url']!, _bookUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_bookUrlMeta);
    }
    if (data.containsKey('chapter_url')) {
      context.handle(
        _chapterUrlMeta,
        chapterUrl.isAcceptableOrUnknown(data['chapter_url']!, _chapterUrlMeta),
      );
    }
    if (data.containsKey('chapter_index')) {
      context.handle(
        _chapterIndexMeta,
        chapterIndex.isAcceptableOrUnknown(
          data['chapter_index']!,
          _chapterIndexMeta,
        ),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    if (data.containsKey('page_index')) {
      context.handle(
        _pageIndexMeta,
        pageIndex.isAcceptableOrUnknown(data['page_index']!, _pageIndexMeta),
      );
    }
    if (data.containsKey('page_count')) {
      context.handle(
        _pageCountMeta,
        pageCount.isAcceptableOrUnknown(data['page_count']!, _pageCountMeta),
      );
    }
    if (data.containsKey('progress')) {
      context.handle(
        _progressMeta,
        progress.isAcceptableOrUnknown(data['progress']!, _progressMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookUrl};
  @override
  ReadingProgressData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingProgressData(
      bookUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_url'],
      )!,
      chapterUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_url'],
      ),
      chapterIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter_index'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      pageIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_index'],
      )!,
      pageCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_count'],
      )!,
      progress: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}progress'],
      )!,
      updatedAt: $ReadingProgressTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
    );
  }

  @override
  $ReadingProgressTable createAlias(String alias) {
    return $ReadingProgressTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterupdatedAt =
      const DateTimeMillisecondsConverter();
}

class ReadingProgressData extends DataClass
    implements Insertable<ReadingProgressData> {
  final String bookUrl;
  final String? chapterUrl;
  final int chapterIndex;
  final int position;
  final int pageIndex;
  final int pageCount;
  final double progress;
  final DateTime updatedAt;
  const ReadingProgressData({
    required this.bookUrl,
    this.chapterUrl,
    required this.chapterIndex,
    required this.position,
    required this.pageIndex,
    required this.pageCount,
    required this.progress,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_url'] = Variable<String>(bookUrl);
    if (!nullToAbsent || chapterUrl != null) {
      map['chapter_url'] = Variable<String>(chapterUrl);
    }
    map['chapter_index'] = Variable<int>(chapterIndex);
    map['position'] = Variable<int>(position);
    map['page_index'] = Variable<int>(pageIndex);
    map['page_count'] = Variable<int>(pageCount);
    map['progress'] = Variable<double>(progress);
    {
      map['updated_at'] = Variable<int>(
        $ReadingProgressTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    return map;
  }

  ReadingProgressCompanion toCompanion(bool nullToAbsent) {
    return ReadingProgressCompanion(
      bookUrl: Value(bookUrl),
      chapterUrl: chapterUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(chapterUrl),
      chapterIndex: Value(chapterIndex),
      position: Value(position),
      pageIndex: Value(pageIndex),
      pageCount: Value(pageCount),
      progress: Value(progress),
      updatedAt: Value(updatedAt),
    );
  }

  factory ReadingProgressData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingProgressData(
      bookUrl: serializer.fromJson<String>(json['bookUrl']),
      chapterUrl: serializer.fromJson<String?>(json['chapterUrl']),
      chapterIndex: serializer.fromJson<int>(json['chapterIndex']),
      position: serializer.fromJson<int>(json['position']),
      pageIndex: serializer.fromJson<int>(json['pageIndex']),
      pageCount: serializer.fromJson<int>(json['pageCount']),
      progress: serializer.fromJson<double>(json['progress']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bookUrl': serializer.toJson<String>(bookUrl),
      'chapterUrl': serializer.toJson<String?>(chapterUrl),
      'chapterIndex': serializer.toJson<int>(chapterIndex),
      'position': serializer.toJson<int>(position),
      'pageIndex': serializer.toJson<int>(pageIndex),
      'pageCount': serializer.toJson<int>(pageCount),
      'progress': serializer.toJson<double>(progress),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ReadingProgressData copyWith({
    String? bookUrl,
    Value<String?> chapterUrl = const Value.absent(),
    int? chapterIndex,
    int? position,
    int? pageIndex,
    int? pageCount,
    double? progress,
    DateTime? updatedAt,
  }) => ReadingProgressData(
    bookUrl: bookUrl ?? this.bookUrl,
    chapterUrl: chapterUrl.present ? chapterUrl.value : this.chapterUrl,
    chapterIndex: chapterIndex ?? this.chapterIndex,
    position: position ?? this.position,
    pageIndex: pageIndex ?? this.pageIndex,
    pageCount: pageCount ?? this.pageCount,
    progress: progress ?? this.progress,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ReadingProgressData copyWithCompanion(ReadingProgressCompanion data) {
    return ReadingProgressData(
      bookUrl: data.bookUrl.present ? data.bookUrl.value : this.bookUrl,
      chapterUrl: data.chapterUrl.present
          ? data.chapterUrl.value
          : this.chapterUrl,
      chapterIndex: data.chapterIndex.present
          ? data.chapterIndex.value
          : this.chapterIndex,
      position: data.position.present ? data.position.value : this.position,
      pageIndex: data.pageIndex.present ? data.pageIndex.value : this.pageIndex,
      pageCount: data.pageCount.present ? data.pageCount.value : this.pageCount,
      progress: data.progress.present ? data.progress.value : this.progress,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingProgressData(')
          ..write('bookUrl: $bookUrl, ')
          ..write('chapterUrl: $chapterUrl, ')
          ..write('chapterIndex: $chapterIndex, ')
          ..write('position: $position, ')
          ..write('pageIndex: $pageIndex, ')
          ..write('pageCount: $pageCount, ')
          ..write('progress: $progress, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bookUrl,
    chapterUrl,
    chapterIndex,
    position,
    pageIndex,
    pageCount,
    progress,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingProgressData &&
          other.bookUrl == this.bookUrl &&
          other.chapterUrl == this.chapterUrl &&
          other.chapterIndex == this.chapterIndex &&
          other.position == this.position &&
          other.pageIndex == this.pageIndex &&
          other.pageCount == this.pageCount &&
          other.progress == this.progress &&
          other.updatedAt == this.updatedAt);
}

class ReadingProgressCompanion extends UpdateCompanion<ReadingProgressData> {
  final Value<String> bookUrl;
  final Value<String?> chapterUrl;
  final Value<int> chapterIndex;
  final Value<int> position;
  final Value<int> pageIndex;
  final Value<int> pageCount;
  final Value<double> progress;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ReadingProgressCompanion({
    this.bookUrl = const Value.absent(),
    this.chapterUrl = const Value.absent(),
    this.chapterIndex = const Value.absent(),
    this.position = const Value.absent(),
    this.pageIndex = const Value.absent(),
    this.pageCount = const Value.absent(),
    this.progress = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReadingProgressCompanion.insert({
    required String bookUrl,
    this.chapterUrl = const Value.absent(),
    this.chapterIndex = const Value.absent(),
    this.position = const Value.absent(),
    this.pageIndex = const Value.absent(),
    this.pageCount = const Value.absent(),
    this.progress = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : bookUrl = Value(bookUrl),
       updatedAt = Value(updatedAt);
  static Insertable<ReadingProgressData> custom({
    Expression<String>? bookUrl,
    Expression<String>? chapterUrl,
    Expression<int>? chapterIndex,
    Expression<int>? position,
    Expression<int>? pageIndex,
    Expression<int>? pageCount,
    Expression<double>? progress,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookUrl != null) 'book_url': bookUrl,
      if (chapterUrl != null) 'chapter_url': chapterUrl,
      if (chapterIndex != null) 'chapter_index': chapterIndex,
      if (position != null) 'position': position,
      if (pageIndex != null) 'page_index': pageIndex,
      if (pageCount != null) 'page_count': pageCount,
      if (progress != null) 'progress': progress,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReadingProgressCompanion copyWith({
    Value<String>? bookUrl,
    Value<String?>? chapterUrl,
    Value<int>? chapterIndex,
    Value<int>? position,
    Value<int>? pageIndex,
    Value<int>? pageCount,
    Value<double>? progress,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ReadingProgressCompanion(
      bookUrl: bookUrl ?? this.bookUrl,
      chapterUrl: chapterUrl ?? this.chapterUrl,
      chapterIndex: chapterIndex ?? this.chapterIndex,
      position: position ?? this.position,
      pageIndex: pageIndex ?? this.pageIndex,
      pageCount: pageCount ?? this.pageCount,
      progress: progress ?? this.progress,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookUrl.present) {
      map['book_url'] = Variable<String>(bookUrl.value);
    }
    if (chapterUrl.present) {
      map['chapter_url'] = Variable<String>(chapterUrl.value);
    }
    if (chapterIndex.present) {
      map['chapter_index'] = Variable<int>(chapterIndex.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (pageIndex.present) {
      map['page_index'] = Variable<int>(pageIndex.value);
    }
    if (pageCount.present) {
      map['page_count'] = Variable<int>(pageCount.value);
    }
    if (progress.present) {
      map['progress'] = Variable<double>(progress.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $ReadingProgressTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingProgressCompanion(')
          ..write('bookUrl: $bookUrl, ')
          ..write('chapterUrl: $chapterUrl, ')
          ..write('chapterIndex: $chapterIndex, ')
          ..write('position: $position, ')
          ..write('pageIndex: $pageIndex, ')
          ..write('pageCount: $pageCount, ')
          ..write('progress: $progress, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SearchHistoryTable extends SearchHistory
    with TableInfo<$SearchHistoryTable, SearchHistoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SearchHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keywordMeta = const VerificationMeta(
    'keyword',
  );
  @override
  late final GeneratedColumn<String> keyword = GeneratedColumn<String>(
    'keyword',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> lastSearchTime =
      GeneratedColumn<int>(
        'last_search_time',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($SearchHistoryTable.$converterlastSearchTime);
  static const VerificationMeta _countMeta = const VerificationMeta('count');
  @override
  late final GeneratedColumn<int> count = GeneratedColumn<int>(
    'count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(1),
  );
  @override
  List<GeneratedColumn> get $columns => [keyword, lastSearchTime, count];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'search_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<SearchHistoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('keyword')) {
      context.handle(
        _keywordMeta,
        keyword.isAcceptableOrUnknown(data['keyword']!, _keywordMeta),
      );
    } else if (isInserting) {
      context.missing(_keywordMeta);
    }
    if (data.containsKey('count')) {
      context.handle(
        _countMeta,
        count.isAcceptableOrUnknown(data['count']!, _countMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {keyword};
  @override
  SearchHistoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SearchHistoryData(
      keyword: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}keyword'],
      )!,
      lastSearchTime: $SearchHistoryTable.$converterlastSearchTime.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}last_search_time'],
        )!,
      ),
      count: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}count'],
      )!,
    );
  }

  @override
  $SearchHistoryTable createAlias(String alias) {
    return $SearchHistoryTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterlastSearchTime =
      const DateTimeMillisecondsConverter();
}

class SearchHistoryData extends DataClass
    implements Insertable<SearchHistoryData> {
  final String keyword;
  final DateTime lastSearchTime;
  final int count;
  const SearchHistoryData({
    required this.keyword,
    required this.lastSearchTime,
    required this.count,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['keyword'] = Variable<String>(keyword);
    {
      map['last_search_time'] = Variable<int>(
        $SearchHistoryTable.$converterlastSearchTime.toSql(lastSearchTime),
      );
    }
    map['count'] = Variable<int>(count);
    return map;
  }

  SearchHistoryCompanion toCompanion(bool nullToAbsent) {
    return SearchHistoryCompanion(
      keyword: Value(keyword),
      lastSearchTime: Value(lastSearchTime),
      count: Value(count),
    );
  }

  factory SearchHistoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SearchHistoryData(
      keyword: serializer.fromJson<String>(json['keyword']),
      lastSearchTime: serializer.fromJson<DateTime>(json['lastSearchTime']),
      count: serializer.fromJson<int>(json['count']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'keyword': serializer.toJson<String>(keyword),
      'lastSearchTime': serializer.toJson<DateTime>(lastSearchTime),
      'count': serializer.toJson<int>(count),
    };
  }

  SearchHistoryData copyWith({
    String? keyword,
    DateTime? lastSearchTime,
    int? count,
  }) => SearchHistoryData(
    keyword: keyword ?? this.keyword,
    lastSearchTime: lastSearchTime ?? this.lastSearchTime,
    count: count ?? this.count,
  );
  SearchHistoryData copyWithCompanion(SearchHistoryCompanion data) {
    return SearchHistoryData(
      keyword: data.keyword.present ? data.keyword.value : this.keyword,
      lastSearchTime: data.lastSearchTime.present
          ? data.lastSearchTime.value
          : this.lastSearchTime,
      count: data.count.present ? data.count.value : this.count,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SearchHistoryData(')
          ..write('keyword: $keyword, ')
          ..write('lastSearchTime: $lastSearchTime, ')
          ..write('count: $count')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(keyword, lastSearchTime, count);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SearchHistoryData &&
          other.keyword == this.keyword &&
          other.lastSearchTime == this.lastSearchTime &&
          other.count == this.count);
}

class SearchHistoryCompanion extends UpdateCompanion<SearchHistoryData> {
  final Value<String> keyword;
  final Value<DateTime> lastSearchTime;
  final Value<int> count;
  final Value<int> rowid;
  const SearchHistoryCompanion({
    this.keyword = const Value.absent(),
    this.lastSearchTime = const Value.absent(),
    this.count = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SearchHistoryCompanion.insert({
    required String keyword,
    required DateTime lastSearchTime,
    this.count = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : keyword = Value(keyword),
       lastSearchTime = Value(lastSearchTime);
  static Insertable<SearchHistoryData> custom({
    Expression<String>? keyword,
    Expression<int>? lastSearchTime,
    Expression<int>? count,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (keyword != null) 'keyword': keyword,
      if (lastSearchTime != null) 'last_search_time': lastSearchTime,
      if (count != null) 'count': count,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SearchHistoryCompanion copyWith({
    Value<String>? keyword,
    Value<DateTime>? lastSearchTime,
    Value<int>? count,
    Value<int>? rowid,
  }) {
    return SearchHistoryCompanion(
      keyword: keyword ?? this.keyword,
      lastSearchTime: lastSearchTime ?? this.lastSearchTime,
      count: count ?? this.count,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (keyword.present) {
      map['keyword'] = Variable<String>(keyword.value);
    }
    if (lastSearchTime.present) {
      map['last_search_time'] = Variable<int>(
        $SearchHistoryTable.$converterlastSearchTime.toSql(
          lastSearchTime.value,
        ),
      );
    }
    if (count.present) {
      map['count'] = Variable<int>(count.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SearchHistoryCompanion(')
          ..write('keyword: $keyword, ')
          ..write('lastSearchTime: $lastSearchTime, ')
          ..write('count: $count, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AppMetadataTable appMetadata = $AppMetadataTable(this);
  late final $BookSourcesTable bookSources = $BookSourcesTable(this);
  late final $BooksTable books = $BooksTable(this);
  late final $BookGroupsTable bookGroups = $BookGroupsTable(this);
  late final $BookGroupMembersTable bookGroupMembers = $BookGroupMembersTable(
    this,
  );
  late final $BookChaptersTable bookChapters = $BookChaptersTable(this);
  late final $BookChapterContentsTable bookChapterContents =
      $BookChapterContentsTable(this);
  late final $BookmarksTable bookmarks = $BookmarksTable(this);
  late final $ReadingProgressTable readingProgress = $ReadingProgressTable(
    this,
  );
  late final $SearchHistoryTable searchHistory = $SearchHistoryTable(this);
  late final Index idxBookSourcesSourceUrl = Index(
    'idx_book_sources_source_url',
    'CREATE INDEX idx_book_sources_source_url ON book_sources (source_url)',
  );
  late final Index idxBookSourcesEnabled = Index(
    'idx_book_sources_enabled',
    'CREATE INDEX idx_book_sources_enabled ON book_sources (enabled)',
  );
  late final Index idxBookSourcesGroup = Index(
    'idx_book_sources_group',
    'CREATE INDEX idx_book_sources_group ON book_sources (source_group)',
  );
  late final Index idxBooksNameAuthor = Index(
    'idx_books_name_author',
    'CREATE UNIQUE INDEX idx_books_name_author ON books (name, author)',
  );
  late final Index idxBooksOrigin = Index(
    'idx_books_origin',
    'CREATE INDEX idx_books_origin ON books (origin)',
  );
  late final Index idxBooksGroupId = Index(
    'idx_books_group_id',
    'CREATE INDEX idx_books_group_id ON books (group_id)',
  );
  late final Index idxBooksLastReadTime = Index(
    'idx_books_last_read_time',
    'CREATE INDEX idx_books_last_read_time ON books (last_read_time)',
  );
  late final Index idxBookGroupsOrder = Index(
    'idx_book_groups_order',
    'CREATE INDEX idx_book_groups_order ON book_groups (group_order)',
  );
  late final Index idxBookGroupsName = Index(
    'idx_book_groups_name',
    'CREATE UNIQUE INDEX idx_book_groups_name ON book_groups (name)',
  );
  late final Index idxBookGroupMembersBookUrl = Index(
    'idx_book_group_members_book_url',
    'CREATE INDEX idx_book_group_members_book_url ON book_group_members (book_url)',
  );
  late final Index idxBookGroupMembersGroupId = Index(
    'idx_book_group_members_group_id',
    'CREATE INDEX idx_book_group_members_group_id ON book_group_members (group_id)',
  );
  late final Index idxBookChaptersBookUrl = Index(
    'idx_book_chapters_book_url',
    'CREATE INDEX idx_book_chapters_book_url ON book_chapters (book_url)',
  );
  late final Index idxBookChaptersBookIndex = Index(
    'idx_book_chapters_book_index',
    'CREATE UNIQUE INDEX idx_book_chapters_book_index ON book_chapters (book_url, chapter_index)',
  );
  late final Index idxBookChaptersChapterUrl = Index(
    'idx_book_chapters_chapter_url',
    'CREATE INDEX idx_book_chapters_chapter_url ON book_chapters (chapter_url)',
  );
  late final Index idxBookChapterContentsBookChapter = Index(
    'idx_book_chapter_contents_book_chapter',
    'CREATE UNIQUE INDEX idx_book_chapter_contents_book_chapter ON book_chapter_contents (book_url, chapter_url)',
  );
  late final Index idxBookChapterContentsBookIndex = Index(
    'idx_book_chapter_contents_book_index',
    'CREATE INDEX idx_book_chapter_contents_book_index ON book_chapter_contents (book_url, chapter_index)',
  );
  late final Index idxBookmarksBookUrl = Index(
    'idx_bookmarks_book_url',
    'CREATE INDEX idx_bookmarks_book_url ON bookmarks (book_url)',
  );
  late final Index idxBookmarksBookChapter = Index(
    'idx_bookmarks_book_chapter',
    'CREATE INDEX idx_bookmarks_book_chapter ON bookmarks (book_url, chapter_index)',
  );
  late final Index idxReadingProgressUpdatedAt = Index(
    'idx_reading_progress_updated_at',
    'CREATE INDEX idx_reading_progress_updated_at ON reading_progress (updated_at)',
  );
  late final Index idxSearchHistoryLastSearchTime = Index(
    'idx_search_history_last_search_time',
    'CREATE INDEX idx_search_history_last_search_time ON search_history (last_search_time)',
  );
  late final AppMetadataDao appMetadataDao = AppMetadataDao(
    this as AppDatabase,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    appMetadata,
    bookSources,
    books,
    bookGroups,
    bookGroupMembers,
    bookChapters,
    bookChapterContents,
    bookmarks,
    readingProgress,
    searchHistory,
    idxBookSourcesSourceUrl,
    idxBookSourcesEnabled,
    idxBookSourcesGroup,
    idxBooksNameAuthor,
    idxBooksOrigin,
    idxBooksGroupId,
    idxBooksLastReadTime,
    idxBookGroupsOrder,
    idxBookGroupsName,
    idxBookGroupMembersBookUrl,
    idxBookGroupMembersGroupId,
    idxBookChaptersBookUrl,
    idxBookChaptersBookIndex,
    idxBookChaptersChapterUrl,
    idxBookChapterContentsBookChapter,
    idxBookChapterContentsBookIndex,
    idxBookmarksBookUrl,
    idxBookmarksBookChapter,
    idxReadingProgressUpdatedAt,
    idxSearchHistoryLastSearchTime,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'books',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('book_group_members', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'book_groups',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('book_group_members', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'books',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('book_chapters', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'books',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('book_chapter_contents', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'books',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('bookmarks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'books',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reading_progress', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$AppMetadataTableCreateCompanionBuilder =
    AppMetadataCompanion Function({
      required String key,
      Value<String?> value,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$AppMetadataTableUpdateCompanionBuilder =
    AppMetadataCompanion Function({
      Value<String> key,
      Value<String?> value,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$AppMetadataTableFilterComposer
    extends Composer<_$AppDatabase, $AppMetadataTable> {
  $$AppMetadataTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$AppMetadataTableOrderingComposer
    extends Composer<_$AppDatabase, $AppMetadataTable> {
  $$AppMetadataTableOrderingComposer({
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppMetadataTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppMetadataTable> {
  $$AppMetadataTableAnnotationComposer({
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

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AppMetadataTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppMetadataTable,
          AppMetadataData,
          $$AppMetadataTableFilterComposer,
          $$AppMetadataTableOrderingComposer,
          $$AppMetadataTableAnnotationComposer,
          $$AppMetadataTableCreateCompanionBuilder,
          $$AppMetadataTableUpdateCompanionBuilder,
          (
            AppMetadataData,
            BaseReferences<_$AppDatabase, $AppMetadataTable, AppMetadataData>,
          ),
          AppMetadataData,
          PrefetchHooks Function()
        > {
  $$AppMetadataTableTableManager(_$AppDatabase db, $AppMetadataTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppMetadataTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppMetadataTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppMetadataTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String?> value = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppMetadataCompanion(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                Value<String?> value = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AppMetadataCompanion.insert(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppMetadataTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppMetadataTable,
      AppMetadataData,
      $$AppMetadataTableFilterComposer,
      $$AppMetadataTableOrderingComposer,
      $$AppMetadataTableAnnotationComposer,
      $$AppMetadataTableCreateCompanionBuilder,
      $$AppMetadataTableUpdateCompanionBuilder,
      (
        AppMetadataData,
        BaseReferences<_$AppDatabase, $AppMetadataTable, AppMetadataData>,
      ),
      AppMetadataData,
      PrefetchHooks Function()
    >;
typedef $$BookSourcesTableCreateCompanionBuilder =
    BookSourcesCompanion Function({
      Value<int> id,
      required String sourceUrl,
      required String name,
      Value<String?> sourceGroup,
      Value<int> sourceType,
      Value<bool> enabled,
      Value<int> sourceOrder,
      Value<String?> loginUrl,
      Value<String?> header,
      Value<String?> variableComment,
      Value<String?> searchUrl,
      Value<Map<String, Object?>?> ruleSearch,
      Value<Map<String, Object?>?> ruleBookInfo,
      Value<Map<String, Object?>?> ruleToc,
      Value<Map<String, Object?>?> ruleContent,
      Value<String?> exploreUrl,
      Value<bool> enabledExplore,
      Value<int> customOrder,
      required DateTime lastUpdateTime,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$BookSourcesTableUpdateCompanionBuilder =
    BookSourcesCompanion Function({
      Value<int> id,
      Value<String> sourceUrl,
      Value<String> name,
      Value<String?> sourceGroup,
      Value<int> sourceType,
      Value<bool> enabled,
      Value<int> sourceOrder,
      Value<String?> loginUrl,
      Value<String?> header,
      Value<String?> variableComment,
      Value<String?> searchUrl,
      Value<Map<String, Object?>?> ruleSearch,
      Value<Map<String, Object?>?> ruleBookInfo,
      Value<Map<String, Object?>?> ruleToc,
      Value<Map<String, Object?>?> ruleContent,
      Value<String?> exploreUrl,
      Value<bool> enabledExplore,
      Value<int> customOrder,
      Value<DateTime> lastUpdateTime,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$BookSourcesTableFilterComposer
    extends Composer<_$AppDatabase, $BookSourcesTable> {
  $$BookSourcesTableFilterComposer({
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

  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceGroup => $composableBuilder(
    column: $table.sourceGroup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<bool, bool, int> get enabled =>
      $composableBuilder(
        column: $table.enabled,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get sourceOrder => $composableBuilder(
    column: $table.sourceOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loginUrl => $composableBuilder(
    column: $table.loginUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get header => $composableBuilder(
    column: $table.header,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get variableComment => $composableBuilder(
    column: $table.variableComment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get searchUrl => $composableBuilder(
    column: $table.searchUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, Object?>?,
    Map<String, Object>?,
    String
  >
  get ruleSearch => $composableBuilder(
    column: $table.ruleSearch,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, Object?>?,
    Map<String, Object>?,
    String
  >
  get ruleBookInfo => $composableBuilder(
    column: $table.ruleBookInfo,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, Object?>?,
    Map<String, Object>?,
    String
  >
  get ruleToc => $composableBuilder(
    column: $table.ruleToc,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, Object?>?,
    Map<String, Object>?,
    String
  >
  get ruleContent => $composableBuilder(
    column: $table.ruleContent,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get exploreUrl => $composableBuilder(
    column: $table.exploreUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<bool, bool, int> get enabledExplore =>
      $composableBuilder(
        column: $table.enabledExplore,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get customOrder => $composableBuilder(
    column: $table.customOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get lastUpdateTime =>
      $composableBuilder(
        column: $table.lastUpdateTime,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$BookSourcesTableOrderingComposer
    extends Composer<_$AppDatabase, $BookSourcesTable> {
  $$BookSourcesTableOrderingComposer({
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

  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceGroup => $composableBuilder(
    column: $table.sourceGroup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sourceOrder => $composableBuilder(
    column: $table.sourceOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loginUrl => $composableBuilder(
    column: $table.loginUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get header => $composableBuilder(
    column: $table.header,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variableComment => $composableBuilder(
    column: $table.variableComment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get searchUrl => $composableBuilder(
    column: $table.searchUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruleSearch => $composableBuilder(
    column: $table.ruleSearch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruleBookInfo => $composableBuilder(
    column: $table.ruleBookInfo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruleToc => $composableBuilder(
    column: $table.ruleToc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruleContent => $composableBuilder(
    column: $table.ruleContent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exploreUrl => $composableBuilder(
    column: $table.exploreUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get enabledExplore => $composableBuilder(
    column: $table.enabledExplore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get customOrder => $composableBuilder(
    column: $table.customOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastUpdateTime => $composableBuilder(
    column: $table.lastUpdateTime,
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
}

class $$BookSourcesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookSourcesTable> {
  $$BookSourcesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get sourceGroup => $composableBuilder(
    column: $table.sourceGroup,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<bool, int> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<int> get sourceOrder => $composableBuilder(
    column: $table.sourceOrder,
    builder: (column) => column,
  );

  GeneratedColumn<String> get loginUrl =>
      $composableBuilder(column: $table.loginUrl, builder: (column) => column);

  GeneratedColumn<String> get header =>
      $composableBuilder(column: $table.header, builder: (column) => column);

  GeneratedColumn<String> get variableComment => $composableBuilder(
    column: $table.variableComment,
    builder: (column) => column,
  );

  GeneratedColumn<String> get searchUrl =>
      $composableBuilder(column: $table.searchUrl, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, Object?>?, String>
  get ruleSearch => $composableBuilder(
    column: $table.ruleSearch,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Map<String, Object?>?, String>
  get ruleBookInfo => $composableBuilder(
    column: $table.ruleBookInfo,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Map<String, Object?>?, String> get ruleToc =>
      $composableBuilder(column: $table.ruleToc, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, Object?>?, String>
  get ruleContent => $composableBuilder(
    column: $table.ruleContent,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exploreUrl => $composableBuilder(
    column: $table.exploreUrl,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<bool, int> get enabledExplore =>
      $composableBuilder(
        column: $table.enabledExplore,
        builder: (column) => column,
      );

  GeneratedColumn<int> get customOrder => $composableBuilder(
    column: $table.customOrder,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get lastUpdateTime =>
      $composableBuilder(
        column: $table.lastUpdateTime,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$BookSourcesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BookSourcesTable,
          BookSource,
          $$BookSourcesTableFilterComposer,
          $$BookSourcesTableOrderingComposer,
          $$BookSourcesTableAnnotationComposer,
          $$BookSourcesTableCreateCompanionBuilder,
          $$BookSourcesTableUpdateCompanionBuilder,
          (
            BookSource,
            BaseReferences<_$AppDatabase, $BookSourcesTable, BookSource>,
          ),
          BookSource,
          PrefetchHooks Function()
        > {
  $$BookSourcesTableTableManager(_$AppDatabase db, $BookSourcesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookSourcesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookSourcesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookSourcesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> sourceUrl = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> sourceGroup = const Value.absent(),
                Value<int> sourceType = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int> sourceOrder = const Value.absent(),
                Value<String?> loginUrl = const Value.absent(),
                Value<String?> header = const Value.absent(),
                Value<String?> variableComment = const Value.absent(),
                Value<String?> searchUrl = const Value.absent(),
                Value<Map<String, Object?>?> ruleSearch = const Value.absent(),
                Value<Map<String, Object?>?> ruleBookInfo =
                    const Value.absent(),
                Value<Map<String, Object?>?> ruleToc = const Value.absent(),
                Value<Map<String, Object?>?> ruleContent = const Value.absent(),
                Value<String?> exploreUrl = const Value.absent(),
                Value<bool> enabledExplore = const Value.absent(),
                Value<int> customOrder = const Value.absent(),
                Value<DateTime> lastUpdateTime = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => BookSourcesCompanion(
                id: id,
                sourceUrl: sourceUrl,
                name: name,
                sourceGroup: sourceGroup,
                sourceType: sourceType,
                enabled: enabled,
                sourceOrder: sourceOrder,
                loginUrl: loginUrl,
                header: header,
                variableComment: variableComment,
                searchUrl: searchUrl,
                ruleSearch: ruleSearch,
                ruleBookInfo: ruleBookInfo,
                ruleToc: ruleToc,
                ruleContent: ruleContent,
                exploreUrl: exploreUrl,
                enabledExplore: enabledExplore,
                customOrder: customOrder,
                lastUpdateTime: lastUpdateTime,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String sourceUrl,
                required String name,
                Value<String?> sourceGroup = const Value.absent(),
                Value<int> sourceType = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int> sourceOrder = const Value.absent(),
                Value<String?> loginUrl = const Value.absent(),
                Value<String?> header = const Value.absent(),
                Value<String?> variableComment = const Value.absent(),
                Value<String?> searchUrl = const Value.absent(),
                Value<Map<String, Object?>?> ruleSearch = const Value.absent(),
                Value<Map<String, Object?>?> ruleBookInfo =
                    const Value.absent(),
                Value<Map<String, Object?>?> ruleToc = const Value.absent(),
                Value<Map<String, Object?>?> ruleContent = const Value.absent(),
                Value<String?> exploreUrl = const Value.absent(),
                Value<bool> enabledExplore = const Value.absent(),
                Value<int> customOrder = const Value.absent(),
                required DateTime lastUpdateTime,
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => BookSourcesCompanion.insert(
                id: id,
                sourceUrl: sourceUrl,
                name: name,
                sourceGroup: sourceGroup,
                sourceType: sourceType,
                enabled: enabled,
                sourceOrder: sourceOrder,
                loginUrl: loginUrl,
                header: header,
                variableComment: variableComment,
                searchUrl: searchUrl,
                ruleSearch: ruleSearch,
                ruleBookInfo: ruleBookInfo,
                ruleToc: ruleToc,
                ruleContent: ruleContent,
                exploreUrl: exploreUrl,
                enabledExplore: enabledExplore,
                customOrder: customOrder,
                lastUpdateTime: lastUpdateTime,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BookSourcesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BookSourcesTable,
      BookSource,
      $$BookSourcesTableFilterComposer,
      $$BookSourcesTableOrderingComposer,
      $$BookSourcesTableAnnotationComposer,
      $$BookSourcesTableCreateCompanionBuilder,
      $$BookSourcesTableUpdateCompanionBuilder,
      (
        BookSource,
        BaseReferences<_$AppDatabase, $BookSourcesTable, BookSource>,
      ),
      BookSource,
      PrefetchHooks Function()
    >;
typedef $$BooksTableCreateCompanionBuilder =
    BooksCompanion Function({
      required String bookUrl,
      Value<String> tocUrl,
      Value<String> origin,
      Value<String> originName,
      Value<String> name,
      Value<String> author,
      Value<String?> kind,
      Value<String?> coverUrl,
      Value<String?> intro,
      Value<String?> latestChapterTitle,
      required DateTime latestChapterTime,
      Value<int> totalChapterNum,
      Value<String?> durChapterTitle,
      Value<int> durChapterIndex,
      Value<int> durChapterPos,
      required DateTime lastCheckTime,
      required DateTime lastReadTime,
      Value<bool> canUpdate,
      Value<int> bookOrder,
      Value<int> type,
      Value<BigInt?> groupId,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$BooksTableUpdateCompanionBuilder =
    BooksCompanion Function({
      Value<String> bookUrl,
      Value<String> tocUrl,
      Value<String> origin,
      Value<String> originName,
      Value<String> name,
      Value<String> author,
      Value<String?> kind,
      Value<String?> coverUrl,
      Value<String?> intro,
      Value<String?> latestChapterTitle,
      Value<DateTime> latestChapterTime,
      Value<int> totalChapterNum,
      Value<String?> durChapterTitle,
      Value<int> durChapterIndex,
      Value<int> durChapterPos,
      Value<DateTime> lastCheckTime,
      Value<DateTime> lastReadTime,
      Value<bool> canUpdate,
      Value<int> bookOrder,
      Value<int> type,
      Value<BigInt?> groupId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$BooksTableReferences
    extends BaseReferences<_$AppDatabase, $BooksTable, Book> {
  $$BooksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$BookGroupMembersTable, List<BookGroupMember>>
  _bookGroupMembersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.bookGroupMembers,
    aliasName: 'books__book_url__book_group_members__book_url',
  );

  $$BookGroupMembersTableProcessedTableManager get bookGroupMembersRefs {
    final manager =
        $$BookGroupMembersTableTableManager($_db, $_db.bookGroupMembers).filter(
          (f) => f.bookUrl.bookUrl.sqlEquals($_itemColumn<String>('book_url')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _bookGroupMembersRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BookChaptersTable, List<BookChapter>>
  _bookChaptersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.bookChapters,
    aliasName: 'books__book_url__book_chapters__book_url',
  );

  $$BookChaptersTableProcessedTableManager get bookChaptersRefs {
    final manager = $$BookChaptersTableTableManager($_db, $_db.bookChapters)
        .filter(
          (f) => f.bookUrl.bookUrl.sqlEquals($_itemColumn<String>('book_url')!),
        );

    final cache = $_typedResult.readTableOrNull(_bookChaptersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $BookChapterContentsTable,
    List<BookChapterContent>
  >
  _bookChapterContentsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.bookChapterContents,
        aliasName: 'books__book_url__book_chapter_contents__book_url',
      );

  $$BookChapterContentsTableProcessedTableManager get bookChapterContentsRefs {
    final manager =
        $$BookChapterContentsTableTableManager(
          $_db,
          $_db.bookChapterContents,
        ).filter(
          (f) => f.bookUrl.bookUrl.sqlEquals($_itemColumn<String>('book_url')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _bookChapterContentsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BookmarksTable, List<Bookmark>>
  _bookmarksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.bookmarks,
    aliasName: 'books__book_url__bookmarks__book_url',
  );

  $$BookmarksTableProcessedTableManager get bookmarksRefs {
    final manager = $$BookmarksTableTableManager($_db, $_db.bookmarks).filter(
      (f) => f.bookUrl.bookUrl.sqlEquals($_itemColumn<String>('book_url')!),
    );

    final cache = $_typedResult.readTableOrNull(_bookmarksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ReadingProgressTable, List<ReadingProgressData>>
  _readingProgressRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.readingProgress,
    aliasName: 'books__book_url__reading_progress__book_url',
  );

  $$ReadingProgressTableProcessedTableManager get readingProgressRefs {
    final manager =
        $$ReadingProgressTableTableManager($_db, $_db.readingProgress).filter(
          (f) => f.bookUrl.bookUrl.sqlEquals($_itemColumn<String>('book_url')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _readingProgressRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BooksTableFilterComposer extends Composer<_$AppDatabase, $BooksTable> {
  $$BooksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookUrl => $composableBuilder(
    column: $table.bookUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tocUrl => $composableBuilder(
    column: $table.tocUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originName => $composableBuilder(
    column: $table.originName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverUrl => $composableBuilder(
    column: $table.coverUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get intro => $composableBuilder(
    column: $table.intro,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get latestChapterTitle => $composableBuilder(
    column: $table.latestChapterTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int>
  get latestChapterTime => $composableBuilder(
    column: $table.latestChapterTime,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get totalChapterNum => $composableBuilder(
    column: $table.totalChapterNum,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get durChapterTitle => $composableBuilder(
    column: $table.durChapterTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durChapterIndex => $composableBuilder(
    column: $table.durChapterIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durChapterPos => $composableBuilder(
    column: $table.durChapterPos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get lastCheckTime =>
      $composableBuilder(
        column: $table.lastCheckTime,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get lastReadTime =>
      $composableBuilder(
        column: $table.lastReadTime,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<bool, bool, int> get canUpdate =>
      $composableBuilder(
        column: $table.canUpdate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get bookOrder => $composableBuilder(
    column: $table.bookOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<BigInt> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  Expression<bool> bookGroupMembersRefs(
    Expression<bool> Function($$BookGroupMembersTableFilterComposer f) f,
  ) {
    final $$BookGroupMembersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookUrl,
      referencedTable: $db.bookGroupMembers,
      getReferencedColumn: (t) => t.bookUrl,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookGroupMembersTableFilterComposer(
            $db: $db,
            $table: $db.bookGroupMembers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> bookChaptersRefs(
    Expression<bool> Function($$BookChaptersTableFilterComposer f) f,
  ) {
    final $$BookChaptersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookUrl,
      referencedTable: $db.bookChapters,
      getReferencedColumn: (t) => t.bookUrl,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookChaptersTableFilterComposer(
            $db: $db,
            $table: $db.bookChapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> bookChapterContentsRefs(
    Expression<bool> Function($$BookChapterContentsTableFilterComposer f) f,
  ) {
    final $$BookChapterContentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookUrl,
      referencedTable: $db.bookChapterContents,
      getReferencedColumn: (t) => t.bookUrl,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookChapterContentsTableFilterComposer(
            $db: $db,
            $table: $db.bookChapterContents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> bookmarksRefs(
    Expression<bool> Function($$BookmarksTableFilterComposer f) f,
  ) {
    final $$BookmarksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookUrl,
      referencedTable: $db.bookmarks,
      getReferencedColumn: (t) => t.bookUrl,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookmarksTableFilterComposer(
            $db: $db,
            $table: $db.bookmarks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> readingProgressRefs(
    Expression<bool> Function($$ReadingProgressTableFilterComposer f) f,
  ) {
    final $$ReadingProgressTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookUrl,
      referencedTable: $db.readingProgress,
      getReferencedColumn: (t) => t.bookUrl,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReadingProgressTableFilterComposer(
            $db: $db,
            $table: $db.readingProgress,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BooksTableOrderingComposer
    extends Composer<_$AppDatabase, $BooksTable> {
  $$BooksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookUrl => $composableBuilder(
    column: $table.bookUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tocUrl => $composableBuilder(
    column: $table.tocUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originName => $composableBuilder(
    column: $table.originName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverUrl => $composableBuilder(
    column: $table.coverUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get intro => $composableBuilder(
    column: $table.intro,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get latestChapterTitle => $composableBuilder(
    column: $table.latestChapterTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get latestChapterTime => $composableBuilder(
    column: $table.latestChapterTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalChapterNum => $composableBuilder(
    column: $table.totalChapterNum,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get durChapterTitle => $composableBuilder(
    column: $table.durChapterTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durChapterIndex => $composableBuilder(
    column: $table.durChapterIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durChapterPos => $composableBuilder(
    column: $table.durChapterPos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastCheckTime => $composableBuilder(
    column: $table.lastCheckTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastReadTime => $composableBuilder(
    column: $table.lastReadTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get canUpdate => $composableBuilder(
    column: $table.canUpdate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bookOrder => $composableBuilder(
    column: $table.bookOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<BigInt> get groupId => $composableBuilder(
    column: $table.groupId,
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
}

class $$BooksTableAnnotationComposer
    extends Composer<_$AppDatabase, $BooksTable> {
  $$BooksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookUrl =>
      $composableBuilder(column: $table.bookUrl, builder: (column) => column);

  GeneratedColumn<String> get tocUrl =>
      $composableBuilder(column: $table.tocUrl, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get originName => $composableBuilder(
    column: $table.originName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get coverUrl =>
      $composableBuilder(column: $table.coverUrl, builder: (column) => column);

  GeneratedColumn<String> get intro =>
      $composableBuilder(column: $table.intro, builder: (column) => column);

  GeneratedColumn<String> get latestChapterTitle => $composableBuilder(
    column: $table.latestChapterTitle,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get latestChapterTime =>
      $composableBuilder(
        column: $table.latestChapterTime,
        builder: (column) => column,
      );

  GeneratedColumn<int> get totalChapterNum => $composableBuilder(
    column: $table.totalChapterNum,
    builder: (column) => column,
  );

  GeneratedColumn<String> get durChapterTitle => $composableBuilder(
    column: $table.durChapterTitle,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durChapterIndex => $composableBuilder(
    column: $table.durChapterIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durChapterPos => $composableBuilder(
    column: $table.durChapterPos,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get lastCheckTime =>
      $composableBuilder(
        column: $table.lastCheckTime,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DateTime, int> get lastReadTime =>
      $composableBuilder(
        column: $table.lastReadTime,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<bool, int> get canUpdate =>
      $composableBuilder(column: $table.canUpdate, builder: (column) => column);

  GeneratedColumn<int> get bookOrder =>
      $composableBuilder(column: $table.bookOrder, builder: (column) => column);

  GeneratedColumn<int> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<BigInt> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> bookGroupMembersRefs<T extends Object>(
    Expression<T> Function($$BookGroupMembersTableAnnotationComposer a) f,
  ) {
    final $$BookGroupMembersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookUrl,
      referencedTable: $db.bookGroupMembers,
      getReferencedColumn: (t) => t.bookUrl,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookGroupMembersTableAnnotationComposer(
            $db: $db,
            $table: $db.bookGroupMembers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> bookChaptersRefs<T extends Object>(
    Expression<T> Function($$BookChaptersTableAnnotationComposer a) f,
  ) {
    final $$BookChaptersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookUrl,
      referencedTable: $db.bookChapters,
      getReferencedColumn: (t) => t.bookUrl,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookChaptersTableAnnotationComposer(
            $db: $db,
            $table: $db.bookChapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> bookChapterContentsRefs<T extends Object>(
    Expression<T> Function($$BookChapterContentsTableAnnotationComposer a) f,
  ) {
    final $$BookChapterContentsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.bookUrl,
          referencedTable: $db.bookChapterContents,
          getReferencedColumn: (t) => t.bookUrl,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BookChapterContentsTableAnnotationComposer(
                $db: $db,
                $table: $db.bookChapterContents,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> bookmarksRefs<T extends Object>(
    Expression<T> Function($$BookmarksTableAnnotationComposer a) f,
  ) {
    final $$BookmarksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookUrl,
      referencedTable: $db.bookmarks,
      getReferencedColumn: (t) => t.bookUrl,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookmarksTableAnnotationComposer(
            $db: $db,
            $table: $db.bookmarks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> readingProgressRefs<T extends Object>(
    Expression<T> Function($$ReadingProgressTableAnnotationComposer a) f,
  ) {
    final $$ReadingProgressTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookUrl,
      referencedTable: $db.readingProgress,
      getReferencedColumn: (t) => t.bookUrl,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReadingProgressTableAnnotationComposer(
            $db: $db,
            $table: $db.readingProgress,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BooksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BooksTable,
          Book,
          $$BooksTableFilterComposer,
          $$BooksTableOrderingComposer,
          $$BooksTableAnnotationComposer,
          $$BooksTableCreateCompanionBuilder,
          $$BooksTableUpdateCompanionBuilder,
          (Book, $$BooksTableReferences),
          Book,
          PrefetchHooks Function({
            bool bookGroupMembersRefs,
            bool bookChaptersRefs,
            bool bookChapterContentsRefs,
            bool bookmarksRefs,
            bool readingProgressRefs,
          })
        > {
  $$BooksTableTableManager(_$AppDatabase db, $BooksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BooksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BooksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BooksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bookUrl = const Value.absent(),
                Value<String> tocUrl = const Value.absent(),
                Value<String> origin = const Value.absent(),
                Value<String> originName = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> author = const Value.absent(),
                Value<String?> kind = const Value.absent(),
                Value<String?> coverUrl = const Value.absent(),
                Value<String?> intro = const Value.absent(),
                Value<String?> latestChapterTitle = const Value.absent(),
                Value<DateTime> latestChapterTime = const Value.absent(),
                Value<int> totalChapterNum = const Value.absent(),
                Value<String?> durChapterTitle = const Value.absent(),
                Value<int> durChapterIndex = const Value.absent(),
                Value<int> durChapterPos = const Value.absent(),
                Value<DateTime> lastCheckTime = const Value.absent(),
                Value<DateTime> lastReadTime = const Value.absent(),
                Value<bool> canUpdate = const Value.absent(),
                Value<int> bookOrder = const Value.absent(),
                Value<int> type = const Value.absent(),
                Value<BigInt?> groupId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BooksCompanion(
                bookUrl: bookUrl,
                tocUrl: tocUrl,
                origin: origin,
                originName: originName,
                name: name,
                author: author,
                kind: kind,
                coverUrl: coverUrl,
                intro: intro,
                latestChapterTitle: latestChapterTitle,
                latestChapterTime: latestChapterTime,
                totalChapterNum: totalChapterNum,
                durChapterTitle: durChapterTitle,
                durChapterIndex: durChapterIndex,
                durChapterPos: durChapterPos,
                lastCheckTime: lastCheckTime,
                lastReadTime: lastReadTime,
                canUpdate: canUpdate,
                bookOrder: bookOrder,
                type: type,
                groupId: groupId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookUrl,
                Value<String> tocUrl = const Value.absent(),
                Value<String> origin = const Value.absent(),
                Value<String> originName = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> author = const Value.absent(),
                Value<String?> kind = const Value.absent(),
                Value<String?> coverUrl = const Value.absent(),
                Value<String?> intro = const Value.absent(),
                Value<String?> latestChapterTitle = const Value.absent(),
                required DateTime latestChapterTime,
                Value<int> totalChapterNum = const Value.absent(),
                Value<String?> durChapterTitle = const Value.absent(),
                Value<int> durChapterIndex = const Value.absent(),
                Value<int> durChapterPos = const Value.absent(),
                required DateTime lastCheckTime,
                required DateTime lastReadTime,
                Value<bool> canUpdate = const Value.absent(),
                Value<int> bookOrder = const Value.absent(),
                Value<int> type = const Value.absent(),
                Value<BigInt?> groupId = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => BooksCompanion.insert(
                bookUrl: bookUrl,
                tocUrl: tocUrl,
                origin: origin,
                originName: originName,
                name: name,
                author: author,
                kind: kind,
                coverUrl: coverUrl,
                intro: intro,
                latestChapterTitle: latestChapterTitle,
                latestChapterTime: latestChapterTime,
                totalChapterNum: totalChapterNum,
                durChapterTitle: durChapterTitle,
                durChapterIndex: durChapterIndex,
                durChapterPos: durChapterPos,
                lastCheckTime: lastCheckTime,
                lastReadTime: lastReadTime,
                canUpdate: canUpdate,
                bookOrder: bookOrder,
                type: type,
                groupId: groupId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$BooksTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                bookGroupMembersRefs = false,
                bookChaptersRefs = false,
                bookChapterContentsRefs = false,
                bookmarksRefs = false,
                readingProgressRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (bookGroupMembersRefs) db.bookGroupMembers,
                    if (bookChaptersRefs) db.bookChapters,
                    if (bookChapterContentsRefs) db.bookChapterContents,
                    if (bookmarksRefs) db.bookmarks,
                    if (readingProgressRefs) db.readingProgress,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (bookGroupMembersRefs)
                        await $_getPrefetchedData<
                          Book,
                          $BooksTable,
                          BookGroupMember
                        >(
                          currentTable: table,
                          referencedTable: $$BooksTableReferences
                              ._bookGroupMembersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BooksTableReferences(
                                db,
                                table,
                                p0,
                              ).bookGroupMembersRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.bookUrl == item.bookUrl,
                              ),
                          typedResults: items,
                        ),
                      if (bookChaptersRefs)
                        await $_getPrefetchedData<
                          Book,
                          $BooksTable,
                          BookChapter
                        >(
                          currentTable: table,
                          referencedTable: $$BooksTableReferences
                              ._bookChaptersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BooksTableReferences(
                                db,
                                table,
                                p0,
                              ).bookChaptersRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.bookUrl == item.bookUrl,
                              ),
                          typedResults: items,
                        ),
                      if (bookChapterContentsRefs)
                        await $_getPrefetchedData<
                          Book,
                          $BooksTable,
                          BookChapterContent
                        >(
                          currentTable: table,
                          referencedTable: $$BooksTableReferences
                              ._bookChapterContentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BooksTableReferences(
                                db,
                                table,
                                p0,
                              ).bookChapterContentsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.bookUrl == item.bookUrl,
                              ),
                          typedResults: items,
                        ),
                      if (bookmarksRefs)
                        await $_getPrefetchedData<Book, $BooksTable, Bookmark>(
                          currentTable: table,
                          referencedTable: $$BooksTableReferences
                              ._bookmarksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BooksTableReferences(
                                db,
                                table,
                                p0,
                              ).bookmarksRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.bookUrl == item.bookUrl,
                              ),
                          typedResults: items,
                        ),
                      if (readingProgressRefs)
                        await $_getPrefetchedData<
                          Book,
                          $BooksTable,
                          ReadingProgressData
                        >(
                          currentTable: table,
                          referencedTable: $$BooksTableReferences
                              ._readingProgressRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BooksTableReferences(
                                db,
                                table,
                                p0,
                              ).readingProgressRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.bookUrl == item.bookUrl,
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

typedef $$BooksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BooksTable,
      Book,
      $$BooksTableFilterComposer,
      $$BooksTableOrderingComposer,
      $$BooksTableAnnotationComposer,
      $$BooksTableCreateCompanionBuilder,
      $$BooksTableUpdateCompanionBuilder,
      (Book, $$BooksTableReferences),
      Book,
      PrefetchHooks Function({
        bool bookGroupMembersRefs,
        bool bookChaptersRefs,
        bool bookChapterContentsRefs,
        bool bookmarksRefs,
        bool readingProgressRefs,
      })
    >;
typedef $$BookGroupsTableCreateCompanionBuilder =
    BookGroupsCompanion Function({
      Value<BigInt> id,
      required String name,
      Value<String?> cover,
      Value<int> groupOrder,
      Value<bool> enableRefresh,
      Value<bool> show,
      Value<int> bookSort,
      Value<bool> onlyUpdateRead,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$BookGroupsTableUpdateCompanionBuilder =
    BookGroupsCompanion Function({
      Value<BigInt> id,
      Value<String> name,
      Value<String?> cover,
      Value<int> groupOrder,
      Value<bool> enableRefresh,
      Value<bool> show,
      Value<int> bookSort,
      Value<bool> onlyUpdateRead,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$BookGroupsTableReferences
    extends BaseReferences<_$AppDatabase, $BookGroupsTable, BookGroup> {
  $$BookGroupsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$BookGroupMembersTable, List<BookGroupMember>>
  _bookGroupMembersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.bookGroupMembers,
    aliasName: 'book_groups__id__book_group_members__group_id',
  );

  $$BookGroupMembersTableProcessedTableManager get bookGroupMembersRefs {
    final manager = $$BookGroupMembersTableTableManager(
      $_db,
      $_db.bookGroupMembers,
    ).filter((f) => f.groupId.id.sqlEquals($_itemColumn<BigInt>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _bookGroupMembersRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BookGroupsTableFilterComposer
    extends Composer<_$AppDatabase, $BookGroupsTable> {
  $$BookGroupsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<BigInt> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cover => $composableBuilder(
    column: $table.cover,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get groupOrder => $composableBuilder(
    column: $table.groupOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<bool, bool, int> get enableRefresh =>
      $composableBuilder(
        column: $table.enableRefresh,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<bool, bool, int> get show =>
      $composableBuilder(
        column: $table.show,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get bookSort => $composableBuilder(
    column: $table.bookSort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<bool, bool, int> get onlyUpdateRead =>
      $composableBuilder(
        column: $table.onlyUpdateRead,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  Expression<bool> bookGroupMembersRefs(
    Expression<bool> Function($$BookGroupMembersTableFilterComposer f) f,
  ) {
    final $$BookGroupMembersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bookGroupMembers,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookGroupMembersTableFilterComposer(
            $db: $db,
            $table: $db.bookGroupMembers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BookGroupsTableOrderingComposer
    extends Composer<_$AppDatabase, $BookGroupsTable> {
  $$BookGroupsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<BigInt> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cover => $composableBuilder(
    column: $table.cover,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get groupOrder => $composableBuilder(
    column: $table.groupOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get enableRefresh => $composableBuilder(
    column: $table.enableRefresh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get show => $composableBuilder(
    column: $table.show,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bookSort => $composableBuilder(
    column: $table.bookSort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get onlyUpdateRead => $composableBuilder(
    column: $table.onlyUpdateRead,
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
}

class $$BookGroupsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookGroupsTable> {
  $$BookGroupsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<BigInt> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get cover =>
      $composableBuilder(column: $table.cover, builder: (column) => column);

  GeneratedColumn<int> get groupOrder => $composableBuilder(
    column: $table.groupOrder,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<bool, int> get enableRefresh =>
      $composableBuilder(
        column: $table.enableRefresh,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<bool, int> get show =>
      $composableBuilder(column: $table.show, builder: (column) => column);

  GeneratedColumn<int> get bookSort =>
      $composableBuilder(column: $table.bookSort, builder: (column) => column);

  GeneratedColumnWithTypeConverter<bool, int> get onlyUpdateRead =>
      $composableBuilder(
        column: $table.onlyUpdateRead,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> bookGroupMembersRefs<T extends Object>(
    Expression<T> Function($$BookGroupMembersTableAnnotationComposer a) f,
  ) {
    final $$BookGroupMembersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bookGroupMembers,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookGroupMembersTableAnnotationComposer(
            $db: $db,
            $table: $db.bookGroupMembers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BookGroupsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BookGroupsTable,
          BookGroup,
          $$BookGroupsTableFilterComposer,
          $$BookGroupsTableOrderingComposer,
          $$BookGroupsTableAnnotationComposer,
          $$BookGroupsTableCreateCompanionBuilder,
          $$BookGroupsTableUpdateCompanionBuilder,
          (BookGroup, $$BookGroupsTableReferences),
          BookGroup,
          PrefetchHooks Function({bool bookGroupMembersRefs})
        > {
  $$BookGroupsTableTableManager(_$AppDatabase db, $BookGroupsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookGroupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookGroupsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookGroupsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<BigInt> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> cover = const Value.absent(),
                Value<int> groupOrder = const Value.absent(),
                Value<bool> enableRefresh = const Value.absent(),
                Value<bool> show = const Value.absent(),
                Value<int> bookSort = const Value.absent(),
                Value<bool> onlyUpdateRead = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => BookGroupsCompanion(
                id: id,
                name: name,
                cover: cover,
                groupOrder: groupOrder,
                enableRefresh: enableRefresh,
                show: show,
                bookSort: bookSort,
                onlyUpdateRead: onlyUpdateRead,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<BigInt> id = const Value.absent(),
                required String name,
                Value<String?> cover = const Value.absent(),
                Value<int> groupOrder = const Value.absent(),
                Value<bool> enableRefresh = const Value.absent(),
                Value<bool> show = const Value.absent(),
                Value<int> bookSort = const Value.absent(),
                Value<bool> onlyUpdateRead = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => BookGroupsCompanion.insert(
                id: id,
                name: name,
                cover: cover,
                groupOrder: groupOrder,
                enableRefresh: enableRefresh,
                show: show,
                bookSort: bookSort,
                onlyUpdateRead: onlyUpdateRead,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$BookGroupsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({bookGroupMembersRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (bookGroupMembersRefs) db.bookGroupMembers,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (bookGroupMembersRefs)
                    await $_getPrefetchedData<
                      BookGroup,
                      $BookGroupsTable,
                      BookGroupMember
                    >(
                      currentTable: table,
                      referencedTable: $$BookGroupsTableReferences
                          ._bookGroupMembersRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$BookGroupsTableReferences(
                            db,
                            table,
                            p0,
                          ).bookGroupMembersRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.groupId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$BookGroupsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BookGroupsTable,
      BookGroup,
      $$BookGroupsTableFilterComposer,
      $$BookGroupsTableOrderingComposer,
      $$BookGroupsTableAnnotationComposer,
      $$BookGroupsTableCreateCompanionBuilder,
      $$BookGroupsTableUpdateCompanionBuilder,
      (BookGroup, $$BookGroupsTableReferences),
      BookGroup,
      PrefetchHooks Function({bool bookGroupMembersRefs})
    >;
typedef $$BookGroupMembersTableCreateCompanionBuilder =
    BookGroupMembersCompanion Function({
      required String bookUrl,
      required BigInt groupId,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$BookGroupMembersTableUpdateCompanionBuilder =
    BookGroupMembersCompanion Function({
      Value<String> bookUrl,
      Value<BigInt> groupId,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$BookGroupMembersTableReferences
    extends
        BaseReferences<_$AppDatabase, $BookGroupMembersTable, BookGroupMember> {
  $$BookGroupMembersTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BooksTable _bookUrlTable(_$AppDatabase db) =>
      db.books.createAlias('book_group_members__book_url__books__book_url');

  $$BooksTableProcessedTableManager get bookUrl {
    final $_column = $_itemColumn<String>('book_url')!;

    final manager = $$BooksTableTableManager(
      $_db,
      $_db.books,
    ).filter((f) => f.bookUrl.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookUrlTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $BookGroupsTable _groupIdTable(_$AppDatabase db) => db.bookGroups
      .createAlias('book_group_members__group_id__book_groups__id');

  $$BookGroupsTableProcessedTableManager get groupId {
    final $_column = $_itemColumn<BigInt>('group_id')!;

    final manager = $$BookGroupsTableTableManager(
      $_db,
      $_db.bookGroups,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_groupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BookGroupMembersTableFilterComposer
    extends Composer<_$AppDatabase, $BookGroupMembersTable> {
  $$BookGroupMembersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$BooksTableFilterComposer get bookUrl {
    final $$BooksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookUrl,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.bookUrl,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableFilterComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BookGroupsTableFilterComposer get groupId {
    final $$BookGroupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.bookGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookGroupsTableFilterComposer(
            $db: $db,
            $table: $db.bookGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookGroupMembersTableOrderingComposer
    extends Composer<_$AppDatabase, $BookGroupMembersTable> {
  $$BookGroupMembersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BooksTableOrderingComposer get bookUrl {
    final $$BooksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookUrl,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.bookUrl,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableOrderingComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BookGroupsTableOrderingComposer get groupId {
    final $$BookGroupsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.bookGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookGroupsTableOrderingComposer(
            $db: $db,
            $table: $db.bookGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookGroupMembersTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookGroupMembersTable> {
  $$BookGroupMembersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$BooksTableAnnotationComposer get bookUrl {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookUrl,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.bookUrl,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableAnnotationComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BookGroupsTableAnnotationComposer get groupId {
    final $$BookGroupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.bookGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookGroupsTableAnnotationComposer(
            $db: $db,
            $table: $db.bookGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookGroupMembersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BookGroupMembersTable,
          BookGroupMember,
          $$BookGroupMembersTableFilterComposer,
          $$BookGroupMembersTableOrderingComposer,
          $$BookGroupMembersTableAnnotationComposer,
          $$BookGroupMembersTableCreateCompanionBuilder,
          $$BookGroupMembersTableUpdateCompanionBuilder,
          (BookGroupMember, $$BookGroupMembersTableReferences),
          BookGroupMember,
          PrefetchHooks Function({bool bookUrl, bool groupId})
        > {
  $$BookGroupMembersTableTableManager(
    _$AppDatabase db,
    $BookGroupMembersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookGroupMembersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookGroupMembersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookGroupMembersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bookUrl = const Value.absent(),
                Value<BigInt> groupId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookGroupMembersCompanion(
                bookUrl: bookUrl,
                groupId: groupId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookUrl,
                required BigInt groupId,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => BookGroupMembersCompanion.insert(
                bookUrl: bookUrl,
                groupId: groupId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$BookGroupMembersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({bookUrl = false, groupId = false}) {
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
                    if (bookUrl) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.bookUrl,
                                referencedTable:
                                    $$BookGroupMembersTableReferences
                                        ._bookUrlTable(db),
                                referencedColumn:
                                    $$BookGroupMembersTableReferences
                                        ._bookUrlTable(db)
                                        .bookUrl,
                              )
                              as T;
                    }
                    if (groupId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.groupId,
                                referencedTable:
                                    $$BookGroupMembersTableReferences
                                        ._groupIdTable(db),
                                referencedColumn:
                                    $$BookGroupMembersTableReferences
                                        ._groupIdTable(db)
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

typedef $$BookGroupMembersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BookGroupMembersTable,
      BookGroupMember,
      $$BookGroupMembersTableFilterComposer,
      $$BookGroupMembersTableOrderingComposer,
      $$BookGroupMembersTableAnnotationComposer,
      $$BookGroupMembersTableCreateCompanionBuilder,
      $$BookGroupMembersTableUpdateCompanionBuilder,
      (BookGroupMember, $$BookGroupMembersTableReferences),
      BookGroupMember,
      PrefetchHooks Function({bool bookUrl, bool groupId})
    >;
typedef $$BookChaptersTableCreateCompanionBuilder =
    BookChaptersCompanion Function({
      Value<int> id,
      required String bookUrl,
      required String chapterUrl,
      required String title,
      Value<int> chapterIndex,
      Value<String> baseUrl,
      Value<bool> isVolume,
      Value<bool> isVip,
      Value<bool> isPay,
      Value<String?> wordCount,
      Value<String?> resourceUrl,
      required DateTime updatedAt,
    });
typedef $$BookChaptersTableUpdateCompanionBuilder =
    BookChaptersCompanion Function({
      Value<int> id,
      Value<String> bookUrl,
      Value<String> chapterUrl,
      Value<String> title,
      Value<int> chapterIndex,
      Value<String> baseUrl,
      Value<bool> isVolume,
      Value<bool> isVip,
      Value<bool> isPay,
      Value<String?> wordCount,
      Value<String?> resourceUrl,
      Value<DateTime> updatedAt,
    });

final class $$BookChaptersTableReferences
    extends BaseReferences<_$AppDatabase, $BookChaptersTable, BookChapter> {
  $$BookChaptersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BooksTable _bookUrlTable(_$AppDatabase db) =>
      db.books.createAlias('book_chapters__book_url__books__book_url');

  $$BooksTableProcessedTableManager get bookUrl {
    final $_column = $_itemColumn<String>('book_url')!;

    final manager = $$BooksTableTableManager(
      $_db,
      $_db.books,
    ).filter((f) => f.bookUrl.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookUrlTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BookChaptersTableFilterComposer
    extends Composer<_$AppDatabase, $BookChaptersTable> {
  $$BookChaptersTableFilterComposer({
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

  ColumnFilters<String> get chapterUrl => $composableBuilder(
    column: $table.chapterUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baseUrl => $composableBuilder(
    column: $table.baseUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<bool, bool, int> get isVolume =>
      $composableBuilder(
        column: $table.isVolume,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<bool, bool, int> get isVip =>
      $composableBuilder(
        column: $table.isVip,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<bool, bool, int> get isPay =>
      $composableBuilder(
        column: $table.isPay,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get wordCount => $composableBuilder(
    column: $table.wordCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resourceUrl => $composableBuilder(
    column: $table.resourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$BooksTableFilterComposer get bookUrl {
    final $$BooksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookUrl,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.bookUrl,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableFilterComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookChaptersTableOrderingComposer
    extends Composer<_$AppDatabase, $BookChaptersTable> {
  $$BookChaptersTableOrderingComposer({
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

  ColumnOrderings<String> get chapterUrl => $composableBuilder(
    column: $table.chapterUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baseUrl => $composableBuilder(
    column: $table.baseUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isVolume => $composableBuilder(
    column: $table.isVolume,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isVip => $composableBuilder(
    column: $table.isVip,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isPay => $composableBuilder(
    column: $table.isPay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wordCount => $composableBuilder(
    column: $table.wordCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resourceUrl => $composableBuilder(
    column: $table.resourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BooksTableOrderingComposer get bookUrl {
    final $$BooksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookUrl,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.bookUrl,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableOrderingComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookChaptersTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookChaptersTable> {
  $$BookChaptersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get chapterUrl => $composableBuilder(
    column: $table.chapterUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get baseUrl =>
      $composableBuilder(column: $table.baseUrl, builder: (column) => column);

  GeneratedColumnWithTypeConverter<bool, int> get isVolume =>
      $composableBuilder(column: $table.isVolume, builder: (column) => column);

  GeneratedColumnWithTypeConverter<bool, int> get isVip =>
      $composableBuilder(column: $table.isVip, builder: (column) => column);

  GeneratedColumnWithTypeConverter<bool, int> get isPay =>
      $composableBuilder(column: $table.isPay, builder: (column) => column);

  GeneratedColumn<String> get wordCount =>
      $composableBuilder(column: $table.wordCount, builder: (column) => column);

  GeneratedColumn<String> get resourceUrl => $composableBuilder(
    column: $table.resourceUrl,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$BooksTableAnnotationComposer get bookUrl {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookUrl,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.bookUrl,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableAnnotationComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookChaptersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BookChaptersTable,
          BookChapter,
          $$BookChaptersTableFilterComposer,
          $$BookChaptersTableOrderingComposer,
          $$BookChaptersTableAnnotationComposer,
          $$BookChaptersTableCreateCompanionBuilder,
          $$BookChaptersTableUpdateCompanionBuilder,
          (BookChapter, $$BookChaptersTableReferences),
          BookChapter,
          PrefetchHooks Function({bool bookUrl})
        > {
  $$BookChaptersTableTableManager(_$AppDatabase db, $BookChaptersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookChaptersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookChaptersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookChaptersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> bookUrl = const Value.absent(),
                Value<String> chapterUrl = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> chapterIndex = const Value.absent(),
                Value<String> baseUrl = const Value.absent(),
                Value<bool> isVolume = const Value.absent(),
                Value<bool> isVip = const Value.absent(),
                Value<bool> isPay = const Value.absent(),
                Value<String?> wordCount = const Value.absent(),
                Value<String?> resourceUrl = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => BookChaptersCompanion(
                id: id,
                bookUrl: bookUrl,
                chapterUrl: chapterUrl,
                title: title,
                chapterIndex: chapterIndex,
                baseUrl: baseUrl,
                isVolume: isVolume,
                isVip: isVip,
                isPay: isPay,
                wordCount: wordCount,
                resourceUrl: resourceUrl,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String bookUrl,
                required String chapterUrl,
                required String title,
                Value<int> chapterIndex = const Value.absent(),
                Value<String> baseUrl = const Value.absent(),
                Value<bool> isVolume = const Value.absent(),
                Value<bool> isVip = const Value.absent(),
                Value<bool> isPay = const Value.absent(),
                Value<String?> wordCount = const Value.absent(),
                Value<String?> resourceUrl = const Value.absent(),
                required DateTime updatedAt,
              }) => BookChaptersCompanion.insert(
                id: id,
                bookUrl: bookUrl,
                chapterUrl: chapterUrl,
                title: title,
                chapterIndex: chapterIndex,
                baseUrl: baseUrl,
                isVolume: isVolume,
                isVip: isVip,
                isPay: isPay,
                wordCount: wordCount,
                resourceUrl: resourceUrl,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$BookChaptersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({bookUrl = false}) {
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
                    if (bookUrl) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.bookUrl,
                                referencedTable: $$BookChaptersTableReferences
                                    ._bookUrlTable(db),
                                referencedColumn: $$BookChaptersTableReferences
                                    ._bookUrlTable(db)
                                    .bookUrl,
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

typedef $$BookChaptersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BookChaptersTable,
      BookChapter,
      $$BookChaptersTableFilterComposer,
      $$BookChaptersTableOrderingComposer,
      $$BookChaptersTableAnnotationComposer,
      $$BookChaptersTableCreateCompanionBuilder,
      $$BookChaptersTableUpdateCompanionBuilder,
      (BookChapter, $$BookChaptersTableReferences),
      BookChapter,
      PrefetchHooks Function({bool bookUrl})
    >;
typedef $$BookChapterContentsTableCreateCompanionBuilder =
    BookChapterContentsCompanion Function({
      Value<int> id,
      required String bookUrl,
      required String chapterUrl,
      Value<int> chapterIndex,
      required String content,
      Value<String?> sourceHash,
      required DateTime updatedAt,
    });
typedef $$BookChapterContentsTableUpdateCompanionBuilder =
    BookChapterContentsCompanion Function({
      Value<int> id,
      Value<String> bookUrl,
      Value<String> chapterUrl,
      Value<int> chapterIndex,
      Value<String> content,
      Value<String?> sourceHash,
      Value<DateTime> updatedAt,
    });

final class $$BookChapterContentsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $BookChapterContentsTable,
          BookChapterContent
        > {
  $$BookChapterContentsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BooksTable _bookUrlTable(_$AppDatabase db) =>
      db.books.createAlias('book_chapter_contents__book_url__books__book_url');

  $$BooksTableProcessedTableManager get bookUrl {
    final $_column = $_itemColumn<String>('book_url')!;

    final manager = $$BooksTableTableManager(
      $_db,
      $_db.books,
    ).filter((f) => f.bookUrl.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookUrlTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BookChapterContentsTableFilterComposer
    extends Composer<_$AppDatabase, $BookChapterContentsTable> {
  $$BookChapterContentsTableFilterComposer({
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

  ColumnFilters<String> get chapterUrl => $composableBuilder(
    column: $table.chapterUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceHash => $composableBuilder(
    column: $table.sourceHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$BooksTableFilterComposer get bookUrl {
    final $$BooksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookUrl,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.bookUrl,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableFilterComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookChapterContentsTableOrderingComposer
    extends Composer<_$AppDatabase, $BookChapterContentsTable> {
  $$BookChapterContentsTableOrderingComposer({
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

  ColumnOrderings<String> get chapterUrl => $composableBuilder(
    column: $table.chapterUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceHash => $composableBuilder(
    column: $table.sourceHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BooksTableOrderingComposer get bookUrl {
    final $$BooksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookUrl,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.bookUrl,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableOrderingComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookChapterContentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookChapterContentsTable> {
  $$BookChapterContentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get chapterUrl => $composableBuilder(
    column: $table.chapterUrl,
    builder: (column) => column,
  );

  GeneratedColumn<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get sourceHash => $composableBuilder(
    column: $table.sourceHash,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$BooksTableAnnotationComposer get bookUrl {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookUrl,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.bookUrl,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableAnnotationComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookChapterContentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BookChapterContentsTable,
          BookChapterContent,
          $$BookChapterContentsTableFilterComposer,
          $$BookChapterContentsTableOrderingComposer,
          $$BookChapterContentsTableAnnotationComposer,
          $$BookChapterContentsTableCreateCompanionBuilder,
          $$BookChapterContentsTableUpdateCompanionBuilder,
          (BookChapterContent, $$BookChapterContentsTableReferences),
          BookChapterContent,
          PrefetchHooks Function({bool bookUrl})
        > {
  $$BookChapterContentsTableTableManager(
    _$AppDatabase db,
    $BookChapterContentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookChapterContentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookChapterContentsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$BookChapterContentsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> bookUrl = const Value.absent(),
                Value<String> chapterUrl = const Value.absent(),
                Value<int> chapterIndex = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String?> sourceHash = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => BookChapterContentsCompanion(
                id: id,
                bookUrl: bookUrl,
                chapterUrl: chapterUrl,
                chapterIndex: chapterIndex,
                content: content,
                sourceHash: sourceHash,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String bookUrl,
                required String chapterUrl,
                Value<int> chapterIndex = const Value.absent(),
                required String content,
                Value<String?> sourceHash = const Value.absent(),
                required DateTime updatedAt,
              }) => BookChapterContentsCompanion.insert(
                id: id,
                bookUrl: bookUrl,
                chapterUrl: chapterUrl,
                chapterIndex: chapterIndex,
                content: content,
                sourceHash: sourceHash,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$BookChapterContentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({bookUrl = false}) {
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
                    if (bookUrl) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.bookUrl,
                                referencedTable:
                                    $$BookChapterContentsTableReferences
                                        ._bookUrlTable(db),
                                referencedColumn:
                                    $$BookChapterContentsTableReferences
                                        ._bookUrlTable(db)
                                        .bookUrl,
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

typedef $$BookChapterContentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BookChapterContentsTable,
      BookChapterContent,
      $$BookChapterContentsTableFilterComposer,
      $$BookChapterContentsTableOrderingComposer,
      $$BookChapterContentsTableAnnotationComposer,
      $$BookChapterContentsTableCreateCompanionBuilder,
      $$BookChapterContentsTableUpdateCompanionBuilder,
      (BookChapterContent, $$BookChapterContentsTableReferences),
      BookChapterContent,
      PrefetchHooks Function({bool bookUrl})
    >;
typedef $$BookmarksTableCreateCompanionBuilder =
    BookmarksCompanion Function({
      Value<int> id,
      required String bookUrl,
      Value<String?> chapterUrl,
      Value<int> chapterIndex,
      Value<String> chapterTitle,
      Value<int> position,
      Value<String?> contentPreview,
      Value<String?> note,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$BookmarksTableUpdateCompanionBuilder =
    BookmarksCompanion Function({
      Value<int> id,
      Value<String> bookUrl,
      Value<String?> chapterUrl,
      Value<int> chapterIndex,
      Value<String> chapterTitle,
      Value<int> position,
      Value<String?> contentPreview,
      Value<String?> note,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$BookmarksTableReferences
    extends BaseReferences<_$AppDatabase, $BookmarksTable, Bookmark> {
  $$BookmarksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BooksTable _bookUrlTable(_$AppDatabase db) =>
      db.books.createAlias('bookmarks__book_url__books__book_url');

  $$BooksTableProcessedTableManager get bookUrl {
    final $_column = $_itemColumn<String>('book_url')!;

    final manager = $$BooksTableTableManager(
      $_db,
      $_db.books,
    ).filter((f) => f.bookUrl.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookUrlTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BookmarksTableFilterComposer
    extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableFilterComposer({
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

  ColumnFilters<String> get chapterUrl => $composableBuilder(
    column: $table.chapterUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapterTitle => $composableBuilder(
    column: $table.chapterTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentPreview => $composableBuilder(
    column: $table.contentPreview,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$BooksTableFilterComposer get bookUrl {
    final $$BooksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookUrl,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.bookUrl,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableFilterComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookmarksTableOrderingComposer
    extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableOrderingComposer({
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

  ColumnOrderings<String> get chapterUrl => $composableBuilder(
    column: $table.chapterUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapterTitle => $composableBuilder(
    column: $table.chapterTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentPreview => $composableBuilder(
    column: $table.contentPreview,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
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

  $$BooksTableOrderingComposer get bookUrl {
    final $$BooksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookUrl,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.bookUrl,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableOrderingComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookmarksTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get chapterUrl => $composableBuilder(
    column: $table.chapterUrl,
    builder: (column) => column,
  );

  GeneratedColumn<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get chapterTitle => $composableBuilder(
    column: $table.chapterTitle,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get contentPreview => $composableBuilder(
    column: $table.contentPreview,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$BooksTableAnnotationComposer get bookUrl {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookUrl,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.bookUrl,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableAnnotationComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookmarksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BookmarksTable,
          Bookmark,
          $$BookmarksTableFilterComposer,
          $$BookmarksTableOrderingComposer,
          $$BookmarksTableAnnotationComposer,
          $$BookmarksTableCreateCompanionBuilder,
          $$BookmarksTableUpdateCompanionBuilder,
          (Bookmark, $$BookmarksTableReferences),
          Bookmark,
          PrefetchHooks Function({bool bookUrl})
        > {
  $$BookmarksTableTableManager(_$AppDatabase db, $BookmarksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookmarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookmarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookmarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> bookUrl = const Value.absent(),
                Value<String?> chapterUrl = const Value.absent(),
                Value<int> chapterIndex = const Value.absent(),
                Value<String> chapterTitle = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String?> contentPreview = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => BookmarksCompanion(
                id: id,
                bookUrl: bookUrl,
                chapterUrl: chapterUrl,
                chapterIndex: chapterIndex,
                chapterTitle: chapterTitle,
                position: position,
                contentPreview: contentPreview,
                note: note,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String bookUrl,
                Value<String?> chapterUrl = const Value.absent(),
                Value<int> chapterIndex = const Value.absent(),
                Value<String> chapterTitle = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String?> contentPreview = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => BookmarksCompanion.insert(
                id: id,
                bookUrl: bookUrl,
                chapterUrl: chapterUrl,
                chapterIndex: chapterIndex,
                chapterTitle: chapterTitle,
                position: position,
                contentPreview: contentPreview,
                note: note,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$BookmarksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({bookUrl = false}) {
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
                    if (bookUrl) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.bookUrl,
                                referencedTable: $$BookmarksTableReferences
                                    ._bookUrlTable(db),
                                referencedColumn: $$BookmarksTableReferences
                                    ._bookUrlTable(db)
                                    .bookUrl,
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

typedef $$BookmarksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BookmarksTable,
      Bookmark,
      $$BookmarksTableFilterComposer,
      $$BookmarksTableOrderingComposer,
      $$BookmarksTableAnnotationComposer,
      $$BookmarksTableCreateCompanionBuilder,
      $$BookmarksTableUpdateCompanionBuilder,
      (Bookmark, $$BookmarksTableReferences),
      Bookmark,
      PrefetchHooks Function({bool bookUrl})
    >;
typedef $$ReadingProgressTableCreateCompanionBuilder =
    ReadingProgressCompanion Function({
      required String bookUrl,
      Value<String?> chapterUrl,
      Value<int> chapterIndex,
      Value<int> position,
      Value<int> pageIndex,
      Value<int> pageCount,
      Value<double> progress,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ReadingProgressTableUpdateCompanionBuilder =
    ReadingProgressCompanion Function({
      Value<String> bookUrl,
      Value<String?> chapterUrl,
      Value<int> chapterIndex,
      Value<int> position,
      Value<int> pageIndex,
      Value<int> pageCount,
      Value<double> progress,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$ReadingProgressTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ReadingProgressTable,
          ReadingProgressData
        > {
  $$ReadingProgressTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BooksTable _bookUrlTable(_$AppDatabase db) =>
      db.books.createAlias('reading_progress__book_url__books__book_url');

  $$BooksTableProcessedTableManager get bookUrl {
    final $_column = $_itemColumn<String>('book_url')!;

    final manager = $$BooksTableTableManager(
      $_db,
      $_db.books,
    ).filter((f) => f.bookUrl.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookUrlTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReadingProgressTableFilterComposer
    extends Composer<_$AppDatabase, $ReadingProgressTable> {
  $$ReadingProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get chapterUrl => $composableBuilder(
    column: $table.chapterUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageIndex => $composableBuilder(
    column: $table.pageIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageCount => $composableBuilder(
    column: $table.pageCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$BooksTableFilterComposer get bookUrl {
    final $$BooksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookUrl,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.bookUrl,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableFilterComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $ReadingProgressTable> {
  $$ReadingProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get chapterUrl => $composableBuilder(
    column: $table.chapterUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageIndex => $composableBuilder(
    column: $table.pageIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageCount => $composableBuilder(
    column: $table.pageCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BooksTableOrderingComposer get bookUrl {
    final $$BooksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookUrl,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.bookUrl,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableOrderingComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReadingProgressTable> {
  $$ReadingProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get chapterUrl => $composableBuilder(
    column: $table.chapterUrl,
    builder: (column) => column,
  );

  GeneratedColumn<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get pageIndex =>
      $composableBuilder(column: $table.pageIndex, builder: (column) => column);

  GeneratedColumn<int> get pageCount =>
      $composableBuilder(column: $table.pageCount, builder: (column) => column);

  GeneratedColumn<double> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$BooksTableAnnotationComposer get bookUrl {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookUrl,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.bookUrl,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableAnnotationComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReadingProgressTable,
          ReadingProgressData,
          $$ReadingProgressTableFilterComposer,
          $$ReadingProgressTableOrderingComposer,
          $$ReadingProgressTableAnnotationComposer,
          $$ReadingProgressTableCreateCompanionBuilder,
          $$ReadingProgressTableUpdateCompanionBuilder,
          (ReadingProgressData, $$ReadingProgressTableReferences),
          ReadingProgressData,
          PrefetchHooks Function({bool bookUrl})
        > {
  $$ReadingProgressTableTableManager(
    _$AppDatabase db,
    $ReadingProgressTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bookUrl = const Value.absent(),
                Value<String?> chapterUrl = const Value.absent(),
                Value<int> chapterIndex = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> pageIndex = const Value.absent(),
                Value<int> pageCount = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadingProgressCompanion(
                bookUrl: bookUrl,
                chapterUrl: chapterUrl,
                chapterIndex: chapterIndex,
                position: position,
                pageIndex: pageIndex,
                pageCount: pageCount,
                progress: progress,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookUrl,
                Value<String?> chapterUrl = const Value.absent(),
                Value<int> chapterIndex = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> pageIndex = const Value.absent(),
                Value<int> pageCount = const Value.absent(),
                Value<double> progress = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ReadingProgressCompanion.insert(
                bookUrl: bookUrl,
                chapterUrl: chapterUrl,
                chapterIndex: chapterIndex,
                position: position,
                pageIndex: pageIndex,
                pageCount: pageCount,
                progress: progress,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ReadingProgressTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({bookUrl = false}) {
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
                    if (bookUrl) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.bookUrl,
                                referencedTable:
                                    $$ReadingProgressTableReferences
                                        ._bookUrlTable(db),
                                referencedColumn:
                                    $$ReadingProgressTableReferences
                                        ._bookUrlTable(db)
                                        .bookUrl,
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

typedef $$ReadingProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReadingProgressTable,
      ReadingProgressData,
      $$ReadingProgressTableFilterComposer,
      $$ReadingProgressTableOrderingComposer,
      $$ReadingProgressTableAnnotationComposer,
      $$ReadingProgressTableCreateCompanionBuilder,
      $$ReadingProgressTableUpdateCompanionBuilder,
      (ReadingProgressData, $$ReadingProgressTableReferences),
      ReadingProgressData,
      PrefetchHooks Function({bool bookUrl})
    >;
typedef $$SearchHistoryTableCreateCompanionBuilder =
    SearchHistoryCompanion Function({
      required String keyword,
      required DateTime lastSearchTime,
      Value<int> count,
      Value<int> rowid,
    });
typedef $$SearchHistoryTableUpdateCompanionBuilder =
    SearchHistoryCompanion Function({
      Value<String> keyword,
      Value<DateTime> lastSearchTime,
      Value<int> count,
      Value<int> rowid,
    });

class $$SearchHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $SearchHistoryTable> {
  $$SearchHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get keyword => $composableBuilder(
    column: $table.keyword,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get lastSearchTime =>
      $composableBuilder(
        column: $table.lastSearchTime,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SearchHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $SearchHistoryTable> {
  $$SearchHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get keyword => $composableBuilder(
    column: $table.keyword,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSearchTime => $composableBuilder(
    column: $table.lastSearchTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SearchHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $SearchHistoryTable> {
  $$SearchHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get keyword =>
      $composableBuilder(column: $table.keyword, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get lastSearchTime =>
      $composableBuilder(
        column: $table.lastSearchTime,
        builder: (column) => column,
      );

  GeneratedColumn<int> get count =>
      $composableBuilder(column: $table.count, builder: (column) => column);
}

class $$SearchHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SearchHistoryTable,
          SearchHistoryData,
          $$SearchHistoryTableFilterComposer,
          $$SearchHistoryTableOrderingComposer,
          $$SearchHistoryTableAnnotationComposer,
          $$SearchHistoryTableCreateCompanionBuilder,
          $$SearchHistoryTableUpdateCompanionBuilder,
          (
            SearchHistoryData,
            BaseReferences<
              _$AppDatabase,
              $SearchHistoryTable,
              SearchHistoryData
            >,
          ),
          SearchHistoryData,
          PrefetchHooks Function()
        > {
  $$SearchHistoryTableTableManager(_$AppDatabase db, $SearchHistoryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SearchHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SearchHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SearchHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> keyword = const Value.absent(),
                Value<DateTime> lastSearchTime = const Value.absent(),
                Value<int> count = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SearchHistoryCompanion(
                keyword: keyword,
                lastSearchTime: lastSearchTime,
                count: count,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String keyword,
                required DateTime lastSearchTime,
                Value<int> count = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SearchHistoryCompanion.insert(
                keyword: keyword,
                lastSearchTime: lastSearchTime,
                count: count,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SearchHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SearchHistoryTable,
      SearchHistoryData,
      $$SearchHistoryTableFilterComposer,
      $$SearchHistoryTableOrderingComposer,
      $$SearchHistoryTableAnnotationComposer,
      $$SearchHistoryTableCreateCompanionBuilder,
      $$SearchHistoryTableUpdateCompanionBuilder,
      (
        SearchHistoryData,
        BaseReferences<_$AppDatabase, $SearchHistoryTable, SearchHistoryData>,
      ),
      SearchHistoryData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AppMetadataTableTableManager get appMetadata =>
      $$AppMetadataTableTableManager(_db, _db.appMetadata);
  $$BookSourcesTableTableManager get bookSources =>
      $$BookSourcesTableTableManager(_db, _db.bookSources);
  $$BooksTableTableManager get books =>
      $$BooksTableTableManager(_db, _db.books);
  $$BookGroupsTableTableManager get bookGroups =>
      $$BookGroupsTableTableManager(_db, _db.bookGroups);
  $$BookGroupMembersTableTableManager get bookGroupMembers =>
      $$BookGroupMembersTableTableManager(_db, _db.bookGroupMembers);
  $$BookChaptersTableTableManager get bookChapters =>
      $$BookChaptersTableTableManager(_db, _db.bookChapters);
  $$BookChapterContentsTableTableManager get bookChapterContents =>
      $$BookChapterContentsTableTableManager(_db, _db.bookChapterContents);
  $$BookmarksTableTableManager get bookmarks =>
      $$BookmarksTableTableManager(_db, _db.bookmarks);
  $$ReadingProgressTableTableManager get readingProgress =>
      $$ReadingProgressTableTableManager(_db, _db.readingProgress);
  $$SearchHistoryTableTableManager get searchHistory =>
      $$SearchHistoryTableTableManager(_db, _db.searchHistory);
}

mixin _$AppMetadataDaoMixin on DatabaseAccessor<AppDatabase> {
  $AppMetadataTable get appMetadata => attachedDatabase.appMetadata;
  AppMetadataDaoManager get managers => AppMetadataDaoManager(this);
}

class AppMetadataDaoManager {
  final _$AppMetadataDaoMixin _db;
  AppMetadataDaoManager(this._db);
  $$AppMetadataTableTableManager get appMetadata =>
      $$AppMetadataTableTableManager(_db.attachedDatabase, _db.appMetadata);
}
