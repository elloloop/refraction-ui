import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'In a text', type: RefractionEmojiText)
Widget emojiText(BuildContext context) => const Center(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      RefractionEmojiText('We won 🎉 thank you ❤️ 👩🏽‍💻'),
      RefractionEmojiText(
        'Large ones 🚀 drawn the same everywhere',
        emojiArtwork: true,
        style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
      ),
    ],
  ),
);

final _recent = EmojiData.data[EmojiCategory.activities]!.sublist(0, 5);

@widgetbook.UseCase(name: 'Default', type: RefractionEmojiPicker)
Widget defaultEmojiPicker(BuildContext context) =>
    Center(child: RefractionEmojiPicker(onSelect: (_) {}));

@widgetbook.UseCase(name: 'Everything', type: RefractionEmojiPicker)
Widget everythingEmojiPicker(BuildContext context) => SingleChildScrollView(
  child: Wrap(
    spacing: 24,
    runSpacing: 24,
    children: [
      // The ones used last, and the starter stickers.
      RefractionEmojiPicker(
        recentEmojis: _recent,
        onSelect: (_) {},
        onStickerSelect: (_) {},
      ),
      RefractionEmojiPicker(search: 'heart', onSelect: (_) {}),
      RefractionEmojiPicker(search: 'no such emoji', onSelect: (_) {}),
      // Those of the platform, and a sticker set of one's own.
      RefractionEmojiPicker(
        emojiRenderer: defaultEmojiRenderer,
        onSelect: (_) {},
        onStickerSelect: (_) {},
        stickerSets: const [
          EmojiStickerSet(
            id: 'space',
            label: 'Space',
            icon: '🚀',
            stickers: [
              EmojiSticker(id: 'planet', label: 'Planet', glyph: '🪐'),
              EmojiSticker(id: 'moon', label: 'Moon', glyph: '🌜'),
              EmojiSticker(id: 'comet', label: 'Comet', glyph: '☄️'),
            ],
          ),
        ],
      ),
      Directionality(
        textDirection: TextDirection.rtl,
        child: RefractionEmojiPicker(recentEmojis: _recent, onSelect: (_) {}),
      ),
    ],
  ),
);

@widgetbook.UseCase(name: 'Fills its parent', type: RefractionEmojiPicker)
Widget wideEmojiPicker(BuildContext context) => SizedBox(
  height: 300,
  child: RefractionEmojiPicker(
    width: double.infinity,
    fillHeight: true,
    recentEmojis: _recent,
    onSelect: (_) {},
    onStickerSelect: (_) {},
  ),
);

@widgetbook.UseCase(name: 'Branded', type: RefractionEmojiPicker)
Widget brandedEmojiPicker(BuildContext context) => Center(
  child: RefractionEmojiPicker(
    recentEmojis: _recent,
    onSelect: (_) {},
    style: RefractionEmojiPickerStyle(
      menu: RefractionMenuStyle(
        borderRadius: BorderRadius.circular(20),
        padding: const EdgeInsets.all(8),
        activeBackground: const Color(0x33F97316),
      ),
      width: 360,
      height: 420,
      cellSize: 44,
      emojiSize: 28,
      tabHeight: 40,
    ),
  ),
);
