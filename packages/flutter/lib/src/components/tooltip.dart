import 'package:flutter/material.dart';

import '../internal/place_beside.dart';
import '../internal/tooltip_host.dart';
import '../internal/tooltip_look.dart';
import '../theme/refraction_component_style.dart';
import 'placement.dart';

/// The look of a [RefractionTooltip], down to the pixel. What a field leaves
/// out comes from the theme's tokens.
class RefractionTooltipStyle
    extends RefractionComponentStyle<RefractionTooltipStyle> {
  /// The fill.
  final Color? background;

  /// The text and the icons.
  final Color? foreground;

  /// The outline, once it has a [borderWidth].
  final Color? borderColor;

  /// The width of the outline. By default there is none.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The shadows under it.
  final List<BoxShadow>? shadow;

  /// The room around the text.
  final EdgeInsetsGeometry? padding;

  /// The most it is wide, its [padding] included, before the text goes on in
  /// the next line.
  final double? maxWidth;

  /// The text, on top of the theme's caption text.
  final TextStyle? textStyle;

  /// From the middle of the child to the tooltip above or below it, in place of
  /// a gap from its edge.
  final double? verticalOffset;

  /// Creates a style. Everything is optional.
  const RefractionTooltipStyle({
    this.background,
    this.foreground,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.padding,
    this.maxWidth,
    this.textStyle,
    this.verticalOffset,
  });

  @override
  RefractionTooltipStyle merge(RefractionTooltipStyle? other) {
    if (other == null) return this;
    return RefractionTooltipStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      maxWidth: maxWidth ?? other.maxWidth,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      verticalOffset: verticalOffset ?? other.verticalOffset,
    );
  }
}

/// A short hover/long-press hint anchored to a child widget.
///
/// `RefractionTooltip` is the Flutter sibling of the `RefractionTooltip`
/// component from the React and Astro Refraction UI packages
/// (a shadcn-equivalent pattern). It wraps Flutter's built-in [Tooltip]
/// but swaps in [RefractionColors.primary] and
/// [RefractionColors.primaryForeground] for the visual treatment so it matches
/// the rest of the design system.
///
/// Tooltips show under a mouse, on a long press, and while the keyboard's focus
/// is on [child]. Escape hides them.
/// They are best used for short hints (a few words). For richer content
/// reach for [RefractionPopover].
///
/// ```dart
/// RefractionTooltip(
///   message: const Text('Copy to clipboard'),
///   child: IconButton(
///     icon: const Icon(Icons.copy),
///     onPressed: () {/* ... */},
///   ),
/// );
/// ```
class RefractionTooltip extends StatelessWidget {
  /// The hint shown when the tooltip is visible.
  ///
  /// Any widget is accepted — typically a [Text] but rich content such as
  /// a [Row] of icon + label also works.
  final Widget message;

  /// The widget the tooltip is attached to.
  final Widget child;

  /// The side of [child] it shows on, where there is room.
  final RefractionPlacement placement;

  /// The gap to [child].
  final double sideOffset;

  /// Whether Escape hides it, for a reader whose view it covers.
  final bool closeOnEscape;

  /// How long the pointer or the focus rests on [child] before it shows.
  ///
  /// Defaults to 300 ms.
  final Duration waitDuration;

  /// The look of this one tooltip, before the theme's own tooltip style.
  final RefractionTooltipStyle? style;

  /// Creates a tooltip that displays [message] beside [child].
  const RefractionTooltip({
    super.key,
    required this.message,
    required this.child,
    this.waitDuration = const Duration(milliseconds: 300),
    this.placement = RefractionPlacement.top,
    this.sideOffset = 6,
    this.closeOnEscape = true,
    this.style,
  });

  /// What a screen reader says, which hears nothing of a widget in a tooltip.
  String? get _spoken => switch (message) {
    Text(:final data, :final textSpan) => data ?? textSpan?.toPlainText(),
    _ => null,
  };

  /// Beside [child], or as far from its middle as the style says.
  Offset _place(TooltipPositionContext position, TooltipLook look) {
    final fromMiddle = look.verticalOffset;
    final size = fromMiddle == null
        ? position.targetSize
        : Size(position.targetSize.width, fromMiddle * 2);
    return placeBeside(
      trigger: Rect.fromCenter(
        center: position.target,
        width: size.width,
        height: size.height,
      ),
      size: position.tooltipSize,
      window: (Offset.zero & position.overlaySize).deflate(windowMargin),
      side: placement,
      gap: fromMiddle == null ? sideOffset : 0,
    ).at;
  }

  @override
  Widget build(BuildContext context) {
    final look = TooltipLook.of(context, style);

    return Semantics(
      tooltip: _spoken,
      child: TooltipHost(
        look: look,
        // The line that the message stands in is no higher than its own.
        textStyle: look.textStyle.copyWith(height: 1),
        richMessage: WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          // The tooltip already makes the span larger with the text of the
          // device.
          child: MediaQuery.withNoTextScaling(
            child: IconTheme.merge(
              data: IconThemeData(color: look.foreground),
              child: DefaultTextStyle.merge(
                style: look.textStyle,
                child: message,
              ),
            ),
          ),
        ),
        waitDuration: waitDuration,
        focusDelay: waitDuration,
        closeOnEscape: closeOnEscape,
        position: (position) => _place(position, look),
        child: child,
      ),
    );
  }
}
