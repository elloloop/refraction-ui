import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../internal/choice_area.dart';
import '../internal/choice_keys.dart';
import '../internal/corrected_style.dart';
import '../internal/focus_ring.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'field.dart';

/// The look of a [RefractionRatingScale], down to the pixel. What a field
/// leaves out comes from the theme's tokens. [sizes] corrects single sizes, and
/// wins over the fields beside it.
class RefractionRatingScaleStyle
    extends RefractionComponentStyle<RefractionRatingScaleStyle> {
  /// The fill of a point.
  final Color? background;

  /// The number or word on a point.
  final Color? foreground;

  /// The outline of a point.
  final Color? borderColor;

  /// The fill of the point under the pointer. Defaults to [background].
  final Color? hoverBackground;

  /// The number or word on the point under the pointer. Defaults to
  /// [foreground].
  final Color? hoverForeground;

  /// The outline of the point under the pointer. Defaults to [borderColor].
  final Color? hoverBorderColor;

  /// The fill and the outline of the selected point.
  final Color? selectedBackground;

  /// The fill and the outline of the selected point under the pointer.
  /// Defaults to [selectedBackground].
  final Color? hoverSelectedBackground;

  /// The number or word on the selected point.
  final Color? selectedForeground;

  /// The ring around the point that has the keyboard's focus.
  final Color? focusRingColor;

  /// The labels at the ends.
  final Color? labelColor;

  /// The outline's width.
  final double? borderWidth;

  /// The corners of a point.
  final BorderRadius? borderRadius;

  /// The least width and height of a point. A word may make it wider.
  final double? size;

  /// The room left and right of a word.
  final double? padding;

  /// The room between two points.
  final double? itemGap;

  /// The old name of [itemGap].
  @Deprecated('Use itemGap')
  final double? gap;

  /// The room between the points and the labels at the ends.
  final double? labelGap;

  /// The points, on top of the theme's. Their colors are [foreground] and
  /// [selectedForeground].
  final TextStyle? textStyle;

  /// The labels at the ends, on top of the theme's caption. Their color is
  /// [labelColor].
  final TextStyle? labelStyle;

  /// How long a change of color takes.
  final Duration? duration;

  /// The opacity of a scale that is off.
  final double? disabledOpacity;

  /// Corrections for single sizes.
  final Map<RefractionRatingScaleSize, RefractionRatingScaleStyle> sizes;

  /// Creates a style. Everything is optional.
  const RefractionRatingScaleStyle({
    this.background,
    this.foreground,
    this.borderColor,
    this.hoverBackground,
    this.hoverForeground,
    this.hoverBorderColor,
    this.selectedBackground,
    this.hoverSelectedBackground,
    this.selectedForeground,
    this.focusRingColor,
    this.labelColor,
    this.borderWidth,
    this.borderRadius,
    this.size,
    this.padding,
    this.itemGap,
    @Deprecated('Use itemGap') this.gap,
    this.labelGap,
    this.textStyle,
    this.labelStyle,
    this.duration,
    this.disabledOpacity,
    this.sizes = const {},
  });

  @override
  RefractionRatingScaleStyle merge(RefractionRatingScaleStyle? other) {
    if (other == null) return this;
    return RefractionRatingScaleStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      hoverBackground: hoverBackground ?? background ?? other.hoverBackground,
      hoverForeground: hoverForeground ?? foreground ?? other.hoverForeground,
      hoverBorderColor:
          hoverBorderColor ?? borderColor ?? other.hoverBorderColor,
      selectedBackground: selectedBackground ?? other.selectedBackground,
      hoverSelectedBackground:
          hoverSelectedBackground ??
          selectedBackground ??
          other.hoverSelectedBackground,
      selectedForeground: selectedForeground ?? other.selectedForeground,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      labelColor: labelColor ?? other.labelColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      size: size ?? other.size,
      padding: padding ?? other.padding,
      itemGap: itemGap ?? gap ?? other.itemGap ?? other.gap,
      labelGap: labelGap ?? other.labelGap,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      labelStyle: other.labelStyle?.merge(labelStyle) ?? labelStyle,
      duration: duration ?? other.duration,
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
      sizes: sizes.isEmpty ? other.sizes : sizes,
    );
  }

  /// The style of one scale: its size's corrections, then the fields that hold
  /// for every size.
  RefractionRatingScaleStyle of(RefractionRatingScaleSize size) =>
      sizes[size]?.merge(this) ?? this;
}

/// Visual size of a [RefractionRatingScale].
enum RefractionRatingScaleSize {
  /// Compact points, 32 pixels high.
  sm,

  /// Default points, 40 pixels high.
  md,
}

/// A single selectable point on the rating scale.
class RefractionRatingScalePoint {
  /// The value this point represents (e.g. 1, 2, 3, etc.).
  final int value;

  /// Optional accessible/visible label for the point.
  final String? label;

  /// Creates a [RefractionRatingScalePoint].
  const RefractionRatingScalePoint({required this.value, this.label});
}

/// A single-select ordinal rating / Likert control.
///
/// Mirrors the React/Astro `RatingScale` component. Supports controlled ([value])
/// and uncontrolled ([initialValue]) usage, and custom or counted points. In a
/// [RefractionField] it has the label of that for its name.
///
/// It is a group of radios: Tab stops at it once, the arrow keys choose the point
/// beside, and Home and End those at the ends.
///
/// A point with a word is as wide as the word, and points that do not fit in one
/// line go on in the next.
///
/// ```dart
/// RefractionRatingScale(
///   value: rating,
///   onChanged: (value) => setState(() => rating = value),
///   minLabel: const Text('Low'),
///   maxLabel: const Text('High'),
/// )
/// ```
class RefractionRatingScale extends StatefulWidget {
  /// Controlled selected value.
  final int? value;

  /// The value selected at first, when the scale keeps it by itself. Not read
  /// with a [value].
  final int? initialValue;

  /// The old name of [initialValue].
  @Deprecated('Use initialValue')
  final int? defaultValue;

  /// Called with the newly selected value.
  final ValueChanged<int>? onChanged;

  /// The old name of [onChanged].
  @Deprecated('Use onChanged')
  final ValueChanged<int>? onValueChange;

  /// Number of points (1..count). Ignored when [points] is provided.
  final int count;

  /// Explicit points.
  final List<RefractionRatingScalePoint>? points;

  /// Label shown before the scale (the low end).
  final Widget? minLabel;

  /// Label shown after the scale (the high end).
  final Widget? maxLabel;

  /// Visual size of the points. Defaults to [RefractionRatingScaleSize.md].
  final RefractionRatingScaleSize size;

  /// Disables the whole scale.
  final bool disabled;

  /// What is rated, for a screen reader, such as "How was your stay?". In a
  /// [RefractionField] it is the label of the field.
  final String? semanticLabel;

  /// The look of this one scale, before the theme's own rating scale style.
  final RefractionRatingScaleStyle? style;

  /// Creates a [RefractionRatingScale].
  const RefractionRatingScale({
    super.key,
    this.value,
    this.initialValue,
    @Deprecated('Use initialValue') this.defaultValue,
    this.onChanged,
    @Deprecated('Use onChanged') this.onValueChange,
    this.count = 5,
    this.points,
    this.minLabel,
    this.maxLabel,
    this.size = RefractionRatingScaleSize.md,
    this.disabled = false,
    this.semanticLabel,
    this.style,
  });

  @override
  State<RefractionRatingScale> createState() => _RefractionRatingScaleState();
}

class _RefractionRatingScaleState extends State<RefractionRatingScale> {
  late int? _internalValue = widget.initialValue ?? widget.defaultValue;
  final _keys = ChoiceKeys();

  bool get _isControlled => widget.value != null;
  int? get _selected => _isControlled ? widget.value : _internalValue;

  List<RefractionRatingScalePoint> get _resolvedPoints {
    if (widget.points != null && widget.points!.isNotEmpty) {
      return widget.points!;
    }
    final cnt = widget.count < 0 ? 0 : widget.count;
    return List.generate(cnt, (i) => RefractionRatingScalePoint(value: i + 1));
  }

  @override
  void dispose() {
    _keys.dispose();
    super.dispose();
  }

  void _select(int val) {
    if (widget.disabled) return;
    if (!_isControlled) {
      setState(() {
        _internalValue = val;
      });
    }
    (widget.onChanged ?? widget.onValueChange)?.call(val);
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final style = correctedStyle(
      context,
      widget.style,
      (style) => style.of(widget.size),
    );
    final points = _resolvedPoints;
    final gap = style?.itemGap ?? style?.gap ?? 6;
    _keys.update(
      count: points.length,
      chosen: points.indexWhere((point) => point.value == _selected),
    );

    Widget end(Widget label) => DefaultTextStyle(
      style: data.resolvedTypography.caption
          .copyWith(height: _labelLine)
          .merge(style?.labelStyle)
          .copyWith(color: style?.labelColor ?? data.colors.mutedForeground),
      child: label,
    );

    return RefractionFieldControl.group(
      role: SemanticsRole.radioGroup,
      label: widget.semanticLabel,
      enabled: widget.disabled ? false : null,
      child: ChoiceKeyListener(
        onKeyEvent: (_, event) => _keys.onKey(
          event,
          direction: Directionality.of(context),
          onMove: (index) => _select(points[index].value),
          // A scale has a low and a high end, and up is towards the high one.
          wrap: false,
          upIsMore: true,
        ),
        child: Opacity(
          opacity: widget.disabled
              ? style?.disabledOpacity ?? data.disabledOpacity
              : 1,
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: style?.labelGap ?? data.spacingMd,
            runSpacing: data.spacingSm,
            children: [
              if (widget.minLabel case final label?) end(label),
              Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final (index, point) in points.indexed)
                    MergeSemantics(
                      child: Semantics(
                        inMutuallyExclusiveGroup: true,
                        checked: point.value == _selected,
                        enabled: !widget.disabled,
                        label: point.label ?? '${point.value}',
                        child: ChoiceArea(
                          disabled: widget.disabled,
                          focusNode: _keys[index],
                          onPressed: () => _select(point.value),
                          builder: (context, hovered, focused) => _Point(
                            label: point.label ?? '${point.value}',
                            selected: point.value == _selected,
                            hovered: hovered,
                            focused: focused,
                            isSm: widget.size == RefractionRatingScaleSize.sm,
                            style: style,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              if (widget.maxLabel case final label?) end(label),
            ],
          ),
        ),
      ),
    );
  }
}

/// The line height of the words on a point and at the ends, as on the web.
const _pointLine = 1.25;
const _labelLine = 1.5;

/// How one point looks.
class _Point extends StatelessWidget {
  final String label;
  final bool selected;
  final bool hovered;
  final bool focused;
  final bool isSm;
  final RefractionRatingScaleStyle? style;

  const _Point({
    required this.label,
    required this.selected,
    required this.hovered,
    required this.focused,
    required this.isSm,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final type = data.resolvedTypography;
    final size = style?.size ?? (isSm ? 32 : 40);
    final radius =
        style?.borderRadius ?? BorderRadius.circular(data.buttonRadius);

    final Color fill, line, ink;
    if (selected) {
      fill = hovered
          ? style?.hoverSelectedBackground ??
                style?.selectedBackground ??
                Color.alphaBlend(
                  colors.primary.withValues(alpha: 0.9),
                  colors.background,
                )
          : style?.selectedBackground ?? colors.primary;
      line = fill;
      ink = style?.selectedForeground ?? colors.primaryForeground;
    } else if (hovered) {
      fill = style?.hoverBackground ?? style?.background ?? colors.accent;
      line =
          style?.hoverBorderColor ??
          style?.borderColor ??
          colors.primary.withValues(alpha: 0.4);
      ink =
          style?.hoverForeground ??
          style?.foreground ??
          colors.accentForeground;
    } else {
      fill = style?.background ?? colors.background;
      line = style?.borderColor ?? colors.input;
      ink = style?.foreground ?? colors.foreground;
    }

    return AnimatedContainer(
      duration: motionOf(context, style?.duration),
      curve: data.motionCurve,
      constraints: BoxConstraints(minWidth: size, minHeight: size),
      padding: EdgeInsets.symmetric(
        horizontal: style?.padding ?? (isSm ? 6 : 10),
        vertical: data.spacingXs,
      ),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: radius,
        border: Border.all(
          color: line,
          // The outline is what says that a point can be pressed, also in a
          // theme that draws none elsewhere.
          width: style?.borderWidth ?? data.lineWidth,
        ),
      ),
      foregroundDecoration: focusRing(
        shown: focused,
        color: style?.focusRingColor ?? colors.ring,
        width: data.focusRingWidth,
        borderRadius: radius,
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        // The point has said it already.
        child: ExcludeSemantics(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: (isSm ? type.caption : type.body)
                .copyWith(
                  fontWeight: type.label.fontWeight,
                  height: _pointLine,
                  // Each number as wide as the next, so points line up.
                  fontFeatures: const [FontFeature.tabularFigures()],
                )
                .merge(style?.textStyle)
                .copyWith(color: ink),
          ),
        ),
      ),
    );
  }
}
