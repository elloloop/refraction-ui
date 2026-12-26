import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../components/dialog.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';

/// The layer that dims what lies under a dialog or a sheet: the darker of the
/// theme's ink and page, so that it dims in a dark theme as well.
Color overlayScrim(RefractionThemeData data) {
  return data.colors.overlay.withValues(alpha: data.overlayOpacity);
}

/// Pushes a surface over the current route, in the theme of [context].
///
/// Escape closes it where a press beside it does, unless [closeOnEscape] says
/// otherwise. It takes [duration] to appear, or the theme's time by
/// [motionScale], and is there at once when the system asks for less motion.
Future<T?> showOverlaySurface<T>({
  required BuildContext context,
  required Color? scrimColor,
  required bool barrierDismissible,
  required WidgetBuilder builder,
  required Widget Function(Animation<double> animation, Widget child)
  transition,
  bool? closeOnEscape,
  Duration? duration,
  double motionScale = 1,
}) {
  final data = RefractionTheme.of(context).data;
  return Navigator.of(context, rootNavigator: true).push<T>(
    _SurfaceRoute<T>(
      barrierColor: scrimColor ?? overlayScrim(data),
      closeOnPressOutside: barrierDismissible,
      closeOnEscape: closeOnEscape ?? barrierDismissible,
      barrierLabel:
          Localizations.of<MaterialLocalizations>(
            context,
            MaterialLocalizations,
          )?.modalBarrierDismissLabel ??
          'Dismiss',
      transitionDuration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : duration ?? data.motionDuration * motionScale,
      pageBuilder: (context, _, _) => RefractionTheme(
        data: data,
        child: Builder(builder: builder),
      ),
      transitionBuilder: (context, animation, _, child) =>
          transition(animation, child),
    ),
  );
}

/// A route that Flutter lets Escape close wherever a press on its barrier
/// does: here each is a choice of its own.
class _SurfaceRoute<T> extends RawDialogRoute<T> {
  _SurfaceRoute({
    required super.pageBuilder,
    required super.transitionBuilder,
    required super.transitionDuration,
    required super.barrierColor,
    required super.barrierLabel,
    required this.closeOnPressOutside,
    required bool closeOnEscape,
  }) : super(barrierDismissible: closeOnEscape);

  final bool closeOnPressOutside;

  @override
  Widget buildModalBarrier() => AnimatedModalBarrier(
    color: animation!.drive(
      ColorTween(
        begin: barrierColor!.withValues(alpha: 0),
        end: barrierColor,
      ).chain(CurveTween(curve: barrierCurve)),
    ),
    dismissible: closeOnPressOutside,
    semanticsLabel: barrierLabel,
    barrierSemanticsDismissible: semanticsDismissible,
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
      scale: eased.drive(Tween(begin: 0.98, end: 1)),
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
  });

  final RefractionDialogStyle? style;

  /// How wide it is where there is room, unless [style] says otherwise.
  final double maxWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final radius = style?.borderRadius ?? BorderRadius.circular(theme.radiusLg);
    final shadow = style?.shadow ?? theme.dialogShadow;
    final outline = style?.borderWidth ?? theme.borderWidth;
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: style?.margin ?? EdgeInsets.all(theme.spacingLg),
      insetAnimationDuration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : theme.motionDuration,
      constraints: BoxConstraints.tightFor(width: style?.maxWidth ?? maxWidth),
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
            padding: style?.padding ?? EdgeInsets.all(theme.cardPadding),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// The box of a dialog with a search field. Its top stays put: from the middle
/// the field would move with every row that comes or goes. [child] reaches the
/// edges of the box, and its corners are cut to it.
class TopDialogPanel extends StatelessWidget {
  /// Creates the box around [child].
  const TopDialogPanel({
    super.key,
    required this.style,
    required this.maxWidth,
    required this.share,
    required this.child,
    this.top,
    this.sameBelow = false,
  });

  /// A resolved one.
  final RefractionDialogStyle? style;

  /// How wide it is where there is room, whatever [style] says.
  final double maxWidth;

  /// The room above it, in place of [share].
  final double? top;

  /// The part of the window that is left free above it, of what the on-screen
  /// keyboard leaves.
  final double share;

  /// Whether as much is left free below it.
  final bool sameBelow;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final side = theme.spacingLg;
    final height =
        MediaQuery.sizeOf(context).height -
        MediaQuery.viewInsetsOf(context).bottom;
    final above = top ?? math.max(side, height * share);
    final corners =
        style?.borderRadius ?? BorderRadius.circular(theme.radiusLg);
    final edge = style?.borderWidth ?? theme.borderWidth;
    return SafeArea(
      child: DialogTheme(
        data: DialogTheme.of(context).copyWith(alignment: Alignment.topCenter),
        child: DialogPanel(
          style: RefractionDialogStyle(
            padding: EdgeInsets.zero,
            maxWidth: maxWidth,
            margin: EdgeInsets.fromLTRB(
              side,
              above,
              side,
              sameBelow ? above : side,
            ),
          ).merge(style),
          child: ClipRRect(
            borderRadius: corners - BorderRadius.circular(edge),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Whether the window has room for the buttons of a surface side by side.
bool _isWide(BuildContext context) => MediaQuery.sizeOf(context).width >= 640;

/// What a dialog or a sheet is about: a title, which also names it for a
/// screen reader, and a line that says more. In a narrow window they stand in
/// the middle when [centered].
class SurfaceHeading extends StatelessWidget {
  /// Creates the heading.
  const SurfaceHeading({
    super.key,
    this.title,
    this.description,
    this.foreground,
    this.titleStyle,
    this.descriptionStyle,
    this.gap,
    this.centered = true,
  });

  final Widget? title;
  final Widget? description;
  final Color? foreground;
  final TextStyle? titleStyle;
  final TextStyle? descriptionStyle;
  final double? gap;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final RefractionThemeData(:colors, resolvedTypography: type) =
        context.refractionTheme;
    final middle = centered && !_isWide(context);
    final align = middle ? TextAlign.center : TextAlign.start;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: middle
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      spacing: gap ?? 6,
      children: [
        if (title case final title?)
          Semantics(
            header: true,
            // VoiceOver on iOS lands on the title by itself, and would say it
            // twice if it named the route too.
            namesRoute: defaultTargetPlatform != TargetPlatform.iOS,
            container: true,
            child: DefaultTextStyle(
              textAlign: align,
              style: type.title
                  .apply(fontSizeFactor: 0.9)
                  .copyWith(
                    color: foreground ?? colors.popoverForeground,
                    height: 1.25,
                  )
                  .merge(titleStyle),
              child: title,
            ),
          ),
        if (description case final description?)
          DefaultTextStyle(
            textAlign: align,
            style: type.body
                .copyWith(color: colors.mutedForeground)
                .merge(descriptionStyle),
            child: description,
          ),
      ],
    );
  }
}

/// What scrolls inside a dialog. It is cut off a little outside its own box,
/// so that the focus ring of a field at its edge stays whole.
class SurfaceScroll extends StatelessWidget {
  /// Lets [child] scroll.
  const SurfaceScroll({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRect(
    clipper: const _RoomForRing(),
    child: SingleChildScrollView(clipBehavior: Clip.none, child: child),
  );
}

class _RoomForRing extends CustomClipper<Rect> {
  const _RoomForRing();

  @override
  Rect getClip(Size size) => (Offset.zero & size).inflate(4);

  @override
  bool shouldReclip(_RoomForRing oldClipper) => false;
}

/// The buttons at the end of a dialog or a sheet: side by side, or one above
/// the other with the last one, which is the main one, first. In a narrow
/// window they are as wide as the surface.
class SurfaceActions extends StatelessWidget {
  /// Creates the row of [children].
  const SurfaceActions({super.key, required this.children, this.gap});

  final List<Widget> children;

  /// The room between the buttons.
  final double? gap;

  @override
  Widget build(BuildContext context) {
    final gap = this.gap ?? context.refractionTheme.spacingSm;
    if (!_isWide(context)) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        verticalDirection: VerticalDirection.up,
        spacing: gap,
        children: children,
      );
    }
    return OverflowBar(
      alignment: MainAxisAlignment.end,
      overflowAlignment: OverflowBarAlignment.end,
      overflowDirection: VerticalDirection.up,
      spacing: gap,
      overflowSpacing: gap,
      // A button fills the width it is offered; here it is as wide as its text.
      children: [for (final child in children) IntrinsicWidth(child: child)],
    );
  }
}
