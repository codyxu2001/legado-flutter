/// Compatibility transform for Android/Rhino synchronous E5 host calls.
///
/// flutter_js host messages cannot block the Dart isolate while Dio performs
/// asynchronous I/O. Android source rules nevertheless call E5 methods
/// synchronously. This scanner rewrites only registered E5 calls to awaited
/// expressions and runs the original rule body in an async IIFE. Strings,
/// comments, templates, and regular-expression literals are skipped.
final class AndroidSyncNetworkCompat {
  AndroidSyncNetworkCompat._();

  static const Set<String> _networkMethods = {
    'ajax',
    'ajaxAll',
    'ajaxTestAll',
    'connect',
    'get',
    'head',
    'post',
    'getCookie',
  };

  static String transform(String script, {required Set<String> asyncMethods}) {
    final enabled = _networkMethods.intersection(asyncMethods);
    if (enabled.isEmpty || !script.contains('java.')) return script;

    final edits = <_Edit>[];
    var index = 0;
    while (index < script.length) {
      final skipped = _skipLiteralOrComment(script, index);
      if (skipped != index) {
        index = skipped;
        continue;
      }
      if (_startsWithJavaCall(script, index, enabled)) {
        final methodStart = index + 5;
        final openParen = script.indexOf('(', methodStart);
        final closeParen = _matchingParen(script, openParen);
        if (closeParen > openParen &&
            !_isAlreadyAwaited(script, index) &&
            !_usesPromiseChain(script, closeParen + 1)) {
          edits
            ..add(_Edit(index, '(await '))
            ..add(_Edit(closeParen + 1, ')'));
        }
        index = closeParen > openParen ? closeParen + 1 : index + 1;
        continue;
      }
      index++;
    }
    if (edits.isEmpty) return script;

    final expressionStart = _lastExpressionStart(script);
    var adjustedExpressionStart = expressionStart;
    for (final edit in edits) {
      if (edit.offset < expressionStart) {
        adjustedExpressionStart += edit.text.length;
      }
    }

    final buffer = StringBuffer();
    var sourceOffset = 0;
    for (final edit in edits) {
      buffer
        ..write(script.substring(sourceOffset, edit.offset))
        ..write(edit.text);
      sourceOffset = edit.offset;
    }
    buffer.write(script.substring(sourceOffset));
    final transformed = buffer.toString();

    if (expressionStart < 0) {
      return '(async () => {\n$transformed\n})()';
    }
    final prefix = _makeAsiExplicit(
      transformed.substring(0, adjustedExpressionStart),
    );
    var expression = transformed.substring(adjustedExpressionStart).trim();
    while (expression.endsWith(';')) {
      expression = expression.substring(0, expression.length - 1).trimRight();
    }
    return '(async () => {\n$prefix\nreturn await ($expression);\n})()';
  }

  static bool _startsWithJavaCall(
    String source,
    int index,
    Set<String> enabled,
  ) {
    if (!source.startsWith('java.', index)) return false;
    if (index > 0 && _isIdentifierPart(source.codeUnitAt(index - 1))) {
      return false;
    }
    var cursor = index + 5;
    while (cursor < source.length &&
        _isIdentifierPart(source.codeUnitAt(cursor))) {
      cursor++;
    }
    final method = source.substring(index + 5, cursor);
    if (!enabled.contains(method)) return false;
    while (cursor < source.length && _isWhitespace(source.codeUnitAt(cursor))) {
      cursor++;
    }
    return cursor < source.length && source.codeUnitAt(cursor) == 0x28;
  }

  static bool _isAlreadyAwaited(String source, int index) {
    var cursor = index - 1;
    while (cursor >= 0 && _isWhitespace(source.codeUnitAt(cursor))) {
      cursor--;
    }
    final end = cursor + 1;
    while (cursor >= 0 && _isIdentifierPart(source.codeUnitAt(cursor))) {
      cursor--;
    }
    return source.substring(cursor + 1, end) == 'await';
  }

  static bool _usesPromiseChain(String source, int index) {
    var cursor = index;
    while (cursor < source.length && _isWhitespace(source.codeUnitAt(cursor))) {
      cursor++;
    }
    for (final name in const ['.then', '.catch', '.finally']) {
      if (source.startsWith(name, cursor)) return true;
    }
    return false;
  }

  static int _matchingParen(String source, int openParen) {
    var depth = 0;
    var index = openParen;
    while (index < source.length) {
      final skipped = _skipLiteralOrComment(source, index);
      if (skipped != index) {
        index = skipped;
        continue;
      }
      final unit = source.codeUnitAt(index);
      if (unit == 0x28) depth++;
      if (unit == 0x29 && --depth == 0) return index;
      index++;
    }
    return -1;
  }

  static int _lastExpressionStart(String source) {
    final boundaries = <int>[0];
    var paren = 0;
    var bracket = 0;
    var brace = 0;
    var index = 0;
    while (index < source.length) {
      final skipped = _skipLiteralOrComment(source, index);
      if (skipped != index) {
        index = skipped;
        continue;
      }
      switch (source.codeUnitAt(index)) {
        case 0x28:
          paren++;
        case 0x29:
          if (paren > 0) paren--;
        case 0x5B:
          bracket++;
        case 0x5D:
          if (bracket > 0) bracket--;
        case 0x7B:
          brace++;
        case 0x7D:
          if (brace > 0) brace--;
          if (paren == 0 && bracket == 0 && brace == 0) {
            boundaries.add(index + 1);
          }
        case 0x3B:
          if (paren == 0 && bracket == 0 && brace == 0) {
            boundaries.add(index + 1);
          }
        case 0x0A:
        case 0x0D:
          if (paren == 0 && bracket == 0 && brace == 0) {
            boundaries.add(index + 1);
          }
      }
      index++;
    }

    for (final boundary in boundaries.reversed) {
      final candidate = source.substring(boundary).trim();
      if (_looksLikeExpression(candidate)) {
        return boundary + source.substring(boundary).indexOf(candidate);
      }
    }
    return -1;
  }

  static String _makeAsiExplicit(String source) {
    final output = StringBuffer();
    var paren = 0;
    var bracket = 0;
    var brace = 0;
    var index = 0;
    while (index < source.length) {
      final skipped = _skipLiteralOrComment(source, index);
      if (skipped != index) {
        output.write(source.substring(index, skipped));
        index = skipped;
        continue;
      }
      final unit = source.codeUnitAt(index);
      switch (unit) {
        case 0x28:
          paren++;
        case 0x29:
          if (paren > 0) paren--;
        case 0x5B:
          bracket++;
        case 0x5D:
          if (bracket > 0) bracket--;
        case 0x7B:
          brace++;
        case 0x7D:
          if (brace > 0) brace--;
      }
      if ((unit == 0x0A || unit == 0x0D) &&
          paren == 0 &&
          bracket == 0 &&
          brace == 0 &&
          _needsSemicolonBeforeNewline(source, index)) {
        output.write(';');
      }
      output.writeCharCode(unit);
      index++;
    }
    return output.toString();
  }

  static bool _needsSemicolonBeforeNewline(String source, int newline) {
    var before = newline - 1;
    while (before >= 0 &&
        (source.codeUnitAt(before) == 0x20 ||
            source.codeUnitAt(before) == 0x09)) {
      before--;
    }
    if (before < 0 || ';,{([=:+-*/%&|!?<>.'.contains(source[before])) {
      return false;
    }
    var after = newline + 1;
    while (after < source.length && _isWhitespace(source.codeUnitAt(after))) {
      after++;
    }
    if (after >= source.length) return true;
    if ('.,)]}:+-*/%&|!?<>'.contains(source[after])) {
      return false;
    }
    final tail = source.substring(after);
    return !tail.startsWith('else') &&
        !tail.startsWith('catch') &&
        !tail.startsWith('finally');
  }

  static bool _looksLikeExpression(String candidate) {
    if (candidate.isEmpty) return false;
    const statements = [
      'var ',
      'let ',
      'const ',
      'function ',
      'async function ',
      'class ',
      'if ',
      'if(',
      'for ',
      'for(',
      'while ',
      'while(',
      'switch ',
      'switch(',
      'try ',
      'try{',
      'throw ',
      'return ',
      'import ',
      'export ',
      'else',
      'catch',
      'finally',
    ];
    return !statements.any(candidate.startsWith);
  }

  static int _skipLiteralOrComment(String source, int index) {
    if (index >= source.length) return index;
    final unit = source.codeUnitAt(index);
    if (unit == 0x22 || unit == 0x27) {
      return _skipQuoted(source, index, unit);
    }
    if (unit == 0x60) return _skipTemplate(source, index);
    if (unit == 0x2F && index + 1 < source.length) {
      final next = source.codeUnitAt(index + 1);
      if (next == 0x2F) {
        final end = source.indexOf('\n', index + 2);
        return end < 0 ? source.length : end;
      }
      if (next == 0x2A) {
        final end = source.indexOf('*/', index + 2);
        return end < 0 ? source.length : end + 2;
      }
      if (_canStartRegex(source, index)) {
        return _skipRegex(source, index);
      }
    }
    return index;
  }

  static int _skipQuoted(String source, int start, int quote) {
    var escaped = false;
    for (var index = start + 1; index < source.length; index++) {
      final unit = source.codeUnitAt(index);
      if (escaped) {
        escaped = false;
      } else if (unit == 0x5C) {
        escaped = true;
      } else if (unit == quote) {
        return index + 1;
      }
    }
    return source.length;
  }

  static int _skipTemplate(String source, int start) {
    var escaped = false;
    for (var index = start + 1; index < source.length; index++) {
      final unit = source.codeUnitAt(index);
      if (escaped) {
        escaped = false;
      } else if (unit == 0x5C) {
        escaped = true;
      } else if (unit == 0x60) {
        return index + 1;
      }
    }
    return source.length;
  }

  static int _skipRegex(String source, int start) {
    var escaped = false;
    var inClass = false;
    var index = start + 1;
    for (; index < source.length; index++) {
      final unit = source.codeUnitAt(index);
      if (escaped) {
        escaped = false;
      } else if (unit == 0x5C) {
        escaped = true;
      } else if (unit == 0x5B) {
        inClass = true;
      } else if (unit == 0x5D) {
        inClass = false;
      } else if (unit == 0x2F && !inClass) {
        index++;
        while (index < source.length &&
            _isIdentifierPart(source.codeUnitAt(index))) {
          index++;
        }
        return index;
      }
    }
    return source.length;
  }

  static bool _canStartRegex(String source, int slash) {
    var cursor = slash - 1;
    while (cursor >= 0 && _isWhitespace(source.codeUnitAt(cursor))) {
      cursor--;
    }
    if (cursor < 0) return true;
    return '([{:;,=!?&|+-*%^~<>'.codeUnits.contains(source.codeUnitAt(cursor));
  }

  static bool _isWhitespace(int unit) =>
      unit == 0x20 || unit == 0x09 || unit == 0x0A || unit == 0x0D;

  static bool _isIdentifierPart(int unit) =>
      (unit >= 0x30 && unit <= 0x39) ||
      (unit >= 0x41 && unit <= 0x5A) ||
      (unit >= 0x61 && unit <= 0x7A) ||
      unit == 0x5F ||
      unit == 0x24;
}

final class _Edit {
  const _Edit(this.offset, this.text);

  final int offset;
  final String text;
}
