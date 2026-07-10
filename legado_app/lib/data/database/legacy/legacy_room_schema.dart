/// Legacy Room v89 schema definition.
///
/// Pure-Dart metadata describing the original Android Room v89 database
/// schema (`legado.db`, version 89). Used by C8 (schema diff) and C9
/// (LegacyDbImporter) to map legacy tables/columns to Flutter drift.
///
/// Source of truth: `app/src/main/java/io/legado/app/data/AppDatabase.kt`
/// (@Database version=89, entities=[...], views=[BookSourcePart]) and the
/// individual `@Entity` / `@DatabaseView` definitions under
/// `app/src/main/java/io/legado/app/data/entities/`.
///
/// This file does NOT read any real database file, does NOT implement the
/// importer, and does NOT modify the Flutter drift schema or its
/// schemaVersion.
library;

import 'legacy_room_column.dart';
import 'legacy_room_table.dart';

/// The Room schema version of the legacy Android database.
///
/// This is a constant describing the *legacy* schema; it is NOT the Flutter
/// drift schemaVersion. The Flutter drift schemaVersion stays at its current
/// value (see `DatabaseConstants.currentSchemaVersion`).
const int legacyRoomSchemaVersion = 89;

/// The legacy database file name as used by the Android app.
const String legacyRoomDatabaseFileName = 'legado.db';

/// The complete legacy Room v89 schema (tables + views).
///
/// Order follows the `entities` array in `AppDatabase.kt` followed by the
/// single `views` entry (`BookSourcePart`).
final List<LegacyRoomTable> legacyRoomSchema = <LegacyRoomTable>[
  // 1. books
  const LegacyRoomTable(
    name: 'books',
    kind: LegacyRelationKind.table,
    scope: LegacyTableScope.inScope,
    flutterTable: 'books',
    columns: <LegacyRoomColumn>[
      LegacyRoomColumn(
        name: 'bookUrl',
        type: LegacyColumnType.text,
        primaryKey: true,
        notNull: true,
        defaultValue: "''",
        flutterColumn: 'book_url',
      ),
      LegacyRoomColumn(
        name: 'tocUrl',
        type: LegacyColumnType.text,
        notNull: true,
        defaultValue: "''",
        flutterColumn: 'toc_url',
      ),
      LegacyRoomColumn(
        name: 'origin',
        type: LegacyColumnType.text,
        notNull: true,
        defaultValue: "'local'",
        flutterColumn: 'origin',
      ),
      LegacyRoomColumn(
        name: 'originName',
        type: LegacyColumnType.text,
        notNull: true,
        defaultValue: "''",
        flutterColumn: 'origin_name',
      ),
      LegacyRoomColumn(
        name: 'name',
        type: LegacyColumnType.text,
        notNull: true,
        defaultValue: "''",
        flutterColumn: 'name',
      ),
      LegacyRoomColumn(
        name: 'author',
        type: LegacyColumnType.text,
        notNull: true,
        defaultValue: "''",
        flutterColumn: 'author',
      ),
      LegacyRoomColumn(
        name: 'kind',
        type: LegacyColumnType.text,
        flutterColumn: 'kind',
      ),
      LegacyRoomColumn(
        name: 'customTag',
        type: LegacyColumnType.text,
        flutterColumn: 'kind',
        note: 'merged into Flutter kind column as custom tag overlay',
      ),
      LegacyRoomColumn(
        name: 'coverUrl',
        type: LegacyColumnType.text,
        flutterColumn: 'cover_url',
      ),
      LegacyRoomColumn(
        name: 'customCoverUrl',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note: 'custom cover overlay; C8/C9 will decide storage strategy',
      ),
      LegacyRoomColumn(
        name: 'intro',
        type: LegacyColumnType.text,
        flutterColumn: 'intro',
      ),
      LegacyRoomColumn(
        name: 'customIntro',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note: 'custom intro overlay; C8/C9 will decide storage strategy',
      ),
      LegacyRoomColumn(
        name: 'charset',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note: 'local book charset; C8/C9 will decide storage strategy',
      ),
      LegacyRoomColumn(
        name: 'type',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        flutterColumn: 'type',
        note: 'BookSourceType enum; audio/image/video values kept for compat',
      ),
      LegacyRoomColumn(
        name: 'group',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        flutterColumn: 'group_id',
        note: 'Long bit-flag group; Flutter stores as group_id + members',
      ),
      LegacyRoomColumn(
        name: 'latestChapterTitle',
        type: LegacyColumnType.text,
        flutterColumn: 'latest_chapter_title',
      ),
      LegacyRoomColumn(
        name: 'latestChapterTime',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        flutterColumn: 'latest_chapter_time',
      ),
      LegacyRoomColumn(
        name: 'lastCheckTime',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        flutterColumn: 'last_check_time',
      ),
      LegacyRoomColumn(
        name: 'lastCheckCount',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note: 'update check count; Flutter schema does not store this column',
      ),
      LegacyRoomColumn(
        name: 'totalChapterNum',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        flutterColumn: 'total_chapter_num',
      ),
      LegacyRoomColumn(
        name: 'durChapterTitle',
        type: LegacyColumnType.text,
        flutterColumn: 'dur_chapter_title',
      ),
      LegacyRoomColumn(
        name: 'durChapterIndex',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        flutterColumn: 'dur_chapter_index',
      ),
      LegacyRoomColumn(
        name: 'durVolumeIndex',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note: 'volume index; Flutter schema does not store this column',
      ),
      LegacyRoomColumn(
        name: 'chapterInVolumeIndex',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note: 'in-volume index; Flutter schema does not store this column',
      ),
      LegacyRoomColumn(
        name: 'durChapterPos',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        flutterColumn: 'dur_chapter_pos',
      ),
      LegacyRoomColumn(
        name: 'durChapterTime',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        flutterColumn: 'last_read_time',
        note: 'mapped to Flutter last_read_time (durChapterTime semantics)',
      ),
      LegacyRoomColumn(
        name: 'wordCount',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note: 'Flutter books table currently has no wordCount column',
      ),
      LegacyRoomColumn(
        name: 'canUpdate',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '1',
        flutterColumn: 'can_update',
      ),
      LegacyRoomColumn(
        name: 'order',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        flutterColumn: 'book_order',
      ),
      LegacyRoomColumn(
        name: 'originOrder',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note: 'origin order; Flutter schema does not store this column',
      ),
      LegacyRoomColumn(
        name: 'variable',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note: 'book variable JSON; Flutter schema does not store this column',
      ),
      LegacyRoomColumn(
        name: 'readConfig',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note: 'ReadConfig JSON; Flutter schema does not store this column yet',
      ),
      LegacyRoomColumn(
        name: 'syncTime',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note: 'sync time; Flutter schema does not store this column',
      ),
    ],
  ),

  // 2. book_groups
  const LegacyRoomTable(
    name: 'book_groups',
    kind: LegacyRelationKind.table,
    scope: LegacyTableScope.inScope,
    flutterTable: 'book_groups',
    columns: <LegacyRoomColumn>[
      LegacyRoomColumn(
        name: 'groupId',
        type: LegacyColumnType.integer,
        primaryKey: true,
        notNull: true,
        flutterColumn: 'id',
        note: 'renamed to id in Flutter; Long -> Int64',
      ),
      LegacyRoomColumn(
        name: 'groupName',
        type: LegacyColumnType.text,
        notNull: true,
        flutterColumn: 'name',
      ),
      LegacyRoomColumn(
        name: 'cover',
        type: LegacyColumnType.text,
        flutterColumn: 'cover',
      ),
      LegacyRoomColumn(
        name: 'order',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        flutterColumn: 'group_order',
      ),
      LegacyRoomColumn(
        name: 'enableRefresh',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '1',
        flutterColumn: 'enable_refresh',
      ),
      LegacyRoomColumn(
        name: 'show',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '1',
        flutterColumn: 'show',
      ),
      LegacyRoomColumn(
        name: 'bookSort',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '-1',
        flutterColumn: 'book_sort',
      ),
      LegacyRoomColumn(
        name: 'onlyUpdateRead',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        flutterColumn: 'only_update_read',
      ),
    ],
  ),

  // 3. book_sources
  const LegacyRoomTable(
    name: 'book_sources',
    kind: LegacyRelationKind.table,
    scope: LegacyTableScope.inScope,
    flutterTable: 'book_sources',
    columns: <LegacyRoomColumn>[
      LegacyRoomColumn(
        name: 'bookSourceUrl',
        type: LegacyColumnType.text,
        primaryKey: true,
        notNull: true,
        flutterColumn: 'source_url',
      ),
      LegacyRoomColumn(
        name: 'bookSourceName',
        type: LegacyColumnType.text,
        notNull: true,
        flutterColumn: 'name',
      ),
      LegacyRoomColumn(
        name: 'bookSourceGroup',
        type: LegacyColumnType.text,
        flutterColumn: 'source_group',
      ),
      LegacyRoomColumn(
        name: 'bookSourceType',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        flutterColumn: 'source_type',
        note: 'BookSourceType enum; audio/image/video kept for compat',
      ),
      LegacyRoomColumn(
        name: 'bookUrlPattern',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note: 'url pattern; Flutter schema does not store this column',
      ),
      LegacyRoomColumn(
        name: 'customOrder',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        flutterColumn: 'custom_order',
      ),
      LegacyRoomColumn(
        name: 'enabled',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '1',
        flutterColumn: 'enabled',
      ),
      LegacyRoomColumn(
        name: 'enabledExplore',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '1',
        flutterColumn: 'enabled_explore',
      ),
      LegacyRoomColumn(
        name: 'jsLib',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note: 'js lib; Flutter schema does not store this column',
      ),
      LegacyRoomColumn(
        name: 'enabledCookieJar',
        type: LegacyColumnType.integer,
        defaultValue: '0',
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note: 'Flutter schema does not store this column',
      ),
      LegacyRoomColumn(
        name: 'concurrentRate',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note: 'Flutter schema does not store this column',
      ),
      LegacyRoomColumn(
        name: 'header',
        type: LegacyColumnType.text,
        flutterColumn: 'header',
      ),
      LegacyRoomColumn(
        name: 'loginUrl',
        type: LegacyColumnType.text,
        flutterColumn: 'login_url',
      ),
      LegacyRoomColumn(
        name: 'loginUi',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note: 'login UI JSON; Flutter schema does not store this column',
      ),
      LegacyRoomColumn(
        name: 'loginCheckJs',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note: 'Flutter schema does not store this column',
      ),
      LegacyRoomColumn(
        name: 'coverDecodeJs',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note: 'Flutter schema does not store this column',
      ),
      LegacyRoomColumn(
        name: 'bookSourceComment',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note: 'comment; Flutter schema does not store this column',
      ),
      LegacyRoomColumn(
        name: 'variableComment',
        type: LegacyColumnType.text,
        flutterColumn: 'variable_comment',
      ),
      LegacyRoomColumn(
        name: 'lastUpdateTime',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        flutterColumn: 'last_update_time',
      ),
      LegacyRoomColumn(
        name: 'respondTime',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '180000',
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note: 'respond time; Flutter schema does not store this column',
      ),
      LegacyRoomColumn(
        name: 'weight',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note: 'weight; Flutter schema does not store this column',
      ),
      LegacyRoomColumn(
        name: 'exploreUrl',
        type: LegacyColumnType.text,
        flutterColumn: 'explore_url',
      ),
      LegacyRoomColumn(
        name: 'exploreScreen',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note: 'explore screen rules; Flutter schema does not store this column',
      ),
      LegacyRoomColumn(
        name: 'ruleExplore',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note: 'ExploreRule JSON; Flutter schema does not store this column yet',
      ),
      LegacyRoomColumn(
        name: 'searchUrl',
        type: LegacyColumnType.text,
        flutterColumn: 'search_url',
      ),
      LegacyRoomColumn(
        name: 'ruleSearch',
        type: LegacyColumnType.text,
        flutterColumn: 'rule_search',
      ),
      LegacyRoomColumn(
        name: 'ruleBookInfo',
        type: LegacyColumnType.text,
        flutterColumn: 'rule_book_info',
      ),
      LegacyRoomColumn(
        name: 'ruleToc',
        type: LegacyColumnType.text,
        flutterColumn: 'rule_toc',
      ),
      LegacyRoomColumn(
        name: 'ruleContent',
        type: LegacyColumnType.text,
        flutterColumn: 'rule_content',
      ),
      LegacyRoomColumn(
        name: 'ruleReview',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
        note: 'ReviewRule; segment review is out of MVP scope',
      ),
      LegacyRoomColumn(
        name: 'eventListener',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note: 'event listener flag; Flutter schema does not store this column',
      ),
      LegacyRoomColumn(
        name: 'customButton',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note: 'custom button flag; Flutter schema does not store this column',
      ),
    ],
  ),

  // 4. chapters (BookChapter)
  const LegacyRoomTable(
    name: 'chapters',
    kind: LegacyRelationKind.table,
    scope: LegacyTableScope.inScope,
    flutterTable: 'book_chapters',
    note: 'renamed to book_chapters in Flutter',
    columns: <LegacyRoomColumn>[
      LegacyRoomColumn(
        name: 'url',
        type: LegacyColumnType.text,
        primaryKey: true,
        notNull: true,
        flutterColumn: 'chapter_url',
      ),
      LegacyRoomColumn(
        name: 'bookUrl',
        type: LegacyColumnType.text,
        primaryKey: true,
        notNull: true,
        flutterColumn: 'book_url',
        note: 'FK -> books(book_url) ON DELETE CASCADE',
      ),
      LegacyRoomColumn(
        name: 'title',
        type: LegacyColumnType.text,
        notNull: true,
        flutterColumn: 'title',
      ),
      LegacyRoomColumn(
        name: 'isVolume',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        flutterColumn: 'is_volume',
      ),
      LegacyRoomColumn(
        name: 'baseUrl',
        type: LegacyColumnType.text,
        notNull: true,
        defaultValue: "''",
        flutterColumn: 'base_url',
      ),
      LegacyRoomColumn(
        name: 'index',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        flutterColumn: 'chapter_index',
      ),
      LegacyRoomColumn(
        name: 'isVip',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        flutterColumn: 'is_vip',
      ),
      LegacyRoomColumn(
        name: 'isPay',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        flutterColumn: 'is_pay',
      ),
      LegacyRoomColumn(
        name: 'resourceUrl',
        type: LegacyColumnType.text,
        flutterColumn: 'resource_url',
        note: 'audio real URL; kept for compat, UI does not use',
      ),
      LegacyRoomColumn(
        name: 'tag',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note: 'chapter tag; Flutter schema does not store this column',
      ),
      LegacyRoomColumn(
        name: 'wordCount',
        type: LegacyColumnType.text,
        flutterColumn: 'word_count',
      ),
      LegacyRoomColumn(
        name: 'start',
        type: LegacyColumnType.integer,
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note:
            'chapter start position; Flutter schema does not store this column',
      ),
      LegacyRoomColumn(
        name: 'end',
        type: LegacyColumnType.integer,
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note: 'chapter end position; Flutter schema does not store this column',
      ),
      LegacyRoomColumn(
        name: 'startFragmentId',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note: 'EPUB fragment id; Flutter schema does not store this column',
      ),
      LegacyRoomColumn(
        name: 'endFragmentId',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note: 'EPUB fragment id; Flutter schema does not store this column',
      ),
      LegacyRoomColumn(
        name: 'variable',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note:
            'chapter variable JSON; Flutter schema does not store this column',
      ),
      LegacyRoomColumn(
        name: 'imgUrl',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
        note: 'manga/image cover or video poster; out-of-scope',
      ),
    ],
  ),

  // 5. replace_rules
  const LegacyRoomTable(
    name: 'replace_rules',
    kind: LegacyRelationKind.table,
    scope: LegacyTableScope.inScope,
    flutterTable: 'replace_rules',
    columns: <LegacyRoomColumn>[
      LegacyRoomColumn(
        name: 'id',
        type: LegacyColumnType.integer,
        primaryKey: true,
        notNull: true,
        flutterColumn: 'id',
        note: 'autoGenerate in Room; Flutter uses autoIncrement',
      ),
      LegacyRoomColumn(
        name: 'name',
        type: LegacyColumnType.text,
        notNull: true,
        defaultValue: "''",
        flutterColumn: 'name',
      ),
      LegacyRoomColumn(
        name: 'group',
        type: LegacyColumnType.text,
        flutterColumn: 'group',
      ),
      LegacyRoomColumn(
        name: 'pattern',
        type: LegacyColumnType.text,
        notNull: true,
        defaultValue: "''",
        flutterColumn: 'pattern',
      ),
      LegacyRoomColumn(
        name: 'replacement',
        type: LegacyColumnType.text,
        notNull: true,
        defaultValue: "''",
        flutterColumn: 'replacement',
      ),
      LegacyRoomColumn(
        name: 'scope',
        type: LegacyColumnType.text,
        flutterColumn: 'scope',
      ),
      LegacyRoomColumn(
        name: 'scopeTitle',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        flutterColumn: 'scope_title',
      ),
      LegacyRoomColumn(
        name: 'scopeContent',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '1',
        flutterColumn: 'scope_content',
      ),
      LegacyRoomColumn(
        name: 'excludeScope',
        type: LegacyColumnType.text,
        flutterColumn: 'exclude_scope',
      ),
      LegacyRoomColumn(
        name: 'isEnabled',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '1',
        flutterColumn: 'enabled',
      ),
      LegacyRoomColumn(
        name: 'isRegex',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '1',
        flutterColumn: 'is_regex',
      ),
      LegacyRoomColumn(
        name: 'timeoutMillisecond',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '3000',
        flutterColumn: 'timeout_millisecond',
      ),
      LegacyRoomColumn(
        name: 'sortOrder',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        flutterColumn: 'sort_order',
      ),
    ],
  ),

  // 6. searchBooks
  const LegacyRoomTable(
    name: 'searchBooks',
    kind: LegacyRelationKind.table,
    scope: LegacyTableScope.inScope,
    flutterTable: 'searchBooks',
    note: 'FK -> book_sources(source_url) ON DELETE CASCADE',
    columns: <LegacyRoomColumn>[
      LegacyRoomColumn(
        name: 'bookUrl',
        type: LegacyColumnType.text,
        primaryKey: true,
        notNull: true,
        flutterColumn: 'book_url',
      ),
      LegacyRoomColumn(
        name: 'origin',
        type: LegacyColumnType.text,
        notNull: true,
        flutterColumn: 'origin',
        note: 'FK -> book_sources(source_url)',
      ),
      LegacyRoomColumn(
        name: 'originName',
        type: LegacyColumnType.text,
        notNull: true,
        defaultValue: "''",
        flutterColumn: 'origin_name',
      ),
      LegacyRoomColumn(
        name: 'type',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        flutterColumn: 'type',
      ),
      LegacyRoomColumn(
        name: 'name',
        type: LegacyColumnType.text,
        notNull: true,
        defaultValue: "''",
        flutterColumn: 'name',
      ),
      LegacyRoomColumn(
        name: 'author',
        type: LegacyColumnType.text,
        notNull: true,
        defaultValue: "''",
        flutterColumn: 'author',
      ),
      LegacyRoomColumn(
        name: 'kind',
        type: LegacyColumnType.text,
        flutterColumn: 'kind',
      ),
      LegacyRoomColumn(
        name: 'coverUrl',
        type: LegacyColumnType.text,
        flutterColumn: 'cover_url',
      ),
      LegacyRoomColumn(
        name: 'intro',
        type: LegacyColumnType.text,
        flutterColumn: 'intro',
      ),
      LegacyRoomColumn(
        name: 'wordCount',
        type: LegacyColumnType.text,
        flutterColumn: 'word_count',
      ),
      LegacyRoomColumn(
        name: 'latestChapterTitle',
        type: LegacyColumnType.text,
        flutterColumn: 'latest_chapter_title',
      ),
      LegacyRoomColumn(
        name: 'tocUrl',
        type: LegacyColumnType.text,
        notNull: true,
        defaultValue: "''",
        flutterColumn: 'toc_url',
      ),
      LegacyRoomColumn(
        name: 'time',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        flutterColumn: 'time',
      ),
      LegacyRoomColumn(
        name: 'variable',
        type: LegacyColumnType.text,
        flutterColumn: 'variable',
      ),
      LegacyRoomColumn(
        name: 'originOrder',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        flutterColumn: 'origin_order',
      ),
      LegacyRoomColumn(
        name: 'chapterWordCountText',
        type: LegacyColumnType.text,
        flutterColumn: 'chapter_word_count_text',
      ),
      LegacyRoomColumn(
        name: 'chapterWordCount',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '-1',
        flutterColumn: 'chapter_word_count',
      ),
      LegacyRoomColumn(
        name: 'respondTime',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '-1',
        flutterColumn: 'respond_time',
      ),
    ],
  ),

  // 7. search_keywords
  const LegacyRoomTable(
    name: 'search_keywords',
    kind: LegacyRelationKind.table,
    scope: LegacyTableScope.inScope,
    flutterTable: 'search_history',
    note: 'renamed to search_history in Flutter; word -> keyword',
    columns: <LegacyRoomColumn>[
      LegacyRoomColumn(
        name: 'word',
        type: LegacyColumnType.text,
        primaryKey: true,
        notNull: true,
        flutterColumn: 'keyword',
      ),
      LegacyRoomColumn(
        name: 'usage',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '1',
        flutterColumn: 'count',
      ),
      LegacyRoomColumn(
        name: 'lastUseTime',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        flutterColumn: 'last_search_time',
      ),
    ],
  ),

  // 8. cookies
  const LegacyRoomTable(
    name: 'cookies',
    kind: LegacyRelationKind.table,
    scope: LegacyTableScope.inScope,
    flutterTable: 'cookies',
    columns: <LegacyRoomColumn>[
      LegacyRoomColumn(
        name: 'url',
        type: LegacyColumnType.text,
        primaryKey: true,
        notNull: true,
        flutterColumn: 'url',
      ),
      LegacyRoomColumn(
        name: 'cookie',
        type: LegacyColumnType.text,
        notNull: true,
        defaultValue: "''",
        flutterColumn: 'cookie',
      ),
    ],
  ),

  // 9. rssSources (out-of-scope)
  const LegacyRoomTable(
    name: 'rssSources',
    kind: LegacyRelationKind.table,
    scope: LegacyTableScope.outOfScope,
    note: 'RSS; out-of-scope, not imported',
    columns: <LegacyRoomColumn>[
      LegacyRoomColumn(
        name: 'sourceUrl',
        type: LegacyColumnType.text,
        primaryKey: true,
        notNull: true,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'sourceName',
        type: LegacyColumnType.text,
        notNull: true,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'sourceIcon',
        type: LegacyColumnType.text,
        notNull: true,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'sourceGroup',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'sourceComment',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'enabled',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '1',
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'variableComment',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'jsLib',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'enabledCookieJar',
        type: LegacyColumnType.integer,
        defaultValue: '0',
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'concurrentRate',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'header',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'loginUrl',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'loginUi',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'loginCheckJs',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'coverDecodeJs',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'sortUrl',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'singleUrl',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'articleStyle',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'ruleArticles',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'ruleNextPage',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'ruleTitle',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'rulePubDate',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'ruleDescription',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'ruleImage',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'ruleLink',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
    ],
  ),

  // 10. bookmarks
  const LegacyRoomTable(
    name: 'bookmarks',
    kind: LegacyRelationKind.table,
    scope: LegacyTableScope.inScope,
    flutterTable: 'bookmarks',
    note:
        'Flutter schema restructured: time(PK) -> id(autoInc); bookName/bookAuthor -> bookUrl FK',
    columns: <LegacyRoomColumn>[
      LegacyRoomColumn(
        name: 'time',
        type: LegacyColumnType.integer,
        primaryKey: true,
        notNull: true,
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note: 'legacy PK; Flutter uses autoIncrement id, time -> created_at',
      ),
      LegacyRoomColumn(
        name: 'bookName',
        type: LegacyColumnType.text,
        notNull: true,
        defaultValue: "''",
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note: 'Flutter uses bookUrl FK instead of bookName',
      ),
      LegacyRoomColumn(
        name: 'bookAuthor',
        type: LegacyColumnType.text,
        notNull: true,
        defaultValue: "''",
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
        note: 'Flutter uses bookUrl FK instead of bookAuthor',
      ),
      LegacyRoomColumn(
        name: 'chapterIndex',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        flutterColumn: 'chapter_index',
      ),
      LegacyRoomColumn(
        name: 'chapterPos',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        flutterColumn: 'position',
      ),
      LegacyRoomColumn(
        name: 'chapterName',
        type: LegacyColumnType.text,
        notNull: true,
        defaultValue: "''",
        flutterColumn: 'chapter_title',
      ),
      LegacyRoomColumn(
        name: 'bookText',
        type: LegacyColumnType.text,
        notNull: true,
        defaultValue: "''",
        flutterColumn: 'content_preview',
      ),
      LegacyRoomColumn(
        name: 'content',
        type: LegacyColumnType.text,
        notNull: true,
        defaultValue: "''",
        flutterColumn: 'note',
      ),
    ],
  ),

  // 11. rssArticles (out-of-scope)
  const LegacyRoomTable(
    name: 'rssArticles',
    kind: LegacyRelationKind.table,
    scope: LegacyTableScope.outOfScope,
    note: 'RSS articles; out-of-scope, not imported',
    columns: <LegacyRoomColumn>[
      LegacyRoomColumn(
        name: 'origin',
        type: LegacyColumnType.text,
        primaryKey: true,
        notNull: true,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'sort',
        type: LegacyColumnType.text,
        primaryKey: true,
        notNull: true,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'title',
        type: LegacyColumnType.text,
        notNull: true,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'order',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'link',
        type: LegacyColumnType.text,
        primaryKey: true,
        notNull: true,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'pubDate',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'description',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'content',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'image',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'group',
        type: LegacyColumnType.text,
        notNull: true,
        defaultValue: "'默认分组'",
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'read',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'variable',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'type',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'durPos',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
    ],
  ),

  // 12. rssReadRecords (out-of-scope)
  const LegacyRoomTable(
    name: 'rssReadRecords',
    kind: LegacyRelationKind.table,
    scope: LegacyTableScope.outOfScope,
    note: 'RSS read records; out-of-scope, not imported',
    columns: <LegacyRoomColumn>[
      LegacyRoomColumn(
        name: 'record',
        type: LegacyColumnType.text,
        primaryKey: true,
        notNull: true,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'title',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'readTime',
        type: LegacyColumnType.integer,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'read',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '1',
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'origin',
        type: LegacyColumnType.text,
        notNull: true,
        defaultValue: "''",
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'sort',
        type: LegacyColumnType.text,
        notNull: true,
        defaultValue: "''",
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'image',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'type',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'durPos',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'pubDate',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
    ],
  ),

  // 13. rssStars (out-of-scope)
  const LegacyRoomTable(
    name: 'rssStars',
    kind: LegacyRelationKind.table,
    scope: LegacyTableScope.outOfScope,
    note: 'RSS stars; out-of-scope, not imported',
    columns: <LegacyRoomColumn>[
      LegacyRoomColumn(
        name: 'origin',
        type: LegacyColumnType.text,
        primaryKey: true,
        notNull: true,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'sort',
        type: LegacyColumnType.text,
        notNull: true,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'title',
        type: LegacyColumnType.text,
        notNull: true,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'starTime',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'link',
        type: LegacyColumnType.text,
        primaryKey: true,
        notNull: true,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'pubDate',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'description',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'content',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'image',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'group',
        type: LegacyColumnType.text,
        notNull: true,
        defaultValue: "'默认分组'",
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'variable',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'type',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
    ],
  ),

  // 14. txtTocRules
  const LegacyRoomTable(
    name: 'txtTocRules',
    kind: LegacyRelationKind.table,
    scope: LegacyTableScope.inScope,
    flutterTable: 'txtTocRules',
    columns: <LegacyRoomColumn>[
      LegacyRoomColumn(
        name: 'id',
        type: LegacyColumnType.integer,
        primaryKey: true,
        notNull: true,
        flutterColumn: 'id',
        note: 'Long; Flutter uses Int64',
      ),
      LegacyRoomColumn(
        name: 'name',
        type: LegacyColumnType.text,
        notNull: true,
        defaultValue: "''",
        flutterColumn: 'name',
      ),
      LegacyRoomColumn(
        name: 'rule',
        type: LegacyColumnType.text,
        notNull: true,
        defaultValue: "''",
        flutterColumn: 'rule',
      ),
      LegacyRoomColumn(
        name: 'replacement',
        type: LegacyColumnType.text,
        notNull: true,
        defaultValue: "''",
        flutterColumn: 'replacement',
      ),
      LegacyRoomColumn(
        name: 'example',
        type: LegacyColumnType.text,
        flutterColumn: 'example',
      ),
      LegacyRoomColumn(
        name: 'serialNumber',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '-1',
        flutterColumn: 'serial_number',
      ),
      LegacyRoomColumn(
        name: 'enable',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '1',
        flutterColumn: 'enable',
      ),
    ],
  ),

  // 15. readRecord
  const LegacyRoomTable(
    name: 'readRecord',
    kind: LegacyRelationKind.table,
    scope: LegacyTableScope.inScope,
    flutterTable: 'readRecord',
    note: 'composite PK (deviceId, bookName)',
    columns: <LegacyRoomColumn>[
      LegacyRoomColumn(
        name: 'deviceId',
        type: LegacyColumnType.text,
        primaryKey: true,
        notNull: true,
        flutterColumn: 'device_id',
      ),
      LegacyRoomColumn(
        name: 'bookName',
        type: LegacyColumnType.text,
        primaryKey: true,
        notNull: true,
        flutterColumn: 'book_name',
      ),
      LegacyRoomColumn(
        name: 'readTime',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        flutterColumn: 'read_time',
        note: 'Long -> Int64',
      ),
      LegacyRoomColumn(
        name: 'lastRead',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        flutterColumn: 'last_read',
        note: 'Long -> Int64',
      ),
    ],
  ),

  // 16. httpTTS (out-of-scope)
  const LegacyRoomTable(
    name: 'httpTTS',
    kind: LegacyRelationKind.table,
    scope: LegacyTableScope.outOfScope,
    note: 'TTS; out-of-scope, not imported',
    columns: <LegacyRoomColumn>[
      LegacyRoomColumn(
        name: 'id',
        type: LegacyColumnType.integer,
        primaryKey: true,
        notNull: true,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'name',
        type: LegacyColumnType.text,
        notNull: true,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'url',
        type: LegacyColumnType.text,
        notNull: true,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'contentType',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'concurrentRate',
        type: LegacyColumnType.text,
        defaultValue: "'0'",
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'loginUrl',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'loginUi',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'header',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'jsLib',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'enabledCookieJar',
        type: LegacyColumnType.integer,
        defaultValue: '0',
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'loginCheckJs',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'lastUpdateTime',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
    ],
  ),

  // 17. caches
  const LegacyRoomTable(
    name: 'caches',
    kind: LegacyRelationKind.table,
    scope: LegacyTableScope.inScope,
    flutterTable: 'cache_entries',
    note: 'renamed to cache_entries in Flutter',
    columns: <LegacyRoomColumn>[
      LegacyRoomColumn(
        name: 'key',
        type: LegacyColumnType.text,
        primaryKey: true,
        notNull: true,
        flutterColumn: 'key',
      ),
      LegacyRoomColumn(
        name: 'value',
        type: LegacyColumnType.text,
        flutterColumn: 'value',
      ),
      LegacyRoomColumn(
        name: 'deadline',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        flutterColumn: 'deadline',
      ),
    ],
  ),

  // 18. ruleSubs (out-of-scope)
  const LegacyRoomTable(
    name: 'ruleSubs',
    kind: LegacyRelationKind.table,
    scope: LegacyTableScope.outOfScope,
    note: '规则订阅; out-of-scope, not imported',
    columns: <LegacyRoomColumn>[
      LegacyRoomColumn(
        name: 'id',
        type: LegacyColumnType.integer,
        primaryKey: true,
        notNull: true,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'name',
        type: LegacyColumnType.text,
        notNull: true,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'url',
        type: LegacyColumnType.text,
        notNull: true,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'type',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'customOrder',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'autoUpdate',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'update',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'updateInterval',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'silentUpdate',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'js',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'showRule',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'sourceUrl',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
    ],
  ),

  // 19. dictRules (out-of-scope)
  const LegacyRoomTable(
    name: 'dictRules',
    kind: LegacyRelationKind.table,
    scope: LegacyTableScope.outOfScope,
    note: '字典; out-of-scope, not imported',
    columns: <LegacyRoomColumn>[
      LegacyRoomColumn(
        name: 'name',
        type: LegacyColumnType.text,
        primaryKey: true,
        notNull: true,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'urlRule',
        type: LegacyColumnType.text,
        notNull: true,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'showRule',
        type: LegacyColumnType.text,
        notNull: true,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'enabled',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '1',
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
      LegacyRoomColumn(
        name: 'sortNumber',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        mappingKind: LegacyColumnMappingKind.ignoredBecauseOutOfScope,
      ),
    ],
  ),

  // 20. keyboardAssists (deferred to I10/G9)
  const LegacyRoomTable(
    name: 'keyboardAssists',
    kind: LegacyRelationKind.table,
    scope: LegacyTableScope.deferred,
    note: 'desktop keyboard assist; deferred to I10/G9',
    columns: <LegacyRoomColumn>[
      LegacyRoomColumn(
        name: 'type',
        type: LegacyColumnType.integer,
        primaryKey: true,
        notNull: true,
        defaultValue: '0',
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
      ),
      LegacyRoomColumn(
        name: 'key',
        type: LegacyColumnType.text,
        primaryKey: true,
        notNull: true,
        defaultValue: "''",
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
      ),
      LegacyRoomColumn(
        name: 'value',
        type: LegacyColumnType.text,
        notNull: true,
        defaultValue: "''",
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
      ),
      LegacyRoomColumn(
        name: 'serialNo',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
      ),
    ],
  ),

  // 21. servers (deferred to C11/I13)
  const LegacyRoomTable(
    name: 'servers',
    kind: LegacyRelationKind.table,
    scope: LegacyTableScope.deferred,
    note: 'WebDav server config; deferred to C11/I13',
    columns: <LegacyRoomColumn>[
      LegacyRoomColumn(
        name: 'id',
        type: LegacyColumnType.integer,
        primaryKey: true,
        notNull: true,
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
      ),
      LegacyRoomColumn(
        name: 'name',
        type: LegacyColumnType.text,
        notNull: true,
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
      ),
      LegacyRoomColumn(
        name: 'type',
        type: LegacyColumnType.text,
        notNull: true,
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
      ),
      LegacyRoomColumn(
        name: 'config',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
      ),
      LegacyRoomColumn(
        name: 'sortNumber',
        type: LegacyColumnType.integer,
        notNull: true,
        defaultValue: '0',
        mappingKind: LegacyColumnMappingKind.deferredToLaterBatch,
      ),
    ],
  ),

  // View: book_sources_part
  const LegacyRoomTable(
    name: 'book_sources_part',
    kind: LegacyRelationKind.view,
    scope: LegacyTableScope.outOfScope,
    note: 'DatabaseView; Flutter does not implement views, ignored',
    viewSql:
        'select bookSourceUrl, bookSourceName, bookSourceGroup, '
        'customOrder, enabled, enabledExplore, '
        "(loginUrl is not null and trim(loginUrl) <> '') hasLoginUrl, "
        'lastUpdateTime, respondTime, weight, '
        "(exploreUrl is not null and trim(exploreUrl) <> '') hasExploreUrl, "
        'eventListener, bookSourceType from book_sources',
    columns: <LegacyRoomColumn>[
      LegacyRoomColumn(
        name: 'bookSourceUrl',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseDeprecated,
      ),
      LegacyRoomColumn(
        name: 'bookSourceName',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseDeprecated,
      ),
      LegacyRoomColumn(
        name: 'bookSourceGroup',
        type: LegacyColumnType.text,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseDeprecated,
      ),
      LegacyRoomColumn(
        name: 'customOrder',
        type: LegacyColumnType.integer,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseDeprecated,
      ),
      LegacyRoomColumn(
        name: 'enabled',
        type: LegacyColumnType.integer,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseDeprecated,
      ),
      LegacyRoomColumn(
        name: 'enabledExplore',
        type: LegacyColumnType.integer,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseDeprecated,
      ),
      LegacyRoomColumn(
        name: 'hasLoginUrl',
        type: LegacyColumnType.integer,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseDeprecated,
      ),
      LegacyRoomColumn(
        name: 'lastUpdateTime',
        type: LegacyColumnType.integer,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseDeprecated,
      ),
      LegacyRoomColumn(
        name: 'respondTime',
        type: LegacyColumnType.integer,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseDeprecated,
      ),
      LegacyRoomColumn(
        name: 'weight',
        type: LegacyColumnType.integer,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseDeprecated,
      ),
      LegacyRoomColumn(
        name: 'hasExploreUrl',
        type: LegacyColumnType.integer,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseDeprecated,
      ),
      LegacyRoomColumn(
        name: 'eventListener',
        type: LegacyColumnType.integer,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseDeprecated,
      ),
      LegacyRoomColumn(
        name: 'bookSourceType',
        type: LegacyColumnType.integer,
        mappingKind: LegacyColumnMappingKind.ignoredBecauseDeprecated,
      ),
    ],
  ),
];

/// Lookup a legacy table by its SQLite name.
LegacyRoomTable? legacyTable(String name) {
  for (final LegacyRoomTable t in legacyRoomSchema) {
    if (t.name == name) return t;
  }
  return null;
}

/// All in-scope legacy tables (MVP main chain).
List<LegacyRoomTable> get inScopeLegacyTables => legacyRoomSchema
    .where((LegacyRoomTable t) => t.scope == LegacyTableScope.inScope)
    .toList(growable: false);

/// All out-of-scope legacy tables (TTS/RSS/dict/ruleSub/manga/audio/video).
List<LegacyRoomTable> get outOfScopeLegacyTables => legacyRoomSchema
    .where((LegacyRoomTable t) => t.scope == LegacyTableScope.outOfScope)
    .toList(growable: false);

/// All deferred legacy tables (servers/keyboardAssists).
List<LegacyRoomTable> get deferredLegacyTables => legacyRoomSchema
    .where((LegacyRoomTable t) => t.scope == LegacyTableScope.deferred)
    .toList(growable: false);
