import 'package:flutter/widgets.dart';

import 'refraction_theme.dart';

/// The look of one kind of component, such as `RefractionButtonStyle`.
///
/// Every field of a style is optional. What a component is drawn with comes
/// from the first of these that gives it:
///
/// 1. the `style` given to that one widget;
/// 2. the style for its kind in `RefractionThemeData.componentStyles`;
/// 3. the tokens of the theme: colors, type scale, radii, spacing.
///
/// So a brand sets its tokens once, and corrects the few components that need
/// something else, down to the pixel, without touching a screen.
///
/// ```dart
/// RefractionThemeData.light().copyWith(
///   componentStyles: const [
///     RefractionButtonStyle(borderRadius: BorderRadius.zero, height: 40),
///   ],
/// )
/// ```
@immutable
abstract class RefractionComponentStyle<T extends RefractionComponentStyle<T>> {
  /// Creates a style.
  const RefractionComponentStyle();

  /// This style, with what it leaves out taken from [other].
  T merge(T? other);

  /// The style of a component: [own] first, then the one in the theme of
  /// [context]. `null` when neither says anything, or without a theme.
  static T? resolve<T extends RefractionComponentStyle<T>>(
    BuildContext context,
    T? own,
  ) {
    final themed = RefractionTheme.maybeOf(
      context,
    )?.data.componentStyle<T>();
    return own == null ? themed : own.merge(themed);
  }
}
