# legado_app

> Flutter 全平台迁移目标工程（Legado Android → Flutter）。

## 说明

本 Flutter 工程是 Legado Android 项目的全平台迁移目标。

**本轮迁移范围只包含**：找书、管理书、文本阅读。

**不包含**：漫画、音频、视频、TTS/听书/朗读、弹幕、歌词、完整 MediaSession。

**目标平台**：Android、iOS、Windows、macOS、Linux/Ubuntu（不启用 Web）。

## 状态

- 工程骨架（batch A1）已建立。
- 业务代码尚未迁移；后续按 `migration_docs/migration_plan.md` 逐 batch 实现。
- Android `applicationId` = `io.legado.app`（兼容原 ContentProvider authorities）。
- Flutter package name = `legado_app`。

## 目录结构

按 `migration_docs/flutter_architecture.md` 设计：

```
lib/
├── app/                       # 应用层（入口/路由/启动）
├── core/                      # 跨模块基础
│   ├── di/                    # 依赖注入
│   ├── theme/                 # 主题
│   ├── router/                # 路由
│   └── platform/              # 平台抽象
│       ├── services/          # Dart 抽象接口
│       └── impl/              # 各平台实现
├── data/                      # 数据层
│   ├── network/               # 网络
│   ├── database/              # 数据库（drift）
│   └── repositories/          # Repository
├── domain/                    # 领域层
│   ├── models/                # 数据模型
│   └── usecases/              # 用例
├── features/                  # 功能/页面层
│   ├── bookshelf/             # 书架
│   ├── search/                # 搜索
│   ├── book_detail/           # 书籍详情
│   ├── book_source/           # 书源管理
│   ├── book_source_editor/    # 书源编辑
│   ├── toc/                   # 目录
│   ├── reader/                # 文本阅读
│   └── settings/              # 设置
├── reader_engine/             # 自绘文本阅读引擎
├── rule_engine/               # 书源规则引擎
├── js_engine/                 # JS 引擎抽象
├── webview/                   # WebView（书源登录/调试）
├── web_service/               # 内置 Web 服务
└── shared/                    # 共享
```

## 迁移文档

详见上层目录 `migration_docs/`（迁移计划、架构设计、平台契约、已知差异等）。

## 运行

```bash
flutter pub get
flutter analyze
flutter run -d <device>
```
