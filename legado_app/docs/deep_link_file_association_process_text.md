# Deep Link / 文件关联 / PROCESS_TEXT（batch B5）

> 范围 v2：找书 → 管理书 → 文本阅读。平台：Android/iOS/Windows/macOS/Linux。
> 本批只建立入口事件抽象，不实现业务跳转、文件导入、备份恢复、数据库导入或页面打开。

## 1. DeepLinkService 职责
- 文件：`lib/core/platform/services/deep_link_service.dart`。
- 实现：`impl/deep_link/deep_link_service_impl.dart`，基于 `app_links`。
- 能力：`getInitialUri()`、`uriStream`、`isSupported`、`parse(Uri)`。
- `AppDeepLink` 字段：rawUri、scheme、host、path、queryParameters、type。
- 只解析和分发 URI；后续业务由 I12 或具体页面 service 订阅后处理。

支持的 link 类型：
- `unknown`
- `bookSource`
- `book`
- `search`
- `backup`
- `webService`

## 2. FileAssociationService 职责
- 文件：`lib/core/platform/services/file_association_service.dart`。
- 实现：`impl/file_association/file_association_service_impl.dart`，使用 `app_links` + `legado/app_link` 预留事件。
- 能力：`getInitialFileOpenRequest()`、`fileOpenRequests`、`isSupported`、`parseUriOrPath(String)`。
- `FileOpenRequest` 字段：rawValue、path、uri、extension、mimeType、type。
- 只接收和分类系统文件打开事件；不复制文件、不导入书籍、不解析 epub/pdf、不导入备份、不导入数据库。

支持的文件类型：
- `txt`、`mobi`、`azw3`、`azw`、`umd` → `bookText`
- `epub` → `bookEpub`
- `pdf` → `bookPdf`
- `zip` → `bookArchive`
- `json` → `bookSourceJson`
- `backup`、`bak` → `backup`
- `db`、`sqlite`、`sqlite3` → `legacyDatabase`

## 3. ProcessTextService 职责
- 文件：`lib/core/platform/services/process_text_service.dart`。
- 实现：`impl/process_text/process_text_service_impl.dart`，Android 使用 `legado/app_link` 事件；其他平台 no-op。
- 能力：`getInitialProcessTextRequest()`、`processTextRequests`、`isSupported`。
- `ProcessTextRequest` 字段：text、readOnly、sourcePackage、timestamp。
- 只把 ACTION_PROCESS_TEXT / SEND 文本转为统一事件；不执行搜索、不创建书源、不打开页面。

## 4. 平台边界
- Android：Flutter 工程 MainActivity 接收 `ACTION_VIEW`、`ACTION_PROCESS_TEXT`、`ACTION_SEND`，通过 `legado/app_link` / `legado/app_link/events` 输出 link/file/text 事件。
- iOS：Info.plist 声明 `legado` / `yuedu` URL scheme 和基础 document types；实际打开文件后的业务处理留 I12。
- macOS：Info.plist 声明 `legado` / `yuedu` URL scheme 和基础 document types；安装/打包细节留 J11。
- Windows：运行期 service 已预留；文件关联注册表、URL protocol 安装期配置留 J11。
- Linux：运行期 service 已预留；`.desktop` MimeTypes、URL scheme handler 安装期配置留 J11。

## 5. Out-of-scope 类型
以下类型本批分类为 unknown 或不建立专用入口：
- 漫画图片包、图片目录。
- 音频、视频、歌词、弹幕文件。
- TTS 文件。
- RSS、字典、规则订阅专用文件。
- epub/pdf 内容解析、旧库导入、备份恢复、书源导入业务。

## 6. generated plugin registrant 规则
- `app_links` 可能由 Flutter 工具自动更新 ios/macos/windows/linux generated plugin registrant。
- 只保留 Flutter 自动生成的必要 diff，不手写 generated 文件，不删除 generated 文件。
- 如 generated 文件变化，记录到 `migration_docs/migration_progress.md`。

## 7. 后续业务消费方式
- feature 或应用入口只依赖 service 抽象：`DeepLinkService`、`FileAssociationService`、`ProcessTextService`。
- 后续 I12 根据事件 type 决定是否打开导入页、搜索页、文件处理页或备份恢复页。
- 本批不在 service 内直接调用 router、FileService、数据库、网络、JS 或规则引擎。
