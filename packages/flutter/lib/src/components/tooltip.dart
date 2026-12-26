import 'package:flutter/material.dart';
import '../internal/tooltip_look.dart';
import '../theme/refraction_component_style.dart';

/// The look of a [RefractionTooltip], down to the pixel. What a field leaves
/// out comes from the theme's tokens.
class RefractionTooltipStyle
    extends RefractionComponentStyle<RefractionTooltipStyle> {
  /// The fill.
  final Color? background;

  /// The outline.
  final Color? borderColor;

  /// The width of the outline.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The shadows under it.
  final List<BoxShadow>? shadow;

  /// The room around the text.
  final EdgeInsetsGeometry? padding;

  /// The most it is wide before the text goes on in the next line.
  final double? maxWidth;

  /// The text, on top of the theme's caption text.
  final TextStyle? textStyle;

  /// From the middle of the child to the tooltip.
  final double? verticalOffset;

  /// Creates a style. Everything is optional.
  const RefractionTooltipStyle({
    this.background,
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
/// but swaps in [RefractionColors.popover], [RefractionColors.popoverForeground]
/// and [RefractionColors.border] for the visual treatment so it matches
/// the rest of the design system.
///
/// Tooltips fire on hover for mouse pointers and on long-press for touch.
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

  /// How long the pointer must hover before the tooltip is shown.
  ///
  /// Defaults to 300 ms.
  final Duration waitDuration;

  /// The look of this one tooltip, before the theme's own tooltip style.
  final RefractionTooltipStyle? style;

  /// Creates a tooltip that displays [message] above [child].
  const RefractionTooltip({
    super.key,
    required this.message,
    required this.child,
    this.waitDuration = const Duration(milliseconds: 300),
    this.style,
  });

  /// What a screen reader says, which hears nothing of a widget in a tooltip.
  String? get _spoken => switch (message) {
    Text(:final data, :final textSpan) => data ?? textSpan?.toPlainText(),
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final look = TooltipLook.of(context, style);

    return Semantics(
      tooltip: _spoken,
      child: Tooltip(
        excludeFromSemantics: true,
        richMessage: WidgetSpan(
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
        constraints: look.constraints,
        decoration: look.decoration,
        padding: look.padding,
        preferBelow: false,
        verticalOffset: look.verticalOffset,
        child: child,
      ),
    );
  }
}
