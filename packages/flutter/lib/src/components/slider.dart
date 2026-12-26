import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of a [RefractionSlider], down to the pixel. What a field leaves
/// out comes from the theme's tokens.
class RefractionSliderStyle
    extends RefractionComponentStyle<RefractionSliderStyle> {
  /// The part of the track before the thumb.
  final Color? activeTrackColor;

  /// The part of the track after the thumb.
  final Color? inactiveTrackColor;

  /// The height of the track.
  final double? trackHeight;

  /// The corners of the track.
  final Radius? trackRadius;

  /// The fill of the thumb.
  final Color? thumbColor;

  /// The outline of the thumb. Defaults to [activeTrackColor].
  final Color? thumbBorderColor;

  /// The width of the thumb's outline.
  final double? thumbBorderWidth;

  /// The width and height of the thumb.
  final double? thumbSize;

  /// The corners of the thumb.
  final Radius? thumbRadius;

  /// The shadows under the thumb.
  final List<BoxShadow>? thumbShadow;

  /// What spreads around the thumb under the pointer and while it is dragged.
  /// Defaults to a faint [activeTrackColor].
  final Color? haloColor;

  /// The ring around the thumb that has the keyboard's focus.
  final Color? focusRingColor;

  /// Creates a style. Everything is optional.
  const RefractionSliderStyle({
    this.activeTrackColor,
    this.inactiveTrackColor,
    this.trackHeight,
    this.trackRadius,
    this.thumbColor,
    this.thumbBorderColor,
    this.thumbBorderWidth,
    this.thumbSize,
    this.thumbRadius,
    this.thumbShadow,
    this.haloColor,
    this.focusRingColor,
  });

  @override
  RefractionSliderStyle merge(RefractionSliderStyle? other) {
    if (other == null) return this;
    return RefractionSliderStyle(
      activeTrackColor: activeTrackColor ?? other.activeTrackColor,
      inactiveTrackColor: inactiveTrackColor ?? other.inactiveTrackColor,
      trackHeight: trackHeight ?? other.trackHeight,
      trackRadius: trackRadius ?? other.trackRadius,
      thumbColor: thumbColor ?? other.thumbColor,
      thumbBorderColor:
          thumbBorderColor ?? activeTrackColor ?? other.thumbBorderColor,
      thumbBorderWidth: thumbBorderWidth ?? other.thumbBorderWidth,
      thumbSize: thumbSize ?? other.thumbSize,
      thumbRadius: thumbRadius ?? other.thumbRadius,
      thumbShadow: thumbShadow ?? other.thumbShadow,
      // Without its own, it goes with the track of the same style.
      haloColor:
          haloColor ?? (activeTrackColor == null ? other.haloColor : null),
      focusRingColor: focusRingColor ?? other.focusRingColor,
    );
  }
}

/// An interactive single-value slider styled with [RefractionTheme].
///
/// `RefractionSlider` mirrors the `RefractionSlider` component from the
/// React and Astro Refraction UI packages (a shadcn-equivalent
/// pattern). It is a thin wrapper around the Material [Slider], with its keys
/// and its gestures, that draws its own track and thumb from the theme.
///
/// The track runs from edge to edge of the slider, so it lines up with what is
/// above and below it.
///
/// ```dart
/// double volume = 0.5;
/// RefractionSlider(
///   value: volume,
///   onChanged: (v) => setState(() => volume = v),
/// );
/// ```
class RefractionSlider extends StatefulWidget {
  /// The currently selected value.
  ///
  /// Must lie within `[min, max]`.
  final double value;

  /// The minimum value the slider can take. Defaults to `0.0`.
  final double min;

  /// The maximum value the slider can take. Defaults to `1.0`.
  final double max;

  /// Called as the user drags the thumb.
  ///
  /// Set to `null` to disable interaction; the slider is then dimmed.
  final ValueChanged<double>? onChanged;

  /// Optional override for the filled (active) portion of the track.
  /// Defaults to [RefractionColors.primary].
  final Color? activeColor;

  /// Optional override for the unfilled (inactive) portion of the track.
  /// Defaults to a faint [RefractionColors.mutedForeground].
  final Color? inactiveColor;

  /// The look of this one slider, before the theme's own slider style.
  /// [activeColor] and [inactiveColor] come before it.
  final RefractionSliderStyle? style;

  /// Creates a slider bound to [value] within `[min, max]`.
  const RefractionSlider({
    super.key,
    required this.value,
    this.min = 0.0,
    this.max = 1.0,
    this.onChanged,
    this.activeColor,
    this.inactiveColor,
    this.style,
  });

  @override
  State<RefractionSlider> createState() => _RefractionSliderState();
}

class _RefractionSliderState extends State<RefractionSlider> {
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_onHighlightMode);
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_onHighlightMode);
    super.dispose();
  }

  void _onHighlightMode(FocusHighlightMode mode) {
    if (_focused) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final activeColor = widget.activeColor;
    final active = activeColor ?? style?.activeTrackColor ?? colors.primary;
    final inactive =
        widget.inactiveColor ??
        style?.inactiveTrackColor ??
        colors.mutedForeground.withValues(alpha: 0.25);
    final thumb = style?.thumbColor ?? colors.background;
    final halo = activeColor == null ? style?.haloColor : null;
    final showRing =
        _focused &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

    return Opacity(
      opacity: widget.onChanged == null ? data.disabledOpacity : 1,
      child: SliderTheme(
        data: SliderThemeData(
          trackHeight: style?.trackHeight ?? 6,
          activeTrackColor: active,
          inactiveTrackColor: inactive,
          disabledActiveTrackColor: active,
          disabledInactiveTrackColor: inactive,
          thumbColor: thumb,
          disabledThumbColor: thumb,
          overlayColor: WidgetStateColor.resolveWith((states) {
            final dragged = states.contains(WidgetState.dragged);
            // The keyboard's focus has its own ring.
            if (!dragged && !states.contains(WidgetState.hovered)) {
              return Colors.transparent;
            }
            return halo ?? active.withValues(alpha: dragged ? 0.2 : 0.12);
          }),
          trackShape: _TrackShape(
            radius: style?.trackRadius ?? Radius.circular(data.radiusPill),
          ),
          overlayShape: const _HaloShape(),
          thumbShape: _ThumbShape(
            size: style?.thumbSize ?? 18,
            radius: style?.thumbRadius ?? Radius.circular(data.radiusPill),
            borderColor: activeColor ?? style?.thumbBorderColor ?? active,
            borderWidth: style?.thumbBorderWidth ?? 2,
            shadow: style?.thumbShadow ?? data.elevationSm ?? const [],
            ringColor: showRing ? style?.focusRingColor ?? colors.ring : null,
            ringWidth: data.focusRingWidth,
          ),
        ),
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,
          onFocusChange: (focused) => setState(() => _focused = focused),
          child: Slider(
            value: widget.value,
            min: widget.min,
            max: widget.max,
            onChanged: widget.onChanged,
          ),
        ),
      ),
    );
  }
}

/// A track from edge to edge. The thumb stays inside it at both ends.
class _TrackShape extends SliderTrackShape {
  final Radius radius;

  const _TrackShape({required this.radius});

  /// Where the middle of the thumb can go.
  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final thumb = sliderTheme.thumbShape!.getPreferredSize(
      isEnabled,
      isDiscrete,
    );
    final height = sliderTheme.trackHeight!;
    return Rect.fromLTWH(
      offset.dx + thumb.width / 2,
      offset.dy + (parentBox.size.height - height) / 2,
      math.max(0, parentBox.size.width - thumb.width),
      height,
    );
  }

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isEnabled = false,
    bool isDiscrete = false,
    required TextDirection textDirection,
  }) {
    final canvas = context.canvas;
    final height = sliderTheme.trackHeight!;
    final track = Rect.fromLTWH(
      offset.dx,
      thumbCenter.dy - height / 2,
      parentBox.size.width,
      height,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(track, radius),
      Paint()..color = sliderTheme.inactiveTrackColor!,
    );
    final active = Paint()..color = sliderTheme.activeTrackColor!;
    // The end under the thumb is not seen, so it needs no corners.
    canvas.drawRRect(
      textDirection == TextDirection.ltr
          ? RRect.fromLTRBAndCorners(
              track.left,
              track.top,
              thumbCenter.dx,
              track.bottom,
              topLeft: radius,
              bottomLeft: radius,
            )
          : RRect.fromLTRBAndCorners(
              thumbCenter.dx,
              track.top,
              track.right,
              track.bottom,
              topRight: radius,
              bottomRight: radius,
            ),
      active,
    );
  }
}

/// What spreads around the thumb under the pointer and while it is dragged.
class _HaloShape extends SliderComponentShape {
  const _HaloShape();

  /// How far it reaches past the thumb.
  static const double _reach = 6;

  /// As large as a finger needs: this is also how tall the slider is, and
  /// where the pointer counts as over the thumb.
  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      const Size.square(40);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final thumb = sliderTheme.thumbShape! as _ThumbShape;
    context.canvas.drawRRect(
      thumb.around(center, _reach * activationAnimation.value),
      Paint()..color = sliderTheme.overlayColor!,
    );
  }
}

class _ThumbShape extends SliderComponentShape {
  final double size;
  final Radius radius;
  final Color borderColor;
  final double borderWidth;
  final List<BoxShadow> shadow;

  /// The ring around it while it has the keyboard's focus.
  final Color? ringColor;
  final double ringWidth;

  const _ThumbShape({
    required this.size,
    required this.radius,
    required this.borderColor,
    required this.borderWidth,
    required this.shadow,
    required this.ringColor,
    required this.ringWidth,
  });

  /// The edge of the thumb, moved out by [distance].
  RRect around(Offset center, double distance) => RRect.fromRectAndRadius(
    Rect.fromCenter(center: center, width: size, height: size),
    radius,
  ).inflate(distance);

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => Size.square(size);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;
    for (final layer in shadow) {
      canvas.drawRRect(
        around(center + layer.offset, layer.spreadRadius),
        layer.toPaint(),
      );
    }
    canvas.drawRRect(
      around(center, 0),
      Paint()..color = sliderTheme.thumbColor!,
    );
    if (borderWidth > 0) {
      canvas.drawRRect(
        around(center, -borderWidth / 2),
        Paint()
          ..color = borderColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = borderWidth,
      );
    }
    if (ringColor case final ringColor? when ringWidth > 0) {
      canvas.drawRRect(
        // Off the thumb, so that the two are told apart.
        around(center, 2 + ringWidth / 2),
        Paint()
          ..color = ringColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = ringWidth,
      );
    }
  }
}
