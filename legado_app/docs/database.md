# 数据库（C1-C2）

> 范围 v2：找书 → 管理书 → 文本阅读。目标平台：Android、iOS、Windows、macOS、Linux/Ubuntu。

## 当前边界
C1 建立 Flutter 侧 drift 数据库骨架，C2 在此基础上新增文本阅读主链路核心表 schema。当前仍不迁移 Room v89 全量表结构，不实现业务 DAO，不实现 Repository，不读取旧 Android 数据库，不执行 LegacyDbImporter，不写入真实业务数据。

## 文件与路径
- 数据库文件名：`legado_flutter.sqlite`
- 路径来源：`PathService.databaseDir()`
- 五平台策略：Android/iOS/Windows/macOS/Linux 均复用 B1 PathService 的 `databaseDir` 语义，即 app support 下的 `databases` 目录。
- 测试数据库：使用 `NativeDatabase.memory()`，不依赖真实用户目录、旧 Android 数据库或原 Android 项目。

## schemaVersion
Flutter 新库的 drift `schemaVersion` 从 `1` 起步。C2 新增业务核心表后，`DatabaseConstants.currentSchemaVersion` 提升为 `2`。

Room v89 不等于 drift schemaVersion。Room v89 是原 Android 旧库和后续 LegacyDbImporter / 兼容映射问题，不通过 C1/C2 的 drift migration 直接升级。C2 不读取旧库、不直接迁移 Room v89、不创建 Room v89 全量 schema。

## AppDatabase
`AppDatabase` 位于 `lib/data/database/app_database.dart`，当前包含：
- tables：`AppMetadata`、`BookSources`、`Books`、`BookGroups`、`BookGroupMembers`、`BookChapters`、`BookChapterContents`、`Bookmarks`、`ReadingProgress`、`SearchHistory`
- daos：`AppMetadataDao`
- migration strategy：`createDatabaseMigrationStrategy`

内部基础表 `app_metadata` 字段为：
- `key`：TEXT primary key
- `value`：TEXT nullable
- `updatedAt`：INTEGER + `DateTimeMillisecondsConverter`

`app_metadata` 只用于验证 drift 读写、schema/meta 记录和迁移骨架，不是业务表。

C2 新增核心表用于文本阅读主链路：
- `book_sources`：书源配置、搜索/详情/目录/正文规则 JSON。
- `books`：书架书籍和文本阅读入口。
- `book_groups`：书架分组。
- `book_group_members`：书籍与分组的多对多关系，兼容原 `Book.group` 位标记的后续映射。
- `book_chapters`：目录章节元数据。
- `book_chapter_contents`：Flutter 文本正文缓存 schema；对应原 `BookHelp.saveText/getContent` 文件缓存能力，不是原 Room 表。
- `bookmarks`：文本阅读书签。
- `reading_progress`：未来阅读器写入的进度 schema。
- `search_history`：找书搜索关键词历史。

## MigrationStrategy
当前策略：
- `onCreate`：创建当前 schema。
- `onUpgrade`：C1→C2 时创建新增核心表；后续 C batch 添加更多真实迁移。
- `beforeOpen`：启用 `PRAGMA foreign_keys = ON`；新库创建时写入 `schema_version` metadata。

当前不执行业务迁移、不读取 legacyDbPath、不导入旧库、不补 Room v89 表结构。

## Type converters
当前只提供并复用通用基础 converter：
- `DateTimeMillisecondsConverter`
- `StringListConverter`
- `JsonMapConverter`
- `BoolIntConverter`

这些 converter 不引入业务模型，不包含漫画、音频、视频、TTS 或专用阅读业务类型。C2 没有新增 converter。

## DI / Provider
`service_locator.dart` 注册：
- `DatabaseConnectionFactory`
- `AppDatabase` lazy singleton

`app_providers.dart` 暴露：
- `databaseConnectionFactoryProvider`
- `appDatabaseProvider`

启动阶段只注册 lazy singleton 和确保核心路径存在；不会写业务数据、导入旧库或启动长任务。

## 当前不包含
当前不包含以下内容：
- Room v89 全量 schema
- 27+ entities
- 21 DAO 的业务查询
- Repository
- LegacyDbImporter
- 旧 Android 数据库读取
- 备份恢复
- 网络 / JS / 规则引擎 / 阅读器
- 漫画、音频、视频、TTS、弹幕、歌词相关数据结构
- 替换规则、Cookie、Cache、TxtTocRule、SearchBook、ReadRecord 等后续 C 批次表

## 测试
新增测试覆盖：
- in-memory AppDatabase 打开
- schemaVersion = 2
- `app_metadata` insert/read/update/delete
- MigrationStrategy 可构造
- DatabaseConnectionFactory 可构造
- fake PathService 下数据库路径解析
- 四个基础 type converter
- GetIt / Riverpod provider 解析 AppDatabase
- `data.dart` 导出数据库公开 API，不导出 generated 文件
- C2 核心表创建、索引存在、每张表基础 insert/read
- 关键唯一约束与外键级联
- converter-backed 字段 round-trip
- out-of-scope 字段未进入 schema
