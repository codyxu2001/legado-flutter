import 'package:drift/drift.dart';

import 'converters/book_source_type.dart';
import 'converters/rule_models.dart';
import 'converters/rule_type_converters.dart';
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
import 'tables/read_records.dart';
import 'tables/reading_progress.dart';
import 'tables/replace_rules.dart';
import 'tables/search_books.dart';
import 'tables/search_history.dart';
import 'tables/txt_toc_rules.dart';

part 'app_database.g.dart';
part 'daos/app_metadata_dao.dart';
part 'daos/book_dao.dart';
part 'daos/book_chapter_content_dao.dart';
part 'daos/book_chapter_dao.dart';
part 'daos/book_group_dao.dart';
part 'daos/book_group_member_dao.dart';
part 'daos/book_source_dao.dart';
part 'daos/bookmark_dao.dart';
part 'daos/cache_dao.dart';
part 'daos/cookie_dao.dart';
part 'daos/read_record_dao.dart';
part 'daos/reading_progress_dao.dart';
part 'daos/replace_rule_dao.dart';
part 'daos/search_book_dao.dart';
part 'daos/search_keyword_dao.dart';
part 'daos/txt_toc_rule_dao.dart';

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
  ],
  daos: <Type>[
    AppMetadataDao,
    BookDao,
    BookChapterContentDao,
    BookChapterDao,
    BookGroupDao,
    BookGroupMemberDao,
    BookSourceDao,
    BookmarkDao,
    CacheDao,
    CookieDao,
    ReadRecordDao,
    ReadingProgressDao,
    ReplaceRuleDao,
    SearchBookDao,
    SearchKeywordDao,
    TxtTocRuleDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => DatabaseConstants.currentSchemaVersion;

  @override
  MigrationStrategy get migration => createDatabaseMigrationStrategy(this);
}
