import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../internal/focus_ring.dart';
import '../internal/modifier_keys.dart';
import '../internal/pointer_focus.dart';
import '../internal/touch_area.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'field.dart';

/// The look of a [RefractionSlider], down to the pixel. What a field leaves
/// out comes from the theme's tokens.
class RefractionSliderStyle
    extends RefractionComponentStyle<RefractionSliderStyle> {
  /// The height of the area that takes the pointer. A finger gets 40 or more.
  final double? height;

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

  /// What takes the place of [thumbShadow] under the pointer: a halo. Defaults
  /// to a faint [activeTrackColor].
  final List<BoxShadow>? thumbShadowHover;

  /// What takes the place of [thumbShadow] while the thumb is dragged: a wider
  /// halo. Defaults to a faint [activeTrackColor].
  final List<BoxShadow>? thumbShadowActive;

  /// The color of the halo, under the pointer and while the thumb is dragged.
  @Deprecated('Use thumbShadowHover and thumbShadowActive')
  final Color? haloColor;

  /// The ring around the thumb that has the keyboard's focus.
  final Color? focusRingColor;

  /// How long the halo takes to grow.
  final Duration? duration;

  /// The opacity of a slider that is off.
  final double? disabledOpacity;

  /// Creates a style. Everything is optional.
  const RefractionSliderStyle({
    this.height,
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
    this.thumbShadowHover,
    this.thumbShadowActive,
    @Deprecated('Use thumbShadowHover and thumbShadowActive') this.haloColor,
    this.focusRingColor,
    this.duration,
    this.disabledOpacity,
  });

  @override
  RefractionSliderStyle merge(RefractionSliderStyle? other) {
    if (other == null) return this;
    // Without its own, the halo goes with the track of the same style.
    final ownHalo = activeTrackColor != null || haloColor != null;
    return RefractionSliderStyle(
      height: height ?? other.height,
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
      thumbShadowHover:
          thumbShadowHover ?? (ownHalo ? null : other.thumbShadowHover),
      thumbShadowActive:
          thumbShadowActive ?? (ownHalo ? null : other.thumbShadowActive),
      haloColor:
          haloColor ?? (activeTrackColor == null ? other.haloColor : null),
      focusRingColor: focusRingColor ?? other.focusRingColor,
      duration: duration ?? other.duration,
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
    );
  }
}

/// Picks a number from a range.
///
/// `RefractionSlider` mirrors the `RefractionSlider` component from the
/// React and Astro Refraction UI packages (a shadcn-equivalent
/// pattern). It has the gestures of the Material [Slider], and draws its own
/// track and thumb from the theme.
///
/// The arrow keys move it by a [step], Page up and Page down by a tenth of the
/// range or a step, whichever is more, and Home and End go to the two ends. In
/// a [RefractionField] it has the label of that for its name.
///
/// The track runs from edge to edge of the slider, so it lines up with what is
/// above and below it. On a phone or a tablet the slider is as tall as a finger
/// needs.
///
/// ```dart
/// double volume = 40;
/// RefractionSlider(
///   semanticLabel: 'Volume',
///   value: volume,
///   onChanged: (v) => setState(() => volume = v),
/// );
/// ```
class RefractionSlider extends StatefulWidget {
  /// The currently selected value, kept within `[min, max]`. Left out, the
  /// slider keeps the value by itself.
  final double? value;

  /// The value at first, in a slider that keeps it by itself. Defaults to
  /// [min].
  final double? initialValue;

  /// The minimum value the slider can take. Defaults to `0.0`.
  final double min;

  /// The maximum value the slider can take. Defaults to `100.0`.
  final double max;

  /// How far apart the values are that it can take, counted from [min].
  /// Defaults to `1.0`. With null it takes any, and an arrow key moves it by a
  /// hundredth of the range.
  final double? step;

  /// Called with the new value as the user moves the thumb.
  ///
  /// A slider without it is disabled, unless it keeps the value by itself.
  final ValueChanged<double>? onChanged;

  /// Whether nobody can move the slider; it is then dimmed.
  final bool disabled;

  /// What the slider sets, for a screen reader, such as "Volume". In a
  /// [RefractionField] it is the label of the field.
  final String? semanticLabel;

  /// What a screen reader says for a value, such as "20 degrees". It says the
  /// number otherwise.
  final String Function(double value)? semanticFormatterCallback;

  /// Holds the slider's focus.
  final FocusNode? focusNode;

  /// Whether the slider takes the focus when it appears.
  final bool autofocus;

  /// Optional override for the filled (active) portion of the track.
  /// Defaults to [RefractionColors.primary].
  @Deprecated('Use a style with activeTrackColor')
  final Color? activeColor;

  /// Optional override for the unfilled (inactive) portion of the track.
  /// Defaults to a faint [RefractionColors.mutedForeground].
  @Deprecated('Use a style with inactiveTrackColor')
  final Color? inactiveColor;

  /// The look of this one slider, before the theme's own slider style.
  final RefractionSliderStyle? style;

  /// Creates a slider for a value within `[min, max]`.
  const RefractionSlider({
    super.key,
    this.value,
    this.initialValue,
    this.min = 0.0,
    this.max = 100.0,
    this.step = 1.0,
    this.onChanged,
    this.disabled = false,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.focusNode,
    this.autofocus = false,
    @Deprecated('Use a style with activeTrackColor') this.activeColor,
    @Deprecated('Use a style with inactiveTrackColor') this.inactiveColor,
    this.style,
  }) : assert(step == null || step > 0, 'A step goes forward.'),
       assert(
         value == null || initialValue == null,
         'A slider that keeps the value by itself has no value.',
       );

  @override
  State<RefractionSlider> createState() => _RefractionSliderState();
}

class _RefractionSliderState extends State<RefractionSlider> {
  late double _own = widget.initialValue ?? widget.min;
  final _ownFocus = FocusNode();
  bool _focused = false;
  bool _hovered = false;
  bool _dragged = false;

  FocusNode get _focus => widget.focusNode ?? _ownFocus;

  bool get _keepsValue => widget.value == null;

  bool get _enabled =>
      !widget.disabled && (widget.onChanged != null || _keepsValue);

  double get _value => _nearest(widget.value ?? _own);

  double get _range => math.max(0, widget.max - widget.min);

  /// How far one press of an arrow key goes.
  double get _step => widget.step ?? _range / 100;

  /// How far Page up and Page down go, as in a browser.
  double get _page => math.max(_step, _range / 10);

  /// How far one swipe of a screen reader goes: a step. Without steps, as far
  /// as the platform's own sliders, or it takes too many to get anywhere.
  double get _swipe =>
      widget.step ??
      _range *
          switch (Theme.of(context).platform) {
            TargetPlatform.iOS || TargetPlatform.macOS => 0.1,
            _ => 0.05,
          };

  @override
  void didUpdateWidget(RefractionSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled) _dragged = false;
  }

  @override
  void dispose() {
    _ownFocus.dispose();
    super.dispose();
  }

  /// The value nearest to [value] that the slider can take.
  double _nearest(double value) {
    var to = value
        .clamp(widget.min, math.max(widget.min, widget.max))
        .toDouble();
    if (widget.step case final step?) {
      var steps = ((to - widget.min) / step).round();
      // The last step may not reach the end.
      if (widget.min + steps * step > widget.max) steps--;
      // Without the noise of a sum of doubles: 0.3 and not 0.30000000000000004.
      final digits = math.max(_digits(widget.min), _digits(step));
      to = double.parse((widget.min + steps * step).toStringAsFixed(digits));
    }
    return to;
  }

  void _moveTo(double value) {
    final next = _nearest(value);
    if (next == _value) return;
    if (_keepsValue) setState(() => _own = next);
    widget.onChanged?.call(next);
  }

  void _drag(bool dragged) {
    if (dragged) _focus.requestFocus();
    if (_dragged != dragged) setState(() => _dragged = dragged);
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (!_enabled || event is KeyUpEvent || shortcutModifierHeld()) {
      return KeyEventResult.ignored;
    }
    // An arrow moves the thumb the way it points.
    final right = Directionality.of(context) == TextDirection.ltr
        ? _step
        : -_step;
    // With a remote control, up and down lead to another widget.
    final upAndDown =
        MediaQuery.navigationModeOf(context) == NavigationMode.traditional;
    final to = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowRight => _value + right,
      LogicalKeyboardKey.arrowLeft => _value - right,
      LogicalKeyboardKey.arrowUp when upAndDown => _value + _step,
      LogicalKeyboardKey.arrowDown when upAndDown => _value - _step,
      LogicalKeyboardKey.pageUp => _value + _page,
      LogicalKeyboardKey.pageDown => _value - _page,
      LogicalKeyboardKey.home => widget.min,
      LogicalKeyboardKey.end => widget.max,
      _ => null,
    };
    if (to == null) return KeyEventResult.ignored;
    _moveTo(to);
    return KeyEventResult.handled;
  }

  String _say(double value) =>
      widget.semanticFormatterCallback?.call(value) ??
      // A whole number without its ".0".
      (value == value.roundToDouble() ? '${value.round()}' : '$value');

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final value = _value;
    final (more, less) = (_nearest(value + _swipe), _nearest(value - _swipe));

    return Semantics(
      container: true,
      child: RefractionFieldControl(
        label: widget.semanticLabel,
        child: Semantics(
          slider: true,
          enabled: _enabled,
          value: _say(value),
          increasedValue: _enabled ? _say(more) : null,
          decreasedValue: _enabled ? _say(less) : null,
          onIncrease: _enabled ? () => _moveTo(more) : null,
          onDecrease: _enabled ? () => _moveTo(less) : null,
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            includeSemantics: false,
            onKeyEvent: _onKey,
            child: PointerFocus(
              builder: (context, pressed) => FocusableActionDetector(
                enabled: _enabled,
                focusNode: _focus,
                autofocus: widget.autofocus,
                onShowFocusHighlight: (shown) =>
                    setState(() => _focused = shown),
                onShowHoverHighlight: (shown) =>
                    setState(() => _hovered = shown),
                child: Opacity(
                  opacity: _enabled
                      ? 1
                      : style?.disabledOpacity ?? data.disabledOpacity,
                  child: SizedBox(
                    height: math.max(
                      style?.height ?? 20,
                      TouchArea.byFinger(context) ? 40 : 0,
                    ),
                    child: Builder(
                      builder: (context) => _track(
                        context,
                        style,
                        value,
                        focused: _focused && !pressed,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The track and the thumb, with their gestures.
  Widget _track(
    BuildContext context,
    RefractionSliderStyle? style,
    double value, {
    required bool focused,
  }) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final activeColor = widget.activeColor;
    final active = activeColor ?? style?.activeTrackColor ?? colors.primary;
    final inactive =
        widget.inactiveColor ??
        style?.inactiveTrackColor ??
        colors.mutedForeground.withValues(alpha: 0.25);
    final thumb = style?.thumbColor ?? colors.background;

    // The halo goes with the color of this one slider.
    final own = activeColor == null ? style : null;
    List<BoxShadow> halo(double reach, double alpha) => [
      BoxShadow(
        color: own?.haloColor ?? active.withValues(alpha: alpha),
        spreadRadius: reach,
      ),
    ];
    // Also with the pointer on the label of its field. Asked here, below the
    // field's control, which knows of it.
    final hovered = _hovered || RefractionFieldControl.labelHoveredOf(context);
    final shadow = !_enabled || !(hovered || _dragged)
        ? style?.thumbShadow ?? data.elevationSm ?? const []
        : _dragged
        ? own?.thumbShadowActive ?? halo(7, 0.2)
        : own?.thumbShadowHover ?? halo(5, 0.12);

    return TweenAnimationBuilder<Decoration>(
      tween: DecorationTween(end: BoxDecoration(boxShadow: shadow)),
      duration: motionOf(context, style?.duration),
      curve: data.motionCurve,
      builder: (context, shown, child) => SliderTheme(
        data: SliderThemeData(
          trackHeight: style?.trackHeight ?? 6,
          activeTrackColor: active,
          inactiveTrackColor: inactive,
          disabledActiveTrackColor: active,
          disabledInactiveTrackColor: inactive,
          thumbColor: thumb,
          disabledThumbColor: thumb,
          trackShape: _TrackShape(
            radius: style?.trackRadius ?? Radius.circular(data.radiusPill),
          ),
          overlayShape: SliderComponentShape.noOverlay,
          thumbShape: _ThumbShape(
            size: style?.thumbSize ?? 18,
            radius: style?.thumbRadius ?? Radius.circular(data.radiusPill),
            borderColor: activeColor ?? style?.thumbBorderColor ?? active,
            borderWidth: style?.thumbBorderWidth ?? 2,
            shadow: (shown as BoxDecoration).boxShadow ?? const [],
            ringColor: focused ? style?.focusRingColor ?? colors.ring : null,
            ringWidth: data.focusRingWidth,
          ),
        ),
        child: child!,
      ),
      // The keys, the focus and what a screen reader is told are above.
      child: ExcludeSemantics(
        child: ExcludeFocus(
          child: Slider(
            value: value,
            min: widget.min,
            max: math.max(widget.min, widget.max),
            mouseCursor: _enabled
                ? SystemMouseCursors.click
                : SystemMouseCursors.forbidden,
            onChanged: _enabled ? _moveTo : null,
            onChangeStart: (_) => _drag(true),
            onChangeEnd: (_) => _drag(false),
          ),
        ),
      ),
    );
  }
}

/// How many digits [number] has after the point.
int _digits(double number) {
  final [digits, ...exponent] = '$number'.split('e');
  final written = digits.contains('.') ? digits.split('.').last.length : 0;
  final moved = exponent.isEmpty ? 0 : int.parse(exponent.single);
  return (written - moved).clamp(0, 20);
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
    // The fill ends under the outline: two soft edges in one place would let a
    // pale fringe show around the thumb.
    canvas.drawRRect(
      around(center, -borderWidth / 2),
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
