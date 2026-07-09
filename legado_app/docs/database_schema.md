# 数据库表映射（C2 核心表 schema）

> 范围 v2：找书 → 管理书 → 文本阅读。C2 只建立 drift schema，不实现业务 DAO、Repository、旧库导入、网络、JS、规则解析或阅读器。

## 版本策略
- 当前 drift `schemaVersion = 2`，来自 `DatabaseConstants.currentSchemaVersion`。
- C1 是 `schemaVersion = 1`，仅 `app_metadata`。
- C2 新增核心表后提升到 `2`，`onUpgrade` 只负责 C1→C2 创建新增表。
- drift schemaVersion 不是 Room v89；Room v89 仍属于后续 `LegacyDbImporter` / 旧库兼容映射问题。

## 表清单
| 表 | 来源 | 用途 | 主键 | 唯一键/索引 |
|---|---|---|---|---|
| `book_sources` | Android `BookSource` / `book_sources` | 书源管理、搜索、详情、目录、正文规则配置 | `id` autoincrement | `UNIQUE(source_url)`；`source_url`、`enabled`、`source_group` |
| `books` | Android `Book` / `books` | 书架与文本阅读入口 | `book_url` | `UNIQUE(name, author)`；`origin`、`group_id`、`last_read_time` |
| `book_groups` | Android `BookGroup` / `book_groups` | 书架分组 | `id` | `UNIQUE(name)`；`group_order` |
| `book_group_members` | Android `Book.group` 位标记能力的 Flutter 关系化扩展 | 书籍与分组多对多关系 | `(book_url, group_id)` | `book_url`、`group_id` |
| `book_chapters` | Android `BookChapter` / 原 Room 表 `chapters` | 目录章节元数据 | `id` autoincrement | `UNIQUE(book_url, chapter_url)`；`UNIQUE(book_url, chapter_index)`；`book_url`、`chapter_url` |
| `book_chapter_contents` | Android `BookHelp.saveText/getContent` 文件缓存能力 | 文本正文缓存 | `id` autoincrement | `UNIQUE(book_url, chapter_url)`；`book_url, chapter_index` |
| `bookmarks` | Android `Bookmark` / `bookmarks` | 文本阅读书签 | `id` autoincrement | `book_url`；`book_url, chapter_index` |
| `reading_progress` | Android `Book` 当前进度字段 + 阅读器未来写入能力 | 阅读进度 schema | `book_url` | `updated_at` |
| `search_history` | Android `SearchKeyword` / `search_keywords` | 找书搜索历史 | `keyword` | `last_search_time` |

## 字段映射说明
- 时间字段统一使用 `DateTimeMillisecondsConverter`。
- 布尔字段在核心表中使用 `BoolIntConverter`，保持 SQLite 0/1 语义。
- 规则 JSON 字段使用 `JsonMapConverter` 存储，不引入业务 rule model。
- `Book.group` 原 Android 是 `Long` 位标记；Flutter C2 保留 `books.group_id` 兼容单分组入口，并新增 `book_group_members` 支持多分组扩展。旧位标记到关系表的映射留给 LegacyDbImporter。
- 原 Android `chapters` 表在 Flutter C2 命名为 `book_chapters`，便于和其他核心表保持稳定前缀；映射差异已记录。
- 原 Android 正文缓存主要是文件能力，C2 新增 `book_chapter_contents` 仅作为 Flutter 文本正文缓存 schema，不代表读取或迁移旧文件。

## 忽略与 out-of-scope 字段
- `Book.ReadConfig.ttsEngine`、`openCredits`、`closeCredits`、`playMode`、`playSpeed` 未进入 C2 schema：TTS/听书/音频 out-of-scope。
- `BookChapter.imgUrl`、变量中的 `lyric` / `danmaku` 未进入 C2 schema：漫画封面/视频封面、歌词、弹幕 out-of-scope。
- `BookChapter.resourceUrl` 保留为可空文本字段，仅作兼容占位；C2 不实现音频/视频资源处理。
- `BookSource.bookSourceType` 保留为 `source_type`，但 C2 UI/Repository 尚不存在，后续仅处理文本源。
- `HttpTTS`、RSS、DictRule、RuleSub 等非文本阅读主链路表不在 C2 建立，留给后续计划或保持 skipped/out-of-scope。

## 后续批次边界
- C3：剩余表 schema，是否包含兼容表按范围文档再确认。
- C4/C5：DAO batch，不在 C2 实现。
- C6：复杂业务 TypeConverter / 嵌套 model，不在 C2 实现。
- C7-C9：Room v89 迁移映射、schema diff、LegacyDbImporter；C2 不读取旧 Android 数据库。
