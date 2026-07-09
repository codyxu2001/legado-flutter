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

class $ReplaceRulesTable extends ReplaceRules
    with TableInfo<$ReplaceRulesTable, ReplaceRule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReplaceRulesTable(this.attachedDatabase, [this._alias]);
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
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
  );
  static const VerificationMeta _groupMeta = const VerificationMeta('group');
  @override
  late final GeneratedColumn<String> group = GeneratedColumn<String>(
    'group',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _patternMeta = const VerificationMeta(
    'pattern',
  );
  @override
  late final GeneratedColumn<String> pattern = GeneratedColumn<String>(
    'pattern',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
  );
  static const VerificationMeta _replacementMeta = const VerificationMeta(
    'replacement',
  );
  @override
  late final GeneratedColumn<String> replacement = GeneratedColumn<String>(
    'replacement',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
  );
  static const VerificationMeta _scopeMeta = const VerificationMeta('scope');
  @override
  late final GeneratedColumn<String> scope = GeneratedColumn<String>(
    'scope',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<bool, int> scopeTitle =
      GeneratedColumn<int>(
        'scope_title',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant<int>(0),
      ).withConverter<bool>($ReplaceRulesTable.$converterscopeTitle);
  @override
  late final GeneratedColumnWithTypeConverter<bool, int> scopeContent =
      GeneratedColumn<int>(
        'scope_content',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant<int>(1),
      ).withConverter<bool>($ReplaceRulesTable.$converterscopeContent);
  static const VerificationMeta _excludeScopeMeta = const VerificationMeta(
    'excludeScope',
  );
  @override
  late final GeneratedColumn<String> excludeScope = GeneratedColumn<String>(
    'exclude_scope',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
      ).withConverter<bool>($ReplaceRulesTable.$converterenabled);
  @override
  late final GeneratedColumnWithTypeConverter<bool, int> isRegex =
      GeneratedColumn<int>(
        'is_regex',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant<int>(1),
      ).withConverter<bool>($ReplaceRulesTable.$converterisRegex);
  static const VerificationMeta _timeoutMillisecondMeta =
      const VerificationMeta('timeoutMillisecond');
  @override
  late final GeneratedColumn<int> timeoutMillisecond = GeneratedColumn<int>(
    'timeout_millisecond',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(3000),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    group,
    pattern,
    replacement,
    scope,
    scopeTitle,
    scopeContent,
    excludeScope,
    enabled,
    isRegex,
    timeoutMillisecond,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'replace_rules';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReplaceRule> instance, {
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
    }
    if (data.containsKey('group')) {
      context.handle(
        _groupMeta,
        group.isAcceptableOrUnknown(data['group']!, _groupMeta),
      );
    }
    if (data.containsKey('pattern')) {
      context.handle(
        _patternMeta,
        pattern.isAcceptableOrUnknown(data['pattern']!, _patternMeta),
      );
    }
    if (data.containsKey('replacement')) {
      context.handle(
        _replacementMeta,
        replacement.isAcceptableOrUnknown(
          data['replacement']!,
          _replacementMeta,
        ),
      );
    }
    if (data.containsKey('scope')) {
      context.handle(
        _scopeMeta,
        scope.isAcceptableOrUnknown(data['scope']!, _scopeMeta),
      );
    }
    if (data.containsKey('exclude_scope')) {
      context.handle(
        _excludeScopeMeta,
        excludeScope.isAcceptableOrUnknown(
          data['exclude_scope']!,
          _excludeScopeMeta,
        ),
      );
    }
    if (data.containsKey('timeout_millisecond')) {
      context.handle(
        _timeoutMillisecondMeta,
        timeoutMillisecond.isAcceptableOrUnknown(
          data['timeout_millisecond']!,
          _timeoutMillisecondMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReplaceRule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReplaceRule(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      group: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group'],
      ),
      pattern: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pattern'],
      )!,
      replacement: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}replacement'],
      )!,
      scope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scope'],
      ),
      scopeTitle: $ReplaceRulesTable.$converterscopeTitle.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}scope_title'],
        )!,
      ),
      scopeContent: $ReplaceRulesTable.$converterscopeContent.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}scope_content'],
        )!,
      ),
      excludeScope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exclude_scope'],
      ),
      enabled: $ReplaceRulesTable.$converterenabled.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}enabled'],
        )!,
      ),
      isRegex: $ReplaceRulesTable.$converterisRegex.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}is_regex'],
        )!,
      ),
      timeoutMillisecond: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}timeout_millisecond'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $ReplaceRulesTable createAlias(String alias) {
    return $ReplaceRulesTable(attachedDatabase, alias);
  }

  static TypeConverter<bool, int> $converterscopeTitle =
      const BoolIntConverter();
  static TypeConverter<bool, int> $converterscopeContent =
      const BoolIntConverter();
  static TypeConverter<bool, int> $converterenabled = const BoolIntConverter();
  static TypeConverter<bool, int> $converterisRegex = const BoolIntConverter();
}

class ReplaceRule extends DataClass implements Insertable<ReplaceRule> {
  final int id;
  final String name;
  final String? group;
  final String pattern;
  final String replacement;
  final String? scope;
  final bool scopeTitle;
  final bool scopeContent;
  final String? excludeScope;
  final bool enabled;
  final bool isRegex;
  final int timeoutMillisecond;
  final int sortOrder;
  const ReplaceRule({
    required this.id,
    required this.name,
    this.group,
    required this.pattern,
    required this.replacement,
    this.scope,
    required this.scopeTitle,
    required this.scopeContent,
    this.excludeScope,
    required this.enabled,
    required this.isRegex,
    required this.timeoutMillisecond,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || group != null) {
      map['group'] = Variable<String>(group);
    }
    map['pattern'] = Variable<String>(pattern);
    map['replacement'] = Variable<String>(replacement);
    if (!nullToAbsent || scope != null) {
      map['scope'] = Variable<String>(scope);
    }
    {
      map['scope_title'] = Variable<int>(
        $ReplaceRulesTable.$converterscopeTitle.toSql(scopeTitle),
      );
    }
    {
      map['scope_content'] = Variable<int>(
        $ReplaceRulesTable.$converterscopeContent.toSql(scopeContent),
      );
    }
    if (!nullToAbsent || excludeScope != null) {
      map['exclude_scope'] = Variable<String>(excludeScope);
    }
    {
      map['enabled'] = Variable<int>(
        $ReplaceRulesTable.$converterenabled.toSql(enabled),
      );
    }
    {
      map['is_regex'] = Variable<int>(
        $ReplaceRulesTable.$converterisRegex.toSql(isRegex),
      );
    }
    map['timeout_millisecond'] = Variable<int>(timeoutMillisecond);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  ReplaceRulesCompanion toCompanion(bool nullToAbsent) {
    return ReplaceRulesCompanion(
      id: Value(id),
      name: Value(name),
      group: group == null && nullToAbsent
          ? const Value.absent()
          : Value(group),
      pattern: Value(pattern),
      replacement: Value(replacement),
      scope: scope == null && nullToAbsent
          ? const Value.absent()
          : Value(scope),
      scopeTitle: Value(scopeTitle),
      scopeContent: Value(scopeContent),
      excludeScope: excludeScope == null && nullToAbsent
          ? const Value.absent()
          : Value(excludeScope),
      enabled: Value(enabled),
      isRegex: Value(isRegex),
      timeoutMillisecond: Value(timeoutMillisecond),
      sortOrder: Value(sortOrder),
    );
  }

  factory ReplaceRule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReplaceRule(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      group: serializer.fromJson<String?>(json['group']),
      pattern: serializer.fromJson<String>(json['pattern']),
      replacement: serializer.fromJson<String>(json['replacement']),
      scope: serializer.fromJson<String?>(json['scope']),
      scopeTitle: serializer.fromJson<bool>(json['scopeTitle']),
      scopeContent: serializer.fromJson<bool>(json['scopeContent']),
      excludeScope: serializer.fromJson<String?>(json['excludeScope']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      isRegex: serializer.fromJson<bool>(json['isRegex']),
      timeoutMillisecond: serializer.fromJson<int>(json['timeoutMillisecond']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'group': serializer.toJson<String?>(group),
      'pattern': serializer.toJson<String>(pattern),
      'replacement': serializer.toJson<String>(replacement),
      'scope': serializer.toJson<String?>(scope),
      'scopeTitle': serializer.toJson<bool>(scopeTitle),
      'scopeContent': serializer.toJson<bool>(scopeContent),
      'excludeScope': serializer.toJson<String?>(excludeScope),
      'enabled': serializer.toJson<bool>(enabled),
      'isRegex': serializer.toJson<bool>(isRegex),
      'timeoutMillisecond': serializer.toJson<int>(timeoutMillisecond),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  ReplaceRule copyWith({
    int? id,
    String? name,
    Value<String?> group = const Value.absent(),
    String? pattern,
    String? replacement,
    Value<String?> scope = const Value.absent(),
    bool? scopeTitle,
    bool? scopeContent,
    Value<String?> excludeScope = const Value.absent(),
    bool? enabled,
    bool? isRegex,
    int? timeoutMillisecond,
    int? sortOrder,
  }) => ReplaceRule(
    id: id ?? this.id,
    name: name ?? this.name,
    group: group.present ? group.value : this.group,
    pattern: pattern ?? this.pattern,
    replacement: replacement ?? this.replacement,
    scope: scope.present ? scope.value : this.scope,
    scopeTitle: scopeTitle ?? this.scopeTitle,
    scopeContent: scopeContent ?? this.scopeContent,
    excludeScope: excludeScope.present ? excludeScope.value : this.excludeScope,
    enabled: enabled ?? this.enabled,
    isRegex: isRegex ?? this.isRegex,
    timeoutMillisecond: timeoutMillisecond ?? this.timeoutMillisecond,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  ReplaceRule copyWithCompanion(ReplaceRulesCompanion data) {
    return ReplaceRule(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      group: data.group.present ? data.group.value : this.group,
      pattern: data.pattern.present ? data.pattern.value : this.pattern,
      replacement: data.replacement.present
          ? data.replacement.value
          : this.replacement,
      scope: data.scope.present ? data.scope.value : this.scope,
      scopeTitle: data.scopeTitle.present
          ? data.scopeTitle.value
          : this.scopeTitle,
      scopeContent: data.scopeContent.present
          ? data.scopeContent.value
          : this.scopeContent,
      excludeScope: data.excludeScope.present
          ? data.excludeScope.value
          : this.excludeScope,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      isRegex: data.isRegex.present ? data.isRegex.value : this.isRegex,
      timeoutMillisecond: data.timeoutMillisecond.present
          ? data.timeoutMillisecond.value
          : this.timeoutMillisecond,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReplaceRule(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('group: $group, ')
          ..write('pattern: $pattern, ')
          ..write('replacement: $replacement, ')
          ..write('scope: $scope, ')
          ..write('scopeTitle: $scopeTitle, ')
          ..write('scopeContent: $scopeContent, ')
          ..write('excludeScope: $excludeScope, ')
          ..write('enabled: $enabled, ')
          ..write('isRegex: $isRegex, ')
          ..write('timeoutMillisecond: $timeoutMillisecond, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    group,
    pattern,
    replacement,
    scope,
    scopeTitle,
    scopeContent,
    excludeScope,
    enabled,
    isRegex,
    timeoutMillisecond,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReplaceRule &&
          other.id == this.id &&
          other.name == this.name &&
          other.group == this.group &&
          other.pattern == this.pattern &&
          other.replacement == this.replacement &&
          other.scope == this.scope &&
          other.scopeTitle == this.scopeTitle &&
          other.scopeContent == this.scopeContent &&
          other.excludeScope == this.excludeScope &&
          other.enabled == this.enabled &&
          other.isRegex == this.isRegex &&
          other.timeoutMillisecond == this.timeoutMillisecond &&
          other.sortOrder == this.sortOrder);
}

class ReplaceRulesCompanion extends UpdateCompanion<ReplaceRule> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> group;
  final Value<String> pattern;
  final Value<String> replacement;
  final Value<String?> scope;
  final Value<bool> scopeTitle;
  final Value<bool> scopeContent;
  final Value<String?> excludeScope;
  final Value<bool> enabled;
  final Value<bool> isRegex;
  final Value<int> timeoutMillisecond;
  final Value<int> sortOrder;
  const ReplaceRulesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.group = const Value.absent(),
    this.pattern = const Value.absent(),
    this.replacement = const Value.absent(),
    this.scope = const Value.absent(),
    this.scopeTitle = const Value.absent(),
    this.scopeContent = const Value.absent(),
    this.excludeScope = const Value.absent(),
    this.enabled = const Value.absent(),
    this.isRegex = const Value.absent(),
    this.timeoutMillisecond = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  ReplaceRulesCompanion.insert({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.group = const Value.absent(),
    this.pattern = const Value.absent(),
    this.replacement = const Value.absent(),
    this.scope = const Value.absent(),
    this.scopeTitle = const Value.absent(),
    this.scopeContent = const Value.absent(),
    this.excludeScope = const Value.absent(),
    this.enabled = const Value.absent(),
    this.isRegex = const Value.absent(),
    this.timeoutMillisecond = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  static Insertable<ReplaceRule> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? group,
    Expression<String>? pattern,
    Expression<String>? replacement,
    Expression<String>? scope,
    Expression<int>? scopeTitle,
    Expression<int>? scopeContent,
    Expression<String>? excludeScope,
    Expression<int>? enabled,
    Expression<int>? isRegex,
    Expression<int>? timeoutMillisecond,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (group != null) 'group': group,
      if (pattern != null) 'pattern': pattern,
      if (replacement != null) 'replacement': replacement,
      if (scope != null) 'scope': scope,
      if (scopeTitle != null) 'scope_title': scopeTitle,
      if (scopeContent != null) 'scope_content': scopeContent,
      if (excludeScope != null) 'exclude_scope': excludeScope,
      if (enabled != null) 'enabled': enabled,
      if (isRegex != null) 'is_regex': isRegex,
      if (timeoutMillisecond != null) 'timeout_millisecond': timeoutMillisecond,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  ReplaceRulesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? group,
    Value<String>? pattern,
    Value<String>? replacement,
    Value<String?>? scope,
    Value<bool>? scopeTitle,
    Value<bool>? scopeContent,
    Value<String?>? excludeScope,
    Value<bool>? enabled,
    Value<bool>? isRegex,
    Value<int>? timeoutMillisecond,
    Value<int>? sortOrder,
  }) {
    return ReplaceRulesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      group: group ?? this.group,
      pattern: pattern ?? this.pattern,
      replacement: replacement ?? this.replacement,
      scope: scope ?? this.scope,
      scopeTitle: scopeTitle ?? this.scopeTitle,
      scopeContent: scopeContent ?? this.scopeContent,
      excludeScope: excludeScope ?? this.excludeScope,
      enabled: enabled ?? this.enabled,
      isRegex: isRegex ?? this.isRegex,
      timeoutMillisecond: timeoutMillisecond ?? this.timeoutMillisecond,
      sortOrder: sortOrder ?? this.sortOrder,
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
    if (group.present) {
      map['group'] = Variable<String>(group.value);
    }
    if (pattern.present) {
      map['pattern'] = Variable<String>(pattern.value);
    }
    if (replacement.present) {
      map['replacement'] = Variable<String>(replacement.value);
    }
    if (scope.present) {
      map['scope'] = Variable<String>(scope.value);
    }
    if (scopeTitle.present) {
      map['scope_title'] = Variable<int>(
        $ReplaceRulesTable.$converterscopeTitle.toSql(scopeTitle.value),
      );
    }
    if (scopeContent.present) {
      map['scope_content'] = Variable<int>(
        $ReplaceRulesTable.$converterscopeContent.toSql(scopeContent.value),
      );
    }
    if (excludeScope.present) {
      map['exclude_scope'] = Variable<String>(excludeScope.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<int>(
        $ReplaceRulesTable.$converterenabled.toSql(enabled.value),
      );
    }
    if (isRegex.present) {
      map['is_regex'] = Variable<int>(
        $ReplaceRulesTable.$converterisRegex.toSql(isRegex.value),
      );
    }
    if (timeoutMillisecond.present) {
      map['timeout_millisecond'] = Variable<int>(timeoutMillisecond.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReplaceRulesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('group: $group, ')
          ..write('pattern: $pattern, ')
          ..write('replacement: $replacement, ')
          ..write('scope: $scope, ')
          ..write('scopeTitle: $scopeTitle, ')
          ..write('scopeContent: $scopeContent, ')
          ..write('excludeScope: $excludeScope, ')
          ..write('enabled: $enabled, ')
          ..write('isRegex: $isRegex, ')
          ..write('timeoutMillisecond: $timeoutMillisecond, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $CookiesTable extends Cookies with TableInfo<$CookiesTable, Cooky> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CookiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cookieMeta = const VerificationMeta('cookie');
  @override
  late final GeneratedColumn<String> cookie = GeneratedColumn<String>(
    'cookie',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
  );
  @override
  List<GeneratedColumn> get $columns => [url, cookie];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cookies';
  @override
  VerificationContext validateIntegrity(
    Insertable<Cooky> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('cookie')) {
      context.handle(
        _cookieMeta,
        cookie.isAcceptableOrUnknown(data['cookie']!, _cookieMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {url};
  @override
  Cooky map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Cooky(
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      cookie: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cookie'],
      )!,
    );
  }

  @override
  $CookiesTable createAlias(String alias) {
    return $CookiesTable(attachedDatabase, alias);
  }
}

class Cooky extends DataClass implements Insertable<Cooky> {
  final String url;
  final String cookie;
  const Cooky({required this.url, required this.cookie});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['url'] = Variable<String>(url);
    map['cookie'] = Variable<String>(cookie);
    return map;
  }

  CookiesCompanion toCompanion(bool nullToAbsent) {
    return CookiesCompanion(url: Value(url), cookie: Value(cookie));
  }

  factory Cooky.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Cooky(
      url: serializer.fromJson<String>(json['url']),
      cookie: serializer.fromJson<String>(json['cookie']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'url': serializer.toJson<String>(url),
      'cookie': serializer.toJson<String>(cookie),
    };
  }

  Cooky copyWith({String? url, String? cookie}) =>
      Cooky(url: url ?? this.url, cookie: cookie ?? this.cookie);
  Cooky copyWithCompanion(CookiesCompanion data) {
    return Cooky(
      url: data.url.present ? data.url.value : this.url,
      cookie: data.cookie.present ? data.cookie.value : this.cookie,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Cooky(')
          ..write('url: $url, ')
          ..write('cookie: $cookie')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(url, cookie);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Cooky && other.url == this.url && other.cookie == this.cookie);
}

class CookiesCompanion extends UpdateCompanion<Cooky> {
  final Value<String> url;
  final Value<String> cookie;
  final Value<int> rowid;
  const CookiesCompanion({
    this.url = const Value.absent(),
    this.cookie = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CookiesCompanion.insert({
    required String url,
    this.cookie = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : url = Value(url);
  static Insertable<Cooky> custom({
    Expression<String>? url,
    Expression<String>? cookie,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (url != null) 'url': url,
      if (cookie != null) 'cookie': cookie,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CookiesCompanion copyWith({
    Value<String>? url,
    Value<String>? cookie,
    Value<int>? rowid,
  }) {
    return CookiesCompanion(
      url: url ?? this.url,
      cookie: cookie ?? this.cookie,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (cookie.present) {
      map['cookie'] = Variable<String>(cookie.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CookiesCompanion(')
          ..write('url: $url, ')
          ..write('cookie: $cookie, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CacheEntriesTable extends CacheEntries
    with TableInfo<$CacheEntriesTable, CacheEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CacheEntriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _deadlineMeta = const VerificationMeta(
    'deadline',
  );
  @override
  late final GeneratedColumn<int> deadline = GeneratedColumn<int>(
    'deadline',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  @override
  List<GeneratedColumn> get $columns => [key, value, deadline];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cache_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<CacheEntry> instance, {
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
    if (data.containsKey('deadline')) {
      context.handle(
        _deadlineMeta,
        deadline.isAcceptableOrUnknown(data['deadline']!, _deadlineMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  CacheEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CacheEntry(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      ),
      deadline: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deadline'],
      )!,
    );
  }

  @override
  $CacheEntriesTable createAlias(String alias) {
    return $CacheEntriesTable(attachedDatabase, alias);
  }
}

class CacheEntry extends DataClass implements Insertable<CacheEntry> {
  final String key;
  final String? value;
  final int deadline;
  const CacheEntry({required this.key, this.value, required this.deadline});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    if (!nullToAbsent || value != null) {
      map['value'] = Variable<String>(value);
    }
    map['deadline'] = Variable<int>(deadline);
    return map;
  }

  CacheEntriesCompanion toCompanion(bool nullToAbsent) {
    return CacheEntriesCompanion(
      key: Value(key),
      value: value == null && nullToAbsent
          ? const Value.absent()
          : Value(value),
      deadline: Value(deadline),
    );
  }

  factory CacheEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CacheEntry(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String?>(json['value']),
      deadline: serializer.fromJson<int>(json['deadline']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String?>(value),
      'deadline': serializer.toJson<int>(deadline),
    };
  }

  CacheEntry copyWith({
    String? key,
    Value<String?> value = const Value.absent(),
    int? deadline,
  }) => CacheEntry(
    key: key ?? this.key,
    value: value.present ? value.value : this.value,
    deadline: deadline ?? this.deadline,
  );
  CacheEntry copyWithCompanion(CacheEntriesCompanion data) {
    return CacheEntry(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      deadline: data.deadline.present ? data.deadline.value : this.deadline,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CacheEntry(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('deadline: $deadline')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value, deadline);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CacheEntry &&
          other.key == this.key &&
          other.value == this.value &&
          other.deadline == this.deadline);
}

class CacheEntriesCompanion extends UpdateCompanion<CacheEntry> {
  final Value<String> key;
  final Value<String?> value;
  final Value<int> deadline;
  final Value<int> rowid;
  const CacheEntriesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.deadline = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CacheEntriesCompanion.insert({
    required String key,
    this.value = const Value.absent(),
    this.deadline = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : key = Value(key);
  static Insertable<CacheEntry> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? deadline,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (deadline != null) 'deadline': deadline,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CacheEntriesCompanion copyWith({
    Value<String>? key,
    Value<String?>? value,
    Value<int>? deadline,
    Value<int>? rowid,
  }) {
    return CacheEntriesCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      deadline: deadline ?? this.deadline,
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
    if (deadline.present) {
      map['deadline'] = Variable<int>(deadline.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CacheEntriesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('deadline: $deadline, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TxtTocRulesTable extends TxtTocRules
    with TableInfo<$TxtTocRulesTable, TxtTocRule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TxtTocRulesTable(this.attachedDatabase, [this._alias]);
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
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
  );
  static const VerificationMeta _ruleMeta = const VerificationMeta('rule');
  @override
  late final GeneratedColumn<String> rule = GeneratedColumn<String>(
    'rule',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
  );
  static const VerificationMeta _replacementMeta = const VerificationMeta(
    'replacement',
  );
  @override
  late final GeneratedColumn<String> replacement = GeneratedColumn<String>(
    'replacement',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
  );
  static const VerificationMeta _exampleMeta = const VerificationMeta(
    'example',
  );
  @override
  late final GeneratedColumn<String> example = GeneratedColumn<String>(
    'example',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serialNumberMeta = const VerificationMeta(
    'serialNumber',
  );
  @override
  late final GeneratedColumn<int> serialNumber = GeneratedColumn<int>(
    'serial_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(-1),
  );
  @override
  late final GeneratedColumnWithTypeConverter<bool, int> enable =
      GeneratedColumn<int>(
        'enable',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant<int>(1),
      ).withConverter<bool>($TxtTocRulesTable.$converterenable);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TxtTocRulesTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TxtTocRulesTable.$converterupdatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    rule,
    replacement,
    example,
    serialNumber,
    enable,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'txtTocRules';
  @override
  VerificationContext validateIntegrity(
    Insertable<TxtTocRule> instance, {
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
    }
    if (data.containsKey('rule')) {
      context.handle(
        _ruleMeta,
        rule.isAcceptableOrUnknown(data['rule']!, _ruleMeta),
      );
    }
    if (data.containsKey('replacement')) {
      context.handle(
        _replacementMeta,
        replacement.isAcceptableOrUnknown(
          data['replacement']!,
          _replacementMeta,
        ),
      );
    }
    if (data.containsKey('example')) {
      context.handle(
        _exampleMeta,
        example.isAcceptableOrUnknown(data['example']!, _exampleMeta),
      );
    }
    if (data.containsKey('serial_number')) {
      context.handle(
        _serialNumberMeta,
        serialNumber.isAcceptableOrUnknown(
          data['serial_number']!,
          _serialNumberMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TxtTocRule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TxtTocRule(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.bigInt,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      rule: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rule'],
      )!,
      replacement: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}replacement'],
      )!,
      example: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example'],
      ),
      serialNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}serial_number'],
      )!,
      enable: $TxtTocRulesTable.$converterenable.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}enable'],
        )!,
      ),
      createdAt: $TxtTocRulesTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $TxtTocRulesTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
    );
  }

  @override
  $TxtTocRulesTable createAlias(String alias) {
    return $TxtTocRulesTable(attachedDatabase, alias);
  }

  static TypeConverter<bool, int> $converterenable = const BoolIntConverter();
  static TypeConverter<DateTime, int> $convertercreatedAt =
      const DateTimeMillisecondsConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const DateTimeMillisecondsConverter();
}

class TxtTocRule extends DataClass implements Insertable<TxtTocRule> {
  final BigInt id;
  final String name;
  final String rule;
  final String replacement;
  final String? example;
  final int serialNumber;
  final bool enable;
  final DateTime createdAt;
  final DateTime updatedAt;
  const TxtTocRule({
    required this.id,
    required this.name,
    required this.rule,
    required this.replacement,
    this.example,
    required this.serialNumber,
    required this.enable,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<BigInt>(id);
    map['name'] = Variable<String>(name);
    map['rule'] = Variable<String>(rule);
    map['replacement'] = Variable<String>(replacement);
    if (!nullToAbsent || example != null) {
      map['example'] = Variable<String>(example);
    }
    map['serial_number'] = Variable<int>(serialNumber);
    {
      map['enable'] = Variable<int>(
        $TxtTocRulesTable.$converterenable.toSql(enable),
      );
    }
    {
      map['created_at'] = Variable<int>(
        $TxtTocRulesTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $TxtTocRulesTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    return map;
  }

  TxtTocRulesCompanion toCompanion(bool nullToAbsent) {
    return TxtTocRulesCompanion(
      id: Value(id),
      name: Value(name),
      rule: Value(rule),
      replacement: Value(replacement),
      example: example == null && nullToAbsent
          ? const Value.absent()
          : Value(example),
      serialNumber: Value(serialNumber),
      enable: Value(enable),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory TxtTocRule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TxtTocRule(
      id: serializer.fromJson<BigInt>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      rule: serializer.fromJson<String>(json['rule']),
      replacement: serializer.fromJson<String>(json['replacement']),
      example: serializer.fromJson<String?>(json['example']),
      serialNumber: serializer.fromJson<int>(json['serialNumber']),
      enable: serializer.fromJson<bool>(json['enable']),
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
      'rule': serializer.toJson<String>(rule),
      'replacement': serializer.toJson<String>(replacement),
      'example': serializer.toJson<String?>(example),
      'serialNumber': serializer.toJson<int>(serialNumber),
      'enable': serializer.toJson<bool>(enable),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  TxtTocRule copyWith({
    BigInt? id,
    String? name,
    String? rule,
    String? replacement,
    Value<String?> example = const Value.absent(),
    int? serialNumber,
    bool? enable,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => TxtTocRule(
    id: id ?? this.id,
    name: name ?? this.name,
    rule: rule ?? this.rule,
    replacement: replacement ?? this.replacement,
    example: example.present ? example.value : this.example,
    serialNumber: serialNumber ?? this.serialNumber,
    enable: enable ?? this.enable,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  TxtTocRule copyWithCompanion(TxtTocRulesCompanion data) {
    return TxtTocRule(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      rule: data.rule.present ? data.rule.value : this.rule,
      replacement: data.replacement.present
          ? data.replacement.value
          : this.replacement,
      example: data.example.present ? data.example.value : this.example,
      serialNumber: data.serialNumber.present
          ? data.serialNumber.value
          : this.serialNumber,
      enable: data.enable.present ? data.enable.value : this.enable,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TxtTocRule(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('rule: $rule, ')
          ..write('replacement: $replacement, ')
          ..write('example: $example, ')
          ..write('serialNumber: $serialNumber, ')
          ..write('enable: $enable, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    rule,
    replacement,
    example,
    serialNumber,
    enable,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TxtTocRule &&
          other.id == this.id &&
          other.name == this.name &&
          other.rule == this.rule &&
          other.replacement == this.replacement &&
          other.example == this.example &&
          other.serialNumber == this.serialNumber &&
          other.enable == this.enable &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class TxtTocRulesCompanion extends UpdateCompanion<TxtTocRule> {
  final Value<BigInt> id;
  final Value<String> name;
  final Value<String> rule;
  final Value<String> replacement;
  final Value<String?> example;
  final Value<int> serialNumber;
  final Value<bool> enable;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const TxtTocRulesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.rule = const Value.absent(),
    this.replacement = const Value.absent(),
    this.example = const Value.absent(),
    this.serialNumber = const Value.absent(),
    this.enable = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  TxtTocRulesCompanion.insert({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.rule = const Value.absent(),
    this.replacement = const Value.absent(),
    this.example = const Value.absent(),
    this.serialNumber = const Value.absent(),
    this.enable = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<TxtTocRule> custom({
    Expression<BigInt>? id,
    Expression<String>? name,
    Expression<String>? rule,
    Expression<String>? replacement,
    Expression<String>? example,
    Expression<int>? serialNumber,
    Expression<int>? enable,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (rule != null) 'rule': rule,
      if (replacement != null) 'replacement': replacement,
      if (example != null) 'example': example,
      if (serialNumber != null) 'serial_number': serialNumber,
      if (enable != null) 'enable': enable,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  TxtTocRulesCompanion copyWith({
    Value<BigInt>? id,
    Value<String>? name,
    Value<String>? rule,
    Value<String>? replacement,
    Value<String?>? example,
    Value<int>? serialNumber,
    Value<bool>? enable,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return TxtTocRulesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      rule: rule ?? this.rule,
      replacement: replacement ?? this.replacement,
      example: example ?? this.example,
      serialNumber: serialNumber ?? this.serialNumber,
      enable: enable ?? this.enable,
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
    if (rule.present) {
      map['rule'] = Variable<String>(rule.value);
    }
    if (replacement.present) {
      map['replacement'] = Variable<String>(replacement.value);
    }
    if (example.present) {
      map['example'] = Variable<String>(example.value);
    }
    if (serialNumber.present) {
      map['serial_number'] = Variable<int>(serialNumber.value);
    }
    if (enable.present) {
      map['enable'] = Variable<int>(
        $TxtTocRulesTable.$converterenable.toSql(enable.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $TxtTocRulesTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $TxtTocRulesTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TxtTocRulesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('rule: $rule, ')
          ..write('replacement: $replacement, ')
          ..write('example: $example, ')
          ..write('serialNumber: $serialNumber, ')
          ..write('enable: $enable, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $SearchBooksTable extends SearchBooks
    with TableInfo<$SearchBooksTable, SearchBook> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SearchBooksTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES book_sources (source_url) ON DELETE CASCADE',
    ),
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
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> time =
      GeneratedColumn<int>(
        'time',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($SearchBooksTable.$convertertime);
  static const VerificationMeta _variableMeta = const VerificationMeta(
    'variable',
  );
  @override
  late final GeneratedColumn<String> variable = GeneratedColumn<String>(
    'variable',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originOrderMeta = const VerificationMeta(
    'originOrder',
  );
  @override
  late final GeneratedColumn<int> originOrder = GeneratedColumn<int>(
    'origin_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _chapterWordCountTextMeta =
      const VerificationMeta('chapterWordCountText');
  @override
  late final GeneratedColumn<String> chapterWordCountText =
      GeneratedColumn<String>(
        'chapter_word_count_text',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _chapterWordCountMeta = const VerificationMeta(
    'chapterWordCount',
  );
  @override
  late final GeneratedColumn<int> chapterWordCount = GeneratedColumn<int>(
    'chapter_word_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(-1),
  );
  static const VerificationMeta _respondTimeMeta = const VerificationMeta(
    'respondTime',
  );
  @override
  late final GeneratedColumn<int> respondTime = GeneratedColumn<int>(
    'respond_time',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(-1),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($SearchBooksTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($SearchBooksTable.$converterupdatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    bookUrl,
    origin,
    originName,
    type,
    name,
    author,
    kind,
    coverUrl,
    intro,
    wordCount,
    latestChapterTitle,
    tocUrl,
    time,
    variable,
    originOrder,
    chapterWordCountText,
    chapterWordCount,
    respondTime,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'searchBooks';
  @override
  VerificationContext validateIntegrity(
    Insertable<SearchBook> instance, {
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
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    } else if (isInserting) {
      context.missing(_originMeta);
    }
    if (data.containsKey('origin_name')) {
      context.handle(
        _originNameMeta,
        originName.isAcceptableOrUnknown(data['origin_name']!, _originNameMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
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
    if (data.containsKey('word_count')) {
      context.handle(
        _wordCountMeta,
        wordCount.isAcceptableOrUnknown(data['word_count']!, _wordCountMeta),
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
    if (data.containsKey('toc_url')) {
      context.handle(
        _tocUrlMeta,
        tocUrl.isAcceptableOrUnknown(data['toc_url']!, _tocUrlMeta),
      );
    }
    if (data.containsKey('variable')) {
      context.handle(
        _variableMeta,
        variable.isAcceptableOrUnknown(data['variable']!, _variableMeta),
      );
    }
    if (data.containsKey('origin_order')) {
      context.handle(
        _originOrderMeta,
        originOrder.isAcceptableOrUnknown(
          data['origin_order']!,
          _originOrderMeta,
        ),
      );
    }
    if (data.containsKey('chapter_word_count_text')) {
      context.handle(
        _chapterWordCountTextMeta,
        chapterWordCountText.isAcceptableOrUnknown(
          data['chapter_word_count_text']!,
          _chapterWordCountTextMeta,
        ),
      );
    }
    if (data.containsKey('chapter_word_count')) {
      context.handle(
        _chapterWordCountMeta,
        chapterWordCount.isAcceptableOrUnknown(
          data['chapter_word_count']!,
          _chapterWordCountMeta,
        ),
      );
    }
    if (data.containsKey('respond_time')) {
      context.handle(
        _respondTimeMeta,
        respondTime.isAcceptableOrUnknown(
          data['respond_time']!,
          _respondTimeMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookUrl};
  @override
  SearchBook map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SearchBook(
      bookUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_url'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      )!,
      originName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_name'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}type'],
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
      wordCount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word_count'],
      ),
      latestChapterTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}latest_chapter_title'],
      ),
      tocUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}toc_url'],
      )!,
      time: $SearchBooksTable.$convertertime.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}time'],
        )!,
      ),
      variable: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variable'],
      ),
      originOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}origin_order'],
      )!,
      chapterWordCountText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_word_count_text'],
      ),
      chapterWordCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter_word_count'],
      )!,
      respondTime: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}respond_time'],
      )!,
      createdAt: $SearchBooksTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $SearchBooksTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
    );
  }

  @override
  $SearchBooksTable createAlias(String alias) {
    return $SearchBooksTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertertime =
      const DateTimeMillisecondsConverter();
  static TypeConverter<DateTime, int> $convertercreatedAt =
      const DateTimeMillisecondsConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const DateTimeMillisecondsConverter();
}

class SearchBook extends DataClass implements Insertable<SearchBook> {
  final String bookUrl;
  final String origin;
  final String originName;
  final int type;
  final String name;
  final String author;
  final String? kind;
  final String? coverUrl;
  final String? intro;
  final String? wordCount;
  final String? latestChapterTitle;
  final String tocUrl;
  final DateTime time;
  final String? variable;
  final int originOrder;
  final String? chapterWordCountText;
  final int chapterWordCount;
  final int respondTime;
  final DateTime createdAt;
  final DateTime updatedAt;
  const SearchBook({
    required this.bookUrl,
    required this.origin,
    required this.originName,
    required this.type,
    required this.name,
    required this.author,
    this.kind,
    this.coverUrl,
    this.intro,
    this.wordCount,
    this.latestChapterTitle,
    required this.tocUrl,
    required this.time,
    this.variable,
    required this.originOrder,
    this.chapterWordCountText,
    required this.chapterWordCount,
    required this.respondTime,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_url'] = Variable<String>(bookUrl);
    map['origin'] = Variable<String>(origin);
    map['origin_name'] = Variable<String>(originName);
    map['type'] = Variable<int>(type);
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
    if (!nullToAbsent || wordCount != null) {
      map['word_count'] = Variable<String>(wordCount);
    }
    if (!nullToAbsent || latestChapterTitle != null) {
      map['latest_chapter_title'] = Variable<String>(latestChapterTitle);
    }
    map['toc_url'] = Variable<String>(tocUrl);
    {
      map['time'] = Variable<int>($SearchBooksTable.$convertertime.toSql(time));
    }
    if (!nullToAbsent || variable != null) {
      map['variable'] = Variable<String>(variable);
    }
    map['origin_order'] = Variable<int>(originOrder);
    if (!nullToAbsent || chapterWordCountText != null) {
      map['chapter_word_count_text'] = Variable<String>(chapterWordCountText);
    }
    map['chapter_word_count'] = Variable<int>(chapterWordCount);
    map['respond_time'] = Variable<int>(respondTime);
    {
      map['created_at'] = Variable<int>(
        $SearchBooksTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $SearchBooksTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    return map;
  }

  SearchBooksCompanion toCompanion(bool nullToAbsent) {
    return SearchBooksCompanion(
      bookUrl: Value(bookUrl),
      origin: Value(origin),
      originName: Value(originName),
      type: Value(type),
      name: Value(name),
      author: Value(author),
      kind: kind == null && nullToAbsent ? const Value.absent() : Value(kind),
      coverUrl: coverUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(coverUrl),
      intro: intro == null && nullToAbsent
          ? const Value.absent()
          : Value(intro),
      wordCount: wordCount == null && nullToAbsent
          ? const Value.absent()
          : Value(wordCount),
      latestChapterTitle: latestChapterTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(latestChapterTitle),
      tocUrl: Value(tocUrl),
      time: Value(time),
      variable: variable == null && nullToAbsent
          ? const Value.absent()
          : Value(variable),
      originOrder: Value(originOrder),
      chapterWordCountText: chapterWordCountText == null && nullToAbsent
          ? const Value.absent()
          : Value(chapterWordCountText),
      chapterWordCount: Value(chapterWordCount),
      respondTime: Value(respondTime),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory SearchBook.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SearchBook(
      bookUrl: serializer.fromJson<String>(json['bookUrl']),
      origin: serializer.fromJson<String>(json['origin']),
      originName: serializer.fromJson<String>(json['originName']),
      type: serializer.fromJson<int>(json['type']),
      name: serializer.fromJson<String>(json['name']),
      author: serializer.fromJson<String>(json['author']),
      kind: serializer.fromJson<String?>(json['kind']),
      coverUrl: serializer.fromJson<String?>(json['coverUrl']),
      intro: serializer.fromJson<String?>(json['intro']),
      wordCount: serializer.fromJson<String?>(json['wordCount']),
      latestChapterTitle: serializer.fromJson<String?>(
        json['latestChapterTitle'],
      ),
      tocUrl: serializer.fromJson<String>(json['tocUrl']),
      time: serializer.fromJson<DateTime>(json['time']),
      variable: serializer.fromJson<String?>(json['variable']),
      originOrder: serializer.fromJson<int>(json['originOrder']),
      chapterWordCountText: serializer.fromJson<String?>(
        json['chapterWordCountText'],
      ),
      chapterWordCount: serializer.fromJson<int>(json['chapterWordCount']),
      respondTime: serializer.fromJson<int>(json['respondTime']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bookUrl': serializer.toJson<String>(bookUrl),
      'origin': serializer.toJson<String>(origin),
      'originName': serializer.toJson<String>(originName),
      'type': serializer.toJson<int>(type),
      'name': serializer.toJson<String>(name),
      'author': serializer.toJson<String>(author),
      'kind': serializer.toJson<String?>(kind),
      'coverUrl': serializer.toJson<String?>(coverUrl),
      'intro': serializer.toJson<String?>(intro),
      'wordCount': serializer.toJson<String?>(wordCount),
      'latestChapterTitle': serializer.toJson<String?>(latestChapterTitle),
      'tocUrl': serializer.toJson<String>(tocUrl),
      'time': serializer.toJson<DateTime>(time),
      'variable': serializer.toJson<String?>(variable),
      'originOrder': serializer.toJson<int>(originOrder),
      'chapterWordCountText': serializer.toJson<String?>(chapterWordCountText),
      'chapterWordCount': serializer.toJson<int>(chapterWordCount),
      'respondTime': serializer.toJson<int>(respondTime),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SearchBook copyWith({
    String? bookUrl,
    String? origin,
    String? originName,
    int? type,
    String? name,
    String? author,
    Value<String?> kind = const Value.absent(),
    Value<String?> coverUrl = const Value.absent(),
    Value<String?> intro = const Value.absent(),
    Value<String?> wordCount = const Value.absent(),
    Value<String?> latestChapterTitle = const Value.absent(),
    String? tocUrl,
    DateTime? time,
    Value<String?> variable = const Value.absent(),
    int? originOrder,
    Value<String?> chapterWordCountText = const Value.absent(),
    int? chapterWordCount,
    int? respondTime,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => SearchBook(
    bookUrl: bookUrl ?? this.bookUrl,
    origin: origin ?? this.origin,
    originName: originName ?? this.originName,
    type: type ?? this.type,
    name: name ?? this.name,
    author: author ?? this.author,
    kind: kind.present ? kind.value : this.kind,
    coverUrl: coverUrl.present ? coverUrl.value : this.coverUrl,
    intro: intro.present ? intro.value : this.intro,
    wordCount: wordCount.present ? wordCount.value : this.wordCount,
    latestChapterTitle: latestChapterTitle.present
        ? latestChapterTitle.value
        : this.latestChapterTitle,
    tocUrl: tocUrl ?? this.tocUrl,
    time: time ?? this.time,
    variable: variable.present ? variable.value : this.variable,
    originOrder: originOrder ?? this.originOrder,
    chapterWordCountText: chapterWordCountText.present
        ? chapterWordCountText.value
        : this.chapterWordCountText,
    chapterWordCount: chapterWordCount ?? this.chapterWordCount,
    respondTime: respondTime ?? this.respondTime,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SearchBook copyWithCompanion(SearchBooksCompanion data) {
    return SearchBook(
      bookUrl: data.bookUrl.present ? data.bookUrl.value : this.bookUrl,
      origin: data.origin.present ? data.origin.value : this.origin,
      originName: data.originName.present
          ? data.originName.value
          : this.originName,
      type: data.type.present ? data.type.value : this.type,
      name: data.name.present ? data.name.value : this.name,
      author: data.author.present ? data.author.value : this.author,
      kind: data.kind.present ? data.kind.value : this.kind,
      coverUrl: data.coverUrl.present ? data.coverUrl.value : this.coverUrl,
      intro: data.intro.present ? data.intro.value : this.intro,
      wordCount: data.wordCount.present ? data.wordCount.value : this.wordCount,
      latestChapterTitle: data.latestChapterTitle.present
          ? data.latestChapterTitle.value
          : this.latestChapterTitle,
      tocUrl: data.tocUrl.present ? data.tocUrl.value : this.tocUrl,
      time: data.time.present ? data.time.value : this.time,
      variable: data.variable.present ? data.variable.value : this.variable,
      originOrder: data.originOrder.present
          ? data.originOrder.value
          : this.originOrder,
      chapterWordCountText: data.chapterWordCountText.present
          ? data.chapterWordCountText.value
          : this.chapterWordCountText,
      chapterWordCount: data.chapterWordCount.present
          ? data.chapterWordCount.value
          : this.chapterWordCount,
      respondTime: data.respondTime.present
          ? data.respondTime.value
          : this.respondTime,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SearchBook(')
          ..write('bookUrl: $bookUrl, ')
          ..write('origin: $origin, ')
          ..write('originName: $originName, ')
          ..write('type: $type, ')
          ..write('name: $name, ')
          ..write('author: $author, ')
          ..write('kind: $kind, ')
          ..write('coverUrl: $coverUrl, ')
          ..write('intro: $intro, ')
          ..write('wordCount: $wordCount, ')
          ..write('latestChapterTitle: $latestChapterTitle, ')
          ..write('tocUrl: $tocUrl, ')
          ..write('time: $time, ')
          ..write('variable: $variable, ')
          ..write('originOrder: $originOrder, ')
          ..write('chapterWordCountText: $chapterWordCountText, ')
          ..write('chapterWordCount: $chapterWordCount, ')
          ..write('respondTime: $respondTime, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bookUrl,
    origin,
    originName,
    type,
    name,
    author,
    kind,
    coverUrl,
    intro,
    wordCount,
    latestChapterTitle,
    tocUrl,
    time,
    variable,
    originOrder,
    chapterWordCountText,
    chapterWordCount,
    respondTime,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SearchBook &&
          other.bookUrl == this.bookUrl &&
          other.origin == this.origin &&
          other.originName == this.originName &&
          other.type == this.type &&
          other.name == this.name &&
          other.author == this.author &&
          other.kind == this.kind &&
          other.coverUrl == this.coverUrl &&
          other.intro == this.intro &&
          other.wordCount == this.wordCount &&
          other.latestChapterTitle == this.latestChapterTitle &&
          other.tocUrl == this.tocUrl &&
          other.time == this.time &&
          other.variable == this.variable &&
          other.originOrder == this.originOrder &&
          other.chapterWordCountText == this.chapterWordCountText &&
          other.chapterWordCount == this.chapterWordCount &&
          other.respondTime == this.respondTime &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SearchBooksCompanion extends UpdateCompanion<SearchBook> {
  final Value<String> bookUrl;
  final Value<String> origin;
  final Value<String> originName;
  final Value<int> type;
  final Value<String> name;
  final Value<String> author;
  final Value<String?> kind;
  final Value<String?> coverUrl;
  final Value<String?> intro;
  final Value<String?> wordCount;
  final Value<String?> latestChapterTitle;
  final Value<String> tocUrl;
  final Value<DateTime> time;
  final Value<String?> variable;
  final Value<int> originOrder;
  final Value<String?> chapterWordCountText;
  final Value<int> chapterWordCount;
  final Value<int> respondTime;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SearchBooksCompanion({
    this.bookUrl = const Value.absent(),
    this.origin = const Value.absent(),
    this.originName = const Value.absent(),
    this.type = const Value.absent(),
    this.name = const Value.absent(),
    this.author = const Value.absent(),
    this.kind = const Value.absent(),
    this.coverUrl = const Value.absent(),
    this.intro = const Value.absent(),
    this.wordCount = const Value.absent(),
    this.latestChapterTitle = const Value.absent(),
    this.tocUrl = const Value.absent(),
    this.time = const Value.absent(),
    this.variable = const Value.absent(),
    this.originOrder = const Value.absent(),
    this.chapterWordCountText = const Value.absent(),
    this.chapterWordCount = const Value.absent(),
    this.respondTime = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SearchBooksCompanion.insert({
    required String bookUrl,
    required String origin,
    this.originName = const Value.absent(),
    this.type = const Value.absent(),
    this.name = const Value.absent(),
    this.author = const Value.absent(),
    this.kind = const Value.absent(),
    this.coverUrl = const Value.absent(),
    this.intro = const Value.absent(),
    this.wordCount = const Value.absent(),
    this.latestChapterTitle = const Value.absent(),
    this.tocUrl = const Value.absent(),
    required DateTime time,
    this.variable = const Value.absent(),
    this.originOrder = const Value.absent(),
    this.chapterWordCountText = const Value.absent(),
    this.chapterWordCount = const Value.absent(),
    this.respondTime = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : bookUrl = Value(bookUrl),
       origin = Value(origin),
       time = Value(time),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<SearchBook> custom({
    Expression<String>? bookUrl,
    Expression<String>? origin,
    Expression<String>? originName,
    Expression<int>? type,
    Expression<String>? name,
    Expression<String>? author,
    Expression<String>? kind,
    Expression<String>? coverUrl,
    Expression<String>? intro,
    Expression<String>? wordCount,
    Expression<String>? latestChapterTitle,
    Expression<String>? tocUrl,
    Expression<int>? time,
    Expression<String>? variable,
    Expression<int>? originOrder,
    Expression<String>? chapterWordCountText,
    Expression<int>? chapterWordCount,
    Expression<int>? respondTime,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookUrl != null) 'book_url': bookUrl,
      if (origin != null) 'origin': origin,
      if (originName != null) 'origin_name': originName,
      if (type != null) 'type': type,
      if (name != null) 'name': name,
      if (author != null) 'author': author,
      if (kind != null) 'kind': kind,
      if (coverUrl != null) 'cover_url': coverUrl,
      if (intro != null) 'intro': intro,
      if (wordCount != null) 'word_count': wordCount,
      if (latestChapterTitle != null)
        'latest_chapter_title': latestChapterTitle,
      if (tocUrl != null) 'toc_url': tocUrl,
      if (time != null) 'time': time,
      if (variable != null) 'variable': variable,
      if (originOrder != null) 'origin_order': originOrder,
      if (chapterWordCountText != null)
        'chapter_word_count_text': chapterWordCountText,
      if (chapterWordCount != null) 'chapter_word_count': chapterWordCount,
      if (respondTime != null) 'respond_time': respondTime,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SearchBooksCompanion copyWith({
    Value<String>? bookUrl,
    Value<String>? origin,
    Value<String>? originName,
    Value<int>? type,
    Value<String>? name,
    Value<String>? author,
    Value<String?>? kind,
    Value<String?>? coverUrl,
    Value<String?>? intro,
    Value<String?>? wordCount,
    Value<String?>? latestChapterTitle,
    Value<String>? tocUrl,
    Value<DateTime>? time,
    Value<String?>? variable,
    Value<int>? originOrder,
    Value<String?>? chapterWordCountText,
    Value<int>? chapterWordCount,
    Value<int>? respondTime,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return SearchBooksCompanion(
      bookUrl: bookUrl ?? this.bookUrl,
      origin: origin ?? this.origin,
      originName: originName ?? this.originName,
      type: type ?? this.type,
      name: name ?? this.name,
      author: author ?? this.author,
      kind: kind ?? this.kind,
      coverUrl: coverUrl ?? this.coverUrl,
      intro: intro ?? this.intro,
      wordCount: wordCount ?? this.wordCount,
      latestChapterTitle: latestChapterTitle ?? this.latestChapterTitle,
      tocUrl: tocUrl ?? this.tocUrl,
      time: time ?? this.time,
      variable: variable ?? this.variable,
      originOrder: originOrder ?? this.originOrder,
      chapterWordCountText: chapterWordCountText ?? this.chapterWordCountText,
      chapterWordCount: chapterWordCount ?? this.chapterWordCount,
      respondTime: respondTime ?? this.respondTime,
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
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (originName.present) {
      map['origin_name'] = Variable<String>(originName.value);
    }
    if (type.present) {
      map['type'] = Variable<int>(type.value);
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
    if (wordCount.present) {
      map['word_count'] = Variable<String>(wordCount.value);
    }
    if (latestChapterTitle.present) {
      map['latest_chapter_title'] = Variable<String>(latestChapterTitle.value);
    }
    if (tocUrl.present) {
      map['toc_url'] = Variable<String>(tocUrl.value);
    }
    if (time.present) {
      map['time'] = Variable<int>(
        $SearchBooksTable.$convertertime.toSql(time.value),
      );
    }
    if (variable.present) {
      map['variable'] = Variable<String>(variable.value);
    }
    if (originOrder.present) {
      map['origin_order'] = Variable<int>(originOrder.value);
    }
    if (chapterWordCountText.present) {
      map['chapter_word_count_text'] = Variable<String>(
        chapterWordCountText.value,
      );
    }
    if (chapterWordCount.present) {
      map['chapter_word_count'] = Variable<int>(chapterWordCount.value);
    }
    if (respondTime.present) {
      map['respond_time'] = Variable<int>(respondTime.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $SearchBooksTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $SearchBooksTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SearchBooksCompanion(')
          ..write('bookUrl: $bookUrl, ')
          ..write('origin: $origin, ')
          ..write('originName: $originName, ')
          ..write('type: $type, ')
          ..write('name: $name, ')
          ..write('author: $author, ')
          ..write('kind: $kind, ')
          ..write('coverUrl: $coverUrl, ')
          ..write('intro: $intro, ')
          ..write('wordCount: $wordCount, ')
          ..write('latestChapterTitle: $latestChapterTitle, ')
          ..write('tocUrl: $tocUrl, ')
          ..write('time: $time, ')
          ..write('variable: $variable, ')
          ..write('originOrder: $originOrder, ')
          ..write('chapterWordCountText: $chapterWordCountText, ')
          ..write('chapterWordCount: $chapterWordCount, ')
          ..write('respondTime: $respondTime, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReadRecordsTable extends ReadRecords
    with TableInfo<$ReadRecordsTable, ReadRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookNameMeta = const VerificationMeta(
    'bookName',
  );
  @override
  late final GeneratedColumn<String> bookName = GeneratedColumn<String>(
    'book_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readTimeMeta = const VerificationMeta(
    'readTime',
  );
  @override
  late final GeneratedColumn<BigInt> readTime = GeneratedColumn<BigInt>(
    'read_time',
    aliasedName,
    false,
    type: DriftSqlType.bigInt,
    requiredDuringInsert: false,
    defaultValue: Constant<BigInt>(BigInt.zero),
  );
  static const VerificationMeta _lastReadMeta = const VerificationMeta(
    'lastRead',
  );
  @override
  late final GeneratedColumn<BigInt> lastRead = GeneratedColumn<BigInt>(
    'last_read',
    aliasedName,
    false,
    type: DriftSqlType.bigInt,
    requiredDuringInsert: false,
    defaultValue: Constant<BigInt>(BigInt.zero),
  );
  @override
  List<GeneratedColumn> get $columns => [
    deviceId,
    bookName,
    readTime,
    lastRead,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'readRecord';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('book_name')) {
      context.handle(
        _bookNameMeta,
        bookName.isAcceptableOrUnknown(data['book_name']!, _bookNameMeta),
      );
    } else if (isInserting) {
      context.missing(_bookNameMeta);
    }
    if (data.containsKey('read_time')) {
      context.handle(
        _readTimeMeta,
        readTime.isAcceptableOrUnknown(data['read_time']!, _readTimeMeta),
      );
    }
    if (data.containsKey('last_read')) {
      context.handle(
        _lastReadMeta,
        lastRead.isAcceptableOrUnknown(data['last_read']!, _lastReadMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {deviceId, bookName};
  @override
  ReadRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadRecord(
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      bookName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_name'],
      )!,
      readTime: attachedDatabase.typeMapping.read(
        DriftSqlType.bigInt,
        data['${effectivePrefix}read_time'],
      )!,
      lastRead: attachedDatabase.typeMapping.read(
        DriftSqlType.bigInt,
        data['${effectivePrefix}last_read'],
      )!,
    );
  }

  @override
  $ReadRecordsTable createAlias(String alias) {
    return $ReadRecordsTable(attachedDatabase, alias);
  }
}

class ReadRecord extends DataClass implements Insertable<ReadRecord> {
  final String deviceId;
  final String bookName;
  final BigInt readTime;
  final BigInt lastRead;
  const ReadRecord({
    required this.deviceId,
    required this.bookName,
    required this.readTime,
    required this.lastRead,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['device_id'] = Variable<String>(deviceId);
    map['book_name'] = Variable<String>(bookName);
    map['read_time'] = Variable<BigInt>(readTime);
    map['last_read'] = Variable<BigInt>(lastRead);
    return map;
  }

  ReadRecordsCompanion toCompanion(bool nullToAbsent) {
    return ReadRecordsCompanion(
      deviceId: Value(deviceId),
      bookName: Value(bookName),
      readTime: Value(readTime),
      lastRead: Value(lastRead),
    );
  }

  factory ReadRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadRecord(
      deviceId: serializer.fromJson<String>(json['deviceId']),
      bookName: serializer.fromJson<String>(json['bookName']),
      readTime: serializer.fromJson<BigInt>(json['readTime']),
      lastRead: serializer.fromJson<BigInt>(json['lastRead']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'deviceId': serializer.toJson<String>(deviceId),
      'bookName': serializer.toJson<String>(bookName),
      'readTime': serializer.toJson<BigInt>(readTime),
      'lastRead': serializer.toJson<BigInt>(lastRead),
    };
  }

  ReadRecord copyWith({
    String? deviceId,
    String? bookName,
    BigInt? readTime,
    BigInt? lastRead,
  }) => ReadRecord(
    deviceId: deviceId ?? this.deviceId,
    bookName: bookName ?? this.bookName,
    readTime: readTime ?? this.readTime,
    lastRead: lastRead ?? this.lastRead,
  );
  ReadRecord copyWithCompanion(ReadRecordsCompanion data) {
    return ReadRecord(
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      bookName: data.bookName.present ? data.bookName.value : this.bookName,
      readTime: data.readTime.present ? data.readTime.value : this.readTime,
      lastRead: data.lastRead.present ? data.lastRead.value : this.lastRead,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadRecord(')
          ..write('deviceId: $deviceId, ')
          ..write('bookName: $bookName, ')
          ..write('readTime: $readTime, ')
          ..write('lastRead: $lastRead')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(deviceId, bookName, readTime, lastRead);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadRecord &&
          other.deviceId == this.deviceId &&
          other.bookName == this.bookName &&
          other.readTime == this.readTime &&
          other.lastRead == this.lastRead);
}

class ReadRecordsCompanion extends UpdateCompanion<ReadRecord> {
  final Value<String> deviceId;
  final Value<String> bookName;
  final Value<BigInt> readTime;
  final Value<BigInt> lastRead;
  final Value<int> rowid;
  const ReadRecordsCompanion({
    this.deviceId = const Value.absent(),
    this.bookName = const Value.absent(),
    this.readTime = const Value.absent(),
    this.lastRead = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReadRecordsCompanion.insert({
    required String deviceId,
    required String bookName,
    this.readTime = const Value.absent(),
    this.lastRead = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : deviceId = Value(deviceId),
       bookName = Value(bookName);
  static Insertable<ReadRecord> custom({
    Expression<String>? deviceId,
    Expression<String>? bookName,
    Expression<BigInt>? readTime,
    Expression<BigInt>? lastRead,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (deviceId != null) 'device_id': deviceId,
      if (bookName != null) 'book_name': bookName,
      if (readTime != null) 'read_time': readTime,
      if (lastRead != null) 'last_read': lastRead,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReadRecordsCompanion copyWith({
    Value<String>? deviceId,
    Value<String>? bookName,
    Value<BigInt>? readTime,
    Value<BigInt>? lastRead,
    Value<int>? rowid,
  }) {
    return ReadRecordsCompanion(
      deviceId: deviceId ?? this.deviceId,
      bookName: bookName ?? this.bookName,
      readTime: readTime ?? this.readTime,
      lastRead: lastRead ?? this.lastRead,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (bookName.present) {
      map['book_name'] = Variable<String>(bookName.value);
    }
    if (readTime.present) {
      map['read_time'] = Variable<BigInt>(readTime.value);
    }
    if (lastRead.present) {
      map['last_read'] = Variable<BigInt>(lastRead.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadRecordsCompanion(')
          ..write('deviceId: $deviceId, ')
          ..write('bookName: $bookName, ')
          ..write('readTime: $readTime, ')
          ..write('lastRead: $lastRead, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HttpTTSTable extends HttpTTS with TableInfo<$HttpTTSTable, HttpTTSData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HttpTTSTable(this.attachedDatabase, [this._alias]);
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
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
  );
  static const VerificationMeta _contentTypeMeta = const VerificationMeta(
    'contentType',
  );
  @override
  late final GeneratedColumn<String> contentType = GeneratedColumn<String>(
    'content_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _concurrentRateMeta = const VerificationMeta(
    'concurrentRate',
  );
  @override
  late final GeneratedColumn<String> concurrentRate = GeneratedColumn<String>(
    'concurrent_rate',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('0'),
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
  static const VerificationMeta _loginUiMeta = const VerificationMeta(
    'loginUi',
  );
  @override
  late final GeneratedColumn<String> loginUi = GeneratedColumn<String>(
    'login_ui',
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
  static const VerificationMeta _jsLibMeta = const VerificationMeta('jsLib');
  @override
  late final GeneratedColumn<String> jsLib = GeneratedColumn<String>(
    'js_lib',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<bool, int> enabledCookieJar =
      GeneratedColumn<int>(
        'enabled_cookie_jar',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant<int>(0),
      ).withConverter<bool>($HttpTTSTable.$converterenabledCookieJar);
  static const VerificationMeta _loginCheckJsMeta = const VerificationMeta(
    'loginCheckJs',
  );
  @override
  late final GeneratedColumn<String> loginCheckJs = GeneratedColumn<String>(
    'login_check_js',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastUpdateTimeMeta = const VerificationMeta(
    'lastUpdateTime',
  );
  @override
  late final GeneratedColumn<BigInt> lastUpdateTime = GeneratedColumn<BigInt>(
    'last_update_time',
    aliasedName,
    false,
    type: DriftSqlType.bigInt,
    requiredDuringInsert: false,
    defaultValue: Constant<BigInt>(BigInt.zero),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    url,
    contentType,
    concurrentRate,
    loginUrl,
    loginUi,
    header,
    jsLib,
    enabledCookieJar,
    loginCheckJs,
    lastUpdateTime,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'httpTTS';
  @override
  VerificationContext validateIntegrity(
    Insertable<HttpTTSData> instance, {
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
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    }
    if (data.containsKey('content_type')) {
      context.handle(
        _contentTypeMeta,
        contentType.isAcceptableOrUnknown(
          data['content_type']!,
          _contentTypeMeta,
        ),
      );
    }
    if (data.containsKey('concurrent_rate')) {
      context.handle(
        _concurrentRateMeta,
        concurrentRate.isAcceptableOrUnknown(
          data['concurrent_rate']!,
          _concurrentRateMeta,
        ),
      );
    }
    if (data.containsKey('login_url')) {
      context.handle(
        _loginUrlMeta,
        loginUrl.isAcceptableOrUnknown(data['login_url']!, _loginUrlMeta),
      );
    }
    if (data.containsKey('login_ui')) {
      context.handle(
        _loginUiMeta,
        loginUi.isAcceptableOrUnknown(data['login_ui']!, _loginUiMeta),
      );
    }
    if (data.containsKey('header')) {
      context.handle(
        _headerMeta,
        header.isAcceptableOrUnknown(data['header']!, _headerMeta),
      );
    }
    if (data.containsKey('js_lib')) {
      context.handle(
        _jsLibMeta,
        jsLib.isAcceptableOrUnknown(data['js_lib']!, _jsLibMeta),
      );
    }
    if (data.containsKey('login_check_js')) {
      context.handle(
        _loginCheckJsMeta,
        loginCheckJs.isAcceptableOrUnknown(
          data['login_check_js']!,
          _loginCheckJsMeta,
        ),
      );
    }
    if (data.containsKey('last_update_time')) {
      context.handle(
        _lastUpdateTimeMeta,
        lastUpdateTime.isAcceptableOrUnknown(
          data['last_update_time']!,
          _lastUpdateTimeMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HttpTTSData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HttpTTSData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.bigInt,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      contentType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_type'],
      ),
      concurrentRate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}concurrent_rate'],
      )!,
      loginUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}login_url'],
      ),
      loginUi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}login_ui'],
      ),
      header: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}header'],
      ),
      jsLib: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}js_lib'],
      ),
      enabledCookieJar: $HttpTTSTable.$converterenabledCookieJar.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}enabled_cookie_jar'],
        )!,
      ),
      loginCheckJs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}login_check_js'],
      ),
      lastUpdateTime: attachedDatabase.typeMapping.read(
        DriftSqlType.bigInt,
        data['${effectivePrefix}last_update_time'],
      )!,
    );
  }

  @override
  $HttpTTSTable createAlias(String alias) {
    return $HttpTTSTable(attachedDatabase, alias);
  }

  static TypeConverter<bool, int> $converterenabledCookieJar =
      const BoolIntConverter();
}

class HttpTTSData extends DataClass implements Insertable<HttpTTSData> {
  final BigInt id;
  final String name;
  final String url;
  final String? contentType;
  final String concurrentRate;
  final String? loginUrl;
  final String? loginUi;
  final String? header;
  final String? jsLib;
  final bool enabledCookieJar;
  final String? loginCheckJs;
  final BigInt lastUpdateTime;
  const HttpTTSData({
    required this.id,
    required this.name,
    required this.url,
    this.contentType,
    required this.concurrentRate,
    this.loginUrl,
    this.loginUi,
    this.header,
    this.jsLib,
    required this.enabledCookieJar,
    this.loginCheckJs,
    required this.lastUpdateTime,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<BigInt>(id);
    map['name'] = Variable<String>(name);
    map['url'] = Variable<String>(url);
    if (!nullToAbsent || contentType != null) {
      map['content_type'] = Variable<String>(contentType);
    }
    map['concurrent_rate'] = Variable<String>(concurrentRate);
    if (!nullToAbsent || loginUrl != null) {
      map['login_url'] = Variable<String>(loginUrl);
    }
    if (!nullToAbsent || loginUi != null) {
      map['login_ui'] = Variable<String>(loginUi);
    }
    if (!nullToAbsent || header != null) {
      map['header'] = Variable<String>(header);
    }
    if (!nullToAbsent || jsLib != null) {
      map['js_lib'] = Variable<String>(jsLib);
    }
    {
      map['enabled_cookie_jar'] = Variable<int>(
        $HttpTTSTable.$converterenabledCookieJar.toSql(enabledCookieJar),
      );
    }
    if (!nullToAbsent || loginCheckJs != null) {
      map['login_check_js'] = Variable<String>(loginCheckJs);
    }
    map['last_update_time'] = Variable<BigInt>(lastUpdateTime);
    return map;
  }

  HttpTTSCompanion toCompanion(bool nullToAbsent) {
    return HttpTTSCompanion(
      id: Value(id),
      name: Value(name),
      url: Value(url),
      contentType: contentType == null && nullToAbsent
          ? const Value.absent()
          : Value(contentType),
      concurrentRate: Value(concurrentRate),
      loginUrl: loginUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(loginUrl),
      loginUi: loginUi == null && nullToAbsent
          ? const Value.absent()
          : Value(loginUi),
      header: header == null && nullToAbsent
          ? const Value.absent()
          : Value(header),
      jsLib: jsLib == null && nullToAbsent
          ? const Value.absent()
          : Value(jsLib),
      enabledCookieJar: Value(enabledCookieJar),
      loginCheckJs: loginCheckJs == null && nullToAbsent
          ? const Value.absent()
          : Value(loginCheckJs),
      lastUpdateTime: Value(lastUpdateTime),
    );
  }

  factory HttpTTSData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HttpTTSData(
      id: serializer.fromJson<BigInt>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      url: serializer.fromJson<String>(json['url']),
      contentType: serializer.fromJson<String?>(json['contentType']),
      concurrentRate: serializer.fromJson<String>(json['concurrentRate']),
      loginUrl: serializer.fromJson<String?>(json['loginUrl']),
      loginUi: serializer.fromJson<String?>(json['loginUi']),
      header: serializer.fromJson<String?>(json['header']),
      jsLib: serializer.fromJson<String?>(json['jsLib']),
      enabledCookieJar: serializer.fromJson<bool>(json['enabledCookieJar']),
      loginCheckJs: serializer.fromJson<String?>(json['loginCheckJs']),
      lastUpdateTime: serializer.fromJson<BigInt>(json['lastUpdateTime']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<BigInt>(id),
      'name': serializer.toJson<String>(name),
      'url': serializer.toJson<String>(url),
      'contentType': serializer.toJson<String?>(contentType),
      'concurrentRate': serializer.toJson<String>(concurrentRate),
      'loginUrl': serializer.toJson<String?>(loginUrl),
      'loginUi': serializer.toJson<String?>(loginUi),
      'header': serializer.toJson<String?>(header),
      'jsLib': serializer.toJson<String?>(jsLib),
      'enabledCookieJar': serializer.toJson<bool>(enabledCookieJar),
      'loginCheckJs': serializer.toJson<String?>(loginCheckJs),
      'lastUpdateTime': serializer.toJson<BigInt>(lastUpdateTime),
    };
  }

  HttpTTSData copyWith({
    BigInt? id,
    String? name,
    String? url,
    Value<String?> contentType = const Value.absent(),
    String? concurrentRate,
    Value<String?> loginUrl = const Value.absent(),
    Value<String?> loginUi = const Value.absent(),
    Value<String?> header = const Value.absent(),
    Value<String?> jsLib = const Value.absent(),
    bool? enabledCookieJar,
    Value<String?> loginCheckJs = const Value.absent(),
    BigInt? lastUpdateTime,
  }) => HttpTTSData(
    id: id ?? this.id,
    name: name ?? this.name,
    url: url ?? this.url,
    contentType: contentType.present ? contentType.value : this.contentType,
    concurrentRate: concurrentRate ?? this.concurrentRate,
    loginUrl: loginUrl.present ? loginUrl.value : this.loginUrl,
    loginUi: loginUi.present ? loginUi.value : this.loginUi,
    header: header.present ? header.value : this.header,
    jsLib: jsLib.present ? jsLib.value : this.jsLib,
    enabledCookieJar: enabledCookieJar ?? this.enabledCookieJar,
    loginCheckJs: loginCheckJs.present ? loginCheckJs.value : this.loginCheckJs,
    lastUpdateTime: lastUpdateTime ?? this.lastUpdateTime,
  );
  HttpTTSData copyWithCompanion(HttpTTSCompanion data) {
    return HttpTTSData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      url: data.url.present ? data.url.value : this.url,
      contentType: data.contentType.present
          ? data.contentType.value
          : this.contentType,
      concurrentRate: data.concurrentRate.present
          ? data.concurrentRate.value
          : this.concurrentRate,
      loginUrl: data.loginUrl.present ? data.loginUrl.value : this.loginUrl,
      loginUi: data.loginUi.present ? data.loginUi.value : this.loginUi,
      header: data.header.present ? data.header.value : this.header,
      jsLib: data.jsLib.present ? data.jsLib.value : this.jsLib,
      enabledCookieJar: data.enabledCookieJar.present
          ? data.enabledCookieJar.value
          : this.enabledCookieJar,
      loginCheckJs: data.loginCheckJs.present
          ? data.loginCheckJs.value
          : this.loginCheckJs,
      lastUpdateTime: data.lastUpdateTime.present
          ? data.lastUpdateTime.value
          : this.lastUpdateTime,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HttpTTSData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('url: $url, ')
          ..write('contentType: $contentType, ')
          ..write('concurrentRate: $concurrentRate, ')
          ..write('loginUrl: $loginUrl, ')
          ..write('loginUi: $loginUi, ')
          ..write('header: $header, ')
          ..write('jsLib: $jsLib, ')
          ..write('enabledCookieJar: $enabledCookieJar, ')
          ..write('loginCheckJs: $loginCheckJs, ')
          ..write('lastUpdateTime: $lastUpdateTime')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    url,
    contentType,
    concurrentRate,
    loginUrl,
    loginUi,
    header,
    jsLib,
    enabledCookieJar,
    loginCheckJs,
    lastUpdateTime,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HttpTTSData &&
          other.id == this.id &&
          other.name == this.name &&
          other.url == this.url &&
          other.contentType == this.contentType &&
          other.concurrentRate == this.concurrentRate &&
          other.loginUrl == this.loginUrl &&
          other.loginUi == this.loginUi &&
          other.header == this.header &&
          other.jsLib == this.jsLib &&
          other.enabledCookieJar == this.enabledCookieJar &&
          other.loginCheckJs == this.loginCheckJs &&
          other.lastUpdateTime == this.lastUpdateTime);
}

class HttpTTSCompanion extends UpdateCompanion<HttpTTSData> {
  final Value<BigInt> id;
  final Value<String> name;
  final Value<String> url;
  final Value<String?> contentType;
  final Value<String> concurrentRate;
  final Value<String?> loginUrl;
  final Value<String?> loginUi;
  final Value<String?> header;
  final Value<String?> jsLib;
  final Value<bool> enabledCookieJar;
  final Value<String?> loginCheckJs;
  final Value<BigInt> lastUpdateTime;
  const HttpTTSCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.url = const Value.absent(),
    this.contentType = const Value.absent(),
    this.concurrentRate = const Value.absent(),
    this.loginUrl = const Value.absent(),
    this.loginUi = const Value.absent(),
    this.header = const Value.absent(),
    this.jsLib = const Value.absent(),
    this.enabledCookieJar = const Value.absent(),
    this.loginCheckJs = const Value.absent(),
    this.lastUpdateTime = const Value.absent(),
  });
  HttpTTSCompanion.insert({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.url = const Value.absent(),
    this.contentType = const Value.absent(),
    this.concurrentRate = const Value.absent(),
    this.loginUrl = const Value.absent(),
    this.loginUi = const Value.absent(),
    this.header = const Value.absent(),
    this.jsLib = const Value.absent(),
    this.enabledCookieJar = const Value.absent(),
    this.loginCheckJs = const Value.absent(),
    this.lastUpdateTime = const Value.absent(),
  });
  static Insertable<HttpTTSData> custom({
    Expression<BigInt>? id,
    Expression<String>? name,
    Expression<String>? url,
    Expression<String>? contentType,
    Expression<String>? concurrentRate,
    Expression<String>? loginUrl,
    Expression<String>? loginUi,
    Expression<String>? header,
    Expression<String>? jsLib,
    Expression<int>? enabledCookieJar,
    Expression<String>? loginCheckJs,
    Expression<BigInt>? lastUpdateTime,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (url != null) 'url': url,
      if (contentType != null) 'content_type': contentType,
      if (concurrentRate != null) 'concurrent_rate': concurrentRate,
      if (loginUrl != null) 'login_url': loginUrl,
      if (loginUi != null) 'login_ui': loginUi,
      if (header != null) 'header': header,
      if (jsLib != null) 'js_lib': jsLib,
      if (enabledCookieJar != null) 'enabled_cookie_jar': enabledCookieJar,
      if (loginCheckJs != null) 'login_check_js': loginCheckJs,
      if (lastUpdateTime != null) 'last_update_time': lastUpdateTime,
    });
  }

  HttpTTSCompanion copyWith({
    Value<BigInt>? id,
    Value<String>? name,
    Value<String>? url,
    Value<String?>? contentType,
    Value<String>? concurrentRate,
    Value<String?>? loginUrl,
    Value<String?>? loginUi,
    Value<String?>? header,
    Value<String?>? jsLib,
    Value<bool>? enabledCookieJar,
    Value<String?>? loginCheckJs,
    Value<BigInt>? lastUpdateTime,
  }) {
    return HttpTTSCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      url: url ?? this.url,
      contentType: contentType ?? this.contentType,
      concurrentRate: concurrentRate ?? this.concurrentRate,
      loginUrl: loginUrl ?? this.loginUrl,
      loginUi: loginUi ?? this.loginUi,
      header: header ?? this.header,
      jsLib: jsLib ?? this.jsLib,
      enabledCookieJar: enabledCookieJar ?? this.enabledCookieJar,
      loginCheckJs: loginCheckJs ?? this.loginCheckJs,
      lastUpdateTime: lastUpdateTime ?? this.lastUpdateTime,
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
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (contentType.present) {
      map['content_type'] = Variable<String>(contentType.value);
    }
    if (concurrentRate.present) {
      map['concurrent_rate'] = Variable<String>(concurrentRate.value);
    }
    if (loginUrl.present) {
      map['login_url'] = Variable<String>(loginUrl.value);
    }
    if (loginUi.present) {
      map['login_ui'] = Variable<String>(loginUi.value);
    }
    if (header.present) {
      map['header'] = Variable<String>(header.value);
    }
    if (jsLib.present) {
      map['js_lib'] = Variable<String>(jsLib.value);
    }
    if (enabledCookieJar.present) {
      map['enabled_cookie_jar'] = Variable<int>(
        $HttpTTSTable.$converterenabledCookieJar.toSql(enabledCookieJar.value),
      );
    }
    if (loginCheckJs.present) {
      map['login_check_js'] = Variable<String>(loginCheckJs.value);
    }
    if (lastUpdateTime.present) {
      map['last_update_time'] = Variable<BigInt>(lastUpdateTime.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HttpTTSCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('url: $url, ')
          ..write('contentType: $contentType, ')
          ..write('concurrentRate: $concurrentRate, ')
          ..write('loginUrl: $loginUrl, ')
          ..write('loginUi: $loginUi, ')
          ..write('header: $header, ')
          ..write('jsLib: $jsLib, ')
          ..write('enabledCookieJar: $enabledCookieJar, ')
          ..write('loginCheckJs: $loginCheckJs, ')
          ..write('lastUpdateTime: $lastUpdateTime')
          ..write(')'))
        .toString();
  }
}

class $ServersTable extends Servers with TableInfo<$ServersTable, Server> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ServersTable(this.attachedDatabase, [this._alias]);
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
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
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
  static const VerificationMeta _configMeta = const VerificationMeta('config');
  @override
  late final GeneratedColumn<String> config = GeneratedColumn<String>(
    'config',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortNumberMeta = const VerificationMeta(
    'sortNumber',
  );
  @override
  late final GeneratedColumn<int> sortNumber = GeneratedColumn<int>(
    'sort_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ServersTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ServersTable.$converterupdatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    type,
    config,
    sortNumber,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'servers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Server> instance, {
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
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('config')) {
      context.handle(
        _configMeta,
        config.isAcceptableOrUnknown(data['config']!, _configMeta),
      );
    }
    if (data.containsKey('sort_number')) {
      context.handle(
        _sortNumberMeta,
        sortNumber.isAcceptableOrUnknown(data['sort_number']!, _sortNumberMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Server map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Server(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.bigInt,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}type'],
      )!,
      config: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}config'],
      ),
      sortNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_number'],
      )!,
      createdAt: $ServersTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $ServersTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
    );
  }

  @override
  $ServersTable createAlias(String alias) {
    return $ServersTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const DateTimeMillisecondsConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const DateTimeMillisecondsConverter();
}

class Server extends DataClass implements Insertable<Server> {
  final BigInt id;
  final String name;
  final int type;
  final String? config;
  final int sortNumber;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Server({
    required this.id,
    required this.name,
    required this.type,
    this.config,
    required this.sortNumber,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<BigInt>(id);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<int>(type);
    if (!nullToAbsent || config != null) {
      map['config'] = Variable<String>(config);
    }
    map['sort_number'] = Variable<int>(sortNumber);
    {
      map['created_at'] = Variable<int>(
        $ServersTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $ServersTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    return map;
  }

  ServersCompanion toCompanion(bool nullToAbsent) {
    return ServersCompanion(
      id: Value(id),
      name: Value(name),
      type: Value(type),
      config: config == null && nullToAbsent
          ? const Value.absent()
          : Value(config),
      sortNumber: Value(sortNumber),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Server.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Server(
      id: serializer.fromJson<BigInt>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<int>(json['type']),
      config: serializer.fromJson<String?>(json['config']),
      sortNumber: serializer.fromJson<int>(json['sortNumber']),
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
      'type': serializer.toJson<int>(type),
      'config': serializer.toJson<String?>(config),
      'sortNumber': serializer.toJson<int>(sortNumber),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Server copyWith({
    BigInt? id,
    String? name,
    int? type,
    Value<String?> config = const Value.absent(),
    int? sortNumber,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Server(
    id: id ?? this.id,
    name: name ?? this.name,
    type: type ?? this.type,
    config: config.present ? config.value : this.config,
    sortNumber: sortNumber ?? this.sortNumber,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Server copyWithCompanion(ServersCompanion data) {
    return Server(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      config: data.config.present ? data.config.value : this.config,
      sortNumber: data.sortNumber.present
          ? data.sortNumber.value
          : this.sortNumber,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Server(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('config: $config, ')
          ..write('sortNumber: $sortNumber, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, type, config, sortNumber, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Server &&
          other.id == this.id &&
          other.name == this.name &&
          other.type == this.type &&
          other.config == this.config &&
          other.sortNumber == this.sortNumber &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ServersCompanion extends UpdateCompanion<Server> {
  final Value<BigInt> id;
  final Value<String> name;
  final Value<int> type;
  final Value<String?> config;
  final Value<int> sortNumber;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const ServersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.config = const Value.absent(),
    this.sortNumber = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ServersCompanion.insert({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.config = const Value.absent(),
    this.sortNumber = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Server> custom({
    Expression<BigInt>? id,
    Expression<String>? name,
    Expression<int>? type,
    Expression<String>? config,
    Expression<int>? sortNumber,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (config != null) 'config': config,
      if (sortNumber != null) 'sort_number': sortNumber,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ServersCompanion copyWith({
    Value<BigInt>? id,
    Value<String>? name,
    Value<int>? type,
    Value<String?>? config,
    Value<int>? sortNumber,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return ServersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      config: config ?? this.config,
      sortNumber: sortNumber ?? this.sortNumber,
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
    if (type.present) {
      map['type'] = Variable<int>(type.value);
    }
    if (config.present) {
      map['config'] = Variable<String>(config.value);
    }
    if (sortNumber.present) {
      map['sort_number'] = Variable<int>(sortNumber.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $ServersTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $ServersTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ServersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('config: $config, ')
          ..write('sortNumber: $sortNumber, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $DictRulesTable extends DictRules
    with TableInfo<$DictRulesTable, DictRule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DictRulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urlRuleMeta = const VerificationMeta(
    'urlRule',
  );
  @override
  late final GeneratedColumn<String> urlRule = GeneratedColumn<String>(
    'url_rule',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
  );
  static const VerificationMeta _showRuleMeta = const VerificationMeta(
    'showRule',
  );
  @override
  late final GeneratedColumn<String> showRule = GeneratedColumn<String>(
    'show_rule',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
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
      ).withConverter<bool>($DictRulesTable.$converterenabled);
  static const VerificationMeta _sortNumberMeta = const VerificationMeta(
    'sortNumber',
  );
  @override
  late final GeneratedColumn<int> sortNumber = GeneratedColumn<int>(
    'sort_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    name,
    urlRule,
    showRule,
    enabled,
    sortNumber,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dictRules';
  @override
  VerificationContext validateIntegrity(
    Insertable<DictRule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('url_rule')) {
      context.handle(
        _urlRuleMeta,
        urlRule.isAcceptableOrUnknown(data['url_rule']!, _urlRuleMeta),
      );
    }
    if (data.containsKey('show_rule')) {
      context.handle(
        _showRuleMeta,
        showRule.isAcceptableOrUnknown(data['show_rule']!, _showRuleMeta),
      );
    }
    if (data.containsKey('sort_number')) {
      context.handle(
        _sortNumberMeta,
        sortNumber.isAcceptableOrUnknown(data['sort_number']!, _sortNumberMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  DictRule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DictRule(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      urlRule: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url_rule'],
      )!,
      showRule: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}show_rule'],
      )!,
      enabled: $DictRulesTable.$converterenabled.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}enabled'],
        )!,
      ),
      sortNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_number'],
      )!,
    );
  }

  @override
  $DictRulesTable createAlias(String alias) {
    return $DictRulesTable(attachedDatabase, alias);
  }

  static TypeConverter<bool, int> $converterenabled = const BoolIntConverter();
}

class DictRule extends DataClass implements Insertable<DictRule> {
  final String name;
  final String urlRule;
  final String showRule;
  final bool enabled;
  final int sortNumber;
  const DictRule({
    required this.name,
    required this.urlRule,
    required this.showRule,
    required this.enabled,
    required this.sortNumber,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['url_rule'] = Variable<String>(urlRule);
    map['show_rule'] = Variable<String>(showRule);
    {
      map['enabled'] = Variable<int>(
        $DictRulesTable.$converterenabled.toSql(enabled),
      );
    }
    map['sort_number'] = Variable<int>(sortNumber);
    return map;
  }

  DictRulesCompanion toCompanion(bool nullToAbsent) {
    return DictRulesCompanion(
      name: Value(name),
      urlRule: Value(urlRule),
      showRule: Value(showRule),
      enabled: Value(enabled),
      sortNumber: Value(sortNumber),
    );
  }

  factory DictRule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DictRule(
      name: serializer.fromJson<String>(json['name']),
      urlRule: serializer.fromJson<String>(json['urlRule']),
      showRule: serializer.fromJson<String>(json['showRule']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      sortNumber: serializer.fromJson<int>(json['sortNumber']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'name': serializer.toJson<String>(name),
      'urlRule': serializer.toJson<String>(urlRule),
      'showRule': serializer.toJson<String>(showRule),
      'enabled': serializer.toJson<bool>(enabled),
      'sortNumber': serializer.toJson<int>(sortNumber),
    };
  }

  DictRule copyWith({
    String? name,
    String? urlRule,
    String? showRule,
    bool? enabled,
    int? sortNumber,
  }) => DictRule(
    name: name ?? this.name,
    urlRule: urlRule ?? this.urlRule,
    showRule: showRule ?? this.showRule,
    enabled: enabled ?? this.enabled,
    sortNumber: sortNumber ?? this.sortNumber,
  );
  DictRule copyWithCompanion(DictRulesCompanion data) {
    return DictRule(
      name: data.name.present ? data.name.value : this.name,
      urlRule: data.urlRule.present ? data.urlRule.value : this.urlRule,
      showRule: data.showRule.present ? data.showRule.value : this.showRule,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      sortNumber: data.sortNumber.present
          ? data.sortNumber.value
          : this.sortNumber,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DictRule(')
          ..write('name: $name, ')
          ..write('urlRule: $urlRule, ')
          ..write('showRule: $showRule, ')
          ..write('enabled: $enabled, ')
          ..write('sortNumber: $sortNumber')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(name, urlRule, showRule, enabled, sortNumber);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DictRule &&
          other.name == this.name &&
          other.urlRule == this.urlRule &&
          other.showRule == this.showRule &&
          other.enabled == this.enabled &&
          other.sortNumber == this.sortNumber);
}

class DictRulesCompanion extends UpdateCompanion<DictRule> {
  final Value<String> name;
  final Value<String> urlRule;
  final Value<String> showRule;
  final Value<bool> enabled;
  final Value<int> sortNumber;
  final Value<int> rowid;
  const DictRulesCompanion({
    this.name = const Value.absent(),
    this.urlRule = const Value.absent(),
    this.showRule = const Value.absent(),
    this.enabled = const Value.absent(),
    this.sortNumber = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DictRulesCompanion.insert({
    required String name,
    this.urlRule = const Value.absent(),
    this.showRule = const Value.absent(),
    this.enabled = const Value.absent(),
    this.sortNumber = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : name = Value(name);
  static Insertable<DictRule> custom({
    Expression<String>? name,
    Expression<String>? urlRule,
    Expression<String>? showRule,
    Expression<int>? enabled,
    Expression<int>? sortNumber,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (urlRule != null) 'url_rule': urlRule,
      if (showRule != null) 'show_rule': showRule,
      if (enabled != null) 'enabled': enabled,
      if (sortNumber != null) 'sort_number': sortNumber,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DictRulesCompanion copyWith({
    Value<String>? name,
    Value<String>? urlRule,
    Value<String>? showRule,
    Value<bool>? enabled,
    Value<int>? sortNumber,
    Value<int>? rowid,
  }) {
    return DictRulesCompanion(
      name: name ?? this.name,
      urlRule: urlRule ?? this.urlRule,
      showRule: showRule ?? this.showRule,
      enabled: enabled ?? this.enabled,
      sortNumber: sortNumber ?? this.sortNumber,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (urlRule.present) {
      map['url_rule'] = Variable<String>(urlRule.value);
    }
    if (showRule.present) {
      map['show_rule'] = Variable<String>(showRule.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<int>(
        $DictRulesTable.$converterenabled.toSql(enabled.value),
      );
    }
    if (sortNumber.present) {
      map['sort_number'] = Variable<int>(sortNumber.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DictRulesCompanion(')
          ..write('name: $name, ')
          ..write('urlRule: $urlRule, ')
          ..write('showRule: $showRule, ')
          ..write('enabled: $enabled, ')
          ..write('sortNumber: $sortNumber, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KeyboardAssistsTable extends KeyboardAssists
    with TableInfo<$KeyboardAssistsTable, KeyboardAssist> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KeyboardAssistsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
  );
  static const VerificationMeta _serialNoMeta = const VerificationMeta(
    'serialNo',
  );
  @override
  late final GeneratedColumn<int> serialNo = GeneratedColumn<int>(
    'serial_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  @override
  List<GeneratedColumn> get $columns => [type, key, value, serialNo];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'keyboardAssists';
  @override
  VerificationContext validateIntegrity(
    Insertable<KeyboardAssist> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    }
    if (data.containsKey('serial_no')) {
      context.handle(
        _serialNoMeta,
        serialNo.isAcceptableOrUnknown(data['serial_no']!, _serialNoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {type, key};
  @override
  KeyboardAssist map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KeyboardAssist(
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}type'],
      )!,
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      serialNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}serial_no'],
      )!,
    );
  }

  @override
  $KeyboardAssistsTable createAlias(String alias) {
    return $KeyboardAssistsTable(attachedDatabase, alias);
  }
}

class KeyboardAssist extends DataClass implements Insertable<KeyboardAssist> {
  final int type;
  final String key;
  final String value;
  final int serialNo;
  const KeyboardAssist({
    required this.type,
    required this.key,
    required this.value,
    required this.serialNo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['type'] = Variable<int>(type);
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    map['serial_no'] = Variable<int>(serialNo);
    return map;
  }

  KeyboardAssistsCompanion toCompanion(bool nullToAbsent) {
    return KeyboardAssistsCompanion(
      type: Value(type),
      key: Value(key),
      value: Value(value),
      serialNo: Value(serialNo),
    );
  }

  factory KeyboardAssist.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KeyboardAssist(
      type: serializer.fromJson<int>(json['type']),
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      serialNo: serializer.fromJson<int>(json['serialNo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'type': serializer.toJson<int>(type),
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'serialNo': serializer.toJson<int>(serialNo),
    };
  }

  KeyboardAssist copyWith({
    int? type,
    String? key,
    String? value,
    int? serialNo,
  }) => KeyboardAssist(
    type: type ?? this.type,
    key: key ?? this.key,
    value: value ?? this.value,
    serialNo: serialNo ?? this.serialNo,
  );
  KeyboardAssist copyWithCompanion(KeyboardAssistsCompanion data) {
    return KeyboardAssist(
      type: data.type.present ? data.type.value : this.type,
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      serialNo: data.serialNo.present ? data.serialNo.value : this.serialNo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KeyboardAssist(')
          ..write('type: $type, ')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('serialNo: $serialNo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(type, key, value, serialNo);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KeyboardAssist &&
          other.type == this.type &&
          other.key == this.key &&
          other.value == this.value &&
          other.serialNo == this.serialNo);
}

class KeyboardAssistsCompanion extends UpdateCompanion<KeyboardAssist> {
  final Value<int> type;
  final Value<String> key;
  final Value<String> value;
  final Value<int> serialNo;
  final Value<int> rowid;
  const KeyboardAssistsCompanion({
    this.type = const Value.absent(),
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.serialNo = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KeyboardAssistsCompanion.insert({
    this.type = const Value.absent(),
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.serialNo = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  static Insertable<KeyboardAssist> custom({
    Expression<int>? type,
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? serialNo,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (type != null) 'type': type,
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (serialNo != null) 'serial_no': serialNo,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KeyboardAssistsCompanion copyWith({
    Value<int>? type,
    Value<String>? key,
    Value<String>? value,
    Value<int>? serialNo,
    Value<int>? rowid,
  }) {
    return KeyboardAssistsCompanion(
      type: type ?? this.type,
      key: key ?? this.key,
      value: value ?? this.value,
      serialNo: serialNo ?? this.serialNo,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (type.present) {
      map['type'] = Variable<int>(type.value);
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (serialNo.present) {
      map['serial_no'] = Variable<int>(serialNo.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KeyboardAssistsCompanion(')
          ..write('type: $type, ')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('serialNo: $serialNo, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RuleSubsTable extends RuleSubs with TableInfo<$RuleSubsTable, RuleSub> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RuleSubsTable(this.attachedDatabase, [this._alias]);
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
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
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
  late final GeneratedColumnWithTypeConverter<bool, int> autoUpdate =
      GeneratedColumn<int>(
        'auto_update',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant<int>(0),
      ).withConverter<bool>($RuleSubsTable.$converterautoUpdate);
  static const VerificationMeta _updateMeta = const VerificationMeta('update');
  @override
  late final GeneratedColumn<BigInt> update = GeneratedColumn<BigInt>(
    'update',
    aliasedName,
    false,
    type: DriftSqlType.bigInt,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updateIntervalMeta = const VerificationMeta(
    'updateInterval',
  );
  @override
  late final GeneratedColumn<int> updateInterval = GeneratedColumn<int>(
    'update_interval',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<bool, int> silentUpdate =
      GeneratedColumn<int>(
        'silent_update',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant<int>(0),
      ).withConverter<bool>($RuleSubsTable.$convertersilentUpdate);
  static const VerificationMeta _jsMeta = const VerificationMeta('js');
  @override
  late final GeneratedColumn<String> js = GeneratedColumn<String>(
    'js',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _showRuleMeta = const VerificationMeta(
    'showRule',
  );
  @override
  late final GeneratedColumn<String> showRule = GeneratedColumn<String>(
    'show_rule',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta(
    'sourceUrl',
  );
  @override
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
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
      ).withConverter<DateTime>($RuleSubsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($RuleSubsTable.$converterupdatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    url,
    type,
    customOrder,
    autoUpdate,
    update,
    updateInterval,
    silentUpdate,
    js,
    showRule,
    sourceUrl,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ruleSubs';
  @override
  VerificationContext validateIntegrity(
    Insertable<RuleSub> instance, {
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
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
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
    if (data.containsKey('update')) {
      context.handle(
        _updateMeta,
        update.isAcceptableOrUnknown(data['update']!, _updateMeta),
      );
    } else if (isInserting) {
      context.missing(_updateMeta);
    }
    if (data.containsKey('update_interval')) {
      context.handle(
        _updateIntervalMeta,
        updateInterval.isAcceptableOrUnknown(
          data['update_interval']!,
          _updateIntervalMeta,
        ),
      );
    }
    if (data.containsKey('js')) {
      context.handle(_jsMeta, js.isAcceptableOrUnknown(data['js']!, _jsMeta));
    }
    if (data.containsKey('show_rule')) {
      context.handle(
        _showRuleMeta,
        showRule.isAcceptableOrUnknown(data['show_rule']!, _showRuleMeta),
      );
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RuleSub map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RuleSub(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.bigInt,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}type'],
      )!,
      customOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}custom_order'],
      )!,
      autoUpdate: $RuleSubsTable.$converterautoUpdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}auto_update'],
        )!,
      ),
      update: attachedDatabase.typeMapping.read(
        DriftSqlType.bigInt,
        data['${effectivePrefix}update'],
      )!,
      updateInterval: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}update_interval'],
      )!,
      silentUpdate: $RuleSubsTable.$convertersilentUpdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}silent_update'],
        )!,
      ),
      js: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}js'],
      ),
      showRule: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}show_rule'],
      ),
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      ),
      createdAt: $RuleSubsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $RuleSubsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
    );
  }

  @override
  $RuleSubsTable createAlias(String alias) {
    return $RuleSubsTable(attachedDatabase, alias);
  }

  static TypeConverter<bool, int> $converterautoUpdate =
      const BoolIntConverter();
  static TypeConverter<bool, int> $convertersilentUpdate =
      const BoolIntConverter();
  static TypeConverter<DateTime, int> $convertercreatedAt =
      const DateTimeMillisecondsConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const DateTimeMillisecondsConverter();
}

class RuleSub extends DataClass implements Insertable<RuleSub> {
  final BigInt id;
  final String name;
  final String url;
  final int type;
  final int customOrder;
  final bool autoUpdate;
  final BigInt update;
  final int updateInterval;
  final bool silentUpdate;
  final String? js;
  final String? showRule;
  final String? sourceUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  const RuleSub({
    required this.id,
    required this.name,
    required this.url,
    required this.type,
    required this.customOrder,
    required this.autoUpdate,
    required this.update,
    required this.updateInterval,
    required this.silentUpdate,
    this.js,
    this.showRule,
    this.sourceUrl,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<BigInt>(id);
    map['name'] = Variable<String>(name);
    map['url'] = Variable<String>(url);
    map['type'] = Variable<int>(type);
    map['custom_order'] = Variable<int>(customOrder);
    {
      map['auto_update'] = Variable<int>(
        $RuleSubsTable.$converterautoUpdate.toSql(autoUpdate),
      );
    }
    map['update'] = Variable<BigInt>(update);
    map['update_interval'] = Variable<int>(updateInterval);
    {
      map['silent_update'] = Variable<int>(
        $RuleSubsTable.$convertersilentUpdate.toSql(silentUpdate),
      );
    }
    if (!nullToAbsent || js != null) {
      map['js'] = Variable<String>(js);
    }
    if (!nullToAbsent || showRule != null) {
      map['show_rule'] = Variable<String>(showRule);
    }
    if (!nullToAbsent || sourceUrl != null) {
      map['source_url'] = Variable<String>(sourceUrl);
    }
    {
      map['created_at'] = Variable<int>(
        $RuleSubsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $RuleSubsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    return map;
  }

  RuleSubsCompanion toCompanion(bool nullToAbsent) {
    return RuleSubsCompanion(
      id: Value(id),
      name: Value(name),
      url: Value(url),
      type: Value(type),
      customOrder: Value(customOrder),
      autoUpdate: Value(autoUpdate),
      update: Value(update),
      updateInterval: Value(updateInterval),
      silentUpdate: Value(silentUpdate),
      js: js == null && nullToAbsent ? const Value.absent() : Value(js),
      showRule: showRule == null && nullToAbsent
          ? const Value.absent()
          : Value(showRule),
      sourceUrl: sourceUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceUrl),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory RuleSub.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RuleSub(
      id: serializer.fromJson<BigInt>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      url: serializer.fromJson<String>(json['url']),
      type: serializer.fromJson<int>(json['type']),
      customOrder: serializer.fromJson<int>(json['customOrder']),
      autoUpdate: serializer.fromJson<bool>(json['autoUpdate']),
      update: serializer.fromJson<BigInt>(json['update']),
      updateInterval: serializer.fromJson<int>(json['updateInterval']),
      silentUpdate: serializer.fromJson<bool>(json['silentUpdate']),
      js: serializer.fromJson<String?>(json['js']),
      showRule: serializer.fromJson<String?>(json['showRule']),
      sourceUrl: serializer.fromJson<String?>(json['sourceUrl']),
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
      'url': serializer.toJson<String>(url),
      'type': serializer.toJson<int>(type),
      'customOrder': serializer.toJson<int>(customOrder),
      'autoUpdate': serializer.toJson<bool>(autoUpdate),
      'update': serializer.toJson<BigInt>(update),
      'updateInterval': serializer.toJson<int>(updateInterval),
      'silentUpdate': serializer.toJson<bool>(silentUpdate),
      'js': serializer.toJson<String?>(js),
      'showRule': serializer.toJson<String?>(showRule),
      'sourceUrl': serializer.toJson<String?>(sourceUrl),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  RuleSub copyWith({
    BigInt? id,
    String? name,
    String? url,
    int? type,
    int? customOrder,
    bool? autoUpdate,
    BigInt? update,
    int? updateInterval,
    bool? silentUpdate,
    Value<String?> js = const Value.absent(),
    Value<String?> showRule = const Value.absent(),
    Value<String?> sourceUrl = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => RuleSub(
    id: id ?? this.id,
    name: name ?? this.name,
    url: url ?? this.url,
    type: type ?? this.type,
    customOrder: customOrder ?? this.customOrder,
    autoUpdate: autoUpdate ?? this.autoUpdate,
    update: update ?? this.update,
    updateInterval: updateInterval ?? this.updateInterval,
    silentUpdate: silentUpdate ?? this.silentUpdate,
    js: js.present ? js.value : this.js,
    showRule: showRule.present ? showRule.value : this.showRule,
    sourceUrl: sourceUrl.present ? sourceUrl.value : this.sourceUrl,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  RuleSub copyWithCompanion(RuleSubsCompanion data) {
    return RuleSub(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      url: data.url.present ? data.url.value : this.url,
      type: data.type.present ? data.type.value : this.type,
      customOrder: data.customOrder.present
          ? data.customOrder.value
          : this.customOrder,
      autoUpdate: data.autoUpdate.present
          ? data.autoUpdate.value
          : this.autoUpdate,
      update: data.update.present ? data.update.value : this.update,
      updateInterval: data.updateInterval.present
          ? data.updateInterval.value
          : this.updateInterval,
      silentUpdate: data.silentUpdate.present
          ? data.silentUpdate.value
          : this.silentUpdate,
      js: data.js.present ? data.js.value : this.js,
      showRule: data.showRule.present ? data.showRule.value : this.showRule,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RuleSub(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('url: $url, ')
          ..write('type: $type, ')
          ..write('customOrder: $customOrder, ')
          ..write('autoUpdate: $autoUpdate, ')
          ..write('update: $update, ')
          ..write('updateInterval: $updateInterval, ')
          ..write('silentUpdate: $silentUpdate, ')
          ..write('js: $js, ')
          ..write('showRule: $showRule, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    url,
    type,
    customOrder,
    autoUpdate,
    update,
    updateInterval,
    silentUpdate,
    js,
    showRule,
    sourceUrl,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RuleSub &&
          other.id == this.id &&
          other.name == this.name &&
          other.url == this.url &&
          other.type == this.type &&
          other.customOrder == this.customOrder &&
          other.autoUpdate == this.autoUpdate &&
          other.update == this.update &&
          other.updateInterval == this.updateInterval &&
          other.silentUpdate == this.silentUpdate &&
          other.js == this.js &&
          other.showRule == this.showRule &&
          other.sourceUrl == this.sourceUrl &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class RuleSubsCompanion extends UpdateCompanion<RuleSub> {
  final Value<BigInt> id;
  final Value<String> name;
  final Value<String> url;
  final Value<int> type;
  final Value<int> customOrder;
  final Value<bool> autoUpdate;
  final Value<BigInt> update;
  final Value<int> updateInterval;
  final Value<bool> silentUpdate;
  final Value<String?> js;
  final Value<String?> showRule;
  final Value<String?> sourceUrl;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const RuleSubsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.url = const Value.absent(),
    this.type = const Value.absent(),
    this.customOrder = const Value.absent(),
    this.autoUpdate = const Value.absent(),
    this.update = const Value.absent(),
    this.updateInterval = const Value.absent(),
    this.silentUpdate = const Value.absent(),
    this.js = const Value.absent(),
    this.showRule = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  RuleSubsCompanion.insert({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.url = const Value.absent(),
    this.type = const Value.absent(),
    this.customOrder = const Value.absent(),
    this.autoUpdate = const Value.absent(),
    required BigInt update,
    this.updateInterval = const Value.absent(),
    this.silentUpdate = const Value.absent(),
    this.js = const Value.absent(),
    this.showRule = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : update = Value(update),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<RuleSub> custom({
    Expression<BigInt>? id,
    Expression<String>? name,
    Expression<String>? url,
    Expression<int>? type,
    Expression<int>? customOrder,
    Expression<int>? autoUpdate,
    Expression<BigInt>? update,
    Expression<int>? updateInterval,
    Expression<int>? silentUpdate,
    Expression<String>? js,
    Expression<String>? showRule,
    Expression<String>? sourceUrl,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (url != null) 'url': url,
      if (type != null) 'type': type,
      if (customOrder != null) 'custom_order': customOrder,
      if (autoUpdate != null) 'auto_update': autoUpdate,
      if (update != null) 'update': update,
      if (updateInterval != null) 'update_interval': updateInterval,
      if (silentUpdate != null) 'silent_update': silentUpdate,
      if (js != null) 'js': js,
      if (showRule != null) 'show_rule': showRule,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  RuleSubsCompanion copyWith({
    Value<BigInt>? id,
    Value<String>? name,
    Value<String>? url,
    Value<int>? type,
    Value<int>? customOrder,
    Value<bool>? autoUpdate,
    Value<BigInt>? update,
    Value<int>? updateInterval,
    Value<bool>? silentUpdate,
    Value<String?>? js,
    Value<String?>? showRule,
    Value<String?>? sourceUrl,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return RuleSubsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      url: url ?? this.url,
      type: type ?? this.type,
      customOrder: customOrder ?? this.customOrder,
      autoUpdate: autoUpdate ?? this.autoUpdate,
      update: update ?? this.update,
      updateInterval: updateInterval ?? this.updateInterval,
      silentUpdate: silentUpdate ?? this.silentUpdate,
      js: js ?? this.js,
      showRule: showRule ?? this.showRule,
      sourceUrl: sourceUrl ?? this.sourceUrl,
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
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (type.present) {
      map['type'] = Variable<int>(type.value);
    }
    if (customOrder.present) {
      map['custom_order'] = Variable<int>(customOrder.value);
    }
    if (autoUpdate.present) {
      map['auto_update'] = Variable<int>(
        $RuleSubsTable.$converterautoUpdate.toSql(autoUpdate.value),
      );
    }
    if (update.present) {
      map['update'] = Variable<BigInt>(update.value);
    }
    if (updateInterval.present) {
      map['update_interval'] = Variable<int>(updateInterval.value);
    }
    if (silentUpdate.present) {
      map['silent_update'] = Variable<int>(
        $RuleSubsTable.$convertersilentUpdate.toSql(silentUpdate.value),
      );
    }
    if (js.present) {
      map['js'] = Variable<String>(js.value);
    }
    if (showRule.present) {
      map['show_rule'] = Variable<String>(showRule.value);
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $RuleSubsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $RuleSubsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RuleSubsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('url: $url, ')
          ..write('type: $type, ')
          ..write('customOrder: $customOrder, ')
          ..write('autoUpdate: $autoUpdate, ')
          ..write('update: $update, ')
          ..write('updateInterval: $updateInterval, ')
          ..write('silentUpdate: $silentUpdate, ')
          ..write('js: $js, ')
          ..write('showRule: $showRule, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $RssArticlesTable extends RssArticles
    with TableInfo<$RssArticlesTable, RssArticle> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RssArticlesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _linkMeta = const VerificationMeta('link');
  @override
  late final GeneratedColumn<String> link = GeneratedColumn<String>(
    'link',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<String> sort = GeneratedColumn<String>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
  );
  static const VerificationMeta _orderMeta = const VerificationMeta('order');
  @override
  late final GeneratedColumn<BigInt> order = GeneratedColumn<BigInt>(
    'order',
    aliasedName,
    false,
    type: DriftSqlType.bigInt,
    requiredDuringInsert: false,
    defaultValue: Constant<BigInt>(BigInt.zero),
  );
  static const VerificationMeta _pubDateMeta = const VerificationMeta(
    'pubDate',
  );
  @override
  late final GeneratedColumn<String> pubDate = GeneratedColumn<String>(
    'pub_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageMeta = const VerificationMeta('image');
  @override
  late final GeneratedColumn<String> image = GeneratedColumn<String>(
    'image',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _groupMeta = const VerificationMeta('group');
  @override
  late final GeneratedColumn<String> group = GeneratedColumn<String>(
    'group',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('默认分组'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<bool, int> read =
      GeneratedColumn<int>(
        'read',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant<int>(0),
      ).withConverter<bool>($RssArticlesTable.$converterread);
  static const VerificationMeta _variableMeta = const VerificationMeta(
    'variable',
  );
  @override
  late final GeneratedColumn<String> variable = GeneratedColumn<String>(
    'variable',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _durPosMeta = const VerificationMeta('durPos');
  @override
  late final GeneratedColumn<int> durPos = GeneratedColumn<int>(
    'dur_pos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    origin,
    link,
    sort,
    title,
    order,
    pubDate,
    description,
    content,
    image,
    group,
    read,
    variable,
    type,
    durPos,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rssArticles';
  @override
  VerificationContext validateIntegrity(
    Insertable<RssArticle> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    } else if (isInserting) {
      context.missing(_originMeta);
    }
    if (data.containsKey('link')) {
      context.handle(
        _linkMeta,
        link.isAcceptableOrUnknown(data['link']!, _linkMeta),
      );
    } else if (isInserting) {
      context.missing(_linkMeta);
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('order')) {
      context.handle(
        _orderMeta,
        order.isAcceptableOrUnknown(data['order']!, _orderMeta),
      );
    }
    if (data.containsKey('pub_date')) {
      context.handle(
        _pubDateMeta,
        pubDate.isAcceptableOrUnknown(data['pub_date']!, _pubDateMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    }
    if (data.containsKey('image')) {
      context.handle(
        _imageMeta,
        image.isAcceptableOrUnknown(data['image']!, _imageMeta),
      );
    }
    if (data.containsKey('group')) {
      context.handle(
        _groupMeta,
        group.isAcceptableOrUnknown(data['group']!, _groupMeta),
      );
    }
    if (data.containsKey('variable')) {
      context.handle(
        _variableMeta,
        variable.isAcceptableOrUnknown(data['variable']!, _variableMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('dur_pos')) {
      context.handle(
        _durPosMeta,
        durPos.isAcceptableOrUnknown(data['dur_pos']!, _durPosMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {origin, link, sort};
  @override
  RssArticle map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RssArticle(
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      )!,
      link: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}link'],
      )!,
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sort'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      order: attachedDatabase.typeMapping.read(
        DriftSqlType.bigInt,
        data['${effectivePrefix}order'],
      )!,
      pubDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pub_date'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      ),
      image: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image'],
      ),
      group: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group'],
      )!,
      read: $RssArticlesTable.$converterread.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}read'],
        )!,
      ),
      variable: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variable'],
      ),
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}type'],
      )!,
      durPos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dur_pos'],
      )!,
    );
  }

  @override
  $RssArticlesTable createAlias(String alias) {
    return $RssArticlesTable(attachedDatabase, alias);
  }

  static TypeConverter<bool, int> $converterread = const BoolIntConverter();
}

class RssArticle extends DataClass implements Insertable<RssArticle> {
  final String origin;
  final String link;
  final String sort;
  final String title;
  final BigInt order;
  final String? pubDate;
  final String? description;
  final String? content;
  final String? image;
  final String group;
  final bool read;
  final String? variable;
  final int type;
  final int durPos;
  const RssArticle({
    required this.origin,
    required this.link,
    required this.sort,
    required this.title,
    required this.order,
    this.pubDate,
    this.description,
    this.content,
    this.image,
    required this.group,
    required this.read,
    this.variable,
    required this.type,
    required this.durPos,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['origin'] = Variable<String>(origin);
    map['link'] = Variable<String>(link);
    map['sort'] = Variable<String>(sort);
    map['title'] = Variable<String>(title);
    map['order'] = Variable<BigInt>(order);
    if (!nullToAbsent || pubDate != null) {
      map['pub_date'] = Variable<String>(pubDate);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || content != null) {
      map['content'] = Variable<String>(content);
    }
    if (!nullToAbsent || image != null) {
      map['image'] = Variable<String>(image);
    }
    map['group'] = Variable<String>(group);
    {
      map['read'] = Variable<int>($RssArticlesTable.$converterread.toSql(read));
    }
    if (!nullToAbsent || variable != null) {
      map['variable'] = Variable<String>(variable);
    }
    map['type'] = Variable<int>(type);
    map['dur_pos'] = Variable<int>(durPos);
    return map;
  }

  RssArticlesCompanion toCompanion(bool nullToAbsent) {
    return RssArticlesCompanion(
      origin: Value(origin),
      link: Value(link),
      sort: Value(sort),
      title: Value(title),
      order: Value(order),
      pubDate: pubDate == null && nullToAbsent
          ? const Value.absent()
          : Value(pubDate),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      content: content == null && nullToAbsent
          ? const Value.absent()
          : Value(content),
      image: image == null && nullToAbsent
          ? const Value.absent()
          : Value(image),
      group: Value(group),
      read: Value(read),
      variable: variable == null && nullToAbsent
          ? const Value.absent()
          : Value(variable),
      type: Value(type),
      durPos: Value(durPos),
    );
  }

  factory RssArticle.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RssArticle(
      origin: serializer.fromJson<String>(json['origin']),
      link: serializer.fromJson<String>(json['link']),
      sort: serializer.fromJson<String>(json['sort']),
      title: serializer.fromJson<String>(json['title']),
      order: serializer.fromJson<BigInt>(json['order']),
      pubDate: serializer.fromJson<String?>(json['pubDate']),
      description: serializer.fromJson<String?>(json['description']),
      content: serializer.fromJson<String?>(json['content']),
      image: serializer.fromJson<String?>(json['image']),
      group: serializer.fromJson<String>(json['group']),
      read: serializer.fromJson<bool>(json['read']),
      variable: serializer.fromJson<String?>(json['variable']),
      type: serializer.fromJson<int>(json['type']),
      durPos: serializer.fromJson<int>(json['durPos']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'origin': serializer.toJson<String>(origin),
      'link': serializer.toJson<String>(link),
      'sort': serializer.toJson<String>(sort),
      'title': serializer.toJson<String>(title),
      'order': serializer.toJson<BigInt>(order),
      'pubDate': serializer.toJson<String?>(pubDate),
      'description': serializer.toJson<String?>(description),
      'content': serializer.toJson<String?>(content),
      'image': serializer.toJson<String?>(image),
      'group': serializer.toJson<String>(group),
      'read': serializer.toJson<bool>(read),
      'variable': serializer.toJson<String?>(variable),
      'type': serializer.toJson<int>(type),
      'durPos': serializer.toJson<int>(durPos),
    };
  }

  RssArticle copyWith({
    String? origin,
    String? link,
    String? sort,
    String? title,
    BigInt? order,
    Value<String?> pubDate = const Value.absent(),
    Value<String?> description = const Value.absent(),
    Value<String?> content = const Value.absent(),
    Value<String?> image = const Value.absent(),
    String? group,
    bool? read,
    Value<String?> variable = const Value.absent(),
    int? type,
    int? durPos,
  }) => RssArticle(
    origin: origin ?? this.origin,
    link: link ?? this.link,
    sort: sort ?? this.sort,
    title: title ?? this.title,
    order: order ?? this.order,
    pubDate: pubDate.present ? pubDate.value : this.pubDate,
    description: description.present ? description.value : this.description,
    content: content.present ? content.value : this.content,
    image: image.present ? image.value : this.image,
    group: group ?? this.group,
    read: read ?? this.read,
    variable: variable.present ? variable.value : this.variable,
    type: type ?? this.type,
    durPos: durPos ?? this.durPos,
  );
  RssArticle copyWithCompanion(RssArticlesCompanion data) {
    return RssArticle(
      origin: data.origin.present ? data.origin.value : this.origin,
      link: data.link.present ? data.link.value : this.link,
      sort: data.sort.present ? data.sort.value : this.sort,
      title: data.title.present ? data.title.value : this.title,
      order: data.order.present ? data.order.value : this.order,
      pubDate: data.pubDate.present ? data.pubDate.value : this.pubDate,
      description: data.description.present
          ? data.description.value
          : this.description,
      content: data.content.present ? data.content.value : this.content,
      image: data.image.present ? data.image.value : this.image,
      group: data.group.present ? data.group.value : this.group,
      read: data.read.present ? data.read.value : this.read,
      variable: data.variable.present ? data.variable.value : this.variable,
      type: data.type.present ? data.type.value : this.type,
      durPos: data.durPos.present ? data.durPos.value : this.durPos,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RssArticle(')
          ..write('origin: $origin, ')
          ..write('link: $link, ')
          ..write('sort: $sort, ')
          ..write('title: $title, ')
          ..write('order: $order, ')
          ..write('pubDate: $pubDate, ')
          ..write('description: $description, ')
          ..write('content: $content, ')
          ..write('image: $image, ')
          ..write('group: $group, ')
          ..write('read: $read, ')
          ..write('variable: $variable, ')
          ..write('type: $type, ')
          ..write('durPos: $durPos')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    origin,
    link,
    sort,
    title,
    order,
    pubDate,
    description,
    content,
    image,
    group,
    read,
    variable,
    type,
    durPos,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RssArticle &&
          other.origin == this.origin &&
          other.link == this.link &&
          other.sort == this.sort &&
          other.title == this.title &&
          other.order == this.order &&
          other.pubDate == this.pubDate &&
          other.description == this.description &&
          other.content == this.content &&
          other.image == this.image &&
          other.group == this.group &&
          other.read == this.read &&
          other.variable == this.variable &&
          other.type == this.type &&
          other.durPos == this.durPos);
}

class RssArticlesCompanion extends UpdateCompanion<RssArticle> {
  final Value<String> origin;
  final Value<String> link;
  final Value<String> sort;
  final Value<String> title;
  final Value<BigInt> order;
  final Value<String?> pubDate;
  final Value<String?> description;
  final Value<String?> content;
  final Value<String?> image;
  final Value<String> group;
  final Value<bool> read;
  final Value<String?> variable;
  final Value<int> type;
  final Value<int> durPos;
  final Value<int> rowid;
  const RssArticlesCompanion({
    this.origin = const Value.absent(),
    this.link = const Value.absent(),
    this.sort = const Value.absent(),
    this.title = const Value.absent(),
    this.order = const Value.absent(),
    this.pubDate = const Value.absent(),
    this.description = const Value.absent(),
    this.content = const Value.absent(),
    this.image = const Value.absent(),
    this.group = const Value.absent(),
    this.read = const Value.absent(),
    this.variable = const Value.absent(),
    this.type = const Value.absent(),
    this.durPos = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RssArticlesCompanion.insert({
    required String origin,
    required String link,
    this.sort = const Value.absent(),
    this.title = const Value.absent(),
    this.order = const Value.absent(),
    this.pubDate = const Value.absent(),
    this.description = const Value.absent(),
    this.content = const Value.absent(),
    this.image = const Value.absent(),
    this.group = const Value.absent(),
    this.read = const Value.absent(),
    this.variable = const Value.absent(),
    this.type = const Value.absent(),
    this.durPos = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : origin = Value(origin),
       link = Value(link);
  static Insertable<RssArticle> custom({
    Expression<String>? origin,
    Expression<String>? link,
    Expression<String>? sort,
    Expression<String>? title,
    Expression<BigInt>? order,
    Expression<String>? pubDate,
    Expression<String>? description,
    Expression<String>? content,
    Expression<String>? image,
    Expression<String>? group,
    Expression<int>? read,
    Expression<String>? variable,
    Expression<int>? type,
    Expression<int>? durPos,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (origin != null) 'origin': origin,
      if (link != null) 'link': link,
      if (sort != null) 'sort': sort,
      if (title != null) 'title': title,
      if (order != null) 'order': order,
      if (pubDate != null) 'pub_date': pubDate,
      if (description != null) 'description': description,
      if (content != null) 'content': content,
      if (image != null) 'image': image,
      if (group != null) 'group': group,
      if (read != null) 'read': read,
      if (variable != null) 'variable': variable,
      if (type != null) 'type': type,
      if (durPos != null) 'dur_pos': durPos,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RssArticlesCompanion copyWith({
    Value<String>? origin,
    Value<String>? link,
    Value<String>? sort,
    Value<String>? title,
    Value<BigInt>? order,
    Value<String?>? pubDate,
    Value<String?>? description,
    Value<String?>? content,
    Value<String?>? image,
    Value<String>? group,
    Value<bool>? read,
    Value<String?>? variable,
    Value<int>? type,
    Value<int>? durPos,
    Value<int>? rowid,
  }) {
    return RssArticlesCompanion(
      origin: origin ?? this.origin,
      link: link ?? this.link,
      sort: sort ?? this.sort,
      title: title ?? this.title,
      order: order ?? this.order,
      pubDate: pubDate ?? this.pubDate,
      description: description ?? this.description,
      content: content ?? this.content,
      image: image ?? this.image,
      group: group ?? this.group,
      read: read ?? this.read,
      variable: variable ?? this.variable,
      type: type ?? this.type,
      durPos: durPos ?? this.durPos,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (link.present) {
      map['link'] = Variable<String>(link.value);
    }
    if (sort.present) {
      map['sort'] = Variable<String>(sort.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (order.present) {
      map['order'] = Variable<BigInt>(order.value);
    }
    if (pubDate.present) {
      map['pub_date'] = Variable<String>(pubDate.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (image.present) {
      map['image'] = Variable<String>(image.value);
    }
    if (group.present) {
      map['group'] = Variable<String>(group.value);
    }
    if (read.present) {
      map['read'] = Variable<int>(
        $RssArticlesTable.$converterread.toSql(read.value),
      );
    }
    if (variable.present) {
      map['variable'] = Variable<String>(variable.value);
    }
    if (type.present) {
      map['type'] = Variable<int>(type.value);
    }
    if (durPos.present) {
      map['dur_pos'] = Variable<int>(durPos.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RssArticlesCompanion(')
          ..write('origin: $origin, ')
          ..write('link: $link, ')
          ..write('sort: $sort, ')
          ..write('title: $title, ')
          ..write('order: $order, ')
          ..write('pubDate: $pubDate, ')
          ..write('description: $description, ')
          ..write('content: $content, ')
          ..write('image: $image, ')
          ..write('group: $group, ')
          ..write('read: $read, ')
          ..write('variable: $variable, ')
          ..write('type: $type, ')
          ..write('durPos: $durPos, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RssReadRecordsTable extends RssReadRecords
    with TableInfo<$RssReadRecordsTable, RssReadRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RssReadRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _recordMeta = const VerificationMeta('record');
  @override
  late final GeneratedColumn<String> record = GeneratedColumn<String>(
    'record',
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _readTimeMeta = const VerificationMeta(
    'readTime',
  );
  @override
  late final GeneratedColumn<BigInt> readTime = GeneratedColumn<BigInt>(
    'read_time',
    aliasedName,
    true,
    type: DriftSqlType.bigInt,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<bool, int> read =
      GeneratedColumn<int>(
        'read',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant<int>(1),
      ).withConverter<bool>($RssReadRecordsTable.$converterread);
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<String> sort = GeneratedColumn<String>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
  );
  static const VerificationMeta _imageMeta = const VerificationMeta('image');
  @override
  late final GeneratedColumn<String> image = GeneratedColumn<String>(
    'image',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _durPosMeta = const VerificationMeta('durPos');
  @override
  late final GeneratedColumn<int> durPos = GeneratedColumn<int>(
    'dur_pos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _pubDateMeta = const VerificationMeta(
    'pubDate',
  );
  @override
  late final GeneratedColumn<String> pubDate = GeneratedColumn<String>(
    'pub_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    record,
    title,
    readTime,
    read,
    origin,
    sort,
    image,
    type,
    durPos,
    pubDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rssReadRecords';
  @override
  VerificationContext validateIntegrity(
    Insertable<RssReadRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('record')) {
      context.handle(
        _recordMeta,
        record.isAcceptableOrUnknown(data['record']!, _recordMeta),
      );
    } else if (isInserting) {
      context.missing(_recordMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('read_time')) {
      context.handle(
        _readTimeMeta,
        readTime.isAcceptableOrUnknown(data['read_time']!, _readTimeMeta),
      );
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    if (data.containsKey('image')) {
      context.handle(
        _imageMeta,
        image.isAcceptableOrUnknown(data['image']!, _imageMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('dur_pos')) {
      context.handle(
        _durPosMeta,
        durPos.isAcceptableOrUnknown(data['dur_pos']!, _durPosMeta),
      );
    }
    if (data.containsKey('pub_date')) {
      context.handle(
        _pubDateMeta,
        pubDate.isAcceptableOrUnknown(data['pub_date']!, _pubDateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {record};
  @override
  RssReadRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RssReadRecord(
      record: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      readTime: attachedDatabase.typeMapping.read(
        DriftSqlType.bigInt,
        data['${effectivePrefix}read_time'],
      ),
      read: $RssReadRecordsTable.$converterread.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}read'],
        )!,
      ),
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      )!,
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sort'],
      )!,
      image: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image'],
      ),
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}type'],
      )!,
      durPos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dur_pos'],
      )!,
      pubDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pub_date'],
      ),
    );
  }

  @override
  $RssReadRecordsTable createAlias(String alias) {
    return $RssReadRecordsTable(attachedDatabase, alias);
  }

  static TypeConverter<bool, int> $converterread = const BoolIntConverter();
}

class RssReadRecord extends DataClass implements Insertable<RssReadRecord> {
  final String record;
  final String? title;
  final BigInt? readTime;
  final bool read;
  final String origin;
  final String sort;
  final String? image;
  final int type;
  final int durPos;
  final String? pubDate;
  const RssReadRecord({
    required this.record,
    this.title,
    this.readTime,
    required this.read,
    required this.origin,
    required this.sort,
    this.image,
    required this.type,
    required this.durPos,
    this.pubDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['record'] = Variable<String>(record);
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || readTime != null) {
      map['read_time'] = Variable<BigInt>(readTime);
    }
    {
      map['read'] = Variable<int>(
        $RssReadRecordsTable.$converterread.toSql(read),
      );
    }
    map['origin'] = Variable<String>(origin);
    map['sort'] = Variable<String>(sort);
    if (!nullToAbsent || image != null) {
      map['image'] = Variable<String>(image);
    }
    map['type'] = Variable<int>(type);
    map['dur_pos'] = Variable<int>(durPos);
    if (!nullToAbsent || pubDate != null) {
      map['pub_date'] = Variable<String>(pubDate);
    }
    return map;
  }

  RssReadRecordsCompanion toCompanion(bool nullToAbsent) {
    return RssReadRecordsCompanion(
      record: Value(record),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      readTime: readTime == null && nullToAbsent
          ? const Value.absent()
          : Value(readTime),
      read: Value(read),
      origin: Value(origin),
      sort: Value(sort),
      image: image == null && nullToAbsent
          ? const Value.absent()
          : Value(image),
      type: Value(type),
      durPos: Value(durPos),
      pubDate: pubDate == null && nullToAbsent
          ? const Value.absent()
          : Value(pubDate),
    );
  }

  factory RssReadRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RssReadRecord(
      record: serializer.fromJson<String>(json['record']),
      title: serializer.fromJson<String?>(json['title']),
      readTime: serializer.fromJson<BigInt?>(json['readTime']),
      read: serializer.fromJson<bool>(json['read']),
      origin: serializer.fromJson<String>(json['origin']),
      sort: serializer.fromJson<String>(json['sort']),
      image: serializer.fromJson<String?>(json['image']),
      type: serializer.fromJson<int>(json['type']),
      durPos: serializer.fromJson<int>(json['durPos']),
      pubDate: serializer.fromJson<String?>(json['pubDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'record': serializer.toJson<String>(record),
      'title': serializer.toJson<String?>(title),
      'readTime': serializer.toJson<BigInt?>(readTime),
      'read': serializer.toJson<bool>(read),
      'origin': serializer.toJson<String>(origin),
      'sort': serializer.toJson<String>(sort),
      'image': serializer.toJson<String?>(image),
      'type': serializer.toJson<int>(type),
      'durPos': serializer.toJson<int>(durPos),
      'pubDate': serializer.toJson<String?>(pubDate),
    };
  }

  RssReadRecord copyWith({
    String? record,
    Value<String?> title = const Value.absent(),
    Value<BigInt?> readTime = const Value.absent(),
    bool? read,
    String? origin,
    String? sort,
    Value<String?> image = const Value.absent(),
    int? type,
    int? durPos,
    Value<String?> pubDate = const Value.absent(),
  }) => RssReadRecord(
    record: record ?? this.record,
    title: title.present ? title.value : this.title,
    readTime: readTime.present ? readTime.value : this.readTime,
    read: read ?? this.read,
    origin: origin ?? this.origin,
    sort: sort ?? this.sort,
    image: image.present ? image.value : this.image,
    type: type ?? this.type,
    durPos: durPos ?? this.durPos,
    pubDate: pubDate.present ? pubDate.value : this.pubDate,
  );
  RssReadRecord copyWithCompanion(RssReadRecordsCompanion data) {
    return RssReadRecord(
      record: data.record.present ? data.record.value : this.record,
      title: data.title.present ? data.title.value : this.title,
      readTime: data.readTime.present ? data.readTime.value : this.readTime,
      read: data.read.present ? data.read.value : this.read,
      origin: data.origin.present ? data.origin.value : this.origin,
      sort: data.sort.present ? data.sort.value : this.sort,
      image: data.image.present ? data.image.value : this.image,
      type: data.type.present ? data.type.value : this.type,
      durPos: data.durPos.present ? data.durPos.value : this.durPos,
      pubDate: data.pubDate.present ? data.pubDate.value : this.pubDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RssReadRecord(')
          ..write('record: $record, ')
          ..write('title: $title, ')
          ..write('readTime: $readTime, ')
          ..write('read: $read, ')
          ..write('origin: $origin, ')
          ..write('sort: $sort, ')
          ..write('image: $image, ')
          ..write('type: $type, ')
          ..write('durPos: $durPos, ')
          ..write('pubDate: $pubDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    record,
    title,
    readTime,
    read,
    origin,
    sort,
    image,
    type,
    durPos,
    pubDate,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RssReadRecord &&
          other.record == this.record &&
          other.title == this.title &&
          other.readTime == this.readTime &&
          other.read == this.read &&
          other.origin == this.origin &&
          other.sort == this.sort &&
          other.image == this.image &&
          other.type == this.type &&
          other.durPos == this.durPos &&
          other.pubDate == this.pubDate);
}

class RssReadRecordsCompanion extends UpdateCompanion<RssReadRecord> {
  final Value<String> record;
  final Value<String?> title;
  final Value<BigInt?> readTime;
  final Value<bool> read;
  final Value<String> origin;
  final Value<String> sort;
  final Value<String?> image;
  final Value<int> type;
  final Value<int> durPos;
  final Value<String?> pubDate;
  final Value<int> rowid;
  const RssReadRecordsCompanion({
    this.record = const Value.absent(),
    this.title = const Value.absent(),
    this.readTime = const Value.absent(),
    this.read = const Value.absent(),
    this.origin = const Value.absent(),
    this.sort = const Value.absent(),
    this.image = const Value.absent(),
    this.type = const Value.absent(),
    this.durPos = const Value.absent(),
    this.pubDate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RssReadRecordsCompanion.insert({
    required String record,
    this.title = const Value.absent(),
    this.readTime = const Value.absent(),
    this.read = const Value.absent(),
    this.origin = const Value.absent(),
    this.sort = const Value.absent(),
    this.image = const Value.absent(),
    this.type = const Value.absent(),
    this.durPos = const Value.absent(),
    this.pubDate = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : record = Value(record);
  static Insertable<RssReadRecord> custom({
    Expression<String>? record,
    Expression<String>? title,
    Expression<BigInt>? readTime,
    Expression<int>? read,
    Expression<String>? origin,
    Expression<String>? sort,
    Expression<String>? image,
    Expression<int>? type,
    Expression<int>? durPos,
    Expression<String>? pubDate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (record != null) 'record': record,
      if (title != null) 'title': title,
      if (readTime != null) 'read_time': readTime,
      if (read != null) 'read': read,
      if (origin != null) 'origin': origin,
      if (sort != null) 'sort': sort,
      if (image != null) 'image': image,
      if (type != null) 'type': type,
      if (durPos != null) 'dur_pos': durPos,
      if (pubDate != null) 'pub_date': pubDate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RssReadRecordsCompanion copyWith({
    Value<String>? record,
    Value<String?>? title,
    Value<BigInt?>? readTime,
    Value<bool>? read,
    Value<String>? origin,
    Value<String>? sort,
    Value<String?>? image,
    Value<int>? type,
    Value<int>? durPos,
    Value<String?>? pubDate,
    Value<int>? rowid,
  }) {
    return RssReadRecordsCompanion(
      record: record ?? this.record,
      title: title ?? this.title,
      readTime: readTime ?? this.readTime,
      read: read ?? this.read,
      origin: origin ?? this.origin,
      sort: sort ?? this.sort,
      image: image ?? this.image,
      type: type ?? this.type,
      durPos: durPos ?? this.durPos,
      pubDate: pubDate ?? this.pubDate,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (record.present) {
      map['record'] = Variable<String>(record.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (readTime.present) {
      map['read_time'] = Variable<BigInt>(readTime.value);
    }
    if (read.present) {
      map['read'] = Variable<int>(
        $RssReadRecordsTable.$converterread.toSql(read.value),
      );
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (sort.present) {
      map['sort'] = Variable<String>(sort.value);
    }
    if (image.present) {
      map['image'] = Variable<String>(image.value);
    }
    if (type.present) {
      map['type'] = Variable<int>(type.value);
    }
    if (durPos.present) {
      map['dur_pos'] = Variable<int>(durPos.value);
    }
    if (pubDate.present) {
      map['pub_date'] = Variable<String>(pubDate.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RssReadRecordsCompanion(')
          ..write('record: $record, ')
          ..write('title: $title, ')
          ..write('readTime: $readTime, ')
          ..write('read: $read, ')
          ..write('origin: $origin, ')
          ..write('sort: $sort, ')
          ..write('image: $image, ')
          ..write('type: $type, ')
          ..write('durPos: $durPos, ')
          ..write('pubDate: $pubDate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RssSourcesTable extends RssSources
    with TableInfo<$RssSourcesTable, RssSource> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RssSourcesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _sourceNameMeta = const VerificationMeta(
    'sourceName',
  );
  @override
  late final GeneratedColumn<String> sourceName = GeneratedColumn<String>(
    'source_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
  );
  static const VerificationMeta _sourceIconMeta = const VerificationMeta(
    'sourceIcon',
  );
  @override
  late final GeneratedColumn<String> sourceIcon = GeneratedColumn<String>(
    'source_icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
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
  static const VerificationMeta _sourceCommentMeta = const VerificationMeta(
    'sourceComment',
  );
  @override
  late final GeneratedColumn<String> sourceComment = GeneratedColumn<String>(
    'source_comment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
      ).withConverter<bool>($RssSourcesTable.$converterenabled);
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
  static const VerificationMeta _jsLibMeta = const VerificationMeta('jsLib');
  @override
  late final GeneratedColumn<String> jsLib = GeneratedColumn<String>(
    'js_lib',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<bool, int> enabledCookieJar =
      GeneratedColumn<int>(
        'enabled_cookie_jar',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant<int>(1),
      ).withConverter<bool>($RssSourcesTable.$converterenabledCookieJar);
  static const VerificationMeta _concurrentRateMeta = const VerificationMeta(
    'concurrentRate',
  );
  @override
  late final GeneratedColumn<String> concurrentRate = GeneratedColumn<String>(
    'concurrent_rate',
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
  static const VerificationMeta _loginUiMeta = const VerificationMeta(
    'loginUi',
  );
  @override
  late final GeneratedColumn<String> loginUi = GeneratedColumn<String>(
    'login_ui',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _loginCheckJsMeta = const VerificationMeta(
    'loginCheckJs',
  );
  @override
  late final GeneratedColumn<String> loginCheckJs = GeneratedColumn<String>(
    'login_check_js',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _coverDecodeJsMeta = const VerificationMeta(
    'coverDecodeJs',
  );
  @override
  late final GeneratedColumn<String> coverDecodeJs = GeneratedColumn<String>(
    'cover_decode_js',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortUrlMeta = const VerificationMeta(
    'sortUrl',
  );
  @override
  late final GeneratedColumn<String> sortUrl = GeneratedColumn<String>(
    'sort_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<bool, int> singleUrl =
      GeneratedColumn<int>(
        'single_url',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant<int>(0),
      ).withConverter<bool>($RssSourcesTable.$convertersingleUrl);
  static const VerificationMeta _articleStyleMeta = const VerificationMeta(
    'articleStyle',
  );
  @override
  late final GeneratedColumn<int> articleStyle = GeneratedColumn<int>(
    'article_style',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _ruleArticlesMeta = const VerificationMeta(
    'ruleArticles',
  );
  @override
  late final GeneratedColumn<String> ruleArticles = GeneratedColumn<String>(
    'rule_articles',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ruleNextPageMeta = const VerificationMeta(
    'ruleNextPage',
  );
  @override
  late final GeneratedColumn<String> ruleNextPage = GeneratedColumn<String>(
    'rule_next_page',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ruleTitleMeta = const VerificationMeta(
    'ruleTitle',
  );
  @override
  late final GeneratedColumn<String> ruleTitle = GeneratedColumn<String>(
    'rule_title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rulePubDateMeta = const VerificationMeta(
    'rulePubDate',
  );
  @override
  late final GeneratedColumn<String> rulePubDate = GeneratedColumn<String>(
    'rule_pub_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ruleDescriptionMeta = const VerificationMeta(
    'ruleDescription',
  );
  @override
  late final GeneratedColumn<String> ruleDescription = GeneratedColumn<String>(
    'rule_description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ruleImageMeta = const VerificationMeta(
    'ruleImage',
  );
  @override
  late final GeneratedColumn<String> ruleImage = GeneratedColumn<String>(
    'rule_image',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ruleLinkMeta = const VerificationMeta(
    'ruleLink',
  );
  @override
  late final GeneratedColumn<String> ruleLink = GeneratedColumn<String>(
    'rule_link',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ruleContentMeta = const VerificationMeta(
    'ruleContent',
  );
  @override
  late final GeneratedColumn<String> ruleContent = GeneratedColumn<String>(
    'rule_content',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contentWhitelistMeta = const VerificationMeta(
    'contentWhitelist',
  );
  @override
  late final GeneratedColumn<String> contentWhitelist = GeneratedColumn<String>(
    'content_whitelist',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contentBlacklistMeta = const VerificationMeta(
    'contentBlacklist',
  );
  @override
  late final GeneratedColumn<String> contentBlacklist = GeneratedColumn<String>(
    'content_blacklist',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shouldOverrideUrlLoadingMeta =
      const VerificationMeta('shouldOverrideUrlLoading');
  @override
  late final GeneratedColumn<String> shouldOverrideUrlLoading =
      GeneratedColumn<String>(
        'should_override_url_loading',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _styleMeta = const VerificationMeta('style');
  @override
  late final GeneratedColumn<String> style = GeneratedColumn<String>(
    'style',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<bool, int> enableJs =
      GeneratedColumn<int>(
        'enable_js',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant<int>(1),
      ).withConverter<bool>($RssSourcesTable.$converterenableJs);
  @override
  late final GeneratedColumnWithTypeConverter<bool, int> loadWithBaseUrl =
      GeneratedColumn<int>(
        'load_with_base_url',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant<int>(1),
      ).withConverter<bool>($RssSourcesTable.$converterloadWithBaseUrl);
  static const VerificationMeta _injectJsMeta = const VerificationMeta(
    'injectJs',
  );
  @override
  late final GeneratedColumn<String> injectJs = GeneratedColumn<String>(
    'inject_js',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _preloadJsMeta = const VerificationMeta(
    'preloadJs',
  );
  @override
  late final GeneratedColumn<String> preloadJs = GeneratedColumn<String>(
    'preload_js',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startHtmlMeta = const VerificationMeta(
    'startHtml',
  );
  @override
  late final GeneratedColumn<String> startHtml = GeneratedColumn<String>(
    'start_html',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startStyleMeta = const VerificationMeta(
    'startStyle',
  );
  @override
  late final GeneratedColumn<String> startStyle = GeneratedColumn<String>(
    'start_style',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startJsMeta = const VerificationMeta(
    'startJs',
  );
  @override
  late final GeneratedColumn<String> startJs = GeneratedColumn<String>(
    'start_js',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<bool, int> showWebLog =
      GeneratedColumn<int>(
        'show_web_log',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant<int>(0),
      ).withConverter<bool>($RssSourcesTable.$convertershowWebLog);
  static const VerificationMeta _lastUpdateTimeMeta = const VerificationMeta(
    'lastUpdateTime',
  );
  @override
  late final GeneratedColumn<BigInt> lastUpdateTime = GeneratedColumn<BigInt>(
    'last_update_time',
    aliasedName,
    false,
    type: DriftSqlType.bigInt,
    requiredDuringInsert: false,
    defaultValue: Constant<BigInt>(BigInt.zero),
  );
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
  @override
  late final GeneratedColumnWithTypeConverter<bool, int> preload =
      GeneratedColumn<int>(
        'preload',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant<int>(0),
      ).withConverter<bool>($RssSourcesTable.$converterpreload);
  @override
  late final GeneratedColumnWithTypeConverter<bool, int> cacheFirst =
      GeneratedColumn<int>(
        'cache_first',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant<int>(0),
      ).withConverter<bool>($RssSourcesTable.$convertercacheFirst);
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
  List<GeneratedColumn> get $columns => [
    sourceUrl,
    sourceName,
    sourceIcon,
    sourceGroup,
    sourceComment,
    enabled,
    variableComment,
    jsLib,
    enabledCookieJar,
    concurrentRate,
    header,
    loginUrl,
    loginUi,
    loginCheckJs,
    coverDecodeJs,
    sortUrl,
    singleUrl,
    articleStyle,
    ruleArticles,
    ruleNextPage,
    ruleTitle,
    rulePubDate,
    ruleDescription,
    ruleImage,
    ruleLink,
    ruleContent,
    contentWhitelist,
    contentBlacklist,
    shouldOverrideUrlLoading,
    style,
    enableJs,
    loadWithBaseUrl,
    injectJs,
    preloadJs,
    startHtml,
    startStyle,
    startJs,
    showWebLog,
    lastUpdateTime,
    customOrder,
    type,
    preload,
    cacheFirst,
    searchUrl,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rssSources';
  @override
  VerificationContext validateIntegrity(
    Insertable<RssSource> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceUrlMeta);
    }
    if (data.containsKey('source_name')) {
      context.handle(
        _sourceNameMeta,
        sourceName.isAcceptableOrUnknown(data['source_name']!, _sourceNameMeta),
      );
    }
    if (data.containsKey('source_icon')) {
      context.handle(
        _sourceIconMeta,
        sourceIcon.isAcceptableOrUnknown(data['source_icon']!, _sourceIconMeta),
      );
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
    if (data.containsKey('source_comment')) {
      context.handle(
        _sourceCommentMeta,
        sourceComment.isAcceptableOrUnknown(
          data['source_comment']!,
          _sourceCommentMeta,
        ),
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
    if (data.containsKey('js_lib')) {
      context.handle(
        _jsLibMeta,
        jsLib.isAcceptableOrUnknown(data['js_lib']!, _jsLibMeta),
      );
    }
    if (data.containsKey('concurrent_rate')) {
      context.handle(
        _concurrentRateMeta,
        concurrentRate.isAcceptableOrUnknown(
          data['concurrent_rate']!,
          _concurrentRateMeta,
        ),
      );
    }
    if (data.containsKey('header')) {
      context.handle(
        _headerMeta,
        header.isAcceptableOrUnknown(data['header']!, _headerMeta),
      );
    }
    if (data.containsKey('login_url')) {
      context.handle(
        _loginUrlMeta,
        loginUrl.isAcceptableOrUnknown(data['login_url']!, _loginUrlMeta),
      );
    }
    if (data.containsKey('login_ui')) {
      context.handle(
        _loginUiMeta,
        loginUi.isAcceptableOrUnknown(data['login_ui']!, _loginUiMeta),
      );
    }
    if (data.containsKey('login_check_js')) {
      context.handle(
        _loginCheckJsMeta,
        loginCheckJs.isAcceptableOrUnknown(
          data['login_check_js']!,
          _loginCheckJsMeta,
        ),
      );
    }
    if (data.containsKey('cover_decode_js')) {
      context.handle(
        _coverDecodeJsMeta,
        coverDecodeJs.isAcceptableOrUnknown(
          data['cover_decode_js']!,
          _coverDecodeJsMeta,
        ),
      );
    }
    if (data.containsKey('sort_url')) {
      context.handle(
        _sortUrlMeta,
        sortUrl.isAcceptableOrUnknown(data['sort_url']!, _sortUrlMeta),
      );
    }
    if (data.containsKey('article_style')) {
      context.handle(
        _articleStyleMeta,
        articleStyle.isAcceptableOrUnknown(
          data['article_style']!,
          _articleStyleMeta,
        ),
      );
    }
    if (data.containsKey('rule_articles')) {
      context.handle(
        _ruleArticlesMeta,
        ruleArticles.isAcceptableOrUnknown(
          data['rule_articles']!,
          _ruleArticlesMeta,
        ),
      );
    }
    if (data.containsKey('rule_next_page')) {
      context.handle(
        _ruleNextPageMeta,
        ruleNextPage.isAcceptableOrUnknown(
          data['rule_next_page']!,
          _ruleNextPageMeta,
        ),
      );
    }
    if (data.containsKey('rule_title')) {
      context.handle(
        _ruleTitleMeta,
        ruleTitle.isAcceptableOrUnknown(data['rule_title']!, _ruleTitleMeta),
      );
    }
    if (data.containsKey('rule_pub_date')) {
      context.handle(
        _rulePubDateMeta,
        rulePubDate.isAcceptableOrUnknown(
          data['rule_pub_date']!,
          _rulePubDateMeta,
        ),
      );
    }
    if (data.containsKey('rule_description')) {
      context.handle(
        _ruleDescriptionMeta,
        ruleDescription.isAcceptableOrUnknown(
          data['rule_description']!,
          _ruleDescriptionMeta,
        ),
      );
    }
    if (data.containsKey('rule_image')) {
      context.handle(
        _ruleImageMeta,
        ruleImage.isAcceptableOrUnknown(data['rule_image']!, _ruleImageMeta),
      );
    }
    if (data.containsKey('rule_link')) {
      context.handle(
        _ruleLinkMeta,
        ruleLink.isAcceptableOrUnknown(data['rule_link']!, _ruleLinkMeta),
      );
    }
    if (data.containsKey('rule_content')) {
      context.handle(
        _ruleContentMeta,
        ruleContent.isAcceptableOrUnknown(
          data['rule_content']!,
          _ruleContentMeta,
        ),
      );
    }
    if (data.containsKey('content_whitelist')) {
      context.handle(
        _contentWhitelistMeta,
        contentWhitelist.isAcceptableOrUnknown(
          data['content_whitelist']!,
          _contentWhitelistMeta,
        ),
      );
    }
    if (data.containsKey('content_blacklist')) {
      context.handle(
        _contentBlacklistMeta,
        contentBlacklist.isAcceptableOrUnknown(
          data['content_blacklist']!,
          _contentBlacklistMeta,
        ),
      );
    }
    if (data.containsKey('should_override_url_loading')) {
      context.handle(
        _shouldOverrideUrlLoadingMeta,
        shouldOverrideUrlLoading.isAcceptableOrUnknown(
          data['should_override_url_loading']!,
          _shouldOverrideUrlLoadingMeta,
        ),
      );
    }
    if (data.containsKey('style')) {
      context.handle(
        _styleMeta,
        style.isAcceptableOrUnknown(data['style']!, _styleMeta),
      );
    }
    if (data.containsKey('inject_js')) {
      context.handle(
        _injectJsMeta,
        injectJs.isAcceptableOrUnknown(data['inject_js']!, _injectJsMeta),
      );
    }
    if (data.containsKey('preload_js')) {
      context.handle(
        _preloadJsMeta,
        preloadJs.isAcceptableOrUnknown(data['preload_js']!, _preloadJsMeta),
      );
    }
    if (data.containsKey('start_html')) {
      context.handle(
        _startHtmlMeta,
        startHtml.isAcceptableOrUnknown(data['start_html']!, _startHtmlMeta),
      );
    }
    if (data.containsKey('start_style')) {
      context.handle(
        _startStyleMeta,
        startStyle.isAcceptableOrUnknown(data['start_style']!, _startStyleMeta),
      );
    }
    if (data.containsKey('start_js')) {
      context.handle(
        _startJsMeta,
        startJs.isAcceptableOrUnknown(data['start_js']!, _startJsMeta),
      );
    }
    if (data.containsKey('last_update_time')) {
      context.handle(
        _lastUpdateTimeMeta,
        lastUpdateTime.isAcceptableOrUnknown(
          data['last_update_time']!,
          _lastUpdateTimeMeta,
        ),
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
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('search_url')) {
      context.handle(
        _searchUrlMeta,
        searchUrl.isAcceptableOrUnknown(data['search_url']!, _searchUrlMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sourceUrl};
  @override
  RssSource map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RssSource(
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      )!,
      sourceName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_name'],
      )!,
      sourceIcon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_icon'],
      )!,
      sourceGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_group'],
      ),
      sourceComment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_comment'],
      ),
      enabled: $RssSourcesTable.$converterenabled.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}enabled'],
        )!,
      ),
      variableComment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variable_comment'],
      ),
      jsLib: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}js_lib'],
      ),
      enabledCookieJar: $RssSourcesTable.$converterenabledCookieJar.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}enabled_cookie_jar'],
        )!,
      ),
      concurrentRate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}concurrent_rate'],
      ),
      header: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}header'],
      ),
      loginUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}login_url'],
      ),
      loginUi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}login_ui'],
      ),
      loginCheckJs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}login_check_js'],
      ),
      coverDecodeJs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_decode_js'],
      ),
      sortUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sort_url'],
      ),
      singleUrl: $RssSourcesTable.$convertersingleUrl.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}single_url'],
        )!,
      ),
      articleStyle: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}article_style'],
      )!,
      ruleArticles: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rule_articles'],
      ),
      ruleNextPage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rule_next_page'],
      ),
      ruleTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rule_title'],
      ),
      rulePubDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rule_pub_date'],
      ),
      ruleDescription: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rule_description'],
      ),
      ruleImage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rule_image'],
      ),
      ruleLink: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rule_link'],
      ),
      ruleContent: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rule_content'],
      ),
      contentWhitelist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_whitelist'],
      ),
      contentBlacklist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_blacklist'],
      ),
      shouldOverrideUrlLoading: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}should_override_url_loading'],
      ),
      style: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}style'],
      ),
      enableJs: $RssSourcesTable.$converterenableJs.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}enable_js'],
        )!,
      ),
      loadWithBaseUrl: $RssSourcesTable.$converterloadWithBaseUrl.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}load_with_base_url'],
        )!,
      ),
      injectJs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}inject_js'],
      ),
      preloadJs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preload_js'],
      ),
      startHtml: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_html'],
      ),
      startStyle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_style'],
      ),
      startJs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_js'],
      ),
      showWebLog: $RssSourcesTable.$convertershowWebLog.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}show_web_log'],
        )!,
      ),
      lastUpdateTime: attachedDatabase.typeMapping.read(
        DriftSqlType.bigInt,
        data['${effectivePrefix}last_update_time'],
      )!,
      customOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}custom_order'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}type'],
      )!,
      preload: $RssSourcesTable.$converterpreload.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}preload'],
        )!,
      ),
      cacheFirst: $RssSourcesTable.$convertercacheFirst.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}cache_first'],
        )!,
      ),
      searchUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}search_url'],
      ),
    );
  }

  @override
  $RssSourcesTable createAlias(String alias) {
    return $RssSourcesTable(attachedDatabase, alias);
  }

  static TypeConverter<bool, int> $converterenabled = const BoolIntConverter();
  static TypeConverter<bool, int> $converterenabledCookieJar =
      const BoolIntConverter();
  static TypeConverter<bool, int> $convertersingleUrl =
      const BoolIntConverter();
  static TypeConverter<bool, int> $converterenableJs = const BoolIntConverter();
  static TypeConverter<bool, int> $converterloadWithBaseUrl =
      const BoolIntConverter();
  static TypeConverter<bool, int> $convertershowWebLog =
      const BoolIntConverter();
  static TypeConverter<bool, int> $converterpreload = const BoolIntConverter();
  static TypeConverter<bool, int> $convertercacheFirst =
      const BoolIntConverter();
}

class RssSource extends DataClass implements Insertable<RssSource> {
  final String sourceUrl;
  final String sourceName;
  final String sourceIcon;
  final String? sourceGroup;
  final String? sourceComment;
  final bool enabled;
  final String? variableComment;
  final String? jsLib;
  final bool enabledCookieJar;
  final String? concurrentRate;
  final String? header;
  final String? loginUrl;
  final String? loginUi;
  final String? loginCheckJs;
  final String? coverDecodeJs;
  final String? sortUrl;
  final bool singleUrl;
  final int articleStyle;
  final String? ruleArticles;
  final String? ruleNextPage;
  final String? ruleTitle;
  final String? rulePubDate;
  final String? ruleDescription;
  final String? ruleImage;
  final String? ruleLink;
  final String? ruleContent;
  final String? contentWhitelist;
  final String? contentBlacklist;
  final String? shouldOverrideUrlLoading;
  final String? style;
  final bool enableJs;
  final bool loadWithBaseUrl;
  final String? injectJs;
  final String? preloadJs;
  final String? startHtml;
  final String? startStyle;
  final String? startJs;
  final bool showWebLog;
  final BigInt lastUpdateTime;
  final int customOrder;
  final int type;
  final bool preload;
  final bool cacheFirst;
  final String? searchUrl;
  const RssSource({
    required this.sourceUrl,
    required this.sourceName,
    required this.sourceIcon,
    this.sourceGroup,
    this.sourceComment,
    required this.enabled,
    this.variableComment,
    this.jsLib,
    required this.enabledCookieJar,
    this.concurrentRate,
    this.header,
    this.loginUrl,
    this.loginUi,
    this.loginCheckJs,
    this.coverDecodeJs,
    this.sortUrl,
    required this.singleUrl,
    required this.articleStyle,
    this.ruleArticles,
    this.ruleNextPage,
    this.ruleTitle,
    this.rulePubDate,
    this.ruleDescription,
    this.ruleImage,
    this.ruleLink,
    this.ruleContent,
    this.contentWhitelist,
    this.contentBlacklist,
    this.shouldOverrideUrlLoading,
    this.style,
    required this.enableJs,
    required this.loadWithBaseUrl,
    this.injectJs,
    this.preloadJs,
    this.startHtml,
    this.startStyle,
    this.startJs,
    required this.showWebLog,
    required this.lastUpdateTime,
    required this.customOrder,
    required this.type,
    required this.preload,
    required this.cacheFirst,
    this.searchUrl,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['source_url'] = Variable<String>(sourceUrl);
    map['source_name'] = Variable<String>(sourceName);
    map['source_icon'] = Variable<String>(sourceIcon);
    if (!nullToAbsent || sourceGroup != null) {
      map['source_group'] = Variable<String>(sourceGroup);
    }
    if (!nullToAbsent || sourceComment != null) {
      map['source_comment'] = Variable<String>(sourceComment);
    }
    {
      map['enabled'] = Variable<int>(
        $RssSourcesTable.$converterenabled.toSql(enabled),
      );
    }
    if (!nullToAbsent || variableComment != null) {
      map['variable_comment'] = Variable<String>(variableComment);
    }
    if (!nullToAbsent || jsLib != null) {
      map['js_lib'] = Variable<String>(jsLib);
    }
    {
      map['enabled_cookie_jar'] = Variable<int>(
        $RssSourcesTable.$converterenabledCookieJar.toSql(enabledCookieJar),
      );
    }
    if (!nullToAbsent || concurrentRate != null) {
      map['concurrent_rate'] = Variable<String>(concurrentRate);
    }
    if (!nullToAbsent || header != null) {
      map['header'] = Variable<String>(header);
    }
    if (!nullToAbsent || loginUrl != null) {
      map['login_url'] = Variable<String>(loginUrl);
    }
    if (!nullToAbsent || loginUi != null) {
      map['login_ui'] = Variable<String>(loginUi);
    }
    if (!nullToAbsent || loginCheckJs != null) {
      map['login_check_js'] = Variable<String>(loginCheckJs);
    }
    if (!nullToAbsent || coverDecodeJs != null) {
      map['cover_decode_js'] = Variable<String>(coverDecodeJs);
    }
    if (!nullToAbsent || sortUrl != null) {
      map['sort_url'] = Variable<String>(sortUrl);
    }
    {
      map['single_url'] = Variable<int>(
        $RssSourcesTable.$convertersingleUrl.toSql(singleUrl),
      );
    }
    map['article_style'] = Variable<int>(articleStyle);
    if (!nullToAbsent || ruleArticles != null) {
      map['rule_articles'] = Variable<String>(ruleArticles);
    }
    if (!nullToAbsent || ruleNextPage != null) {
      map['rule_next_page'] = Variable<String>(ruleNextPage);
    }
    if (!nullToAbsent || ruleTitle != null) {
      map['rule_title'] = Variable<String>(ruleTitle);
    }
    if (!nullToAbsent || rulePubDate != null) {
      map['rule_pub_date'] = Variable<String>(rulePubDate);
    }
    if (!nullToAbsent || ruleDescription != null) {
      map['rule_description'] = Variable<String>(ruleDescription);
    }
    if (!nullToAbsent || ruleImage != null) {
      map['rule_image'] = Variable<String>(ruleImage);
    }
    if (!nullToAbsent || ruleLink != null) {
      map['rule_link'] = Variable<String>(ruleLink);
    }
    if (!nullToAbsent || ruleContent != null) {
      map['rule_content'] = Variable<String>(ruleContent);
    }
    if (!nullToAbsent || contentWhitelist != null) {
      map['content_whitelist'] = Variable<String>(contentWhitelist);
    }
    if (!nullToAbsent || contentBlacklist != null) {
      map['content_blacklist'] = Variable<String>(contentBlacklist);
    }
    if (!nullToAbsent || shouldOverrideUrlLoading != null) {
      map['should_override_url_loading'] = Variable<String>(
        shouldOverrideUrlLoading,
      );
    }
    if (!nullToAbsent || style != null) {
      map['style'] = Variable<String>(style);
    }
    {
      map['enable_js'] = Variable<int>(
        $RssSourcesTable.$converterenableJs.toSql(enableJs),
      );
    }
    {
      map['load_with_base_url'] = Variable<int>(
        $RssSourcesTable.$converterloadWithBaseUrl.toSql(loadWithBaseUrl),
      );
    }
    if (!nullToAbsent || injectJs != null) {
      map['inject_js'] = Variable<String>(injectJs);
    }
    if (!nullToAbsent || preloadJs != null) {
      map['preload_js'] = Variable<String>(preloadJs);
    }
    if (!nullToAbsent || startHtml != null) {
      map['start_html'] = Variable<String>(startHtml);
    }
    if (!nullToAbsent || startStyle != null) {
      map['start_style'] = Variable<String>(startStyle);
    }
    if (!nullToAbsent || startJs != null) {
      map['start_js'] = Variable<String>(startJs);
    }
    {
      map['show_web_log'] = Variable<int>(
        $RssSourcesTable.$convertershowWebLog.toSql(showWebLog),
      );
    }
    map['last_update_time'] = Variable<BigInt>(lastUpdateTime);
    map['custom_order'] = Variable<int>(customOrder);
    map['type'] = Variable<int>(type);
    {
      map['preload'] = Variable<int>(
        $RssSourcesTable.$converterpreload.toSql(preload),
      );
    }
    {
      map['cache_first'] = Variable<int>(
        $RssSourcesTable.$convertercacheFirst.toSql(cacheFirst),
      );
    }
    if (!nullToAbsent || searchUrl != null) {
      map['search_url'] = Variable<String>(searchUrl);
    }
    return map;
  }

  RssSourcesCompanion toCompanion(bool nullToAbsent) {
    return RssSourcesCompanion(
      sourceUrl: Value(sourceUrl),
      sourceName: Value(sourceName),
      sourceIcon: Value(sourceIcon),
      sourceGroup: sourceGroup == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceGroup),
      sourceComment: sourceComment == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceComment),
      enabled: Value(enabled),
      variableComment: variableComment == null && nullToAbsent
          ? const Value.absent()
          : Value(variableComment),
      jsLib: jsLib == null && nullToAbsent
          ? const Value.absent()
          : Value(jsLib),
      enabledCookieJar: Value(enabledCookieJar),
      concurrentRate: concurrentRate == null && nullToAbsent
          ? const Value.absent()
          : Value(concurrentRate),
      header: header == null && nullToAbsent
          ? const Value.absent()
          : Value(header),
      loginUrl: loginUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(loginUrl),
      loginUi: loginUi == null && nullToAbsent
          ? const Value.absent()
          : Value(loginUi),
      loginCheckJs: loginCheckJs == null && nullToAbsent
          ? const Value.absent()
          : Value(loginCheckJs),
      coverDecodeJs: coverDecodeJs == null && nullToAbsent
          ? const Value.absent()
          : Value(coverDecodeJs),
      sortUrl: sortUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(sortUrl),
      singleUrl: Value(singleUrl),
      articleStyle: Value(articleStyle),
      ruleArticles: ruleArticles == null && nullToAbsent
          ? const Value.absent()
          : Value(ruleArticles),
      ruleNextPage: ruleNextPage == null && nullToAbsent
          ? const Value.absent()
          : Value(ruleNextPage),
      ruleTitle: ruleTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(ruleTitle),
      rulePubDate: rulePubDate == null && nullToAbsent
          ? const Value.absent()
          : Value(rulePubDate),
      ruleDescription: ruleDescription == null && nullToAbsent
          ? const Value.absent()
          : Value(ruleDescription),
      ruleImage: ruleImage == null && nullToAbsent
          ? const Value.absent()
          : Value(ruleImage),
      ruleLink: ruleLink == null && nullToAbsent
          ? const Value.absent()
          : Value(ruleLink),
      ruleContent: ruleContent == null && nullToAbsent
          ? const Value.absent()
          : Value(ruleContent),
      contentWhitelist: contentWhitelist == null && nullToAbsent
          ? const Value.absent()
          : Value(contentWhitelist),
      contentBlacklist: contentBlacklist == null && nullToAbsent
          ? const Value.absent()
          : Value(contentBlacklist),
      shouldOverrideUrlLoading: shouldOverrideUrlLoading == null && nullToAbsent
          ? const Value.absent()
          : Value(shouldOverrideUrlLoading),
      style: style == null && nullToAbsent
          ? const Value.absent()
          : Value(style),
      enableJs: Value(enableJs),
      loadWithBaseUrl: Value(loadWithBaseUrl),
      injectJs: injectJs == null && nullToAbsent
          ? const Value.absent()
          : Value(injectJs),
      preloadJs: preloadJs == null && nullToAbsent
          ? const Value.absent()
          : Value(preloadJs),
      startHtml: startHtml == null && nullToAbsent
          ? const Value.absent()
          : Value(startHtml),
      startStyle: startStyle == null && nullToAbsent
          ? const Value.absent()
          : Value(startStyle),
      startJs: startJs == null && nullToAbsent
          ? const Value.absent()
          : Value(startJs),
      showWebLog: Value(showWebLog),
      lastUpdateTime: Value(lastUpdateTime),
      customOrder: Value(customOrder),
      type: Value(type),
      preload: Value(preload),
      cacheFirst: Value(cacheFirst),
      searchUrl: searchUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(searchUrl),
    );
  }

  factory RssSource.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RssSource(
      sourceUrl: serializer.fromJson<String>(json['sourceUrl']),
      sourceName: serializer.fromJson<String>(json['sourceName']),
      sourceIcon: serializer.fromJson<String>(json['sourceIcon']),
      sourceGroup: serializer.fromJson<String?>(json['sourceGroup']),
      sourceComment: serializer.fromJson<String?>(json['sourceComment']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      variableComment: serializer.fromJson<String?>(json['variableComment']),
      jsLib: serializer.fromJson<String?>(json['jsLib']),
      enabledCookieJar: serializer.fromJson<bool>(json['enabledCookieJar']),
      concurrentRate: serializer.fromJson<String?>(json['concurrentRate']),
      header: serializer.fromJson<String?>(json['header']),
      loginUrl: serializer.fromJson<String?>(json['loginUrl']),
      loginUi: serializer.fromJson<String?>(json['loginUi']),
      loginCheckJs: serializer.fromJson<String?>(json['loginCheckJs']),
      coverDecodeJs: serializer.fromJson<String?>(json['coverDecodeJs']),
      sortUrl: serializer.fromJson<String?>(json['sortUrl']),
      singleUrl: serializer.fromJson<bool>(json['singleUrl']),
      articleStyle: serializer.fromJson<int>(json['articleStyle']),
      ruleArticles: serializer.fromJson<String?>(json['ruleArticles']),
      ruleNextPage: serializer.fromJson<String?>(json['ruleNextPage']),
      ruleTitle: serializer.fromJson<String?>(json['ruleTitle']),
      rulePubDate: serializer.fromJson<String?>(json['rulePubDate']),
      ruleDescription: serializer.fromJson<String?>(json['ruleDescription']),
      ruleImage: serializer.fromJson<String?>(json['ruleImage']),
      ruleLink: serializer.fromJson<String?>(json['ruleLink']),
      ruleContent: serializer.fromJson<String?>(json['ruleContent']),
      contentWhitelist: serializer.fromJson<String?>(json['contentWhitelist']),
      contentBlacklist: serializer.fromJson<String?>(json['contentBlacklist']),
      shouldOverrideUrlLoading: serializer.fromJson<String?>(
        json['shouldOverrideUrlLoading'],
      ),
      style: serializer.fromJson<String?>(json['style']),
      enableJs: serializer.fromJson<bool>(json['enableJs']),
      loadWithBaseUrl: serializer.fromJson<bool>(json['loadWithBaseUrl']),
      injectJs: serializer.fromJson<String?>(json['injectJs']),
      preloadJs: serializer.fromJson<String?>(json['preloadJs']),
      startHtml: serializer.fromJson<String?>(json['startHtml']),
      startStyle: serializer.fromJson<String?>(json['startStyle']),
      startJs: serializer.fromJson<String?>(json['startJs']),
      showWebLog: serializer.fromJson<bool>(json['showWebLog']),
      lastUpdateTime: serializer.fromJson<BigInt>(json['lastUpdateTime']),
      customOrder: serializer.fromJson<int>(json['customOrder']),
      type: serializer.fromJson<int>(json['type']),
      preload: serializer.fromJson<bool>(json['preload']),
      cacheFirst: serializer.fromJson<bool>(json['cacheFirst']),
      searchUrl: serializer.fromJson<String?>(json['searchUrl']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sourceUrl': serializer.toJson<String>(sourceUrl),
      'sourceName': serializer.toJson<String>(sourceName),
      'sourceIcon': serializer.toJson<String>(sourceIcon),
      'sourceGroup': serializer.toJson<String?>(sourceGroup),
      'sourceComment': serializer.toJson<String?>(sourceComment),
      'enabled': serializer.toJson<bool>(enabled),
      'variableComment': serializer.toJson<String?>(variableComment),
      'jsLib': serializer.toJson<String?>(jsLib),
      'enabledCookieJar': serializer.toJson<bool>(enabledCookieJar),
      'concurrentRate': serializer.toJson<String?>(concurrentRate),
      'header': serializer.toJson<String?>(header),
      'loginUrl': serializer.toJson<String?>(loginUrl),
      'loginUi': serializer.toJson<String?>(loginUi),
      'loginCheckJs': serializer.toJson<String?>(loginCheckJs),
      'coverDecodeJs': serializer.toJson<String?>(coverDecodeJs),
      'sortUrl': serializer.toJson<String?>(sortUrl),
      'singleUrl': serializer.toJson<bool>(singleUrl),
      'articleStyle': serializer.toJson<int>(articleStyle),
      'ruleArticles': serializer.toJson<String?>(ruleArticles),
      'ruleNextPage': serializer.toJson<String?>(ruleNextPage),
      'ruleTitle': serializer.toJson<String?>(ruleTitle),
      'rulePubDate': serializer.toJson<String?>(rulePubDate),
      'ruleDescription': serializer.toJson<String?>(ruleDescription),
      'ruleImage': serializer.toJson<String?>(ruleImage),
      'ruleLink': serializer.toJson<String?>(ruleLink),
      'ruleContent': serializer.toJson<String?>(ruleContent),
      'contentWhitelist': serializer.toJson<String?>(contentWhitelist),
      'contentBlacklist': serializer.toJson<String?>(contentBlacklist),
      'shouldOverrideUrlLoading': serializer.toJson<String?>(
        shouldOverrideUrlLoading,
      ),
      'style': serializer.toJson<String?>(style),
      'enableJs': serializer.toJson<bool>(enableJs),
      'loadWithBaseUrl': serializer.toJson<bool>(loadWithBaseUrl),
      'injectJs': serializer.toJson<String?>(injectJs),
      'preloadJs': serializer.toJson<String?>(preloadJs),
      'startHtml': serializer.toJson<String?>(startHtml),
      'startStyle': serializer.toJson<String?>(startStyle),
      'startJs': serializer.toJson<String?>(startJs),
      'showWebLog': serializer.toJson<bool>(showWebLog),
      'lastUpdateTime': serializer.toJson<BigInt>(lastUpdateTime),
      'customOrder': serializer.toJson<int>(customOrder),
      'type': serializer.toJson<int>(type),
      'preload': serializer.toJson<bool>(preload),
      'cacheFirst': serializer.toJson<bool>(cacheFirst),
      'searchUrl': serializer.toJson<String?>(searchUrl),
    };
  }

  RssSource copyWith({
    String? sourceUrl,
    String? sourceName,
    String? sourceIcon,
    Value<String?> sourceGroup = const Value.absent(),
    Value<String?> sourceComment = const Value.absent(),
    bool? enabled,
    Value<String?> variableComment = const Value.absent(),
    Value<String?> jsLib = const Value.absent(),
    bool? enabledCookieJar,
    Value<String?> concurrentRate = const Value.absent(),
    Value<String?> header = const Value.absent(),
    Value<String?> loginUrl = const Value.absent(),
    Value<String?> loginUi = const Value.absent(),
    Value<String?> loginCheckJs = const Value.absent(),
    Value<String?> coverDecodeJs = const Value.absent(),
    Value<String?> sortUrl = const Value.absent(),
    bool? singleUrl,
    int? articleStyle,
    Value<String?> ruleArticles = const Value.absent(),
    Value<String?> ruleNextPage = const Value.absent(),
    Value<String?> ruleTitle = const Value.absent(),
    Value<String?> rulePubDate = const Value.absent(),
    Value<String?> ruleDescription = const Value.absent(),
    Value<String?> ruleImage = const Value.absent(),
    Value<String?> ruleLink = const Value.absent(),
    Value<String?> ruleContent = const Value.absent(),
    Value<String?> contentWhitelist = const Value.absent(),
    Value<String?> contentBlacklist = const Value.absent(),
    Value<String?> shouldOverrideUrlLoading = const Value.absent(),
    Value<String?> style = const Value.absent(),
    bool? enableJs,
    bool? loadWithBaseUrl,
    Value<String?> injectJs = const Value.absent(),
    Value<String?> preloadJs = const Value.absent(),
    Value<String?> startHtml = const Value.absent(),
    Value<String?> startStyle = const Value.absent(),
    Value<String?> startJs = const Value.absent(),
    bool? showWebLog,
    BigInt? lastUpdateTime,
    int? customOrder,
    int? type,
    bool? preload,
    bool? cacheFirst,
    Value<String?> searchUrl = const Value.absent(),
  }) => RssSource(
    sourceUrl: sourceUrl ?? this.sourceUrl,
    sourceName: sourceName ?? this.sourceName,
    sourceIcon: sourceIcon ?? this.sourceIcon,
    sourceGroup: sourceGroup.present ? sourceGroup.value : this.sourceGroup,
    sourceComment: sourceComment.present
        ? sourceComment.value
        : this.sourceComment,
    enabled: enabled ?? this.enabled,
    variableComment: variableComment.present
        ? variableComment.value
        : this.variableComment,
    jsLib: jsLib.present ? jsLib.value : this.jsLib,
    enabledCookieJar: enabledCookieJar ?? this.enabledCookieJar,
    concurrentRate: concurrentRate.present
        ? concurrentRate.value
        : this.concurrentRate,
    header: header.present ? header.value : this.header,
    loginUrl: loginUrl.present ? loginUrl.value : this.loginUrl,
    loginUi: loginUi.present ? loginUi.value : this.loginUi,
    loginCheckJs: loginCheckJs.present ? loginCheckJs.value : this.loginCheckJs,
    coverDecodeJs: coverDecodeJs.present
        ? coverDecodeJs.value
        : this.coverDecodeJs,
    sortUrl: sortUrl.present ? sortUrl.value : this.sortUrl,
    singleUrl: singleUrl ?? this.singleUrl,
    articleStyle: articleStyle ?? this.articleStyle,
    ruleArticles: ruleArticles.present ? ruleArticles.value : this.ruleArticles,
    ruleNextPage: ruleNextPage.present ? ruleNextPage.value : this.ruleNextPage,
    ruleTitle: ruleTitle.present ? ruleTitle.value : this.ruleTitle,
    rulePubDate: rulePubDate.present ? rulePubDate.value : this.rulePubDate,
    ruleDescription: ruleDescription.present
        ? ruleDescription.value
        : this.ruleDescription,
    ruleImage: ruleImage.present ? ruleImage.value : this.ruleImage,
    ruleLink: ruleLink.present ? ruleLink.value : this.ruleLink,
    ruleContent: ruleContent.present ? ruleContent.value : this.ruleContent,
    contentWhitelist: contentWhitelist.present
        ? contentWhitelist.value
        : this.contentWhitelist,
    contentBlacklist: contentBlacklist.present
        ? contentBlacklist.value
        : this.contentBlacklist,
    shouldOverrideUrlLoading: shouldOverrideUrlLoading.present
        ? shouldOverrideUrlLoading.value
        : this.shouldOverrideUrlLoading,
    style: style.present ? style.value : this.style,
    enableJs: enableJs ?? this.enableJs,
    loadWithBaseUrl: loadWithBaseUrl ?? this.loadWithBaseUrl,
    injectJs: injectJs.present ? injectJs.value : this.injectJs,
    preloadJs: preloadJs.present ? preloadJs.value : this.preloadJs,
    startHtml: startHtml.present ? startHtml.value : this.startHtml,
    startStyle: startStyle.present ? startStyle.value : this.startStyle,
    startJs: startJs.present ? startJs.value : this.startJs,
    showWebLog: showWebLog ?? this.showWebLog,
    lastUpdateTime: lastUpdateTime ?? this.lastUpdateTime,
    customOrder: customOrder ?? this.customOrder,
    type: type ?? this.type,
    preload: preload ?? this.preload,
    cacheFirst: cacheFirst ?? this.cacheFirst,
    searchUrl: searchUrl.present ? searchUrl.value : this.searchUrl,
  );
  RssSource copyWithCompanion(RssSourcesCompanion data) {
    return RssSource(
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      sourceName: data.sourceName.present
          ? data.sourceName.value
          : this.sourceName,
      sourceIcon: data.sourceIcon.present
          ? data.sourceIcon.value
          : this.sourceIcon,
      sourceGroup: data.sourceGroup.present
          ? data.sourceGroup.value
          : this.sourceGroup,
      sourceComment: data.sourceComment.present
          ? data.sourceComment.value
          : this.sourceComment,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      variableComment: data.variableComment.present
          ? data.variableComment.value
          : this.variableComment,
      jsLib: data.jsLib.present ? data.jsLib.value : this.jsLib,
      enabledCookieJar: data.enabledCookieJar.present
          ? data.enabledCookieJar.value
          : this.enabledCookieJar,
      concurrentRate: data.concurrentRate.present
          ? data.concurrentRate.value
          : this.concurrentRate,
      header: data.header.present ? data.header.value : this.header,
      loginUrl: data.loginUrl.present ? data.loginUrl.value : this.loginUrl,
      loginUi: data.loginUi.present ? data.loginUi.value : this.loginUi,
      loginCheckJs: data.loginCheckJs.present
          ? data.loginCheckJs.value
          : this.loginCheckJs,
      coverDecodeJs: data.coverDecodeJs.present
          ? data.coverDecodeJs.value
          : this.coverDecodeJs,
      sortUrl: data.sortUrl.present ? data.sortUrl.value : this.sortUrl,
      singleUrl: data.singleUrl.present ? data.singleUrl.value : this.singleUrl,
      articleStyle: data.articleStyle.present
          ? data.articleStyle.value
          : this.articleStyle,
      ruleArticles: data.ruleArticles.present
          ? data.ruleArticles.value
          : this.ruleArticles,
      ruleNextPage: data.ruleNextPage.present
          ? data.ruleNextPage.value
          : this.ruleNextPage,
      ruleTitle: data.ruleTitle.present ? data.ruleTitle.value : this.ruleTitle,
      rulePubDate: data.rulePubDate.present
          ? data.rulePubDate.value
          : this.rulePubDate,
      ruleDescription: data.ruleDescription.present
          ? data.ruleDescription.value
          : this.ruleDescription,
      ruleImage: data.ruleImage.present ? data.ruleImage.value : this.ruleImage,
      ruleLink: data.ruleLink.present ? data.ruleLink.value : this.ruleLink,
      ruleContent: data.ruleContent.present
          ? data.ruleContent.value
          : this.ruleContent,
      contentWhitelist: data.contentWhitelist.present
          ? data.contentWhitelist.value
          : this.contentWhitelist,
      contentBlacklist: data.contentBlacklist.present
          ? data.contentBlacklist.value
          : this.contentBlacklist,
      shouldOverrideUrlLoading: data.shouldOverrideUrlLoading.present
          ? data.shouldOverrideUrlLoading.value
          : this.shouldOverrideUrlLoading,
      style: data.style.present ? data.style.value : this.style,
      enableJs: data.enableJs.present ? data.enableJs.value : this.enableJs,
      loadWithBaseUrl: data.loadWithBaseUrl.present
          ? data.loadWithBaseUrl.value
          : this.loadWithBaseUrl,
      injectJs: data.injectJs.present ? data.injectJs.value : this.injectJs,
      preloadJs: data.preloadJs.present ? data.preloadJs.value : this.preloadJs,
      startHtml: data.startHtml.present ? data.startHtml.value : this.startHtml,
      startStyle: data.startStyle.present
          ? data.startStyle.value
          : this.startStyle,
      startJs: data.startJs.present ? data.startJs.value : this.startJs,
      showWebLog: data.showWebLog.present
          ? data.showWebLog.value
          : this.showWebLog,
      lastUpdateTime: data.lastUpdateTime.present
          ? data.lastUpdateTime.value
          : this.lastUpdateTime,
      customOrder: data.customOrder.present
          ? data.customOrder.value
          : this.customOrder,
      type: data.type.present ? data.type.value : this.type,
      preload: data.preload.present ? data.preload.value : this.preload,
      cacheFirst: data.cacheFirst.present
          ? data.cacheFirst.value
          : this.cacheFirst,
      searchUrl: data.searchUrl.present ? data.searchUrl.value : this.searchUrl,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RssSource(')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('sourceName: $sourceName, ')
          ..write('sourceIcon: $sourceIcon, ')
          ..write('sourceGroup: $sourceGroup, ')
          ..write('sourceComment: $sourceComment, ')
          ..write('enabled: $enabled, ')
          ..write('variableComment: $variableComment, ')
          ..write('jsLib: $jsLib, ')
          ..write('enabledCookieJar: $enabledCookieJar, ')
          ..write('concurrentRate: $concurrentRate, ')
          ..write('header: $header, ')
          ..write('loginUrl: $loginUrl, ')
          ..write('loginUi: $loginUi, ')
          ..write('loginCheckJs: $loginCheckJs, ')
          ..write('coverDecodeJs: $coverDecodeJs, ')
          ..write('sortUrl: $sortUrl, ')
          ..write('singleUrl: $singleUrl, ')
          ..write('articleStyle: $articleStyle, ')
          ..write('ruleArticles: $ruleArticles, ')
          ..write('ruleNextPage: $ruleNextPage, ')
          ..write('ruleTitle: $ruleTitle, ')
          ..write('rulePubDate: $rulePubDate, ')
          ..write('ruleDescription: $ruleDescription, ')
          ..write('ruleImage: $ruleImage, ')
          ..write('ruleLink: $ruleLink, ')
          ..write('ruleContent: $ruleContent, ')
          ..write('contentWhitelist: $contentWhitelist, ')
          ..write('contentBlacklist: $contentBlacklist, ')
          ..write('shouldOverrideUrlLoading: $shouldOverrideUrlLoading, ')
          ..write('style: $style, ')
          ..write('enableJs: $enableJs, ')
          ..write('loadWithBaseUrl: $loadWithBaseUrl, ')
          ..write('injectJs: $injectJs, ')
          ..write('preloadJs: $preloadJs, ')
          ..write('startHtml: $startHtml, ')
          ..write('startStyle: $startStyle, ')
          ..write('startJs: $startJs, ')
          ..write('showWebLog: $showWebLog, ')
          ..write('lastUpdateTime: $lastUpdateTime, ')
          ..write('customOrder: $customOrder, ')
          ..write('type: $type, ')
          ..write('preload: $preload, ')
          ..write('cacheFirst: $cacheFirst, ')
          ..write('searchUrl: $searchUrl')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    sourceUrl,
    sourceName,
    sourceIcon,
    sourceGroup,
    sourceComment,
    enabled,
    variableComment,
    jsLib,
    enabledCookieJar,
    concurrentRate,
    header,
    loginUrl,
    loginUi,
    loginCheckJs,
    coverDecodeJs,
    sortUrl,
    singleUrl,
    articleStyle,
    ruleArticles,
    ruleNextPage,
    ruleTitle,
    rulePubDate,
    ruleDescription,
    ruleImage,
    ruleLink,
    ruleContent,
    contentWhitelist,
    contentBlacklist,
    shouldOverrideUrlLoading,
    style,
    enableJs,
    loadWithBaseUrl,
    injectJs,
    preloadJs,
    startHtml,
    startStyle,
    startJs,
    showWebLog,
    lastUpdateTime,
    customOrder,
    type,
    preload,
    cacheFirst,
    searchUrl,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RssSource &&
          other.sourceUrl == this.sourceUrl &&
          other.sourceName == this.sourceName &&
          other.sourceIcon == this.sourceIcon &&
          other.sourceGroup == this.sourceGroup &&
          other.sourceComment == this.sourceComment &&
          other.enabled == this.enabled &&
          other.variableComment == this.variableComment &&
          other.jsLib == this.jsLib &&
          other.enabledCookieJar == this.enabledCookieJar &&
          other.concurrentRate == this.concurrentRate &&
          other.header == this.header &&
          other.loginUrl == this.loginUrl &&
          other.loginUi == this.loginUi &&
          other.loginCheckJs == this.loginCheckJs &&
          other.coverDecodeJs == this.coverDecodeJs &&
          other.sortUrl == this.sortUrl &&
          other.singleUrl == this.singleUrl &&
          other.articleStyle == this.articleStyle &&
          other.ruleArticles == this.ruleArticles &&
          other.ruleNextPage == this.ruleNextPage &&
          other.ruleTitle == this.ruleTitle &&
          other.rulePubDate == this.rulePubDate &&
          other.ruleDescription == this.ruleDescription &&
          other.ruleImage == this.ruleImage &&
          other.ruleLink == this.ruleLink &&
          other.ruleContent == this.ruleContent &&
          other.contentWhitelist == this.contentWhitelist &&
          other.contentBlacklist == this.contentBlacklist &&
          other.shouldOverrideUrlLoading == this.shouldOverrideUrlLoading &&
          other.style == this.style &&
          other.enableJs == this.enableJs &&
          other.loadWithBaseUrl == this.loadWithBaseUrl &&
          other.injectJs == this.injectJs &&
          other.preloadJs == this.preloadJs &&
          other.startHtml == this.startHtml &&
          other.startStyle == this.startStyle &&
          other.startJs == this.startJs &&
          other.showWebLog == this.showWebLog &&
          other.lastUpdateTime == this.lastUpdateTime &&
          other.customOrder == this.customOrder &&
          other.type == this.type &&
          other.preload == this.preload &&
          other.cacheFirst == this.cacheFirst &&
          other.searchUrl == this.searchUrl);
}

class RssSourcesCompanion extends UpdateCompanion<RssSource> {
  final Value<String> sourceUrl;
  final Value<String> sourceName;
  final Value<String> sourceIcon;
  final Value<String?> sourceGroup;
  final Value<String?> sourceComment;
  final Value<bool> enabled;
  final Value<String?> variableComment;
  final Value<String?> jsLib;
  final Value<bool> enabledCookieJar;
  final Value<String?> concurrentRate;
  final Value<String?> header;
  final Value<String?> loginUrl;
  final Value<String?> loginUi;
  final Value<String?> loginCheckJs;
  final Value<String?> coverDecodeJs;
  final Value<String?> sortUrl;
  final Value<bool> singleUrl;
  final Value<int> articleStyle;
  final Value<String?> ruleArticles;
  final Value<String?> ruleNextPage;
  final Value<String?> ruleTitle;
  final Value<String?> rulePubDate;
  final Value<String?> ruleDescription;
  final Value<String?> ruleImage;
  final Value<String?> ruleLink;
  final Value<String?> ruleContent;
  final Value<String?> contentWhitelist;
  final Value<String?> contentBlacklist;
  final Value<String?> shouldOverrideUrlLoading;
  final Value<String?> style;
  final Value<bool> enableJs;
  final Value<bool> loadWithBaseUrl;
  final Value<String?> injectJs;
  final Value<String?> preloadJs;
  final Value<String?> startHtml;
  final Value<String?> startStyle;
  final Value<String?> startJs;
  final Value<bool> showWebLog;
  final Value<BigInt> lastUpdateTime;
  final Value<int> customOrder;
  final Value<int> type;
  final Value<bool> preload;
  final Value<bool> cacheFirst;
  final Value<String?> searchUrl;
  final Value<int> rowid;
  const RssSourcesCompanion({
    this.sourceUrl = const Value.absent(),
    this.sourceName = const Value.absent(),
    this.sourceIcon = const Value.absent(),
    this.sourceGroup = const Value.absent(),
    this.sourceComment = const Value.absent(),
    this.enabled = const Value.absent(),
    this.variableComment = const Value.absent(),
    this.jsLib = const Value.absent(),
    this.enabledCookieJar = const Value.absent(),
    this.concurrentRate = const Value.absent(),
    this.header = const Value.absent(),
    this.loginUrl = const Value.absent(),
    this.loginUi = const Value.absent(),
    this.loginCheckJs = const Value.absent(),
    this.coverDecodeJs = const Value.absent(),
    this.sortUrl = const Value.absent(),
    this.singleUrl = const Value.absent(),
    this.articleStyle = const Value.absent(),
    this.ruleArticles = const Value.absent(),
    this.ruleNextPage = const Value.absent(),
    this.ruleTitle = const Value.absent(),
    this.rulePubDate = const Value.absent(),
    this.ruleDescription = const Value.absent(),
    this.ruleImage = const Value.absent(),
    this.ruleLink = const Value.absent(),
    this.ruleContent = const Value.absent(),
    this.contentWhitelist = const Value.absent(),
    this.contentBlacklist = const Value.absent(),
    this.shouldOverrideUrlLoading = const Value.absent(),
    this.style = const Value.absent(),
    this.enableJs = const Value.absent(),
    this.loadWithBaseUrl = const Value.absent(),
    this.injectJs = const Value.absent(),
    this.preloadJs = const Value.absent(),
    this.startHtml = const Value.absent(),
    this.startStyle = const Value.absent(),
    this.startJs = const Value.absent(),
    this.showWebLog = const Value.absent(),
    this.lastUpdateTime = const Value.absent(),
    this.customOrder = const Value.absent(),
    this.type = const Value.absent(),
    this.preload = const Value.absent(),
    this.cacheFirst = const Value.absent(),
    this.searchUrl = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RssSourcesCompanion.insert({
    required String sourceUrl,
    this.sourceName = const Value.absent(),
    this.sourceIcon = const Value.absent(),
    this.sourceGroup = const Value.absent(),
    this.sourceComment = const Value.absent(),
    this.enabled = const Value.absent(),
    this.variableComment = const Value.absent(),
    this.jsLib = const Value.absent(),
    this.enabledCookieJar = const Value.absent(),
    this.concurrentRate = const Value.absent(),
    this.header = const Value.absent(),
    this.loginUrl = const Value.absent(),
    this.loginUi = const Value.absent(),
    this.loginCheckJs = const Value.absent(),
    this.coverDecodeJs = const Value.absent(),
    this.sortUrl = const Value.absent(),
    this.singleUrl = const Value.absent(),
    this.articleStyle = const Value.absent(),
    this.ruleArticles = const Value.absent(),
    this.ruleNextPage = const Value.absent(),
    this.ruleTitle = const Value.absent(),
    this.rulePubDate = const Value.absent(),
    this.ruleDescription = const Value.absent(),
    this.ruleImage = const Value.absent(),
    this.ruleLink = const Value.absent(),
    this.ruleContent = const Value.absent(),
    this.contentWhitelist = const Value.absent(),
    this.contentBlacklist = const Value.absent(),
    this.shouldOverrideUrlLoading = const Value.absent(),
    this.style = const Value.absent(),
    this.enableJs = const Value.absent(),
    this.loadWithBaseUrl = const Value.absent(),
    this.injectJs = const Value.absent(),
    this.preloadJs = const Value.absent(),
    this.startHtml = const Value.absent(),
    this.startStyle = const Value.absent(),
    this.startJs = const Value.absent(),
    this.showWebLog = const Value.absent(),
    this.lastUpdateTime = const Value.absent(),
    this.customOrder = const Value.absent(),
    this.type = const Value.absent(),
    this.preload = const Value.absent(),
    this.cacheFirst = const Value.absent(),
    this.searchUrl = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : sourceUrl = Value(sourceUrl);
  static Insertable<RssSource> custom({
    Expression<String>? sourceUrl,
    Expression<String>? sourceName,
    Expression<String>? sourceIcon,
    Expression<String>? sourceGroup,
    Expression<String>? sourceComment,
    Expression<int>? enabled,
    Expression<String>? variableComment,
    Expression<String>? jsLib,
    Expression<int>? enabledCookieJar,
    Expression<String>? concurrentRate,
    Expression<String>? header,
    Expression<String>? loginUrl,
    Expression<String>? loginUi,
    Expression<String>? loginCheckJs,
    Expression<String>? coverDecodeJs,
    Expression<String>? sortUrl,
    Expression<int>? singleUrl,
    Expression<int>? articleStyle,
    Expression<String>? ruleArticles,
    Expression<String>? ruleNextPage,
    Expression<String>? ruleTitle,
    Expression<String>? rulePubDate,
    Expression<String>? ruleDescription,
    Expression<String>? ruleImage,
    Expression<String>? ruleLink,
    Expression<String>? ruleContent,
    Expression<String>? contentWhitelist,
    Expression<String>? contentBlacklist,
    Expression<String>? shouldOverrideUrlLoading,
    Expression<String>? style,
    Expression<int>? enableJs,
    Expression<int>? loadWithBaseUrl,
    Expression<String>? injectJs,
    Expression<String>? preloadJs,
    Expression<String>? startHtml,
    Expression<String>? startStyle,
    Expression<String>? startJs,
    Expression<int>? showWebLog,
    Expression<BigInt>? lastUpdateTime,
    Expression<int>? customOrder,
    Expression<int>? type,
    Expression<int>? preload,
    Expression<int>? cacheFirst,
    Expression<String>? searchUrl,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (sourceName != null) 'source_name': sourceName,
      if (sourceIcon != null) 'source_icon': sourceIcon,
      if (sourceGroup != null) 'source_group': sourceGroup,
      if (sourceComment != null) 'source_comment': sourceComment,
      if (enabled != null) 'enabled': enabled,
      if (variableComment != null) 'variable_comment': variableComment,
      if (jsLib != null) 'js_lib': jsLib,
      if (enabledCookieJar != null) 'enabled_cookie_jar': enabledCookieJar,
      if (concurrentRate != null) 'concurrent_rate': concurrentRate,
      if (header != null) 'header': header,
      if (loginUrl != null) 'login_url': loginUrl,
      if (loginUi != null) 'login_ui': loginUi,
      if (loginCheckJs != null) 'login_check_js': loginCheckJs,
      if (coverDecodeJs != null) 'cover_decode_js': coverDecodeJs,
      if (sortUrl != null) 'sort_url': sortUrl,
      if (singleUrl != null) 'single_url': singleUrl,
      if (articleStyle != null) 'article_style': articleStyle,
      if (ruleArticles != null) 'rule_articles': ruleArticles,
      if (ruleNextPage != null) 'rule_next_page': ruleNextPage,
      if (ruleTitle != null) 'rule_title': ruleTitle,
      if (rulePubDate != null) 'rule_pub_date': rulePubDate,
      if (ruleDescription != null) 'rule_description': ruleDescription,
      if (ruleImage != null) 'rule_image': ruleImage,
      if (ruleLink != null) 'rule_link': ruleLink,
      if (ruleContent != null) 'rule_content': ruleContent,
      if (contentWhitelist != null) 'content_whitelist': contentWhitelist,
      if (contentBlacklist != null) 'content_blacklist': contentBlacklist,
      if (shouldOverrideUrlLoading != null)
        'should_override_url_loading': shouldOverrideUrlLoading,
      if (style != null) 'style': style,
      if (enableJs != null) 'enable_js': enableJs,
      if (loadWithBaseUrl != null) 'load_with_base_url': loadWithBaseUrl,
      if (injectJs != null) 'inject_js': injectJs,
      if (preloadJs != null) 'preload_js': preloadJs,
      if (startHtml != null) 'start_html': startHtml,
      if (startStyle != null) 'start_style': startStyle,
      if (startJs != null) 'start_js': startJs,
      if (showWebLog != null) 'show_web_log': showWebLog,
      if (lastUpdateTime != null) 'last_update_time': lastUpdateTime,
      if (customOrder != null) 'custom_order': customOrder,
      if (type != null) 'type': type,
      if (preload != null) 'preload': preload,
      if (cacheFirst != null) 'cache_first': cacheFirst,
      if (searchUrl != null) 'search_url': searchUrl,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RssSourcesCompanion copyWith({
    Value<String>? sourceUrl,
    Value<String>? sourceName,
    Value<String>? sourceIcon,
    Value<String?>? sourceGroup,
    Value<String?>? sourceComment,
    Value<bool>? enabled,
    Value<String?>? variableComment,
    Value<String?>? jsLib,
    Value<bool>? enabledCookieJar,
    Value<String?>? concurrentRate,
    Value<String?>? header,
    Value<String?>? loginUrl,
    Value<String?>? loginUi,
    Value<String?>? loginCheckJs,
    Value<String?>? coverDecodeJs,
    Value<String?>? sortUrl,
    Value<bool>? singleUrl,
    Value<int>? articleStyle,
    Value<String?>? ruleArticles,
    Value<String?>? ruleNextPage,
    Value<String?>? ruleTitle,
    Value<String?>? rulePubDate,
    Value<String?>? ruleDescription,
    Value<String?>? ruleImage,
    Value<String?>? ruleLink,
    Value<String?>? ruleContent,
    Value<String?>? contentWhitelist,
    Value<String?>? contentBlacklist,
    Value<String?>? shouldOverrideUrlLoading,
    Value<String?>? style,
    Value<bool>? enableJs,
    Value<bool>? loadWithBaseUrl,
    Value<String?>? injectJs,
    Value<String?>? preloadJs,
    Value<String?>? startHtml,
    Value<String?>? startStyle,
    Value<String?>? startJs,
    Value<bool>? showWebLog,
    Value<BigInt>? lastUpdateTime,
    Value<int>? customOrder,
    Value<int>? type,
    Value<bool>? preload,
    Value<bool>? cacheFirst,
    Value<String?>? searchUrl,
    Value<int>? rowid,
  }) {
    return RssSourcesCompanion(
      sourceUrl: sourceUrl ?? this.sourceUrl,
      sourceName: sourceName ?? this.sourceName,
      sourceIcon: sourceIcon ?? this.sourceIcon,
      sourceGroup: sourceGroup ?? this.sourceGroup,
      sourceComment: sourceComment ?? this.sourceComment,
      enabled: enabled ?? this.enabled,
      variableComment: variableComment ?? this.variableComment,
      jsLib: jsLib ?? this.jsLib,
      enabledCookieJar: enabledCookieJar ?? this.enabledCookieJar,
      concurrentRate: concurrentRate ?? this.concurrentRate,
      header: header ?? this.header,
      loginUrl: loginUrl ?? this.loginUrl,
      loginUi: loginUi ?? this.loginUi,
      loginCheckJs: loginCheckJs ?? this.loginCheckJs,
      coverDecodeJs: coverDecodeJs ?? this.coverDecodeJs,
      sortUrl: sortUrl ?? this.sortUrl,
      singleUrl: singleUrl ?? this.singleUrl,
      articleStyle: articleStyle ?? this.articleStyle,
      ruleArticles: ruleArticles ?? this.ruleArticles,
      ruleNextPage: ruleNextPage ?? this.ruleNextPage,
      ruleTitle: ruleTitle ?? this.ruleTitle,
      rulePubDate: rulePubDate ?? this.rulePubDate,
      ruleDescription: ruleDescription ?? this.ruleDescription,
      ruleImage: ruleImage ?? this.ruleImage,
      ruleLink: ruleLink ?? this.ruleLink,
      ruleContent: ruleContent ?? this.ruleContent,
      contentWhitelist: contentWhitelist ?? this.contentWhitelist,
      contentBlacklist: contentBlacklist ?? this.contentBlacklist,
      shouldOverrideUrlLoading:
          shouldOverrideUrlLoading ?? this.shouldOverrideUrlLoading,
      style: style ?? this.style,
      enableJs: enableJs ?? this.enableJs,
      loadWithBaseUrl: loadWithBaseUrl ?? this.loadWithBaseUrl,
      injectJs: injectJs ?? this.injectJs,
      preloadJs: preloadJs ?? this.preloadJs,
      startHtml: startHtml ?? this.startHtml,
      startStyle: startStyle ?? this.startStyle,
      startJs: startJs ?? this.startJs,
      showWebLog: showWebLog ?? this.showWebLog,
      lastUpdateTime: lastUpdateTime ?? this.lastUpdateTime,
      customOrder: customOrder ?? this.customOrder,
      type: type ?? this.type,
      preload: preload ?? this.preload,
      cacheFirst: cacheFirst ?? this.cacheFirst,
      searchUrl: searchUrl ?? this.searchUrl,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (sourceName.present) {
      map['source_name'] = Variable<String>(sourceName.value);
    }
    if (sourceIcon.present) {
      map['source_icon'] = Variable<String>(sourceIcon.value);
    }
    if (sourceGroup.present) {
      map['source_group'] = Variable<String>(sourceGroup.value);
    }
    if (sourceComment.present) {
      map['source_comment'] = Variable<String>(sourceComment.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<int>(
        $RssSourcesTable.$converterenabled.toSql(enabled.value),
      );
    }
    if (variableComment.present) {
      map['variable_comment'] = Variable<String>(variableComment.value);
    }
    if (jsLib.present) {
      map['js_lib'] = Variable<String>(jsLib.value);
    }
    if (enabledCookieJar.present) {
      map['enabled_cookie_jar'] = Variable<int>(
        $RssSourcesTable.$converterenabledCookieJar.toSql(
          enabledCookieJar.value,
        ),
      );
    }
    if (concurrentRate.present) {
      map['concurrent_rate'] = Variable<String>(concurrentRate.value);
    }
    if (header.present) {
      map['header'] = Variable<String>(header.value);
    }
    if (loginUrl.present) {
      map['login_url'] = Variable<String>(loginUrl.value);
    }
    if (loginUi.present) {
      map['login_ui'] = Variable<String>(loginUi.value);
    }
    if (loginCheckJs.present) {
      map['login_check_js'] = Variable<String>(loginCheckJs.value);
    }
    if (coverDecodeJs.present) {
      map['cover_decode_js'] = Variable<String>(coverDecodeJs.value);
    }
    if (sortUrl.present) {
      map['sort_url'] = Variable<String>(sortUrl.value);
    }
    if (singleUrl.present) {
      map['single_url'] = Variable<int>(
        $RssSourcesTable.$convertersingleUrl.toSql(singleUrl.value),
      );
    }
    if (articleStyle.present) {
      map['article_style'] = Variable<int>(articleStyle.value);
    }
    if (ruleArticles.present) {
      map['rule_articles'] = Variable<String>(ruleArticles.value);
    }
    if (ruleNextPage.present) {
      map['rule_next_page'] = Variable<String>(ruleNextPage.value);
    }
    if (ruleTitle.present) {
      map['rule_title'] = Variable<String>(ruleTitle.value);
    }
    if (rulePubDate.present) {
      map['rule_pub_date'] = Variable<String>(rulePubDate.value);
    }
    if (ruleDescription.present) {
      map['rule_description'] = Variable<String>(ruleDescription.value);
    }
    if (ruleImage.present) {
      map['rule_image'] = Variable<String>(ruleImage.value);
    }
    if (ruleLink.present) {
      map['rule_link'] = Variable<String>(ruleLink.value);
    }
    if (ruleContent.present) {
      map['rule_content'] = Variable<String>(ruleContent.value);
    }
    if (contentWhitelist.present) {
      map['content_whitelist'] = Variable<String>(contentWhitelist.value);
    }
    if (contentBlacklist.present) {
      map['content_blacklist'] = Variable<String>(contentBlacklist.value);
    }
    if (shouldOverrideUrlLoading.present) {
      map['should_override_url_loading'] = Variable<String>(
        shouldOverrideUrlLoading.value,
      );
    }
    if (style.present) {
      map['style'] = Variable<String>(style.value);
    }
    if (enableJs.present) {
      map['enable_js'] = Variable<int>(
        $RssSourcesTable.$converterenableJs.toSql(enableJs.value),
      );
    }
    if (loadWithBaseUrl.present) {
      map['load_with_base_url'] = Variable<int>(
        $RssSourcesTable.$converterloadWithBaseUrl.toSql(loadWithBaseUrl.value),
      );
    }
    if (injectJs.present) {
      map['inject_js'] = Variable<String>(injectJs.value);
    }
    if (preloadJs.present) {
      map['preload_js'] = Variable<String>(preloadJs.value);
    }
    if (startHtml.present) {
      map['start_html'] = Variable<String>(startHtml.value);
    }
    if (startStyle.present) {
      map['start_style'] = Variable<String>(startStyle.value);
    }
    if (startJs.present) {
      map['start_js'] = Variable<String>(startJs.value);
    }
    if (showWebLog.present) {
      map['show_web_log'] = Variable<int>(
        $RssSourcesTable.$convertershowWebLog.toSql(showWebLog.value),
      );
    }
    if (lastUpdateTime.present) {
      map['last_update_time'] = Variable<BigInt>(lastUpdateTime.value);
    }
    if (customOrder.present) {
      map['custom_order'] = Variable<int>(customOrder.value);
    }
    if (type.present) {
      map['type'] = Variable<int>(type.value);
    }
    if (preload.present) {
      map['preload'] = Variable<int>(
        $RssSourcesTable.$converterpreload.toSql(preload.value),
      );
    }
    if (cacheFirst.present) {
      map['cache_first'] = Variable<int>(
        $RssSourcesTable.$convertercacheFirst.toSql(cacheFirst.value),
      );
    }
    if (searchUrl.present) {
      map['search_url'] = Variable<String>(searchUrl.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RssSourcesCompanion(')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('sourceName: $sourceName, ')
          ..write('sourceIcon: $sourceIcon, ')
          ..write('sourceGroup: $sourceGroup, ')
          ..write('sourceComment: $sourceComment, ')
          ..write('enabled: $enabled, ')
          ..write('variableComment: $variableComment, ')
          ..write('jsLib: $jsLib, ')
          ..write('enabledCookieJar: $enabledCookieJar, ')
          ..write('concurrentRate: $concurrentRate, ')
          ..write('header: $header, ')
          ..write('loginUrl: $loginUrl, ')
          ..write('loginUi: $loginUi, ')
          ..write('loginCheckJs: $loginCheckJs, ')
          ..write('coverDecodeJs: $coverDecodeJs, ')
          ..write('sortUrl: $sortUrl, ')
          ..write('singleUrl: $singleUrl, ')
          ..write('articleStyle: $articleStyle, ')
          ..write('ruleArticles: $ruleArticles, ')
          ..write('ruleNextPage: $ruleNextPage, ')
          ..write('ruleTitle: $ruleTitle, ')
          ..write('rulePubDate: $rulePubDate, ')
          ..write('ruleDescription: $ruleDescription, ')
          ..write('ruleImage: $ruleImage, ')
          ..write('ruleLink: $ruleLink, ')
          ..write('ruleContent: $ruleContent, ')
          ..write('contentWhitelist: $contentWhitelist, ')
          ..write('contentBlacklist: $contentBlacklist, ')
          ..write('shouldOverrideUrlLoading: $shouldOverrideUrlLoading, ')
          ..write('style: $style, ')
          ..write('enableJs: $enableJs, ')
          ..write('loadWithBaseUrl: $loadWithBaseUrl, ')
          ..write('injectJs: $injectJs, ')
          ..write('preloadJs: $preloadJs, ')
          ..write('startHtml: $startHtml, ')
          ..write('startStyle: $startStyle, ')
          ..write('startJs: $startJs, ')
          ..write('showWebLog: $showWebLog, ')
          ..write('lastUpdateTime: $lastUpdateTime, ')
          ..write('customOrder: $customOrder, ')
          ..write('type: $type, ')
          ..write('preload: $preload, ')
          ..write('cacheFirst: $cacheFirst, ')
          ..write('searchUrl: $searchUrl, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RssStarsTable extends RssStars with TableInfo<$RssStarsTable, RssStar> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RssStarsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _linkMeta = const VerificationMeta('link');
  @override
  late final GeneratedColumn<String> link = GeneratedColumn<String>(
    'link',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<String> sort = GeneratedColumn<String>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
  );
  static const VerificationMeta _starTimeMeta = const VerificationMeta(
    'starTime',
  );
  @override
  late final GeneratedColumn<BigInt> starTime = GeneratedColumn<BigInt>(
    'star_time',
    aliasedName,
    false,
    type: DriftSqlType.bigInt,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pubDateMeta = const VerificationMeta(
    'pubDate',
  );
  @override
  late final GeneratedColumn<String> pubDate = GeneratedColumn<String>(
    'pub_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageMeta = const VerificationMeta('image');
  @override
  late final GeneratedColumn<String> image = GeneratedColumn<String>(
    'image',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _groupMeta = const VerificationMeta('group');
  @override
  late final GeneratedColumn<String> group = GeneratedColumn<String>(
    'group',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('默认分组'),
  );
  static const VerificationMeta _variableMeta = const VerificationMeta(
    'variable',
  );
  @override
  late final GeneratedColumn<String> variable = GeneratedColumn<String>(
    'variable',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _durPosMeta = const VerificationMeta('durPos');
  @override
  late final GeneratedColumn<int> durPos = GeneratedColumn<int>(
    'dur_pos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    origin,
    link,
    sort,
    title,
    starTime,
    pubDate,
    description,
    content,
    image,
    group,
    variable,
    type,
    durPos,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rssStars';
  @override
  VerificationContext validateIntegrity(
    Insertable<RssStar> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    } else if (isInserting) {
      context.missing(_originMeta);
    }
    if (data.containsKey('link')) {
      context.handle(
        _linkMeta,
        link.isAcceptableOrUnknown(data['link']!, _linkMeta),
      );
    } else if (isInserting) {
      context.missing(_linkMeta);
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('star_time')) {
      context.handle(
        _starTimeMeta,
        starTime.isAcceptableOrUnknown(data['star_time']!, _starTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_starTimeMeta);
    }
    if (data.containsKey('pub_date')) {
      context.handle(
        _pubDateMeta,
        pubDate.isAcceptableOrUnknown(data['pub_date']!, _pubDateMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    }
    if (data.containsKey('image')) {
      context.handle(
        _imageMeta,
        image.isAcceptableOrUnknown(data['image']!, _imageMeta),
      );
    }
    if (data.containsKey('group')) {
      context.handle(
        _groupMeta,
        group.isAcceptableOrUnknown(data['group']!, _groupMeta),
      );
    }
    if (data.containsKey('variable')) {
      context.handle(
        _variableMeta,
        variable.isAcceptableOrUnknown(data['variable']!, _variableMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('dur_pos')) {
      context.handle(
        _durPosMeta,
        durPos.isAcceptableOrUnknown(data['dur_pos']!, _durPosMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {origin, link};
  @override
  RssStar map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RssStar(
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      )!,
      link: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}link'],
      )!,
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sort'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      starTime: attachedDatabase.typeMapping.read(
        DriftSqlType.bigInt,
        data['${effectivePrefix}star_time'],
      )!,
      pubDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pub_date'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      ),
      image: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image'],
      ),
      group: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group'],
      )!,
      variable: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variable'],
      ),
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}type'],
      )!,
      durPos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dur_pos'],
      )!,
    );
  }

  @override
  $RssStarsTable createAlias(String alias) {
    return $RssStarsTable(attachedDatabase, alias);
  }
}

class RssStar extends DataClass implements Insertable<RssStar> {
  final String origin;
  final String link;
  final String sort;
  final String title;
  final BigInt starTime;
  final String? pubDate;
  final String? description;
  final String? content;
  final String? image;
  final String group;
  final String? variable;
  final int type;
  final int durPos;
  const RssStar({
    required this.origin,
    required this.link,
    required this.sort,
    required this.title,
    required this.starTime,
    this.pubDate,
    this.description,
    this.content,
    this.image,
    required this.group,
    this.variable,
    required this.type,
    required this.durPos,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['origin'] = Variable<String>(origin);
    map['link'] = Variable<String>(link);
    map['sort'] = Variable<String>(sort);
    map['title'] = Variable<String>(title);
    map['star_time'] = Variable<BigInt>(starTime);
    if (!nullToAbsent || pubDate != null) {
      map['pub_date'] = Variable<String>(pubDate);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || content != null) {
      map['content'] = Variable<String>(content);
    }
    if (!nullToAbsent || image != null) {
      map['image'] = Variable<String>(image);
    }
    map['group'] = Variable<String>(group);
    if (!nullToAbsent || variable != null) {
      map['variable'] = Variable<String>(variable);
    }
    map['type'] = Variable<int>(type);
    map['dur_pos'] = Variable<int>(durPos);
    return map;
  }

  RssStarsCompanion toCompanion(bool nullToAbsent) {
    return RssStarsCompanion(
      origin: Value(origin),
      link: Value(link),
      sort: Value(sort),
      title: Value(title),
      starTime: Value(starTime),
      pubDate: pubDate == null && nullToAbsent
          ? const Value.absent()
          : Value(pubDate),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      content: content == null && nullToAbsent
          ? const Value.absent()
          : Value(content),
      image: image == null && nullToAbsent
          ? const Value.absent()
          : Value(image),
      group: Value(group),
      variable: variable == null && nullToAbsent
          ? const Value.absent()
          : Value(variable),
      type: Value(type),
      durPos: Value(durPos),
    );
  }

  factory RssStar.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RssStar(
      origin: serializer.fromJson<String>(json['origin']),
      link: serializer.fromJson<String>(json['link']),
      sort: serializer.fromJson<String>(json['sort']),
      title: serializer.fromJson<String>(json['title']),
      starTime: serializer.fromJson<BigInt>(json['starTime']),
      pubDate: serializer.fromJson<String?>(json['pubDate']),
      description: serializer.fromJson<String?>(json['description']),
      content: serializer.fromJson<String?>(json['content']),
      image: serializer.fromJson<String?>(json['image']),
      group: serializer.fromJson<String>(json['group']),
      variable: serializer.fromJson<String?>(json['variable']),
      type: serializer.fromJson<int>(json['type']),
      durPos: serializer.fromJson<int>(json['durPos']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'origin': serializer.toJson<String>(origin),
      'link': serializer.toJson<String>(link),
      'sort': serializer.toJson<String>(sort),
      'title': serializer.toJson<String>(title),
      'starTime': serializer.toJson<BigInt>(starTime),
      'pubDate': serializer.toJson<String?>(pubDate),
      'description': serializer.toJson<String?>(description),
      'content': serializer.toJson<String?>(content),
      'image': serializer.toJson<String?>(image),
      'group': serializer.toJson<String>(group),
      'variable': serializer.toJson<String?>(variable),
      'type': serializer.toJson<int>(type),
      'durPos': serializer.toJson<int>(durPos),
    };
  }

  RssStar copyWith({
    String? origin,
    String? link,
    String? sort,
    String? title,
    BigInt? starTime,
    Value<String?> pubDate = const Value.absent(),
    Value<String?> description = const Value.absent(),
    Value<String?> content = const Value.absent(),
    Value<String?> image = const Value.absent(),
    String? group,
    Value<String?> variable = const Value.absent(),
    int? type,
    int? durPos,
  }) => RssStar(
    origin: origin ?? this.origin,
    link: link ?? this.link,
    sort: sort ?? this.sort,
    title: title ?? this.title,
    starTime: starTime ?? this.starTime,
    pubDate: pubDate.present ? pubDate.value : this.pubDate,
    description: description.present ? description.value : this.description,
    content: content.present ? content.value : this.content,
    image: image.present ? image.value : this.image,
    group: group ?? this.group,
    variable: variable.present ? variable.value : this.variable,
    type: type ?? this.type,
    durPos: durPos ?? this.durPos,
  );
  RssStar copyWithCompanion(RssStarsCompanion data) {
    return RssStar(
      origin: data.origin.present ? data.origin.value : this.origin,
      link: data.link.present ? data.link.value : this.link,
      sort: data.sort.present ? data.sort.value : this.sort,
      title: data.title.present ? data.title.value : this.title,
      starTime: data.starTime.present ? data.starTime.value : this.starTime,
      pubDate: data.pubDate.present ? data.pubDate.value : this.pubDate,
      description: data.description.present
          ? data.description.value
          : this.description,
      content: data.content.present ? data.content.value : this.content,
      image: data.image.present ? data.image.value : this.image,
      group: data.group.present ? data.group.value : this.group,
      variable: data.variable.present ? data.variable.value : this.variable,
      type: data.type.present ? data.type.value : this.type,
      durPos: data.durPos.present ? data.durPos.value : this.durPos,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RssStar(')
          ..write('origin: $origin, ')
          ..write('link: $link, ')
          ..write('sort: $sort, ')
          ..write('title: $title, ')
          ..write('starTime: $starTime, ')
          ..write('pubDate: $pubDate, ')
          ..write('description: $description, ')
          ..write('content: $content, ')
          ..write('image: $image, ')
          ..write('group: $group, ')
          ..write('variable: $variable, ')
          ..write('type: $type, ')
          ..write('durPos: $durPos')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    origin,
    link,
    sort,
    title,
    starTime,
    pubDate,
    description,
    content,
    image,
    group,
    variable,
    type,
    durPos,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RssStar &&
          other.origin == this.origin &&
          other.link == this.link &&
          other.sort == this.sort &&
          other.title == this.title &&
          other.starTime == this.starTime &&
          other.pubDate == this.pubDate &&
          other.description == this.description &&
          other.content == this.content &&
          other.image == this.image &&
          other.group == this.group &&
          other.variable == this.variable &&
          other.type == this.type &&
          other.durPos == this.durPos);
}

class RssStarsCompanion extends UpdateCompanion<RssStar> {
  final Value<String> origin;
  final Value<String> link;
  final Value<String> sort;
  final Value<String> title;
  final Value<BigInt> starTime;
  final Value<String?> pubDate;
  final Value<String?> description;
  final Value<String?> content;
  final Value<String?> image;
  final Value<String> group;
  final Value<String?> variable;
  final Value<int> type;
  final Value<int> durPos;
  final Value<int> rowid;
  const RssStarsCompanion({
    this.origin = const Value.absent(),
    this.link = const Value.absent(),
    this.sort = const Value.absent(),
    this.title = const Value.absent(),
    this.starTime = const Value.absent(),
    this.pubDate = const Value.absent(),
    this.description = const Value.absent(),
    this.content = const Value.absent(),
    this.image = const Value.absent(),
    this.group = const Value.absent(),
    this.variable = const Value.absent(),
    this.type = const Value.absent(),
    this.durPos = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RssStarsCompanion.insert({
    required String origin,
    required String link,
    this.sort = const Value.absent(),
    this.title = const Value.absent(),
    required BigInt starTime,
    this.pubDate = const Value.absent(),
    this.description = const Value.absent(),
    this.content = const Value.absent(),
    this.image = const Value.absent(),
    this.group = const Value.absent(),
    this.variable = const Value.absent(),
    this.type = const Value.absent(),
    this.durPos = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : origin = Value(origin),
       link = Value(link),
       starTime = Value(starTime);
  static Insertable<RssStar> custom({
    Expression<String>? origin,
    Expression<String>? link,
    Expression<String>? sort,
    Expression<String>? title,
    Expression<BigInt>? starTime,
    Expression<String>? pubDate,
    Expression<String>? description,
    Expression<String>? content,
    Expression<String>? image,
    Expression<String>? group,
    Expression<String>? variable,
    Expression<int>? type,
    Expression<int>? durPos,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (origin != null) 'origin': origin,
      if (link != null) 'link': link,
      if (sort != null) 'sort': sort,
      if (title != null) 'title': title,
      if (starTime != null) 'star_time': starTime,
      if (pubDate != null) 'pub_date': pubDate,
      if (description != null) 'description': description,
      if (content != null) 'content': content,
      if (image != null) 'image': image,
      if (group != null) 'group': group,
      if (variable != null) 'variable': variable,
      if (type != null) 'type': type,
      if (durPos != null) 'dur_pos': durPos,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RssStarsCompanion copyWith({
    Value<String>? origin,
    Value<String>? link,
    Value<String>? sort,
    Value<String>? title,
    Value<BigInt>? starTime,
    Value<String?>? pubDate,
    Value<String?>? description,
    Value<String?>? content,
    Value<String?>? image,
    Value<String>? group,
    Value<String?>? variable,
    Value<int>? type,
    Value<int>? durPos,
    Value<int>? rowid,
  }) {
    return RssStarsCompanion(
      origin: origin ?? this.origin,
      link: link ?? this.link,
      sort: sort ?? this.sort,
      title: title ?? this.title,
      starTime: starTime ?? this.starTime,
      pubDate: pubDate ?? this.pubDate,
      description: description ?? this.description,
      content: content ?? this.content,
      image: image ?? this.image,
      group: group ?? this.group,
      variable: variable ?? this.variable,
      type: type ?? this.type,
      durPos: durPos ?? this.durPos,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (link.present) {
      map['link'] = Variable<String>(link.value);
    }
    if (sort.present) {
      map['sort'] = Variable<String>(sort.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (starTime.present) {
      map['star_time'] = Variable<BigInt>(starTime.value);
    }
    if (pubDate.present) {
      map['pub_date'] = Variable<String>(pubDate.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (image.present) {
      map['image'] = Variable<String>(image.value);
    }
    if (group.present) {
      map['group'] = Variable<String>(group.value);
    }
    if (variable.present) {
      map['variable'] = Variable<String>(variable.value);
    }
    if (type.present) {
      map['type'] = Variable<int>(type.value);
    }
    if (durPos.present) {
      map['dur_pos'] = Variable<int>(durPos.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RssStarsCompanion(')
          ..write('origin: $origin, ')
          ..write('link: $link, ')
          ..write('sort: $sort, ')
          ..write('title: $title, ')
          ..write('starTime: $starTime, ')
          ..write('pubDate: $pubDate, ')
          ..write('description: $description, ')
          ..write('content: $content, ')
          ..write('image: $image, ')
          ..write('group: $group, ')
          ..write('variable: $variable, ')
          ..write('type: $type, ')
          ..write('durPos: $durPos, ')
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
  late final $ReplaceRulesTable replaceRules = $ReplaceRulesTable(this);
  late final $CookiesTable cookies = $CookiesTable(this);
  late final $CacheEntriesTable cacheEntries = $CacheEntriesTable(this);
  late final $TxtTocRulesTable txtTocRules = $TxtTocRulesTable(this);
  late final $SearchBooksTable searchBooks = $SearchBooksTable(this);
  late final $ReadRecordsTable readRecords = $ReadRecordsTable(this);
  late final $HttpTTSTable httpTTS = $HttpTTSTable(this);
  late final $ServersTable servers = $ServersTable(this);
  late final $DictRulesTable dictRules = $DictRulesTable(this);
  late final $KeyboardAssistsTable keyboardAssists = $KeyboardAssistsTable(
    this,
  );
  late final $RuleSubsTable ruleSubs = $RuleSubsTable(this);
  late final $RssArticlesTable rssArticles = $RssArticlesTable(this);
  late final $RssReadRecordsTable rssReadRecords = $RssReadRecordsTable(this);
  late final $RssSourcesTable rssSources = $RssSourcesTable(this);
  late final $RssStarsTable rssStars = $RssStarsTable(this);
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
  late final Index idxReplaceRulesEnabled = Index(
    'idx_replace_rules_enabled',
    'CREATE INDEX idx_replace_rules_enabled ON replace_rules (enabled)',
  );
  late final Index idxReplaceRulesGroup = Index(
    'idx_replace_rules_group',
    'CREATE INDEX idx_replace_rules_group ON replace_rules ("group")',
  );
  late final Index idxReplaceRulesOrder = Index(
    'idx_replace_rules_order',
    'CREATE INDEX idx_replace_rules_order ON replace_rules (sort_order)',
  );
  late final Index idxTxtTocRulesEnable = Index(
    'idx_txt_toc_rules_enable',
    'CREATE INDEX idx_txt_toc_rules_enable ON txtTocRules (enable)',
  );
  late final Index idxTxtTocRulesSerial = Index(
    'idx_txt_toc_rules_serial',
    'CREATE INDEX idx_txt_toc_rules_serial ON txtTocRules (serial_number)',
  );
  late final Index idxSearchBooksBookUrl = Index(
    'idx_search_books_book_url',
    'CREATE UNIQUE INDEX idx_search_books_book_url ON searchBooks (book_url)',
  );
  late final Index idxSearchBooksOrigin = Index(
    'idx_search_books_origin',
    'CREATE INDEX idx_search_books_origin ON searchBooks (origin)',
  );
  late final Index idxSearchBooksTime = Index(
    'idx_search_books_time',
    'CREATE INDEX idx_search_books_time ON searchBooks (time)',
  );
  late final Index idxReadRecordsBookName = Index(
    'idx_read_records_book_name',
    'CREATE INDEX idx_read_records_book_name ON readRecord (book_name)',
  );
  late final Index idxRuleSubsType = Index(
    'idx_rule_subs_type',
    'CREATE INDEX idx_rule_subs_type ON ruleSubs (type)',
  );
  late final Index idxRuleSubsAutoUpdate = Index(
    'idx_rule_subs_auto_update',
    'CREATE INDEX idx_rule_subs_auto_update ON ruleSubs (auto_update)',
  );
  late final Index idxRssArticlesOrigin = Index(
    'idx_rss_articles_origin',
    'CREATE INDEX idx_rss_articles_origin ON rssArticles (origin)',
  );
  late final Index idxRssReadRecordsOrigin = Index(
    'idx_rss_read_records_origin',
    'CREATE INDEX idx_rss_read_records_origin ON rssReadRecords (origin)',
  );
  late final Index idxRssSourcesSourceUrl = Index(
    'idx_rss_sources_source_url',
    'CREATE INDEX idx_rss_sources_source_url ON rssSources (source_url)',
  );
  late final Index idxRssSourcesEnabled = Index(
    'idx_rss_sources_enabled',
    'CREATE INDEX idx_rss_sources_enabled ON rssSources (enabled)',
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
    replaceRules,
    cookies,
    cacheEntries,
    txtTocRules,
    searchBooks,
    readRecords,
    httpTTS,
    servers,
    dictRules,
    keyboardAssists,
    ruleSubs,
    rssArticles,
    rssReadRecords,
    rssSources,
    rssStars,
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
    idxReplaceRulesEnabled,
    idxReplaceRulesGroup,
    idxReplaceRulesOrder,
    idxTxtTocRulesEnable,
    idxTxtTocRulesSerial,
    idxSearchBooksBookUrl,
    idxSearchBooksOrigin,
    idxSearchBooksTime,
    idxReadRecordsBookName,
    idxRuleSubsType,
    idxRuleSubsAutoUpdate,
    idxRssArticlesOrigin,
    idxRssReadRecordsOrigin,
    idxRssSourcesSourceUrl,
    idxRssSourcesEnabled,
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
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'book_sources',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('searchBooks', kind: UpdateKind.delete)],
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

final class $$BookSourcesTableReferences
    extends BaseReferences<_$AppDatabase, $BookSourcesTable, BookSource> {
  $$BookSourcesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SearchBooksTable, List<SearchBook>>
  _searchBooksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.searchBooks,
    aliasName: 'book_sources__source_url__searchBooks__origin',
  );

  $$SearchBooksTableProcessedTableManager get searchBooksRefs {
    final manager = $$SearchBooksTableTableManager($_db, $_db.searchBooks)
        .filter(
          (f) =>
              f.origin.sourceUrl.sqlEquals($_itemColumn<String>('source_url')!),
        );

    final cache = $_typedResult.readTableOrNull(_searchBooksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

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

  Expression<bool> searchBooksRefs(
    Expression<bool> Function($$SearchBooksTableFilterComposer f) f,
  ) {
    final $$SearchBooksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceUrl,
      referencedTable: $db.searchBooks,
      getReferencedColumn: (t) => t.origin,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SearchBooksTableFilterComposer(
            $db: $db,
            $table: $db.searchBooks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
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

  Expression<T> searchBooksRefs<T extends Object>(
    Expression<T> Function($$SearchBooksTableAnnotationComposer a) f,
  ) {
    final $$SearchBooksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceUrl,
      referencedTable: $db.searchBooks,
      getReferencedColumn: (t) => t.origin,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SearchBooksTableAnnotationComposer(
            $db: $db,
            $table: $db.searchBooks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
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
          (BookSource, $$BookSourcesTableReferences),
          BookSource,
          PrefetchHooks Function({bool searchBooksRefs})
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
              .map(
                (e) => (
                  e.readTable(table),
                  $$BookSourcesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({searchBooksRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (searchBooksRefs) db.searchBooks],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (searchBooksRefs)
                    await $_getPrefetchedData<
                      BookSource,
                      $BookSourcesTable,
                      SearchBook
                    >(
                      currentTable: table,
                      referencedTable: $$BookSourcesTableReferences
                          ._searchBooksRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$BookSourcesTableReferences(
                            db,
                            table,
                            p0,
                          ).searchBooksRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where(
                            (e) => e.origin == item.sourceUrl,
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
      (BookSource, $$BookSourcesTableReferences),
      BookSource,
      PrefetchHooks Function({bool searchBooksRefs})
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
typedef $$ReplaceRulesTableCreateCompanionBuilder =
    ReplaceRulesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String?> group,
      Value<String> pattern,
      Value<String> replacement,
      Value<String?> scope,
      Value<bool> scopeTitle,
      Value<bool> scopeContent,
      Value<String?> excludeScope,
      Value<bool> enabled,
      Value<bool> isRegex,
      Value<int> timeoutMillisecond,
      Value<int> sortOrder,
    });
typedef $$ReplaceRulesTableUpdateCompanionBuilder =
    ReplaceRulesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String?> group,
      Value<String> pattern,
      Value<String> replacement,
      Value<String?> scope,
      Value<bool> scopeTitle,
      Value<bool> scopeContent,
      Value<String?> excludeScope,
      Value<bool> enabled,
      Value<bool> isRegex,
      Value<int> timeoutMillisecond,
      Value<int> sortOrder,
    });

class $$ReplaceRulesTableFilterComposer
    extends Composer<_$AppDatabase, $ReplaceRulesTable> {
  $$ReplaceRulesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get group => $composableBuilder(
    column: $table.group,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pattern => $composableBuilder(
    column: $table.pattern,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get replacement => $composableBuilder(
    column: $table.replacement,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scope => $composableBuilder(
    column: $table.scope,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<bool, bool, int> get scopeTitle =>
      $composableBuilder(
        column: $table.scopeTitle,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<bool, bool, int> get scopeContent =>
      $composableBuilder(
        column: $table.scopeContent,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get excludeScope => $composableBuilder(
    column: $table.excludeScope,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<bool, bool, int> get enabled =>
      $composableBuilder(
        column: $table.enabled,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<bool, bool, int> get isRegex =>
      $composableBuilder(
        column: $table.isRegex,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get timeoutMillisecond => $composableBuilder(
    column: $table.timeoutMillisecond,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReplaceRulesTableOrderingComposer
    extends Composer<_$AppDatabase, $ReplaceRulesTable> {
  $$ReplaceRulesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get group => $composableBuilder(
    column: $table.group,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pattern => $composableBuilder(
    column: $table.pattern,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get replacement => $composableBuilder(
    column: $table.replacement,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scope => $composableBuilder(
    column: $table.scope,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scopeTitle => $composableBuilder(
    column: $table.scopeTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scopeContent => $composableBuilder(
    column: $table.scopeContent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get excludeScope => $composableBuilder(
    column: $table.excludeScope,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isRegex => $composableBuilder(
    column: $table.isRegex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timeoutMillisecond => $composableBuilder(
    column: $table.timeoutMillisecond,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReplaceRulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReplaceRulesTable> {
  $$ReplaceRulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get group =>
      $composableBuilder(column: $table.group, builder: (column) => column);

  GeneratedColumn<String> get pattern =>
      $composableBuilder(column: $table.pattern, builder: (column) => column);

  GeneratedColumn<String> get replacement => $composableBuilder(
    column: $table.replacement,
    builder: (column) => column,
  );

  GeneratedColumn<String> get scope =>
      $composableBuilder(column: $table.scope, builder: (column) => column);

  GeneratedColumnWithTypeConverter<bool, int> get scopeTitle =>
      $composableBuilder(
        column: $table.scopeTitle,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<bool, int> get scopeContent =>
      $composableBuilder(
        column: $table.scopeContent,
        builder: (column) => column,
      );

  GeneratedColumn<String> get excludeScope => $composableBuilder(
    column: $table.excludeScope,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<bool, int> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumnWithTypeConverter<bool, int> get isRegex =>
      $composableBuilder(column: $table.isRegex, builder: (column) => column);

  GeneratedColumn<int> get timeoutMillisecond => $composableBuilder(
    column: $table.timeoutMillisecond,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$ReplaceRulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReplaceRulesTable,
          ReplaceRule,
          $$ReplaceRulesTableFilterComposer,
          $$ReplaceRulesTableOrderingComposer,
          $$ReplaceRulesTableAnnotationComposer,
          $$ReplaceRulesTableCreateCompanionBuilder,
          $$ReplaceRulesTableUpdateCompanionBuilder,
          (
            ReplaceRule,
            BaseReferences<_$AppDatabase, $ReplaceRulesTable, ReplaceRule>,
          ),
          ReplaceRule,
          PrefetchHooks Function()
        > {
  $$ReplaceRulesTableTableManager(_$AppDatabase db, $ReplaceRulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReplaceRulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReplaceRulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReplaceRulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> group = const Value.absent(),
                Value<String> pattern = const Value.absent(),
                Value<String> replacement = const Value.absent(),
                Value<String?> scope = const Value.absent(),
                Value<bool> scopeTitle = const Value.absent(),
                Value<bool> scopeContent = const Value.absent(),
                Value<String?> excludeScope = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<bool> isRegex = const Value.absent(),
                Value<int> timeoutMillisecond = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => ReplaceRulesCompanion(
                id: id,
                name: name,
                group: group,
                pattern: pattern,
                replacement: replacement,
                scope: scope,
                scopeTitle: scopeTitle,
                scopeContent: scopeContent,
                excludeScope: excludeScope,
                enabled: enabled,
                isRegex: isRegex,
                timeoutMillisecond: timeoutMillisecond,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> group = const Value.absent(),
                Value<String> pattern = const Value.absent(),
                Value<String> replacement = const Value.absent(),
                Value<String?> scope = const Value.absent(),
                Value<bool> scopeTitle = const Value.absent(),
                Value<bool> scopeContent = const Value.absent(),
                Value<String?> excludeScope = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<bool> isRegex = const Value.absent(),
                Value<int> timeoutMillisecond = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => ReplaceRulesCompanion.insert(
                id: id,
                name: name,
                group: group,
                pattern: pattern,
                replacement: replacement,
                scope: scope,
                scopeTitle: scopeTitle,
                scopeContent: scopeContent,
                excludeScope: excludeScope,
                enabled: enabled,
                isRegex: isRegex,
                timeoutMillisecond: timeoutMillisecond,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReplaceRulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReplaceRulesTable,
      ReplaceRule,
      $$ReplaceRulesTableFilterComposer,
      $$ReplaceRulesTableOrderingComposer,
      $$ReplaceRulesTableAnnotationComposer,
      $$ReplaceRulesTableCreateCompanionBuilder,
      $$ReplaceRulesTableUpdateCompanionBuilder,
      (
        ReplaceRule,
        BaseReferences<_$AppDatabase, $ReplaceRulesTable, ReplaceRule>,
      ),
      ReplaceRule,
      PrefetchHooks Function()
    >;
typedef $$CookiesTableCreateCompanionBuilder =
    CookiesCompanion Function({
      required String url,
      Value<String> cookie,
      Value<int> rowid,
    });
typedef $$CookiesTableUpdateCompanionBuilder =
    CookiesCompanion Function({
      Value<String> url,
      Value<String> cookie,
      Value<int> rowid,
    });

class $$CookiesTableFilterComposer
    extends Composer<_$AppDatabase, $CookiesTable> {
  $$CookiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cookie => $composableBuilder(
    column: $table.cookie,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CookiesTableOrderingComposer
    extends Composer<_$AppDatabase, $CookiesTable> {
  $$CookiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cookie => $composableBuilder(
    column: $table.cookie,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CookiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CookiesTable> {
  $$CookiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get cookie =>
      $composableBuilder(column: $table.cookie, builder: (column) => column);
}

class $$CookiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CookiesTable,
          Cooky,
          $$CookiesTableFilterComposer,
          $$CookiesTableOrderingComposer,
          $$CookiesTableAnnotationComposer,
          $$CookiesTableCreateCompanionBuilder,
          $$CookiesTableUpdateCompanionBuilder,
          (Cooky, BaseReferences<_$AppDatabase, $CookiesTable, Cooky>),
          Cooky,
          PrefetchHooks Function()
        > {
  $$CookiesTableTableManager(_$AppDatabase db, $CookiesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CookiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CookiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CookiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> url = const Value.absent(),
                Value<String> cookie = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CookiesCompanion(url: url, cookie: cookie, rowid: rowid),
          createCompanionCallback:
              ({
                required String url,
                Value<String> cookie = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CookiesCompanion.insert(
                url: url,
                cookie: cookie,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CookiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CookiesTable,
      Cooky,
      $$CookiesTableFilterComposer,
      $$CookiesTableOrderingComposer,
      $$CookiesTableAnnotationComposer,
      $$CookiesTableCreateCompanionBuilder,
      $$CookiesTableUpdateCompanionBuilder,
      (Cooky, BaseReferences<_$AppDatabase, $CookiesTable, Cooky>),
      Cooky,
      PrefetchHooks Function()
    >;
typedef $$CacheEntriesTableCreateCompanionBuilder =
    CacheEntriesCompanion Function({
      required String key,
      Value<String?> value,
      Value<int> deadline,
      Value<int> rowid,
    });
typedef $$CacheEntriesTableUpdateCompanionBuilder =
    CacheEntriesCompanion Function({
      Value<String> key,
      Value<String?> value,
      Value<int> deadline,
      Value<int> rowid,
    });

class $$CacheEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $CacheEntriesTable> {
  $$CacheEntriesTableFilterComposer({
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

  ColumnFilters<int> get deadline => $composableBuilder(
    column: $table.deadline,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CacheEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CacheEntriesTable> {
  $$CacheEntriesTableOrderingComposer({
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

  ColumnOrderings<int> get deadline => $composableBuilder(
    column: $table.deadline,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CacheEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CacheEntriesTable> {
  $$CacheEntriesTableAnnotationComposer({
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

  GeneratedColumn<int> get deadline =>
      $composableBuilder(column: $table.deadline, builder: (column) => column);
}

class $$CacheEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CacheEntriesTable,
          CacheEntry,
          $$CacheEntriesTableFilterComposer,
          $$CacheEntriesTableOrderingComposer,
          $$CacheEntriesTableAnnotationComposer,
          $$CacheEntriesTableCreateCompanionBuilder,
          $$CacheEntriesTableUpdateCompanionBuilder,
          (
            CacheEntry,
            BaseReferences<_$AppDatabase, $CacheEntriesTable, CacheEntry>,
          ),
          CacheEntry,
          PrefetchHooks Function()
        > {
  $$CacheEntriesTableTableManager(_$AppDatabase db, $CacheEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CacheEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CacheEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CacheEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String?> value = const Value.absent(),
                Value<int> deadline = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CacheEntriesCompanion(
                key: key,
                value: value,
                deadline: deadline,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                Value<String?> value = const Value.absent(),
                Value<int> deadline = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CacheEntriesCompanion.insert(
                key: key,
                value: value,
                deadline: deadline,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CacheEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CacheEntriesTable,
      CacheEntry,
      $$CacheEntriesTableFilterComposer,
      $$CacheEntriesTableOrderingComposer,
      $$CacheEntriesTableAnnotationComposer,
      $$CacheEntriesTableCreateCompanionBuilder,
      $$CacheEntriesTableUpdateCompanionBuilder,
      (
        CacheEntry,
        BaseReferences<_$AppDatabase, $CacheEntriesTable, CacheEntry>,
      ),
      CacheEntry,
      PrefetchHooks Function()
    >;
typedef $$TxtTocRulesTableCreateCompanionBuilder =
    TxtTocRulesCompanion Function({
      Value<BigInt> id,
      Value<String> name,
      Value<String> rule,
      Value<String> replacement,
      Value<String?> example,
      Value<int> serialNumber,
      Value<bool> enable,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$TxtTocRulesTableUpdateCompanionBuilder =
    TxtTocRulesCompanion Function({
      Value<BigInt> id,
      Value<String> name,
      Value<String> rule,
      Value<String> replacement,
      Value<String?> example,
      Value<int> serialNumber,
      Value<bool> enable,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$TxtTocRulesTableFilterComposer
    extends Composer<_$AppDatabase, $TxtTocRulesTable> {
  $$TxtTocRulesTableFilterComposer({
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

  ColumnFilters<String> get rule => $composableBuilder(
    column: $table.rule,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get replacement => $composableBuilder(
    column: $table.replacement,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get example => $composableBuilder(
    column: $table.example,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serialNumber => $composableBuilder(
    column: $table.serialNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<bool, bool, int> get enable =>
      $composableBuilder(
        column: $table.enable,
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

class $$TxtTocRulesTableOrderingComposer
    extends Composer<_$AppDatabase, $TxtTocRulesTable> {
  $$TxtTocRulesTableOrderingComposer({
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

  ColumnOrderings<String> get rule => $composableBuilder(
    column: $table.rule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get replacement => $composableBuilder(
    column: $table.replacement,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get example => $composableBuilder(
    column: $table.example,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serialNumber => $composableBuilder(
    column: $table.serialNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get enable => $composableBuilder(
    column: $table.enable,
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

class $$TxtTocRulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TxtTocRulesTable> {
  $$TxtTocRulesTableAnnotationComposer({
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

  GeneratedColumn<String> get rule =>
      $composableBuilder(column: $table.rule, builder: (column) => column);

  GeneratedColumn<String> get replacement => $composableBuilder(
    column: $table.replacement,
    builder: (column) => column,
  );

  GeneratedColumn<String> get example =>
      $composableBuilder(column: $table.example, builder: (column) => column);

  GeneratedColumn<int> get serialNumber => $composableBuilder(
    column: $table.serialNumber,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<bool, int> get enable =>
      $composableBuilder(column: $table.enable, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$TxtTocRulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TxtTocRulesTable,
          TxtTocRule,
          $$TxtTocRulesTableFilterComposer,
          $$TxtTocRulesTableOrderingComposer,
          $$TxtTocRulesTableAnnotationComposer,
          $$TxtTocRulesTableCreateCompanionBuilder,
          $$TxtTocRulesTableUpdateCompanionBuilder,
          (
            TxtTocRule,
            BaseReferences<_$AppDatabase, $TxtTocRulesTable, TxtTocRule>,
          ),
          TxtTocRule,
          PrefetchHooks Function()
        > {
  $$TxtTocRulesTableTableManager(_$AppDatabase db, $TxtTocRulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TxtTocRulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TxtTocRulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TxtTocRulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<BigInt> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> rule = const Value.absent(),
                Value<String> replacement = const Value.absent(),
                Value<String?> example = const Value.absent(),
                Value<int> serialNumber = const Value.absent(),
                Value<bool> enable = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => TxtTocRulesCompanion(
                id: id,
                name: name,
                rule: rule,
                replacement: replacement,
                example: example,
                serialNumber: serialNumber,
                enable: enable,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<BigInt> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> rule = const Value.absent(),
                Value<String> replacement = const Value.absent(),
                Value<String?> example = const Value.absent(),
                Value<int> serialNumber = const Value.absent(),
                Value<bool> enable = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => TxtTocRulesCompanion.insert(
                id: id,
                name: name,
                rule: rule,
                replacement: replacement,
                example: example,
                serialNumber: serialNumber,
                enable: enable,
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

typedef $$TxtTocRulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TxtTocRulesTable,
      TxtTocRule,
      $$TxtTocRulesTableFilterComposer,
      $$TxtTocRulesTableOrderingComposer,
      $$TxtTocRulesTableAnnotationComposer,
      $$TxtTocRulesTableCreateCompanionBuilder,
      $$TxtTocRulesTableUpdateCompanionBuilder,
      (
        TxtTocRule,
        BaseReferences<_$AppDatabase, $TxtTocRulesTable, TxtTocRule>,
      ),
      TxtTocRule,
      PrefetchHooks Function()
    >;
typedef $$SearchBooksTableCreateCompanionBuilder =
    SearchBooksCompanion Function({
      required String bookUrl,
      required String origin,
      Value<String> originName,
      Value<int> type,
      Value<String> name,
      Value<String> author,
      Value<String?> kind,
      Value<String?> coverUrl,
      Value<String?> intro,
      Value<String?> wordCount,
      Value<String?> latestChapterTitle,
      Value<String> tocUrl,
      required DateTime time,
      Value<String?> variable,
      Value<int> originOrder,
      Value<String?> chapterWordCountText,
      Value<int> chapterWordCount,
      Value<int> respondTime,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$SearchBooksTableUpdateCompanionBuilder =
    SearchBooksCompanion Function({
      Value<String> bookUrl,
      Value<String> origin,
      Value<String> originName,
      Value<int> type,
      Value<String> name,
      Value<String> author,
      Value<String?> kind,
      Value<String?> coverUrl,
      Value<String?> intro,
      Value<String?> wordCount,
      Value<String?> latestChapterTitle,
      Value<String> tocUrl,
      Value<DateTime> time,
      Value<String?> variable,
      Value<int> originOrder,
      Value<String?> chapterWordCountText,
      Value<int> chapterWordCount,
      Value<int> respondTime,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$SearchBooksTableReferences
    extends BaseReferences<_$AppDatabase, $SearchBooksTable, SearchBook> {
  $$SearchBooksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BookSourcesTable _originTable(_$AppDatabase db) => db.bookSources
      .createAlias('searchBooks__origin__book_sources__source_url');

  $$BookSourcesTableProcessedTableManager get origin {
    final $_column = $_itemColumn<String>('origin')!;

    final manager = $$BookSourcesTableTableManager(
      $_db,
      $_db.bookSources,
    ).filter((f) => f.sourceUrl.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_originTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SearchBooksTableFilterComposer
    extends Composer<_$AppDatabase, $SearchBooksTable> {
  $$SearchBooksTableFilterComposer({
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

  ColumnFilters<String> get originName => $composableBuilder(
    column: $table.originName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get type => $composableBuilder(
    column: $table.type,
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

  ColumnFilters<String> get wordCount => $composableBuilder(
    column: $table.wordCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get latestChapterTitle => $composableBuilder(
    column: $table.latestChapterTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tocUrl => $composableBuilder(
    column: $table.tocUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get time =>
      $composableBuilder(
        column: $table.time,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get variable => $composableBuilder(
    column: $table.variable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get originOrder => $composableBuilder(
    column: $table.originOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapterWordCountText => $composableBuilder(
    column: $table.chapterWordCountText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapterWordCount => $composableBuilder(
    column: $table.chapterWordCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get respondTime => $composableBuilder(
    column: $table.respondTime,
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

  $$BookSourcesTableFilterComposer get origin {
    final $$BookSourcesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.origin,
      referencedTable: $db.bookSources,
      getReferencedColumn: (t) => t.sourceUrl,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookSourcesTableFilterComposer(
            $db: $db,
            $table: $db.bookSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SearchBooksTableOrderingComposer
    extends Composer<_$AppDatabase, $SearchBooksTable> {
  $$SearchBooksTableOrderingComposer({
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

  ColumnOrderings<String> get originName => $composableBuilder(
    column: $table.originName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get type => $composableBuilder(
    column: $table.type,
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

  ColumnOrderings<String> get wordCount => $composableBuilder(
    column: $table.wordCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get latestChapterTitle => $composableBuilder(
    column: $table.latestChapterTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tocUrl => $composableBuilder(
    column: $table.tocUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get time => $composableBuilder(
    column: $table.time,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variable => $composableBuilder(
    column: $table.variable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get originOrder => $composableBuilder(
    column: $table.originOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapterWordCountText => $composableBuilder(
    column: $table.chapterWordCountText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapterWordCount => $composableBuilder(
    column: $table.chapterWordCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get respondTime => $composableBuilder(
    column: $table.respondTime,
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

  $$BookSourcesTableOrderingComposer get origin {
    final $$BookSourcesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.origin,
      referencedTable: $db.bookSources,
      getReferencedColumn: (t) => t.sourceUrl,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookSourcesTableOrderingComposer(
            $db: $db,
            $table: $db.bookSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SearchBooksTableAnnotationComposer
    extends Composer<_$AppDatabase, $SearchBooksTable> {
  $$SearchBooksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookUrl =>
      $composableBuilder(column: $table.bookUrl, builder: (column) => column);

  GeneratedColumn<String> get originName => $composableBuilder(
    column: $table.originName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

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

  GeneratedColumn<String> get wordCount =>
      $composableBuilder(column: $table.wordCount, builder: (column) => column);

  GeneratedColumn<String> get latestChapterTitle => $composableBuilder(
    column: $table.latestChapterTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tocUrl =>
      $composableBuilder(column: $table.tocUrl, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get time =>
      $composableBuilder(column: $table.time, builder: (column) => column);

  GeneratedColumn<String> get variable =>
      $composableBuilder(column: $table.variable, builder: (column) => column);

  GeneratedColumn<int> get originOrder => $composableBuilder(
    column: $table.originOrder,
    builder: (column) => column,
  );

  GeneratedColumn<String> get chapterWordCountText => $composableBuilder(
    column: $table.chapterWordCountText,
    builder: (column) => column,
  );

  GeneratedColumn<int> get chapterWordCount => $composableBuilder(
    column: $table.chapterWordCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get respondTime => $composableBuilder(
    column: $table.respondTime,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$BookSourcesTableAnnotationComposer get origin {
    final $$BookSourcesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.origin,
      referencedTable: $db.bookSources,
      getReferencedColumn: (t) => t.sourceUrl,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookSourcesTableAnnotationComposer(
            $db: $db,
            $table: $db.bookSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SearchBooksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SearchBooksTable,
          SearchBook,
          $$SearchBooksTableFilterComposer,
          $$SearchBooksTableOrderingComposer,
          $$SearchBooksTableAnnotationComposer,
          $$SearchBooksTableCreateCompanionBuilder,
          $$SearchBooksTableUpdateCompanionBuilder,
          (SearchBook, $$SearchBooksTableReferences),
          SearchBook,
          PrefetchHooks Function({bool origin})
        > {
  $$SearchBooksTableTableManager(_$AppDatabase db, $SearchBooksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SearchBooksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SearchBooksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SearchBooksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bookUrl = const Value.absent(),
                Value<String> origin = const Value.absent(),
                Value<String> originName = const Value.absent(),
                Value<int> type = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> author = const Value.absent(),
                Value<String?> kind = const Value.absent(),
                Value<String?> coverUrl = const Value.absent(),
                Value<String?> intro = const Value.absent(),
                Value<String?> wordCount = const Value.absent(),
                Value<String?> latestChapterTitle = const Value.absent(),
                Value<String> tocUrl = const Value.absent(),
                Value<DateTime> time = const Value.absent(),
                Value<String?> variable = const Value.absent(),
                Value<int> originOrder = const Value.absent(),
                Value<String?> chapterWordCountText = const Value.absent(),
                Value<int> chapterWordCount = const Value.absent(),
                Value<int> respondTime = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SearchBooksCompanion(
                bookUrl: bookUrl,
                origin: origin,
                originName: originName,
                type: type,
                name: name,
                author: author,
                kind: kind,
                coverUrl: coverUrl,
                intro: intro,
                wordCount: wordCount,
                latestChapterTitle: latestChapterTitle,
                tocUrl: tocUrl,
                time: time,
                variable: variable,
                originOrder: originOrder,
                chapterWordCountText: chapterWordCountText,
                chapterWordCount: chapterWordCount,
                respondTime: respondTime,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookUrl,
                required String origin,
                Value<String> originName = const Value.absent(),
                Value<int> type = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> author = const Value.absent(),
                Value<String?> kind = const Value.absent(),
                Value<String?> coverUrl = const Value.absent(),
                Value<String?> intro = const Value.absent(),
                Value<String?> wordCount = const Value.absent(),
                Value<String?> latestChapterTitle = const Value.absent(),
                Value<String> tocUrl = const Value.absent(),
                required DateTime time,
                Value<String?> variable = const Value.absent(),
                Value<int> originOrder = const Value.absent(),
                Value<String?> chapterWordCountText = const Value.absent(),
                Value<int> chapterWordCount = const Value.absent(),
                Value<int> respondTime = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => SearchBooksCompanion.insert(
                bookUrl: bookUrl,
                origin: origin,
                originName: originName,
                type: type,
                name: name,
                author: author,
                kind: kind,
                coverUrl: coverUrl,
                intro: intro,
                wordCount: wordCount,
                latestChapterTitle: latestChapterTitle,
                tocUrl: tocUrl,
                time: time,
                variable: variable,
                originOrder: originOrder,
                chapterWordCountText: chapterWordCountText,
                chapterWordCount: chapterWordCount,
                respondTime: respondTime,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$SearchBooksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({origin = false}) {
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
                    if (origin) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.origin,
                                referencedTable: $$SearchBooksTableReferences
                                    ._originTable(db),
                                referencedColumn: $$SearchBooksTableReferences
                                    ._originTable(db)
                                    .sourceUrl,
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

typedef $$SearchBooksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SearchBooksTable,
      SearchBook,
      $$SearchBooksTableFilterComposer,
      $$SearchBooksTableOrderingComposer,
      $$SearchBooksTableAnnotationComposer,
      $$SearchBooksTableCreateCompanionBuilder,
      $$SearchBooksTableUpdateCompanionBuilder,
      (SearchBook, $$SearchBooksTableReferences),
      SearchBook,
      PrefetchHooks Function({bool origin})
    >;
typedef $$ReadRecordsTableCreateCompanionBuilder =
    ReadRecordsCompanion Function({
      required String deviceId,
      required String bookName,
      Value<BigInt> readTime,
      Value<BigInt> lastRead,
      Value<int> rowid,
    });
typedef $$ReadRecordsTableUpdateCompanionBuilder =
    ReadRecordsCompanion Function({
      Value<String> deviceId,
      Value<String> bookName,
      Value<BigInt> readTime,
      Value<BigInt> lastRead,
      Value<int> rowid,
    });

class $$ReadRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ReadRecordsTable> {
  $$ReadRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookName => $composableBuilder(
    column: $table.bookName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<BigInt> get readTime => $composableBuilder(
    column: $table.readTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<BigInt> get lastRead => $composableBuilder(
    column: $table.lastRead,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReadRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReadRecordsTable> {
  $$ReadRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookName => $composableBuilder(
    column: $table.bookName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<BigInt> get readTime => $composableBuilder(
    column: $table.readTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<BigInt> get lastRead => $composableBuilder(
    column: $table.lastRead,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReadRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReadRecordsTable> {
  $$ReadRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get bookName =>
      $composableBuilder(column: $table.bookName, builder: (column) => column);

  GeneratedColumn<BigInt> get readTime =>
      $composableBuilder(column: $table.readTime, builder: (column) => column);

  GeneratedColumn<BigInt> get lastRead =>
      $composableBuilder(column: $table.lastRead, builder: (column) => column);
}

class $$ReadRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReadRecordsTable,
          ReadRecord,
          $$ReadRecordsTableFilterComposer,
          $$ReadRecordsTableOrderingComposer,
          $$ReadRecordsTableAnnotationComposer,
          $$ReadRecordsTableCreateCompanionBuilder,
          $$ReadRecordsTableUpdateCompanionBuilder,
          (
            ReadRecord,
            BaseReferences<_$AppDatabase, $ReadRecordsTable, ReadRecord>,
          ),
          ReadRecord,
          PrefetchHooks Function()
        > {
  $$ReadRecordsTableTableManager(_$AppDatabase db, $ReadRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> deviceId = const Value.absent(),
                Value<String> bookName = const Value.absent(),
                Value<BigInt> readTime = const Value.absent(),
                Value<BigInt> lastRead = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadRecordsCompanion(
                deviceId: deviceId,
                bookName: bookName,
                readTime: readTime,
                lastRead: lastRead,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String deviceId,
                required String bookName,
                Value<BigInt> readTime = const Value.absent(),
                Value<BigInt> lastRead = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadRecordsCompanion.insert(
                deviceId: deviceId,
                bookName: bookName,
                readTime: readTime,
                lastRead: lastRead,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReadRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReadRecordsTable,
      ReadRecord,
      $$ReadRecordsTableFilterComposer,
      $$ReadRecordsTableOrderingComposer,
      $$ReadRecordsTableAnnotationComposer,
      $$ReadRecordsTableCreateCompanionBuilder,
      $$ReadRecordsTableUpdateCompanionBuilder,
      (
        ReadRecord,
        BaseReferences<_$AppDatabase, $ReadRecordsTable, ReadRecord>,
      ),
      ReadRecord,
      PrefetchHooks Function()
    >;
typedef $$HttpTTSTableCreateCompanionBuilder =
    HttpTTSCompanion Function({
      Value<BigInt> id,
      Value<String> name,
      Value<String> url,
      Value<String?> contentType,
      Value<String> concurrentRate,
      Value<String?> loginUrl,
      Value<String?> loginUi,
      Value<String?> header,
      Value<String?> jsLib,
      Value<bool> enabledCookieJar,
      Value<String?> loginCheckJs,
      Value<BigInt> lastUpdateTime,
    });
typedef $$HttpTTSTableUpdateCompanionBuilder =
    HttpTTSCompanion Function({
      Value<BigInt> id,
      Value<String> name,
      Value<String> url,
      Value<String?> contentType,
      Value<String> concurrentRate,
      Value<String?> loginUrl,
      Value<String?> loginUi,
      Value<String?> header,
      Value<String?> jsLib,
      Value<bool> enabledCookieJar,
      Value<String?> loginCheckJs,
      Value<BigInt> lastUpdateTime,
    });

class $$HttpTTSTableFilterComposer
    extends Composer<_$AppDatabase, $HttpTTSTable> {
  $$HttpTTSTableFilterComposer({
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

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentType => $composableBuilder(
    column: $table.contentType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get concurrentRate => $composableBuilder(
    column: $table.concurrentRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loginUrl => $composableBuilder(
    column: $table.loginUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loginUi => $composableBuilder(
    column: $table.loginUi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get header => $composableBuilder(
    column: $table.header,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jsLib => $composableBuilder(
    column: $table.jsLib,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<bool, bool, int> get enabledCookieJar =>
      $composableBuilder(
        column: $table.enabledCookieJar,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get loginCheckJs => $composableBuilder(
    column: $table.loginCheckJs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<BigInt> get lastUpdateTime => $composableBuilder(
    column: $table.lastUpdateTime,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HttpTTSTableOrderingComposer
    extends Composer<_$AppDatabase, $HttpTTSTable> {
  $$HttpTTSTableOrderingComposer({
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

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentType => $composableBuilder(
    column: $table.contentType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get concurrentRate => $composableBuilder(
    column: $table.concurrentRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loginUrl => $composableBuilder(
    column: $table.loginUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loginUi => $composableBuilder(
    column: $table.loginUi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get header => $composableBuilder(
    column: $table.header,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jsLib => $composableBuilder(
    column: $table.jsLib,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get enabledCookieJar => $composableBuilder(
    column: $table.enabledCookieJar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loginCheckJs => $composableBuilder(
    column: $table.loginCheckJs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<BigInt> get lastUpdateTime => $composableBuilder(
    column: $table.lastUpdateTime,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HttpTTSTableAnnotationComposer
    extends Composer<_$AppDatabase, $HttpTTSTable> {
  $$HttpTTSTableAnnotationComposer({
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

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get contentType => $composableBuilder(
    column: $table.contentType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get concurrentRate => $composableBuilder(
    column: $table.concurrentRate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get loginUrl =>
      $composableBuilder(column: $table.loginUrl, builder: (column) => column);

  GeneratedColumn<String> get loginUi =>
      $composableBuilder(column: $table.loginUi, builder: (column) => column);

  GeneratedColumn<String> get header =>
      $composableBuilder(column: $table.header, builder: (column) => column);

  GeneratedColumn<String> get jsLib =>
      $composableBuilder(column: $table.jsLib, builder: (column) => column);

  GeneratedColumnWithTypeConverter<bool, int> get enabledCookieJar =>
      $composableBuilder(
        column: $table.enabledCookieJar,
        builder: (column) => column,
      );

  GeneratedColumn<String> get loginCheckJs => $composableBuilder(
    column: $table.loginCheckJs,
    builder: (column) => column,
  );

  GeneratedColumn<BigInt> get lastUpdateTime => $composableBuilder(
    column: $table.lastUpdateTime,
    builder: (column) => column,
  );
}

class $$HttpTTSTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HttpTTSTable,
          HttpTTSData,
          $$HttpTTSTableFilterComposer,
          $$HttpTTSTableOrderingComposer,
          $$HttpTTSTableAnnotationComposer,
          $$HttpTTSTableCreateCompanionBuilder,
          $$HttpTTSTableUpdateCompanionBuilder,
          (
            HttpTTSData,
            BaseReferences<_$AppDatabase, $HttpTTSTable, HttpTTSData>,
          ),
          HttpTTSData,
          PrefetchHooks Function()
        > {
  $$HttpTTSTableTableManager(_$AppDatabase db, $HttpTTSTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HttpTTSTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HttpTTSTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HttpTTSTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<BigInt> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String?> contentType = const Value.absent(),
                Value<String> concurrentRate = const Value.absent(),
                Value<String?> loginUrl = const Value.absent(),
                Value<String?> loginUi = const Value.absent(),
                Value<String?> header = const Value.absent(),
                Value<String?> jsLib = const Value.absent(),
                Value<bool> enabledCookieJar = const Value.absent(),
                Value<String?> loginCheckJs = const Value.absent(),
                Value<BigInt> lastUpdateTime = const Value.absent(),
              }) => HttpTTSCompanion(
                id: id,
                name: name,
                url: url,
                contentType: contentType,
                concurrentRate: concurrentRate,
                loginUrl: loginUrl,
                loginUi: loginUi,
                header: header,
                jsLib: jsLib,
                enabledCookieJar: enabledCookieJar,
                loginCheckJs: loginCheckJs,
                lastUpdateTime: lastUpdateTime,
              ),
          createCompanionCallback:
              ({
                Value<BigInt> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String?> contentType = const Value.absent(),
                Value<String> concurrentRate = const Value.absent(),
                Value<String?> loginUrl = const Value.absent(),
                Value<String?> loginUi = const Value.absent(),
                Value<String?> header = const Value.absent(),
                Value<String?> jsLib = const Value.absent(),
                Value<bool> enabledCookieJar = const Value.absent(),
                Value<String?> loginCheckJs = const Value.absent(),
                Value<BigInt> lastUpdateTime = const Value.absent(),
              }) => HttpTTSCompanion.insert(
                id: id,
                name: name,
                url: url,
                contentType: contentType,
                concurrentRate: concurrentRate,
                loginUrl: loginUrl,
                loginUi: loginUi,
                header: header,
                jsLib: jsLib,
                enabledCookieJar: enabledCookieJar,
                loginCheckJs: loginCheckJs,
                lastUpdateTime: lastUpdateTime,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HttpTTSTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HttpTTSTable,
      HttpTTSData,
      $$HttpTTSTableFilterComposer,
      $$HttpTTSTableOrderingComposer,
      $$HttpTTSTableAnnotationComposer,
      $$HttpTTSTableCreateCompanionBuilder,
      $$HttpTTSTableUpdateCompanionBuilder,
      (HttpTTSData, BaseReferences<_$AppDatabase, $HttpTTSTable, HttpTTSData>),
      HttpTTSData,
      PrefetchHooks Function()
    >;
typedef $$ServersTableCreateCompanionBuilder =
    ServersCompanion Function({
      Value<BigInt> id,
      Value<String> name,
      Value<int> type,
      Value<String?> config,
      Value<int> sortNumber,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$ServersTableUpdateCompanionBuilder =
    ServersCompanion Function({
      Value<BigInt> id,
      Value<String> name,
      Value<int> type,
      Value<String?> config,
      Value<int> sortNumber,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$ServersTableFilterComposer
    extends Composer<_$AppDatabase, $ServersTable> {
  $$ServersTableFilterComposer({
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

  ColumnFilters<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get config => $composableBuilder(
    column: $table.config,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortNumber => $composableBuilder(
    column: $table.sortNumber,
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
}

class $$ServersTableOrderingComposer
    extends Composer<_$AppDatabase, $ServersTable> {
  $$ServersTableOrderingComposer({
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

  ColumnOrderings<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get config => $composableBuilder(
    column: $table.config,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortNumber => $composableBuilder(
    column: $table.sortNumber,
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

class $$ServersTableAnnotationComposer
    extends Composer<_$AppDatabase, $ServersTable> {
  $$ServersTableAnnotationComposer({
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

  GeneratedColumn<int> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get config =>
      $composableBuilder(column: $table.config, builder: (column) => column);

  GeneratedColumn<int> get sortNumber => $composableBuilder(
    column: $table.sortNumber,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ServersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ServersTable,
          Server,
          $$ServersTableFilterComposer,
          $$ServersTableOrderingComposer,
          $$ServersTableAnnotationComposer,
          $$ServersTableCreateCompanionBuilder,
          $$ServersTableUpdateCompanionBuilder,
          (Server, BaseReferences<_$AppDatabase, $ServersTable, Server>),
          Server,
          PrefetchHooks Function()
        > {
  $$ServersTableTableManager(_$AppDatabase db, $ServersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ServersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ServersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ServersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<BigInt> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> type = const Value.absent(),
                Value<String?> config = const Value.absent(),
                Value<int> sortNumber = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ServersCompanion(
                id: id,
                name: name,
                type: type,
                config: config,
                sortNumber: sortNumber,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<BigInt> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> type = const Value.absent(),
                Value<String?> config = const Value.absent(),
                Value<int> sortNumber = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => ServersCompanion.insert(
                id: id,
                name: name,
                type: type,
                config: config,
                sortNumber: sortNumber,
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

typedef $$ServersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ServersTable,
      Server,
      $$ServersTableFilterComposer,
      $$ServersTableOrderingComposer,
      $$ServersTableAnnotationComposer,
      $$ServersTableCreateCompanionBuilder,
      $$ServersTableUpdateCompanionBuilder,
      (Server, BaseReferences<_$AppDatabase, $ServersTable, Server>),
      Server,
      PrefetchHooks Function()
    >;
typedef $$DictRulesTableCreateCompanionBuilder =
    DictRulesCompanion Function({
      required String name,
      Value<String> urlRule,
      Value<String> showRule,
      Value<bool> enabled,
      Value<int> sortNumber,
      Value<int> rowid,
    });
typedef $$DictRulesTableUpdateCompanionBuilder =
    DictRulesCompanion Function({
      Value<String> name,
      Value<String> urlRule,
      Value<String> showRule,
      Value<bool> enabled,
      Value<int> sortNumber,
      Value<int> rowid,
    });

class $$DictRulesTableFilterComposer
    extends Composer<_$AppDatabase, $DictRulesTable> {
  $$DictRulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get urlRule => $composableBuilder(
    column: $table.urlRule,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get showRule => $composableBuilder(
    column: $table.showRule,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<bool, bool, int> get enabled =>
      $composableBuilder(
        column: $table.enabled,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get sortNumber => $composableBuilder(
    column: $table.sortNumber,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DictRulesTableOrderingComposer
    extends Composer<_$AppDatabase, $DictRulesTable> {
  $$DictRulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get urlRule => $composableBuilder(
    column: $table.urlRule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get showRule => $composableBuilder(
    column: $table.showRule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortNumber => $composableBuilder(
    column: $table.sortNumber,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DictRulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DictRulesTable> {
  $$DictRulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get urlRule =>
      $composableBuilder(column: $table.urlRule, builder: (column) => column);

  GeneratedColumn<String> get showRule =>
      $composableBuilder(column: $table.showRule, builder: (column) => column);

  GeneratedColumnWithTypeConverter<bool, int> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<int> get sortNumber => $composableBuilder(
    column: $table.sortNumber,
    builder: (column) => column,
  );
}

class $$DictRulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DictRulesTable,
          DictRule,
          $$DictRulesTableFilterComposer,
          $$DictRulesTableOrderingComposer,
          $$DictRulesTableAnnotationComposer,
          $$DictRulesTableCreateCompanionBuilder,
          $$DictRulesTableUpdateCompanionBuilder,
          (DictRule, BaseReferences<_$AppDatabase, $DictRulesTable, DictRule>),
          DictRule,
          PrefetchHooks Function()
        > {
  $$DictRulesTableTableManager(_$AppDatabase db, $DictRulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DictRulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DictRulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DictRulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> name = const Value.absent(),
                Value<String> urlRule = const Value.absent(),
                Value<String> showRule = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int> sortNumber = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DictRulesCompanion(
                name: name,
                urlRule: urlRule,
                showRule: showRule,
                enabled: enabled,
                sortNumber: sortNumber,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String name,
                Value<String> urlRule = const Value.absent(),
                Value<String> showRule = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int> sortNumber = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DictRulesCompanion.insert(
                name: name,
                urlRule: urlRule,
                showRule: showRule,
                enabled: enabled,
                sortNumber: sortNumber,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DictRulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DictRulesTable,
      DictRule,
      $$DictRulesTableFilterComposer,
      $$DictRulesTableOrderingComposer,
      $$DictRulesTableAnnotationComposer,
      $$DictRulesTableCreateCompanionBuilder,
      $$DictRulesTableUpdateCompanionBuilder,
      (DictRule, BaseReferences<_$AppDatabase, $DictRulesTable, DictRule>),
      DictRule,
      PrefetchHooks Function()
    >;
typedef $$KeyboardAssistsTableCreateCompanionBuilder =
    KeyboardAssistsCompanion Function({
      Value<int> type,
      Value<String> key,
      Value<String> value,
      Value<int> serialNo,
      Value<int> rowid,
    });
typedef $$KeyboardAssistsTableUpdateCompanionBuilder =
    KeyboardAssistsCompanion Function({
      Value<int> type,
      Value<String> key,
      Value<String> value,
      Value<int> serialNo,
      Value<int> rowid,
    });

class $$KeyboardAssistsTableFilterComposer
    extends Composer<_$AppDatabase, $KeyboardAssistsTable> {
  $$KeyboardAssistsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serialNo => $composableBuilder(
    column: $table.serialNo,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KeyboardAssistsTableOrderingComposer
    extends Composer<_$AppDatabase, $KeyboardAssistsTable> {
  $$KeyboardAssistsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serialNo => $composableBuilder(
    column: $table.serialNo,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KeyboardAssistsTableAnnotationComposer
    extends Composer<_$AppDatabase, $KeyboardAssistsTable> {
  $$KeyboardAssistsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<int> get serialNo =>
      $composableBuilder(column: $table.serialNo, builder: (column) => column);
}

class $$KeyboardAssistsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KeyboardAssistsTable,
          KeyboardAssist,
          $$KeyboardAssistsTableFilterComposer,
          $$KeyboardAssistsTableOrderingComposer,
          $$KeyboardAssistsTableAnnotationComposer,
          $$KeyboardAssistsTableCreateCompanionBuilder,
          $$KeyboardAssistsTableUpdateCompanionBuilder,
          (
            KeyboardAssist,
            BaseReferences<
              _$AppDatabase,
              $KeyboardAssistsTable,
              KeyboardAssist
            >,
          ),
          KeyboardAssist,
          PrefetchHooks Function()
        > {
  $$KeyboardAssistsTableTableManager(
    _$AppDatabase db,
    $KeyboardAssistsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KeyboardAssistsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KeyboardAssistsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KeyboardAssistsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> type = const Value.absent(),
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> serialNo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KeyboardAssistsCompanion(
                type: type,
                key: key,
                value: value,
                serialNo: serialNo,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<int> type = const Value.absent(),
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> serialNo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KeyboardAssistsCompanion.insert(
                type: type,
                key: key,
                value: value,
                serialNo: serialNo,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KeyboardAssistsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KeyboardAssistsTable,
      KeyboardAssist,
      $$KeyboardAssistsTableFilterComposer,
      $$KeyboardAssistsTableOrderingComposer,
      $$KeyboardAssistsTableAnnotationComposer,
      $$KeyboardAssistsTableCreateCompanionBuilder,
      $$KeyboardAssistsTableUpdateCompanionBuilder,
      (
        KeyboardAssist,
        BaseReferences<_$AppDatabase, $KeyboardAssistsTable, KeyboardAssist>,
      ),
      KeyboardAssist,
      PrefetchHooks Function()
    >;
typedef $$RuleSubsTableCreateCompanionBuilder =
    RuleSubsCompanion Function({
      Value<BigInt> id,
      Value<String> name,
      Value<String> url,
      Value<int> type,
      Value<int> customOrder,
      Value<bool> autoUpdate,
      required BigInt update,
      Value<int> updateInterval,
      Value<bool> silentUpdate,
      Value<String?> js,
      Value<String?> showRule,
      Value<String?> sourceUrl,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$RuleSubsTableUpdateCompanionBuilder =
    RuleSubsCompanion Function({
      Value<BigInt> id,
      Value<String> name,
      Value<String> url,
      Value<int> type,
      Value<int> customOrder,
      Value<bool> autoUpdate,
      Value<BigInt> update,
      Value<int> updateInterval,
      Value<bool> silentUpdate,
      Value<String?> js,
      Value<String?> showRule,
      Value<String?> sourceUrl,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$RuleSubsTableFilterComposer
    extends Composer<_$AppDatabase, $RuleSubsTable> {
  $$RuleSubsTableFilterComposer({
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

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get customOrder => $composableBuilder(
    column: $table.customOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<bool, bool, int> get autoUpdate =>
      $composableBuilder(
        column: $table.autoUpdate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<BigInt> get update => $composableBuilder(
    column: $table.update,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updateInterval => $composableBuilder(
    column: $table.updateInterval,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<bool, bool, int> get silentUpdate =>
      $composableBuilder(
        column: $table.silentUpdate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get js => $composableBuilder(
    column: $table.js,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get showRule => $composableBuilder(
    column: $table.showRule,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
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
}

class $$RuleSubsTableOrderingComposer
    extends Composer<_$AppDatabase, $RuleSubsTable> {
  $$RuleSubsTableOrderingComposer({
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

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get customOrder => $composableBuilder(
    column: $table.customOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get autoUpdate => $composableBuilder(
    column: $table.autoUpdate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<BigInt> get update => $composableBuilder(
    column: $table.update,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updateInterval => $composableBuilder(
    column: $table.updateInterval,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get silentUpdate => $composableBuilder(
    column: $table.silentUpdate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get js => $composableBuilder(
    column: $table.js,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get showRule => $composableBuilder(
    column: $table.showRule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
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

class $$RuleSubsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RuleSubsTable> {
  $$RuleSubsTableAnnotationComposer({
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

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<int> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get customOrder => $composableBuilder(
    column: $table.customOrder,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<bool, int> get autoUpdate =>
      $composableBuilder(
        column: $table.autoUpdate,
        builder: (column) => column,
      );

  GeneratedColumn<BigInt> get update =>
      $composableBuilder(column: $table.update, builder: (column) => column);

  GeneratedColumn<int> get updateInterval => $composableBuilder(
    column: $table.updateInterval,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<bool, int> get silentUpdate =>
      $composableBuilder(
        column: $table.silentUpdate,
        builder: (column) => column,
      );

  GeneratedColumn<String> get js =>
      $composableBuilder(column: $table.js, builder: (column) => column);

  GeneratedColumn<String> get showRule =>
      $composableBuilder(column: $table.showRule, builder: (column) => column);

  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$RuleSubsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RuleSubsTable,
          RuleSub,
          $$RuleSubsTableFilterComposer,
          $$RuleSubsTableOrderingComposer,
          $$RuleSubsTableAnnotationComposer,
          $$RuleSubsTableCreateCompanionBuilder,
          $$RuleSubsTableUpdateCompanionBuilder,
          (RuleSub, BaseReferences<_$AppDatabase, $RuleSubsTable, RuleSub>),
          RuleSub,
          PrefetchHooks Function()
        > {
  $$RuleSubsTableTableManager(_$AppDatabase db, $RuleSubsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RuleSubsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RuleSubsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RuleSubsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<BigInt> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<int> type = const Value.absent(),
                Value<int> customOrder = const Value.absent(),
                Value<bool> autoUpdate = const Value.absent(),
                Value<BigInt> update = const Value.absent(),
                Value<int> updateInterval = const Value.absent(),
                Value<bool> silentUpdate = const Value.absent(),
                Value<String?> js = const Value.absent(),
                Value<String?> showRule = const Value.absent(),
                Value<String?> sourceUrl = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => RuleSubsCompanion(
                id: id,
                name: name,
                url: url,
                type: type,
                customOrder: customOrder,
                autoUpdate: autoUpdate,
                update: update,
                updateInterval: updateInterval,
                silentUpdate: silentUpdate,
                js: js,
                showRule: showRule,
                sourceUrl: sourceUrl,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<BigInt> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<int> type = const Value.absent(),
                Value<int> customOrder = const Value.absent(),
                Value<bool> autoUpdate = const Value.absent(),
                required BigInt update,
                Value<int> updateInterval = const Value.absent(),
                Value<bool> silentUpdate = const Value.absent(),
                Value<String?> js = const Value.absent(),
                Value<String?> showRule = const Value.absent(),
                Value<String?> sourceUrl = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => RuleSubsCompanion.insert(
                id: id,
                name: name,
                url: url,
                type: type,
                customOrder: customOrder,
                autoUpdate: autoUpdate,
                update: update,
                updateInterval: updateInterval,
                silentUpdate: silentUpdate,
                js: js,
                showRule: showRule,
                sourceUrl: sourceUrl,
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

typedef $$RuleSubsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RuleSubsTable,
      RuleSub,
      $$RuleSubsTableFilterComposer,
      $$RuleSubsTableOrderingComposer,
      $$RuleSubsTableAnnotationComposer,
      $$RuleSubsTableCreateCompanionBuilder,
      $$RuleSubsTableUpdateCompanionBuilder,
      (RuleSub, BaseReferences<_$AppDatabase, $RuleSubsTable, RuleSub>),
      RuleSub,
      PrefetchHooks Function()
    >;
typedef $$RssArticlesTableCreateCompanionBuilder =
    RssArticlesCompanion Function({
      required String origin,
      required String link,
      Value<String> sort,
      Value<String> title,
      Value<BigInt> order,
      Value<String?> pubDate,
      Value<String?> description,
      Value<String?> content,
      Value<String?> image,
      Value<String> group,
      Value<bool> read,
      Value<String?> variable,
      Value<int> type,
      Value<int> durPos,
      Value<int> rowid,
    });
typedef $$RssArticlesTableUpdateCompanionBuilder =
    RssArticlesCompanion Function({
      Value<String> origin,
      Value<String> link,
      Value<String> sort,
      Value<String> title,
      Value<BigInt> order,
      Value<String?> pubDate,
      Value<String?> description,
      Value<String?> content,
      Value<String?> image,
      Value<String> group,
      Value<bool> read,
      Value<String?> variable,
      Value<int> type,
      Value<int> durPos,
      Value<int> rowid,
    });

class $$RssArticlesTableFilterComposer
    extends Composer<_$AppDatabase, $RssArticlesTable> {
  $$RssArticlesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get link => $composableBuilder(
    column: $table.link,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<BigInt> get order => $composableBuilder(
    column: $table.order,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pubDate => $composableBuilder(
    column: $table.pubDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get group => $composableBuilder(
    column: $table.group,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<bool, bool, int> get read =>
      $composableBuilder(
        column: $table.read,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get variable => $composableBuilder(
    column: $table.variable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durPos => $composableBuilder(
    column: $table.durPos,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RssArticlesTableOrderingComposer
    extends Composer<_$AppDatabase, $RssArticlesTable> {
  $$RssArticlesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get link => $composableBuilder(
    column: $table.link,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<BigInt> get order => $composableBuilder(
    column: $table.order,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pubDate => $composableBuilder(
    column: $table.pubDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get group => $composableBuilder(
    column: $table.group,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get read => $composableBuilder(
    column: $table.read,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variable => $composableBuilder(
    column: $table.variable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durPos => $composableBuilder(
    column: $table.durPos,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RssArticlesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RssArticlesTable> {
  $$RssArticlesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get link =>
      $composableBuilder(column: $table.link, builder: (column) => column);

  GeneratedColumn<String> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<BigInt> get order =>
      $composableBuilder(column: $table.order, builder: (column) => column);

  GeneratedColumn<String> get pubDate =>
      $composableBuilder(column: $table.pubDate, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get image =>
      $composableBuilder(column: $table.image, builder: (column) => column);

  GeneratedColumn<String> get group =>
      $composableBuilder(column: $table.group, builder: (column) => column);

  GeneratedColumnWithTypeConverter<bool, int> get read =>
      $composableBuilder(column: $table.read, builder: (column) => column);

  GeneratedColumn<String> get variable =>
      $composableBuilder(column: $table.variable, builder: (column) => column);

  GeneratedColumn<int> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get durPos =>
      $composableBuilder(column: $table.durPos, builder: (column) => column);
}

class $$RssArticlesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RssArticlesTable,
          RssArticle,
          $$RssArticlesTableFilterComposer,
          $$RssArticlesTableOrderingComposer,
          $$RssArticlesTableAnnotationComposer,
          $$RssArticlesTableCreateCompanionBuilder,
          $$RssArticlesTableUpdateCompanionBuilder,
          (
            RssArticle,
            BaseReferences<_$AppDatabase, $RssArticlesTable, RssArticle>,
          ),
          RssArticle,
          PrefetchHooks Function()
        > {
  $$RssArticlesTableTableManager(_$AppDatabase db, $RssArticlesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RssArticlesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RssArticlesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RssArticlesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> origin = const Value.absent(),
                Value<String> link = const Value.absent(),
                Value<String> sort = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<BigInt> order = const Value.absent(),
                Value<String?> pubDate = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> content = const Value.absent(),
                Value<String?> image = const Value.absent(),
                Value<String> group = const Value.absent(),
                Value<bool> read = const Value.absent(),
                Value<String?> variable = const Value.absent(),
                Value<int> type = const Value.absent(),
                Value<int> durPos = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RssArticlesCompanion(
                origin: origin,
                link: link,
                sort: sort,
                title: title,
                order: order,
                pubDate: pubDate,
                description: description,
                content: content,
                image: image,
                group: group,
                read: read,
                variable: variable,
                type: type,
                durPos: durPos,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String origin,
                required String link,
                Value<String> sort = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<BigInt> order = const Value.absent(),
                Value<String?> pubDate = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> content = const Value.absent(),
                Value<String?> image = const Value.absent(),
                Value<String> group = const Value.absent(),
                Value<bool> read = const Value.absent(),
                Value<String?> variable = const Value.absent(),
                Value<int> type = const Value.absent(),
                Value<int> durPos = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RssArticlesCompanion.insert(
                origin: origin,
                link: link,
                sort: sort,
                title: title,
                order: order,
                pubDate: pubDate,
                description: description,
                content: content,
                image: image,
                group: group,
                read: read,
                variable: variable,
                type: type,
                durPos: durPos,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RssArticlesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RssArticlesTable,
      RssArticle,
      $$RssArticlesTableFilterComposer,
      $$RssArticlesTableOrderingComposer,
      $$RssArticlesTableAnnotationComposer,
      $$RssArticlesTableCreateCompanionBuilder,
      $$RssArticlesTableUpdateCompanionBuilder,
      (
        RssArticle,
        BaseReferences<_$AppDatabase, $RssArticlesTable, RssArticle>,
      ),
      RssArticle,
      PrefetchHooks Function()
    >;
typedef $$RssReadRecordsTableCreateCompanionBuilder =
    RssReadRecordsCompanion Function({
      required String record,
      Value<String?> title,
      Value<BigInt?> readTime,
      Value<bool> read,
      Value<String> origin,
      Value<String> sort,
      Value<String?> image,
      Value<int> type,
      Value<int> durPos,
      Value<String?> pubDate,
      Value<int> rowid,
    });
typedef $$RssReadRecordsTableUpdateCompanionBuilder =
    RssReadRecordsCompanion Function({
      Value<String> record,
      Value<String?> title,
      Value<BigInt?> readTime,
      Value<bool> read,
      Value<String> origin,
      Value<String> sort,
      Value<String?> image,
      Value<int> type,
      Value<int> durPos,
      Value<String?> pubDate,
      Value<int> rowid,
    });

class $$RssReadRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $RssReadRecordsTable> {
  $$RssReadRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get record => $composableBuilder(
    column: $table.record,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<BigInt> get readTime => $composableBuilder(
    column: $table.readTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<bool, bool, int> get read =>
      $composableBuilder(
        column: $table.read,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durPos => $composableBuilder(
    column: $table.durPos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pubDate => $composableBuilder(
    column: $table.pubDate,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RssReadRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $RssReadRecordsTable> {
  $$RssReadRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get record => $composableBuilder(
    column: $table.record,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<BigInt> get readTime => $composableBuilder(
    column: $table.readTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get read => $composableBuilder(
    column: $table.read,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durPos => $composableBuilder(
    column: $table.durPos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pubDate => $composableBuilder(
    column: $table.pubDate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RssReadRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RssReadRecordsTable> {
  $$RssReadRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get record =>
      $composableBuilder(column: $table.record, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<BigInt> get readTime =>
      $composableBuilder(column: $table.readTime, builder: (column) => column);

  GeneratedColumnWithTypeConverter<bool, int> get read =>
      $composableBuilder(column: $table.read, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);

  GeneratedColumn<String> get image =>
      $composableBuilder(column: $table.image, builder: (column) => column);

  GeneratedColumn<int> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get durPos =>
      $composableBuilder(column: $table.durPos, builder: (column) => column);

  GeneratedColumn<String> get pubDate =>
      $composableBuilder(column: $table.pubDate, builder: (column) => column);
}

class $$RssReadRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RssReadRecordsTable,
          RssReadRecord,
          $$RssReadRecordsTableFilterComposer,
          $$RssReadRecordsTableOrderingComposer,
          $$RssReadRecordsTableAnnotationComposer,
          $$RssReadRecordsTableCreateCompanionBuilder,
          $$RssReadRecordsTableUpdateCompanionBuilder,
          (
            RssReadRecord,
            BaseReferences<_$AppDatabase, $RssReadRecordsTable, RssReadRecord>,
          ),
          RssReadRecord,
          PrefetchHooks Function()
        > {
  $$RssReadRecordsTableTableManager(
    _$AppDatabase db,
    $RssReadRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RssReadRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RssReadRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RssReadRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> record = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<BigInt?> readTime = const Value.absent(),
                Value<bool> read = const Value.absent(),
                Value<String> origin = const Value.absent(),
                Value<String> sort = const Value.absent(),
                Value<String?> image = const Value.absent(),
                Value<int> type = const Value.absent(),
                Value<int> durPos = const Value.absent(),
                Value<String?> pubDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RssReadRecordsCompanion(
                record: record,
                title: title,
                readTime: readTime,
                read: read,
                origin: origin,
                sort: sort,
                image: image,
                type: type,
                durPos: durPos,
                pubDate: pubDate,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String record,
                Value<String?> title = const Value.absent(),
                Value<BigInt?> readTime = const Value.absent(),
                Value<bool> read = const Value.absent(),
                Value<String> origin = const Value.absent(),
                Value<String> sort = const Value.absent(),
                Value<String?> image = const Value.absent(),
                Value<int> type = const Value.absent(),
                Value<int> durPos = const Value.absent(),
                Value<String?> pubDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RssReadRecordsCompanion.insert(
                record: record,
                title: title,
                readTime: readTime,
                read: read,
                origin: origin,
                sort: sort,
                image: image,
                type: type,
                durPos: durPos,
                pubDate: pubDate,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RssReadRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RssReadRecordsTable,
      RssReadRecord,
      $$RssReadRecordsTableFilterComposer,
      $$RssReadRecordsTableOrderingComposer,
      $$RssReadRecordsTableAnnotationComposer,
      $$RssReadRecordsTableCreateCompanionBuilder,
      $$RssReadRecordsTableUpdateCompanionBuilder,
      (
        RssReadRecord,
        BaseReferences<_$AppDatabase, $RssReadRecordsTable, RssReadRecord>,
      ),
      RssReadRecord,
      PrefetchHooks Function()
    >;
typedef $$RssSourcesTableCreateCompanionBuilder =
    RssSourcesCompanion Function({
      required String sourceUrl,
      Value<String> sourceName,
      Value<String> sourceIcon,
      Value<String?> sourceGroup,
      Value<String?> sourceComment,
      Value<bool> enabled,
      Value<String?> variableComment,
      Value<String?> jsLib,
      Value<bool> enabledCookieJar,
      Value<String?> concurrentRate,
      Value<String?> header,
      Value<String?> loginUrl,
      Value<String?> loginUi,
      Value<String?> loginCheckJs,
      Value<String?> coverDecodeJs,
      Value<String?> sortUrl,
      Value<bool> singleUrl,
      Value<int> articleStyle,
      Value<String?> ruleArticles,
      Value<String?> ruleNextPage,
      Value<String?> ruleTitle,
      Value<String?> rulePubDate,
      Value<String?> ruleDescription,
      Value<String?> ruleImage,
      Value<String?> ruleLink,
      Value<String?> ruleContent,
      Value<String?> contentWhitelist,
      Value<String?> contentBlacklist,
      Value<String?> shouldOverrideUrlLoading,
      Value<String?> style,
      Value<bool> enableJs,
      Value<bool> loadWithBaseUrl,
      Value<String?> injectJs,
      Value<String?> preloadJs,
      Value<String?> startHtml,
      Value<String?> startStyle,
      Value<String?> startJs,
      Value<bool> showWebLog,
      Value<BigInt> lastUpdateTime,
      Value<int> customOrder,
      Value<int> type,
      Value<bool> preload,
      Value<bool> cacheFirst,
      Value<String?> searchUrl,
      Value<int> rowid,
    });
typedef $$RssSourcesTableUpdateCompanionBuilder =
    RssSourcesCompanion Function({
      Value<String> sourceUrl,
      Value<String> sourceName,
      Value<String> sourceIcon,
      Value<String?> sourceGroup,
      Value<String?> sourceComment,
      Value<bool> enabled,
      Value<String?> variableComment,
      Value<String?> jsLib,
      Value<bool> enabledCookieJar,
      Value<String?> concurrentRate,
      Value<String?> header,
      Value<String?> loginUrl,
      Value<String?> loginUi,
      Value<String?> loginCheckJs,
      Value<String?> coverDecodeJs,
      Value<String?> sortUrl,
      Value<bool> singleUrl,
      Value<int> articleStyle,
      Value<String?> ruleArticles,
      Value<String?> ruleNextPage,
      Value<String?> ruleTitle,
      Value<String?> rulePubDate,
      Value<String?> ruleDescription,
      Value<String?> ruleImage,
      Value<String?> ruleLink,
      Value<String?> ruleContent,
      Value<String?> contentWhitelist,
      Value<String?> contentBlacklist,
      Value<String?> shouldOverrideUrlLoading,
      Value<String?> style,
      Value<bool> enableJs,
      Value<bool> loadWithBaseUrl,
      Value<String?> injectJs,
      Value<String?> preloadJs,
      Value<String?> startHtml,
      Value<String?> startStyle,
      Value<String?> startJs,
      Value<bool> showWebLog,
      Value<BigInt> lastUpdateTime,
      Value<int> customOrder,
      Value<int> type,
      Value<bool> preload,
      Value<bool> cacheFirst,
      Value<String?> searchUrl,
      Value<int> rowid,
    });

class $$RssSourcesTableFilterComposer
    extends Composer<_$AppDatabase, $RssSourcesTable> {
  $$RssSourcesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceIcon => $composableBuilder(
    column: $table.sourceIcon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceGroup => $composableBuilder(
    column: $table.sourceGroup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceComment => $composableBuilder(
    column: $table.sourceComment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<bool, bool, int> get enabled =>
      $composableBuilder(
        column: $table.enabled,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get variableComment => $composableBuilder(
    column: $table.variableComment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jsLib => $composableBuilder(
    column: $table.jsLib,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<bool, bool, int> get enabledCookieJar =>
      $composableBuilder(
        column: $table.enabledCookieJar,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get concurrentRate => $composableBuilder(
    column: $table.concurrentRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get header => $composableBuilder(
    column: $table.header,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loginUrl => $composableBuilder(
    column: $table.loginUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loginUi => $composableBuilder(
    column: $table.loginUi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loginCheckJs => $composableBuilder(
    column: $table.loginCheckJs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverDecodeJs => $composableBuilder(
    column: $table.coverDecodeJs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sortUrl => $composableBuilder(
    column: $table.sortUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<bool, bool, int> get singleUrl =>
      $composableBuilder(
        column: $table.singleUrl,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get articleStyle => $composableBuilder(
    column: $table.articleStyle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ruleArticles => $composableBuilder(
    column: $table.ruleArticles,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ruleNextPage => $composableBuilder(
    column: $table.ruleNextPage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ruleTitle => $composableBuilder(
    column: $table.ruleTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rulePubDate => $composableBuilder(
    column: $table.rulePubDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ruleDescription => $composableBuilder(
    column: $table.ruleDescription,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ruleImage => $composableBuilder(
    column: $table.ruleImage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ruleLink => $composableBuilder(
    column: $table.ruleLink,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ruleContent => $composableBuilder(
    column: $table.ruleContent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentWhitelist => $composableBuilder(
    column: $table.contentWhitelist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentBlacklist => $composableBuilder(
    column: $table.contentBlacklist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shouldOverrideUrlLoading => $composableBuilder(
    column: $table.shouldOverrideUrlLoading,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get style => $composableBuilder(
    column: $table.style,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<bool, bool, int> get enableJs =>
      $composableBuilder(
        column: $table.enableJs,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<bool, bool, int> get loadWithBaseUrl =>
      $composableBuilder(
        column: $table.loadWithBaseUrl,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get injectJs => $composableBuilder(
    column: $table.injectJs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preloadJs => $composableBuilder(
    column: $table.preloadJs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startHtml => $composableBuilder(
    column: $table.startHtml,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startStyle => $composableBuilder(
    column: $table.startStyle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startJs => $composableBuilder(
    column: $table.startJs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<bool, bool, int> get showWebLog =>
      $composableBuilder(
        column: $table.showWebLog,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<BigInt> get lastUpdateTime => $composableBuilder(
    column: $table.lastUpdateTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get customOrder => $composableBuilder(
    column: $table.customOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<bool, bool, int> get preload =>
      $composableBuilder(
        column: $table.preload,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<bool, bool, int> get cacheFirst =>
      $composableBuilder(
        column: $table.cacheFirst,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get searchUrl => $composableBuilder(
    column: $table.searchUrl,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RssSourcesTableOrderingComposer
    extends Composer<_$AppDatabase, $RssSourcesTable> {
  $$RssSourcesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceIcon => $composableBuilder(
    column: $table.sourceIcon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceGroup => $composableBuilder(
    column: $table.sourceGroup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceComment => $composableBuilder(
    column: $table.sourceComment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variableComment => $composableBuilder(
    column: $table.variableComment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jsLib => $composableBuilder(
    column: $table.jsLib,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get enabledCookieJar => $composableBuilder(
    column: $table.enabledCookieJar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get concurrentRate => $composableBuilder(
    column: $table.concurrentRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get header => $composableBuilder(
    column: $table.header,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loginUrl => $composableBuilder(
    column: $table.loginUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loginUi => $composableBuilder(
    column: $table.loginUi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loginCheckJs => $composableBuilder(
    column: $table.loginCheckJs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverDecodeJs => $composableBuilder(
    column: $table.coverDecodeJs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sortUrl => $composableBuilder(
    column: $table.sortUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get singleUrl => $composableBuilder(
    column: $table.singleUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get articleStyle => $composableBuilder(
    column: $table.articleStyle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruleArticles => $composableBuilder(
    column: $table.ruleArticles,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruleNextPage => $composableBuilder(
    column: $table.ruleNextPage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruleTitle => $composableBuilder(
    column: $table.ruleTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rulePubDate => $composableBuilder(
    column: $table.rulePubDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruleDescription => $composableBuilder(
    column: $table.ruleDescription,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruleImage => $composableBuilder(
    column: $table.ruleImage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruleLink => $composableBuilder(
    column: $table.ruleLink,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruleContent => $composableBuilder(
    column: $table.ruleContent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentWhitelist => $composableBuilder(
    column: $table.contentWhitelist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentBlacklist => $composableBuilder(
    column: $table.contentBlacklist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shouldOverrideUrlLoading => $composableBuilder(
    column: $table.shouldOverrideUrlLoading,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get style => $composableBuilder(
    column: $table.style,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get enableJs => $composableBuilder(
    column: $table.enableJs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get loadWithBaseUrl => $composableBuilder(
    column: $table.loadWithBaseUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get injectJs => $composableBuilder(
    column: $table.injectJs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preloadJs => $composableBuilder(
    column: $table.preloadJs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startHtml => $composableBuilder(
    column: $table.startHtml,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startStyle => $composableBuilder(
    column: $table.startStyle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startJs => $composableBuilder(
    column: $table.startJs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get showWebLog => $composableBuilder(
    column: $table.showWebLog,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<BigInt> get lastUpdateTime => $composableBuilder(
    column: $table.lastUpdateTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get customOrder => $composableBuilder(
    column: $table.customOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get preload => $composableBuilder(
    column: $table.preload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cacheFirst => $composableBuilder(
    column: $table.cacheFirst,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get searchUrl => $composableBuilder(
    column: $table.searchUrl,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RssSourcesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RssSourcesTable> {
  $$RssSourcesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  GeneratedColumn<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceIcon => $composableBuilder(
    column: $table.sourceIcon,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceGroup => $composableBuilder(
    column: $table.sourceGroup,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceComment => $composableBuilder(
    column: $table.sourceComment,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<bool, int> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<String> get variableComment => $composableBuilder(
    column: $table.variableComment,
    builder: (column) => column,
  );

  GeneratedColumn<String> get jsLib =>
      $composableBuilder(column: $table.jsLib, builder: (column) => column);

  GeneratedColumnWithTypeConverter<bool, int> get enabledCookieJar =>
      $composableBuilder(
        column: $table.enabledCookieJar,
        builder: (column) => column,
      );

  GeneratedColumn<String> get concurrentRate => $composableBuilder(
    column: $table.concurrentRate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get header =>
      $composableBuilder(column: $table.header, builder: (column) => column);

  GeneratedColumn<String> get loginUrl =>
      $composableBuilder(column: $table.loginUrl, builder: (column) => column);

  GeneratedColumn<String> get loginUi =>
      $composableBuilder(column: $table.loginUi, builder: (column) => column);

  GeneratedColumn<String> get loginCheckJs => $composableBuilder(
    column: $table.loginCheckJs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get coverDecodeJs => $composableBuilder(
    column: $table.coverDecodeJs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sortUrl =>
      $composableBuilder(column: $table.sortUrl, builder: (column) => column);

  GeneratedColumnWithTypeConverter<bool, int> get singleUrl =>
      $composableBuilder(column: $table.singleUrl, builder: (column) => column);

  GeneratedColumn<int> get articleStyle => $composableBuilder(
    column: $table.articleStyle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ruleArticles => $composableBuilder(
    column: $table.ruleArticles,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ruleNextPage => $composableBuilder(
    column: $table.ruleNextPage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ruleTitle =>
      $composableBuilder(column: $table.ruleTitle, builder: (column) => column);

  GeneratedColumn<String> get rulePubDate => $composableBuilder(
    column: $table.rulePubDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ruleDescription => $composableBuilder(
    column: $table.ruleDescription,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ruleImage =>
      $composableBuilder(column: $table.ruleImage, builder: (column) => column);

  GeneratedColumn<String> get ruleLink =>
      $composableBuilder(column: $table.ruleLink, builder: (column) => column);

  GeneratedColumn<String> get ruleContent => $composableBuilder(
    column: $table.ruleContent,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contentWhitelist => $composableBuilder(
    column: $table.contentWhitelist,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contentBlacklist => $composableBuilder(
    column: $table.contentBlacklist,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shouldOverrideUrlLoading => $composableBuilder(
    column: $table.shouldOverrideUrlLoading,
    builder: (column) => column,
  );

  GeneratedColumn<String> get style =>
      $composableBuilder(column: $table.style, builder: (column) => column);

  GeneratedColumnWithTypeConverter<bool, int> get enableJs =>
      $composableBuilder(column: $table.enableJs, builder: (column) => column);

  GeneratedColumnWithTypeConverter<bool, int> get loadWithBaseUrl =>
      $composableBuilder(
        column: $table.loadWithBaseUrl,
        builder: (column) => column,
      );

  GeneratedColumn<String> get injectJs =>
      $composableBuilder(column: $table.injectJs, builder: (column) => column);

  GeneratedColumn<String> get preloadJs =>
      $composableBuilder(column: $table.preloadJs, builder: (column) => column);

  GeneratedColumn<String> get startHtml =>
      $composableBuilder(column: $table.startHtml, builder: (column) => column);

  GeneratedColumn<String> get startStyle => $composableBuilder(
    column: $table.startStyle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startJs =>
      $composableBuilder(column: $table.startJs, builder: (column) => column);

  GeneratedColumnWithTypeConverter<bool, int> get showWebLog =>
      $composableBuilder(
        column: $table.showWebLog,
        builder: (column) => column,
      );

  GeneratedColumn<BigInt> get lastUpdateTime => $composableBuilder(
    column: $table.lastUpdateTime,
    builder: (column) => column,
  );

  GeneratedColumn<int> get customOrder => $composableBuilder(
    column: $table.customOrder,
    builder: (column) => column,
  );

  GeneratedColumn<int> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumnWithTypeConverter<bool, int> get preload =>
      $composableBuilder(column: $table.preload, builder: (column) => column);

  GeneratedColumnWithTypeConverter<bool, int> get cacheFirst =>
      $composableBuilder(
        column: $table.cacheFirst,
        builder: (column) => column,
      );

  GeneratedColumn<String> get searchUrl =>
      $composableBuilder(column: $table.searchUrl, builder: (column) => column);
}

class $$RssSourcesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RssSourcesTable,
          RssSource,
          $$RssSourcesTableFilterComposer,
          $$RssSourcesTableOrderingComposer,
          $$RssSourcesTableAnnotationComposer,
          $$RssSourcesTableCreateCompanionBuilder,
          $$RssSourcesTableUpdateCompanionBuilder,
          (
            RssSource,
            BaseReferences<_$AppDatabase, $RssSourcesTable, RssSource>,
          ),
          RssSource,
          PrefetchHooks Function()
        > {
  $$RssSourcesTableTableManager(_$AppDatabase db, $RssSourcesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RssSourcesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RssSourcesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RssSourcesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sourceUrl = const Value.absent(),
                Value<String> sourceName = const Value.absent(),
                Value<String> sourceIcon = const Value.absent(),
                Value<String?> sourceGroup = const Value.absent(),
                Value<String?> sourceComment = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<String?> variableComment = const Value.absent(),
                Value<String?> jsLib = const Value.absent(),
                Value<bool> enabledCookieJar = const Value.absent(),
                Value<String?> concurrentRate = const Value.absent(),
                Value<String?> header = const Value.absent(),
                Value<String?> loginUrl = const Value.absent(),
                Value<String?> loginUi = const Value.absent(),
                Value<String?> loginCheckJs = const Value.absent(),
                Value<String?> coverDecodeJs = const Value.absent(),
                Value<String?> sortUrl = const Value.absent(),
                Value<bool> singleUrl = const Value.absent(),
                Value<int> articleStyle = const Value.absent(),
                Value<String?> ruleArticles = const Value.absent(),
                Value<String?> ruleNextPage = const Value.absent(),
                Value<String?> ruleTitle = const Value.absent(),
                Value<String?> rulePubDate = const Value.absent(),
                Value<String?> ruleDescription = const Value.absent(),
                Value<String?> ruleImage = const Value.absent(),
                Value<String?> ruleLink = const Value.absent(),
                Value<String?> ruleContent = const Value.absent(),
                Value<String?> contentWhitelist = const Value.absent(),
                Value<String?> contentBlacklist = const Value.absent(),
                Value<String?> shouldOverrideUrlLoading = const Value.absent(),
                Value<String?> style = const Value.absent(),
                Value<bool> enableJs = const Value.absent(),
                Value<bool> loadWithBaseUrl = const Value.absent(),
                Value<String?> injectJs = const Value.absent(),
                Value<String?> preloadJs = const Value.absent(),
                Value<String?> startHtml = const Value.absent(),
                Value<String?> startStyle = const Value.absent(),
                Value<String?> startJs = const Value.absent(),
                Value<bool> showWebLog = const Value.absent(),
                Value<BigInt> lastUpdateTime = const Value.absent(),
                Value<int> customOrder = const Value.absent(),
                Value<int> type = const Value.absent(),
                Value<bool> preload = const Value.absent(),
                Value<bool> cacheFirst = const Value.absent(),
                Value<String?> searchUrl = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RssSourcesCompanion(
                sourceUrl: sourceUrl,
                sourceName: sourceName,
                sourceIcon: sourceIcon,
                sourceGroup: sourceGroup,
                sourceComment: sourceComment,
                enabled: enabled,
                variableComment: variableComment,
                jsLib: jsLib,
                enabledCookieJar: enabledCookieJar,
                concurrentRate: concurrentRate,
                header: header,
                loginUrl: loginUrl,
                loginUi: loginUi,
                loginCheckJs: loginCheckJs,
                coverDecodeJs: coverDecodeJs,
                sortUrl: sortUrl,
                singleUrl: singleUrl,
                articleStyle: articleStyle,
                ruleArticles: ruleArticles,
                ruleNextPage: ruleNextPage,
                ruleTitle: ruleTitle,
                rulePubDate: rulePubDate,
                ruleDescription: ruleDescription,
                ruleImage: ruleImage,
                ruleLink: ruleLink,
                ruleContent: ruleContent,
                contentWhitelist: contentWhitelist,
                contentBlacklist: contentBlacklist,
                shouldOverrideUrlLoading: shouldOverrideUrlLoading,
                style: style,
                enableJs: enableJs,
                loadWithBaseUrl: loadWithBaseUrl,
                injectJs: injectJs,
                preloadJs: preloadJs,
                startHtml: startHtml,
                startStyle: startStyle,
                startJs: startJs,
                showWebLog: showWebLog,
                lastUpdateTime: lastUpdateTime,
                customOrder: customOrder,
                type: type,
                preload: preload,
                cacheFirst: cacheFirst,
                searchUrl: searchUrl,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sourceUrl,
                Value<String> sourceName = const Value.absent(),
                Value<String> sourceIcon = const Value.absent(),
                Value<String?> sourceGroup = const Value.absent(),
                Value<String?> sourceComment = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<String?> variableComment = const Value.absent(),
                Value<String?> jsLib = const Value.absent(),
                Value<bool> enabledCookieJar = const Value.absent(),
                Value<String?> concurrentRate = const Value.absent(),
                Value<String?> header = const Value.absent(),
                Value<String?> loginUrl = const Value.absent(),
                Value<String?> loginUi = const Value.absent(),
                Value<String?> loginCheckJs = const Value.absent(),
                Value<String?> coverDecodeJs = const Value.absent(),
                Value<String?> sortUrl = const Value.absent(),
                Value<bool> singleUrl = const Value.absent(),
                Value<int> articleStyle = const Value.absent(),
                Value<String?> ruleArticles = const Value.absent(),
                Value<String?> ruleNextPage = const Value.absent(),
                Value<String?> ruleTitle = const Value.absent(),
                Value<String?> rulePubDate = const Value.absent(),
                Value<String?> ruleDescription = const Value.absent(),
                Value<String?> ruleImage = const Value.absent(),
                Value<String?> ruleLink = const Value.absent(),
                Value<String?> ruleContent = const Value.absent(),
                Value<String?> contentWhitelist = const Value.absent(),
                Value<String?> contentBlacklist = const Value.absent(),
                Value<String?> shouldOverrideUrlLoading = const Value.absent(),
                Value<String?> style = const Value.absent(),
                Value<bool> enableJs = const Value.absent(),
                Value<bool> loadWithBaseUrl = const Value.absent(),
                Value<String?> injectJs = const Value.absent(),
                Value<String?> preloadJs = const Value.absent(),
                Value<String?> startHtml = const Value.absent(),
                Value<String?> startStyle = const Value.absent(),
                Value<String?> startJs = const Value.absent(),
                Value<bool> showWebLog = const Value.absent(),
                Value<BigInt> lastUpdateTime = const Value.absent(),
                Value<int> customOrder = const Value.absent(),
                Value<int> type = const Value.absent(),
                Value<bool> preload = const Value.absent(),
                Value<bool> cacheFirst = const Value.absent(),
                Value<String?> searchUrl = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RssSourcesCompanion.insert(
                sourceUrl: sourceUrl,
                sourceName: sourceName,
                sourceIcon: sourceIcon,
                sourceGroup: sourceGroup,
                sourceComment: sourceComment,
                enabled: enabled,
                variableComment: variableComment,
                jsLib: jsLib,
                enabledCookieJar: enabledCookieJar,
                concurrentRate: concurrentRate,
                header: header,
                loginUrl: loginUrl,
                loginUi: loginUi,
                loginCheckJs: loginCheckJs,
                coverDecodeJs: coverDecodeJs,
                sortUrl: sortUrl,
                singleUrl: singleUrl,
                articleStyle: articleStyle,
                ruleArticles: ruleArticles,
                ruleNextPage: ruleNextPage,
                ruleTitle: ruleTitle,
                rulePubDate: rulePubDate,
                ruleDescription: ruleDescription,
                ruleImage: ruleImage,
                ruleLink: ruleLink,
                ruleContent: ruleContent,
                contentWhitelist: contentWhitelist,
                contentBlacklist: contentBlacklist,
                shouldOverrideUrlLoading: shouldOverrideUrlLoading,
                style: style,
                enableJs: enableJs,
                loadWithBaseUrl: loadWithBaseUrl,
                injectJs: injectJs,
                preloadJs: preloadJs,
                startHtml: startHtml,
                startStyle: startStyle,
                startJs: startJs,
                showWebLog: showWebLog,
                lastUpdateTime: lastUpdateTime,
                customOrder: customOrder,
                type: type,
                preload: preload,
                cacheFirst: cacheFirst,
                searchUrl: searchUrl,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RssSourcesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RssSourcesTable,
      RssSource,
      $$RssSourcesTableFilterComposer,
      $$RssSourcesTableOrderingComposer,
      $$RssSourcesTableAnnotationComposer,
      $$RssSourcesTableCreateCompanionBuilder,
      $$RssSourcesTableUpdateCompanionBuilder,
      (RssSource, BaseReferences<_$AppDatabase, $RssSourcesTable, RssSource>),
      RssSource,
      PrefetchHooks Function()
    >;
typedef $$RssStarsTableCreateCompanionBuilder =
    RssStarsCompanion Function({
      required String origin,
      required String link,
      Value<String> sort,
      Value<String> title,
      required BigInt starTime,
      Value<String?> pubDate,
      Value<String?> description,
      Value<String?> content,
      Value<String?> image,
      Value<String> group,
      Value<String?> variable,
      Value<int> type,
      Value<int> durPos,
      Value<int> rowid,
    });
typedef $$RssStarsTableUpdateCompanionBuilder =
    RssStarsCompanion Function({
      Value<String> origin,
      Value<String> link,
      Value<String> sort,
      Value<String> title,
      Value<BigInt> starTime,
      Value<String?> pubDate,
      Value<String?> description,
      Value<String?> content,
      Value<String?> image,
      Value<String> group,
      Value<String?> variable,
      Value<int> type,
      Value<int> durPos,
      Value<int> rowid,
    });

class $$RssStarsTableFilterComposer
    extends Composer<_$AppDatabase, $RssStarsTable> {
  $$RssStarsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get link => $composableBuilder(
    column: $table.link,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<BigInt> get starTime => $composableBuilder(
    column: $table.starTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pubDate => $composableBuilder(
    column: $table.pubDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get group => $composableBuilder(
    column: $table.group,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get variable => $composableBuilder(
    column: $table.variable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durPos => $composableBuilder(
    column: $table.durPos,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RssStarsTableOrderingComposer
    extends Composer<_$AppDatabase, $RssStarsTable> {
  $$RssStarsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get link => $composableBuilder(
    column: $table.link,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<BigInt> get starTime => $composableBuilder(
    column: $table.starTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pubDate => $composableBuilder(
    column: $table.pubDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get group => $composableBuilder(
    column: $table.group,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variable => $composableBuilder(
    column: $table.variable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durPos => $composableBuilder(
    column: $table.durPos,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RssStarsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RssStarsTable> {
  $$RssStarsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get link =>
      $composableBuilder(column: $table.link, builder: (column) => column);

  GeneratedColumn<String> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<BigInt> get starTime =>
      $composableBuilder(column: $table.starTime, builder: (column) => column);

  GeneratedColumn<String> get pubDate =>
      $composableBuilder(column: $table.pubDate, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get image =>
      $composableBuilder(column: $table.image, builder: (column) => column);

  GeneratedColumn<String> get group =>
      $composableBuilder(column: $table.group, builder: (column) => column);

  GeneratedColumn<String> get variable =>
      $composableBuilder(column: $table.variable, builder: (column) => column);

  GeneratedColumn<int> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get durPos =>
      $composableBuilder(column: $table.durPos, builder: (column) => column);
}

class $$RssStarsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RssStarsTable,
          RssStar,
          $$RssStarsTableFilterComposer,
          $$RssStarsTableOrderingComposer,
          $$RssStarsTableAnnotationComposer,
          $$RssStarsTableCreateCompanionBuilder,
          $$RssStarsTableUpdateCompanionBuilder,
          (RssStar, BaseReferences<_$AppDatabase, $RssStarsTable, RssStar>),
          RssStar,
          PrefetchHooks Function()
        > {
  $$RssStarsTableTableManager(_$AppDatabase db, $RssStarsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RssStarsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RssStarsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RssStarsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> origin = const Value.absent(),
                Value<String> link = const Value.absent(),
                Value<String> sort = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<BigInt> starTime = const Value.absent(),
                Value<String?> pubDate = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> content = const Value.absent(),
                Value<String?> image = const Value.absent(),
                Value<String> group = const Value.absent(),
                Value<String?> variable = const Value.absent(),
                Value<int> type = const Value.absent(),
                Value<int> durPos = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RssStarsCompanion(
                origin: origin,
                link: link,
                sort: sort,
                title: title,
                starTime: starTime,
                pubDate: pubDate,
                description: description,
                content: content,
                image: image,
                group: group,
                variable: variable,
                type: type,
                durPos: durPos,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String origin,
                required String link,
                Value<String> sort = const Value.absent(),
                Value<String> title = const Value.absent(),
                required BigInt starTime,
                Value<String?> pubDate = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> content = const Value.absent(),
                Value<String?> image = const Value.absent(),
                Value<String> group = const Value.absent(),
                Value<String?> variable = const Value.absent(),
                Value<int> type = const Value.absent(),
                Value<int> durPos = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RssStarsCompanion.insert(
                origin: origin,
                link: link,
                sort: sort,
                title: title,
                starTime: starTime,
                pubDate: pubDate,
                description: description,
                content: content,
                image: image,
                group: group,
                variable: variable,
                type: type,
                durPos: durPos,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RssStarsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RssStarsTable,
      RssStar,
      $$RssStarsTableFilterComposer,
      $$RssStarsTableOrderingComposer,
      $$RssStarsTableAnnotationComposer,
      $$RssStarsTableCreateCompanionBuilder,
      $$RssStarsTableUpdateCompanionBuilder,
      (RssStar, BaseReferences<_$AppDatabase, $RssStarsTable, RssStar>),
      RssStar,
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
  $$ReplaceRulesTableTableManager get replaceRules =>
      $$ReplaceRulesTableTableManager(_db, _db.replaceRules);
  $$CookiesTableTableManager get cookies =>
      $$CookiesTableTableManager(_db, _db.cookies);
  $$CacheEntriesTableTableManager get cacheEntries =>
      $$CacheEntriesTableTableManager(_db, _db.cacheEntries);
  $$TxtTocRulesTableTableManager get txtTocRules =>
      $$TxtTocRulesTableTableManager(_db, _db.txtTocRules);
  $$SearchBooksTableTableManager get searchBooks =>
      $$SearchBooksTableTableManager(_db, _db.searchBooks);
  $$ReadRecordsTableTableManager get readRecords =>
      $$ReadRecordsTableTableManager(_db, _db.readRecords);
  $$HttpTTSTableTableManager get httpTTS =>
      $$HttpTTSTableTableManager(_db, _db.httpTTS);
  $$ServersTableTableManager get servers =>
      $$ServersTableTableManager(_db, _db.servers);
  $$DictRulesTableTableManager get dictRules =>
      $$DictRulesTableTableManager(_db, _db.dictRules);
  $$KeyboardAssistsTableTableManager get keyboardAssists =>
      $$KeyboardAssistsTableTableManager(_db, _db.keyboardAssists);
  $$RuleSubsTableTableManager get ruleSubs =>
      $$RuleSubsTableTableManager(_db, _db.ruleSubs);
  $$RssArticlesTableTableManager get rssArticles =>
      $$RssArticlesTableTableManager(_db, _db.rssArticles);
  $$RssReadRecordsTableTableManager get rssReadRecords =>
      $$RssReadRecordsTableTableManager(_db, _db.rssReadRecords);
  $$RssSourcesTableTableManager get rssSources =>
      $$RssSourcesTableTableManager(_db, _db.rssSources);
  $$RssStarsTableTableManager get rssStars =>
      $$RssStarsTableTableManager(_db, _db.rssStars);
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
