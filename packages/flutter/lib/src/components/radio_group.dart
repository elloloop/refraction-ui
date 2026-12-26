import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../internal/choice_keys.dart';
import '../internal/choice_mark.dart';
import '../internal/field_status.dart';
import '../internal/press_look.dart';
import '../internal/touch_area.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'field.dart';
import 'radio.dart';

/// The look of a [RefractionRadioGroup], down to the pixel. What a field
/// leaves out comes from the theme's tokens.
class RefractionRadioGroupStyle
    extends RefractionComponentStyle<RefractionRadioGroupStyle> {
  /// The circles, on top of the theme's own [RefractionRadioStyle]. How long a
  /// change of color takes and how faint a disabled option is come from it too.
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

  /// The room between two options, one below the other.
  final double? itemGap;

  /// The room between two options, side by side.
  final double? horizontalItemGap;

  /// Creates a style. Everything is optional.
  const RefractionRadioGroupStyle({
    this.radio,
    this.foreground,
    this.descriptionColor,
    this.textStyle,
    this.descriptionStyle,
    this.gap,
    this.itemGap,
    this.horizontalItemGap,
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
      horizontalItemGap: horizontalItemGap ?? other.horizontalItemGap,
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

/// A few options, all in sight, of which a person chooses one. A
/// `RefractionSelect` fits a longer list.
///
/// `RefractionRadioGroup` is the Flutter analogue of the
/// `RefractionRadioGroup` component from the React and Astro
/// Refraction UI packages (a shadcn-equivalent pattern). Selection is
/// driven by [groupValue] — the item whose [RefractionRadioItem.value]
/// equals this is rendered as selected. With an [initialValue] the group keeps
/// the choice by itself.
///
/// Tab stops at the group once, at the selected option; the arrow keys, Home
/// and End select another. A finger between two options presses the nearer one,
/// and one just above the first or below the last presses that.
///
/// In a [RefractionField] the group has the label of that for its name, and its
/// circles are outlined while the field has an error.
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

  /// The option that is chosen at first, in a group that keeps the choice by
  /// itself. Such a group has no [groupValue].
  final T? initialValue;

  /// Called with the new value when the user picks a different option.
  ///
  /// A group without it is disabled, unless it keeps the choice by itself.
  final ValueChanged<T?>? onChanged;

  /// Turns every option off.
  final bool disabled;

  /// Whether the choice is wrong or missing: the circles are outlined, and a
  /// screen reader says so. It is also while the [RefractionField] around the
  /// group has an error.
  final bool invalid;

  /// Whether the options are one below the other, or side by side, for a few
  /// short ones. Those go on in the next line where there is no room.
  final Axis orientation;

  /// What the group is, for a screen reader, such as the question above it. In
  /// a [RefractionField] it is the label of the field.
  final String? semanticLabel;

  /// The look of this one group, before the theme's own radio group style.
  final RefractionRadioGroupStyle? style;

  /// Creates a radio group with the supplied [items].
  const RefractionRadioGroup({
    super.key,
    required this.items,
    this.groupValue,
    this.initialValue,
    this.onChanged,
    this.disabled = false,
    this.invalid = false,
    this.orientation = Axis.vertical,
    this.semanticLabel,
    this.style,
  }) : assert(
         groupValue == null || initialValue == null,
         'A group that keeps the choice by itself has no groupValue.',
       );

  @override
  State<RefractionRadioGroup<T>> createState() =>
      _RefractionRadioGroupState<T>();
}

class _RefractionRadioGroupState<T> extends State<RefractionRadioGroup<T>> {
  final _keys = ChoiceKeys();
  late T? _own = widget.initialValue;

  bool get _keepsChoice => widget.initialValue != null;

  T? get _chosen => _keepsChoice ? _own : widget.groupValue;

  @override
  void dispose() {
    _keys.dispose();
    super.dispose();
  }

  bool _isEnabled(int index) =>
      !widget.disabled &&
      !widget.items[index].disabled &&
      (widget.onChanged != null || _keepsChoice);

  void _choose(int index) {
    final value = widget.items[index].value;
    if (_keepsChoice) setState(() => _own = value);
    widget.onChanged?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final type = data.resolvedTypography;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final radio = RefractionComponentStyle.resolve(context, style?.radio);
    final items = widget.items;
    final vertical = widget.orientation == Axis.vertical;
    final itemGap = style?.itemGap ?? data.spacingMd;
    final invalid = widget.invalid || FieldStatus.invalidOf(context);
    _keys.update(
      count: items.length,
      chosen: items.indexWhere((item) => item.value == _chosen),
      enabled: _isEnabled,
    );

    final labelStyle = type.body
        .merge(style?.textStyle)
        .copyWith(color: style?.foreground ?? colors.foreground);
    final descriptionStyle = type.body
        .merge(style?.descriptionStyle)
        .copyWith(color: style?.descriptionColor ?? colors.mutedForeground);

    final line =
        MediaQuery.textScalerOf(context).scale(labelStyle.fontSize!) *
        (labelStyle.height ?? 1);

    final options = [
      for (final (index, item) in items.indexed)
        TouchArea(
          least: _touchHeight,
          child: MergeSemantics(
            child: Semantics(
              inMutuallyExclusiveGroup: true,
              checked: item.value == _chosen,
              enabled: _isEnabled(index),
              child: ChoiceLook(
                disabled: !_isEnabled(index),
                focusNode: _keys[index],
                onPressed: () => _choose(index),
                builder: (context, hovered, focused, pressed) => Opacity(
                  opacity: _isEnabled(index)
                      ? 1
                      : radio?.disabledOpacity ?? data.disabledOpacity,
                  child: Row(
                    // One below the other, a press beside a short text chooses
                    // the option too.
                    mainAxisSize: vertical
                        ? MainAxisSize.max
                        : MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: style?.gap ?? data.spacingSm,
                    children: [
                      OnFirstLine(
                        style: labelStyle,
                        child: RadioMark(
                          chosen: item.value == _chosen,
                          stateColor: invalid
                              ? radio?.invalidColor ?? colors.destructiveText
                              : null,
                          hovered: hovered,
                          focused: focused,
                          pressed: pressed,
                          style: radio,
                        ),
                      ),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.label, style: labelStyle),
                            if (item.description case final description?)
                              Text(description, style: descriptionStyle),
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
    ];

    return TouchArea(
      least: 0,
      reach: math.max(0, (_touchHeight - line) / 2),
      child: RefractionFieldControl.group(
        role: SemanticsRole.radioGroup,
        label: widget.semanticLabel,
        invalid: widget.invalid,
        child: ChoiceKeyListener(
          onKeyEvent: (_, event) => _keys.onKey(
            event,
            direction: Directionality.of(context),
            onMove: _choose,
          ),
          child: vertical
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: itemGap,
                  children: options,
                )
              : Wrap(
                  spacing: style?.horizontalItemGap ?? _horizontalItemGap,
                  runSpacing: itemGap,
                  children: options,
                ),
        ),
      ),
    );
  }
}

/// How high an option is to a finger, where another one is not nearer.
const double _touchHeight = 44;

/// The room between two options, side by side.
const double _horizontalItemGap = 20;
