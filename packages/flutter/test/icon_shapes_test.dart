import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Places that show what a browser draws itself, for which the package has no
/// drawing of its own: the box of a task in Markdown.
const _allowed = {
  'lib/src/components/markdown_renderer.dart': ['check_box'],
};

final _material = RegExp(r'(?<![\w$])Icons\.(\w+)');

void main() {
  test('no component draws a Material icon of its own', () {
    final found = <String>[];
    for (final root in ['lib', '../flutter_media/lib']) {
      final folder = Directory(root);
      if (!folder.existsSync()) continue;
      for (final file in folder.listSync(recursive: true).whereType<File>()) {
        final path = file.path.replaceAll(r'\', '/');
        if (!path.endsWith('.dart')) continue;
        final lines = file.readAsLinesSync();
        for (var index = 0; index < lines.length; index++) {
          // A doc comment may show what a user passes.
          final code = lines[index].split('//').first;
          for (final match in _material.allMatches(code)) {
            final name = match.group(1)!;
            final allowed = _allowed[path] ?? const [];
            if (allowed.any(name.startsWith)) continue;
            found.add('$path:${index + 1} Icons.$name');
          }
        }
      }
    }

    expect(
      found,
      isEmpty,
      reason:
          'A component draws the package\'s own icons, the same as on the web. '
          'Use RefractionIcon with a shape of RefractionIcons (add the drawing '
          'to lib/src/internal/line_icon_shapes.dart if it is missing), not a '
          'Material icon:\n${found.join('\n')}',
    );
  });
}
