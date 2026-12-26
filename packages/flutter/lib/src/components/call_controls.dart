import 'package:flutter/material.dart';
import '../internal/button_look.dart';
import '../internal/card_surface.dart';
import '../internal/pressable.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// Visual sizes for [RefractionCallControls] and [RefractionCallControlButton].
enum RefractionCallControlsSize {
  /// Small size control bar and buttons.
  sm,

  /// Medium (default) size control bar and buttons.
  md,
}

/// Visual/semantic tones for a [RefractionCallControlButton].
enum RefractionCallControlTone {
  /// Neutral muted appearance (standard inactive/toggled-off state).
  defaultTone,

  /// Primary/highlighted appearance (active/toggled-on state).
  active,

  /// Red/danger appearance (e.g. leave call or muted indicator).
  destructive,
}

/// The look of a [RefractionCallControls] bar. What a field leaves out comes
/// from the theme's tokens.
class RefractionCallControlsStyle
    extends RefractionComponentStyle<RefractionCallControlsStyle> {
  /// The fill. Defaults to [RefractionColors.card].
  final Color? background;

  /// The outline. Defaults to [RefractionColors.border].
  final Color? borderColor;

  /// The width of the outline.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The shadow. An empty list leaves the bar flat.
  final List<BoxShadow>? shadow;

  /// The room around the buttons.
  final EdgeInsetsGeometry? padding;

  /// The room between two buttons, and between two rows of them.
  final double? gap;

  /// Creates a style. Everything is optional.
  const RefractionCallControlsStyle({
    this.background,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.padding,
    this.gap,
  });

  @override
  RefractionCallControlsStyle merge(RefractionCallControlsStyle? other) {
    if (other == null) return this;
    return RefractionCallControlsStyle(
      background: background ?? other.background,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
    );
  }
}

/// The look of a [RefractionCallControlButton], also in a pre-call lobby. What
/// a field leaves out comes from the theme's tokens.
///
/// ```dart
/// RefractionCallControlButtonStyle(
///   borderRadius: BorderRadius.circular(12),
///   tones: const {
///     RefractionCallControlTone.active: RefractionCallControlButtonStyle(
///       background: Color(0xFF0B5FFF),
///     ),
///   },
/// )
/// ```
class RefractionCallControlButtonStyle
    extends RefractionComponentStyle<RefractionCallControlButtonStyle> {
  /// The fill.
  final Color? background;

  /// The fill under the pointer. Defaults to a shade of [background].
  final Color? hoverBackground;

  /// The icon, or the label of a button without one.
  final Color? foreground;

  /// The ring around a button that has the keyboard's focus.
  final Color? focusRingColor;

  /// The corners. Defaults to fully round.
  final BorderRadius? borderRadius;

  /// The height, and the width of a button with an icon.
  final double? size;

  /// The size of the icon.
  final double? iconSize;

  /// The label of a button without an icon.
  final TextStyle? textStyle;

  /// What differs for a tone.
  final Map<RefractionCallControlTone, RefractionCallControlButtonStyle> tones;

  /// What differs for a size.
  final Map<RefractionCallControlsSize, RefractionCallControlButtonStyle> sizes;

  /// Creates a style. Everything is optional.
  const RefractionCallControlButtonStyle({
    this.background,
    this.hoverBackground,
    this.foreground,
    this.focusRingColor,
    this.borderRadius,
    this.size,
    this.iconSize,
    this.textStyle,
    this.tones = const {},
    this.sizes = const {},
  });

  @override
  RefractionCallControlButtonStyle merge(
    RefractionCallControlButtonStyle? other,
  ) {
    if (other == null) return this;
    return RefractionCallControlButtonStyle(
      background: background ?? other.background,
      hoverBackground: hoverBackground ?? background ?? other.hoverBackground,
      foreground: foreground ?? other.foreground,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      borderRadius: borderRadius ?? other.borderRadius,
      size: size ?? other.size,
      iconSize: iconSize ?? other.iconSize,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      tones: tones.isEmpty ? other.tones : tones,
      sizes: sizes.isEmpty ? other.sizes : sizes,
    );
  }

  /// This style with what it says for [tone] and [size] on top.
  RefractionCallControlButtonStyle of(
    RefractionCallControlTone tone,
    RefractionCallControlsSize size,
  ) {
    final base = tones[tone]?.merge(this) ?? this;
    return sizes[size]?.merge(base) ?? base;
  }
}

/// A round meeting-control button for a call control toolbar.
///
/// It shows its [icon] and tells a screen reader its [label]. Without an icon
/// it shows the label itself, in a pill.
class RefractionCallControlButton extends StatelessWidget {
  /// What the button does. Screen readers say it, and a button without an
  /// [icon] shows it.
  final String label;

  /// Optional icon rendered inside the button.
  final Widget? icon;

  /// Visual/semantic tone of the button. Defaults to [RefractionCallControlTone.defaultTone].
  final RefractionCallControlTone tone;

  /// Whether this control is currently in a "pressed" / toggled-on state.
  final bool? pressed;

  /// Visual size of the button. Defaults to [RefractionCallControlsSize.md].
  final RefractionCallControlsSize size;

  /// Callback when the button is tapped. Without it the button is disabled.
  final VoidCallback? onPressed;

  /// The look of this one button. What it leaves out comes from the
  /// [RefractionCallControlButtonStyle] of the theme, and then from its tokens.
  final RefractionCallControlButtonStyle? style;

  /// Creates a [RefractionCallControlButton].
  const RefractionCallControlButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.tone = RefractionCallControlTone.defaultTone,
    this.pressed,
    this.size = RefractionCallControlsSize.md,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final themed = theme.componentStyle<RefractionCallControlButtonStyle>()?.of(
      tone,
      size,
    );
    final look = style?.of(tone, size).merge(themed) ?? themed;

    final small = size == RefractionCallControlsSize.sm;
    final height = look?.size ?? (small ? 36 : 44);
    final iconSize = look?.iconSize ?? (small ? 18 : 20);

    final (Color fill, Color fillHovered, Color ink) = switch (tone) {
      RefractionCallControlTone.defaultTone => (
        colors.muted,
        Color.alphaBlend(
          colors.foreground.withValues(alpha: 0.06),
          colors.muted,
        ),
        colors.foreground,
      ),
      RefractionCallControlTone.active => (
        colors.primary,
        colors.primary.withValues(alpha: 0.9),
        colors.primaryForeground,
      ),
      RefractionCallControlTone.destructive => (
        colors.destructive,
        colors.destructive.withValues(alpha: 0.9),
        colors.destructiveForeground,
      ),
    };
    final foreground = look?.foreground ?? ink;

    return Pressable(
      onPressed: onPressed,
      builder: (context, hovered, focused) => Semantics(
        label: label,
        selected: pressed,
        child: ExcludeSemantics(
          child: Opacity(
            opacity: onPressed == null ? theme.disabledOpacity : 1,
            child: ButtonBox(
              constraints: icon == null
                  ? BoxConstraints(minHeight: height, minWidth: height)
                  : BoxConstraints.tightFor(width: height, height: height),
              padding: icon == null
                  ? EdgeInsets.symmetric(
                      horizontal: small ? theme.spacingMd : theme.spacingLg,
                      vertical: theme.spacingXs,
                    )
                  : null,
              decoration: BoxDecoration(
                color: hovered
                    ? look?.hoverBackground ?? look?.background ?? fillHovered
                    : look?.background ?? fill,
                borderRadius:
                    look?.borderRadius ??
                    BorderRadius.circular(theme.radiusPill),
              ),
              focusRing: focused ? look?.focusRingColor ?? colors.ring : null,
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: icon == null
                    ? Text(
                        label,
                        textAlign: TextAlign.center,
                        style: type.body
                            .copyWith(fontWeight: type.label.fontWeight)
                            .merge(look?.textStyle)
                            .copyWith(color: foreground),
                      )
                    : IconTheme.merge(
                        data: IconThemeData(color: foreground, size: iconSize),
                        child: icon!,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A toolbar wrapper for a set of meeting-control buttons.
///
/// Children are typically [RefractionCallControlButton] widgets. Where they do
/// not fit beside each other they take a second row.
class RefractionCallControls extends StatelessWidget {
  /// Visual size of the toolbar (influences internal padding and gaps).
  /// Defaults to [RefractionCallControlsSize.md].
  final RefractionCallControlsSize size;

  /// The controls/buttons to display inside the toolbar.
  final List<Widget> children;

  /// The look of this one bar. What it leaves out comes from the
  /// [RefractionCallControlsStyle] of the theme, and then from its tokens.
  final RefractionCallControlsStyle? style;

  /// Creates a [RefractionCallControls] toolbar.
  const RefractionCallControls({
    super.key,
    this.size = RefractionCallControlsSize.md,
    required this.children,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final look = RefractionComponentStyle.resolve(context, style);
    final small = size == RefractionCallControlsSize.sm;
    final gap = look?.gap ?? (small ? 6 : theme.spacingSm);

    return Semantics(
      explicitChildNodes: true,
      container: true,
      child: Container(
        decoration: cardSurface(
          theme,
          background: look?.background,
          borderColor: look?.borderColor,
          borderWidth: look?.borderWidth,
          borderRadius: look?.borderRadius,
          shadow: look?.shadow,
        ),
        padding:
            look?.padding ??
            EdgeInsets.all(small ? theme.spacingSm : theme.spacingMd),
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: gap,
          runSpacing: gap,
          children: children,
        ),
      ),
    );
  }
}
