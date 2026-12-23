import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _options = [
  RefractionReactionOption(id: '+1', glyph: Text('👍'), label: 'Thumbs up'),
  RefractionReactionOption(
    id: 'heart',
    glyph: Text('❤️'),
    label: 'Heart',
    isActive: true,
  ),
  RefractionReactionOption(id: 'joy', glyph: Text('😂'), label: 'Tears of joy'),
  RefractionReactionOption(id: 'wow', glyph: Text('😮'), label: 'Surprised'),
  RefractionReactionOption(
    id: 'tada',
    glyph: Text('🎉'),
    label: 'Party popper',
  ),
  RefractionReactionOption(id: 'eyes', glyph: Text('👀'), label: 'Eyes'),
  RefractionReactionOption(id: 'fire', glyph: Text('🔥'), label: 'Fire'),
  RefractionReactionOption(id: 'ok', glyph: Text('✅'), label: 'Check mark'),
];

@widgetbook.UseCase(name: 'Default', type: RefractionReactionTray)
Widget defaultReactionTray(BuildContext context) =>
    const RefractionReactionTray(options: _options);

@widgetbook.UseCase(name: 'All shown', type: RefractionReactionTray)
Widget expandedReactionTray(BuildContext context) =>
    const RefractionReactionTray(options: _options, initiallyExpanded: true);
