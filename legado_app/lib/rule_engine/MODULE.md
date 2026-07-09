# rule_engine 模块

- 模块职责：书源规则引擎（analyzer/parser/web_book/search/debug）。
- 允许依赖：core、domain、js_engine、data 抽象（Repository 接口）。
- 禁止依赖：Flutter Widget、platform impl、直接 dart:io。
- 是否允许 import dart:io：否。
- 是否允许 import Flutter widget：否。
- 是否允许依赖 platform impl：否。
- 后续 batch：D7-D11 parser、F1-F8 规则引擎。
