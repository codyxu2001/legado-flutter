# 数据库（C1-C5）

> 范围 v2：找书 → 管理书 → 文本阅读。目标平台：Android、iOS、Windows、macOS、Linux/Ubuntu。

## 当前边界
C1 建立 Flutter 侧 drift 数据库骨架，C2 新增文本阅读主链路核心表 schema，C3 新增文本阅读链路剩余表 schema，C4 实现核心 DAO batch 1，C5 实现 DAO batch 2（高级查询、分页、聚合、批量操作）。当前仍不迁移 Room v89 全量表结构，不实现 Repository，不读取旧 Android 数据库，不执行 LegacyDbImporter，不写入真实业务数据。

## 文件与路径
- 数据库文件名：`legado_flutter.sqlite`
- 路径来源：`PathService.databaseDir()`
- 五平台策略：Android/iOS/Windows/macOS/Linux 均复用 B1 PathService 的 `databaseDir` 语义，即 app support 下的 `databases` 目录。
- 测试数据库：使用 `NativeDatabase.memory()`，不依赖真实用户目录、旧 Android 数据库或原 Android 项目。

## schemaVersion
Flutter 新库的 drift `schemaVersion` 从 `1` 起步。C2 提升为 `2`，C3 提升为 `3`。当前 `DatabaseConstants.currentSchemaVersion = 3`。

Room v89 不等于 drift schemaVersion。Room v89 是原 Android 旧库和后续 LegacyDbImporter / 兼容映射问题，不通过 drift migration 直接升级。

## AppDatabase
`AppDatabase` 位于 `lib/data/database/app_database.dart`，当前包含 16 张表 + 16 个 DAO（C1 的 AppMetadataDao + C4 的 15 个 DAO）：

### C1 表（1）
- `AppMetadata`

### C2 核心表（9）
- `BookSources`：书源配置、搜索/详情/目录/正文规则 JSON。
- `Books`：书架书籍和文本阅读入口。
- `BookGroups`：书架分组。
- `BookGroupMembers`：书籍与分组的多对多关系。
- `BookChapters`：目录章节元数据。
- `BookChapterContents`：文本正文缓存 schema。
- `Bookmarks`：文本阅读书签。
- `ReadingProgress`：阅读进度 schema。
- `SearchHistory`：找书搜索关键词历史。

### C3 剩余表（6，文本阅读链路）
- `ReplaceRules`：文本替换规则（正文内容替换）。
- `Cookies`：按域名持久化 cookie（书源请求状态）。
- `CacheEntries`：通用 KV 缓存。
- `TxtTocRules`：TXT 本地书籍目录识别规则。
- `SearchBooks`：搜索结果暂存（FK → BookSources，级联删除）。
- `ReadRecords`：阅读时长记录（composite PK: deviceId + bookName）。

### C3 移除的 out-of-scope 表（9 张）
以下表因超出范围 v2 而被移除：
- `HttpTTS`（TTS）、`DictRules`（字典）、`RuleSubs`（规则订阅）
- `RssArticles`/`RssReadRecords`/`RssSources`/`RssStars`（RSS）
- `Servers`（WebDav，移至 C11/I13）
- `KeyboardAssists`（桌面键盘辅助，移至 I10/G9）

## MigrationStrategy
当前策略：
- `onCreate`：创建当前 schema（全部 16 张表）。
- `onUpgrade`：C1→C2 创建核心表；C2→C3 创建剩余表。
- `beforeOpen`：启用 `PRAGMA foreign_keys = ON`；新库创建时写入 `schema_version` metadata。

当前不执行业务迁移、不读取 legacyDbPath、不导入旧库、不补 Room v89 表结构。

## Type converters

### 通用基础 converter（`database_type_converters.dart`）
- `DateTimeMillisecondsConverter`
- `StringListConverter`
- `JsonMapConverter`
- `BoolIntConverter`

### C6 typed converter（`converters/` 目录）
C6 为文本阅读主链路引入了 typed TypeConverter 和 freezed 嵌套模型：

**规则子实体模型**（`converters/rule_models.dart`，freezed + json_serializable）：
- `SearchRule` — 搜索结果处理规则
- `ExploreRule` — 发现结果规则
- `BookInfoRule` — 书籍详情页规则
- `TocRule` — 目录页规则
- `ContentRule` — 正文处理规则（`subContent` 歌词用途 out-of-scope，字段保留用于通用副文）
- `ReviewRule` — 段评规则

**阅读配置模型**（`converters/read_config.dart`）：
- `ReadConfig` — 阅读配置，排除了 TTS/音频字段（`ttsEngine`、`readSimulating`、`openCredits`、`closeCredits`、`playMode`、`playSpeed`）。

**枚举 + converter**（`converters/book_source_type.dart`）：
- `BookSourceType` — 书源类型枚举（text/audio/image/file/video），整数值与 Android 一致。`audio`/`image`/`video` 保留用于数据库兼容，不暴露 UI。

**typed TypeConverter**（`converters/rule_type_converters.dart`）：
- `SearchRuleConverter` / `ExploreRuleConverter` / `BookInfoRuleConverter` / `TocRuleConverter` / `ContentRuleConverter` / `ReviewRuleConverter` / `ReadConfigConverter`
- `BookSourceTypeConverter`

**表字段更新**：
- `BookSources.ruleSearch/ruleBookInfo/ruleToc/ruleContent` 从泛型 `JsonMapConverter`（`Map<String, Object?>`）升级为 typed converter（`SearchRule?` 等）。
- `BookSources.sourceType`、`Books.type`、`SearchBooks.type` 从裸 `int` 升级为 `BookSourceType`。
- `RuleJsonConverter`（C2 遗留的未使用泛型 converter）已移除。

**JSON 行为对齐**：
- `include_if_null: false`（`build.yaml` 全局配置），对齐 Android Gson 默认行为（序列化时省略 null 字段）。
- 旧 Android `ReviewRule` 的 `"null"` 字符串和无效 JSON 被安全降级为 `null`。

## DI / Provider
`service_locator.dart` 注册：
- `DatabaseConnectionFactory`
- `AppDatabase` lazy singleton

`app_providers.dart` 暴露：
- `databaseConnectionFactoryProvider`
- `appDatabaseProvider`

## C4 DAO batch 1（15）
当前在 `lib/data/database/daos/` 下实现了 15 个 DAO（C1 的 AppMetadataDao 不计入 C4）：

### C2 核心表 DAO（9）
- `BookDao`：书架书籍 CRUD、按 bookUrl/name+author 查询、分组关系、watch、统计
- `BookSourceDao`：书源 CRUD、按 bookUrl/origin 查询、enabled 过滤、分组查询、watch
- `BookGroupDao`：书架分组 CRUD、按 id 查询、watch
- `BookGroupMemberDao`：书籍与分组多对多关系 CRUD、按 groupId/bookUrl 查询、级联删除
- `BookChapterDao`：目录章节 CRUD、按 bookUrl 查询、按 index 排序、watch
- `BookChapterContentDao`：正文缓存 CRUD、按 (bookUrl, chapterUrl) upsert、按 bookUrl 清理
- `BookmarkDao`：书签 CRUD、按 bookUrl 查询、watch
- `ReadingProgressDao`：阅读进度 CRUD、按 bookUrl upsert、watch
- `SearchKeywordDao`：搜索关键词历史 CRUD、按 keyword 查询、去重、清空

### C3 剩余表 DAO（6）
- `ReplaceRuleDao`：替换规则 CRUD、enabled 过滤、分组查询、排序、watch
- `CookieDao`：Cookie CRUD、按 url 查询、按 domain 清理
- `CacheDao`：KV 缓存 CRUD、按 key 查询、按过期时间清理、upsert
- `TxtTocRuleDao`：TXT 目录规则 CRUD、enabled 过滤、排序、watch
- `SearchBookDao`：搜索结果暂存 CRUD、按 origin/bookUrl/keyword 查询、级联删除
- `ReadRecordDao`：阅读时长记录 CRUD、按 (deviceId, bookName) upsert、按 bookName 查询、watch

### 关键实现约定
- UNIQUE 约束非主键场景使用 `InsertMode.insertOrReplace`（如 `books.UNIQUE(name,author)`、`book_chapter_contents.UNIQUE(book_url,chapter_url)`）
- `Cookies` 表对应的 drift 数据类名为 `Cooky`（drift 复数转单数规则）
- `BoolIntConverter` 列在 where 条件中使用 int 字面量（0/1），非 bool
- DAO `delete` 方法重命名为 `deleteByKey`/`deleteByUrl`/`deleteById` 等，避免与 `DatabaseAccessor.delete` 冲突
- 查询条件使用 `&`/`|` 操作符，不使用 `.and()`/`.or()`

## 当前不包含
当前不包含以下内容：
- Repository
- LegacyDbImporter（C9）
- 旧 Android 数据库读取
- 备份恢复（C11）
- 网络 / JS / 规则引擎 / 阅读器
- 漫画、音频、视频、TTS、弹幕、歌词相关业务逻辑
- HttpTTS、字典、规则订阅、RSS 相关表

## C5 DAO batch 2（高级查询/分页/聚合/批量操作）
C5 为 C4 已有的 15 个 DAO 添加了高级查询能力，不新增表、不新增 DAO、不修改 schema。

### BookDao C5 新增
- `page`：分页查询（limit/offset）
- `findByName`：按书名批量查询
- `getBookByFileName`：按本地文件名查询
- `webBooks`：网络书籍（origin 非 local）
- `hasUpdateBooks`：可更新的网络书籍
- `lastReadBook`：最近阅读的文本类型书籍
- `getByTypeOnLine`：按类型查询非本地书籍
- `getAllUseBookSource`：join 查询正在使用的书源（去重）
- `replaceBook`：事务替换书籍（delete + insert）
- `hasFile`：检查文件是否已存在

### BookSourceDao C5 新增
- `page`：分页查询（支持 onlyEnabled）
- `hasDuplicateOrder`：重复排序值检测
- `allGroups` / `allEnabledGroups`：分组去重 + 拆分 + 排序（简化中文排序）
- `allLogin`：有登录 URL 的书源
- `getEnabledByType`：按类型查询启用的书源
- `getBookSourceAddBook`：按启用的 URL 查询
- `enableList` / `enableExploreList`：批量启用/禁用（事务）
- `upOrderList` / `upGroupList`：批量更新排序/分组（batch）
- `allEnabledExplore`：启用的发现书源
- `allNoGroup`：未分组书源快照

### SearchBookDao C5 新增
- `changeSourceByGroup`：按分组换源 join 查询（originOrder 被 customOrder 覆盖）
- `changeSourceSearch`：换源 + 关键词搜索
- `getEnableHasCover`：启用且有封面的搜索结果

### ReadRecordDao C5 新增
- `allShow`：按 bookName 聚合（sum(readTime) + max(lastRead)），返回 `ReadRecordShow`
- `search`：聚合 + 关键词过滤

### 其他 DAO C5 新增
- CookieDao：`getOkHttpCookies` / `deleteOkHttp`（URL 含 `|` 的 OkHttp 格式 cookie）
- CacheDao：`deleteSourceVariables`（按 key 前缀模式批量清理书源变量缓存）
- BookGroupDao：`canAddGroup`（分组数 < 64）/ `getUnusedId`（最小未使用正整数 ID）
- ReplaceRuleDao：`findByIds`（批量查询）/ `summary`（未启用数 = COUNT - SUM(enabled)）/ `noGroup`（快照）

## 测试
新增测试覆盖：
- in-memory AppDatabase 打开
- schemaVersion = 3
- `app_metadata` insert/read/update/delete
- MigrationStrategy 可构造
- DatabaseConnectionFactory 可构造
- fake PathService 下数据库路径解析
- 四个基础 type converter
- GetIt / Riverpod provider 解析 AppDatabase
- `data.dart` 导出数据库公开 API，不导出 generated 文件
- C2 核心表创建、索引存在、每张表基础 insert/read
- C3 剩余表创建、每张表基础 insert/read
- 关键唯一约束与外键级联（含 SearchBooks → BookSources cascade）
- converter-backed 字段 round-trip
- out-of-scope 字段未进入 schema
- 总表数 16 = C1(1) + C2(9) + C3(6)
- C4 15 个 DAO 的 CRUD/watch/scope/约束（14 个 group，29 个测试）：
  - BookDao：insert/get/update/delete、按 name+author 查询、allBookUrls/allBookCount
  - BookSourceDao：CRUD、enabled 过滤、分组查询、watch
  - BookGroupDao + BookGroupMemberDao：分组与成员关系 CRUD、级联删除
  - BookChapterDao：按 bookUrl 查询、按 index 排序、watch
  - BookChapterContentDao：按 (bookUrl, chapterUrl) upsert、清理
  - BookmarkDao：CRUD、按 bookUrl 查询、watch
  - CacheDao：KV upsert、按 key 查询、过期清理
  - CookieDao：CRUD、按 url 查询
  - ReplaceRuleDao：CRUD、enabled 过滤、分组、排序
  - TxtTocRuleDao：CRUD、enabled 过滤、排序
  - SearchBookDao：CRUD、按 origin/bookUrl/keyword 查询、级联删除
  - SearchKeywordDao：CRUD、去重、清空
  - ReadRecordDao：按 (deviceId, bookName) upsert、按 bookName 查询
  - ReadingProgressDao：按 bookUrl upsert、watch
- C5 DAO batch 2 高级查询/分页/聚合/批量操作（31 个测试）：
  - BookDao：分页 page、批量 findByName、getBookByFileName、webBooks、hasUpdateBooks、lastReadBook、getByTypeOnLine、getAllUseBookSource join、replaceBook 事务、hasFile
  - BookSourceDao：分页 page、hasDuplicateOrder、allGroups 去重排序、allLogin、getEnabledByType、enableList 批量、upOrderList 批量、upGroupList 批量、allNoGroup
  - SearchBookDao：changeSourceByGroup join、getEnableHasCover join
  - ReadRecordDao：allShow 聚合、search 聚合
  - CookieDao：getOkHttpCookies、deleteOkHttp
  - CacheDao：deleteSourceVariables 批量清理
  - BookGroupDao：canAddGroup、getUnusedId
  - ReplaceRuleDao：findByIds、summary 聚合、noGroup

## C7 legacy Room v89 schema mapping

C7 建立旧 Android Room v89 数据库的 schema 元数据，为 C8 schema diff 和 C9 LegacyDbImporter 做准备。C7 不读取真实旧数据库，不实现导入，不修改 Flutter drift schema。

### 关键文件
- `lib/data/database/legacy/legacy_room_schema.dart`：完整 legacy schema 定义
- `lib/data/database/legacy/legacy_room_table.dart`：表/视图元数据 + scope 分类
- `lib/data/database/legacy/legacy_room_column.dart`：列元数据 + mappingKind 分类
- `lib/data/database/legacy/legacy_migration_scope.dart`：in-scope/out-of-scope 枚举
- `lib/data/database/legacy/legacy_room_mapping.dart`：映射查询帮助函数
- `lib/data/database/legacy/legacy.dart`：barrel export

### legacy schema version
- `legacyRoomSchemaVersion = 89`（常量，描述旧库版本）
- Flutter drift `schemaVersion` 保持 `3` 不变（`DatabaseConstants.currentSchemaVersion`）
- 两者是完全独立的版本号空间

### legacy relations（22）
- 21 张 @Entity 表 + 1 个 @DatabaseView（book_sources_part）
- 来源：`app/src/main/java/io/legado/app/data/AppDatabase.kt` @Database(version=89, entities=[21], views=[BookSourcePart])

### scope 分类
- inScope（12）：books / book_groups / book_sources / chapters / replace_rules / searchBooks / search_keywords / cookies / bookmarks / txtTocRules / readRecord / caches
- outOfScope（8）：httpTTS / rssSources / rssArticles / rssReadRecords / rssStars / dictRules / ruleSubs / book_sources_part(view)
- deferred（2）：servers（C11/I13）/ keyboardAssists（I10/G9）

### column mappingKind
- mapsToFlutterColumn：有对应 Flutter drift 列
- ignoredBecauseOutOfScope：TTS/RSS/dict/ruleSub/manga/audio/video 字段
- ignoredBecauseDeprecated：废弃字段
- deferredToLaterBatch：in-scope 但 Flutter 暂无对应列，由 C8/C9 决定

### 映射查询
- `flutterTableFor(legacyName)`：旧表名 → 新表名
- `flutterColumnFor(legacyTable, legacyColumn)`：旧列名 → 新列名
- `columnMappings()`：所有列级映射
- `flutterTargetTableNames()`：所有 Flutter 目标表名
- `isKnownFlutterTable(name)`：是否为已知 Flutter 表

## C8 schema diff / validator

C8 基于 C7 的 `legacyRoomSchema` / `columnMappings`，对比当前 Flutter drift schema，建立 schema diff / migration validation 结果。C8 不读取旧库，不执行导入，不修改 schema。

- `lib/data/database/legacy/flutter_schema_metadata.dart`：Flutter drift schema 元数据（16 张表完整列定义）
- `lib/data/database/legacy/legacy_schema_diff.dart`：schema diff model
- `lib/data/database/legacy/legacy_schema_validator.dart`：`validateLegacySchema()` → `LegacySchemaDiffResult`
- C9 importer readiness 4 级分类：readyToImport / importWithFieldLoss / needsSpecialConversion / mustSkip
- 验证结果：22 legacy relations 完整 diff，0 errors

## C9 LegacyDbImporter

C9 实现可测试的 LegacyDbImporter，从旧 Room v89 SQLite 数据库读取数据并导入 Flutter drift 数据库。

- `lib/data/database/legacy/legacy_db_importer.dart`：LegacyDbImporter 核心类
- `lib/data/database/legacy/legacy_db_import_options.dart`：导入选项（sourcePath / dryRun / stopOnError）
- `lib/data/database/legacy/legacy_db_import_report.dart`：结构化报告模型
- `lib/data/database/legacy/legacy_db_import_exception.dart`：异常类型

### 导入流程
1. 检查文件存在 → 以只读模式打开（`PRAGMA query_only = 1` fallback）
2. 检查 `PRAGMA user_version = 89` → 不匹配则抛 `LegacyDbVersionMismatchException`
3. 调用 `validateLegacySchema()` → diff errors 非空则拒绝导入
4. 遍历 `legacyRoomSchema`，按 scope 分类处理
5. out-of-scope / deferred 表跳过
6. in-scope 表按 C7 mapping 导入（dryRun 不写入，execute 使用事务）
7. 致命错误回滚事务，非致命字段丢失写入报告
8. 校验源文件 mtime 未变

### 特殊转换
- chapters: 复合键 `(url, bookUrl)` → autoIncrement `id` + `UNIQUE(book_url, chapter_url)` upsert
- bookmarks: `time` PK → autoIncrement `id` + `created_at`/`updated_at`；`bookName`+`bookAuthor` → `bookUrl` FK lookup
- 表名映射: chapters→book_chapters, search_keywords→search_history, caches→cache_entries

### 幂等性策略
- cookies/books/book_sources/book_groups/search_keywords/readRecord/caches/txtTocRules/searchBooks: INSERT OR REPLACE
- chapters/book_chapter_contents: ON CONFLICT DO UPDATE
- bookmarks: pre-check `(book_url, chapter_index, position)` skip
- replace_rules: INSERT OR IGNORE

### 安全性
- 不修改源数据库（只读打开 + mtime 校验）
- 不删除目标现有数据
- 不执行 DROP TABLE / 旧 Room migration
- 不改变 schemaVersion（保持为 3）
- 致命失败回滚目标事务

## C9-fix 非破坏性导入策略

C9-fix 修复了 C9 初版的安全问题，移除了所有 `INSERT OR REPLACE` 和 `INSERT OR IGNORE`。

### 非破坏性 UPSERT
- 有 PK/UNIQUE 的表：`ON CONFLICT(pk_or_unique) DO UPDATE SET col = COALESCE(excluded.col, table.col)`
  - 仅更新 legacy-mapped 列（不包含 extra required 列如 created_at/updated_at）
  - COALESCE 确保 legacy null 不覆盖目标库已有值
- 无自然唯一键的表（replace_rules）：`ON CONFLICT DO NOTHING`（跳过冲突）
- bookmarks：pre-check `(book_url, chapter_index, position)` 后 skip

### 每张表的冲突策略
| 表 | 冲突目标 | 策略 |
|---|---|---|
| book_sources | UNIQUE(source_url) | ON CONFLICT DO UPDATE (COALESCE) |
| book_groups | PK(id) | ON CONFLICT DO UPDATE (COALESCE) |
| books | PK(book_url) | ON CONFLICT DO UPDATE (COALESCE) |
| book_chapters | UNIQUE(book_url, chapter_url) | ON CONFLICT DO UPDATE (COALESCE) |
| bookmarks | (无 UNIQUE) | pre-check skip |
| searchBooks | PK(book_url) | ON CONFLICT DO UPDATE (COALESCE) |
| search_history | PK(keyword) | ON CONFLICT DO UPDATE (COALESCE) |
| cookies | PK(url) | ON CONFLICT DO UPDATE (COALESCE) |
| replace_rules | (无自然唯一键) | 内容指纹预检查 skip (C9-fix2) |
| txtTocRules | PK(id) | ON CONFLICT DO UPDATE (COALESCE) |
| readRecord | PK(device_id, book_name) | ON CONFLICT DO UPDATE (COALESCE) |
| cache_entries | PK(key) | ON CONFLICT DO UPDATE (COALESCE) |

### 显式导入计划
C9-fix 新增 `legacy_import_plan.dart`，定义显式导入顺序：
1. book_sources → 2. book_groups → 3. books → 4. chapters → 5. bookmarks → 6. searchBooks → 7. search_keywords → 8. cookies → 9. replace_rules → 10. txtTocRules → 11. readRecord → 12. caches

`validateImportPlan()` 检查所有 in-scope 表都在计划中，未知表会报错。

## C9-fix2 replace_rules 内容指纹幂等性

`replace_rules` 表使用 autoIncrement `id` 主键，无自然唯一键。C9-fix2 实现内容指纹预检查幂等性：

- 导入前查询目标库是否已存在相同业务内容的行
- 指纹覆盖所有 legacy-mapped 业务字段（排除 autoIncrement id）：name, group, pattern, replacement, scope, exclude_scope, scope_title, scope_content, enabled, is_regex, timeout_millisecond, sort_order
- 存在相同指纹的行则跳过（rowsSkipped）
- 不新增数据库列、不新增 UNIQUE 约束、不修改 schemaVersion

## C9-fix2 非导入对象

以下 Flutter-native 表在 legacy Room v89 中没有对应 @Entity 表：

- `book_chapter_contents`: Flutter 新增，legacy 使用文件系统存储章节正文；不属于 C9 SQLite 导入范围

## C9-fix3 派生导入

以下 Flutter-native 表通过派生步骤从 legacy 字段导入（C9-fix3）：

### book_group_members 派生
- 从 legacy `Book.group` 位掩码派生（`bitmask & groupId > 0`）
- 依赖 books + book_groups 先导入
- 非破坏性：已存在关联跳过；不删除目标库已有关联
- 未知 group bits 记录 warning

### reading_progress 派生
- 从 legacy Book 阅读字段派生：
  - `durChapterIndex` → `chapter_index`
  - `durChapterPos` → `position`
  - `durChapterTime` → `updated_at`
  - `chapterUrl` → null（legacy 无对应字段）
  - `pageIndex`/`pageCount`/`progress` → 默认值 0
- 仅对有阅读数据的书创建进度行
- 非破坏性：若目标 `updated_at >= legacy last_read_time` 则跳过
- 无效章节索引记录 warning

### 派生步骤顺序
1. derive_book_group_members (depends on: books, book_groups)
2. derive_reading_progress (depends on: books, chapters)



