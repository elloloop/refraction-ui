import 'dart:math' as math;

import '../theme/refraction_theme_data.dart';

/// Measures that several components take from the same token of the theme.
extension ThemeMeasures on RefractionThemeData {
  /// The height of what stands in a row with others of its kind: a place in a
  /// sidebar or a navbar, a tab of an editor, a page number, a line of a table,
  /// a day of a calendar. A step less than a control on its own has.
  double get rowHeight => math.max(24, controlHeightMd - 4);

  /// The width of a line that has to be there: the outline of a field, the edge
  /// of a panel on the page. A theme without outlines around its cards and
  /// dialogs, one whose [borderWidth] is 0, has these all the same.
  double get lineWidth => math.max(1, borderWidth);
}
