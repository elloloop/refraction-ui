import 'package:flutter/material.dart';

import '../theme/refraction_theme_data.dart';
import 'theme_measures.dart';

/// The room left and right of the content of a shell that is [width] wide. It
/// grows with the shell, so that every page has the same.
double shellGutter(
  double width,
  RefractionThemeData theme, {
  double? gutter,
  double? gutterSm,
  double? gutterLg,
}) => switch (width) {
  >= 1024 => gutterLg ?? 2 * theme.spacingLg,
  >= 640 => gutterSm ?? theme.spacingXl,
  _ => gutter ?? theme.spacingLg,
};

/// A line of a shell: at least one pixel wide, whatever the theme says, unless
/// the style gives another width.
BorderSide shellLine(RefractionThemeData theme, {Color? color, double? width}) {
  final thickness = width ?? theme.lineWidth;
  return thickness == 0
      ? BorderSide.none
      : BorderSide(color: color ?? theme.colors.border, width: thickness);
}

/// The text of a part of a shell in [color]: as large as the text of what
/// stands around the shell, as in a web page. Without a [Material] around it
/// that is Flutter's own warning, and the theme's text stands in.
TextStyle shellText(
  BuildContext context,
  RefractionThemeData theme,
  Color color,
) {
  final body = theme.resolvedTypography.body.copyWith(color: color);
  if (Material.maybeOf(context) == null) return body;
  final around = DefaultTextStyle.of(context).style;
  return body.copyWith(
    fontSize: around.fontSize,
    height: around.height,
    leadingDistribution: around.leadingDistribution,
  );
}

/// [words] in capitals where it is a [Text]: a screen reader still says it as
/// it was written.
Widget inCapitals(Widget words) => switch (words) {
  Text(:final data?) => Text(
    data.toUpperCase(),
    semanticsLabel: words.semanticsLabel ?? data,
    style: words.style,
    textAlign: words.textAlign,
    softWrap: words.softWrap,
    overflow: words.overflow,
    maxLines: words.maxLines,
  ),
  _ => words,
};
