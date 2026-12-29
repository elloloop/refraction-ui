import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../internal/code_text.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The surface of a [RefractionMediaFrame], seen while the media loads and
/// where it does not cover the frame.
enum RefractionMediaFrameTone {
  /// The neutral [RefractionColors.muted] surface.
  neutral,

  /// The theme's [RefractionColors.tertiary] accent.
  tertiary,
}

/// The look of a [RefractionMediaFrame].
///
/// What a field leaves out comes from the theme's tokens.
class RefractionMediaFrameStyle
    extends RefractionComponentStyle<RefractionMediaFrameStyle> {
  /// The surface behind the media.
  final Color? background;

  /// The edge.
  final Color? borderColor;

  /// The width of the edge.
  final double? borderWidth;

  /// The corners. The media's follow from them.
  final double? radius;

  /// The surface of the caption.
  final Color? labelBackground;

  /// The text of the caption. What it leaves out comes from the theme.
  final TextStyle? labelStyle;

  /// The corners of the caption.
  final double? labelRadius;

  /// The room around the text of the caption.
  final EdgeInsetsGeometry? labelPadding;

  /// The room between the caption and the edge of the frame.
  final double? labelInset;

  /// Corrections for single tones.
  final Map<RefractionMediaFrameTone, RefractionMediaFrameStyle> tones;

  /// Creates a style. Everything is optional.
  const RefractionMediaFrameStyle({
    this.background,
    this.borderColor,
    this.borderWidth,
    this.radius,
    this.labelBackground,
    this.labelStyle,
    this.labelRadius,
    this.labelPadding,
    this.labelInset,
    this.tones = const {},
  });

  @override
  RefractionMediaFrameStyle merge(RefractionMediaFrameStyle? other) {
    if (other == null) return this;
    return RefractionMediaFrameStyle(
      background: background ?? other.background,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      radius: radius ?? other.radius,
      labelBackground: labelBackground ?? other.labelBackground,
      labelStyle: other.labelStyle?.merge(labelStyle) ?? labelStyle,
      labelRadius: labelRadius ?? other.labelRadius,
      labelPadding: labelPadding ?? other.labelPadding,
      labelInset: labelInset ?? other.labelInset,
      tones: tones.isEmpty ? other.tones : tones,
    );
  }

  /// This style with what it says for [tone] on top.
  RefractionMediaFrameStyle of(RefractionMediaFrameTone tone) =>
      tones[tone]?.merge(this) ?? this;
}

/// A box of a fixed shape for an image, a video or a live preview, with an
/// optional caption in a corner.
///
/// The box keeps its shape before the media loads, so nothing around it moves.
/// It takes the width it is given; the [child] fills it.
///
/// ```dart
/// RefractionMediaFrame(
///   aspectRatio: 16 / 9,
///   label: const Text('1920×1080 · PNG'),
///   child: Image.network(url, fit: BoxFit.cover),
/// )
/// ```
class RefractionMediaFrame extends StatelessWidget {
  /// Width divided by height. One that is not above 0 gives a square.
  final double aspectRatio;

  /// The media.
  final Widget? child;

  /// The caption, such as a format, a size or a time.
  final Widget? label;

  /// The corner the caption sits in.
  final AlignmentGeometry labelAlignment;

  /// The surface behind the media.
  final RefractionMediaFrameTone tone;

  /// The look of this one frame. What it leaves out comes from the
  /// [RefractionMediaFrameStyle] of the theme, and then from its tokens.
  final RefractionMediaFrameStyle? style;

  /// Creates a frame of a fixed shape around [child].
  const RefractionMediaFrame({
    super.key,
    this.aspectRatio = 1,
    this.child,
    this.label,
    this.labelAlignment = AlignmentDirectional.topStart,
    this.tone = RefractionMediaFrameTone.neutral,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final themed = theme.componentStyle<RefractionMediaFrameStyle>()?.of(tone);
    final look = style?.of(tone).merge(themed) ?? themed;
    final tertiary = tone == RefractionMediaFrameTone.tertiary;
    final radius = look?.radius ?? theme.radiusSm;
    final edge = look?.borderWidth ?? theme.lineWidth;
    final labelStyle = codeText(theme, type.kicker)
        .copyWith(
          fontWeight: FontWeight.w500,
          height: 1.25,
          fontFeatures: const [FontFeature.tabularFigures()],
          color: tertiary ? colors.tertiaryForeground : colors.foreground,
        )
        .merge(look?.labelStyle);

    return AspectRatio(
      // A ratio worked out from a size that is not known yet must not break
      // the page.
      aspectRatio: aspectRatio.isFinite && aspectRatio > 0 ? aspectRatio : 1,
      child: Container(
        decoration: BoxDecoration(
          color:
              look?.background ?? (tertiary ? colors.tertiary : colors.muted),
          border: edge > 0
              ? Border.all(
                  color: look?.borderColor ?? colors.borderSubtle,
                  width: edge,
                )
              : null,
          borderRadius: BorderRadius.circular(radius),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(math.max(0, radius - edge)),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ?child,
              if (label != null)
                IgnorePointer(
                  child: Align(
                    alignment: labelAlignment,
                    child: Container(
                      margin: EdgeInsets.all(look?.labelInset ?? 6),
                      padding:
                          look?.labelPadding ??
                          const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                      decoration: BoxDecoration(
                        color:
                            look?.labelBackground ??
                            (tertiary ? colors.tertiary : colors.background)
                                .withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(
                          look?.labelRadius ?? math.max(0, theme.radiusSm - 2),
                        ),
                      ),
                      child: DefaultTextStyle(
                        style: labelStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        child: label!,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
