import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import '../internal/choice_area.dart';
import '../internal/choice_keys.dart';
import '../internal/focus_ring.dart';
import '../internal/inner_corners.dart';
import '../internal/pointer_focus.dart';
import '../internal/segment_row.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of a [RefractionSegmentedControl], down to the pixel. What a field
/// leaves out comes from the theme's tokens.
class RefractionSegmentedControlStyle
    extends RefractionComponentStyle<RefractionSegmentedControlStyle> {
  /// The track the segments lie on.
  final Color? background;

  /// The labels and icons.
  final Color? foreground;

  /// The label and icon under the pointer. Defaults to [foreground].
  final Color? hoverForeground;

  /// The fill of the segment under the pointer.
  final Color? hoverBackground;

  /// The fill of the selected segment.
  final Color? selectedBackground;

  /// The label and icon of the selected segment.
  final Color? selectedForeground;

  /// The outline of the selected segment.
  final Color? selectedBorderColor;

  /// The shadows under the selected segment.
  final List<BoxShadow>? selectedShadow;

  /// The ring around the segment that has the keyboard's focus.
  final Color? focusRingColor;

  /// The outline's width.
  final double? borderWidth;

  /// The corners of the track. Those of the segments follow them.
  final BorderRadius? borderRadius;

  /// The room between the track's edge and the segments.
  final double? padding;

  /// The least height of a segment. Text that is scaled up may need more.
  final double? segmentHeight;

  /// The room left and right in a segment.
  final double? segmentPadding;

  /// The room between an icon and its label.
  final double? gap;

  /// The width and height of an icon.
  final double? iconSize;

  /// The labels, on top of the theme's. Their colors are [foreground] and
  /// [selectedForeground].
  final TextStyle? textStyle;

  /// Creates a style. Everything is optional.
  const RefractionSegmentedControlStyle({
    this.background,
    this.foreground,
    this.hoverForeground,
    this.hoverBackground,
    this.selectedBackground,
    this.selectedForeground,
    this.selectedBorderColor,
    this.selectedShadow,
    this.focusRingColor,
    this.borderWidth,
    this.borderRadius,
    this.padding,
    this.segmentHeight,
    this.segmentPadding,
    this.gap,
    this.iconSize,
    this.textStyle,
  });

  @override
  RefractionSegmentedControlStyle merge(
    RefractionSegmentedControlStyle? other,
  ) {
    if (other == null) return this;
    return RefractionSegmentedControlStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      hoverForeground: hoverForeground ?? foreground ?? other.hoverForeground,
      hoverBackground: hoverBackground ?? other.hoverBackground,
      selectedBackground: selectedBackground ?? other.selectedBackground,
      selectedForeground: selectedForeground ?? other.selectedForeground,
      selectedBorderColor: selectedBorderColor ?? other.selectedBorderColor,
      selectedShadow: selectedShadow ?? other.selectedShadow,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      padding: padding ?? other.padding,
      segmentHeight: segmentHeight ?? other.segmentHeight,
      segmentPadding: segmentPadding ?? other.segmentPadding,
      gap: gap ?? other.gap,
      iconSize: iconSize ?? other.iconSize,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
    );
  }
}

/// Visual size of a [RefractionSegmentedControl].
enum RefractionSegmentedControlSize {
  /// Compact padding and extra-small text.
  sm,

  /// Default padding and small text.
  md,
}

/// A single segment within a [RefractionSegmentedControl].
class RefractionSegmentedControlItem<T> {
  /// Value identifying this segment; selected when it matches the group value.
  final T value;

  /// Label shown on the segment.
  final String label;

  /// Optional leading icon shown before the label.
  final Widget? icon;

  /// Creates a [RefractionSegmentedControlItem].
  const RefractionSegmentedControlItem({
    required this.value,
    required this.label,
    this.icon,
  });
}

/// A few choices side by side of which one is selected, with radio semantics.
///
/// Mirrors the React/Astro `SegmentedControl`: an animated active segment,
/// `sm`/`md` sizes, controlled ([value]) and uncontrolled ([initialValue])
/// usage, and roving keyboard navigation — Tab stops at it once, arrow keys
/// wrap, Home/End jump to the ends.
///
/// It is as wide as its labels. Given more room the segments share it, and in
/// less room the longest labels are cut short.
///
/// ```dart
/// RefractionSegmentedControl<String>(
///   value: view,
///   onValueChange: (v) => setState(() => view = v),
///   items: const [
///     RefractionSegmentedControlItem(value: 'list', label: 'List'),
///     RefractionSegmentedControlItem(value: 'grid', label: 'Grid'),
///   ],
/// )
/// ```
class RefractionSegmentedControl<T> extends StatefulWidget {
  /// The available segments, in display/navigation order.
  final List<RefractionSegmentedControlItem<T>> items;

  /// Controlled selected value. When non-null the widget is controlled and
  /// the parent must update it via [onValueChange].
  final T? value;

  /// Initial selected value for uncontrolled usage. Ignored when [value] is
  /// non-null.
  final T? initialValue;

  /// Called with the newly selected value.
  final ValueChanged<T>? onValueChange;

  /// Visual size of the control.
  final RefractionSegmentedControlSize size;

  /// The look of this one control, before the theme's own segmented control
  /// style.
  final RefractionSegmentedControlStyle? style;

  /// Creates a [RefractionSegmentedControl].
  const RefractionSegmentedControl({
    super.key,
    required this.items,
    this.value,
    this.initialValue,
    this.onValueChange,
    this.size = RefractionSegmentedControlSize.md,
    this.style,
  });

  @override
  State<RefractionSegmentedControl<T>> createState() =>
      _RefractionSegmentedControlState<T>();
}

class _RefractionSegmentedControlState<T>
    extends State<RefractionSegmentedControl<T>> {
  late T? _internalValue;
  final _keys = ChoiceKeys();

  bool get _isControlled => widget.value != null;
  T? get _selected => _isControlled ? widget.value : _internalValue;

  @override
  void initState() {
    super.initState();
    _internalValue =
        widget.initialValue ??
        (widget.items.isNotEmpty ? widget.items.first.value : null);
  }

  @override
  void dispose() {
    _keys.dispose();
    super.dispose();
  }

  void _select(int index) {
    final value = widget.items[index].value;
    if (!_isControlled) setState(() => _internalValue = value);
    widget.onValueChange?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final radius = style?.borderRadius ?? BorderRadius.circular(data.radiusMd);
    final padding = style?.padding ?? data.spacingXs;
    final items = widget.items;
    _keys.update(
      count: items.length,
      chosen: items.indexWhere((item) => item.value == _selected),
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.radioGroup,
      child: ChoiceKeyListener(
        onKeyEvent: (_, event) => _keys.onKey(
          event,
          direction: Directionality.of(context),
          onMove: _select,
        ),
        child: PointerFocus(
          builder: (context, pressed) => Container(
            padding: EdgeInsets.all(padding),
            decoration: BoxDecoration(
              color: style?.background ?? data.colors.muted,
              borderRadius: radius,
            ),
            child: SegmentRow(
              children: [
                for (final (index, item) in items.indexed)
                  MergeSemantics(
                    child: Semantics(
                      inMutuallyExclusiveGroup: true,
                      checked: item.value == _selected,
                      label: item.label,
                      child: ChoiceArea(
                        focusNode: _keys[index],
                        onPressed: () => _select(index),
                        builder: (context, hovered, focused) => _Segment(
                          label: item.label,
                          icon: item.icon,
                          selected: item.value == _selected,
                          hovered: hovered,
                          focused: focused && !pressed,
                          isSm:
                              widget.size == RefractionSegmentedControlSize.sm,
                          radius: innerCorners(radius, padding),
                          style: style,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// How one segment looks.
class _Segment extends StatelessWidget {
  final String label;
  final Widget? icon;
  final bool selected;
  final bool hovered;
  final bool focused;
  final bool isSm;
  final BorderRadius radius;
  final RefractionSegmentedControlStyle? style;

  const _Segment({
    required this.label,
    required this.icon,
    required this.selected,
    required this.hovered,
    required this.focused,
    required this.isSm,
    required this.radius,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final type = data.resolvedTypography;
    final borderWidth = style?.borderWidth ?? data.borderWidth;

    final foreground = selected
        ? style?.selectedForeground ?? colors.foreground
        : hovered
        ? style?.hoverForeground ?? style?.foreground ?? colors.foreground
        : style?.foreground ?? colors.mutedForeground;
    final fill = selected
        ? style?.selectedBackground ?? colors.background
        : hovered
        ? style?.hoverBackground ?? colors.background.withValues(alpha: 0.5)
        : Colors.transparent;

    return AnimatedContainer(
      duration: motionOf(context),
      curve: data.motionCurve,
      constraints: BoxConstraints(
        minHeight: style?.segmentHeight ?? (isSm ? 24 : data.controlHeightSm),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: math.max(
          0,
          (style?.segmentPadding ?? (isSm ? 10 : data.spacingMd)) - borderWidth,
        ),
      ),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: radius,
        // Every segment has the outline, so none moves when it is selected.
        // Without a width it would still be drawn, as thin as the screen can.
        border: borderWidth > 0
            ? Border.all(
                color: selected
                    ? style?.selectedBorderColor ?? colors.border
                    : Colors.transparent,
                width: borderWidth,
              )
            : null,
        boxShadow: selected ? style?.selectedShadow ?? data.elevationSm : null,
      ),
      foregroundDecoration: focusRing(
        shown: focused,
        color: style?.focusRingColor ?? colors.ring,
        width: data.focusRingWidth,
        borderRadius: radius,
        // On the segment's own edge: the next one is right beside it.
        gap: -data.focusRingWidth,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: style?.gap ?? 6,
        children: [
          if (icon case final icon?)
            IconTheme.merge(
              data: IconThemeData(
                color: foreground,
                size: style?.iconSize ?? (isSm ? 14 : 16),
              ),
              child: icon,
            ),
          Flexible(
            // The segment has said it already.
            child: ExcludeSemantics(
              child: Text(
                label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: (isSm ? type.caption : type.body)
                    .copyWith(fontWeight: type.label.fontWeight)
                    .merge(style?.textStyle)
                    .copyWith(color: foreground),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
