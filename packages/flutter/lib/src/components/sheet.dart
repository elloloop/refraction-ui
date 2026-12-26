import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../internal/overlay_surface.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The edge of the screen that a [RefractionSheet] slides in from.
enum RefractionSheetSide {
  /// The left edge, over the whole height.
  left,

  /// The right edge, over the whole height.
  right,

  /// The top edge, over the whole width.
  top,

  /// The bottom edge, over the whole width.
  bottom,
}

/// The look of a [RefractionSheet], down to the pixel. What a field leaves out
/// comes from the theme's tokens.
class RefractionSheetStyle
    extends RefractionComponentStyle<RefractionSheetStyle> {
  /// The layer over the page behind the sheet.
  final Color? scrimColor;

  /// The fill.
  final Color? background;

  /// The line between the sheet and the page.
  final Color? borderColor;

  /// That line's width.
  final double? borderWidth;

  /// The two corners that lie over the page. A sheet at the left or right has
  /// square ones unless this is set.
  final double? radius;

  /// The shadows under the sheet.
  final List<BoxShadow>? shadow;

  /// How wide a sheet at the left or right is.
  final double? width;

  /// How high a sheet at the top or bottom is.
  final double? height;

  /// The room inside the sheet.
  final EdgeInsets? padding;

  /// The bar that says that the sheet can be dragged.
  final Color? handleColor;

  /// The title, on top of the theme's title text.
  final TextStyle? titleStyle;

  /// The description, on top of the theme's body text.
  final TextStyle? descriptionStyle;

  /// The text of the content, on top of the theme's body text.
  final TextStyle? contentStyle;

  /// Creates a style. Everything is optional.
  const RefractionSheetStyle({
    this.scrimColor,
    this.background,
    this.borderColor,
    this.borderWidth,
    this.radius,
    this.shadow,
    this.width,
    this.height,
    this.padding,
    this.handleColor,
    this.titleStyle,
    this.descriptionStyle,
    this.contentStyle,
  });

  @override
  RefractionSheetStyle merge(RefractionSheetStyle? other) {
    if (other == null) return this;
    return RefractionSheetStyle(
      scrimColor: scrimColor ?? other.scrimColor,
      background: background ?? other.background,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      radius: radius ?? other.radius,
      shadow: shadow ?? other.shadow,
      width: width ?? other.width,
      height: height ?? other.height,
      padding: padding ?? other.padding,
      handleColor: handleColor ?? other.handleColor,
      titleStyle: other.titleStyle?.merge(titleStyle) ?? titleStyle,
      descriptionStyle:
          other.descriptionStyle?.merge(descriptionStyle) ?? descriptionStyle,
      contentStyle: other.contentStyle?.merge(contentStyle) ?? contentStyle,
    );
  }
}

/// Static helper for a panel that slides in from an edge of the screen.
///
/// ```dart
/// RefractionSheet.show<void>(
///   context: context,
///   side: RefractionSheetSide.right,
///   title: const Text('Filters'),
///   content: const FilterForm(),
/// );
/// ```
class RefractionSheet {
  /// Slides a sheet in over the current route. It closes on a press outside,
  /// when [barrierDismissible], and when it is dragged back to its edge.
  ///
  /// [width] and [height] win over those of [style], the look of this one
  /// sheet, which wins over the theme's own [RefractionSheetStyle].
  static Future<T?> show<T>({
    required BuildContext context,
    required Widget content,
    Widget? title,
    Widget? description,
    List<Widget>? actions,
    RefractionSheetSide side = RefractionSheetSide.right,
    bool barrierDismissible = true,
    double? width,
    double? height,
    bool showDragHandle = false,
    RefractionSheetStyle? style,
  }) {
    final resolved = RefractionComponentStyle.resolve(context, style);
    final data = RefractionTheme.of(context).data;
    final alignment = switch (side) {
      RefractionSheetSide.left => Alignment.centerLeft,
      RefractionSheetSide.right => Alignment.centerRight,
      RefractionSheetSide.top => Alignment.topCenter,
      RefractionSheetSide.bottom => Alignment.bottomCenter,
    };

    return showOverlaySurface<T>(
      context: context,
      scrimColor: resolved?.scrimColor,
      barrierDismissible: barrierDismissible,
      // It travels further than a dialog does.
      motionScale: 1.5,
      transition: (animation, child) => SlideTransition(
        position: animation
            .drive(CurveTween(curve: data.motionCurve))
            .drive(
              Tween(begin: Offset(alignment.x, alignment.y), end: Offset.zero),
            ),
        child: child,
      ),
      builder: (context) => Padding(
        // Clear of the on-screen keyboard.
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Align(
          alignment: alignment,
          child: _DraggableSheet(
            side: side,
            onDismiss: () => Navigator.of(context).pop(),
            child: _SheetPanel(
              side: side,
              style: resolved,
              width: width,
              height: height,
              showDragHandle: showDragHandle,
              title: title,
              description: description,
              content: content,
              actions: actions,
            ),
          ),
        ),
      ),
    );
  }
}

class _SheetPanel extends StatelessWidget {
  const _SheetPanel({
    required this.side,
    required this.style,
    required this.width,
    required this.height,
    required this.showDragHandle,
    required this.title,
    required this.description,
    required this.content,
    required this.actions,
  });

  final RefractionSheetSide side;
  final RefractionSheetStyle? style;
  final double? width;
  final double? height;
  final bool showDragHandle;
  final Widget? title;
  final Widget? description;
  final Widget content;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final screen = MediaQuery.sizeOf(context);
    final left = side == RefractionSheetSide.left;
    final right = side == RefractionSheetSide.right;
    final top = side == RefractionSheetSide.top;
    final bottom = side == RefractionSheetSide.bottom;
    final beside = left || right;

    final fill = style?.background ?? colors.popover;
    final shadow = style?.shadow ?? theme.elevationLg;
    final corner = Radius.circular(
      style?.radius ?? (beside ? 0 : theme.radiusSheet),
    );
    final radius = BorderRadius.only(
      topLeft: right || bottom ? corner : Radius.zero,
      topRight: left || bottom ? corner : Radius.zero,
      bottomLeft: right || top ? corner : Radius.zero,
      bottomRight: left || top ? corner : Radius.zero,
    );
    final outline = style?.borderWidth ?? theme.borderWidth;
    final line = outline == 0
        ? BorderSide.none
        : BorderSide(
            color: style?.borderColor ?? colors.border,
            width: outline,
          );
    // Round corners carry the line around to the sides.
    final around = corner == Radius.zero ? BorderSide.none : line;

    final room = style?.padding ?? EdgeInsets.all(theme.spacingXl);
    final heading = title != null || description != null;
    final footer = actions?.isNotEmpty ?? false;

    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: radius, boxShadow: shadow),
      child: Material(
        color: fill,
        surfaceTintColor: Colors.transparent,
        // A theme without shadows of its own still lifts a sheet.
        elevation: shadow == null ? 16 : 0,
        shape: RoundedRectangleBorder(borderRadius: radius),
        clipBehavior: Clip.antiAlias,
        child: Container(
          // A narrow screen keeps a strip of the page to press on.
          width:
              width ??
              (beside
                  ? math.min(style?.width ?? 384, screen.width * 0.85)
                  : double.infinity),
          height:
              height ??
              (beside ? double.infinity : style?.height ?? screen.height * 0.4),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: radius,
            border: Border(
              left: right ? line : (left ? BorderSide.none : around),
              right: left ? line : (right ? BorderSide.none : around),
              top: bottom ? line : (top ? BorderSide.none : around),
              bottom: top ? line : (bottom ? BorderSide.none : around),
            ),
          ),
          // Clear of a notch or a home bar on the edges that it touches.
          child: SafeArea(
            left: !right,
            right: !left,
            top: !bottom,
            bottom: !top,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showDragHandle)
                  Padding(
                    padding: EdgeInsets.only(top: theme.spacingMd),
                    child: Center(
                      child: Container(
                        width: 32,
                        height: 4,
                        decoration: BoxDecoration(
                          color:
                              style?.handleColor ??
                              colors.mutedForeground.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(theme.radiusPill),
                        ),
                      ),
                    ),
                  ),
                if (heading)
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      room.left,
                      showDragHandle ? theme.spacingLg : room.top,
                      room.right,
                      0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: theme.spacingXs,
                      children: [
                        if (title case final title?)
                          Semantics(
                            namesRoute:
                                defaultTargetPlatform != TargetPlatform.iOS,
                            container: true,
                            child: DefaultTextStyle(
                              style: type.title
                                  .copyWith(color: colors.foreground)
                                  .merge(style?.titleStyle),
                              child: title,
                            ),
                          ),
                        if (description case final description?)
                          DefaultTextStyle(
                            style: type.body
                                .copyWith(color: colors.mutedForeground)
                                .merge(style?.descriptionStyle),
                            child: description,
                          ),
                      ],
                    ),
                  ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      room.left,
                      heading || showDragHandle ? theme.spacingLg : room.top,
                      room.right,
                      footer ? theme.spacingSm : room.bottom,
                    ),
                    child: DefaultTextStyle(
                      style: type.body
                          .copyWith(color: colors.foreground)
                          .merge(style?.contentStyle),
                      child: content,
                    ),
                  ),
                ),
                if (footer)
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      room.left,
                      theme.spacingLg,
                      room.right,
                      room.bottom,
                    ),
                    child: SurfaceActions(children: actions!),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DraggableSheet extends StatefulWidget {
  final RefractionSheetSide side;
  final VoidCallback onDismiss;
  final Widget child;

  const _DraggableSheet({
    required this.side,
    required this.onDismiss,
    required this.child,
  });

  @override
  State<_DraggableSheet> createState() => _DraggableSheetState();
}

class _DraggableSheetState extends State<_DraggableSheet>
    with SingleTickerProviderStateMixin {
  /// How far the sheet was dragged towards its edge.
  late final AnimationController _drag = AnimationController.unbounded(
    vsync: this,
    value: 0,
  );

  bool get _beside =>
      widget.side == RefractionSheetSide.left ||
      widget.side == RefractionSheetSide.right;

  /// Which way the edge lies.
  double get _towardsEdge => switch (widget.side) {
    RefractionSheetSide.left || RefractionSheetSide.top => -1,
    RefractionSheetSide.right || RefractionSheetSide.bottom => 1,
  };

  @override
  void dispose() {
    _drag.dispose();
    super.dispose();
  }

  void _update(DragUpdateDetails details) {
    // It never leaves its edge.
    _drag.value = math.max(
      0,
      _drag.value + details.primaryDelta! * _towardsEdge,
    );
  }

  void _end(DragEndDetails details) {
    final size = context.size!;
    final far = _drag.value > (_beside ? size.width : size.height) * 0.3;
    if (far || details.primaryVelocity! * _towardsEdge > 500) {
      widget.onDismiss();
    } else if (MediaQuery.disableAnimationsOf(context)) {
      _drag.value = 0;
    } else {
      final theme = context.refractionTheme;
      _drag.animateTo(
        0,
        duration: theme.motionDuration,
        curve: theme.motionCurve,
      );
    }
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onHorizontalDragUpdate: _beside ? _update : null,
    onHorizontalDragEnd: _beside ? _end : null,
    onVerticalDragUpdate: _beside ? null : _update,
    onVerticalDragEnd: _beside ? null : _end,
    child: AnimatedBuilder(
      animation: _drag,
      builder: (context, child) => Transform.translate(
        offset: _beside
            ? Offset(_drag.value * _towardsEdge, 0)
            : Offset(0, _drag.value * _towardsEdge),
        child: child,
      ),
      child: widget.child,
    ),
  );
}
