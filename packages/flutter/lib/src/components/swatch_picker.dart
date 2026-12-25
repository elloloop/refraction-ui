import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../internal/choice_area.dart';
import '../internal/choice_keys.dart';
import '../theme/hsl_color.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';

/// The look of a [RefractionSwatchPicker], down to the pixel. What a field
/// leaves out comes from the theme's tokens.
class RefractionSwatchPickerStyle
    extends RefractionComponentStyle<RefractionSwatchPickerStyle> {
  /// The ring around the chosen swatch.
  final Color? ringColor;

  /// The ring around the swatch under the pointer.
  final Color? hoverRingColor;

  /// The ring around the swatch that has the keyboard's focus.
  final Color? focusRingColor;

  /// The line around a swatch, which keeps a colour like that of the page
  /// from being lost in it.
  final Color? edgeColor;

  /// The tick. Without it the tick has whichever of the theme's background and
  /// foreground is seen on the colour.
  final Color? checkColor;

  /// The width of the rings.
  final double? ringWidth;

  /// The room between a swatch and its ring.
  final double? ringGap;

  /// The width and height of a swatch. The tick grows with it.
  final double? size;

  /// The room between the rings of two swatches.
  final double? gap;

  /// Creates a style. Everything is optional.
  const RefractionSwatchPickerStyle({
    this.ringColor,
    this.hoverRingColor,
    this.focusRingColor,
    this.edgeColor,
    this.checkColor,
    this.ringWidth,
    this.ringGap,
    this.size,
    this.gap,
  });

  @override
  RefractionSwatchPickerStyle merge(RefractionSwatchPickerStyle? other) {
    if (other == null) return this;
    return RefractionSwatchPickerStyle(
      ringColor: ringColor ?? other.ringColor,
      hoverRingColor: hoverRingColor ?? other.hoverRingColor,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      edgeColor: edgeColor ?? other.edgeColor,
      checkColor: checkColor ?? other.checkColor,
      ringWidth: ringWidth ?? other.ringWidth,
      ringGap: ringGap ?? other.ringGap,
      size: size ?? other.size,
      gap: gap ?? other.gap,
    );
  }
}

/// One colour offered by a [RefractionSwatchPicker].
///
/// ```dart
/// RefractionSwatchOption(
///   value: 'primary',
///   label: 'Primary',
///   color: context.refractionColors.primary,
/// );
/// ```
class RefractionSwatchOption<T> {
  /// What [RefractionSwatchPicker.onChanged] is called with when a person
  /// chooses this colour.
  final T value;

  /// The colour's name, read out by a screen reader and shown as a tooltip.
  final String label;

  /// The colour of its swatch: a token such as
  /// `context.refractionColors.primary`, so that it follows the theme.
  final Color color;

  /// Describes one colour on offer.
  const RefractionSwatchOption({
    required this.value,
    required this.label,
    required this.color,
  });
}

/// One colour from a few, as round swatches.
///
/// It is a group of radios: Tab reaches the chosen swatch, the arrow keys
/// move between the colours and choose as they go, and a screen reader says
/// the name of each. `RefractionSwatchPicker` is the Flutter analogue of the
/// `SwatchPicker` component from the React Refraction UI package.
///
/// ```dart
/// String colour = 'primary';
///
/// RefractionSwatchPicker<String>(
///   label: 'Label colour',
///   value: colour,
///   onChanged: (next) => setState(() => colour = next),
///   options: [
///     RefractionSwatchOption(
///       value: 'neutral',
///       label: 'Neutral',
///       color: context.refractionColors.mutedForeground,
///     ),
///     RefractionSwatchOption(
///       value: 'primary',
///       label: 'Primary',
///       color: context.refractionColors.primary,
///     ),
///   ],
/// );
/// ```
///
/// See also:
///
///  * [RefractionSwatchOption], the data type accepted by [options].
class RefractionSwatchPicker<T> extends StatefulWidget {
  /// The group's accessible name, such as "Colour".
  final String label;

  /// The colours on offer, in order.
  final List<RefractionSwatchOption<T>> options;

  /// The chosen colour. When no option has it, the first is shown as chosen.
  final T value;

  /// Called with the colour a person chose.
  final ValueChanged<T> onChanged;

  /// Offers nothing to choose: the swatches are faded and take no input.
  final bool disabled;

  /// The look of this one picker, before the theme's own swatch picker style.
  final RefractionSwatchPickerStyle? style;

  /// Creates a picker of one colour among [options].
  const RefractionSwatchPicker({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.disabled = false,
    this.style,
  });

  @override
  State<RefractionSwatchPicker<T>> createState() =>
      _RefractionSwatchPickerState<T>();
}

class _RefractionSwatchPickerState<T> extends State<RefractionSwatchPicker<T>> {
  final _keys = ChoiceKeys();

  @override
  void dispose() {
    _keys.dispose();
    super.dispose();
  }

  int get _chosen {
    final index = widget.options.indexWhere(
      (option) => option.value == widget.value,
    );
    return index < 0 ? 0 : index;
  }

  void _choose(int index) {
    final value = widget.options[index].value;
    if (value != widget.value) widget.onChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final gap = style?.gap ?? data.spacingXs;
    final chosen = _chosen;
    _keys.update(count: widget.options.length, chosen: chosen);

    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.radioGroup,
      label: widget.label,
      child: ChoiceKeyListener(
        onKeyEvent: (_, event) => _keys.onKey(
          event,
          direction: Directionality.of(context),
          onMove: _choose,
        ),
        child: Opacity(
          opacity: widget.disabled ? data.disabledOpacity : 1,
          child: Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final (index, option) in widget.options.indexed)
                MergeSemantics(
                  child: Semantics(
                    inMutuallyExclusiveGroup: true,
                    checked: index == chosen,
                    enabled: !widget.disabled,
                    label: option.label,
                    child: Tooltip(
                      message: option.label,
                      excludeFromSemantics: true,
                      child: ChoiceArea(
                        disabled: widget.disabled,
                        focusNode: _keys[index],
                        onPressed: () => _choose(index),
                        builder: (context, hovered, focused) => _Swatch(
                          color: option.color,
                          chosen: index == chosen,
                          hovered: hovered,
                          focused: focused,
                          data: data,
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
    );
  }
}

/// How one colour looks.
class _Swatch extends StatelessWidget {
  final Color color;
  final bool chosen;
  final bool hovered;
  final bool focused;
  final RefractionThemeData data;
  final RefractionSwatchPickerStyle? style;

  const _Swatch({
    required this.color,
    required this.chosen,
    required this.hovered,
    required this.focused,
    required this.data,
    required this.style,
  });

  /// A tick that is seen on [color], which may be any color at all.
  Color get _checkColor {
    final colors = data.colors;
    final fill = Color.alphaBlend(color, colors.background);
    final light = ColorMath.contrast(colors.background, fill);
    return light >= 3 || light >= ColorMath.contrast(colors.foreground, fill)
        ? colors.background
        : colors.foreground;
  }

  @override
  Widget build(BuildContext context) {
    final colors = data.colors;
    final size = style?.size ?? 28;
    final ringWidth = style?.ringWidth ?? 2;
    final focusRing = style?.focusRingColor ?? colors.ring;
    final ring = focused
        ? focusRing
        : chosen
        ? style?.ringColor ?? colors.foreground
        : hovered
        ? style?.hoverRingColor ?? colors.mutedForeground.withValues(alpha: 0.6)
        : Colors.transparent;

    return Container(
      // The ring stands off the swatch, so the gap shows what is behind.
      padding: EdgeInsets.all(style?.ringGap ?? 2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ring, width: ringWidth),
      ),
      // The chosen swatch has a ring already, so the focus also widens it.
      foregroundDecoration: focused
          ? BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: focusRing.withValues(alpha: 0.35),
                width: data.focusRingWidth,
                strokeAlign: BorderSide.strokeAlignOutside,
              ),
            )
          : null,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        foregroundDecoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color:
                style?.edgeColor ?? colors.foreground.withValues(alpha: 0.15),
          ),
        ),
        child: chosen
            ? Icon(
                Icons.check,
                size: size * 4 / 7,
                color: style?.checkColor ?? _checkColor,
              )
            : null,
      ),
    );
  }
}
