# webview 模块

- 模块职责：WebView 抽象（services/widgets/source_login/debug），仅书源登录/规则调试场景。
- 允许依赖：core；经 WebViewService 抽象 + impl（flutter_inappwebview/桌面 PV）。
- 禁止依赖：feature 业务；不迁移浏览器式娱乐 WebView。
- 是否允许 import dart:io：否（经 service）。
- 是否允许 import Flutter widget：widgets/ 允许。
- 是否允许依赖 platform impl：经抽象，不直接。
- 后续 batch：H1-H7 WebView。
