# 数据库表映射（C2+C3 schema）

> 范围 v2：找书 → 管理书 → 文本阅读。C2 建立核心表，C3 建立剩余表。drift schema 不实现业务 DAO、Repository、旧库导入、网络、JS、规则解析或阅读器。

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

### C3 剩余表
| 表 | 来源 | 用途 | 主键 | 索引 | 备注 |
|---|---|---|---|---|---|
| `replace_rules` | Android `ReplaceRule` | 替换规则 | `id` autoincrement | enabled, group, sort_order | — |
| `cookies` | Android `Cookie` | 域名 cookie | `url` | — | — |
| `cache_entries` | Android `Cache` | KV 缓存 | `key` | — | — |
| `txtTocRules` | Android `TxtTocRule` | TXT 目录规则 | `id` (Int64) | enable, serial_number | — |
| `searchBooks` | Android `SearchBook` | 搜索结果暂存 | `book_url` | book_url(unique), origin, time | FK → book_sources ON DELETE CASCADE |
| `readRecord` | Android `ReadRecord` | 阅读时长记录 | `(device_id, book_name)` | book_name | — |
| `httpTTS` | Android `HttpTTS` | HTTP TTS 源 | `id` (Int64) | — | 兼容保留，UI 不暴露 |
| `servers` | Android `Server` | WebDav 服务器 | `id` (Int64) | — | — |
| `dictRules` | Android `DictRule` | 字典规则 | `name` | — | out-of-scope，schema 兼容 |
| `keyboardAssists` | Android `KeyboardAssist` | 键盘辅助 | `(type, key)` | — | — |
| `ruleSubs` | Android `RuleSub` | 规则订阅 | `id` (Int64) | type, auto_update | — |
| `rssArticles` | Android `RssArticle` | RSS 文章 | `(origin, link, sort)` | origin | out-of-scope |
| `rssReadRecords` | Android `RssReadRecord` | RSS 阅读记录 | `record` | origin | out-of-scope |
| `rssSources` | Android `RssSource` | RSS 源 | `source_url` | source_url, enabled | out-of-scope |
| `rssStars` | Android `RssStar` | RSS 收藏 | `(origin, link)` | — | out-of-scope |

## 字段映射说明
- 时间字段统一使用 `DateTimeMillisecondsConverter`。
- 布尔字段使用 `BoolIntConverter`，保持 SQLite 0/1 语义。
- 规则 JSON 字段使用 `JsonMapConverter` 存储，不引入业务 rule model。
- Int64 字段（`id`、`time` 等）使用 `int64()` drift 列类型。
- `Book.group` 原 Android 是 `Long` 位标记；Flutter 保留 `books.group_id` + `book_group_members` 支持多分组。
- 原 Android `chapters` 表在 Flutter 命名为 `book_chapters`。
- `BookSource` 规则子实体（BookInfoRule/ContentRule/ExploreRule/SearchRule/TocRule/ReviewRule）作为 JSON 嵌套存储，与原 Room TypeConverters 一致。

## 忽略与 out-of-scope 字段
- `Book.ReadConfig.ttsEngine`、`openCredits`、`closeCredits`、`playMode`、`playSpeed` 未进入 schema：TTS/听书/音频 out-of-scope。
- `BookChapter.imgUrl`、`lyric`、`danmaku` 未进入 schema：漫画/歌词/弹幕 out-of-scope。
- `BookChapter.resourceUrl` 保留为可空文本字段，仅作兼容占位。
- `BookSource.bookSourceType` 保留为 `source_type`，后续仅处理文本源。
- `HttpTTS` 表保留兼容定义，UI 不暴露。
- `DictRule`、`Rss*` 表保留 schema 兼容，本轮 UI 不暴露，不建 Repository 入口。

## 后续批次边界
- C4/C5：DAO batch，不在 C2/C3 实现。
- C6：复杂业务 TypeConverter / 嵌套 model。
- C7-C9：Room v1-v89 迁移映射、schema diff、LegacyDbImporter。
- C10：SharedPreferences / settings。
- C11：备份恢复数据兼容。
