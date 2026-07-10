/// Legacy migration scope classification.
///
/// Central place that documents which legacy feature areas are in the current
/// MVP scope (找书/管理书/文本阅读) and which are explicitly excluded.
///
/// This file does NOT read any real database file and does NOT modify the
/// Flutter drift schema.
library;

/// Feature areas excluded from the current migration scope.
///
/// These map to tables/columns that the LegacyDbImporter (C9) must skip.
enum OutOfScopeArea {
  tts,
  rss,
  dict,
  ruleSubscription,
  manga,
  audio,
  video,
  lyrics,
  danmaku,
  fullMediaSession,
}

/// Human-readable description of an out-of-scope area.
String outOfScopeAreaLabel(OutOfScopeArea area) {
  switch (area) {
    case OutOfScopeArea.tts:
      return 'TTS / 听书 / 朗读';
    case OutOfScopeArea.rss:
      return 'RSS 阅读';
    case OutOfScopeArea.dict:
      return '字典';
    case OutOfScopeArea.ruleSubscription:
      return '规则订阅';
    case OutOfScopeArea.manga:
      return '漫画';
    case OutOfScopeArea.audio:
      return '音频';
    case OutOfScopeArea.video:
      return '视频';
    case OutOfScopeArea.lyrics:
      return '歌词';
    case OutOfScopeArea.danmaku:
      return '弹幕';
    case OutOfScopeArea.fullMediaSession:
      return '完整 MediaSession';
  }
}

/// MVP main-chain feature areas that ARE in scope.
enum InScopeArea {
  bookSource,
  book,
  bookGroup,
  bookChapter,
  contentCache,
  bookmark,
  readingProgress,
  searchHistory,
  searchCache,
  cookie,
  replaceRule,
  txtTocRule,
  readRecord,
  cache,
}

/// Human-readable label for an in-scope area.
String inScopeAreaLabel(InScopeArea area) {
  switch (area) {
    case InScopeArea.bookSource:
      return '书源';
    case InScopeArea.book:
      return '书籍';
    case InScopeArea.bookGroup:
      return '分组';
    case InScopeArea.bookChapter:
      return '章节';
    case InScopeArea.contentCache:
      return '正文缓存';
    case InScopeArea.bookmark:
      return '书签';
    case InScopeArea.readingProgress:
      return '阅读进度';
    case InScopeArea.searchHistory:
      return '搜索历史';
    case InScopeArea.searchCache:
      return '搜索缓存';
    case InScopeArea.cookie:
      return 'cookie';
    case InScopeArea.replaceRule:
      return '替换规则';
    case InScopeArea.txtTocRule:
      return 'TXT 目录规则';
    case InScopeArea.readRecord:
      return '阅读记录';
    case InScopeArea.cache:
      return 'cache';
  }
}
