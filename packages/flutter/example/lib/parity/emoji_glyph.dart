import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _captioned(Widget child) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    child,
    const Text('A caption that is wider than the row of pictures above it'),
  ],
);

Widget _row(List<Widget> children) =>
    Row(mainAxisSize: MainAxisSize.min, spacing: 12, children: children);

InlineSpan _glyph(String emoji) => WidgetSpan(
  alignment: PlaceholderAlignment.baseline,
  baseline: TextBaseline.alphabetic,
  child: RefractionEmojiGlyph(emoji),
);

final Map<String, WidgetBuilder> examples = {
  'sizes': (_) => _captioned(
    _row(const [
      RefractionEmojiGlyph('👍', size: 16),
      RefractionEmojiGlyph('🎉', size: 24),
      RefractionEmojiGlyph('❤️', size: 48),
      RefractionEmojiGlyph('🔥', size: 96),
    ]),
  ),
  'inline': (_) => SizedBox(
    width: 300,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: 'Great work '),
              _glyph('👍'),
              const TextSpan(text: ' the release is out '),
              _glyph('🎉'),
            ],
          ),
        ),
        DefaultTextStyle.merge(
          style: const TextStyle(fontSize: 32),
          child: Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: 'Big words '),
                _glyph('🚀'),
              ],
            ),
          ),
        ),
      ],
    ),
  ),
  'kinds': (_) => _row(const [
    RefractionEmojiGlyph('👨‍👩‍👧‍👦', size: 32),
    RefractionEmojiGlyph('🇮🇳', size: 32),
    RefractionEmojiGlyph('👍🏽', size: 32),
    RefractionEmojiGlyph('1️⃣', size: 32),
    RefractionEmojiGlyph('A', size: 32),
  ]),
  'still': (_) => _captioned(
    _row(const [
      RefractionEmojiGlyph('🔥', size: 48, animate: false),
      RefractionEmojiGlyph('🥳', size: 48, animate: false),
    ]),
  ),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: SizedBox(
      width: double.infinity,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: _captioned(
          _row(const [
            RefractionEmojiGlyph('👉', size: 32),
            RefractionEmojiGlyph('🎉', size: 32),
          ]),
        ),
      ),
    ),
  ),
};
