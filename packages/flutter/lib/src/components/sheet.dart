import 'dart:math' as math;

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

  /// Its text.
  final Color? foreground;

  /// The line between the sheet and the page.
  final Color? borderColor;

  /// That line's width.
  final double? borderWidth;

  /// The two corners that lie over the page. A sheet at the left or right has
  /// square ones unless this or [radiusSide] is set.
  final double? radius;

  /// Those corners of a sheet at the left or right alone.
  final double? radiusSide;

  /// The shadows under the sheet.
  final List<BoxShadow>? shadow;

  /// How wide a sheet at the left or right is.
  final double? width;

  /// How high a sheet at the top or bottom is, in place of as high as what is
  /// in it.
  final double? height;

  /// The room inside the sheet.
  final EdgeInsets? padding;

  /// The bar that says that the sheet can be dragged.
  final Color? handleColor;

  /// The title, on top of the theme's title text.
  final TextStyle? titleStyle;

  /// The description, on top of the theme's body text.
  final TextStyle? descriptionStyle;

  /// The text of the content, on top of the text of a page: the theme's body
  /// text a step up, 16 where that is 14.
  final TextStyle? contentStyle;

  /// The room between the title and the description.
  final double? titleGap;

  /// The room between the heading, the content and the actions.
  final double? gap;

  /// The room between the actions.
  final double? footerGap;

  /// How long it takes to slide in.
  final Duration? duration;

  /// Creates a style. Everything is optional.
  const RefractionSheetStyle({
    this.scrimColor,
    this.background,
    this.foreground,
    this.borderColor,
    this.borderWidth,
    this.radius,
    this.radiusSide,
    this.shadow,
    this.width,
    this.height,
    this.padding,
    this.handleColor,
    this.titleStyle,
    this.descriptionStyle,
    this.contentStyle,
    this.titleGap,
    this.gap,
    this.footerGap,
    this.duration,
  });

  @override
  RefractionSheetStyle merge(RefractionSheetStyle? other) {
    if (other == null) return this;
    return RefractionSheetStyle(
      scrimColor: scrimColor ?? other.scrimColor,
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      radius: radius ?? other.radius,
      radiusSide: radiusSide ?? other.radiusSide,
      shadow: shadow ?? other.shadow,
      width: width ?? other.width,
      height: height ?? other.height,
      padding: padding ?? other.padding,
      handleColor: handleColor ?? other.handleColor,
      titleStyle: other.titleStyle?.merge(titleStyle) ?? titleStyle,
      descriptionStyle:
          other.descriptionStyle?.merge(descriptionStyle) ?? descriptionStyle,
      contentStyle: other.contentStyle?.merge(contentStyle) ?? contentStyle,
      titleGap: titleGap ?? other.titleGap,
      gap: gap ?? other.gap,
      footerGap: footerGap ?? other.footerGap,
      duration: duration ?? other.duration,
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
  /// when [barrierDismissible], on Escape, unless [closeOnEscape] is false, and
  /// when its handle, shown with [showDragHandle], is dragged back to its edge.
  ///
  /// One at the top or bottom is as high as what is in it, up to a strip short
  /// of the whole screen. The [actions] follow the [content]; where there is
  /// more of it than room, it scrolls between the heading and the actions. In
  /// a window less than 640 wide the actions are one above the other, with the
  /// last one, which is the main one, on top.
  ///
  /// Without [withOverlay] no shade is drawn over the page, and a press beside
  /// the sheet goes to the page and leaves the sheet open, whatever
  /// [barrierDismissible] says.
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
    bool? closeOnEscape,
    double? width,
    double? height,
    bool showDragHandle = false,
    RefractionSheetStyle? style,
    bool withOverlay = true,
  }) {
    final resolved = RefractionComponentStyle.resolve(context, style);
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
      closeOnEscape: closeOnEscape,
      duration: resolved?.duration,
      // It travels further than a dialog does.
      motionScale: 2,
      shade: withOverlay,
      transition: (animation, child) => SlideTransition(
        position: animation
            .drive(CurveTween(curve: overlayEaseOut))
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
            builder: (context, draggedBy) => _SheetPanel(
              side: side,
              style: resolved,
              width: width,
              height: height,
              showDragHandle: showDragHandle,
              draggedBy: draggedBy,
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

/// How far the body scrolls into the room around it, so that a focus ring at
/// its edge is not cut off, as far as the web's.
const _reach = 4.0;

class _SheetPanel extends StatelessWidget {
  const _SheetPanel({
    required this.side,
    required this.style,
    required this.width,
    required this.height,
    required this.showDragHandle,
    required this.draggedBy,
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

  /// Makes a part drag the sheet.
  final Widget Function(Widget handle) draggedBy;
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
    final shadow = style?.shadow ?? theme.dialogShadow;
    final corner = Radius.circular(
      (beside ? style?.radiusSide : null) ??
          style?.radius ??
          (beside ? 0 : theme.radiusSheet),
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
    final room = style?.padding ?? EdgeInsets.all(theme.cardPadding);
    final heading = title != null || description != null;
    final footer = actions?.isNotEmpty ?? false;
    final gap = style?.gap ?? 20;
    final foreground = style?.foreground ?? colors.popoverForeground;
    final fixedHeight = height ?? (beside ? null : style?.height);
    // The bar is on the free edge, and takes the place of the room there.
    final above = showDragHandle && !top ? theme.spacingLg : room.top;
    final below = showDragHandle && top ? theme.spacingLg : room.bottom;
    final handle = draggedBy(
      MouseRegion(
        cursor: SystemMouseCursors.grab,
        child: Padding(
          padding: EdgeInsets.only(
            top: top ? 0 : theme.spacingMd,
            bottom: top ? theme.spacingMd : 0,
          ),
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
      ),
    );
    final body = SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        room.left,
        heading ? _reach : above,
        room.right,
        footer ? _reach : below,
      ),
      child: DefaultTextStyle(
        // The text of a page, a step above the body text of a control.
        style: type.body
            .apply(fontSizeFactor: 8 / 7)
            .copyWith(color: foreground)
            .merge(style?.contentStyle),
        child: content,
      ),
    );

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
          height: fixedHeight ?? (beside ? double.infinity : null),
          constraints: beside || fixedHeight != null
              ? null
              : BoxConstraints(maxHeight: math.max(0, screen.height - 64)),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: radius,
            border: Border(
              left: right ? line : BorderSide.none,
              right: left ? line : BorderSide.none,
              top: bottom ? line : BorderSide.none,
              bottom: top ? line : BorderSide.none,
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
                if (showDragHandle && !top) handle,
                if (heading)
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      room.left,
                      above,
                      room.right,
                      math.max(0, gap - _reach),
                    ),
                    child: SurfaceHeading(
                      title: title,
                      description: description,
                      foreground: foreground,
                      titleStyle: style?.titleStyle,
                      descriptionStyle: style?.descriptionStyle,
                      gap: style?.titleGap,
                      balanced: true,
                    ),
                  ),
                Flexible(child: body),
                if (footer)
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      room.left,
                      math.max(0, gap - _reach),
                      room.right,
                      below,
                    ),
                    child: SurfaceActions(
                      gap: style?.footerGap,
                      children: actions!,
                    ),
                  ),
                if (showDragHandle && top) handle,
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

  /// Builds the sheet, in which what is given to the second argument drags it.
  final Widget Function(
    BuildContext context,
    Widget Function(Widget handle) draggedBy,
  )
  builder;

  const _DraggableSheet({
    required this.side,
    required this.onDismiss,
    required this.builder,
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
    // The sheet's own size: this state's context is around it.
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

  /// Only the handle drags, so that a finger on the rest of the sheet still
  /// scrolls it and a mouse still selects its text.
  Widget _draggedBy(Widget handle) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    onHorizontalDragUpdate: _beside ? _update : null,
    onHorizontalDragEnd: _beside ? _end : null,
    onVerticalDragUpdate: _beside ? null : _update,
    onVerticalDragEnd: _beside ? null : _end,
    child: handle,
  );

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _drag,
    builder: (context, child) => Transform.translate(
      offset: _beside
          ? Offset(_drag.value * _towardsEdge, 0)
          : Offset(0, _drag.value * _towardsEdge),
      child: child,
    ),
    child: widget.builder(context, _draggedBy),
  );
}
