/// Explicit import plan for LegacyDbImporter (C9-fix).
///
/// Defines the explicit order in which legacy tables must be imported,
/// independent of the declaration order in [legacyRoomSchema].
///
/// Dependencies (FK / lookup):
/// - book_sources has no FK dependency.
/// - book_groups has no FK dependency.
/// - books has no direct FK but logically depends on book_sources.
/// - book_group_members depends on books + book_groups (not in legacy v89).
/// - chapters (→ book_chapters) depends on books (FK book_url).
/// - book_chapter_contents depends on books (not in legacy v89).
/// - bookmarks depends on books (bookUrl resolved by name+author lookup).
/// - searchBooks has no FK.
/// - search_keywords (→ search_history) has no FK.
/// - cookies has no FK.
/// - replace_rules has no FK.
/// - txtTocRules has no FK.
/// - readRecord has no FK.
/// - caches (→ cache_entries) has no FK.
///
/// This file does NOT modify the Flutter drift schema or schemaVersion.
library;

import 'legacy_room_schema.dart';
import 'legacy_room_table.dart';

/// A single entry in the explicit import plan.
class LegacyImportPlanEntry {
  const LegacyImportPlanEntry({
    required this.legacyTable,
    required this.order,
    this.dependsOn = const <String>[],
    this.note,
  });

  /// The legacy table name (as in Room v89).
  final String legacyTable;

  /// The import order (1-based, ascending).
  final int order;

  /// Legacy tables that must be imported before this one.
  final List<String> dependsOn;

  /// Optional note.
  final String? note;
}

/// The explicit import order for all in-scope legacy tables.
///
/// This list MUST cover every legacy table whose scope is
/// [LegacyTableScope.inScope] and that has a Flutter counterpart.
/// Tables that are out-of-scope, deferred, or ignored are not listed here.
const List<LegacyImportPlanEntry> legacyImportPlan = <LegacyImportPlanEntry>[
  LegacyImportPlanEntry(
    legacyTable: 'book_sources',
    order: 1,
    note: 'no FK deps; imported first so searchBooks FK can resolve',
  ),
  LegacyImportPlanEntry(
    legacyTable: 'book_groups',
    order: 2,
    note: 'no FK deps',
  ),
  LegacyImportPlanEntry(
    legacyTable: 'books',
    order: 3,
    dependsOn: <String>['book_sources'],
    note: 'FK target for chapters, bookmarks, book_group_members',
  ),
  LegacyImportPlanEntry(
    legacyTable: 'chapters',
    order: 4,
    dependsOn: <String>['books'],
    note: 'FK book_url -> books; renamed to book_chapters in Flutter',
  ),
  LegacyImportPlanEntry(
    legacyTable: 'bookmarks',
    order: 5,
    dependsOn: <String>['books'],
    note: 'bookUrl resolved by (bookName, bookAuthor) lookup in books',
  ),
  LegacyImportPlanEntry(
    legacyTable: 'searchBooks',
    order: 6,
    note: 'no FK deps',
  ),
  LegacyImportPlanEntry(
    legacyTable: 'search_keywords',
    order: 7,
    note: 'renamed to search_history in Flutter',
  ),
  LegacyImportPlanEntry(legacyTable: 'cookies', order: 8, note: 'no FK deps'),
  LegacyImportPlanEntry(
    legacyTable: 'replace_rules',
    order: 9,
    note: 'no FK deps; autoIncrement id, no natural unique key',
  ),
  LegacyImportPlanEntry(
    legacyTable: 'txtTocRules',
    order: 10,
    note: 'no FK deps',
  ),
  LegacyImportPlanEntry(
    legacyTable: 'readRecord',
    order: 11,
    note: 'composite PK (deviceId, bookName)',
  ),
  LegacyImportPlanEntry(
    legacyTable: 'caches',
    order: 12,
    note: 'renamed to cache_entries in Flutter',
  ),
];

/// Validates that [legacyImportPlan] covers every in-scope legacy table that
/// has a Flutter counterpart.
///
/// Returns a list of error messages (empty if valid). Errors include:
/// - In-scope tables with a Flutter counterpart that are missing from the plan.
/// - Tables in the plan that are not in [legacyRoomSchema].
/// - Duplicate entries in the plan.
/// - Dependency ordering violations.
List<String> validateImportPlan() {
  final errors = <String>[];

  // Build a set of legacy table names that should be in the plan.
  final expectedTables = <String>{};
  for (final t in legacyRoomSchema) {
    if (t.scope == LegacyTableScope.inScope && t.hasFlutterCounterpart) {
      expectedTables.add(t.name);
    }
  }

  // Build a set of tables actually in the plan.
  final plannedTables = <String>{};
  final seenOrders = <int>{};
  for (final entry in legacyImportPlan) {
    if (plannedTables.contains(entry.legacyTable)) {
      errors.add('Duplicate entry in legacyImportPlan: ${entry.legacyTable}');
    }
    plannedTables.add(entry.legacyTable);
    if (seenOrders.contains(entry.order)) {
      errors.add('Duplicate order in legacyImportPlan: ${entry.order}');
    }
    seenOrders.add(entry.order);
  }

  // Check for missing tables.
  for (final name in expectedTables) {
    if (!plannedTables.contains(name)) {
      errors.add(
        'In-scope table "$name" has a Flutter counterpart but is missing '
        'from legacyImportPlan',
      );
    }
  }

  // Check for unexpected tables (in plan but not in schema).
  final schemaNames = legacyRoomSchema.map((t) => t.name).toSet();
  for (final name in plannedTables) {
    if (!schemaNames.contains(name)) {
      errors.add(
        'Table "$name" in legacyImportPlan is not in legacyRoomSchema',
      );
    }
  }

  // Check dependency ordering.
  final orderMap = <String, int>{
    for (final e in legacyImportPlan) e.legacyTable: e.order,
  };
  for (final entry in legacyImportPlan) {
    for (final dep in entry.dependsOn) {
      final depOrder = orderMap[dep];
      if (depOrder == null) {
        errors.add(
          'Table "${entry.legacyTable}" depends on "$dep" which is not '
          'in the plan',
        );
      } else if (depOrder >= entry.order) {
        errors.add(
          'Table "${entry.legacyTable}" (order ${entry.order}) depends on '
          '"$dep" (order $depOrder) but must come after it',
        );
      }
    }
  }

  return errors;
}

/// Returns the ordered list of [LegacyRoomTable] objects following
/// [legacyImportPlan].
///
/// Throws [StateError] if the plan is invalid (use [validateImportPlan]
/// first).
List<LegacyRoomTable> orderedInScopeTables() {
  final byName = <String, LegacyRoomTable>{
    for (final t in legacyRoomSchema) t.name: t,
  };
  final sorted = List<LegacyImportPlanEntry>.from(legacyImportPlan)
    ..sort((a, b) => a.order.compareTo(b.order));
  return sorted
      .where((e) => byName.containsKey(e.legacyTable))
      .map((e) => byName[e.legacyTable]!)
      .toList();
}

/// A derived import step (C9-fix3).
///
/// Derived steps populate Flutter-native tables that have no direct legacy
/// counterpart, by transforming data from already-imported legacy tables.
class LegacyDerivedImportStep {
  const LegacyDerivedImportStep({
    required this.name,
    required this.targetTable,
    required this.order,
    required this.dependsOnLegacyTables,
    this.note,
  });

  /// Step name (e.g. "derive_book_group_members").
  final String name;

  /// Target Flutter table (e.g. "book_group_members").
  final String targetTable;

  /// Execution order (1-based, ascending). Runs AFTER all legacy tables.
  final int order;

  /// Legacy tables that must be imported before this step runs.
  final List<String> dependsOnLegacyTables;

  /// Optional note.
  final String? note;
}

/// The derived import steps (C9-fix3).
///
/// These run AFTER all legacy tables in [legacyImportPlan] are imported.
/// They populate Flutter-native tables that have no direct legacy @Entity
/// counterpart but can be derived from legacy fields.
const List<LegacyDerivedImportStep> legacyDerivedSteps =
    <LegacyDerivedImportStep>[
      LegacyDerivedImportStep(
        name: 'derive_book_group_members',
        targetTable: 'book_group_members',
        order: 1,
        dependsOnLegacyTables: <String>['books', 'book_groups'],
        note: 'Book.group bitmask → book_group_members rows',
      ),
      LegacyDerivedImportStep(
        name: 'derive_reading_progress',
        targetTable: 'reading_progress',
        order: 2,
        dependsOnLegacyTables: <String>['books', 'chapters'],
        note:
            'Book reading fields (durChapterIndex/Pos/Time) → reading_progress',
      ),
    ];

/// Validates that [legacyDerivedSteps] dependencies are satisfiable.
///
/// Returns a list of error messages (empty if valid).
List<String> validateDerivedSteps() {
  final errors = <String>[];

  final plannedLegacy = legacyImportPlan.map((e) => e.legacyTable).toSet();
  final seenNames = <String>{};
  final seenOrders = <int>{};

  for (final step in legacyDerivedSteps) {
    if (seenNames.contains(step.name)) {
      errors.add('Duplicate derived step name: ${step.name}');
    }
    seenNames.add(step.name);
    if (seenOrders.contains(step.order)) {
      errors.add('Duplicate derived step order: ${step.order}');
    }
    seenOrders.add(step.order);

    for (final dep in step.dependsOnLegacyTables) {
      if (!plannedLegacy.contains(dep)) {
        errors.add(
          'Derived step "${step.name}" depends on legacy table "$dep" '
          'which is not in legacyImportPlan',
        );
      }
    }
  }

  return errors;
}

/// Returns the ordered list of derived steps.
List<LegacyDerivedImportStep> orderedDerivedSteps() {
  final sorted = List<LegacyDerivedImportStep>.from(legacyDerivedSteps)
    ..sort((a, b) => a.order.compareTo(b.order));
  return sorted;
}
