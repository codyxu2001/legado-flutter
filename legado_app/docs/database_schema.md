# 数据库表映射（C2+C3 schema + C4/C5 DAO）

> 范围 v2：找书 → 管理书 → 文本阅读。C2 建立核心表，C3 建立文本阅读链路剩余表，C4 实现核心 DAO batch 1，C5 实现 DAO batch 2（高级查询/分页/聚合/批量操作）。drift schema 不实现 Repository、旧库导入、网络、JS、规则解析或阅读器。

## 版本策略
- 当前 drift `schemaVersion = 3`，来自 `DatabaseConstants.currentSchemaVersion`。
- C1 是 `schemaVersion = 1`，仅 `app_metadata`。
- C2 新增核心表后提升到 `2`。
- C3 新增剩余表后提升到 `3`。
- drift schemaVersion 不是 Room v89；Room v89 仍属于后续 `LegacyDbImporter` / 旧库兼容映射问题。

## 表清单

### C1 表
| 表 | 用途 | 主键 |
|---|---|---|
| `app_metadata` | 内部 KV（schema 记录等） | `key` |

### C2 核心表
| 表 | 来源 | 用途 | 主键 | 唯一键/索引 |
|---|---|---|---|---|
| `book_sources` | Android `BookSource` | 书源管理 | `id` autoincrement | `UNIQUE(source_url)` |
| `books` | Android `Book` | 书架与阅读入口 | `book_url` | `UNIQUE(name, author)` |
| `book_groups` | Android `BookGroup` | 书架分组 | `id` | `UNIQUE(name)` |
| `book_group_members` | Flutter 扩展 | 书籍-分组多对多 | `(book_url, group_id)` | — |
| `book_chapters` | Android `BookChapter` | 章节元数据 | `id` autoincrement | `UNIQUE(book_url, chapter_url)` |
| `book_chapter_contents` | Flutter 扩展 | 正文缓存 | `id` autoincrement | `UNIQUE(book_url, chapter_url)` |
| `bookmarks` | Android `Bookmark` | 书签 | `id` autoincrement | — |
| `reading_progress` | Flutter 扩展 | 阅读进度 | `book_url` | — |
| `search_history` | Android `SearchKeyword` | 搜索历史 | `keyword` | — |

### C3 剩余表（文本阅读链路）
| 表 | 来源 | 用途 | 主键 | 索引 | 备注 |
|---|---|---|---|---|---|
| `replace_rules` | Android `ReplaceRule` | 文本替换规则 | `id` autoincrement | enabled, group, sort_order | 正文替换 |
| `cookies` | Android `Cookie` | 域名 cookie | `url` | — | 书源请求状态 |
| `cache_entries` | Android `Cache` | KV 缓存 | `key` | — | 通用缓存 |
| `txtTocRules` | Android `TxtTocRule` | TXT 目录规则 | `id` (Int64) | enable, serial_number | 本地书目录识别 |
| `searchBooks` | Android `SearchBook` | 搜索结果暂存 | `book_url` | book_url(unique), origin, time | FK → book_sources ON DELETE CASCADE |
| `readRecord` | Android `ReadRecord` | 阅读时长记录 | `(device_id, book_name)` | book_name | — |

### C3 移除的 out-of-scope 表
以下表因超出当前迁移范围（找书→管理书→文本阅读）而被移除，将在对应功能批次中按需重建：
| 表 | 移除原因 | 预计批次 |
|---|---|---|
| `httpTTS` | TTS/朗读不迁移 | skipped |
| `dictRules` | 字典不迁移 | skipped |
| `ruleSubs` | 规则订阅不迁移 | skipped |
| `rssArticles` | RSS 阅读不迁移 | skipped |
| `rssReadRecords` | RSS 阅读不迁移 | skipped |
| `rssSources` | RSS 阅读不迁移 | skipped |
| `rssStars` | RSS 阅读不迁移 | skipped |
| `servers` | WebDav 服务器配置 | C11/I13 |
| `keyboardAssists` | 桌面键盘辅助 | I10/G9 |

## 字段映射说明
- 时间字段统一使用 `DateTimeMillisecondsConverter`。
- 布尔字段使用 `BoolIntConverter`，保持 SQLite 0/1 语义。
- 规则 JSON 字段使用 C6 typed TypeConverter 存储（`SearchRuleConverter` 等），对应 freezed 嵌套模型（`SearchRule` 等），对齐 Android Room TypeConverters 的 Gson JSON 格式。
- 书源类型字段（`source_type`、`type`）使用 `BookSourceTypeConverter`，Dart 类型为 `BookSourceType` 枚举。
- Int64 字段（`id`、`time` 等）使用 `int64()` drift 列类型。
- `Book.group` 原 Android 是 `Long` 位标记；Flutter 保留 `books.group_id` + `book_group_members` 支持多分组。
- 原 Android `chapters` 表在 Flutter 命名为 `book_chapters`。
- `BookSource` 规则子实体（BookInfoRule/ContentRule/ExploreRule/SearchRule/TocRule/ReviewRule）作为 freezed 嵌套模型存储，与原 Room TypeConverters 一致；`include_if_null: false` 对齐 Gson 行为。

## 忽略与 out-of-scope 字段
- `Book.ReadConfig.ttsEngine`、`readSimulating`、`openCredits`、`closeCredits`、`playMode`、`playSpeed` 未进入 ReadConfig 模型：TTS/听书/音频 out-of-scope。
- `BookChapter.imgUrl`、`lyric`、`danmaku` 未进入 schema：漫画/歌词/弹幕 out-of-scope。
- `BookChapter.resourceUrl` 保留为可空文本字段，仅作兼容占位。
- `BookSource.bookSourceType` 保留为 `BookSourceType` 枚举（`source_type` 列），`audio`/`image`/`video` 值保留用于数据库兼容，后续仅处理文本源。
- `ContentRule.subContent` 字段保留（通用副文用途），歌词专属用途 out-of-scope。

## 后续批次边界
- C4 已实现 15 个核心 DAO（见 `docs/database.md` 的 C4 DAO 清单）。
- C5：DAO batch 2，为 C4 已有 DAO 添加高级查询/分页/聚合/批量操作（不新增表、不新增 DAO、不修改 schema）。
- C6：复杂业务 TypeConverter / 嵌套 model。
- C7-C9：Room v1-v89 迁移映射、schema diff、LegacyDbImporter。
- C10：SharedPreferences / settings。
- C11：备份恢复数据兼容（含 servers 表）。

## C7 legacy Room v89 schema mapping

C7 建立了 legacy Room v89 schema 的 Dart 元数据（`lib/data/database/legacy/`），描述旧 Android 数据库的 22 个 relations（21 表 + 1 视图）及其字段映射。

### legacy schema version
- `legacyRoomSchemaVersion = 89`
- Flutter drift `schemaVersion` 保持 `3`，未被改成 89

### legacy → Flutter 表名映射
| legacy Room 表 | Flutter drift 表 | scope |
|---|---|---|
| books | books | inScope |
| book_groups | book_groups | inScope |
| book_sources | book_sources | inScope |
| chapters | book_chapters | inScope（重命名）|
| replace_rules | replace_rules | inScope |
| searchBooks | searchBooks | inScope |
| search_keywords | search_history | inScope（重命名）|
| cookies | cookies | inScope |
| bookmarks | bookmarks | inScope |
| txtTocRules | txtTocRules | inScope |
| readRecord | readRecord | inScope |
| caches | cache_entries | inScope（重命名）|
| httpTTS | — | outOfScope（TTS）|
| rssSources | — | outOfScope（RSS）|
| rssArticles | — | outOfScope（RSS）|
| rssReadRecords | — | outOfScope（RSS）|
| rssStars | — | outOfScope（RSS）|
| dictRules | — | outOfScope（字典）|
| ruleSubs | — | outOfScope（规则订阅）|
| book_sources_part | — | outOfScope（view）|
| servers | — | deferred（C11/I13）|
| keyboardAssists | — | deferred（I10/G9）|

### 后续批次
- C8：基于 `legacyRoomSchema` 遍历 in-scope 表，对比 `flutterTargetTableNames()` 与实际 drift schema，生成 schema diff 报告。部分 in-scope 字段标记为 `deferredToLaterBatch`（如 books.readConfig/variable 等），C8 需决定是否扩展 Flutter schema 或在导入时丢弃。
- C9：LegacyDbImporter 基于 `columnMappings()` 遍历旧列→新列映射，对 out-of-scope 表跳过，对 deferred 表跳过或按需扩展。
