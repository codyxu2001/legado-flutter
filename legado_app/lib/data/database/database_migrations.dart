import 'package:drift/drift.dart';

import 'app_database.dart';
import 'database_constants.dart';

MigrationStrategy createDatabaseMigrationStrategy(AppDatabase database) {
  return MigrationStrategy(
    onCreate: (Migrator migrator) async {
      await migrator.createAll();
    },
    onUpgrade: (Migrator migrator, int from, int to) async {
      if (from < 2) {
        await migrator.createTable(database.bookSources);
        await migrator.createTable(database.books);
        await migrator.createTable(database.bookGroups);
        await migrator.createTable(database.bookGroupMembers);
        await migrator.createTable(database.bookChapters);
        await migrator.createTable(database.bookChapterContents);
        await migrator.createTable(database.bookmarks);
        await migrator.createTable(database.readingProgress);
        await migrator.createTable(database.searchHistory);
      }
    },
    beforeOpen: (OpeningDetails details) async {
      await database.customStatement('PRAGMA foreign_keys = ON');
      if (details.wasCreated) {
        await database.appMetadataDao.upsertValue(
          key: DatabaseConstants.schemaVersionMetadataKey,
          value: DatabaseConstants.currentSchemaVersion.toString(),
          updatedAt: DateTime.now().toUtc(),
        );
      }
    },
  );
}
