import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// Orientation of a [RefractionSeparator].
enum RefractionSeparatorOrientation {
  /// A full-width horizontal rule.
  horizontal,

  /// A full-height vertical rule.
  vertical,
}

/// The look of a [RefractionSeparator].
///
/// What a field leaves out comes from the theme's tokens.
class RefractionSeparatorStyle
    extends RefractionComponentStyle<RefractionSeparatorStyle> {
  /// The line.
  final Color? color;

  /// The line's thickness. Defaults to the theme's border width, but never to
  /// none.
  final double? thickness;

  /// The label, on top of the theme's text.
  final TextStyle? labelStyle;

  /// The room between the label and the lines.
  final double? labelGap;

  /// Creates a style. Everything is optional.
  const RefractionSeparatorStyle({
    this.color,
    this.thickness,
    this.labelStyle,
    this.labelGap,
  });

  @override
  RefractionSeparatorStyle merge(RefractionSeparatorStyle? other) {
    if (other == null) return this;
    return RefractionSeparatorStyle(
      color: color ?? other.color,
      thickness: thickness ?? other.thickness,
      labelStyle: other.labelStyle?.merge(labelStyle) ?? labelStyle,
      labelGap: labelGap ?? other.labelGap,
    );
  }
}

/// A thin rule that visually divides content.
///
/// Supports [RefractionSeparatorOrientation.horizontal] and
/// [RefractionSeparatorOrientation.vertical], plus an optional centered
/// [label] — the "labeled divider" variant (`──── or ────`), which is only
/// meaningful for horizontal separators. Mirrors the React/Astro `Separator`.
///
/// ```dart
/// const RefractionSeparator()
/// const RefractionSeparator(label: Text('or'))
/// const RefractionSeparator(orientation: RefractionSeparatorOrientation.vertical)
/// ```
class RefractionSeparator extends StatelessWidget {
  /// Orientation of the rule. Defaults to horizontal.
  final RefractionSeparatorOrientation orientation;

  /// Optional centered label rendered between two flanking lines. Ignored for
  /// vertical separators.
  final Widget? label;

  /// The look of this one separator. What it leaves out comes from the
  /// [RefractionSeparatorStyle] of the theme, and then from its tokens.
  final RefractionSeparatorStyle? style;

  /// Creates a [RefractionSeparator].
  const RefractionSeparator({
    super.key,
    this.orientation = RefractionSeparatorOrientation.horizontal,
    this.label,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final thickness = style?.thickness ?? math.max(1.0, theme.borderWidth);
    final line = ColoredBox(color: style?.color ?? theme.colors.border);

    if (orientation == RefractionSeparatorOrientation.vertical) {
      return Semantics(
        container: true,
        child: SizedBox(width: thickness, height: double.infinity, child: line),
      );
    }

    if (label != null) {
      return Semantics(
        container: true,
        child: Row(
          children: [
            Expanded(
              child: SizedBox(height: thickness, child: line),
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: style?.labelGap ?? theme.spacingMd,
              ),
              child: DefaultTextStyle.merge(
                style: theme.resolvedTypography.caption
                    .copyWith(
                      color: theme.colors.mutedForeground,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.5,
                    )
                    .merge(style?.labelStyle),
                child: label!,
              ),
            ),
            Expanded(
              child: SizedBox(height: thickness, child: line),
            ),
          ],
        ),
      );
    }

    return Semantics(
      container: true,
      child: SizedBox(height: thickness, width: double.infinity, child: line),
    );
  }
}
