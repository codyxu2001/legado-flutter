# C11 Backup Format

## Version 2

A backup is a ZIP containing exactly `manifest.json`, 16 database NDJSON files under `database/`, and `settings/preferences.json`. Version 2 is intentionally not wire-compatible with the earlier branch-local version 1 JSON-array draft. Restore uses complete replacement semantics for these 16 tables and all `PreferKeyScope.normal` settings.

Every database entry is newline-delimited JSON: one complete Drift row object per UTF-8 line. Database files are exported from one SQLite transaction snapshot. Settings are captured at the end of that transaction, which is the defined cross-store snapshot boundary.

All ZIP entries use the STORE method. This lets backup write each staged entry directly to the target-side temporary ZIP and lets restore copy one entry at a time to a controlled temporary directory without retaining an `Archive`, the complete ZIP bytes, or all extracted data in memory. Version 2 restore rejects compressed or encrypted entries.

`manifest.json` contains `formatVersion`, `schemaVersion`, UTC `createdAt`, optional string `platform`/`appVersion`, and the exact data-file map. Each file entry contains an integer byte size and lowercase SHA-256. Unknown manifest fields, duplicate JSON keys, missing files, undeclared archive entries, and unsupported versions are rejected.

SHA-256 detects accidental or post-creation content changes. It is not a signature, authentication mechanism, or proof that a backup came from Legado.

## Streaming and memory limits

- Database export uses bounded queries: 32 rows for ordinary tables and one row for `book_chapter_contents`. Every query has a complete unique primary-key order (all columns for composite keys) and runs inside the single SQLite snapshot. Serialized page data may not exceed 8 MiB and one NDJSON row may not exceed 4 MiB.
- The application copies extracted entry data in chunks of at most 64 KiB. The `archive` package controls its own bounded encoder buffering; C11 does not claim that its internal chunk size is 64 KiB. The encoder reads staged files and writes a target-directory temporary file without building an in-memory `Archive` or complete ZIP byte list.
- Restore parses only central-directory metadata in memory, then stages each STORE entry under a generated neutral filename. Entry names are never used as filesystem paths.
- NDJSON restore reads one bounded line at a time and inserts at most 64 rows or 4 MiB of serialized data per batch. Batches are cleared after insertion.
- Manifest and settings entries are each limited to 1 MiB. The archive file is limited to 512 MiB, each entry to the same 256 MiB limit on write and restore, the sum of actual staged entry bytes to 512 MiB, and the entry count to 32.
- Declared ZIP sizes are only a preliminary check. Restore counts bytes actually read, enforces entry and total limits during the copy, verifies local and central header agreement, and verifies actual size, CRC32, and SHA-256 before parsing content. A forged central-directory size therefore cannot bypass validation.

Serialized database pages, NDJSON rows, restore batches, and application copy chunks have explicit bounds and do not grow with total backup size. Dart, Drift, ZIP metadata, and runtime object overhead is additional, so the implementation does not claim a strict 8 MiB total process-memory ceiling.

## Value protocol

- Drift `DateTime` values use the stable serializer representation and restore to millisecond database columns.
- `BigInt`/SQLite Int64 values are decimal strings, including signed 64-bit boundaries.
- Booleans, enums, nulls, empty strings, Unicode strings, and JSON payload strings round-trip through each generated Drift data class.
- Auto-increment IDs are restored explicitly with strict inserts so relationships remain stable.
- Sensitive, deferred, deprecated, and out-of-scope preferences are never exported or restored.

## Security limits

Restore rejects absolute/traversal/backslash paths, duplicate or case-colliding names, directories, symlinks/special entries, encrypted or compressed entries, excess entry counts, declared size violations, actual streamed size violations, CRC mismatch, checksum mismatch, and any archive file set that differs from the manifest. Temporary staging uses generated filenames and is deleted after success or failure.

## Atomicity

Database deletion and insertion run in reverse/forward foreign-key order in one Drift transaction. Settings are snapshotted first and written before database commit. Any database or settings failure rolls back the database and compensates settings; compensation failure is reported explicitly. `SettingsStore.reload()` runs before commit so `AppConfig` and `ThemeStore` read the restored state.

Backup table staging and prepared ZIP files are deleted after success or failure. Backup output is written to a unique temporary file in the target directory. POSIX uses rename-over-existing. Windows moves the old target to a rollback name, installs the new file, and restores the old file if installation fails; it never deletes the old backup before a replacement is secured.
