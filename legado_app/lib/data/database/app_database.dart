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
import 'tables/reading_progress.dart';
import 'tables/search_history.dart';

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
