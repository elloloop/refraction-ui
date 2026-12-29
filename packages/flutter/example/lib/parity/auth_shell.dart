import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _text = TextStyle(fontSize: 14, height: 1.5);

Widget _words() => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: 12,
  children: [
    const Text(
      'Sign in to your workspace',
      style: TextStyle(fontSize: 14, height: 1.5, fontWeight: FontWeight.w600),
    ),
    const Text('We send a link to your email address.', style: _text),
    RefractionButton(onPressed: () {}, child: const Text('Send the link')),
  ],
);

Widget _shell(Widget shell) => SizedBox(height: 752, child: shell);

Widget _card({
  RefractionAuthShellMaxWidth maxWidth = RefractionAuthShellMaxWidth.sm,
  RefractionAuthShellPosition position = RefractionAuthShellPosition.center,
  bool showBackground = true,
  Widget? child,
}) => _shell(
  RefractionAuthShell(
    maxWidth: maxWidth,
    position: position,
    showBackground: showBackground,
    child: RefractionAuthShellCard(child: child ?? _words()),
  ),
);

final Map<String, WidgetBuilder> examples = {
  'default': (context) => _card(),
  'extra-small': (context) => _card(maxWidth: RefractionAuthShellMaxWidth.xs),
  'medium': (context) => _card(maxWidth: RefractionAuthShellMaxWidth.md),
  'start-position': (context) =>
      _card(position: RefractionAuthShellPosition.left),
  'no-background': (context) => _card(showBackground: false),
  'inherited-text': (context) => _card(
    child: const Text(
      'Words with no size of their own, long enough to run on to a second line of the card.',
    ),
  ),
  'tall': (context) => _card(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        for (var i = 0; i < 36; i++) Text('Step ${i + 1}', style: _text),
      ],
    ),
  ),
  'rtl': (context) => Directionality(
    textDirection: TextDirection.rtl,
    child: _card(position: RefractionAuthShellPosition.left),
  ),
};
