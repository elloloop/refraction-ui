import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../internal/choice_area.dart';
import '../internal/choice_keys.dart';
import '../internal/choice_mark.dart';
import '../internal/focus_ring.dart';
import '../internal/tooltip_host.dart';
import '../internal/tooltip_look.dart';
import '../internal/touch_area.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'field.dart';

/// The look of a [RefractionSwatchPicker], down to the pixel. What a field
/// leaves out comes from the theme's tokens.
class RefractionSwatchPickerStyle
    extends RefractionComponentStyle<RefractionSwatchPickerStyle> {
  /// The ring around the chosen swatch.
  final Color? ringColor;

  /// The ring around the swatch under the pointer.
  final Color? hoverRingColor;

  /// The ring around the swatch that has the keyboard's focus. It is outside of
  /// the ring of the chosen one, so that both are seen.
  final Color? focusRingColor;

  /// The line around a swatch, which keeps a colour like that of the page
  /// from being lost in it.
  final Color? edgeColor;

  /// The tick. Defaults to the theme's background.
  final Color? checkColor;

  /// The edge around the tick, which shows it on a swatch of its own colour.
  /// Defaults to most of the theme's foreground.
  final Color? checkEdgeColor;

  /// The corners of a swatch, which is round by default. The rings follow them.
  final BorderRadius? borderRadius;

  /// The width of the ring around the chosen swatch.
  final double? ringWidth;

  /// The room between a swatch and its ring.
  final double? ringGap;

  /// The width and height of a swatch. The tick grows with it.
  final double? size;

  /// The room between the rings of two swatches.
  final double? gap;

  /// How long a ring takes to appear.
  final Duration? duration;

  /// The opacity of a picker that is off.
  final double? disabledOpacity;

  /// Creates a style. Everything is optional.
  const RefractionSwatchPickerStyle({
    this.ringColor,
    this.hoverRingColor,
    this.focusRingColor,
    this.edgeColor,
    this.checkColor,
    this.checkEdgeColor,
    this.borderRadius,
    this.ringWidth,
    this.ringGap,
    this.size,
    this.gap,
    this.duration,
    this.disabledOpacity,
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
      checkEdgeColor: checkEdgeColor ?? other.checkEdgeColor,
      borderRadius: borderRadius ?? other.borderRadius,
      ringWidth: ringWidth ?? other.ringWidth,
      ringGap: ringGap ?? other.ringGap,
      size: size ?? other.size,
      gap: gap ?? other.gap,
      duration: duration ?? other.duration,
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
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
/// It is a group of radios: Tab reaches the chosen swatch, the arrow keys,
/// Home and End move between the colours and choose as they go, and a screen
/// reader says the name of each. In a [RefractionField] the group has the label
/// of that for its name. `RefractionSwatchPicker` is the Flutter analogue of the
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

/// How long the pointer rests on a swatch before its name shows.
const _nameDelay = Duration(milliseconds: 500);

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
    // The rings take no room of their own: they lie between the swatches.
    final spacing = gap + 2 * ((style?.ringGap ?? 2) + (style?.ringWidth ?? 2));
    final chosen = _chosen;
    _keys.update(count: widget.options.length, chosen: chosen);

    // Around the group too: a swatch at its edge cannot take a finger beyond
    // the group by itself.
    return TouchArea(
      child: RefractionFieldControl.group(
        role: SemanticsRole.radioGroup,
        label: widget.label,
        child: ChoiceKeyListener(
          onKeyEvent: (_, event) => _keys.onKey(
            event,
            direction: Directionality.of(context),
            onMove: _choose,
          ),
          child: Opacity(
            opacity: widget.disabled
                ? style?.disabledOpacity ?? data.disabledOpacity
                : 1,
            child: Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final (index, option) in widget.options.indexed)
                  TouchArea(
                    child: MergeSemantics(
                      child: Semantics(
                        inMutuallyExclusiveGroup: true,
                        checked: index == chosen,
                        enabled: !widget.disabled,
                        label: option.label,
                        // The library's own tooltip, as on the web. The name
                        // is said with the swatch already.
                        child: TooltipHost(
                          look: TooltipLook.of(context),
                          content: Text(option.label),
                          text: option.label,
                          waitDuration: _nameDelay,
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
                  ),
              ],
            ),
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

  @override
  Widget build(BuildContext context) {
    final colors = data.colors;
    final size = style?.size ?? 28;
    final radius =
        style?.borderRadius ?? BorderRadius.circular(data.radiusPill);
    final ringWidth = style?.ringWidth ?? 2;
    final ringGap = style?.ringGap ?? 2;
    final reach = ringGap + ringWidth;

    return DecoratedBox(
      position: DecorationPosition.foreground,
      // Around the ring of the chosen one, so that both are seen.
      decoration:
          focusRing(
            shown: focused,
            color: style?.focusRingColor ?? colors.ring,
            width: data.focusRingWidth,
            borderRadius: radius,
            gap: reach + 2,
          ) ??
          const BoxDecoration(),
      child: AnimatedContainer(
        duration: motionOf(context, style?.duration),
        curve: data.motionCurve,
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, borderRadius: radius),
        foregroundDecoration: focusRing(
          shown: true,
          color: chosen
              ? style?.ringColor ?? colors.foreground
              : hovered
              ? style?.hoverRingColor ??
                    colors.mutedForeground.withValues(alpha: 0.6)
              : Colors.transparent,
          width: ringWidth,
          borderRadius: radius,
          gap: ringGap,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color:
                  style?.edgeColor ?? colors.foreground.withValues(alpha: 0.12),
            ),
          ),
          child: chosen
              ? Center(
                  child: CustomPaint(
                    size: Size.square(size / 2),
                    // The edge under the tick: a swatch can have any
                    // colour, the tick's too.
                    painter: TickPainter(
                      style?.checkEdgeColor ??
                          colors.foreground.withValues(alpha: 0.7),
                      width: 5.5,
                    ),
                    foregroundPainter: TickPainter(
                      style?.checkColor ?? colors.background,
                    ),
                  ),
                )
              : null,
        ),
      ),
    );
  }
}
