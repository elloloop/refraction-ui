import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// Layout positions for [RefractionLiveCaptions].
enum RefractionLiveCaptionsPosition {
  /// Sits in the normal layout flow.
  staticPosition,

  /// Positions itself relative to its container (e.g. aligned at bottom center).
  absolutePosition,
}

/// A single caption cue inside the overlay.
class RefractionCaptionCue {
  /// Tells the cue apart. Keep it the same while its words still change.
  final String id;

  /// Speaker name, shown as a prefix when present.
  final String? speaker;

  /// The caption text.
  final String text;

  /// False while the words are still being heard and may change.
  final bool isFinal;

  /// Creates a [RefractionCaptionCue].
  const RefractionCaptionCue({
    required this.id,
    required this.text,
    this.speaker,
    this.isFinal = true,
  });
}

/// The look of a [RefractionLiveCaptions]. What a field leaves out comes from the theme's
/// tokens.
class RefractionLiveCaptionsStyle
    extends RefractionComponentStyle<RefractionLiveCaptionsStyle> {
  /// The surface. Defaults to a card that lets a little of the picture through.
  final Color? background;

  /// Finished captions.
  final Color? foreground;

  /// The line still being heard.
  final Color? interimColor;

  /// The name of the speaker.
  final Color? speakerColor;

  /// The outline.
  final Color? borderColor;

  /// The outline's width.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The shadows around it.
  final List<BoxShadow>? shadow;

  /// The room around the captions.
  final EdgeInsetsGeometry? padding;

  /// The room between two captions.
  final double? gap;

  /// The width at which it stops growing. Defaults to 672.
  final double? maxWidth;

  /// The captions, on top of the theme's body text. Their color is [foreground]
  /// or [interimColor].
  final TextStyle? textStyle;

  /// The name of the speaker, on top of the caption. Its color is
  /// [speakerColor].
  final TextStyle? speakerStyle;

  /// Creates a style. Everything is optional.
  const RefractionLiveCaptionsStyle({
    this.background,
    this.foreground,
    this.interimColor,
    this.speakerColor,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.padding,
    this.gap,
    this.maxWidth,
    this.textStyle,
    this.speakerStyle,
  });

  @override
  RefractionLiveCaptionsStyle merge(RefractionLiveCaptionsStyle? other) {
    if (other == null) return this;
    return RefractionLiveCaptionsStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      interimColor: interimColor ?? other.interimColor,
      speakerColor: speakerColor ?? other.speakerColor,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      maxWidth: maxWidth ?? other.maxWidth,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      speakerStyle: other.speakerStyle?.merge(speakerStyle) ?? speakerStyle,
    );
  }
}

/// A rolling caption overlay for meeting / video surfaces.
///
/// Only the last [maxLines] cues are shown; non-final (interim) cues are muted
/// and italic. Before the first cue it draws nothing. A screen reader reads each
/// new cue.
///
/// It is as wide as its place up to 672 pixels, and stands in the middle of what
/// is wider.
///
/// ```dart
/// RefractionLiveCaptions(
///   cues: const [
///     RefractionCaptionCue(id: '1', speaker: 'Mina', text: 'Is that the moon?'),
///     RefractionCaptionCue(id: '2', text: 'I think so', isFinal: false),
///   ],
/// )
/// ```
class RefractionLiveCaptions extends StatelessWidget {
  /// The full ordered list of caption cues.
  final List<RefractionCaptionCue> cues;

  /// Maximum number of cue lines to display at once. Defaults to 2.
  final int maxLines;

  /// How the container is positioned in the layout. Defaults to
  /// [RefractionLiveCaptionsPosition.staticPosition].
  final RefractionLiveCaptionsPosition position;

  /// The look of these captions. What it leaves out comes from the
  /// [RefractionLiveCaptionsStyle] of the theme, and then from its tokens.
  final RefractionLiveCaptionsStyle? style;

  /// Creates a [RefractionLiveCaptions] overlay.
  const RefractionLiveCaptions({
    super.key,
    required this.cues,
    this.maxLines = 2,
    this.position = RefractionLiveCaptionsPosition.staticPosition,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final borderWidth = style?.borderWidth ?? theme.lineWidth;

    final shown = cues.skip(math.max(0, cues.length - math.max(0, maxLines)));
    final base = theme.resolvedTypography.body
        .copyWith(height: 1.375)
        .merge(style?.textStyle);
    final finished = base.copyWith(
      color: style?.foreground ?? colors.cardForeground,
    );
    final interim = base.copyWith(
      color: style?.interimColor ?? colors.mutedForeground,
      fontStyle: FontStyle.italic,
    );
    final speaker = const TextStyle(fontWeight: FontWeight.w500)
        .merge(style?.speakerStyle)
        .copyWith(color: style?.speakerColor ?? colors.mutedForeground);

    Widget content = Container(
      constraints: BoxConstraints(maxWidth: style?.maxWidth ?? 672),
      decoration: BoxDecoration(
        color: style?.background ?? colors.card.withValues(alpha: 0.92),
        borderRadius:
            style?.borderRadius ?? BorderRadius.circular(theme.radiusLg),
        border: borderWidth > 0
            ? Border.all(
                color: style?.borderColor ?? colors.border,
                width: borderWidth,
              )
            : null,
        boxShadow: style?.shadow ?? theme.elevationMd,
      ),
      padding:
          style?.padding ??
          EdgeInsets.symmetric(
            horizontal: theme.spacingLg,
            vertical: theme.spacingMd,
          ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: style?.gap ?? theme.spacingXs,
        children: [
          for (final cue in shown)
            Text.rich(
              TextSpan(
                children: [
                  if (cue.speaker?.isNotEmpty ?? false) ...[
                    TextSpan(text: cue.speaker, style: speaker),
                    const TextSpan(text: ': '),
                  ],
                  TextSpan(text: cue.text),
                ],
              ),
              style: cue.isFinal ? finished : interim,
            ),
        ],
      ),
    );

    if (shown.isEmpty) {
      content = const SizedBox.shrink();
    } else if (position == RefractionLiveCaptionsPosition.absolutePosition) {
      content = Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: EdgeInsets.all(theme.spacingLg),
          child: content,
        ),
      );
    } else {
      content = Align(
        alignment: Alignment.topCenter,
        heightFactor: 1,
        child: content,
      );
    }

    return Semantics(
      container: true,
      liveRegion: true,
      label: 'Live captions',
      child: content,
    );
  }
}
