import 'package:flutter/material.dart';

import '../internal/choice_mark.dart';
import '../internal/corrected_style.dart';
import '../internal/field_status.dart';
import '../internal/press_look.dart';
import '../internal/touch_area.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'field.dart';

/// The size of a [RefractionCheckbox].
enum RefractionCheckboxSize {
  /// 14 pixels.
  sm(14),

  /// 16 pixels.
  defaultSize(16),

  /// 20 pixels.
  lg(20);

  const RefractionCheckboxSize(this.dimension);

  /// The width and height of the box.
  final double dimension;
}

/// The look of a [RefractionCheckbox], down to the pixel. What a field leaves
/// out comes from the theme's tokens. [sizes] corrects single sizes, and wins
/// over the fields beside it.
class RefractionCheckboxStyle
    extends RefractionComponentStyle<RefractionCheckboxStyle> {
  /// The fill of the empty box.
  final Color? background;

  /// The fill of the empty box while it is held down.
  final Color? pressedBackground;

  /// The outline of the empty box.
  final Color? borderColor;

  /// The outline of the empty box under the pointer. Defaults to
  /// [borderColor].
  final Color? hoverBorderColor;

  /// The fill and the outline of the ticked box.
  final Color? checkedBackground;

  /// The fill and the outline of the ticked box under the pointer. Defaults to
  /// [checkedBackground].
  final Color? hoverCheckedBackground;

  /// The outline of a box whose choice is wrong.
  final Color? invalidColor;

  /// The tick, and the dash.
  final Color? foreground;

  /// The ring around the box that has the keyboard's focus.
  final Color? focusRingColor;

  /// The outline's width.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The width and height of the box. The tick grows with it.
  final double? size;

  /// The shadows under the box.
  final List<BoxShadow>? shadow;

  /// How long a change of color takes.
  final Duration? duration;

  /// The opacity while disabled.
  final double? disabledOpacity;

  /// Corrections for single sizes.
  final Map<RefractionCheckboxSize, RefractionCheckboxStyle> sizes;

  /// Creates a style. Everything is optional.
  const RefractionCheckboxStyle({
    this.background,
    this.pressedBackground,
    this.borderColor,
    this.hoverBorderColor,
    this.checkedBackground,
    this.hoverCheckedBackground,
    this.invalidColor,
    this.foreground,
    this.focusRingColor,
    this.borderWidth,
    this.borderRadius,
    this.size,
    this.shadow,
    this.duration,
    this.disabledOpacity,
    this.sizes = const {},
  });

  @override
  RefractionCheckboxStyle merge(RefractionCheckboxStyle? other) {
    if (other == null) return this;
    return RefractionCheckboxStyle(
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
      foreground: foreground ?? other.foreground,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      size: size ?? other.size,
      shadow: shadow ?? other.shadow,
      duration: duration ?? other.duration,
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
      sizes: sizes.isEmpty ? other.sizes : sizes,
    );
  }

  /// The style of one checkbox: its size's corrections, then the fields that
  /// hold for every size.
  RefractionCheckboxStyle of(RefractionCheckboxSize size) =>
      sizes[size]?.merge(this) ?? this;
}

/// A square checkbox styled with Refraction tokens.
///
/// Controlled by [value] and [onChanged]: when the user taps the checkbox,
/// [onChanged] is called with the toggled value (the opposite of [value]).
/// Pass `null` for [onChanged] (or set [disabled] to true) to render the
/// checkbox as non-interactive.
///
/// A finger can press it a little beside the box: the area is 44 wide and high,
/// as far as the widget around it goes. A [RefractionField] in the inline layout
/// is pressed by its label too.
///
/// Set [indeterminate] on a box that stands for several others, such as "Select
/// all", while some of them are checked and some are not.
///
/// Mirrors the shadcn-ui `Checkbox` primitive shipped in the React
/// and Astro Refraction UI packages.
///
/// ```dart
/// bool agreed = false;
///
/// StatefulBuilder(
///   builder: (context, setState) => RefractionCheckbox(
///     value: agreed,
///     onChanged: (v) => setState(() => agreed = v ?? false),
///   ),
/// )
/// ```
class RefractionCheckbox extends StatelessWidget {
  /// Current checked state.
  final bool value;

  /// Whether the box is neither checked nor unchecked: it shows a dash, and a
  /// screen reader says "partially checked". [value] does not matter then, and a
  /// press asks for `true`.
  final bool indeterminate;

  /// Whether the choice is wrong, such as terms that nobody agreed to: the outline
  /// says so, and so does a screen reader. It is also while the [RefractionField]
  /// around it has an error.
  final bool invalid;

  /// Called when the user toggles the checkbox.
  ///
  /// The argument is the new desired value (`!value`). It is typed as
  /// `bool?` for compatibility with tri-state callbacks but never null in
  /// practice.
  final ValueChanged<bool?>? onChanged;

  /// When true, the checkbox is dimmed and ignores taps.
  final bool disabled;

  /// The width and height of the box.
  final RefractionCheckboxSize size;

  /// The look of this one checkbox, before the theme's own checkbox style.
  final RefractionCheckboxStyle? style;

  /// Creates a [RefractionCheckbox].
  const RefractionCheckbox({
    super.key,
    required this.value,
    this.indeterminate = false,
    this.invalid = false,
    this.onChanged,
    this.disabled = false,
    this.size = RefractionCheckboxSize.defaultSize,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final look = correctedStyle(context, style, (style) => style.of(size));
    final onChanged = this.onChanged;
    final wrong = invalid || FieldStatus.invalidOf(context);

    return TouchArea(
      child: RefractionFieldControl(
        invalid: invalid,
        disabled: disabled,
        child: Semantics(
          checked: value && !indeterminate,
          mixed: indeterminate ? true : null,
          enabled: !disabled,
          child: SpaceOnce(
            child: ChoiceLook(
              disabled: disabled,
              onPressed: onChanged == null
                  ? null
                  : () => onChanged(indeterminate || !value),
              builder: (context, hovered, focused, pressed) => Opacity(
                opacity: disabled
                    ? look?.disabledOpacity ?? data.disabledOpacity
                    : 1,
                child: CheckMark(
                  dimension: size.dimension,
                  checked: value,
                  mixed: indeterminate,
                  stateColor: wrong
                      ? look?.invalidColor ?? data.colors.destructiveText
                      : null,
                  // Also with the pointer on the label of its field.
                  hovered:
                      hovered ||
                      (!disabled &&
                          onChanged != null &&
                          RefractionFieldControl.labelHoveredOf(context)),
                  focused: focused,
                  pressed: pressed,
                  style: look,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
