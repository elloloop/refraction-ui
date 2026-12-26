import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../internal/choice_mark.dart';
import '../internal/field_status.dart';
import '../internal/press_look.dart';
import '../internal/touch_area.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'field.dart';
import 'radio_group.dart';

/// The look of a [RefractionRadio], and of the circles in a radio group, down
/// to the pixel. What a field leaves out comes from the theme's tokens.
class RefractionRadioStyle
    extends RefractionComponentStyle<RefractionRadioStyle> {
  /// The fill of the empty circle.
  final Color? background;

  /// The fill of the empty circle while it is held down.
  final Color? pressedBackground;

  /// The outline of the empty circle.
  final Color? borderColor;

  /// The outline of the empty circle under the pointer. Defaults to
  /// [borderColor].
  final Color? hoverBorderColor;

  /// The fill and the outline of the chosen circle.
  final Color? checkedBackground;

  /// The fill and the outline of the chosen circle under the pointer. Defaults
  /// to [checkedBackground].
  final Color? hoverCheckedBackground;

  /// The outline of a circle whose choice is wrong.
  final Color? invalidColor;

  /// The dot in the chosen circle.
  final Color? dotColor;

  /// The width and height of the dot.
  final double? dotSize;

  /// The ring around the circle that has the keyboard's focus.
  final Color? focusRingColor;

  /// The outline's width.
  final double? borderWidth;

  /// The width and height of the circle.
  final double? size;

  /// How long a change of color takes.
  final Duration? duration;

  /// The opacity while disabled.
  final double? disabledOpacity;

  /// Creates a style. Everything is optional.
  const RefractionRadioStyle({
    this.background,
    this.pressedBackground,
    this.borderColor,
    this.hoverBorderColor,
    this.checkedBackground,
    this.hoverCheckedBackground,
    this.invalidColor,
    this.dotColor,
    this.dotSize,
    this.focusRingColor,
    this.borderWidth,
    this.size,
    this.duration,
    this.disabledOpacity,
  });

  @override
  RefractionRadioStyle merge(RefractionRadioStyle? other) {
    if (other == null) return this;
    return RefractionRadioStyle(
      background: background ?? other.background,
      pressedBackground: pressedBackground ?? other.pressedBackground,
      borderColor: borderColor ?? other.borderColor,
      hoverBorderColor:
          hoverBorderColor ?? borderColor ?? other.hoverBorderColor,
      checkedBackground: checkedBackground ?? other.checkedBackground,
      hoverCheckedBackground:
          hoverCheckedBackground ??
          checkedBackground ??
          other.hoverCheckedBackground,
      invalidColor: invalidColor ?? other.invalidColor,
      dotColor: dotColor ?? other.dotColor,
      dotSize: dotSize ?? other.dotSize,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      borderWidth: borderWidth ?? other.borderWidth,
      size: size ?? other.size,
      duration: duration ?? other.duration,
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
    );
  }
}

/// A standard radio button styled with Refraction tokens.
///
/// Controlled by [value] and [groupValue].
/// When [value] == [groupValue], it is selected.
/// When tapped, [onChanged] is called with [value].
///
/// It is a circle without words, for a row of a table or a card of your own. For
/// a few options with their words use a [RefractionRadioGroup], which has the
/// arrow keys too. A finger can press it a little beside the circle: the area is
/// 44 wide and high, as far as the widget around it goes.
///
/// Mirrors the shadcn-ui `RadioGroupItem` primitive.
class RefractionRadio<T> extends StatelessWidget {
  /// The value associated with this radio button.
  final T value;

  /// The currently selected value for the group.
  final T? groupValue;

  /// Called when the user selects this radio button.
  final ValueChanged<T?>? onChanged;

  /// When true, the radio button is dimmed and ignores taps.
  final bool disabled;

  /// Whether the choice is wrong or missing: the outline says so. It is also
  /// while the [RefractionField] around it has an error.
  final bool invalid;

  /// The look of this one radio button, before the theme's own radio style.
  final RefractionRadioStyle? style;

  /// Creates a [RefractionRadio].
  const RefractionRadio({
    super.key,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.disabled = false,
    this.invalid = false,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final look = RefractionComponentStyle.resolve(context, style);
    final onChanged = this.onChanged;
    final selected = value == groupValue;
    final wrong = invalid || FieldStatus.invalidOf(context);

    return TouchArea(
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: selected,
        enabled: !disabled,
        validationResult: wrong
            ? SemanticsValidationResult.invalid
            : SemanticsValidationResult.none,
        child: ChoiceLook(
          disabled: disabled,
          onPressed: onChanged == null ? null : () => onChanged(value),
          builder: (context, hovered, focused, pressed) => Opacity(
            opacity: disabled
                ? look?.disabledOpacity ?? data.disabledOpacity
                : 1,
            child: RadioMark(
              chosen: selected,
              stateColor: wrong
                  ? look?.invalidColor ?? data.colors.destructiveText
                  : null,
              hovered: hovered,
              focused: focused,
              pressed: pressed,
              style: look,
            ),
          ),
        ),
      ),
    );
  }
}
