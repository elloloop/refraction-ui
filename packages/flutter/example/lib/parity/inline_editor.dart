import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _column(List<Widget> children) => ConstrainedBox(
  constraints: const BoxConstraints(maxWidth: 384),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: children,
  ),
);

const _notes = RefractionInlineEditor(value: 'Notes about the launch.');

final Map<String, WidgetBuilder> examples = {
  'viewing': (_) => _column(const [
    _notes,
    RefractionInlineEditor(value: ''),
    RefractionInlineEditor(value: '', placeholder: 'Add a description'),
    RefractionInlineEditor(
      value:
          'A description that is much longer than one line of this editor, so that it wraps onto the lines below it and the frame grows to hold all of it.',
    ),
    RefractionInlineEditor(
      value: 'First line\n\nThird line after an empty one',
    ),
  ]),
  'one': (_) => _column(const [_notes]),
  'markdown': (_) => _column(const [
    RefractionInlineEditor(
      value:
          '# Launch\n- **Ada** writes the notes\n- [Grace](https://example.com) checks them',
    ),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column(const [_notes]),
  ),
};
