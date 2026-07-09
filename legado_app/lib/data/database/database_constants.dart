/// Database constants for the Flutter drift database.
abstract final class DatabaseConstants {
  static const int currentSchemaVersion = 2;
  static const String databaseFileName = 'legado_flutter.sqlite';
  static const String appMetadataTableName = 'app_metadata';
  static const String schemaVersionMetadataKey = 'schema_version';
  static const String bookSourcesTableName = 'book_sources';
  static const String booksTableName = 'books';
  static const String bookGroupsTableName = 'book_groups';
  static const String bookGroupMembersTableName = 'book_group_members';
  static const String bookChaptersTableName = 'book_chapters';
  static const String bookChapterContentsTableName = 'book_chapter_contents';
  static const String bookmarksTableName = 'bookmarks';
  static const String readingProgressTableName = 'reading_progress';
  static const String searchHistoryTableName = 'search_history';
}
