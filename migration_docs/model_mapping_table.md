# 数据模型映射表 — Kotlin Entity → Dart Model → drift Table

> 阶段：第四阶段
> 覆盖 Room 27 实体 + 规则子实体 + BaseSource 抽象。
> 字段来源：实际源码勘察（部分字段已确认，未确认标“待确认”）。
> 映射：Kotlin data class → Dart freezed model + drift Table；nullability/默认值一一对应。

## 1. 实体总览（27）

| # | Kotlin 实体 | 源 | drift Table | Dart Model | 主键 | 备注 |
|---|---|---|---|---|---|---|
| 1 | Book | data/entities/Book.kt | books | Book | tocUrl | 含嵌套 ReadConfig(TypeConverter) |
| 2 | BookChapter | BookChapter.kt | book_chapters | BookChapter | (url+index) | 章节元数据 |
| 3 | BookChapterReview | BookChapterReview.kt | book_chapter_reviews | BookChapterReview | — | 待确认 |
| 4 | BookGroup | BookGroup.kt | book_groups | BookGroup | groupId | 书架分组 |
| 5 | Bookmark | Bookmark.kt | bookmarks | Bookmark | id | 书签 |
| 6 | BookProgress | BookProgress.kt | book_progress | BookProgress | — | WebDav 同步进度 |
| 7 | BookSource | BookSource.kt | book_sources | BookSource | bookSourceUrl | extends BaseSource |
| 8 | BookSourcePart | BookSourcePart.kt | book_source_parts | BookSourcePart | — | 待确认 |
| 9 | BaseBook | BaseBook.kt | —（抽象） | BaseBook（abstract/mixin） | — | Book/ SearchBook 共有 |
| 10 | Cache | Cache.kt | caches | Cache | key | 带过期 |
| 11 | Cookie | Cookie.kt | cookies | Cookie | url | 按域名 |
| 12 | DictRule | DictRule.kt | dict_rules | DictRule | name | 字典规则 |
| 13 | HttpTTS | HttpTTS.kt | http_tts | HttpTTS | id | extends BaseSource |
| 14 | KeyboardAssist | KeyboardAssist.kt | keyboard_assists | KeyboardAssist | — | 键盘辅助 |
| 15 | ReadRecord | ReadRecord.kt | read_records | ReadRecord | — | 阅读记录 |
| 16 | ReadRecordShow | ReadRecordShow.kt | read_record_shows | ReadRecordShow | — | 展示用 |
| 17 | ReplaceBook | ReplaceBook.kt | replace_books | ReplaceBook | — | 待确认 |
| 18 | ReplaceRule | ReplaceRule.kt | replace_rules | ReplaceRule | id | 替换规则 |
| 19 | RssArticle | RssArticle.kt | rss_articles | RssArticle | origin+originOrder | extends BaseRssArticle |
| 20 | BaseRssArticle | BaseRssArticle.kt | —（抽象） | BaseRssArticle | — | 共有 |
| 21 | RssReadRecord | RssReadRecord.kt | rss_read_records | RssReadRecord | — | — |
| 22 | RssSource | RssSource.kt | rss_sources | RssSource | sourceUrl | RSS 源 |
| 23 | BaseSource | BaseSource.kt | —（抽象/mixin） | BaseSource（mixin） | — | concurrentRate/loginUrl/loginUi/header/enabledCookieJar/jsLib |
| 24 | RssStar | RssStar.kt | rss_stars | RssStar | — | RSS 收藏 |
| 25 | RuleSub | RuleSub.kt | rule_subs | RuleSub | id | 规则订阅 |
| 26 | SearchBook | SearchBook.kt | search_books | SearchBook | — | extends BaseBook；带过期 |
| 27 | SearchKeyword | SearchKeyword.kt | search_keywords | SearchKeyword | word | 搜索关键词历史 |
| 28 | Server | Server.kt | servers | Server | — | 待确认 |
| 29 | TxtTocRule | TxtTocRule.kt | txt_toc_rules | TxtTocRule | id | txt 目录规则 |

> 规则子实体（data/entities/rule）：BookInfoRule、ContentRule、ExploreRule、SearchRule、TocRule、ReviewRule（待确认全集）→ 作为 BookSource 内嵌 TypeConverter JSON（与原一致）或独立表，待确认。

## 2. 关键实体字段映射（已确认）

### 2.1 Book（extends BaseBook）
| Kotlin 字段 | 类型 | 默认 | Dart/drift |
|---|---|---|---|
| tocUrl (PK) | String | "" | TEXT PRIMARY KEY |
| origin | String | BookType.localTag | TEXT |
| originName | String | "" | TEXT |
| customTag | String? | null | TEXT NULL |
| coverUrl | String? | null | TEXT NULL |
| customCoverUrl | String? | null | TEXT NULL |
| intro | String? | null | TEXT NULL |
| customIntro | String? | null | TEXT NULL |
| charset | String? | null | TEXT NULL |
| type | Int | BookType.text | INT |
| group | Long | 0 | INT64（位标记分组） |
| latestChapterTitle | String? | null | TEXT NULL |
| latestChapterTime | Long | now | INT64 |
| lastCheckTime | Long | now | INT64 |
| lastCheckCount | Int | 0 | INT |
| totalChapterNum | Int | 0 | INT |
| durChapterTitle | String? | null | TEXT NULL |
| durChapterIndex | Int | 0 | INT |
| durVolumeIndex | Int | 0 | INT |
| chapterInVolumeIndex | Int | 0 | INT |
| durChapterPos | Int | 0 | INT |
| durChapterTime | Long | now | INT64 |
| canUpdate | Boolean | true | BOOL |
| order | Int | 0 | INT |
| originOrder | Int | 0 | INT |
| readConfig | ReadConfig? | null | TEXT(JSON) TypeConverter |
| syncTime | Long | 0 | INT64 |
| downloadUrls | List<String>? | null | TEXT(JSON) TypeConverter |
| 计算属性 lastChapterIndex / config | — | — | getter |

> ReadConfig 嵌套（reverseToc/pageAnim/reSegment/imageStyle/useReplaceRule/delTag/ttsEngine/splitLongChapter/readSimulating/startDate/startChapter/dailyChapters/openCredits/closeCredits...）→ freezed 嵌套 model + drift TypeConverter（JSON）。

### 2.2 BookChapter
url/title/isVolume/baseUrl/bookUrl/index/isVip/isPay/resourceUrl/tag/wordCount/start/end/startFragmentId/endFragmentId/variable/imgUrl/titleMD5 + 计算属性 displayTitle → 字段一一对应；start/end 为 Int64（章节位置）。

### 2.3 BookSource（extends BaseSource）
bookSourceUrl(PK)/bookSourceName/bookSourceGroup/bookSourceType(Int)/bookUrlPattern/customOrder(Int,default0)/enabled(Bool,default1)/enabledExplore(Bool,default1) + BaseSource 字段 + 规则字段（search/explore/bookInfo/toc/content/review/... 以 JSON TypeConverter 嵌套规则子实体）。

### 2.4 BaseSource（mixin，共有字段）
| 字段 | 类型 |
|---|---|
| concurrentRate | String? |
| loginUrl | String? |
| loginUi | String? |
| header | String? |
| enabledCookieJar | Boolean? |
| jsLib | String? |

### 2.5 RssSource
sourceUrl(PK)/sourceName/sourceIcon/sourceGroup/sourceComment/enabled(Bool)/variableComment/loginCheckJs/coverDecodeJs/sortUrl/singleUrl(Bool)/articleStyle(Int)/ruleArticles/ruleNextPage/ruleTitle/rulePubDate/ruleDescription/ruleImage/ruleLink + BaseSource。

### 2.6 ReplaceRule
id(PK,Long)/name/group/pattern/replacement/scope/scopeTitle(Bool)/scopeContent(Bool,default true)/excludeScope/isEnabled(Bool,default true)/isRegex(Bool,default true)/timeoutMillisecond(Long,default3000)/order(Int,default MIN_VALUE) + 计算属性 regex（lazy）。

### 2.7 HttpTTS（extends BaseSource）
id(PK,Long)/name/url/contentType/concurrentRate(default"0")/loginUrl/loginUi + BaseSource。

### 2.8 DictRule
name(PK)/urlRule/showRule/enabled(Bool,default true)/sortNumber(Int,default0)。

## 3. 规则子实体（data/entities/rule）
BookInfoRule / ContentRule / ExploreRule / SearchRule / TocRule / ReviewRule（待确认全集）→ 多为纯数据类（String 规则字段），作为 BookSource 的 JSON 嵌套 TypeConverter（与原 Room TypeConverters 一致）。映射为 freezed 嵌套 model。

## 4. TypeConverter 映射
| Kotlin TypeConverter | drift TypeConverter |
|---|---|
| BookSource.Converters（规则 JSON） | jsonEncode/Decode 规则子实体 |
| ReadConfig（JSON） | jsonEncode/Decode ReadConfig |
| List<String>（downloadUrls） | jsonEncode/Decode List<String> |
| 枚举（BookSourceType.Type） | int↔enum |

## 5. DAO 映射（21 → drift @DriftAccessor）
BookDao/BookChapterDao/BookGroupDao/BookmarkDao/BookSourceDao/CacheDao/CookieDao/DictRuleDao/HttpTTSDao/KeyboardAssistsDao/ReadRecordDao/ReplaceRuleDao/RssArticleDao/RssReadRecordDao/RssSourceDao/RssStarDao/RuleSubDao/SearchBookDao/SearchKeywordDao/ServerDao/TxtTocRuleDao → 各自 drift DAO，方法（insert/delete/update/get/byXxx/liveFlow→Stream）一一对应。原 Room `Flow<List<X>>` → drift `watch()`（Stream）。

## 6. Room Migration → drift Migration
- 当前 Room version=**89**，~34 迁移函数（DatabaseMigrations.kt）。
- 策略：drift 从 v1 起步，逐条翻译 Room 迁移为 `Migration`（`m.addColumn`/`m.alterTable`/自定义 SQL）。新装走 `onCreate`（建最新 schema）；老用户走 `onUpgrade` 链。
- **新 Flutter 用户**：drift schema 直接 v89（onCreate 建全表）。
- **Android 老用户**：LegacyDbImporter 读原 io.legado.app SQLite → 映射导入 drift（见 flutter_architecture §6）。
- 验证：drift `drift_dev schema` 导出 + `verifySelfDart` 单测；对比 app/schemas JSON。

## 7. 配置/KV 映射（C10 实现）
- SharedPreferences → `shared_preferences` 2.5.5（普通配置 `SettingsStore`）。
- 敏感配置（WebDAV 密码）→ `flutter_secure_storage` 9.2.2（`SecureSettingsStore`）。
- PreferKey 常量与原 Android `PreferKey.kt` 一一对应，分 5 种 scope：
  - `normal`：写入 `SettingsStore`（约 90 个 key，覆盖 AppConfig/ReadBookConfig/ThemeStore 全部 MVP 字段）。
  - `sensitive`：仅 `web_dav_password`，写入 `SecureSettingsStore`，不得降级明文。
  - `outOfScope`：TTS（appTtsEngine/ttsSpeechRate 等 11 个）+ 漫画（comicStyleSelect/mangaPreDownloadNum 等 15 个）+ 音视频（videoSetting/audioPlayWakeLock）+ RSS（showRss），仅映射记录，不进入正式 API。
  - `deferred` / `deprecated`：用途待确认，不猜用途。
- `ReadBookConfig` 以 JSON 字符串存（默认值对齐 Android `DefaultData.readConfigs[0]`），42 个字段，删除 TTS/朗读/漫画字段；`fromJson` 对数值字段范围 clamp（textSize[6,96] / lineSpacingExtra[0,64] / paragraphSpacing[0,64] / letterSpacing[0.0,2.0] / bgAlpha[0,100] 等）。
- `ThemeStore` themeMode："0"system/"1"light/"2"dark/"3"EInk；EInk 映射为 `ThemeMode.light` + `isEInkMode=true`。
- `AppConfig` 覆盖 MVP 范围通用配置（language/fontScale/userAgent/themeMode/clickAction/bookshelf/network/sync/export/import/翻页/亮度/WebDAV 非敏感字段），不含 TTS/音视频/漫画/RSS/字典字段。

## 8. 待确认
- 规则子实体全集（ReviewRule 等）。
- BookChapterReview/BookSourcePart/ReplaceBook/Server 字段。
- 每条 Room 迁移 SQL（v1..v89）逐条翻译。
- group(Long 位标记) 的位运算语义。
- Int64 在 JS 引擎边界（number 精度）处理。

---

# 范围变更 v2（仅「找书 → 管理书 → 文本阅读」链路）

> 2026/07 范围缩减。数据库兼容策略：不盲目删除混用字段/表，保留兼容旧数据，UI 不暴露。

## 纯专用实体（out-of-scope，不进入新功能域）
- **HttpTTS**（纯 HTTP TTS）：表保留兼容（只读或忽略），UI 不暴露。HttpTTSDao 保留兼容但不接 UI。
- 漫画/音频/视频专用数据：原项目无独立漫画/音频/视频实体表（漫画走 Book.type=漫画 + 章节图片；音频走 Book.type=音频 + resourceUrl）。Book.type 字段保留兼容；UI 只处理文本类型(type=text)，音频/漫画类型书籍不打开阅读（out-of-scope）。

## 混用字段（保留兼容，UI 不暴露）
- `Book.ReadConfig.ttsEngine` / `openCredits` / `closeCredits` / `splitLongChapter` / `readSimulating`：保留字段兼容旧数据，阅读设置 UI 不暴露 TTS 相关。
- `Book.type`：保留；UI 仅处理文本类型。
- `BookChapter.resourceUrl`（音频真实URL）：保留字段，UI 不用。

## LegacyDbImporter 策略
- 导入旧库：保留书籍/书架/书源/章节/正文缓存/阅读进度/阅读设置/搜索历史/书源分组/替换规则/txt规则/备份相关数据。
- **不导入**：纯漫画数据（无独立表，按 Book.type 过滤跳过漫画书）、HttpTTS 表（可选只读兼容或跳过，不影响迁移）、TTS/朗读设置（跳过 ttsEngine 等字段值，字段保留空）。
- 避免迁移失败：按表过滤，跳过/忽略 out-of-scope 数据；字段缺失用默认值；不因 HttpTTS/漫画书导致整体导入失败。
- 保留表结构兼容但不暴露 UI：drift schema 可保留 HttpTTS 表定义（兼容），UI/Repository 不提供 CRUD 入口。

## 保留实体（核心链路）
Book、BookChapter、BookGroup、Bookmark、BookSource(+规则子实体)、BookSourcePart、Cache、Cookie、ReplaceRule、TxtTocRule、SearchBook、SearchKeyword、ReadRecord(阅读时长,非朗读)、Bookmark、RuleSub(若书源订阅共用)、Backup 相关。

## C7 勘误：非持久化对象标注

C7 只读参考原 Android `AppDatabase.kt` @Database 注解后确认，以下 data class **没有 @Entity 注解，不是 Room 持久化对象**，不进入数据库，不需要 LegacyDbImporter 处理：

| data class | 实际用途 | model_mapping_table 原标注 | C7 勘误 |
|---|---|---|---|
| BookChapterReview | 段评关联（未启用 @Entity） | book_chapter_reviews 表 | 非持久化，无表 |
| ReplaceBook | 替换书籍临时对象（非 @Entity） | replace_books 表 | 非持久化，无表 |
| BookProgress | WebDav 同步进度（非 @Entity） | book_progress 表 | 非持久化，无表 |
| ReadRecordShow | 阅读记录展示（非 @Entity） | read_record_shows 表 | 非持久化，无表 |
| BaseBook | 抽象基类（非 @Entity） | —（抽象） | 确认非持久化 |
| BaseSource | 抽象 mixin（非 @Entity） | —（抽象/mixin） | 确认非持久化 |
| BaseRssArticle | 抽象基类（非 @Entity） | —（抽象） | 确认非持久化 |

### C7 实际持久化对象清单（22）
来源：`AppDatabase.kt` @Database(version=89, entities=[21], views=[1])

**21 张 @Entity 表**：
Book / BookGroup / BookSource / BookChapter / ReplaceRule / SearchBook / SearchKeyword / Cookie / RssSource / Bookmark / RssArticle / RssReadRecord / RssStar / TxtTocRule / ReadRecord / HttpTTS / Cache / RuleSub / DictRule / KeyboardAssist / Server

**1 个 @DatabaseView**：
BookSourcePart（viewName=book_sources_part，SELECT from book_sources）

### C7 legacyRoomSchema 覆盖
C7 的 `legacyRoomSchema`（`lib/data/database/legacy/legacy_room_schema.dart`）完整覆盖上述 22 个 relations，不包含非持久化对象。

## C9 LegacyDbImporter 特殊转换映射

C9 实现了以下特殊转换，不修改 C7 mapping 元数据，而是在 importer 中处理：

### chapters 复合键 → autoIncrement + UNIQUE
- legacy: `chapters` 复合主键 `(url, bookUrl)`
- Flutter: `book_chapters` autoIncrement `id` + `UNIQUE(book_url, chapter_url)`
- 策略: `INSERT ... ON CONFLICT(book_url, chapter_url) DO UPDATE`（upsert）
- legacy `url` → `chapter_url`，legacy `bookUrl` → `book_url`

### bookmarks bookName/bookAuthor → bookUrl FK lookup
- legacy: `bookmarks` 有 `bookName` + `bookAuthor`（无 `bookUrl` 列）
- Flutter: `bookmarks` 有 `book_url` FK → `books(book_url)` ON DELETE CASCADE
- 策略: 导入时按 `(bookName, bookAuthor)` 在已导入 `books` 表中查找 `book_url`；未找到则跳过并记录 field loss
- 依赖: books 表必须在 bookmarks 之前导入（schema 顺序保证）

### bookmarks time PK → autoIncrement + created_at
- legacy: `bookmarks.time`（Long PK）
- Flutter: `bookmarks.id`（Int autoIncrement）+ `created_at` / `updated_at`（DateTime milliseconds）
- 策略: `time` 不硬塞进新 `id`，映射到 `created_at` 和 `updated_at`

### bookmarks 幂等策略
- 策略: pre-check `(book_url, chapter_index, position)`，已存在则 skip

### replace_rules 幂等策略（C9-fix2）
- 策略: 内容指纹预检查（所有 legacy-mapped 业务字段，排除 autoIncrement id）
- 指纹字段: name, group, pattern, replacement, scope, exclude_scope, scope_title, scope_content, enabled, is_regex, timeout_millisecond, sort_order
- 存在相同指纹的行则跳过；不新增 UNIQUE 约束

### 表名映射
- `chapters` → `book_chapters`
- `search_keywords` → `search_history`
- `caches` → `cache_entries`

### 跳过的表（out-of-scope / deferred）
- out-of-scope: httpTTS / rssSources / rssArticles / rssReadRecords / rssStars / dictRules / ruleSubs / book_sources_part
- deferred: servers / keyboardAssists

### 非导入对象（Flutter-native 表，无 legacy 对应表）
- book_chapter_contents: Flutter 新增，legacy 使用文件系统存储正文；不属于 C9 SQLite 导入范围，留给后续文件迁移或 C11/J 阶段

### 派生导入对象（C9-fix3：从 legacy 字段派生）
- book_group_members: 从 legacy `Book.group` 位掩码派生（`bitmask & groupId > 0`）。依赖 books + book_groups 先导入。
- reading_progress: 从 legacy Book 阅读字段派生：
  - `durChapterIndex` → `chapter_index`
  - `durChapterPos` → `position`
  - `durChapterTime` → `updated_at`
  - `chapterUrl` → null（legacy 无对应字段）
  - `pageIndex`/`pageCount`/`progress` → 默认值 0（legacy 无对应字段）
  - 仅对有阅读数据的书创建进度行
  - 非破坏性：若目标 `updated_at >= legacy last_read_time` 则跳过

### 派生步骤顺序（C9-fix3）
1. derive_book_group_members (order=1, depends on: books, book_groups)
2. derive_reading_progress (order=2, depends on: books, chapters)


