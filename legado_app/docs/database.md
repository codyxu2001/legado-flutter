# 数据库（C1-C3）

> 范围 v2：找书 → 管理书 → 文本阅读。目标平台：Android、iOS、Windows、macOS、Linux/Ubuntu。

## 当前边界
C1 建立 Flutter 侧 drift 数据库骨架，C2 新增文本阅读主链路核心表 schema，C3 新增文本阅读链路剩余表 schema。当前仍不迁移 Room v89 全量表结构，不实现业务 DAO，不实现 Repository，不读取旧 Android 数据库，不执行 LegacyDbImporter，不写入真实业务数据。

## 文件与路径
- 数据库文件名：`legado_flutter.sqlite`
- 路径来源：`PathService.databaseDir()`
- 五平台策略：Android/iOS/Windows/macOS/Linux 均复用 B1 PathService 的 `databaseDir` 语义，即 app support 下的 `databases` 目录。
- 测试数据库：使用 `NativeDatabase.memory()`，不依赖真实用户目录、旧 Android 数据库或原 Android 项目。

## schemaVersion
Flutter 新库的 drift `schemaVersion` 从 `1` 起步。C2 提升为 `2`，C3 提升为 `3`。当前 `DatabaseConstants.currentSchemaVersion = 3`。

Room v89 不等于 drift schemaVersion。Room v89 是原 Android 旧库和后续 LegacyDbImporter / 兼容映射问题，不通过 drift migration 直接升级。

## AppDatabase
`AppDatabase` 位于 `lib/data/database/app_database.dart`，当前包含 16 张表 + 1 个 DAO：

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

## 当前不包含
当前不包含以下内容：
- 21 DAO 的业务查询（C4/C5）
- Repository
- LegacyDbImporter（C9）
- 旧 Android 数据库读取
- 备份恢复（C11）
- 网络 / JS / 规则引擎 / 阅读器
- 漫画、音频、视频、TTS、弹幕、歌词相关业务逻辑
- HttpTTS、字典、规则订阅、RSS 相关表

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
