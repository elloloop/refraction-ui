import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _description = 'Everyone who can open this workspace.';

Widget _button(
  String words, [
  RefractionButtonVariant variant = RefractionButtonVariant.primary,
]) => RefractionButton(variant: variant, onPressed: () {}, child: Text(words));

List<Widget> _two() => [
  _button('Export', RefractionButtonVariant.outline),
  _button('Invite'),
];

Widget _full() => RefractionPageHeader(
  kicker: const Text('WORKSPACE'),
  title: const Text('Members'),
  description: const Text(_description),
  actions: _two(),
);

final Map<String, WidgetBuilder> examples = {
  'full': (context) => _full(),
  'title-only': (context) => const RefractionPageHeader(title: Text('Members')),
  'title-and-actions': (context) => RefractionPageHeader(
    title: const Text('Members'),
    actions: [_button('Invite')],
  ),
  'long': (context) => RefractionPageHeader(
    kicker: const Text('SETTINGS OF THE WHOLE WORKSPACE AND EVERYTHING IN IT'),
    title: const Text(
      'Members, guests and everyone else who has ever been asked to join',
    ),
    description: const Text(
      'Add people, take them out, and choose what each of them may see and change. A change takes effect at once, and every one of them is written to the record that only admins can read.',
    ),
    actions: _two(),
  ),
  'full-width-actions': (context) => RefractionPageHeader(
    title: const Text('Members'),
    description: const Text(_description),
    actions: _two(),
    fullWidthActions: true,
  ),
  'normal-case-kicker': (context) => const RefractionPageHeader(
    kicker: Text('Workspace'),
    title: Text('Members'),
  ),
  'three-actions': (context) => RefractionPageHeader(
    title: const Text('Quarterly report for the board'),
    description: const Text(_description),
    actions: [
      _button('Discard', RefractionButtonVariant.ghost),
      _button('Save as a draft', RefractionButtonVariant.outline),
      _button('Publish now'),
    ],
  ),
  'rtl': (context) =>
      Directionality(textDirection: TextDirection.rtl, child: _full()),
};
