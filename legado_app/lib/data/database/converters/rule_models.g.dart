// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rule_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SearchRule _$SearchRuleFromJson(Map<String, dynamic> json) => _SearchRule(
  checkKeyWord: json['checkKeyWord'] as String?,
  bookList: json['bookList'] as String?,
  name: json['name'] as String?,
  author: json['author'] as String?,
  intro: json['intro'] as String?,
  kind: json['kind'] as String?,
  lastChapter: json['lastChapter'] as String?,
  updateTime: json['updateTime'] as String?,
  bookUrl: json['bookUrl'] as String?,
  coverUrl: json['coverUrl'] as String?,
  wordCount: json['wordCount'] as String?,
);

Map<String, dynamic> _$SearchRuleToJson(_SearchRule instance) =>
    <String, dynamic>{
      'checkKeyWord': ?instance.checkKeyWord,
      'bookList': ?instance.bookList,
      'name': ?instance.name,
      'author': ?instance.author,
      'intro': ?instance.intro,
      'kind': ?instance.kind,
      'lastChapter': ?instance.lastChapter,
      'updateTime': ?instance.updateTime,
      'bookUrl': ?instance.bookUrl,
      'coverUrl': ?instance.coverUrl,
      'wordCount': ?instance.wordCount,
    };

_ExploreRule _$ExploreRuleFromJson(Map<String, dynamic> json) => _ExploreRule(
  bookList: json['bookList'] as String?,
  name: json['name'] as String?,
  author: json['author'] as String?,
  intro: json['intro'] as String?,
  kind: json['kind'] as String?,
  lastChapter: json['lastChapter'] as String?,
  updateTime: json['updateTime'] as String?,
  bookUrl: json['bookUrl'] as String?,
  coverUrl: json['coverUrl'] as String?,
  wordCount: json['wordCount'] as String?,
);

Map<String, dynamic> _$ExploreRuleToJson(_ExploreRule instance) =>
    <String, dynamic>{
      'bookList': ?instance.bookList,
      'name': ?instance.name,
      'author': ?instance.author,
      'intro': ?instance.intro,
      'kind': ?instance.kind,
      'lastChapter': ?instance.lastChapter,
      'updateTime': ?instance.updateTime,
      'bookUrl': ?instance.bookUrl,
      'coverUrl': ?instance.coverUrl,
      'wordCount': ?instance.wordCount,
    };

_BookInfoRule _$BookInfoRuleFromJson(Map<String, dynamic> json) =>
    _BookInfoRule(
      init: json['init'] as String?,
      name: json['name'] as String?,
      author: json['author'] as String?,
      intro: json['intro'] as String?,
      kind: json['kind'] as String?,
      lastChapter: json['lastChapter'] as String?,
      updateTime: json['updateTime'] as String?,
      coverUrl: json['coverUrl'] as String?,
      tocUrl: json['tocUrl'] as String?,
      wordCount: json['wordCount'] as String?,
      canReName: json['canReName'] as String?,
      downloadUrls: json['downloadUrls'] as String?,
    );

Map<String, dynamic> _$BookInfoRuleToJson(_BookInfoRule instance) =>
    <String, dynamic>{
      'init': ?instance.init,
      'name': ?instance.name,
      'author': ?instance.author,
      'intro': ?instance.intro,
      'kind': ?instance.kind,
      'lastChapter': ?instance.lastChapter,
      'updateTime': ?instance.updateTime,
      'coverUrl': ?instance.coverUrl,
      'tocUrl': ?instance.tocUrl,
      'wordCount': ?instance.wordCount,
      'canReName': ?instance.canReName,
      'downloadUrls': ?instance.downloadUrls,
    };

_TocRule _$TocRuleFromJson(Map<String, dynamic> json) => _TocRule(
  preUpdateJs: json['preUpdateJs'] as String?,
  chapterList: json['chapterList'] as String?,
  chapterName: json['chapterName'] as String?,
  chapterUrl: json['chapterUrl'] as String?,
  formatJs: json['formatJs'] as String?,
  isVolume: json['isVolume'] as String?,
  isVip: json['isVip'] as String?,
  isPay: json['isPay'] as String?,
  updateTime: json['updateTime'] as String?,
  nextTocUrl: json['nextTocUrl'] as String?,
);

Map<String, dynamic> _$TocRuleToJson(_TocRule instance) => <String, dynamic>{
  'preUpdateJs': ?instance.preUpdateJs,
  'chapterList': ?instance.chapterList,
  'chapterName': ?instance.chapterName,
  'chapterUrl': ?instance.chapterUrl,
  'formatJs': ?instance.formatJs,
  'isVolume': ?instance.isVolume,
  'isVip': ?instance.isVip,
  'isPay': ?instance.isPay,
  'updateTime': ?instance.updateTime,
  'nextTocUrl': ?instance.nextTocUrl,
};

_ContentRule _$ContentRuleFromJson(Map<String, dynamic> json) => _ContentRule(
  content: json['content'] as String?,
  subContent: json['subContent'] as String?,
  title: json['title'] as String?,
  nextContentUrl: json['nextContentUrl'] as String?,
  webJs: json['webJs'] as String?,
  sourceRegex: json['sourceRegex'] as String?,
  replaceRegex: json['replaceRegex'] as String?,
  imageStyle: json['imageStyle'] as String?,
  imageDecode: json['imageDecode'] as String?,
  payAction: json['payAction'] as String?,
  callBackJs: json['callBackJs'] as String?,
);

Map<String, dynamic> _$ContentRuleToJson(_ContentRule instance) =>
    <String, dynamic>{
      'content': ?instance.content,
      'subContent': ?instance.subContent,
      'title': ?instance.title,
      'nextContentUrl': ?instance.nextContentUrl,
      'webJs': ?instance.webJs,
      'sourceRegex': ?instance.sourceRegex,
      'replaceRegex': ?instance.replaceRegex,
      'imageStyle': ?instance.imageStyle,
      'imageDecode': ?instance.imageDecode,
      'payAction': ?instance.payAction,
      'callBackJs': ?instance.callBackJs,
    };

_ReviewRule _$ReviewRuleFromJson(Map<String, dynamic> json) => _ReviewRule(
  reviewUrl: json['reviewUrl'] as String?,
  avatarRule: json['avatarRule'] as String?,
  contentRule: json['contentRule'] as String?,
  postTimeRule: json['postTimeRule'] as String?,
  reviewQuoteUrl: json['reviewQuoteUrl'] as String?,
  voteUpUrl: json['voteUpUrl'] as String?,
  voteDownUrl: json['voteDownUrl'] as String?,
  postReviewUrl: json['postReviewUrl'] as String?,
  postQuoteUrl: json['postQuoteUrl'] as String?,
  deleteUrl: json['deleteUrl'] as String?,
);

Map<String, dynamic> _$ReviewRuleToJson(_ReviewRule instance) =>
    <String, dynamic>{
      'reviewUrl': ?instance.reviewUrl,
      'avatarRule': ?instance.avatarRule,
      'contentRule': ?instance.contentRule,
      'postTimeRule': ?instance.postTimeRule,
      'reviewQuoteUrl': ?instance.reviewQuoteUrl,
      'voteUpUrl': ?instance.voteUpUrl,
      'voteDownUrl': ?instance.voteDownUrl,
      'postReviewUrl': ?instance.postReviewUrl,
      'postQuoteUrl': ?instance.postQuoteUrl,
      'deleteUrl': ?instance.deleteUrl,
    };
