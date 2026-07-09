# 资源映射表 — Android → Flutter（范围 v2）

> batch A5。范围：找书 → 管理书 → 文本阅读。
> 来源：`app/src/main/res/` 与 `app/src/main/assets/`。
> 原则：只复制/迁移本轮范围相关资源；out-of-scope 资源标记不迁移；不确定标“待确认”。

## 1. 颜色（colors.xml / values-night/colors.xml）
| Android 资源 | Flutter 位置 | 用途 | 是否迁移 |
|---|---|---|---|
| colors.xml (light) | lib/core/theme/app_colors.dart | light 语义色 | 是（关键语义色） |
| values-night/colors.xml | lib/core/theme/app_colors.dart | dark 语义色 | 是 |
| colors_material_design.xml (md_*) | （内联为 Color 值） | md 色值引用 | 部分内联，**精确值待确认** |
| highlight/error/success | app_colors.dart | 高亮/错误/成功 | 是 |
| night_mask | app_colors.dart | 阅读夜间遮罩 | 是 |
| 透明度阶梯 transparent10..50 | app_colors.dart | 遮罩 | 是 |

> 待确认：md_light_blue_600/700、md_pink_800、md_blue_grey_600/700、md_deep_orange_800、md_grey_50/100/200/800/850/900 的精确十六进制值（当前用 Material Design 标准值，需与 colors_material_design.xml 核对）。

## 2. 尺寸（dimens.xml）
| Android 资源 | Flutter 位置 | 用途 | 是否迁移 |
|---|---|---|---|
| dimens.xml | lib/core/theme/app_dimens.dart | 间距/字号/线/阴影/elevation/fastscroll | 是（通用项） |

> 阅读器字号/行距/段距由 ReadBookConfig 驱动，不在 app_dimens（后续 G8 batch）。

## 3. 样式/主题（styles.xml / values-night/styles.xml）
| Android 资源 | Flutter 位置 | 用途 | 是否迁移 |
|---|---|---|---|
| AppTheme.Light/Dark | lib/core/theme/app_theme.dart | ThemeData light/dark | 是（语义映射） |
| Style.Text.Primary/Second | app_theme.dart textTheme | 文字样式 | 是 |
| Style.Shadow.Top/Bottom | （后续 reader_engine/menu 浮层） | 阴影 | 待后续 batch |
| Style.Line / Style.PopupMenu 等 | 后续页面 batch |  | 待后续 |

> styles.xml 135 行含大量 Widget 样式，本 batch 仅建 ThemeData 入口，逐样式留后续页面 batch。

## 4. assets
| Android 路径 | Flutter 路径 | 用途 | 是否迁移 | 备注 |
|---|---|---|---|---|
| assets/font/number.ttf | assets/fonts/number.ttf | 数字字体（阅读页码/时钟） | 是 | 版权待确认 |
| assets/bg/*（14 张） | assets/backgrounds/ | 文本阅读背景图 | 是 | |
| assets/textmate/*（12 项） | assets/textmate/ | 代码编辑器高亮主题 | 是 | 书源编辑用 |
| assets/web/* | assets/web/ | Web 服务控制台（Vue） | 是 | 书源编辑/调试/导入导出 |
| assets/epub/*（6 项） | assets/epub/ | epub 导出模板 | 是 | |
| assets/defaultData/bookSources.json | assets/default_data/ | 内置书源 | 是 | |
| assets/defaultData/readConfig.json | assets/default_data/ | 阅读配置默认 | 是 | |
| assets/defaultData/themeConfig.json | assets/default_data/ | 主题配置默认 | 是 | |
| assets/defaultData/txtTocRule.json | assets/default_data/ | txt 目录规则默认 | 是 | |
| assets/defaultData/coverRule.json | assets/default_data/ | 封面规则默认 | 是 | |
| assets/defaultData/keyboardAssists.json | assets/default_data/ | 键盘辅助默认 | 是 | |
| assets/defaultData/directLinkUpload.json | assets/default_data/ | 直链上传默认 | 是 | |
| assets/defaultData/dictRules.json | assets/default_data/ | 字典规则默认 | **复制但不启用**（out-of-scope 字典） | |
| assets/defaultData/httpTTS.json | assets/default_data/ | HTTP TTS 默认 | **复制但不启用**（out-of-scope TTS） | |
| assets/defaultData/rssSources.json | assets/default_data/ | RSS 源默认 | **复制但不启用**（out-of-scope RSS） | |

> defaultData 整目录复制（assets 文件不等于启用 UI）；out-of-scope JSON 保留文件但后续 batch 不读取/不暴露 UI。

## 5. 图标（drawable / mipmap）
| Android 资源 | Flutter 位置 | 是否迁移 | 原因 |
|---|---|---|---|
| drawable*（约 188，多为 VectorDrawable） | assets/icons/、assets/images/ | **本 batch 不迁移** | VectorDrawable XML 需转 SVG/IconFont（D25），留后续 batch |
| mipmap*（launcher1..7 + ic_launcher） | 五平台 launcher icon | **本 batch 不迁移** | flutter_launcher_icons 留 build/release batch（J11） |

> 待确认：drawable 中与文本阅读链路相关的通用图标（返回/搜索/目录/设置等）需逐个转 SVG，后续页面 batch 处理。

## 6. out-of-scope 资源（明确不迁移）
| 资源 | 原因 |
|---|---|
| item_book_manga_*、漫画相关 drawable | 漫画不迁移 |
| video_layout_*、GSY/danmaku 资源 | 视频/弹幕不迁移 |
| 音频播放相关 drawable/布局 | 音频不迁移 |
| TTS/朗读相关 drawable/dialog（dialog_read_aloud 等） | TTS/朗读不迁移 |
| 歌词（LyricViewX）资源 | 歌词不迁移 |
| RSS 阅读/字典/规则订阅相关 | 非主链路 |

## 7. 待确认项汇总
- md_* 精确色值（核对 colors_material_design.xml）。
- number.ttf 字体版权/来源。
- drawable VectorDrawable → SVG/IconFont 转换清单（后续 batch）。
- 阅读主题（背景图/独立配色）精确映射（ReadBookConfig，后续 G8）。
