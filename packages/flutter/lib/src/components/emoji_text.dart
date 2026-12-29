import 'package:flutter/widgets.dart';

import '../data/emoji_renderers.dart';
import '../data/emoji_entry_lookup.dart';
import '../data/emoji_types.dart';
import '../data/unicode_emoji.dart';
import '../internal/selectable_words.dart';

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
              // The picture lies over the emoji of the font, which is not
              // seen and keeps its place on the line.
              builder: (context) => Stack(
                alignment: Alignment.center,
                children: [
                  Opacity(
                    opacity: 0,
                    child: Text(
                      run.emoji,
                      style: TextStyle(fontSize: size),
                      // The line scales what it holds.
                      textScaler: TextScaler.noScaling,
                    ),
                  ),
                  renderer(context, emojiEntryForGrapheme(run.emoji), size),
                ],
              ),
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

/// What people typed, with its emoji: those of the platform's font, or with
/// [emojiArtwork] drawn as [RefractionEmojiPicker] draws them, so that they
/// look the same everywhere. A screen reader reads the text as it was typed.
///
/// ```dart
/// RefractionEmojiText('We won 🎉 thank you ❤️', emojiArtwork: true)
/// ```
///
/// A selection leaves pictures out: copy [text] where people can copy it.
class RefractionEmojiText extends StatelessWidget {
  /// The text, with its emoji.
  final String text;

  /// The look of the text; what it leaves out comes from the text around it.
  /// An emoji is as large as the text.
  final TextStyle? style;

  /// Whether the emoji are drawn as pictures. Off, the text stays plain text,
  /// which keeps its order in either direction and can be selected whole.
  final bool emojiArtwork;

  /// Draws the emoji as pictures. By default the Twemoji pictures that come
  /// with the package. Giving one turns [emojiArtwork] on.
  final EmojiRenderer? emojiRenderer;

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
    this.emojiArtwork = false,
    this.emojiRenderer,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  @override
  // Selected and copied as the words of a web page are.
  Widget build(BuildContext context) =>
      SelectableWords(child: Builder(builder: _words));

  Widget _words(BuildContext context) {
    if (!emojiArtwork && emojiRenderer == null) {
      return Text(
        text,
        style: style,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
      );
    }
    return Text.rich(
      TextSpan(
        children: refractionEmojiTextSpans(
          text,
          size: DefaultTextStyle.of(context).style.merge(style).fontSize ?? 14,
          renderer: emojiRenderer ?? twemojiEmojiRenderer,
        ),
      ),
      style: style,
      semanticsLabel: text,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}
