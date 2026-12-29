import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _greet = r'''// Say hello to somebody.
function greet(name) {
  return `Hello, ${name}!`
}''';

final _long = [
  'const message = "A line of code that is much longer than the room there is for it, so it wraps or scrolls"',
  for (var index = 2; index <= 14; index++) 'const line$index = $index',
].join('\n');

final Map<String, WidgetBuilder> examples = {
  'basic': (_) => RefractionCodeEditor(
    language: 'js',
    initialValue: _greet,
    actions: [
      RefractionCodeEditorAction(label: 'Copy', onClick: () {}),
      RefractionCodeEditorAction(label: 'Run', onClick: () {}),
    ],
  ),
  'empty': (_) =>
      const RefractionCodeEditor(language: 'sql', placeholder: 'Write a query'),
  'readonly': (_) => const RefractionCodeEditor(
    language: 'python',
    readOnly: true,
    initialValue: 'print("Ada Lovelace")',
  ),
  'sizes': (_) => const Column(
    spacing: 16,
    children: [
      RefractionCodeEditor(
        size: RefractionCodeEditorSize.sm,
        initialValue: 'Small',
      ),
      RefractionCodeEditor(
        size: RefractionCodeEditorSize.lg,
        initialValue: 'Large',
      ),
    ],
  ),
  'long': (_) =>
      RefractionCodeEditor(language: 'typescript', initialValue: _long),
  'dark': (_) => RefractionCodeEditor(
    theme: RefractionThemeData.dark().copyWith(fontFamily: 'Inter'),
    language: 'go',
    initialValue: 'package main\n\nfunc main() {}',
  ),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: RefractionCodeEditor(
      language: 'js',
      initialValue: _greet,
      actions: [RefractionCodeEditorAction(label: 'Run', onClick: () {})],
    ),
  ),
};
