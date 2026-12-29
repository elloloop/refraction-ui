import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../internal/button_look.dart';
import '../internal/focus_ring.dart';
import '../internal/label_tooltip.dart';
import '../internal/press_look.dart';
import '../internal/theme_measures.dart';
import '../internal/touch_area.dart';
import '../theme/refraction_category_colors.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../internal/line_icons.dart';

/// The look of a [RefractionColorChip]. Its colours are those of its category,
/// from [RefractionCategoryColors], unless [washColors], [foregroundColors] or
/// [dotColors] has another one for it.
///
/// What a field leaves out comes from the theme's tokens.
///
/// ```dart
/// const RefractionColorChipStyle(
///   dotBorderRadius: BorderRadius.all(Radius.circular(2)),
///   dotColors: {1: Color(0xFF5B3DF5)},
/// )
/// ```
class RefractionColorChipStyle
    extends RefractionComponentStyle<RefractionColorChipStyle> {
  /// The corners.
  final BorderRadius? borderRadius;

  /// The room around the content, inside the outline.
  final EdgeInsetsGeometry? padding;

  /// The room between dot, label, hint and pencil.
  final double? gap;

  /// The width and height of the dot.
  final double? dotSize;

  /// The corners of the dot, which is a circle without them.
  final BorderRadius? dotBorderRadius;

  /// The width and height of the pencil.
  final double? iconSize;

  /// The outline. It is not seen by default.
  final Color? borderColor;

  /// The outline of a chip that can be edited, under the pointer. Defaults to
  /// a faint tone of the text; while it is held down, it is the text's.
  final Color? hoverBorderColor;

  /// The width of the outline, which takes room also while it is not seen.
  final double? borderWidth;

  /// The ring of a chip that has the keyboard's focus.
  final Color? focusRingColor;

  /// The surface of a category, by its number from 1 to
  /// [RefractionCategoryColors.count].
  final Map<int, Color>? washColors;

  /// The text of a category, by its number. It must be readable on the
  /// category's surface.
  final Map<int, Color>? foregroundColors;

  /// The dot of a category, by its number.
  final Map<int, Color>? dotColors;

  /// The label, on top of the theme's text.
  final TextStyle? textStyle;

  /// The hint, on top of the label.
  final TextStyle? hintStyle;

  /// Creates a style. Everything is optional.
  const RefractionColorChipStyle({
    this.borderRadius,
    this.padding,
    this.gap,
    this.dotSize,
    this.dotBorderRadius,
    this.iconSize,
    this.borderColor,
    this.hoverBorderColor,
    this.borderWidth,
    this.focusRingColor,
    this.washColors,
    this.foregroundColors,
    this.dotColors,
    this.textStyle,
    this.hintStyle,
  });

  @override
  RefractionColorChipStyle merge(RefractionColorChipStyle? other) {
    if (other == null) return this;
    return RefractionColorChipStyle(
      borderRadius: borderRadius ?? other.borderRadius,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      dotSize: dotSize ?? other.dotSize,
      dotBorderRadius: dotBorderRadius ?? other.dotBorderRadius,
      iconSize: iconSize ?? other.iconSize,
      borderColor: borderColor ?? other.borderColor,
      hoverBorderColor: hoverBorderColor ?? other.hoverBorderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      washColors: {...?other.washColors, ...?washColors},
      foregroundColors: {...?other.foregroundColors, ...?foregroundColors},
      dotColors: {...?other.dotColors, ...?dotColors},
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      hintStyle: other.hintStyle?.merge(hintStyle) ?? hintStyle,
    );
  }
}

/// A label with a colour of its own, which tells one speaker or tag apart from
/// the others: a dot on a pale surface.
///
/// The label is always shown, so nothing depends on colour alone. With [onEdit]
/// the whole chip is one button with a pencil, which can also be pressed a
/// little beside the chip. In too little room the hint is cut short before the
/// label.
///
/// ```dart
/// RefractionColorChip(
///   label: 'Ada Lovelace',
///   dot: RefractionCategoryColors.categoryFor(speaker.id),
///   hint: 'Host',
///   onEdit: rename,
/// )
/// ```
class RefractionColorChip extends StatelessWidget {
  /// The text of the chip.
  final String label;

  /// The category of the dot, from 1 to [RefractionCategoryColors.count]. The
  /// default, also for a number that is no category, is the one that belongs
  /// to [label].
  final int? dot;

  /// The category of the surface and the text. The default, also for a number
  /// that is no category, is that of [dot].
  final int? wash;

  /// A few more words after the label.
  final String? hint;

  /// What a press does. Without it the chip is not a button.
  final VoidCallback? onEdit;

  /// The name of the button, which should hold [label] so that a person can say
  /// what they see. The default is "Edit" and the label.
  final String? editLabel;

  /// The tooltip of the button. The default is [editLabel]; an empty one turns
  /// the tooltip off.
  final String? editTooltip;

  /// The look of this one chip. What it leaves out comes from the
  /// [RefractionColorChipStyle] of the theme, and then from its tokens.
  final RefractionColorChipStyle? style;

  /// Creates a chip.
  const RefractionColorChip({
    super.key,
    required this.label,
    this.dot,
    this.wash,
    this.hint,
    this.onEdit,
    this.editLabel,
    this.editTooltip,
    this.style,
  });

  Widget _chip(
    BuildContext context, {
    bool hovered = false,
    bool focused = false,
    bool pressed = false,
  }) {
    final theme = context.refractionTheme;
    final look = RefractionComponentStyle.resolve(context, style);
    final dot =
        _category(this.dot) ?? RefractionCategoryColors.categoryFor(label);
    final wash = _category(this.wash) ?? dot;
    final colors = RefractionCategoryColors.of(context, wash);
    final foreground = look?.foregroundColors?[wash] ?? colors.foreground;
    final radius =
        look?.borderRadius ?? BorderRadius.circular(theme.radiusPill);
    final dotSize = look?.dotSize ?? theme.spacingSm;
    final gap = look?.gap ?? theme.spacingXs * 1.5;
    final text = theme.resolvedTypography.caption
        .copyWith(color: foreground, fontWeight: FontWeight.w500, height: 4 / 3)
        .merge(look?.textStyle);
    final border = pressed
        ? text.color
        : hovered
        ? look?.hoverBorderColor ?? text.color?.withValues(alpha: 0.4)
        : look?.borderColor;
    final padding =
        look?.padding ??
        EdgeInsets.symmetric(
          horizontal: theme.spacingXs * 2.5,
          vertical: theme.spacingXs / 2,
        );
    final decoration = BoxDecoration(
      color: look?.washColors?[wash] ?? colors.wash,
      borderRadius: radius,
      border: Border.all(
        color: border ?? Colors.transparent,
        width: look?.borderWidth ?? theme.lineWidth,
      ),
    );
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: gap,
      children: [
        Container(
          width: dotSize,
          height: dotSize,
          decoration: BoxDecoration(
            color:
                look?.dotColors?[dot] ??
                RefractionCategoryColors.of(context, dot).dot,
            shape: look?.dotBorderRadius == null
                ? BoxShape.circle
                : BoxShape.rectangle,
            borderRadius: look?.dotBorderRadius,
          ),
        ),
        Flexible(child: _words(text, look?.hintStyle, gap)),
        if (onEdit != null)
          AnimatedOpacity(
            // Quiet until the chip is pointed at.
            opacity: hovered || focused || pressed ? 1 : 0.7,
            duration: motionOf(context),
            curve: theme.motionCurve,
            child: RefractionIcon(
              RefractionIcons.edit,
              size: look?.iconSize ?? theme.spacingMd,
              color: text.color,
            ),
          ),
      ],
    );
    if (onEdit == null) {
      return Container(
        padding: padding,
        decoration: decoration,
        child: content,
      );
    }
    return ButtonBox(
      padding: padding,
      decoration: decoration,
      focusRing: focused ? look?.focusRingColor ?? theme.colors.ring : null,
      child: content,
    );
  }

  /// The label, and the hint after it, on one line: the end of it goes first.
  Widget _words(TextStyle text, TextStyle? hintStyle, double gap) {
    final hint = _hint;
    if (hint == null) {
      return Text(
        label,
        style: text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }
    // The dot has some room of its own on both sides.
    final room = WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: SizedBox(width: math.max(0, gap - 2)),
    );
    return Text.rich(
      TextSpan(
        style: text,
        children: [
          TextSpan(text: label),
          room,
          TextSpan(
            text: '·',
            style: TextStyle(color: text.color?.withValues(alpha: 0.6)),
          ),
          room,
          TextSpan(
            text: hint,
            style: const TextStyle(
              fontWeight: FontWeight.w400,
            ).merge(hintStyle),
          ),
        ],
      ),
      semanticsLabel: '$label, $hint',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  /// [number], if it is that of a category. A number may come from data, which
  /// must not take the chip down.
  static int? _category(int? number) =>
      number != null && number >= 1 && number <= RefractionCategoryColors.count
      ? number
      : null;

  static String? _orNull(String? text) =>
      text == null || text.trim().isEmpty ? null : text;

  String? get _hint => _orNull(hint);

  @override
  Widget build(BuildContext context) {
    if (onEdit == null) return MergeSemantics(child: _chip(context));

    final name = _orNull(editLabel) ?? 'Edit $label';
    final tooltip = editTooltip == null ? name : _orNull(editTooltip);
    final description = [
      ?_hint,
      if (tooltip != null && tooltip != name) tooltip,
    ].join(', ');
    return TouchArea(
      // As in a web page, where the pointer has the same room.
      mouse: true,
      child: LabelTooltip(
        label: tooltip ?? name,
        enabled: tooltip != null,
        child: PressLook(
          onPressed: onEdit,
          semanticHint: description.isEmpty ? null : description,
          builder: (context, hovered, focused, pressed) => Semantics(
            label: name,
            child: ExcludeSemantics(
              child: _chip(
                context,
                hovered: hovered,
                focused: focused,
                pressed: pressed,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
