import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../internal/code_text.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of a [RefractionEditorStatusBar], down to the pixel. What a field
/// leaves out comes from the theme's tokens.
class RefractionEditorStatusBarStyle
    extends RefractionComponentStyle<RefractionEditorStatusBarStyle> {
  /// The bar.
  final Color? background;

  /// The height of the bar. Text that is scaled up may need more.
  final double? height;

  /// The room at the left and right end.
  final double? padding;

  /// The least room between the left and the right group.
  final double? gap;

  /// The line along the top.
  final Color? borderColor;

  /// The width of that line. Zero leaves it out.
  final double? borderWidth;

  /// The room between segments.
  final double? segmentGap;

  /// The text of a segment.
  final Color? foreground;

  /// The text of a [StatusSegmentTone.muted] segment.
  final Color? mutedForeground;

  /// The text of a [StatusSegmentTone.accent] segment.
  final Color? accentForeground;

  /// The text, on top of the theme's font for code. Its color is one of the
  /// foregrounds.
  final TextStyle? textStyle;

  /// Creates a style. Everything is optional.
  const RefractionEditorStatusBarStyle({
    this.background,
    this.height,
    this.padding,
    this.gap,
    this.borderColor,
    this.borderWidth,
    this.segmentGap,
    this.foreground,
    this.mutedForeground,
    this.accentForeground,
    this.textStyle,
  });

  @override
  RefractionEditorStatusBarStyle merge(RefractionEditorStatusBarStyle? other) {
    if (other == null) return this;
    return RefractionEditorStatusBarStyle(
      background: background ?? other.background,
      height: height ?? other.height,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      segmentGap: segmentGap ?? other.segmentGap,
      foreground: foreground ?? other.foreground,
      mutedForeground: mutedForeground ?? other.mutedForeground,
      accentForeground: accentForeground ?? other.accentForeground,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
    );
  }
}

/// Horizontal alignment of a segment within the bar.
enum StatusSegmentAlign { left, right }

/// Visual tone / emphasis of a segment.
enum StatusSegmentTone { defaultTone, muted, accent }

/// A single labelled item rendered in the status bar.
class StatusSegment {
  /// Unique identifier for the segment.
  final String id;

  /// Text displayed in the segment.
  final String label;

  /// Which side of the bar this segment lives on. Defaults to [StatusSegmentAlign.left].
  final StatusSegmentAlign align;

  /// Visual tone. Defaults to [StatusSegmentTone.defaultTone].
  final StatusSegmentTone tone;

  /// Creates one segment.
  const StatusSegment({
    required this.id,
    required this.label,
    this.align = StatusSegmentAlign.left,
    this.tone = StatusSegmentTone.defaultTone,
  });
}

/// An IDE-style bottom status bar.
///
/// Segments that do not fit are left out whole, those on the right first.
class RefractionEditorStatusBar extends StatelessWidget {
  /// Explicit list of segments. When provided, the convenience props
  /// (line, col, language, etc.) are ignored.
  final List<StatusSegment>? segments;

  /// Current line number (1-indexed).
  final int? line;

  /// Current column number (1-indexed).
  final int? col;

  /// Indentation descriptor, e.g. 'Spaces: 4' or 'Tab Size: 2'.
  final String? indentation;

  /// Language / runtime label, e.g. 'Python 3.11.4'.
  final String? language;

  /// File encoding, e.g. 'UTF-8'.
  final String? encoding;

  /// End-of-line sequence, e.g. 'LF' or 'CRLF'.
  final String? eol;

  /// Persistence status label, e.g. 'Auto-saved' or 'Unsaved changes'.
  final String? status;

  /// The look of this one bar, before the theme's own status bar style.
  final RefractionEditorStatusBarStyle? style;

  /// Creates a status bar.
  const RefractionEditorStatusBar({
    super.key,
    this.segments,
    this.line,
    this.col,
    this.indentation,
    this.language,
    this.encoding,
    this.eol,
    this.status,
    this.style,
  });

  List<StatusSegment> _buildSegmentsFromConvenienceProps() {
    final segs = <StatusSegment>[];

    if (line != null && col != null) {
      segs.add(
        StatusSegment(
          id: 'cursor',
          label: 'Ln $line, Col $col',
          align: StatusSegmentAlign.left,
          tone: StatusSegmentTone.defaultTone,
        ),
      );
    }

    if (indentation != null) {
      segs.add(
        StatusSegment(
          id: 'indentation',
          label: indentation!,
          align: StatusSegmentAlign.left,
          tone: StatusSegmentTone.muted,
        ),
      );
    }

    if (language != null) {
      segs.add(
        StatusSegment(
          id: 'language',
          label: language!,
          align: StatusSegmentAlign.right,
          tone: StatusSegmentTone.accent,
        ),
      );
    }

    if (encoding != null) {
      segs.add(
        StatusSegment(
          id: 'encoding',
          label: encoding!,
          align: StatusSegmentAlign.right,
          tone: StatusSegmentTone.muted,
        ),
      );
    }

    if (eol != null) {
      segs.add(
        StatusSegment(
          id: 'eol',
          label: eol!,
          align: StatusSegmentAlign.right,
          tone: StatusSegmentTone.muted,
        ),
      );
    }

    if (status != null) {
      segs.add(
        StatusSegment(
          id: 'status',
          label: status!,
          align: StatusSegmentAlign.right,
          tone: StatusSegmentTone.muted,
        ),
      );
    }

    return segs;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final text = codeText(
      theme,
      theme.resolvedTypography.caption,
    ).merge(style?.textStyle);
    final borderWidth = style?.borderWidth ?? math.max(1, theme.borderWidth);
    final padding = style?.padding ?? theme.spacingMd;
    final gap = style?.gap ?? theme.spacingXl;
    final height = math.max(
      style?.height ?? 24.0,
      MediaQuery.textScalerOf(context).scale(text.fontSize!) * 1.4 +
          borderWidth,
    );
    final shown = segments ?? _buildSegmentsFromConvenienceProps();

    Color colorOf(StatusSegmentTone tone) => switch (tone) {
      StatusSegmentTone.defaultTone => style?.foreground ?? colors.foreground,
      StatusSegmentTone.muted =>
        style?.mutedForeground ?? colors.mutedForeground,
      StatusSegmentTone.accent => style?.accentForeground ?? colors.primaryText,
    };

    // A segment that no longer fits wraps below the bar, out of sight, so none
    // is ever cut in half.
    Widget group(StatusSegmentAlign align) => Wrap(
      alignment: align == StatusSegmentAlign.left
          ? WrapAlignment.start
          : WrapAlignment.end,
      clipBehavior: Clip.hardEdge,
      spacing: style?.segmentGap ?? theme.spacingLg,
      children: [
        for (final segment in shown)
          if (segment.align == align)
            SizedBox(
              height: height,
              child: Center(
                widthFactor: 1,
                child: Text(
                  segment.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.copyWith(color: colorOf(segment.tone)),
                ),
              ),
            ),
      ],
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: style?.background ?? colors.muted,
        border: borderWidth > 0
            ? Border(
                top: BorderSide(
                  color: style?.borderColor ?? colors.border,
                  width: borderWidth,
                ),
              )
            : null,
      ),
      child: SizedBox(
        height: height,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: padding),
          child: LayoutBuilder(
            builder: (context, constraints) => Row(
              spacing: gap,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: math.max(0, constraints.maxWidth - gap),
                  ),
                  child: group(StatusSegmentAlign.left),
                ),
                Expanded(child: group(StatusSegmentAlign.right)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
