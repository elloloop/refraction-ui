import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../internal/key_display.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of a [RefractionKeyboardShortcut], down to the pixel. What a field
/// leaves out comes from the theme's tokens.
class RefractionKeyboardShortcutStyle
    extends RefractionComponentStyle<RefractionKeyboardShortcutStyle> {
  /// The fill of a badge.
  final Color? background;

  /// The keys.
  final Color? foreground;

  /// The outline of a badge.
  final Color? borderColor;

  /// The outline's width of a badge. `0` draws none.
  final double? borderWidth;

  /// The corners of a badge.
  final BorderRadius? borderRadius;

  /// The height of a badge, and its least width.
  final double? height;

  /// The room around the keys in a badge.
  final EdgeInsetsGeometry? padding;

  /// The room between a key and the plus sign beside it.
  final double? gap;

  /// The keys, on top of the theme's caption. Their color is [foreground].
  final TextStyle? textStyle;

  /// The plus sign between two keys.
  final Color? separatorColor;

  /// Creates a style. Everything is optional.
  const RefractionKeyboardShortcutStyle({
    this.background,
    this.foreground,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.height,
    this.padding,
    this.gap,
    this.textStyle,
    this.separatorColor,
  });

  @override
  RefractionKeyboardShortcutStyle merge(
    RefractionKeyboardShortcutStyle? other,
  ) {
    if (other == null) return this;
    return RefractionKeyboardShortcutStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      height: height ?? other.height,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      separatorColor: separatorColor ?? other.separatorColor,
    );
  }
}

/// A widget that visualizes a keyboard shortcut (e.g., "⌘K" or "Ctrl + P").
///
/// Use [RefractionKeyboardShortcut] in menus, tooltips, or command palettes
/// to provide visual hints for hotkeys. It automatically adjusts its appearance
/// based on the platform if [platformAware] is true: one badge with the signs
/// of all keys on Apple platforms, a badge for each key elsewhere.
class RefractionKeyboardShortcut extends StatelessWidget {
  /// The list of keys to display, e.g., `['Meta', 'K']` or `['Ctrl', 'Shift', 'P']`.
  final List<String> keys;

  /// Whether to use platform-aware symbols (e.g., Mac symbols like ⌘, ⇧ on Apple platforms).
  /// Defaults to true.
  final bool platformAware;

  /// Whether to force the display as macOS style, useful for testing or previews.
  final bool? forceMacDisplay;

  /// The look of this one shortcut, before the theme's own shortcut style.
  final RefractionKeyboardShortcutStyle? style;

  /// Creates the picture of a shortcut.
  const RefractionKeyboardShortcut({
    super.key,
    required this.keys,
    this.platformAware = true,
    this.forceMacDisplay,
    this.style,
  });

  bool _isApplePlatform() {
    if (forceMacDisplay != null) {
      return forceMacDisplay!;
    }
    return defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final useMacDisplay = platformAware && _isApplePlatform();
    final display = useMacDisplay ? appleKeyDisplay : otherKeyDisplay;
    final printed = [
      for (final key in keys)
        switch (display[key] ?? key) {
          final text when text.length == 1 => text.toUpperCase(),
          final text => text,
        },
    ];
    final text = data.resolvedTypography.caption
        .copyWith(
          fontWeight: FontWeight.w500,
          height: 1,
          leadingDistribution: TextLeadingDistribution.even,
        )
        .merge(style?.textStyle)
        .copyWith(color: style?.foreground ?? data.colors.mutedForeground);

    if (useMacDisplay) return _badge(context, printed.join(), text, style);

    return Container(
      padding: EdgeInsets.zero,
      child: Wrap(
        spacing: style?.gap ?? data.spacingXs,
        runSpacing: style?.gap ?? data.spacingXs,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.center,
        children: [
          for (final (index, key) in printed.indexed) ...[
            if (index > 0)
              Text(
                '+',
                style: text.copyWith(
                  color: style?.separatorColor ?? data.colors.mutedForeground,
                ),
              ),
            _badge(context, key, text, style),
          ],
        ],
      ),
    );
  }

  Widget _badge(
    BuildContext context,
    String keys,
    TextStyle text,
    RefractionKeyboardShortcutStyle? style,
  ) {
    final data = RefractionTheme.of(context).data;
    final height = style?.height ?? 20;
    // Without an outline the badge vanishes on a muted surface, so also a
    // theme that draws none has one here.
    final borderWidth = style?.borderWidth ?? math.max(1.0, data.borderWidth);
    return Container(
      constraints: BoxConstraints(minWidth: height, minHeight: height),
      padding: style?.padding ?? const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        color: style?.background ?? data.colors.muted,
        border: borderWidth > 0
            ? Border.all(
                color:
                    style?.borderColor ??
                    data.colors.mutedForeground.withValues(alpha: 0.25),
                width: borderWidth,
              )
            : null,
        borderRadius:
            style?.borderRadius ??
            // A round theme would make so small a box a pill.
            BorderRadius.circular(math.min(data.borderRadius / 2, 6)),
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Text(keys, style: text),
      ),
    );
  }
}
