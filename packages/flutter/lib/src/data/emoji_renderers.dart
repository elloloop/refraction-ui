import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lottie/lottie.dart';

import 'emoji_types.dart';
import 'animated_emoji_manifest.dart';
import 'twemoji_index.g.dart';

/// The package name assets are shipped under (for `package:`-scoped lookups).
const String _package = 'refraction_ui';

/// Computes the Twemoji asset slug for [emoji], matching twemoji.js'
/// `grabTheRightIcon`: strip `U+FE0F` unless the sequence contains a
/// zero-width joiner, then join the code points as lowercase hex with `-`.
String twemojiCodepoint(String emoji) {
  const zwj = '‍';
  const vs16 = '️';
  final source = emoji.contains(zwj) ? emoji : emoji.replaceAll(vs16, '');
  return source.runes.map((r) => r.toRadixString(16)).join('-');
}

/// Whether a bundled uniform Twemoji glyph exists for [entry].
bool hasTwemoji(EmojiEntry entry) =>
    kTwemojiAvailable.contains(twemojiCodepoint(entry.emoji));

/// The DEFAULT [EmojiRenderer]: renders the bundled, platform-uniform Twemoji
/// (CC-BY 4.0 — see the package NOTICE) so emoji look identical on every OS
/// and version. Falls back to the native glyph for any codepoint not in the
/// bundle. Swap this seam for [defaultEmojiRenderer] to force native glyphs,
/// or supply your own to use Noto/Fluent/etc.
Widget twemojiEmojiRenderer(
  BuildContext context,
  EmojiEntry entry,
  double size,
) {
  final slug = twemojiCodepoint(entry.emoji);
  if (!kTwemojiAvailable.contains(slug)) {
    return defaultEmojiRenderer(context, entry, size);
  }
  return SvgPicture.asset(
    'assets/twemoji/$slug.svg',
    package: _package,
    width: size,
    height: size,
    // While the (tiny) SVG decodes, hold the slot so the grid never jumps.
    placeholderBuilder: (_) => SizedBox.square(dimension: size),
  );
}

/// The set of [refractionStarterStickers], which a [RefractionEmojiPicker] shows
/// when it is given no sets of its own.
EmojiStickerSet refractionStarterStickerSet() => EmojiStickerSet(
  id: 'refraction-starter',
  label: 'Refraction',
  icon: '⭐',
  stickers: refractionStarterStickers(),
);

/// The stickers that come with the package, those of the web picker: seven that
/// stand still and a heart that pulses, which holds still for a person who
/// asked for less motion.
List<EmojiSticker> refractionStarterStickers() => [
  for (final sticker in _starterStickers)
    EmojiSticker(
      id: sticker.id,
      label: sticker.label,
      keywords: sticker.keywords,
      builder: (context, size) {
        final picture = SvgPicture.string(
          '<svg viewBox="0 0 128 128" xmlns="http://www.w3.org/2000/svg">'
          '${sticker.art}</svg>',
          width: size,
          height: size,
        );
        return sticker.pulses ? _Pulse(child: picture) : picture;
      },
    ),
];

/// Grows its child by a few percent and back, once a second.
class _Pulse extends StatefulWidget {
  const _Pulse({required this.child});

  final Widget child;

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  static const _beat = Duration(seconds: 1);
  static const _grown = 1.08;
  static const _ease = Cubic(0.4, 0, 0.2, 1);

  late final _life = AnimationController(vsync: this, duration: _beat);
  late final _scale = _life.drive(
    TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: _grown).chain(CurveTween(curve: _ease)),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: Tween(begin: _grown, end: 1.0).chain(CurveTween(curve: _ease)),
        weight: 1,
      ),
    ]),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _life
        ..stop()
        ..value = 0;
    } else if (!_life.isAnimating) {
      _life.repeat();
    }
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
    scale: _scale,
    // Around the corner of the picture, as the web sticker grows.
    alignment: Alignment.topLeft,
    child: widget.child,
  );
}

// A sticker is a picture: its colours are its own in every theme.
const _starterStickers = [
  (
    id: 'pulse-heart',
    label: 'Pulsing heart',
    keywords: <String>['heart', 'love', 'like'],
    pulses: true,
    art:
        '<g fill="#ff5a7a"><path d="M64 112C34 90 16 72 16 50a26 26 0 0 1 48-14 26 26 0 0 1 48 14c0 22-18 40-48 62Z"></path></g>',
  ),
  (
    id: 'star',
    label: 'Gold star',
    keywords: <String>['star', 'favorite', 'award'],
    pulses: false,
    art:
        '<path fill="#ffc93c" d="M64 14l14 30 33 4-24 23 6 33-29-16-29 16 6-33-24-23 33-4z"/>',
  ),
  (
    id: 'thumbs-up',
    label: 'Thumbs up',
    keywords: <String>['thumbsup', 'like', 'yes', 'approve'],
    pulses: false,
    art:
        '<g fill="#4c9aff"><rect x="20" y="56" width="20" height="50" rx="5"/><path d="M48 56l16-34c9 0 14 7 12 18l-3 14h26c8 0 13 8 10 16l-9 26c-2 6-8 10-14 10H48Z"/></g>',
  ),
  (
    id: 'party',
    label: 'Party popper',
    keywords: <String>['party', 'celebrate', 'tada', 'confetti'],
    pulses: false,
    art:
        '<path fill="#ff8a3d" d="M18 110L52 44l32 32z"/><circle cx="92" cy="30" r="6" fill="#ff5a7a"/><circle cx="110" cy="52" r="5" fill="#ffc93c"/><circle cx="70" cy="20" r="5" fill="#4c9aff"/><circle cx="104" cy="82" r="6" fill="#5ad19a"/>',
  ),
  (
    id: 'smiley',
    label: 'Smiley blob',
    keywords: <String>['happy', 'smile', 'face'],
    pulses: false,
    art:
        '<circle cx="64" cy="64" r="46" fill="#ffd23f"/><circle cx="48" cy="56" r="6" fill="#3a2d00"/><circle cx="80" cy="56" r="6" fill="#3a2d00"/><path d="M44 78a24 24 0 0 0 40 0" stroke="#3a2d00" stroke-width="6" fill="none" stroke-linecap="round"/>',
  ),
  (
    id: 'fire',
    label: 'Fire',
    keywords: <String>['fire', 'hot', 'lit'],
    pulses: false,
    art:
        '<path fill="#ff6b35" d="M64 12c8 22-14 26-14 46a14 14 0 0 0 28 0c0-6-2-10-2-14 10 6 16 18 16 30a28 28 0 0 1-56 0c0-30 20-40 28-62Z"/><path fill="#ffd23f" d="M64 62c4 8-6 10-6 20a10 10 0 0 0 20 0c0-8-8-12-14-20Z"/>',
  ),
  (
    id: 'check',
    label: 'Check',
    keywords: <String>['check', 'done', 'ok', 'yes'],
    pulses: false,
    art:
        '<circle cx="64" cy="64" r="46" fill="#5ad19a"/><path d="M42 66l14 14 30-32" stroke="#fff" stroke-width="8" fill="none" stroke-linecap="round" stroke-linejoin="round"/>',
  ),
  (
    id: 'heart-eyes',
    label: 'Love it',
    keywords: <String>['love', 'heart', 'adore'],
    pulses: false,
    art:
        '<circle cx="64" cy="64" r="46" fill="#ffd23f"/><path fill="#ff5a7a" d="M40 50c5-6 13-2 13 4 0 5-6 9-13 14-7-5-13-9-13-14 0-6 8-10 13-4Z"/><path fill="#ff5a7a" d="M88 50c5-6 13-2 13 4 0 5-6 9-13 14-7-5-13-9-13-14 0-6 8-10 13-4Z"/><path d="M44 84a24 24 0 0 0 40 0" stroke="#3a2d00" stroke-width="6" fill="none" stroke-linecap="round"/>',
  ),
];

/// Asset key for the bundled animated Noto manifest.
String animatedEmojiCodepoint(String emoji) => emoji.runes
    .where((rune) => rune != 0xFE0F)
    .map((rune) => rune.toRadixString(16))
    .join('_');

/// Bundled Noto animation where an exact asset exists, otherwise Twemoji.
/// Reduced motion renders a still frame. Sequence modifiers are never dropped.
Widget refractionAnimatedEmojiRenderer(
  BuildContext context,
  EmojiEntry entry,
  double size,
) {
  final key = animatedEmojiCodepoint(entry.emoji);
  if (!entry.emoji.contains('\uFE0E') && kAnimatedEmojiAssets.contains(key)) {
    return Lottie.asset(
      'assets/emoji_animated/$key.json',
      package: _package,
      width: size,
      height: size,
      animate: !(MediaQuery.maybeDisableAnimationsOf(context) ?? false),
      // The still picture stands in while the file is read.
      frameBuilder: (context, child, composition) => composition == null
          ? twemojiEmojiRenderer(context, entry, size)
          : child,
      errorBuilder: (context, error, stackTrace) =>
          twemojiEmojiRenderer(context, entry, size),
    );
  }
  return twemojiEmojiRenderer(context, entry, size);
}
