import 'package:flutter/material.dart';

import '../components/dialog.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';

/// The layer that dims what lies under a dialog or a sheet: the darker of the
/// theme's ink and page, so that it dims in a dark theme as well.
Color overlayScrim(RefractionThemeData data) {
  final RefractionThemeData(:colors) = data;
  final darkPage =
      colors.background.computeLuminance() <
      colors.foreground.computeLuminance();
  return darkPage
      ? colors.background.withValues(alpha: 0.65)
      : colors.foreground.withValues(alpha: 0.5);
}

/// Pushes a surface over the current route, in the theme of [context].
///
/// It appears at once when the system asks for less motion.
Future<T?> showOverlaySurface<T>({
  required BuildContext context,
  required Color? scrimColor,
  required bool barrierDismissible,
  required WidgetBuilder builder,
  required Widget Function(Animation<double> animation, Widget child)
  transition,
  double motionScale = 1,
}) {
  final data = RefractionTheme.of(context).data;
  return showGeneralDialog<T>(
    context: context,
    barrierColor: scrimColor ?? overlayScrim(data),
    barrierDismissible: barrierDismissible,
    barrierLabel:
        Localizations.of<MaterialLocalizations>(
          context,
          MaterialLocalizations,
        )?.modalBarrierDismissLabel ??
        'Dismiss',
    transitionDuration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : data.motionDuration * motionScale,
    pageBuilder: (context, _, _) => RefractionTheme(
      data: data,
      child: Builder(builder: builder),
    ),
    transitionBuilder: (context, animation, _, child) =>
        transition(animation, child),
  );
}

/// How a dialog comes in: it fades, and grows by a hair.
Widget dialogTransition(
  RefractionThemeData data,
  Animation<double> animation,
  Widget child,
) {
  final eased = animation.drive(CurveTween(curve: data.motionCurve));
  return FadeTransition(
    opacity: eased,
    child: ScaleTransition(
      scale: eased.drive(Tween(begin: 0.97, end: 1)),
      child: child,
    ),
  );
}

/// The box of a dialog, in the middle of the room that it is given and clear
/// of the on-screen keyboard. [style] is a resolved one.
class DialogPanel extends StatelessWidget {
  /// Creates the box around [child].
  const DialogPanel({
    super.key,
    required this.style,
    required this.child,
    this.maxWidth = 512,
    this.minWidth = 280,
  });

  final RefractionDialogStyle? style;

  /// The most it is wide, unless [style] says otherwise.
  final double maxWidth;
  final double minWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final radius = style?.borderRadius ?? BorderRadius.circular(theme.radiusLg);
    final shadow = style?.shadow ?? theme.elevationLg;
    final outline = style?.borderWidth ?? theme.borderWidth;
    final most = style?.maxWidth ?? maxWidth;
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: style?.margin ?? EdgeInsets.all(theme.spacingLg),
      insetAnimationDuration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : theme.motionDuration,
      constraints: BoxConstraints(
        minWidth: minWidth.clamp(0, most),
        maxWidth: most,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(borderRadius: radius, boxShadow: shadow),
        child: Material(
          color: style?.background ?? colors.popover,
          surfaceTintColor: Colors.transparent,
          // A theme without shadows of its own still lifts a dialog.
          elevation: shadow == null ? 24 : 0,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: outline == 0
                ? BorderSide.none
                : BorderSide(
                    color: style?.borderColor ?? colors.border,
                    width: outline,
                  ),
          ),
          child: Padding(
            padding: style?.padding ?? EdgeInsets.all(theme.spacingXl),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// The buttons at the end of a dialog or a sheet: side by side, or one under
/// the other where there is no room.
class SurfaceActions extends StatelessWidget {
  /// Creates the row of [children].
  const SurfaceActions({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final gap = context.refractionTheme.spacingSm;
    return OverflowBar(
      alignment: MainAxisAlignment.end,
      overflowAlignment: OverflowBarAlignment.end,
      spacing: gap,
      overflowSpacing: gap,
      // A button fills the width it is offered; here it is as wide as its text.
      children: [for (final child in children) IntrinsicWidth(child: child)],
    );
  }
}
