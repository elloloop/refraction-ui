import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _recent = [
  EmojiEntry(
    emoji: '🎉',
    name: 'party popper',
    category: EmojiCategory.activities,
    shortcodes: ['tada'],
  ),
  EmojiEntry(
    emoji: '👍',
    name: 'thumbs up',
    category: EmojiCategory.people,
    shortcodes: ['+1'],
  ),
  EmojiEntry(
    emoji: '🔥',
    name: 'fire',
    category: EmojiCategory.travel,
    shortcodes: ['fire'],
  ),
];

void _select(EmojiEntry emoji) {}
void _sticker(EmojiSticker sticker) {}

final Map<String, WidgetBuilder> examples = {
  'plain': (_) => const RefractionEmojiPicker(onSelect: _select),
  'stickers': (_) =>
      const RefractionEmojiPicker(onSelect: _select, onStickerSelect: _sticker),
  'recent': (_) =>
      const RefractionEmojiPicker(onSelect: _select, recentEmojis: _recent),
  'search': (_) =>
      const RefractionEmojiPicker(onSelect: _select, search: 'heart'),
  'none': (_) =>
      const RefractionEmojiPicker(onSelect: _select, search: 'qqqqzzzz'),
  'rtl': (_) => const Directionality(
    textDirection: TextDirection.rtl,
    child: SizedBox(
      width: double.infinity,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: RefractionEmojiPicker(onSelect: _select),
      ),
    ),
  ),
};
