// 模块边界 import 检查脚本（轻量）。
//
// 检查规则见 docs/module_boundaries.md：
// - reader_engine/{layout,pagination,page_turning} 不得 import package:flutter
// - rule_engine/* 不得 import package:flutter
// - js_engine/* 不得 import package:flutter
// - domain/* 不得 import package:flutter
// - features/* 不得 import data/database 或 core/platform/impl
// - public barrel 文件不得 export /impl/、.g.dart、.freezed.dart
//
// 运行：dart run tool/check_module_boundaries.dart
// 退出码：0 通过；1 有违规。
//
// 注意：本脚本位于 lib/ 之外（tool/），可使用 dart:io；不受 lib 模块边界约束。

import 'dart:io';

/// 单条违规记录。
class Violation {
  const Violation(this.file, this.rule, this.detail);

  final String file;
  final String rule;
  final String detail;

  @override
  String toString() => '[$rule] $file :: $detail';
}

/// import 语句匹配的正则。
final RegExp _importRe = RegExp(r'''^\s*import\s+['"]([^'"]+)['"]''');

/// export 语句匹配的正则。
final RegExp _exportRe = RegExp(r'''^\s*export\s+['"]([^'"]+)['"]''');

/// 判定路径是否位于指定模块子树下（posix 风格相对路径）。
bool _under(String path, String prefix) =>
    path.contains('/$prefix/') || path.endsWith(prefix);

/// 已知的 public barrel 文件（模块根 barrel，对外暴露抽象/factory/capability）。
///
/// 这些文件不得 export /impl/、.g.dart、.freezed.dart。
final Set<String> _knownBarrels = <String>{
  'lib/js_engine/js_engine.dart',
  'lib/rule_engine/rule_engine.dart',
  'lib/network/network.dart',
  'lib/data/database/database.dart',
  'lib/data/prefs/prefs.dart',
  'lib/data/backup/backup.dart',
};

/// 判定文件是否为 public barrel 文件。
bool _isBarrel(String rel) => _knownBarrels.contains(rel);

void main(List<String> args) {
  final String root = Directory.current.path;
  final libDir = Directory('$root/lib');
  if (!libDir.existsSync()) {
    stderr.writeln('lib/ not found at $libDir');
    exit(1);
  }

  final violations = <Violation>[];

  for (final entity in libDir.listSync(recursive: true)) {
    if (entity is! File) continue;
    final String abs = entity.path;
    if (!abs.endsWith('.dart')) continue;
    // 跳过生成文件
    if (abs.endsWith('.g.dart') || abs.endsWith('.freezed.dart')) continue;
    final String rel = abs.substring(root.length + 1).replaceAll('\\', '/');

    final List<String> lines = entity.readAsLinesSync();

    // --- import 检查 ---
    for (final line in lines) {
      final match = _importRe.firstMatch(line);
      if (match == null) continue;
      final String imp = match.group(1)!;

      // 规则：reader_engine/{layout,pagination,page_turning} 禁 package:flutter
      if ((_under(rel, 'reader_engine/layout') ||
              _under(rel, 'reader_engine/pagination') ||
              _under(rel, 'reader_engine/page_turning')) &&
          imp.startsWith('package:flutter/')) {
        violations.add(Violation(rel, 'reader_engine-no-flutter', imp));
      }

      // 规则：rule_engine 禁 package:flutter/（Flutter SDK，不含 flutter_js 等）
      if (_under(rel, 'rule_engine') && imp.startsWith('package:flutter/')) {
        violations.add(Violation(rel, 'rule_engine-no-flutter', imp));
      }

      // 规则：js_engine 禁 package:flutter/（Flutter SDK，不含 flutter_js 等）
      if (_under(rel, 'js_engine') && imp.startsWith('package:flutter/')) {
        violations.add(Violation(rel, 'js_engine-no-flutter', imp));
      }

      // 规则：domain 禁 package:flutter/（Flutter SDK，不含 flutter_js 等）
      if (_under(rel, 'domain') && imp.startsWith('package:flutter/')) {
        violations.add(Violation(rel, 'domain-no-flutter', imp));
      }

      // 规则：features 禁 data/database 与 core/platform/impl
      if (_under(rel, 'features')) {
        if (imp.contains('data/database') || imp.contains('data/network')) {
          violations.add(Violation(rel, 'features-no-data-impl', imp));
        }
        if (imp.contains('core/platform/impl')) {
          violations.add(Violation(rel, 'features-no-platform-impl', imp));
        }
      }
    }

    // --- barrel export 检查 ---
    // public barrel 文件不得 export /impl/、.g.dart、.freezed.dart
    if (_isBarrel(rel)) {
      for (final line in lines) {
        final match = _exportRe.firstMatch(line);
        if (match == null) continue;
        final String exp = match.group(1)!;

        if (exp.contains('/impl/')) {
          violations.add(Violation(rel, 'barrel-no-impl-export', exp));
        }
        if (exp.endsWith('.g.dart')) {
          violations.add(Violation(rel, 'barrel-no-generated-export', exp));
        }
        if (exp.endsWith('.freezed.dart')) {
          violations.add(Violation(rel, 'barrel-no-generated-export', exp));
        }
      }
    }
  }

  if (violations.isEmpty) {
    stdout.writeln('module boundaries: OK (no violations)');
    exit(0);
  } else {
    stdout.writeln('module boundaries: ${violations.length} violation(s)');
    for (final v in violations) {
      stdout.writeln(v.toString());
    }
    exit(1);
  }
}
