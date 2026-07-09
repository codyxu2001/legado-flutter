# ClipboardService / ShareService（batch B3）

> 范围 v2：找书 → 管理书 → 文本阅读。平台：Android/iOS/Windows/macOS/Linux。

## 1. ClipboardService 职责
copyText/pasteText/hasText/clear（Flutter 内置 Clipboard，五平台）。
clear 多数平台无真实清空 API，写入空字符串实现。
文件：`services/clipboard_service.dart`（抽象）、`impl/clipboard/clipboard_service_impl.dart`、`impl/clipboard/fake_clipboard_service.dart`。

## 2. ShareService 职责
shareText/shareFile/shareFiles/shareUri（share_plus，五平台）；saveFileToUserSelectedLocation 复用 FileService.saveFile。
文件：`services/share_service.dart`（抽象）、`impl/share/share_service_impl.dart`、`impl/share/fake_share_service.dart`。

## 3. share_plus 五平台语义
- 移动：系统分享面板（UIActivityViewController / Android Intent Chooser）。
- 桌面：分享能力较弱（Windows/macOS/Linux），share_plus 桌面多为打开邮件/复制或降级；文件分享桌面经系统对话框。
- saveFileToUserSelectedLocation 不依赖 share_plus，经 FileService.saveFile（file_picker saveFile）实现桌面/移动文件保存。

## 4. 桌面端分享能力边界
- 桌面 shareText/shareUri 行为有限（可能仅复制到剪贴板或打开默认应用），后续若需更强可补充平台 bridge。
- 文件分享桌面优先用 saveFileToUserSelectedLocation（保存对话框）替代系统分享面板。

## 5. saveFileToUserSelectedLocation 与 FileService 的关系
- ShareService.saveFileToUserSelectedLocation 直接委托 FileService.saveFile，不重复实现保存对话框。
- 备份导出/书源导出等业务调用本方法保存到用户选择位置。

## 6. 后续业务如何依赖 service 抽象
- 经 DI：`getIt<ClipboardService>()` / `getIt<ShareService>()`。
- 业务层只 import `core/platform/services/*`，禁止 import impl。
- 测试用 fake override DI。
- 启动时不读取剪贴板/不触发分享，仅由具体功能触发。

## 7. out-of-scope 分享类型
不服务：音频分享、视频分享、漫画图片分享、TTS/听书分享、歌词分享、弹幕分享、RSS/字典/规则订阅专用分享。
本 batch 只提供平台能力，不实现业务；后续业务调用时按范围 v2 限定文本阅读链路（书源规则/搜索结果/阅读选区/书源链接/备份文件/导出文件/Web 服务链接）。
