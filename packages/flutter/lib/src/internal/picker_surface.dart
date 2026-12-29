import 'package:flutter/material.dart';

import '../components/popover.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'anchored_panel.dart';
import 'focus_ring.dart';
import 'menu_look.dart';
import 'theme_measures.dart';

/// The floating surface of a picker: that of a popover, which fades in and
/// grows from the edge it has toward the picker it belongs to.
///
/// A popover style in the theme shapes it as well.
class PickerSurface extends StatelessWidget {
  /// The look of this one surface, before the theme's popover style.
  final RefractionPopoverStyle? style;

  /// The room around [child], unless the style says otherwise.
  final EdgeInsetsGeometry padding;
  final Widget child;

  const PickerSurface({
    super.key,
    this.style,
    this.padding = EdgeInsets.zero,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final look = RefractionComponentStyle.resolve(context, style);
    return _FloatingSurface(
      background: look?.background ?? data.colors.popover,
      borderColor: look?.borderColor ?? data.colors.border,
      // It lies on top of other things, so it has an edge in a theme whose
      // cards have none.
      borderWidth: look?.borderWidth ?? data.lineWidth,
      borderRadius: look?.borderRadius ?? BorderRadius.circular(data.radiusLg),
      shadow: look?.shadow ?? data.dropdownShadow,
      // Where the window is lower than the picker, it scrolls.
      child: SingleChildScrollView(
        padding: look?.padding ?? padding,
        child: DefaultTextStyle(
          style: data.resolvedTypography.body
              .copyWith(color: data.colors.popoverForeground)
              .merge(look?.textStyle),
          child: child,
        ),
      ),
    );
  }
}

/// The floating surface of a list of choices: that of a menu.
class PickerListSurface extends StatelessWidget {
  /// The list. It scrolls by itself, and brings the menu's room.
  final Widget child;

  const PickerListSurface({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final look = MenuLook.of(context);
    return _FloatingSurface(
      background: look.background,
      borderColor: look.borderColor,
      borderWidth: look.borderWidth,
      borderRadius: look.borderRadius,
      shadow: look.shadow,
      child: child,
    );
  }
}

class _FloatingSurface extends StatelessWidget {
  final Color background;
  final Color borderColor;
  final double borderWidth;
  final BorderRadius borderRadius;
  final List<BoxShadow>? shadow;
  final Widget child;

  const _FloatingSurface({
    required this.background,
    required this.borderColor,
    required this.borderWidth,
    required this.borderRadius,
    required this.shadow,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final side = PanelSide.maybeOf(context);
    return TweenAnimationBuilder<double>(
      duration: motionOf(context),
      curve: Curves.easeOut,
      tween: Tween(begin: 0, end: 1),
      // The side is known from the second frame on; the first is not seen.
      builder: (context, shown, child) => Opacity(
        opacity: shown,
        child: Transform.scale(
          scale: 0.95 + 0.05 * shown,
          alignment: side?.below ?? true
              ? Alignment.topCenter
              : Alignment.bottomCenter,
          child: child,
        ),
      ),
      child: _box(),
    );
  }

  Widget _box() => DecoratedBox(
    decoration: BoxDecoration(borderRadius: borderRadius, boxShadow: shadow),
    child: Material(
      color: background,
      surfaceTintColor: Colors.transparent,
      // A theme without shadows of its own still lifts it.
      elevation: shadow == null ? 4 : 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius,
        side: borderWidth == 0
            ? BorderSide.none
            : BorderSide(color: borderColor, width: borderWidth),
      ),
      // The outline takes room of its own, so what is inside is not under it.
      child: Padding(padding: EdgeInsets.all(borderWidth), child: child),
    ),
  );
}
