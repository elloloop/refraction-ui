import 'package:flutter/widgets.dart';

import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The style of a widget whose styles correct single sizes: [own] first, then
/// the theme's. [of] applies the corrections for this widget's size, so that
/// one in the theme never beats what the widget itself was given.
T? correctedStyle<T extends RefractionComponentStyle<T>>(
  BuildContext context,
  T? own,
  T Function(T style) of,
) {
  final themed = RefractionTheme.of(context).data.componentStyle<T>();
  final theirs = themed == null ? null : of(themed);
  return own == null ? theirs : of(own).merge(theirs);
}
