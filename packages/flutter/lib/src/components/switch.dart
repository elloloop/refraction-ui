import 'package:flutter/material.dart';
import '../internal/choice_area.dart';
import '../internal/focus_ring.dart';
import '../internal/touch_area.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'field.dart';

/// The look of a [RefractionSwitch], down to the pixel. What a field leaves
/// out comes from the theme's tokens.
class RefractionSwitchStyle
    extends RefractionComponentStyle<RefractionSwitchStyle> {
  /// The track while the switch is off.
  final Color? trackColor;

  /// The track under the pointer while the switch is off. Defaults to
  /// [trackColor].
  final Color? hoverTrackColor;

  /// The track while the switch is on.
  final Color? checkedTrackColor;

  /// The track under the pointer while the switch is on. Defaults to
  /// [checkedTrackColor].
  final Color? hoverCheckedTrackColor;

  /// The thumb.
  final Color? thumbColor;

  /// The thumb while the switch is on. Defaults to [thumbColor], and without
  /// that to the theme's color for what lies on the track.
  final Color? checkedThumbColor;

  /// The shadows under the thumb.
  final List<BoxShadow>? thumbShadow;

  /// The ring around the switch that has the keyboard's focus.
  final Color? focusRingColor;

  /// The corners of the track. Those of the thumb follow them.
  final BorderRadius? borderRadius;

  /// The width of the track.
  final double? width;

  /// The height of the track. The thumb fills it but for the [gap].
  final double? height;

  /// The room between the thumb and the edge of the track.
  final double? gap;

  /// Creates a style. Everything is optional.
  const RefractionSwitchStyle({
    this.trackColor,
    this.hoverTrackColor,
    this.checkedTrackColor,
    this.hoverCheckedTrackColor,
    this.thumbColor,
    this.checkedThumbColor,
    this.thumbShadow,
    this.focusRingColor,
    this.borderRadius,
    this.width,
    this.height,
    this.gap,
  });

  @override
  RefractionSwitchStyle merge(RefractionSwitchStyle? other) {
    if (other == null) return this;
    return RefractionSwitchStyle(
      trackColor: trackColor ?? other.trackColor,
      hoverTrackColor: hoverTrackColor ?? trackColor ?? other.hoverTrackColor,
      checkedTrackColor: checkedTrackColor ?? other.checkedTrackColor,
      hoverCheckedTrackColor:
          hoverCheckedTrackColor ??
          checkedTrackColor ??
          other.hoverCheckedTrackColor,
      thumbColor: thumbColor ?? other.thumbColor,
      checkedThumbColor:
          checkedThumbColor ?? thumbColor ?? other.checkedThumbColor,
      thumbShadow: thumbShadow ?? other.thumbShadow,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      borderRadius: borderRadius ?? other.borderRadius,
      width: width ?? other.width,
      height: height ?? other.height,
      gap: gap ?? other.gap,
    );
  }
}

/// A compact two-state toggle, themed with [RefractionTheme].
///
/// `RefractionSwitch` is the Flutter analogue of the `RefractionSwitch`
/// component from the React and Astro Refraction UI packages
/// (a shadcn-equivalent pattern). The track is a quiet
/// [RefractionColors.mutedForeground] while it is off and
/// [RefractionColors.primary] while it is on; the thumb slides to the end the
/// text runs to.
///
/// Use it for instant boolean toggles such as feature flags or
/// notification preferences.
///
/// ```dart
/// bool wifi = true;
/// RefractionSwitch(
///   value: wifi,
///   onChanged: (next) => setState(() => wifi = next),
/// );
/// ```
class RefractionSwitch extends StatelessWidget {
  /// Whether the switch is currently in the on state.
  final bool value;

  /// Called with the new boolean when the user toggles the switch.
  ///
  /// Set to `null` (or set [disabled] to `true`) to render as read-only.
  final ValueChanged<bool>? onChanged;

  /// When `true`, the switch is rendered with reduced opacity, the cursor
  /// changes to a forbidden symbol on web/desktop, and taps are ignored.
  final bool disabled;

  /// The look of this one switch, before the theme's own switch style.
  final RefractionSwitchStyle? style;

  /// Creates a switch bound to [value].
  const RefractionSwitch({
    super.key,
    required this.value,
    this.onChanged,
    this.disabled = false,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final look = RefractionComponentStyle.resolve(context, style);
    final onChanged = this.onChanged;

    return TouchArea(
      child: RefractionFieldControl(
        child: Semantics(
          toggled: value,
          enabled: !disabled,
          child: ChoiceArea(
            disabled: disabled,
            onPressed: onChanged == null ? null : () => onChanged(!value),
            builder: (context, hovered, focused) => Opacity(
              opacity: disabled ? data.disabledOpacity : 1,
              child: _track(context, look, hovered: hovered, focused: focused),
            ),
          ),
        ),
      ),
    );
  }

  Widget _track(
    BuildContext context,
    RefractionSwitchStyle? look, {
    required bool hovered,
    required bool focused,
  }) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final radius = look?.borderRadius ?? BorderRadius.circular(data.radiusPill);
    final gap = look?.gap ?? 2;
    final thumbColor = value
        ? look?.checkedThumbColor ??
              look?.thumbColor ??
              colors.primaryForeground
        : look?.thumbColor ?? colors.background;

    // Strong enough to be seen as a switch while it is off: 3:1 against the
    // page in every theme.
    final off = hovered
        ? look?.hoverTrackColor ??
              look?.trackColor ??
              colors.mutedForeground.withValues(alpha: 0.9)
        : look?.trackColor ?? colors.mutedForeground.withValues(alpha: 0.8);
    final on = hovered
        ? look?.hoverCheckedTrackColor ??
              look?.checkedTrackColor ??
              colors.primary.withValues(alpha: 0.9)
        : look?.checkedTrackColor ?? colors.primary;

    return AnimatedContainer(
      duration: motionOf(context),
      curve: data.motionCurve,
      width: look?.width ?? 36,
      height: look?.height ?? 20,
      padding: EdgeInsets.all(gap),
      decoration: BoxDecoration(color: value ? on : off, borderRadius: radius),
      foregroundDecoration: focusRing(
        shown: focused,
        color: look?.focusRingColor ?? colors.ring,
        width: data.focusRingWidth,
        borderRadius: radius,
      ),
      child: AnimatedAlign(
        duration: motionOf(context),
        curve: data.motionCurve,
        alignment: value
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: AspectRatio(
          aspectRatio: 1,
          child: TweenAnimationBuilder<Color?>(
            duration: motionOf(context),
            curve: data.motionCurve,
            tween: ColorTween(end: thumbColor),
            builder: (context, color, _) => DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: radius - BorderRadius.circular(gap),
                boxShadow: look?.thumbShadow ?? data.elevationSm,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
