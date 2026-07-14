# C11 Backup Format

## Version 1

A backup is a ZIP containing exactly `manifest.json`, 16 database JSON files under `database/`, and `settings/preferences.json`. Restore uses complete replacement semantics for these 16 tables and all `PreferKeyScope.normal` settings.

Database files are exported from one SQLite transaction snapshot. Settings are captured at the end of that transaction, which is the defined cross-store snapshot boundary.

`manifest.json` contains `formatVersion`, `schemaVersion`, UTC `createdAt`, optional string `platform`/`appVersion`, and the exact data-file map. Each file entry contains an integer byte size and lowercase SHA-256. Unknown manifest fields, duplicate JSON keys, missing files, undeclared archive entries, and unsupported versions are rejected.

SHA-256 detects accidental or post-creation content changes. It is not a signature, authentication mechanism, or proof that a backup came from Legado.

## Value protocol

- Drift `DateTime` values use the stable serializer representation and restore to millisecond database columns.
- `BigInt`/SQLite Int64 values are decimal strings, including signed 64-bit boundaries.
- Booleans, enums, nulls, empty strings, Unicode strings, and JSON payload strings round-trip through each generated Drift data class.
- Auto-increment IDs are restored explicitly with strict inserts so relationships remain stable.
- Sensitive, deferred, deprecated, and out-of-scope preferences are never exported or restored.

## Security limits

Restore never writes ZIP entry paths to disk. It rejects absolute/traversal/backslash paths, duplicate or case-colliding names, directories, symlinks/special entries, more than 32 entries, compressed archives over 256 MiB, a single extracted entry over 128 MiB, or total declared output over 512 MiB.

## Atomicity

Database deletion and insertion run in reverse/forward foreign-key order in one Drift transaction. Settings are snapshotted first and written before database commit. Any database or settings failure rolls back the database and compensates settings; compensation failure is reported explicitly. `SettingsStore.reload()` runs before commit so `AppConfig` and `ThemeStore` read the restored state.

Backup output is written to a unique temporary file in the target directory. POSIX uses rename-over-existing. Windows moves the old target to a rollback name, installs the new file, and restores the old file if installation fails; it never deletes the old backup before a replacement is secured.
