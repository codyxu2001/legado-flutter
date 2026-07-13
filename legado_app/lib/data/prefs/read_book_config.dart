import 'package:flutter/foundation.dart';

/// 阅读排版配置（仅文本阅读需要的字段）。
///
/// 对应 Android `ReadBookConfig.Config`，但只保留 MVP 范围内的字段，
/// 删除所有 TTS / 朗读 / 漫画专用字段。
/// 默认值与 Android `DefaultData.readConfigs[0]` 一致。
///
/// 数值字段在 [ReadBookConfig.copyWith] / [ReadBookConfig.normalized] 时
/// 进行范围校验；非法持久化值回退到默认值，不导致启动失败。
@immutable
class ReadBookConfig {
  const ReadBookConfig({
    this.name = '',
    this.textSize = 20,
    this.letterSpacing = 0.1,
    this.lineSpacingExtra = 12,
    this.paragraphSpacing = 2,
    this.titleMode = 0,
    this.titleSize = 0,
    this.titleTopSpacing = 0,
    this.titleBottomSpacing = 0,
    this.paragraphIndent = '　　',
    this.underlineMode = 0,
    this.paddingTop = 6,
    this.paddingBottom = 6,
    this.paddingLeft = 16,
    this.paddingRight = 16,
    this.headerPaddingTop = 0,
    this.headerPaddingBottom = 0,
    this.headerPaddingLeft = 16,
    this.headerPaddingRight = 16,
    this.footerPaddingTop = 6,
    this.footerPaddingBottom = 6,
    this.footerPaddingLeft = 16,
    this.footerPaddingRight = 16,
    this.bgStr = '#EEEEEE',
    this.bgStrNight = '#000000',
    this.bgAlpha = 100,
    this.bgType = 0,
    this.bgTypeNight = 0,
    this.textColor = '#3E3D3B',
    this.textColorNight = '#ADADAD',
    this.textAccentColor = '#E53935',
    this.textAccentColorNight = '#FE4D55',
    this.pageAnim = 0,
    this.textFont = '',
    this.textBold = 0,
    this.showHeaderLine = false,
    this.showFooterLine = true,
    this.shareLayout = false,
    this.readBodyToLh = true,
    this.textFullJustify = true,
    this.textBottomJustify = true,
    this.useZhLayout = false,
  });

  /// 配置名。
  final String name;

  /// 文字大小（默认 20，范围 [6, 96]）。
  final int textSize;

  /// 字间距（默认 0.1，范围 [0.0, 2.0]）。
  final double letterSpacing;

  /// 行间距（默认 12，范围 [0, 64]）。
  final int lineSpacingExtra;

  /// 段距（默认 2，范围 [0, 64]）。
  final int paragraphSpacing;

  /// 标题位置（0:居左 1:居中 2:隐藏）。
  final int titleMode;

  /// 标题字号（0 表示与正文相同）。
  final int titleSize;

  /// 标题顶部间距。
  final int titleTopSpacing;

  /// 标题底部间距。
  final int titleBottomSpacing;

  /// 段落缩进字符串。
  final String paragraphIndent;

  /// 下划线模式（0/1/2）。
  final int underlineMode;

  /// 正文上 / 下 / 左 / 右 padding。
  final int paddingTop;
  final int paddingBottom;
  final int paddingLeft;
  final int paddingRight;

  /// 顶部 / 底部 padding（页眉页脚区域）。
  final int headerPaddingTop;
  final int headerPaddingBottom;
  final int headerPaddingLeft;
  final int headerPaddingRight;
  final int footerPaddingTop;
  final int footerPaddingBottom;
  final int footerPaddingLeft;
  final int footerPaddingRight;

  /// 日间背景（颜色字符串或图片路径，根据 bgType）。
  final String bgStr;

  /// 夜间背景。
  final String bgStrNight;

  /// 背景透明度（0-100）。
  final int bgAlpha;

  /// 日间背景类型（0:颜色 1:assets 2:其它图片）。
  final int bgType;

  /// 夜间背景类型。
  final int bgTypeNight;

  /// 日间文字颜色。
  final String textColor;

  /// 夜间文字颜色。
  final String textColorNight;

  /// 日间强调文字颜色。
  final String textAccentColor;

  /// 夜间强调文字颜色。
  final String textAccentColorNight;

  /// 翻页动画索引。
  final int pageAnim;

  /// 字体文件路径（空字符串表示系统默认）。
  final String textFont;

  /// 是否粗体（0:正常 1:粗体 2:细体）。
  final int textBold;

  /// 显示页眉分隔线。
  final bool showHeaderLine;

  /// 显示页脚分隔线。
  final bool showFooterLine;

  /// 共享排版。
  final bool shareLayout;

  /// 正文转半角/排版优化。
  final bool readBodyToLh;

  /// 两端对齐。
  final bool textFullJustify;

  /// 底部对齐。
  final bool textBottomJustify;

  /// 中文排版。
  final bool useZhLayout;

  /// 默认配置（对应 Android DefaultData.readConfigs[0]）。
  static const ReadBookConfig defaultConfig = ReadBookConfig();

  /// 从 JSON 恢复配置，非法值回退到默认值。
  factory ReadBookConfig.fromJson(Map<String, Object?> json) {
    int clampInt(Object? v, int def, int min, int max) {
      if (v is int) {
        if (v < min) return min;
        if (v > max) return max;
        return v;
      }
      return def;
    }

    double clampDouble(Object? v, double def, double min, double max) {
      if (v is double) {
        if (v < min) return min;
        if (v > max) return max;
        return v;
      }
      if (v is int) {
        final d = v.toDouble();
        if (d < min) return min;
        if (d > max) return max;
        return d;
      }
      return def;
    }

    String strOr(Object? v, String def) {
      if (v is String && v.isNotEmpty) return v;
      return def;
    }

    bool boolOr(Object? v, bool def) =>
        v is bool ? v : (v is int ? v != 0 : def);

    return ReadBookConfig(
      name: strOr(json['name'], ''),
      textSize: clampInt(json['textSize'], 20, 6, 96),
      letterSpacing: clampDouble(json['letterSpacing'], 0.1, 0.0, 2.0),
      lineSpacingExtra: clampInt(json['lineSpacingExtra'], 12, 0, 64),
      paragraphSpacing: clampInt(json['paragraphSpacing'], 2, 0, 64),
      titleMode: clampInt(json['titleMode'], 0, 0, 2),
      titleSize: clampInt(json['titleSize'], 0, 0, 96),
      titleTopSpacing: clampInt(json['titleTopSpacing'], 0, 0, 128),
      titleBottomSpacing: clampInt(json['titleBottomSpacing'], 0, 0, 128),
      paragraphIndent: strOr(json['paragraphIndent'], '　　'),
      underlineMode: clampInt(json['underlineMode'], 0, 0, 2),
      paddingTop: clampInt(json['paddingTop'], 6, 0, 128),
      paddingBottom: clampInt(json['paddingBottom'], 6, 0, 128),
      paddingLeft: clampInt(json['paddingLeft'], 16, 0, 128),
      paddingRight: clampInt(json['paddingRight'], 16, 0, 128),
      headerPaddingTop: clampInt(json['headerPaddingTop'], 0, 0, 128),
      headerPaddingBottom: clampInt(json['headerPaddingBottom'], 0, 0, 128),
      headerPaddingLeft: clampInt(json['headerPaddingLeft'], 16, 0, 128),
      headerPaddingRight: clampInt(json['headerPaddingRight'], 16, 0, 128),
      footerPaddingTop: clampInt(json['footerPaddingTop'], 6, 0, 128),
      footerPaddingBottom: clampInt(json['footerPaddingBottom'], 6, 0, 128),
      footerPaddingLeft: clampInt(json['footerPaddingLeft'], 16, 0, 128),
      footerPaddingRight: clampInt(json['footerPaddingRight'], 16, 0, 128),
      bgStr: strOr(json['bgStr'], '#EEEEEE'),
      bgStrNight: strOr(json['bgStrNight'], '#000000'),
      bgAlpha: clampInt(json['bgAlpha'], 100, 0, 100),
      bgType: clampInt(json['bgType'], 0, 0, 2),
      bgTypeNight: clampInt(json['bgTypeNight'], 0, 0, 2),
      textColor: strOr(json['textColor'], '#3E3D3B'),
      textColorNight: strOr(json['textColorNight'], '#ADADAD'),
      textAccentColor: strOr(json['textAccentColor'], '#E53935'),
      textAccentColorNight: strOr(json['textAccentColorNight'], '#FE4D55'),
      pageAnim: clampInt(json['pageAnim'], 0, 0, 6),
      textFont: json['textFont'] as String? ?? '',
      textBold: clampInt(json['textBold'], 0, 0, 2),
      showHeaderLine: boolOr(json['showHeaderLine'], false),
      showFooterLine: boolOr(json['showFooterLine'], true),
      shareLayout: boolOr(json['shareLayout'], false),
      readBodyToLh: boolOr(json['readBodyToLh'], true),
      textFullJustify: boolOr(json['textFullJustify'], true),
      textBottomJustify: boolOr(json['textBottomJustify'], true),
      useZhLayout: boolOr(json['useZhLayout'], false),
    );
  }

  /// 序列化为 JSON。
  Map<String, Object?> toJson() => <String, Object?>{
    'name': name,
    'textSize': textSize,
    'letterSpacing': letterSpacing,
    'lineSpacingExtra': lineSpacingExtra,
    'paragraphSpacing': paragraphSpacing,
    'titleMode': titleMode,
    'titleSize': titleSize,
    'titleTopSpacing': titleTopSpacing,
    'titleBottomSpacing': titleBottomSpacing,
    'paragraphIndent': paragraphIndent,
    'underlineMode': underlineMode,
    'paddingTop': paddingTop,
    'paddingBottom': paddingBottom,
    'paddingLeft': paddingLeft,
    'paddingRight': paddingRight,
    'headerPaddingTop': headerPaddingTop,
    'headerPaddingBottom': headerPaddingBottom,
    'headerPaddingLeft': headerPaddingLeft,
    'headerPaddingRight': headerPaddingRight,
    'footerPaddingTop': footerPaddingTop,
    'footerPaddingBottom': footerPaddingBottom,
    'footerPaddingLeft': footerPaddingLeft,
    'footerPaddingRight': footerPaddingRight,
    'bgStr': bgStr,
    'bgStrNight': bgStrNight,
    'bgAlpha': bgAlpha,
    'bgType': bgType,
    'bgTypeNight': bgTypeNight,
    'textColor': textColor,
    'textColorNight': textColorNight,
    'textAccentColor': textAccentColor,
    'textAccentColorNight': textAccentColorNight,
    'pageAnim': pageAnim,
    'textFont': textFont,
    'textBold': textBold,
    'showHeaderLine': showHeaderLine,
    'showFooterLine': showFooterLine,
    'shareLayout': shareLayout,
    'readBodyToLh': readBodyToLh,
    'textFullJustify': textFullJustify,
    'textBottomJustify': textBottomJustify,
    'useZhLayout': useZhLayout,
  };

  /// 创建副本，自动进行范围校验。
  ReadBookConfig copyWith({
    String? name,
    int? textSize,
    double? letterSpacing,
    int? lineSpacingExtra,
    int? paragraphSpacing,
    int? titleMode,
    int? titleSize,
    int? titleTopSpacing,
    int? titleBottomSpacing,
    String? paragraphIndent,
    int? underlineMode,
    int? paddingTop,
    int? paddingBottom,
    int? paddingLeft,
    int? paddingRight,
    int? headerPaddingTop,
    int? headerPaddingBottom,
    int? headerPaddingLeft,
    int? headerPaddingRight,
    int? footerPaddingTop,
    int? footerPaddingBottom,
    int? footerPaddingLeft,
    int? footerPaddingRight,
    String? bgStr,
    String? bgStrNight,
    int? bgAlpha,
    int? bgType,
    int? bgTypeNight,
    String? textColor,
    String? textColorNight,
    String? textAccentColor,
    String? textAccentColorNight,
    int? pageAnim,
    String? textFont,
    int? textBold,
    bool? showHeaderLine,
    bool? showFooterLine,
    bool? shareLayout,
    bool? readBodyToLh,
    bool? textFullJustify,
    bool? textBottomJustify,
    bool? useZhLayout,
  }) {
    return ReadBookConfig(
      name: name ?? this.name,
      textSize: _clampInt(textSize ?? this.textSize, 6, 96),
      letterSpacing: _clampDouble(
        letterSpacing ?? this.letterSpacing,
        0.0,
        2.0,
      ),
      lineSpacingExtra: _clampInt(
        lineSpacingExtra ?? this.lineSpacingExtra,
        0,
        64,
      ),
      paragraphSpacing: _clampInt(
        paragraphSpacing ?? this.paragraphSpacing,
        0,
        64,
      ),
      titleMode: _clampInt(titleMode ?? this.titleMode, 0, 2),
      titleSize: _clampInt(titleSize ?? this.titleSize, 0, 96),
      titleTopSpacing: _clampInt(
        titleTopSpacing ?? this.titleTopSpacing,
        0,
        128,
      ),
      titleBottomSpacing: _clampInt(
        titleBottomSpacing ?? this.titleBottomSpacing,
        0,
        128,
      ),
      paragraphIndent: paragraphIndent ?? this.paragraphIndent,
      underlineMode: _clampInt(underlineMode ?? this.underlineMode, 0, 2),
      paddingTop: _clampInt(paddingTop ?? this.paddingTop, 0, 128),
      paddingBottom: _clampInt(paddingBottom ?? this.paddingBottom, 0, 128),
      paddingLeft: _clampInt(paddingLeft ?? this.paddingLeft, 0, 128),
      paddingRight: _clampInt(paddingRight ?? this.paddingRight, 0, 128),
      headerPaddingTop: _clampInt(
        headerPaddingTop ?? this.headerPaddingTop,
        0,
        128,
      ),
      headerPaddingBottom: _clampInt(
        headerPaddingBottom ?? this.headerPaddingBottom,
        0,
        128,
      ),
      headerPaddingLeft: _clampInt(
        headerPaddingLeft ?? this.headerPaddingLeft,
        0,
        128,
      ),
      headerPaddingRight: _clampInt(
        headerPaddingRight ?? this.headerPaddingRight,
        0,
        128,
      ),
      footerPaddingTop: _clampInt(
        footerPaddingTop ?? this.footerPaddingTop,
        0,
        128,
      ),
      footerPaddingBottom: _clampInt(
        footerPaddingBottom ?? this.footerPaddingBottom,
        0,
        128,
      ),
      footerPaddingLeft: _clampInt(
        footerPaddingLeft ?? this.footerPaddingLeft,
        0,
        128,
      ),
      footerPaddingRight: _clampInt(
        footerPaddingRight ?? this.footerPaddingRight,
        0,
        128,
      ),
      bgStr: bgStr ?? this.bgStr,
      bgStrNight: bgStrNight ?? this.bgStrNight,
      bgAlpha: _clampInt(bgAlpha ?? this.bgAlpha, 0, 100),
      bgType: _clampInt(bgType ?? this.bgType, 0, 2),
      bgTypeNight: _clampInt(bgTypeNight ?? this.bgTypeNight, 0, 2),
      textColor: textColor ?? this.textColor,
      textColorNight: textColorNight ?? this.textColorNight,
      textAccentColor: textAccentColor ?? this.textAccentColor,
      textAccentColorNight: textAccentColorNight ?? this.textAccentColorNight,
      pageAnim: _clampInt(pageAnim ?? this.pageAnim, 0, 6),
      textFont: textFont ?? this.textFont,
      textBold: _clampInt(textBold ?? this.textBold, 0, 2),
      showHeaderLine: showHeaderLine ?? this.showHeaderLine,
      showFooterLine: showFooterLine ?? this.showFooterLine,
      shareLayout: shareLayout ?? this.shareLayout,
      readBodyToLh: readBodyToLh ?? this.readBodyToLh,
      textFullJustify: textFullJustify ?? this.textFullJustify,
      textBottomJustify: textBottomJustify ?? this.textBottomJustify,
      useZhLayout: useZhLayout ?? this.useZhLayout,
    );
  }

  static int _clampInt(int v, int min, int max) {
    if (v < min) return min;
    if (v > max) return max;
    return v;
  }

  static double _clampDouble(double v, double min, double max) {
    if (v < min) return min;
    if (v > max) return max;
    return v;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ReadBookConfig) return false;
    return other.name == name &&
        other.textSize == textSize &&
        other.letterSpacing == letterSpacing &&
        other.lineSpacingExtra == lineSpacingExtra &&
        other.paragraphSpacing == paragraphSpacing &&
        other.titleMode == titleMode &&
        other.titleSize == titleSize &&
        other.titleTopSpacing == titleTopSpacing &&
        other.titleBottomSpacing == titleBottomSpacing &&
        other.paragraphIndent == paragraphIndent &&
        other.underlineMode == underlineMode &&
        other.paddingTop == paddingTop &&
        other.paddingBottom == paddingBottom &&
        other.paddingLeft == paddingLeft &&
        other.paddingRight == paddingRight &&
        other.headerPaddingTop == headerPaddingTop &&
        other.headerPaddingBottom == headerPaddingBottom &&
        other.headerPaddingLeft == headerPaddingLeft &&
        other.headerPaddingRight == headerPaddingRight &&
        other.footerPaddingTop == footerPaddingTop &&
        other.footerPaddingBottom == footerPaddingBottom &&
        other.footerPaddingLeft == footerPaddingLeft &&
        other.footerPaddingRight == footerPaddingRight &&
        other.bgStr == bgStr &&
        other.bgStrNight == bgStrNight &&
        other.bgAlpha == bgAlpha &&
        other.bgType == bgType &&
        other.bgTypeNight == bgTypeNight &&
        other.textColor == textColor &&
        other.textColorNight == textColorNight &&
        other.textAccentColor == textAccentColor &&
        other.textAccentColorNight == textAccentColorNight &&
        other.pageAnim == pageAnim &&
        other.textFont == textFont &&
        other.textBold == textBold &&
        other.showHeaderLine == showHeaderLine &&
        other.showFooterLine == showFooterLine &&
        other.shareLayout == shareLayout &&
        other.readBodyToLh == readBodyToLh &&
        other.textFullJustify == textFullJustify &&
        other.textBottomJustify == textBottomJustify &&
        other.useZhLayout == useZhLayout;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
    name,
    textSize,
    letterSpacing,
    lineSpacingExtra,
    paragraphSpacing,
    titleMode,
    titleSize,
    titleTopSpacing,
    titleBottomSpacing,
    paragraphIndent,
    underlineMode,
    paddingTop,
    paddingBottom,
    paddingLeft,
    paddingRight,
    headerPaddingTop,
    headerPaddingBottom,
    headerPaddingLeft,
    headerPaddingRight,
    footerPaddingTop,
    footerPaddingBottom,
    footerPaddingLeft,
    footerPaddingRight,
    bgStr,
    bgStrNight,
    bgAlpha,
    bgType,
    bgTypeNight,
    textColor,
    textColorNight,
    textAccentColor,
    textAccentColorNight,
    pageAnim,
    textFont,
    textBold,
    showHeaderLine,
    showFooterLine,
    shareLayout,
    readBodyToLh,
    textFullJustify,
    textBottomJustify,
    useZhLayout,
  ]);
}
