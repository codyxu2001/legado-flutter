# 响应式布局说明（batch A6）

> 范围 v2：找书 → 管理书 → 文本阅读。目标平台：Android、iOS、Windows、macOS、Linux/Ubuntu。
> 依据：`migration_docs/responsive_layout_rules.md`、`desktop_behavior_spec.md`。

## 1. 断点定义（lib/core/layout/app_breakpoints.dart + app_layout_size.dart）

| 断点 | 宽度（逻辑像素） | 形态 | 导航 | maxContentWidth |
|---|---|---|---|---|
| compact | < 600 | 手机竖屏 | 底部导航（BottomNavigationBar） | ∞（铺满） |
| medium | 600–839 | 手机横屏/小平板 | NavigationRail | ∞（铺满） |
| expanded | 840–1199 | 平板/小桌面窗口 | NavigationRail | 1100 |
| large | ≥ 1200 | 桌面大窗 | 永久侧栏（NavigationRail extended） | 1100 |

- `isMobileLike` = compact || medium
- `isDesktopLike` = expanded || large
- 桌面推荐：最小宽度 480、默认 1024×720（A7 接入 window_manager）

## 2. 移动端布局策略
- 单列、底部导航/抽屉、触控目标 ≥ 48dp。
- compact 用 BottomNavigationBar；medium 可切 NavigationRail。
- 内容铺满，不强制限宽。

## 3. 平板布局策略
- expanded：列表-详情双栏（master-detail）；NavigationRail。
- 内容居中限宽 1100。

## 4. 桌面布局策略
- large：永久侧栏 + 多列；expanded：NavigationRail + master-detail。
- 内容居中限宽 1100，避免无限拉伸。
- 阅读器正文限宽 readerMaxWidth=1100，窗口缩放时重排（reader_engine G9）。
- compact 窗口降级为底部导航（小窗口仍可用）。

## 5. 最大内容宽度规则
- compact/medium：铺满（double.infinity）。
- expanded/large：1100（AppBreakpoints.contentMaxWidth），经 MaxWidthContainer 居中约束。
- 阅读器：1100（AppBreakpoints.readerMaxWidth）。

## 6. 后续页面如何使用

### ResponsiveBuilder
```dart
ResponsiveBuilder(
  builder: (context, size, width, height) {
    if (size.isDesktopLike) return desktopLayout;
    return mobileLayout;
  },
)
```

### ResponsiveValue
```dart
final columns = ResponsiveValue<int>(
  compact: 2, medium: 3, expanded: 4, large: 6, fallback: 2,
).value(size);
```

### MaxWidthContainer
```dart
MaxWidthContainer(
  child: BookList(), // expanded/large 自动居中限宽 1100
)
```

## 7. AdaptiveScaffold 使用边界
- 仅基础组件，不接业务路由。占位 `AdaptiveNavItem`（label + icon）。
- compact：BottomNavigationBar；medium/expanded：NavigationRail；large：NavigationRail extended（永久侧栏）。
- 后续 **I1 App shell / route** batch 正式接入 go_router 路由与真实页面（书架/搜索/书源/阅读等 Tab）。

## 8. A7 将继续补充的桌面输入能力
- window_manager：窗口尺寸/最小尺寸/全屏/置顶/窗口状态保存。
- 桌面键鼠：快捷键（Shortcuts/Actions）、右键菜单（ContextMenuController）、滚轮（Listener/PointerSignal）、focus traversal。
- 拖拽导入基础。
- A6 不含以上（仅布局断点与响应式组件）。
