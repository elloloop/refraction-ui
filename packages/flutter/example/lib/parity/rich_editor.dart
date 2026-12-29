import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _markdown = '''## Meeting notes

A plain first line.

Some **bold**, *italic*, ~~struck~~ and `code` words, and [a link](#x).

- Apples
- Pears

1. First
2. Second

> A quote worth keeping.''';

final Map<String, WidgetBuilder> examples = {
  'empty': (_) => const RefractionRichEditor(),
  'filled': (_) =>
      const RefractionRichEditor(initialValue: _markdown, maxLines: null),
  'counted': (_) => const RefractionRichEditor(
    initialValue: 'Ada Lovelace wrote the first program.',
    showCount: true,
    maxLength: 200,
  ),
  'readonly': (_) => const RefractionRichEditor(
    initialValue: _markdown,
    readOnly: true,
    maxLines: null,
  ),
  'bare': (_) => Column(
    spacing: 16,
    children: [
      const RefractionRichEditor(
        showToolbar: false,
        placeholder: 'Write a reply',
      ),
      RefractionRichEditor(
        showToolbar: false,
        initialValue: ('A line that goes on and on. ' * 12).trim(),
      ),
    ],
  ),
  'rtl': (_) => const Directionality(
    textDirection: TextDirection.rtl,
    child: RefractionRichEditor(
      initialValue: 'A plain first line.\n\n- Apples\n- Pears',
      showCount: true,
    ),
  ),
};
