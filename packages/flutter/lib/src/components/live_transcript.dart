import 'package:flutter/material.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// A single transcript entry from a speaker.
class RefractionTranscriptEntry {
  /// Unique identifier for this entry.
  final String id;

  /// Display name of the speaker.
  final String speaker;

  /// The spoken text.
  final String text;

  /// Optional formatted timestamp string (e.g. "0:42").
  final String? timestamp;

  /// Optional text color for the speaker's name.
  final Color? speakerColor;

  /// Creates a [RefractionTranscriptEntry].
  const RefractionTranscriptEntry({
    required this.id,
    required this.speaker,
    required this.text,
    this.timestamp,
    this.speakerColor,
  });
}

class _TranscriptBlock {
  final String speaker;
  final String? timestamp;
  final Color? speakerColor;
  final List<String> texts;

  _TranscriptBlock({
    required this.speaker,
    this.timestamp,
    this.speakerColor,
    required this.texts,
  });
}

/// The look of a [RefractionLiveTranscript]. What a field leaves out comes from the theme's
/// tokens.
class RefractionLiveTranscriptStyle
    extends RefractionComponentStyle<RefractionLiveTranscriptStyle> {
  /// The room around the transcript, compact or not.
  final EdgeInsetsGeometry? padding;

  /// The room between two speakers, compact or not.
  final double? gap;

  /// What was said.
  final Color? foreground;

  /// The name of a speaker whose entry brings no color.
  final Color? speakerColor;

  /// The time beside the name.
  final Color? timestampColor;

  /// What was said, on top of the theme's body text. Its color is [foreground].
  final TextStyle? textStyle;

  /// The name, on top of the theme's body text. Its color is [speakerColor] or
  /// that of the entry.
  final TextStyle? speakerStyle;

  /// The time, on top of the theme's caption. Its color is [timestampColor].
  final TextStyle? timestampStyle;

  /// Creates a style. Everything is optional.
  const RefractionLiveTranscriptStyle({
    this.padding,
    this.gap,
    this.foreground,
    this.speakerColor,
    this.timestampColor,
    this.textStyle,
    this.speakerStyle,
    this.timestampStyle,
  });

  @override
  RefractionLiveTranscriptStyle merge(RefractionLiveTranscriptStyle? other) {
    if (other == null) return this;
    return RefractionLiveTranscriptStyle(
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      foreground: foreground ?? other.foreground,
      speakerColor: speakerColor ?? other.speakerColor,
      timestampColor: timestampColor ?? other.timestampColor,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      speakerStyle: other.speakerStyle?.merge(speakerStyle) ?? speakerStyle,
      timestampStyle:
          other.timestampStyle?.merge(timestampStyle) ?? timestampStyle,
    );
  }
}

/// A speaker-attributed transcript panel for audio rooms and meetings.
///
/// Consecutive entries from the same speaker are merged into a single block
/// (one speaker header followed by all their text lines) so the panel stays
/// readable.
class RefractionLiveTranscript extends StatelessWidget {
  /// The ordered list of transcript entries to display.
  final List<RefractionTranscriptEntry> entries;

  /// Tightens spacing between speaker blocks and text lines. Defaults to false.
  final bool compact;

  /// The look of this one transcript. What it leaves out comes from the
  /// [RefractionLiveTranscriptStyle] of the theme, and then from its tokens.
  final RefractionLiveTranscriptStyle? style;

  /// Creates a [RefractionLiveTranscript] view.
  const RefractionLiveTranscript({
    super.key,
    required this.entries,
    this.compact = false,
    this.style,
  });

  List<_TranscriptBlock> _groupConsecutiveBySpeaker(
    List<RefractionTranscriptEntry> entries,
  ) {
    final blocks = <_TranscriptBlock>[];
    for (final entry in entries) {
      if (blocks.isNotEmpty && blocks.last.speaker == entry.speaker) {
        blocks.last.texts.add(entry.text);
      } else {
        blocks.add(
          _TranscriptBlock(
            speaker: entry.speaker,
            timestamp: entry.timestamp,
            speakerColor: entry.speakerColor,
            texts: [entry.text],
          ),
        );
      }
    }
    return blocks;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final typography = theme.resolvedTypography;

    final speakerStyle = typography.body
        .copyWith(fontWeight: FontWeight.w600, height: 1.375)
        .merge(style?.speakerStyle);
    final timestampStyle = typography.caption
        .copyWith(fontFeatures: const [FontFeature.tabularFigures()])
        .merge(style?.timestampStyle)
        .copyWith(color: style?.timestampColor ?? colors.mutedForeground);
    final textStyle = typography.body
        .copyWith(height: 1.625)
        .merge(style?.textStyle)
        .copyWith(
          color: style?.foreground ?? colors.foreground.withValues(alpha: 0.85),
        );

    final blocks = _groupConsecutiveBySpeaker(entries);
    final lineGap = compact ? theme.spacingXs / 2 : theme.spacingXs;

    return Semantics(
      container: true,
      liveRegion: true,
      label: 'Live transcript',
      child: ListView.separated(
        padding:
            style?.padding ??
            EdgeInsets.all(compact ? theme.spacingMd : theme.spacingLg),
        itemCount: blocks.length,
        separatorBuilder: (context, index) => SizedBox(
          height: style?.gap ?? (compact ? theme.spacingSm : theme.spacingLg),
        ),
        itemBuilder: (context, index) {
          final block = blocks[index];
          return Column(
            key: ValueKey('${block.speaker}_$index'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: lineGap,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                spacing: theme.spacingSm,
                children: [
                  Flexible(
                    child: Text(
                      block.speaker,
                      style: speakerStyle.copyWith(
                        color:
                            block.speakerColor ??
                            style?.speakerColor ??
                            colors.foreground,
                      ),
                    ),
                  ),
                  if (block.timestamp != null)
                    Text(block.timestamp!, style: timestampStyle),
                ],
              ),
              for (final text in block.texts) Text(text, style: textStyle),
            ],
          );
        },
      ),
    );
  }
}
