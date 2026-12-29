import 'package:flutter/material.dart';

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

  /// How long it takes to appear. 150 ms where nothing says otherwise.
  final Duration? duration;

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
    this.duration,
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
      duration: duration ?? other.duration,
    );
  }
}

/// A short hover/long-press hint anchored to a child widget.
///
/// `RefractionTooltip` is the Flutter sibling of the `RefractionTooltip`
/// component from the React and Astro Refraction UI packages
/// (a shadcn-equivalent pattern). It is drawn with [RefractionColors.primary]
/// and [RefractionColors.primaryForeground], so it matches the rest of the
/// design system.
///
/// Tooltips show under a mouse, on a long press, and while the keyboard's focus
/// is on [child]. A press on [child] hides them, and so does Escape, which goes
/// on to a dialog or menu around it.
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

  /// How long the pointer rests on [child] before it shows. The keyboard's
  /// focus shows it at once.
  ///
  /// Defaults to 300 ms.
  final Duration waitDuration;

  /// The look of this one tooltip, before the theme's own tooltip style.
  final RefractionTooltipStyle? style;

  /// Whether it shows, for an app that decides that itself: what the reader
  /// does is only reported to [onOpenChanged]. Left out, the tooltip opens and
  /// closes on its own.
  final bool? open;

  /// Whether a tooltip that decides for itself shows from the start.
  final bool defaultOpen;

  /// Called when the pointer, the keyboard or a press asks to show or hide it.
  final ValueChanged<bool>? onOpenChanged;

  /// Creates a tooltip that displays [message] beside [child].
  const RefractionTooltip({
    super.key,
    required this.message,
    required this.child,
    this.waitDuration = const Duration(milliseconds: 300),
    this.placement = RefractionPlacement.top,
    this.sideOffset = TooltipLook.gap,
    this.closeOnEscape = true,
    this.style,
    this.open,
    this.defaultOpen = false,
    this.onOpenChanged,
  });

  /// What a screen reader says, which hears nothing of a widget in a tooltip.
  String? get _spoken => switch (message) {
    Text(:final data, :final textSpan) => data ?? textSpan?.toPlainText(),
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final look = TooltipLook.of(context, style);
    final spoken = _spoken;

    return Semantics(
      tooltip: spoken,
      child: TooltipHost(
        look: look,
        content: IconTheme.merge(
          data: IconThemeData(color: look.foreground),
          child: message,
        ),
        textStyle: look.textStyle,
        // Its words are said with the child already. What has none is read
        // where it stands.
        said: spoken != null,
        side: placement,
        gap: sideOffset,
        waitDuration: waitDuration,
        closeOnEscape: closeOnEscape,
        open: open,
        defaultOpen: defaultOpen,
        onOpenChanged: onOpenChanged,
        child: child,
      ),
    );
  }
}
