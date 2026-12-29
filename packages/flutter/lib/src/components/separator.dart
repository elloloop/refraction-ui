import 'package:flutter/material.dart';

import '../internal/between_lines.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// Orientation of a [RefractionSeparator].
enum RefractionSeparatorOrientation {
  /// A full-width horizontal rule.
  horizontal,

  /// A full-height vertical rule.
  vertical,
}

/// How strong the line of a [RefractionSeparator] is.
enum RefractionSeparatorTone {
  /// The theme's border.
  standard,

  /// The theme's subtle border, for lists where a line of full strength would
  /// be too much.
  subtle,
}

/// The look of a [RefractionSeparator].
///
/// What a field leaves out comes from the theme's tokens.
class RefractionSeparatorStyle
    extends RefractionComponentStyle<RefractionSeparatorStyle> {
  /// The line.
  final Color? color;

  /// The line of a [RefractionSeparatorTone.subtle] separator.
  final Color? subtleColor;

  /// The line's thickness. Defaults to the theme's border width, but never to
  /// none.
  final double? size;

  /// The label, on top of the theme's text.
  final TextStyle? labelStyle;

  /// The room between the label and the lines.
  final EdgeInsetsGeometry? labelPadding;

  /// Creates a style. Everything is optional.
  const RefractionSeparatorStyle({
    this.color,
    this.subtleColor,
    this.size,
    this.labelStyle,
    this.labelPadding,
  });

  @override
  RefractionSeparatorStyle merge(RefractionSeparatorStyle? other) {
    if (other == null) return this;
    return RefractionSeparatorStyle(
      color: color ?? other.color,
      subtleColor: subtleColor ?? other.subtleColor,
      size: size ?? other.size,
      labelStyle: other.labelStyle?.merge(labelStyle) ?? labelStyle,
      labelPadding: labelPadding ?? other.labelPadding,
    );
  }
}

/// A thin rule that visually divides content.
///
/// Supports [RefractionSeparatorOrientation.horizontal] and
/// [RefractionSeparatorOrientation.vertical], plus an optional centered
/// [label] — the "labeled divider" variant (`──── or ────`), which is only
/// meaningful for horizontal separators.
///
/// A screen reader passes the line by and reads the label. A horizontal one is
/// as wide as what it is in, a vertical one as high.
///
/// ```dart
/// const RefractionSeparator()
/// const RefractionSeparator(label: Text('or'))
/// const RefractionSeparator(orientation: RefractionSeparatorOrientation.vertical)
/// ```
class RefractionSeparator extends StatelessWidget {
  /// Orientation of the rule. Defaults to horizontal.
  final RefractionSeparatorOrientation orientation;

  /// How strong the line is.
  final RefractionSeparatorTone tone;

  /// Optional centered label rendered between two flanking lines. The words of a
  /// [Text] are drawn in capitals and read out as written; any other widget is
  /// drawn as it is. A long one goes on to a second line. Ignored for vertical
  /// separators.
  final Widget? label;

  /// The look of this one separator. What it leaves out comes from the
  /// [RefractionSeparatorStyle] of the theme, and then from its tokens.
  final RefractionSeparatorStyle? style;

  /// Creates a [RefractionSeparator].
  const RefractionSeparator({
    super.key,
    this.orientation = RefractionSeparatorOrientation.horizontal,
    this.tone = RefractionSeparatorTone.standard,
    this.label,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final thickness = style?.size ?? theme.lineWidth;
    final line = ColoredBox(
      color: switch (tone) {
        RefractionSeparatorTone.standard => style?.color ?? theme.colors.border,
        RefractionSeparatorTone.subtle =>
          style?.subtleColor ?? theme.colors.borderSubtle,
      },
    );

    if (orientation == RefractionSeparatorOrientation.vertical) {
      return LimitedBox(
        // As high as small text in a row that has no height of its own.
        maxHeight: 12,
        child: SizedBox(width: thickness, height: double.infinity, child: line),
      );
    }

    if (label != null) {
      return Semantics(
        container: true,
        child: BetweenLines(
          line: SizedBox(height: thickness, child: line),
          label: Padding(
            padding:
                style?.labelPadding ??
                EdgeInsets.symmetric(horizontal: theme.spacingMd),
            child: DefaultTextStyle.merge(
              textAlign: TextAlign.center,
              style: theme.resolvedTypography.caption
                  .copyWith(
                    color: theme.colors.mutedForeground,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.3,
                    height: 4 / 3,
                  )
                  .merge(style?.labelStyle),
              child: _capitals(label!),
            ),
          ),
        ),
      );
    }

    return SizedBox(height: thickness, width: double.infinity, child: line);
  }

  /// [label] in capitals. A screen reader is told what was written.
  static Widget _capitals(Widget label) => switch (label) {
    Text(:final data?) => Text(
      data.toUpperCase(),
      key: label.key,
      style: label.style,
      strutStyle: label.strutStyle,
      textAlign: label.textAlign,
      textDirection: label.textDirection,
      locale: label.locale,
      softWrap: label.softWrap,
      overflow: label.overflow,
      textScaler: label.textScaler,
      maxLines: label.maxLines,
      semanticsLabel: label.semanticsLabel ?? data,
      textWidthBasis: label.textWidthBasis,
      textHeightBehavior: label.textHeightBehavior,
      selectionColor: label.selectionColor,
    ),
    _ => label,
  };
}
