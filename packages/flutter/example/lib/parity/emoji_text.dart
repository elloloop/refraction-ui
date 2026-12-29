import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

final Map<String, WidgetBuilder> examples = {
  'plain': (_) => const RefractionEmojiText('We won 🎉 thank you ❤️'),
  'artwork': (_) =>
      const RefractionEmojiText('We won 🎉 thank you ❤️', emojiArtwork: true),
  'long': (_) => const SizedBox(
    width: 240,
    child: RefractionEmojiText(
      'The release is out 🚀 and every test passed ✅ so the whole team 👨‍👩‍👧‍👦 can rest this weekend 😴 well done 👍🏽',
    ),
  ),
  'large': (_) => const RefractionEmojiText(
    'Big news 🔥🔥',
    style: TextStyle(fontSize: 32),
  ),
  'only': (_) => const RefractionEmojiText('😀😂🥳'),
  'none': (_) => const RefractionEmojiText('No emoji in this line at all'),
  'rtl': (_) => const Directionality(
    textDirection: TextDirection.rtl,
    child: SizedBox(width: 240, child: RefractionEmojiText('שלום 👋 לכולם 🎉')),
  ),
};
