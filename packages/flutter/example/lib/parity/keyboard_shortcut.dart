import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _shortcuts = [
  ['Mod', 'K'],
  ['Shift', 'Alt', 'P'],
  ['Escape'],
  ['ArrowUp'],
  ['Mod', 'Enter'],
  ['?'],
  ['Mod', 'Shift', 'Backspace'],
];
const _names = [
  ['Tab'],
  ['Space'],
  ['Delete'],
  ['PageUp'],
  ['Home'],
  ['F1'],
  ['Meta', 'ArrowDown'],
  ['ctrl', 'option', 'n'],
  ['G', 'H'],
];

Widget _column(double gap, List<Widget> children) => SizedBox(
  width: 256,
  child: Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: gap,
    children: children,
  ),
);

Widget _list(List<List<String>> lists, RefractionKeyPlatform? platform) =>
    _column(8, [
      for (final keys in lists)
        RefractionShortcutBadge(keys: keys, platform: platform),
    ]);

final Map<String, WidgetBuilder> examples = {
  'keys': (context) => _list(_shortcuts, RefractionKeyPlatform.other),
  'apple': (context) => _list(_shortcuts, RefractionKeyPlatform.apple),
  'detected': (context) => _list(const [
    ['Mod', 'S'],
  ], null),
  'names': (context) => _list(_names, RefractionKeyPlatform.other),
  'in-button': (context) => RefractionShortcutProvider(
    child: _column(16, [
      RefractionButton(
        variant: RefractionButtonVariant.outline,
        onPressed: () {},
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            Text('Search'),
            RefractionShortcutBadge(
              keys: ['Mod', 'K'],
              platform: RefractionKeyPlatform.other,
            ),
          ],
        ),
      ),
      SizedBox(
        width: double.infinity,
        child: RefractionShortcutHint(
          shortcut: 'Alt+N',
          platform: RefractionKeyPlatform.other,
          child: RefractionButton(
            variant: RefractionButtonVariant.outline,
            onPressed: () {},
            child: const Text('New folder'),
          ),
        ),
      ),
    ]),
  ),
  'narrow': (context) => const SizedBox(
    width: 128,
    child: Align(
      alignment: AlignmentDirectional.topStart,
      child: RefractionShortcutBadge(
        keys: ['Ctrl', 'Alt', 'Shift', 'Meta', 'K'],
        platform: RefractionKeyPlatform.other,
      ),
    ),
  ),
  'rtl': (context) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column(8, const [
      RefractionShortcutBadge(
        keys: ['Mod', 'Shift', 'K'],
        platform: RefractionKeyPlatform.other,
      ),
      RefractionShortcutBadge(
        keys: ['Mod', 'Shift', 'K'],
        platform: RefractionKeyPlatform.apple,
      ),
      RefractionShortcutBadge(
        keys: ['ArrowLeft'],
        platform: RefractionKeyPlatform.other,
      ),
    ]),
  ),
};
