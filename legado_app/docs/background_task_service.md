# BackgroundTaskService (B7)

Scope: app-local long task registry, progress state, event streams, and notification mapping for the text-reading migration scope. This batch does not implement real download, Web service, import/export, backup/restore, database migration, or system-level background keep-alive.

## Responsibilities

`BackgroundTaskService` provides a shared abstraction for future long-running work:

- register a task request
- start, update progress, complete, fail, cancel, and cancel all tasks
- query task snapshots
- watch one task, watch the task list, and listen to task events
- optionally run an async body through `runTask`

The service stores state in memory. It does not depend on UI, database, network, or business entities.

## Task Types

Supported task type placeholders:

- `download`
- `webService`
- `cache`
- `check`
- `importFile`
- `exportFile`
- `importExport`
- `backup`
- `restore`
- `legacyDbImport`
- `generic`

These are classification labels only. For example, `download` does not include a downloader, `webService` does not start a server, and `legacyDbImport` does not migrate an old database.

## State Machine

Task statuses:

- `pending`
- `running`
- `paused`
- `completed`
- `failed`
- `cancelled`

Typical flow is `pending -> running -> completed`, `pending/running -> failed`, or `pending/running -> cancelled`. `paused` is reserved for future task controllers.

## Progress Model

`BackgroundTaskProgress` supports:

- `current`
- `total`
- `percent`
- `message`
- `indeterminate`

`percent` is `null` when progress is indeterminate, `total` is missing, or `total <= 0`. Otherwise it is calculated from `current / total` and clamped to `0..100`.

## Notification Mapping

`NotificationService` is an optional dependency. `initialize()` and `registerTask()` do not show notifications. Only state changes such as start, progress, completion, failure, and cancellation may notify.

Mapping:

| Background task type | NotificationService API |
|---|---|
| `download` | `showDownloadProgress`, `showDownloadComplete`, `showDownloadFailed`, `cancel` |
| `webService` | `showWebServiceRunning`, `showWebServiceStopped`, `showWebServiceError` |
| Other supported types | `showTaskStatus` on `taskStatus` |

No notification permission request is made by this service. Permission remains owned by `PermissionService` through B6 `NotificationService`.

## Platform Behavior

Current behavior is the same on Android, iOS, Windows, macOS, and Linux: app-local in-memory state management.

This is not a system-level background execution framework. Closing the app does not guarantee tasks continue. If system background execution is needed later, it must be evaluated in a dedicated batch for Android foreground service/WorkManager, iOS BGTask, and desktop daemon/tray behavior.

## Deferred Work

Download batch:

- real downloader
- retry/resume
- progress source
- downloaded file placement

Web service batch:

- real HTTP/WebSocket server
- port lifecycle
- external API routes
- service discovery or local URLs

Backup/restore batch:

- archive creation/extraction
- encryption
- WebDAV or remote sync
- restore conflict handling

LegacyDbImporter batch:

- old database discovery
- permission and SAF handling
- schema mapping into Drift
- migration verification

Import/export batches:

- book import business logic
- book source import business logic
- exported content formats
- user-facing conflict resolution

## Out Of Scope

- audio background playback
- video background playback
- TTS/read-aloud background work
- MediaSession
- manga download
- system-level keep-alive
- WorkManager/background_fetch/flutter_background_service
- real network requests
- real Web service
- real backup/restore
- real LegacyDbImporter
- database implementation
- UI/pages/routes
