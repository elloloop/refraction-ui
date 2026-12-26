import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

Widget _captioned(String name, Widget glyph) => Column(
  mainAxisSize: MainAxisSize.min,
  spacing: 12,
  children: [glyph, Text(name)],
);

@widgetbook.UseCase(name: 'Default', type: RefractionEmojiGlyph)
Widget defaultEmojiGlyph(BuildContext context) =>
    const Center(child: RefractionEmojiGlyph('🎉', size: 56));

@widgetbook.UseCase(name: 'Everything', type: RefractionEmojiGlyph)
Widget everythingEmojiGlyph(BuildContext context) => Center(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 40,
    children: [
      Wrap(
        spacing: 32,
        runSpacing: 32,
        children: [
          _captioned('Moves', const RefractionEmojiGlyph('🔥', size: 56)),
          _captioned(
            'Holds still',
            const RefractionEmojiGlyph('🔥', size: 56, animate: false),
          ),
          _captioned(
            'Stands still',
            const RefractionEmojiGlyph('🇬🇧', size: 56),
          ),
          _captioned(
            'Of the platform',
            const RefractionEmojiGlyph('❤\uFE0E', size: 56),
          ),
        ],
      ),
      const Text.rich(
        TextSpan(
          children: [
            TextSpan(text: 'Shipped it '),
            WidgetSpan(
              alignment: PlaceholderAlignment.baseline,
              baseline: TextBaseline.alphabetic,
              child: RefractionEmojiGlyph('🔥'),
            ),
            TextSpan(text: ' Thank you all '),
            WidgetSpan(
              alignment: PlaceholderAlignment.baseline,
              baseline: TextBaseline.alphabetic,
              child: RefractionEmojiGlyph('❤️'),
            ),
          ],
        ),
      ),
    ],
  ),
);
