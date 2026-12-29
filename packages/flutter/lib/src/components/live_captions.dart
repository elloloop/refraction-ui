import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../internal/announce.dart';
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
/// cue once its words are final, and again when they are corrected.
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
class RefractionLiveCaptions extends StatefulWidget {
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

  /// How much what lies behind the surface is blurred.
  static const double _blur = 4;

  /// [words] with every run of space and line ends as one space, as a web page
  /// shows them.
  static String _collapse(String words) => words.replaceAll(_space, ' ').trim();

  static final _space = RegExp(r'[ \t\n\r\f]+');

  /// Creates a [RefractionLiveCaptions] overlay.
  const RefractionLiveCaptions({
    super.key,
    required this.cues,
    this.maxLines = 2,
    this.position = RefractionLiveCaptionsPosition.staticPosition,
    this.style,
  });

  @override
  State<RefractionLiveCaptions> createState() => _RefractionLiveCaptionsState();
}

class _RefractionLiveCaptionsState extends State<RefractionLiveCaptions> {
  /// The words of the finished cues, by id, that a screen reader has had its
  /// chance to say.
  Map<String, String> _heard = const {};

  /// What was last said, for a platform that reads a live region instead.
  String _said = '';

  Map<String, String> get _finals => {
    for (final cue in widget.cues)
      if (cue.isFinal) cue.id: _words(cue),
  };

  static String _words(RefractionCaptionCue cue) {
    final speaker = cue.speaker;
    final text = RefractionLiveCaptions._collapse(cue.text);
    return speaker == null || speaker.isEmpty
        ? text
        : '${RefractionLiveCaptions._collapse(speaker)}: $text';
  }

  @override
  void initState() {
    super.initState();
    // What is there from the start is not news.
    _heard = _finals;
  }

  @override
  void didUpdateWidget(RefractionLiveCaptions old) {
    super.didUpdateWidget(old);
    final before = _heard;
    _heard = _finals;
    final news = [
      for (final MapEntry(:key, :value) in _heard.entries)
        if (before[key] != value) value,
    ].join(' ');
    if (news.isEmpty || widget.maxLines <= 0) return;
    announce(context, news);
    _said = news;
  }

  @override
  Widget build(BuildContext context) {
    final cues = widget.cues;
    final maxLines = widget.maxLines;
    final position = widget.position;
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final style = RefractionComponentStyle.resolve(context, widget.style);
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

    final radius = style?.borderRadius ?? BorderRadius.circular(theme.radiusLg);
    final surface = Container(
      decoration: BoxDecoration(
        color: style?.background ?? colors.card.withValues(alpha: 0.92),
        borderRadius: radius,
        border: borderWidth > 0
            ? Border.all(
                color: style?.borderColor ?? colors.border,
                width: borderWidth,
              )
            : null,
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
            // A node of its own, so that only what is new is read.
            Semantics(
              container: true,
              child: Text.rich(
                TextSpan(
                  children: [
                    if (cue.speaker?.isNotEmpty ?? false) ...[
                      TextSpan(
                        text: RefractionLiveCaptions._collapse(cue.speaker!),
                        style: speaker,
                      ),
                      const TextSpan(text: ': '),
                    ],
                    TextSpan(text: RefractionLiveCaptions._collapse(cue.text)),
                  ],
                ),
                style: cue.isFinal ? finished : interim,
              ),
            ),
        ],
      ),
    );
    // The surface lets a little of what is behind it through, blurred. The
    // shadow lies outside the clip that holds the blur in.
    Widget content = Container(
      constraints: BoxConstraints(maxWidth: style?.maxWidth ?? 672),
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: style?.shadow ?? theme.elevationMd,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: RefractionLiveCaptions._blur,
            sigmaY: RefractionLiveCaptions._blur,
          ),
          child: surface,
        ),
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
      explicitChildNodes: true,
      label: 'Live captions',
      // Where a platform cannot be told to say something, a live region of
      // its own holds what is new.
      child: needsLiveRegion(context)
          ? Stack(
              fit: StackFit.passthrough,
              clipBehavior: Clip.none,
              children: [
                content,
                PositionedDirectional(
                  top: 0,
                  start: 0,
                  child: Semantics(
                    container: true,
                    liveRegion: true,
                    label: _said,
                    child: const SizedBox.square(dimension: 1),
                  ),
                ),
              ],
            )
          : content,
    );
  }
}
