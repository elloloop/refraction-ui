import 'package:flutter/painting.dart';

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
