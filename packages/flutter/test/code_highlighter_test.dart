import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/src/internal/code_highlighter.dart';

void main() {
  // What the web makes of the same code; its test reads this file too.
  final cases = jsonDecode(
    File('../shared/__tests__/highlight-code.json').readAsStringSync(),
  ) as List;

  for (final {
        'language': String language,
        'code': String code,
        'coloured': List<dynamic> colored,
      }
      in cases.cast<Map<String, dynamic>>()) {
    test('colors $language: $code', () {
      final tokens = highlightCode(code, language);
      expect(tokens.map((token) => token.text).join(), code);
      expect([
        for (final (:text, :kind) in tokens)
          if (kind != null) [kind.name, text],
      ], colored);
    });
  }

  test('leaves code without a language, or with too much of it, plain', () {
    expect(highlightCode('let x = 1', null), [(text: 'let x = 1', kind: null)]);
    expect(highlightCode('let x = 1', 'nope'), [
      (text: 'let x = 1', kind: null),
    ]);
    final long = 'let x = 1\n' * 20000;
    expect(highlightCode(long, 'js'), [(text: long, kind: null)]);
    expect(highlightCode('', 'js'), isEmpty);
  });
}
