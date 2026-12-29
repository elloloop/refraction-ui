import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

void _nothing() {}

void _inbox(Path path) => path
  ..moveTo(3, 13)
  ..lineTo(8, 13)
  ..lineTo(10, 16)
  ..lineTo(14, 16)
  ..lineTo(16, 13)
  ..lineTo(21, 13)
  ..moveTo(3, 13)
  ..lineTo(6, 5)
  ..lineTo(18, 5)
  ..lineTo(21, 13)
  ..lineTo(21, 19)
  ..lineTo(3, 19)
  ..close();

const _icon = ParityIcon(_inbox);

Widget _button(
  String label, [
  RefractionButtonVariant variant = RefractionButtonVariant.primary,
]) =>
    RefractionButton(variant: variant, onPressed: _nothing, child: Text(label));

Widget _column(List<Widget> children, {double spacing = 0}) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: spacing,
  children: children,
);

final Map<String, WidgetBuilder> examples = {
  'filled': (_) => RefractionEmptyState(
    icon: _icon,
    title: const Text('No projects yet'),
    description: const Text(
      'Projects hold your notes and drafts. Create one to get started.',
    ),
    actions: [
      _button('Create a project'),
      _button('Import', RefractionButtonVariant.outline),
    ],
  ),
  'tones': (_) => _column(const [
    RefractionEmptyState(
      tone: RefractionEmptyStateTone.success,
      icon: _icon,
      title: Text('All caught up'),
    ),
    RefractionEmptyState(
      tone: RefractionEmptyStateTone.warning,
      icon: _icon,
      title: Text('Storage almost full'),
    ),
    RefractionEmptyState(
      tone: RefractionEmptyStateTone.danger,
      icon: _icon,
      title: Text('Could not load'),
    ),
  ]),
  'bordered': (_) => _column(spacing: 16, [
    const RefractionEmptyState(
      bordered: true,
      title: Text('Nothing here'),
      description: Text('Saved items will appear in this list.'),
    ),
    RefractionConfirmationCard(
      tone: RefractionEmptyStateTone.success,
      icon: _icon,
      title: const Text('Check your inbox'),
      description: const Text('We sent a link to ada@example.com.'),
      actions: [_button('Done')],
    ),
  ]),
  'long': (_) => RefractionEmptyState(
    bordered: true,
    title: const Text(
      'There are no results that match every one of the filters you have chosen',
    ),
    description: const Text(
      'Try removing a filter, searching for a shorter word, or choosing a wider range of dates. Anything saved by Ada Lovelace or Grace Hopper before this week is in the archive.',
    ),
    actions: [
      _button('Clear all filters', RefractionButtonVariant.outline),
      _button('Search the archive instead', RefractionButtonVariant.outline),
      _button('Read the guide', RefractionButtonVariant.ghost),
    ],
  ),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: RefractionEmptyState(
      bordered: true,
      icon: _icon,
      title: const Text('No messages'),
      description: const Text('New messages will appear here.'),
      actions: [
        _button('Write one'),
        _button('Refresh', RefractionButtonVariant.outline),
      ],
    ),
  ),
};
