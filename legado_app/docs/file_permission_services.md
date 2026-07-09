# FileService / PermissionService（batch B2）

> 范围 v2：找书 → 管理书 → 文本阅读。平台：Android/iOS/Windows/macOS/Linux。
> 依据：`migration_docs/platform_abstraction_plan.md`、`platform_api_contract.md §5`。

## 1. FileService 职责
基于 path 的文件能力：readText/writeText、readBytes/writeBytes、exists/delete/copy/move/listDir/createDir、pickFile/pickFiles/pickDirectory/saveFile（file_picker）、importBookFile/importBookFiles（仅主链路，复制到 booksDir）、importBackupFile/exportBackupFile（仅文件层）、getLegacyDbCandidatePath（Android 预留）。
文件：`services/file_service.dart`（抽象 + kBookFileExtensions）、`impl/file/file_service_impl.dart`、`impl/file/fake_file_service.dart`。

## 2. PermissionService 职责
权限：storage（本地文件/旧库/备份）、notification（下载/Web 通知）、camera（扫码预留）、openAppSettings。
状态枚举 AppPermissionStatus：granted/denied/permanentlyDenied/restricted/notRequired/unknown。
桌面端多数返回 notRequired；移动端经 permission_handler。
文件：`services/permission_service.dart`（抽象）、`impl/permission/permission_service_impl.dart`、`impl/permission/fake_permission_service.dart`。

## 3. 文件类型范围（允许）
txt/epub/pdf/mobi/azw3/azw/umd/zip（本地文本书）；json（书源导入导出）；backup 相关；数据库导入候选。
`kBookFileExtensions = {txt, epub, pdf, mobi, azw3, azw, umd, zip}`。importBookFile 仅接受这些扩展名。

## 4. out-of-scope 文件类型（不作为主链路能力）
漫画图片包、音频文件、视频文件、歌词文件、TTS 配置文件、弹幕文件、RSS/字典/规则订阅专用文件。
原 Android 文件选择若含这些类型，Flutter 不实现（importBookFile 拒绝非 kBookFileExtensions）。

## 5. Android SAF 边界
- 基础文件选择/读写用 file_picker + dart:io。
- Android SAF 特有能力（持久化 URI、外部存储遍历、MANAGE_EXTERNAL_STORAGE）预留 MethodChannel `legado/file_service`。
- 本 batch 暂不写原生 Kotlin channel 实现，标记"预留，后续 B2 子任务或 C9/导入批次补齐"。
- 不修改原 Android 项目，不迁移旧 SAF 代码。

## 6. legacyDbPath 边界
- `getLegacyDbCandidatePath()`：仅 Android 返回候选 `/data/data/io.legado.app/databases/legado.db`（无权直接读，仅候选）；其他平台 null。
- 实际路径定位 + 读取权限 + 导入由 LegacyDbImporter（C9）+ PermissionService 处理。
- 本 batch 不导入旧库。

## 7. 桌面文件拖拽边界
- FileDropService 抽象 + FileDropEvent（paths）预留 EventChannel `legado/file_service/drop`。
- 本 batch 仅定义抽象/事件模型，不接真实窗口拖拽 plugin。
- 真实拖拽（导入本地书/备份/书源）留到后续 UI/文件导入 batch（I12）。

## 8. 留到后续 batch 的能力
- LegacyDbImporter（旧库导入/数据映射/跳过 out-of-scope）→ C9。
- 备份恢复业务（zip+AES/WebDav）→ C11/I13。
- 文件导入/导出页面 UI → I12/I13。
- epub/pdf 解析 → 本地书解析（F5/reader_engine）。
- 书源导入业务 → I6。
- Android SAF 原生 channel 实现 → B2 子任务/C9。
- 桌面真实拖拽 → I12。

## 9. 依赖 service 抽象的方式
- 经 DI：`getIt<FileService>()` / `getIt<PermissionService>()`。
- 业务层只 import `core/platform/services/*` 抽象，禁止 import `core/platform/impl/*`。
- 权限请求只能由具体功能触发，启动时不请求。
- 测试用 fake（FakeFileService / FakePermissionService）override DI。
