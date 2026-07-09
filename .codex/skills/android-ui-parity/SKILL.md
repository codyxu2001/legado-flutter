---
name: android-ui-parity
description: Use this skill when extracting Android XML/View/Compose UI details for a one-to-one cross-platform Flutter rewrite. It creates page-level UI parity specifications including layout hierarchy, widgets, spacing, typography, colors, resources, states, interactions, navigation, dialogs, mobile layout rules, desktop layout rules, keyboard and mouse behavior, window resizing behavior, and visual differences.
---

# Android UI 一比一规格 Skill

本 skill 服务于“Android 项目一比一迁移为支持 Android、iOS、Windows、macOS、Linux/Ubuntu 的 Flutter 项目”。它只**提取规格**，不写 Flutter 页面，不重新设计 UI。

## 使用时机

- 在 `android-source-inventory` 完成之后使用。
- 当需要为每个 Android 页面建立“结构 / 状态 / 交互 / 资源 / Flutter 映射 / 移动端与桌面端布局规则”时调用。
- 作为 `android-to-flutter-orchestrator` 第三阶段被调用。
- 当用户要求“提取页面 UI 细节”“建立 UI 规格对齐”“整理状态机和交互”时。

## 目标

为每一个 Android 页面产出一份可被 Flutter 实现直接消费的 UI 规格文档，确保 Flutter 端在视觉、状态、交互、响应式布局、桌面键鼠行为上与 Android 一对一。

## 工作流程

对**每个页面**（Activity / Fragment / Dialog / BottomSheet / Compose screen），提取并记录：

1. 页面名称。
2. Android 源文件路径（Activity/Fragment 源码）。
3. layout XML 或 Compose 源文件路径。
4. 页面结构树（嵌套层级）。
5. 控件清单（每个可见控件）。
6. 字体、字号、字重（含 `sp` 与 `fontFamily`）。
7. 颜色（含状态色、选择器、alpha）。
8. margin / padding（含 `dp`）。
9. 宽高规则（`match_parent` / `wrap_content` / 固定值 / 权重 / 约束）。
10. 圆角（`cornerRadius` / Shape）。
11. 阴影 / elevation。
12. 图片资源（drawable 引用）。
13. icon 资源。
14. image scaleType（`centerCrop` / `fitCenter` / `fitXY` 等，映射到 Flutter `BoxFit`）。
15. 动画 / 转场（属性动画、补间、共享元素、页面转场）。
16. 页面状态（必须覆盖全部）：
    - 初始态
    - 加载态
    - 成功态
    - 空态
    - 错误态
    - 无网络态
    - 权限拒绝态
    - disabled
    - selected
    - pressed
17. 用户交互：
    - 点击
    - 长按
    - 滑动（含 SwipeRefresh / ItemTouchHelper）
    - 下拉刷新
    - 输入
    - 键盘行为（软键盘弹起、`windowSoftInputMode`、imeAction）
    - 返回键（onBackPressed）
    - Dialog
    - BottomSheet
    - Toast
    - Snackbar
18. Flutter Widget 映射建议（每个控件对应哪个 Widget，标注差异）。
19. Android 资源到 Flutter asset / theme 的映射建议（drawable→asset、dimen→常量、style/theme→ThemeData、font→字体文件）。

然后为**每个页面**输出全平台 UI 规则：

```text
移动端布局规则：
桌面端布局规则：
最小窗口宽度：
最小窗口高度：
窗口缩放行为：
横屏行为：
大屏行为：
鼠标 hover 行为：
右键行为：
键盘快捷键：
焦点移动规则：
滚轮行为：
桌面端返回/关闭行为：
```

如果 Android 原页面只适合手机尺寸，必须为 Flutter 设计响应式规则（断点、自适应栅格、桌面端多列/侧栏），但**不得改变核心产品逻辑**。

## 必须输出的文档

```text
migration_docs/ui_parity_spec.md
migration_docs/page_mapping_table.md
migration_docs/responsive_layout_rules.md
migration_docs/desktop_behavior_spec.md
```

- `ui_parity_spec.md`：每页一节，含上述 1–19 全部字段。
- `page_mapping_table.md`：Android 页面 ↔ Flutter 页面 ↔ 状态 ↔ 交互 的总表。
- `responsive_layout_rules.md`：全局断点、移动/平板/桌面布局规则。
- `desktop_behavior_spec.md`：窗口缩放、键鼠、右键、滚轮、快捷键、焦点、关闭行为总规范。

## 禁止事项

- 不要重新设计 UI（不得改变视觉、信息架构、交互意图）。
- 不要省略 loading / empty / error / 无网络 / 权限拒绝 等状态。
- 没有截图或无法确认的视觉细节，必须标记为“需要截图确认”。
- 不要直接写 Flutter 页面代码（仅写映射建议）。
- 不要把移动端 UI 简单拉伸成桌面 UI（必须设计真实响应式规则）。
- 不要凭想象补全字号/颜色/间距；读不到的标“待确认/需要截图确认”。

## 验收标准

- 每个页面都有 Android 源路径、结构树、状态（全状态）、交互、Flutter 映射。
- 每个页面都有移动端和桌面端布局规则。
- 桌面端键鼠、窗口缩放、右键、滚轮、快捷键、焦点、关闭行为被记录。
- `page_mapping_table.md` 覆盖全部已盘点页面，无遗漏。
- 读不到的视觉细节一律标注“需要截图确认”。
