import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _emoji = [
  ('👍', 'Thumbs up'),
  ('❤️', 'Heart'),
  ('😂', 'Laugh'),
  ('😮', 'Surprised'),
  ('😢', 'Sad'),
  ('🙏', 'Thanks'),
  ('🎉', 'Party'),
  ('🔥', 'Fire'),
  ('👀', 'Looking'),
  ('✅', 'Done'),
];

List<RefractionReactionOption> _options({Set<int> active = const {}}) => [
  for (final (i, (glyph, label)) in _emoji.indexed)
    RefractionReactionOption(
      id: label,
      glyph: Text(glyph),
      label: label,
      isActive: active.contains(i),
    ),
];

void _select(RefractionReactionOption option) {}

final Map<String, WidgetBuilder> examples = {
  'collapsed': (_) =>
      RefractionReactionTray(options: _options(), onSelected: _select),
  'expanded': (_) => RefractionReactionTray(
    options: _options(),
    initiallyExpanded: true,
    onSelected: _select,
  ),
  'active': (_) => RefractionReactionTray(
    options: _options(active: {1, 7}),
    initiallyExpanded: true,
    onSelected: _select,
  ),
  'few': (_) => RefractionReactionTray(
    options: _options().sublist(0, 3),
    onSelected: _select,
  ),
  'narrow': (_) => SizedBox(
    width: 180,
    child: RefractionReactionTray(
      options: _options(),
      initiallyExpanded: true,
      onSelected: _select,
    ),
  ),
  'sizes': (_) => RefractionReactionTray(
    options: _options(),
    inlineCount: 4,
    cellSize: 56,
    glyphSize: 32,
    onSelected: _select,
  ),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: SizedBox(
      width: double.infinity,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: RefractionReactionTray(options: _options(), onSelected: _select),
      ),
    ),
  ),
};
