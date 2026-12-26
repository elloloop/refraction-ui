import 'package:flutter/widgets.dart';

import '../data/emoji_renderers.dart';
import '../data/emoji_entry_lookup.dart';
import '../data/emoji_types.dart';
import '../data/unicode_emoji.dart';

/// Display-only spans using the same complete-grapheme matching and renderer
/// as the composer and picker. Hosts keep canonical text for copying; never
/// use these WidgetSpans in an editable paragraph.
List<InlineSpan> refractionEmojiTextSpans(
  String text, {
  required double size,
  EmojiRenderer renderer = twemojiEmojiRenderer,
}) {
  final spans = <InlineSpan>[];
  var cursor = 0;
  for (final run in refractionUnicodeEmojiRuns(text)) {
    if (cursor < run.start) {
      spans.add(TextSpan(text: text.substring(cursor, run.start)));
    }
    spans.add(
      WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: Semantics(
          label: run.emoji,
          child: ExcludeSemantics(
            child: Builder(
              builder: (context) =>
                  renderer(context, emojiEntryForGrapheme(run.emoji), size),
            ),
          ),
        ),
      ),
    );
    cursor = run.end;
  }
  if (cursor < text.length) spans.add(TextSpan(text: text.substring(cursor)));
  return spans;
}

/// Text whose emoji are drawn as [RefractionEmojiPicker] draws them, so that
/// what people typed looks the same everywhere. A screen reader reads the text
/// as it was typed.
///
/// ```dart
/// RefractionEmojiText('We won 🎉 thank you ❤️')
/// ```
///
/// A selection leaves the pictures out: copy [text] where people can copy it.
class RefractionEmojiText extends StatelessWidget {
  /// The text, with its emoji.
  final String text;

  /// The look of the text; what it leaves out comes from the text around it.
  /// An emoji is as large as the text.
  final TextStyle? style;

  /// Draws the emoji. By default the Twemoji pictures that come with the
  /// package.
  final EmojiRenderer emojiRenderer;

  /// How the lines stand.
  final TextAlign? textAlign;

  /// The most lines there are.
  final int? maxLines;

  /// What becomes of text that has no room.
  final TextOverflow? overflow;

  /// Creates a text.
  const RefractionEmojiText(
    this.text, {
    super.key,
    this.style,
    this.emojiRenderer = twemojiEmojiRenderer,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: refractionEmojiTextSpans(
        text,
        size: DefaultTextStyle.of(context).style.merge(style).fontSize ?? 14,
        renderer: emojiRenderer,
      ),
    ),
    style: style,
    semanticsLabel: text,
    textAlign: textAlign,
    maxLines: maxLines,
    overflow: overflow,
  );
}
