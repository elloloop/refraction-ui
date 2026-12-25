import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import '../internal/choice_keys.dart';
import '../internal/choice_mark.dart';
import '../internal/press_look.dart';
import '../internal/touch_area.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'radio.dart';

/// The look of a [RefractionRadioGroup], down to the pixel. What a field
/// leaves out comes from the theme's tokens.
class RefractionRadioGroupStyle
    extends RefractionComponentStyle<RefractionRadioGroupStyle> {
  /// The circles, on top of the theme's own [RefractionRadioStyle].
  final RefractionRadioStyle? radio;

  /// The labels.
  final Color? foreground;

  /// The descriptions.
  final Color? descriptionColor;

  /// The labels, on top of the theme's body text. Their color is [foreground].
  final TextStyle? textStyle;

  /// The descriptions, on top of the theme's body text. Their color is
  /// [descriptionColor].
  final TextStyle? descriptionStyle;

  /// The room between a circle and its label.
  final double? gap;

  /// The room between two options.
  final double? itemGap;

  /// Creates a style. Everything is optional.
  const RefractionRadioGroupStyle({
    this.radio,
    this.foreground,
    this.descriptionColor,
    this.textStyle,
    this.descriptionStyle,
    this.gap,
    this.itemGap,
  });

  @override
  RefractionRadioGroupStyle merge(RefractionRadioGroupStyle? other) {
    if (other == null) return this;
    return RefractionRadioGroupStyle(
      radio: radio?.merge(other.radio) ?? other.radio,
      foreground: foreground ?? other.foreground,
      descriptionColor: descriptionColor ?? other.descriptionColor,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      descriptionStyle:
          other.descriptionStyle?.merge(descriptionStyle) ?? descriptionStyle,
      gap: gap ?? other.gap,
      itemGap: itemGap ?? other.itemGap,
    );
  }
}

/// A single option offered by a [RefractionRadioGroup].
///
/// Each item carries a strongly typed [value] (the value reported via the
/// group's `onChanged` callback when this item is selected) plus
/// presentation metadata.
///
/// ```dart
/// const RefractionRadioItem<String>(
///   value: 'monthly',
///   label: 'Monthly',
///   description: r'$10 per month, cancel any time.',
/// );
/// ```
class RefractionRadioItem<T> {
  /// The value associated with this radio item.
  ///
  /// Reported via [RefractionRadioGroup.onChanged] when selected and
  /// compared against [RefractionRadioGroup.groupValue] to determine the
  /// selected state.
  final T value;

  /// Primary text shown next to the radio circle.
  final String label;

  /// Optional secondary text shown beneath [label] in
  /// [RefractionColors.mutedForeground].
  final String? description;

  /// When `true`, the option cannot be selected and is rendered with
  /// reduced opacity.
  final bool disabled;

  /// Creates an immutable description of a radio option.
  const RefractionRadioItem({
    required this.value,
    required this.label,
    this.description,
    this.disabled = false,
  });
}

/// A vertically stacked group of radio buttons that share a single value.
///
/// `RefractionRadioGroup` is the Flutter analogue of the
/// `RefractionRadioGroup` component from the React and Astro
/// Refraction UI packages (a shadcn-equivalent pattern). Selection is
/// driven by [groupValue] — the item whose [RefractionRadioItem.value]
/// equals this is rendered as selected.
///
/// Tab stops at the group once, at the selected option; the arrow keys, Home
/// and End select another. A finger between two options presses the nearer one,
/// and one just above the first or below the last presses that.
///
/// The widget is generic in `T`, allowing strongly typed values such as
/// enums or domain models to flow through unchanged.
///
/// ```dart
/// enum Plan { monthly, yearly }
///
/// Plan plan = Plan.monthly;
/// RefractionRadioGroup<Plan>(
///   groupValue: plan,
///   onChanged: (next) => setState(() => plan = next!),
///   items: const [
///     RefractionRadioItem(value: Plan.monthly, label: 'Monthly'),
///     RefractionRadioItem(
///       value: Plan.yearly,
///       label: 'Yearly',
///       description: 'Save 20%',
///     ),
///   ],
/// );
/// ```
///
/// See also:
///
///  * [RefractionRadioItem], the data type accepted by [items].
class RefractionRadioGroup<T> extends StatefulWidget {
  /// The options to render, in order.
  final List<RefractionRadioItem<T>> items;

  /// The currently selected value.
  ///
  /// May be `null` to indicate that no option is selected.
  final T? groupValue;

  /// Called with the new value when the user picks a different option.
  ///
  /// Set to `null` to render the entire group as read-only.
  final ValueChanged<T?>? onChanged;

  /// The look of this one group, before the theme's own radio group style.
  final RefractionRadioGroupStyle? style;

  /// Creates a radio group with the supplied [items].
  const RefractionRadioGroup({
    super.key,
    required this.items,
    required this.groupValue,
    required this.onChanged,
    this.style,
  });

  @override
  State<RefractionRadioGroup<T>> createState() =>
      _RefractionRadioGroupState<T>();
}

class _RefractionRadioGroupState<T> extends State<RefractionRadioGroup<T>> {
  final _keys = ChoiceKeys();

  @override
  void dispose() {
    _keys.dispose();
    super.dispose();
  }

  bool _isEnabled(int index) =>
      widget.onChanged != null && !widget.items[index].disabled;

  void _choose(int index) => widget.onChanged?.call(widget.items[index].value);

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final type = data.resolvedTypography;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final radio = RefractionComponentStyle.resolve(context, style?.radio);
    final items = widget.items;
    _keys.update(
      count: items.length,
      chosen: items.indexWhere((item) => item.value == widget.groupValue),
      enabled: _isEnabled,
    );

    final labelStyle = type.body
        .copyWith(fontWeight: type.label.fontWeight)
        .merge(style?.textStyle)
        .copyWith(color: style?.foreground ?? colors.foreground);
    final descriptionStyle = type.body
        .merge(style?.descriptionStyle)
        .copyWith(color: style?.descriptionColor ?? colors.mutedForeground);

    final line =
        MediaQuery.textScalerOf(context).scale(labelStyle.fontSize!) *
        (labelStyle.height ?? 1);

    return TouchArea(
      least: 0,
      reach: math.max(0, (_touchHeight - line) / 2),
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        role: SemanticsRole.radioGroup,
        child: ChoiceKeyListener(
          onKeyEvent: (_, event) => _keys.onKey(
            event,
            direction: Directionality.of(context),
            onMove: _choose,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: style?.itemGap ?? data.spacingMd,
            children: [
              for (final (index, item) in items.indexed)
                TouchArea(
                  least: _touchHeight,
                  child: MergeSemantics(
                    child: Semantics(
                      inMutuallyExclusiveGroup: true,
                      checked: item.value == widget.groupValue,
                      enabled: _isEnabled(index),
                      child: ChoiceLook(
                        disabled: !_isEnabled(index),
                        focusNode: _keys[index],
                        onPressed: () => _choose(index),
                        builder: (context, hovered, focused, pressed) =>
                            Opacity(
                              opacity: _isEnabled(index)
                                  ? 1
                                  : data.disabledOpacity,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: style?.gap ?? data.spacingMd,
                                children: [
                                  OnFirstLine(
                                    style: labelStyle,
                                    child: RadioMark(
                                      chosen: item.value == widget.groupValue,
                                      hovered: hovered,
                                      focused: focused,
                                      pressed: pressed,
                                      style: radio,
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(item.label, style: labelStyle),
                                        if (item.description
                                            case final description?)
                                          Text(
                                            description,
                                            style: descriptionStyle,
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// How high an option is to a finger, where another one is not nearer.
const double _touchHeight = 44;
