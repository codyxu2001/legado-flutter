# NotificationService (B6)

Scope: local notifications for text-book downloads, Web service state, and generic text-task status. This batch does not implement background task execution; B7 will attach real task lifecycles.

## Dependency

- Direct dependency: `flutter_local_notifications ^22.0.1`
- No audio, video, TTS, WebView, JavaScript, manga, lyrics, danmaku, or media-session plugin was added.

## Channels

Only these notification semantics are exposed:

| Dart channel | Android channel id | Purpose |
|---|---|---|
| `NotificationChannelId.download` | `legado_download` | Download progress, completion, and failure |
| `NotificationChannelId.webService` | `legado_web_service` | Web service running, stopped, and error state |
| `NotificationChannelId.taskStatus` | `legado_task_status` | Generic non-media task status for future B7 work |

Removed/out-of-scope channels are not recreated: read-aloud, TTS, audio, video, media session, manga, lyrics, and danmaku.

## API

The abstraction lives at `lib/core/platform/services/notification_service.dart` and exposes:

- `initialize()`
- `requestPermission()`
- `areNotificationsEnabled()`
- `showDownloadProgress()`, `showDownloadComplete()`, `showDownloadFailed()`
- `showWebServiceRunning()`, `showWebServiceStopped()`, `showWebServiceError()`
- `showTaskStatus()`
- `cancel()`, `cancelAll()`
- `events`

Model objects are `DownloadNotification`, `WebServiceNotification`, `TaskNotification`, and `NotificationEvent`.

## Permission Boundary

`initialize()` may run at app startup. It only initializes the plugin and Android channels. It must not request runtime permission and must not show a notification.

Permission prompts are delegated to `PermissionService.requestNotificationPermission()` and should only be triggered by a future user-facing feature flow. `areNotificationsEnabled()` uses `PermissionService.checkNotificationPermission()` so desktop platforms keep the existing `notRequired` behavior.

Android declares only `POST_NOTIFICATIONS` for Android 13+. No foreground-service, media, TTS, audio, or video permission was added in B6.

## Platform Notes

- Android: creates `legado_download`, `legado_web_service`, and `legado_task_status` channels through `flutter_local_notifications`.
- iOS/macOS: initializes Darwin settings with alert/badge/sound permission requests disabled.
- Windows/Linux: initializes plugin settings and uses system notification centers where supported.
- Unsupported/non-IO targets use the no-op implementation.

## Testing

Current coverage is fake/no-op and DI oriented:

- model/channel semantics
- fake service notification recording
- fake event stream
- no-op callable behavior
- DI/provider/core export
- startup-style `initialize()` does not request permission

Real platform notification smoke tests are left for later platform smoke work.
