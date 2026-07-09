/// Database constants for the Flutter drift database.
abstract final class DatabaseConstants {
  static const int currentSchemaVersion = 3;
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
  static const String replaceRulesTableName = 'replace_rules';
  static const String cookiesTableName = 'cookies';
  static const String cacheEntriesTableName = 'cache_entries';
  static const String txtTocRulesTableName = 'txtTocRules';
  static const String searchBooksTableName = 'searchBooks';
  static const String readRecordsTableName = 'readRecord';
  static const String httpTTSTableName = 'httpTTS';
  static const String serversTableName = 'servers';
  static const String dictRulesTableName = 'dictRules';
  static const String keyboardAssistsTableName = 'keyboardAssists';
  static const String ruleSubsTableName = 'ruleSubs';
  static const String rssArticlesTableName = 'rssArticles';
  static const String rssReadRecordsTableName = 'rssReadRecords';
  static const String rssSourcesTableName = 'rssSources';
  static const String rssStarsTableName = 'rssStars';
}
