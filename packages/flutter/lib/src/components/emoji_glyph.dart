import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../data/animated_emoji_manifest.dart';
import '../data/emoji_entry_lookup.dart';
import '../data/emoji_renderers.dart';
import '../data/emoji_types.dart';
import '../theme/refraction_component_style.dart';

/// The look of a [RefractionEmojiGlyph].
///
/// ```dart
/// RefractionThemeData.light().copyWith(
///   componentStyles: const [RefractionEmojiGlyphStyle(offset: -0.2)],
/// )
/// ```
class RefractionEmojiGlyphStyle
    extends RefractionComponentStyle<RefractionEmojiGlyphStyle> {
  /// Where its foot is on a line of text, as a share of its size: 0 is on the
  /// baseline, less than 0 below it.
  final double? offset;

  /// How large the emoji of the platform is drawn, as a share of the size. It
  /// is drawn for an emoji without a picture.
  final double? nativeSize;

  /// Creates a style. Everything is optional.
  const RefractionEmojiGlyphStyle({this.offset, this.nativeSize});

  @override
  RefractionEmojiGlyphStyle merge(RefractionEmojiGlyphStyle? other) {
    if (other == null) return this;
    return RefractionEmojiGlyphStyle(
      offset: offset ?? other.offset,
      nativeSize: nativeSize ?? other.nativeSize,
    );
  }
}

/// One emoji, drawn the same on every platform: the picture that moves where
/// the package has one, otherwise the one that stands still, otherwise the
/// emoji of the platform. For a person who asked for less motion it stands
/// still.
///
/// A screen reader does not hear it. Say what it means in words, such as the
/// label of the button around it.
///
/// ```dart
/// const RefractionEmojiGlyph('🎉', size: 56)
/// ```
///
/// On a line of text it stands like a letter:
///
/// ```dart
/// Text.rich(
///   TextSpan(
///     children: [
///       TextSpan(text: 'Shipped it '),
///       WidgetSpan(
///         alignment: PlaceholderAlignment.baseline,
///         baseline: TextBaseline.alphabetic,
///         child: RefractionEmojiGlyph('🔥'),
///       ),
///     ],
///   ),
/// )
/// ```
///
/// For all the emoji in what somebody wrote, use `RefractionEmojiText`.
class RefractionEmojiGlyph extends StatelessWidget {
  /// The emoji. Anything but one emoji is drawn by the platform.
  final String emoji;

  /// Its width and height at the normal text size; it grows with the reader's.
  /// By default the font size of the text around it.
  final double? size;

  /// Whether it moves, where there is a picture that does and the person did
  /// not ask for less motion.
  final bool animate;

  /// The look of this one glyph. What it leaves out comes from the
  /// [RefractionEmojiGlyphStyle] of the theme.
  final RefractionEmojiGlyphStyle? style;

  /// Creates a glyph.
  const RefractionEmojiGlyph(
    this.emoji, {
    super.key,
    this.size,
    this.animate = true,
    this.style,
  });

  Widget _art(BuildContext context, double size, double nativeSize) {
    final entry = emojiEntryForGrapheme(emoji);
    if (animate &&
        !(MediaQuery.maybeDisableAnimationsOf(context) ?? false) &&
        kAnimatedEmojiAssets.contains(animatedEmojiCodepoint(emoji))) {
      return refractionAnimatedEmojiRenderer(context, entry, size);
    }
    if (hasTwemoji(entry)) return twemojiEmojiRenderer(context, entry, size);
    // An emoji font draws wider than its font size, and some wider than others.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: defaultEmojiRenderer(context, entry, size * nativeSize),
    );
  }

  @override
  Widget build(BuildContext context) {
    final style = RefractionComponentStyle.resolve(context, this.style);
    final given = size;
    final asked = given != null && given > 0
        ? given
        : DefaultTextStyle.of(context).style.fontSize ?? 14;
    // It grows with the reader's text size, as the words beside it do. A line
    // of text that holds it grows it with the line.
    final inLine = context.findAncestorWidgetOfExactType<RichText>() != null;
    final side = inLine ? asked : MediaQuery.textScalerOf(context).scale(asked);
    return ExcludeSemantics(
      child: _OnTheLine(
        offset: style?.offset ?? -0.125,
        child: SizedBox.square(
          dimension: side,
          child: _art(context, side, style?.nativeSize ?? 0.9),
        ),
      ),
    );
  }
}

/// Gives [child] a baseline: [offset] times its height below its foot.
class _OnTheLine extends SingleChildRenderObjectWidget {
  const _OnTheLine({required this.offset, required super.child});

  final double offset;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderOnTheLine(offset);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderOnTheLine renderObject,
  ) => renderObject.offset = offset;
}

class _RenderOnTheLine extends RenderProxyBox {
  _RenderOnTheLine(this._offset);

  double _offset;

  set offset(double value) {
    if (value == _offset) return;
    _offset = value;
    markNeedsLayout();
  }

  @override
  double computeDistanceToActualBaseline(TextBaseline baseline) =>
      size.height * (1 + _offset);

  @override
  double computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) => getDryLayout(constraints).height * (1 + _offset);
}
