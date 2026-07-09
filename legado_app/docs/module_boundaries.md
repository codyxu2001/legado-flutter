# 模块边界规则

> 本文件为 legado_app 模块依赖边界规则。配合 `tool/check_module_boundaries.dart` 检查。
> 范围 v2：仅找书/管理书/文本阅读。不含漫画/音频/视频/TTS/RSS/字典/规则订阅。

## 依赖方向

```
features ──▶ domain ──▶ core
features ──▶ shared ──▶ core
features ──▶ core (provider/router/theme)
data ──▶ domain (实现 repository 抽象)
data ──▶ core
rule_engine ──▶ core / domain / js_engine / data 抽象
js_engine ──▶ core
reader_engine ──▶ core / domain
webview ──▶ core
web_service ──▶ core
core/platform/services ◀── 被各层依赖（抽象）
core/platform/impl ──▶ services（仅 DI 注入）
```

## 模块规则

### core
- 可被所有模块依赖。
- 不得依赖 feature。
- 不得依赖 data 实现。
- 不得依赖 platform impl（只依赖 core/platform/services 抽象）。

### domain
- 可依赖 core。
- 不得依赖 Flutter Widget（package:flutter）。
- 不得依赖 data 实现。
- 不得依赖 platform impl。
- 不得直接 import dart:io。

### data
- 可依赖 core/domain。
- 可实现 domain 定义的 repository。
- 可依赖 network/database/cache。
- 不得依赖 feature UI。

### rule_engine
- 可依赖 core/domain/js_engine/data 抽象。
- 不得依赖 Flutter Widget。
- 不得依赖 platform impl。
- 不得直接 import dart:io。

### js_engine
- 可依赖 core。
- 宿主方法通过抽象 service 注入。
- 不得依赖 Flutter Widget。
- 不得直接依赖 platform impl。
- 不实现 openVideoPlayer/TTS/音视频宿主方法（范围 v2）。

### reader_engine
- 尽量 pure Dart。
- layout/pagination/page_turning 不得依赖 Flutter Widget。
- widgets 子目录可以依赖 Flutter。
- 不得依赖 platform impl。
- 不包含 TTS/朗读功能（范围 v2）。

### features
- 可依赖 core/domain/shared。
- 通过 provider/usecase/repository 使用业务能力。
- 不得直接访问 database/dio。
- 不得 import core/platform/impl。
- 不得 import data/database 具体实现。

### platform
- services 定义抽象（纯 Dart）。
- impl 放平台实现（可依赖 plugin/dart:ffi/MethodChannel）。
- channels 放 MethodChannel/EventChannel 常量与协议。
- services 不得依赖 impl。

## 检查脚本
`tool/check_module_boundaries.dart` 实现基础 import 边界检查（reader_engine 核心 3 目录、rule_engine、js_engine、domain 禁 package:flutter；features 禁 data/database 与 platform/impl）。
