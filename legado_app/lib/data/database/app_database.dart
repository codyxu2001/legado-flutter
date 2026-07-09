import 'package:drift/drift.dart';

import 'database_constants.dart';
import 'database_migrations.dart';
import 'database_type_converters.dart';
import 'tables/app_metadata.dart';
import 'tables/book_chapter_contents.dart';
import 'tables/book_chapters.dart';
import 'tables/book_group_members.dart';
import 'tables/book_groups.dart';
import 'tables/book_sources.dart';
import 'tables/bookmarks.dart';
import 'tables/books.dart';
import 'tables/cache_entries.dart';
import 'tables/cookies.dart';
import 'tables/dict_rules.dart';
import 'tables/http_tts.dart';
import 'tables/keyboard_assists.dart';
import 'tables/read_records.dart';
import 'tables/reading_progress.dart';
import 'tables/replace_rules.dart';
import 'tables/rss_articles.dart';
import 'tables/rss_read_records.dart';
import 'tables/rss_sources.dart';
import 'tables/rss_stars.dart';
import 'tables/rule_subs.dart';
import 'tables/search_books.dart';
import 'tables/search_history.dart';
import 'tables/servers.dart';
import 'tables/txt_toc_rules.dart';

part 'app_database.g.dart';
part 'daos/app_metadata_dao.dart';

@DriftDatabase(
  tables: <Type>[
    AppMetadata,
    BookSources,
    Books,
    BookGroups,
    BookGroupMembers,
    BookChapters,
    BookChapterContents,
    Bookmarks,
    ReadingProgress,
    SearchHistory,
    ReplaceRules,
    Cookies,
    CacheEntries,
    TxtTocRules,
    SearchBooks,
    ReadRecords,
    HttpTTS,
    Servers,
    DictRules,
    KeyboardAssists,
    RuleSubs,
    RssArticles,
    RssReadRecords,
    RssSources,
    RssStars,
  ],
  daos: <Type>[AppMetadataDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => DatabaseConstants.currentSchemaVersion;

  @override
  MigrationStrategy get migration => createDatabaseMigrationStrategy(this);
}
