import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../internal/choice_area.dart';
import '../internal/choice_keys.dart';
import '../internal/corrected_style.dart';
import '../internal/fill_or_scroll.dart';
import '../internal/focus_ring.dart';
import '../internal/inner_corners.dart';
import '../internal/pointer_focus.dart';
import '../internal/raised_fill.dart';
import '../internal/segment_row.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'field.dart';

/// The look of a [RefractionSegmentedControl], down to the pixel. What a field
/// leaves out comes from the theme's tokens. [sizes] corrects single sizes, and
/// wins over the fields beside it.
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

  /// The corners of the track.
  final BorderRadius? borderRadius;

  /// The corners of a segment. Left out they follow those of the track.
  final BorderRadius? segmentBorderRadius;

  /// The room between the track's edge and the segments.
  final double? padding;

  /// The least height of a segment. Text that is scaled up may need more.
  final double? segmentHeight;

  /// The room left and right in a segment.
  final double? segmentPadding;

  /// The room between two segments.
  final double? segmentGap;

  /// The room between an icon and its label.
  final double? gap;

  /// The width and height of an icon.
  final double? iconSize;

  /// The labels, on top of the theme's. Their colors are [foreground] and
  /// [selectedForeground].
  final TextStyle? textStyle;

  /// How long a change of color takes.
  final Duration? duration;

  /// The opacity of a segment that is off.
  final double? disabledOpacity;

  /// Corrections for single sizes.
  final Map<RefractionSegmentedControlSize, RefractionSegmentedControlStyle>
  sizes;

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
    this.segmentBorderRadius,
    this.padding,
    this.segmentHeight,
    this.segmentPadding,
    this.segmentGap,
    this.gap,
    this.iconSize,
    this.textStyle,
    this.duration,
    this.disabledOpacity,
    this.sizes = const {},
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
      segmentBorderRadius: segmentBorderRadius ?? other.segmentBorderRadius,
      padding: padding ?? other.padding,
      segmentHeight: segmentHeight ?? other.segmentHeight,
      segmentPadding: segmentPadding ?? other.segmentPadding,
      segmentGap: segmentGap ?? other.segmentGap,
      gap: gap ?? other.gap,
      iconSize: iconSize ?? other.iconSize,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      duration: duration ?? other.duration,
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
      sizes: sizes.isEmpty ? other.sizes : sizes,
    );
  }

  /// The style of one control: its size's corrections, then the fields that
  /// hold for every size.
  RefractionSegmentedControlStyle of(RefractionSegmentedControlSize size) =>
      sizes[size]?.merge(this) ?? this;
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

  /// Whether [label] is drawn. Without it the segment is its [icon] alone, and
  /// the label is what a screen reader says.
  final bool showLabel;

  /// Whether the segment takes no press and looks faded.
  final bool disabled;

  /// Creates a [RefractionSegmentedControlItem].
  const RefractionSegmentedControlItem({
    required this.value,
    required this.label,
    this.icon,
    this.showLabel = true,
    this.disabled = false,
  }) : assert(
         showLabel || icon != null,
         'A segment without a label that is drawn needs an icon.',
       );
}

/// A few choices side by side of which one is selected, with radio semantics.
///
/// Mirrors the React/Astro `SegmentedControl`: an animated active segment,
/// `sm`/`md` sizes, controlled ([value]) and uncontrolled ([initialValue])
/// usage, and roving keyboard navigation — Tab stops at it once, arrow keys
/// wrap, Home/End jump to the ends. In a [RefractionField] it has the label of
/// that for its name.
///
/// It is as wide as its labels. Given more room the segments share it, and in
/// less room it scrolls.
///
/// ```dart
/// RefractionSegmentedControl<String>(
///   value: view,
///   onChanged: (v) => setState(() => view = v),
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
  /// the parent must update it via [onChanged].
  final T? value;

  /// Initial selected value for uncontrolled usage. Ignored when [value] is
  /// non-null. Without either no segment is selected at first.
  final T? initialValue;

  /// Called with the newly selected value.
  final ValueChanged<T>? onChanged;

  /// The old name of [onChanged].
  @Deprecated('Use onChanged')
  final ValueChanged<T>? onValueChange;

  /// Visual size of the control.
  final RefractionSegmentedControlSize size;

  /// What the control chooses, for a screen reader, such as "View". In a
  /// [RefractionField] it is the label of the field.
  final String? semanticLabel;

  /// Whether the segments are the tabs of a panel: a screen reader then says
  /// a tab bar with one tab selected, and not a choice of radios. The panel is
  /// the caller's to draw and to say.
  final bool tabs;

  /// The look of this one control, before the theme's own segmented control
  /// style.
  final RefractionSegmentedControlStyle? style;

  /// Creates a [RefractionSegmentedControl].
  const RefractionSegmentedControl({
    super.key,
    required this.items,
    this.value,
    this.initialValue,
    this.onChanged,
    @Deprecated('Use onChanged') this.onValueChange,
    this.size = RefractionSegmentedControlSize.md,
    this.semanticLabel,
    this.tabs = false,
    this.style,
  });

  @override
  State<RefractionSegmentedControl<T>> createState() =>
      _RefractionSegmentedControlState<T>();
}

class _RefractionSegmentedControlState<T>
    extends State<RefractionSegmentedControl<T>> {
  late T? _internalValue = widget.initialValue;
  final _keys = ChoiceKeys();

  bool get _isControlled => widget.value != null;
  T? get _selected => _isControlled ? widget.value : _internalValue;

  @override
  void dispose() {
    _keys.dispose();
    super.dispose();
  }

  void _select(int index) {
    final value = widget.items[index].value;
    if (!_isControlled) setState(() => _internalValue = value);
    (widget.onChanged ?? widget.onValueChange)?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final style = correctedStyle(
      context,
      widget.style,
      (style) => style.of(widget.size),
    );
    final radius = style?.borderRadius ?? BorderRadius.circular(data.radiusMd);
    final padding = style?.padding ?? data.spacingXs;
    final items = widget.items;
    _keys.update(
      count: items.length,
      chosen: items.indexWhere((item) => item.value == _selected),
      enabled: (index) => !items[index].disabled,
    );

    return RefractionFieldControl.group(
      role: widget.tabs ? SemanticsRole.none : SemanticsRole.radioGroup,
      label: widget.semanticLabel,
      child: ChoiceKeyListener(
        onKeyEvent: (_, event) => _keys.onKey(
          event,
          direction: Directionality.of(context),
          onMove: _select,
        ),
        child: PointerFocus(
          builder: (context, pressed) => Container(
            padding: EdgeInsets.all(padding),
            // What scrolls is cut at the round corners too.
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: style?.background ?? data.colors.muted,
              borderRadius: radius,
            ),
            child: FillOrScroll(
              child: _tabBar(
                SegmentRow(
                  spacing: style?.segmentGap ?? data.spacingXs,
                  equal: widget.tabs,
                  children: [
                    for (final (index, item) in items.indexed)
                      MergeSemantics(
                        child: Semantics(
                          role: widget.tabs ? SemanticsRole.tab : null,
                          inMutuallyExclusiveGroup: widget.tabs ? null : true,
                          checked: widget.tabs ? null : item.value == _selected,
                          selected: widget.tabs
                              ? item.value == _selected
                              : null,
                          enabled: !item.disabled,
                          label: item.label,
                          child: ChoiceArea(
                            disabled: item.disabled,
                            focusNode: _keys[index],
                            onPressed: () => _select(index),
                            builder: (context, hovered, focused) => Opacity(
                              opacity: item.disabled
                                  ? style?.disabledOpacity ??
                                        data.disabledOpacity
                                  : 1,
                              child: _Segment(
                                label: item.showLabel ? item.label : null,
                                icon: item.icon,
                                selected: item.value == _selected,
                                hovered: hovered,
                                focused: focused && !pressed,
                                isSm:
                                    widget.size ==
                                    RefractionSegmentedControlSize.sm,
                                radius:
                                    style?.segmentBorderRadius ??
                                    innerCorners(radius, padding),
                                style: style,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The row as a tab bar, inside what scrolls: its tabs must be its own.
  // A tab bar without a tab is refused by the semantics tree.
  Widget _tabBar(Widget row) => widget.tabs && widget.items.isNotEmpty
      ? Semantics(
          container: true,
          explicitChildNodes: true,
          role: SemanticsRole.tabBar,
          child: row,
        )
      : row;
}

/// How one segment looks.
class _Segment extends StatelessWidget {
  final String? label;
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
        ? style?.selectedBackground ??
              raisedFill(colors, style?.background ?? colors.muted)
        : hovered
        ? style?.hoverBackground ?? raisedHoverFill(colors)
        : Colors.transparent;

    return AnimatedContainer(
      duration: motionOf(context, style?.duration),
      curve: data.motionCurve,
      constraints: BoxConstraints(
        minHeight: style?.segmentHeight ?? (isSm ? 24 : data.controlHeightSm),
      ),
      padding: EdgeInsets.symmetric(
        // The box adds its outline to this.
        horizontal: style?.segmentPadding ?? (isSm ? 10 : data.spacingMd),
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
        // Close around it: the next one is not far.
        gap: 0,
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
          // The segment has said it already.
          if (label case final label?)
            ExcludeSemantics(
              child: Text(
                label,
                maxLines: 1,
                softWrap: false,
                style: (isSm ? type.caption : type.body)
                    .copyWith(fontWeight: type.label.fontWeight)
                    .merge(style?.textStyle)
                    .copyWith(color: foreground),
              ),
            ),
        ],
      ),
    );
  }
}
