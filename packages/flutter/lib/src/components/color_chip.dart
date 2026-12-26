import 'package:flutter/material.dart';
import '../internal/label_tooltip.dart';
import '../internal/press_look.dart';
import '../theme/refraction_category_colors.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of a [RefractionColorChip]. Its colours are those of its category.
///
/// What a field leaves out comes from the theme's tokens.
class RefractionColorChipStyle
    extends RefractionComponentStyle<RefractionColorChipStyle> {
  /// The corners.
  final BorderRadius? borderRadius;

  /// The room around the content.
  final EdgeInsetsGeometry? padding;

  /// The room between dot, label, hint and pencil.
  final double? gap;

  /// The width and height of the dot.
  final double? dotSize;

  /// The width and height of the pencil.
  final double? iconSize;

  /// The outline. There is none by default.
  final Color? borderColor;

  /// The outline of a chip that can be edited, under the pointer. Defaults to
  /// a faint tone of the text; while it is held down, it is the text's.
  final Color? hoverBorderColor;

  /// The ring of a chip that has the keyboard's focus.
  final Color? focusRingColor;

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
    this.iconSize,
    this.borderColor,
    this.hoverBorderColor,
    this.focusRingColor,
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
      iconSize: iconSize ?? other.iconSize,
      borderColor: borderColor ?? other.borderColor,
      hoverBorderColor: hoverBorderColor ?? other.hoverBorderColor,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      hintStyle: other.hintStyle?.merge(hintStyle) ?? hintStyle,
    );
  }
}

/// A label with a colour of its own, which tells one speaker or tag apart from
/// the others: a dot on a pale surface.
///
/// The label is always shown, so nothing depends on colour alone. With [onEdit]
/// the whole chip is one button.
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
  /// default is the one that belongs to [label].
  final int? dot;

  /// The category of the surface and the text. The default is that of [dot].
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

  static const double _minTapTarget = 44;

  Widget _chip(
    BuildContext context, {
    bool hovered = false,
    bool focused = false,
    bool pressed = false,
  }) {
    final theme = context.refractionTheme;
    final dot = this.dot ?? RefractionCategoryColors.categoryFor(label);
    final surface = RefractionCategoryColors.of(context, wash ?? dot);
    final hint = _hint;
    final look = RefractionComponentStyle.resolve(context, style);
    final radius =
        look?.borderRadius ?? BorderRadius.circular(theme.radiusPill);
    final dotSize = look?.dotSize ?? theme.spacingSm;
    final text = theme.resolvedTypography.caption
        .copyWith(
          color: surface.foreground,
          fontWeight: FontWeight.w500,
          height: 4 / 3,
        )
        .merge(look?.textStyle);
    final border = focused
        ? look?.focusRingColor ?? theme.colors.ring
        : pressed
        ? surface.foreground
        : hovered
        ? look?.hoverBorderColor ?? surface.foreground.withValues(alpha: 0.4)
        : look?.borderColor;
    return Container(
      padding:
          look?.padding ??
          EdgeInsets.symmetric(
            horizontal: theme.spacingXs * 2.5,
            vertical: theme.spacingXs * 0.75,
          ),
      decoration: BoxDecoration(color: surface.wash, borderRadius: radius),
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: border == null
            ? null
            : Border.all(
                color: border,
                width: focused ? theme.focusRingWidth : 1,
              ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: look?.gap ?? theme.spacingXs * 1.5,
        children: [
          Container(
            width: dotSize,
            height: dotSize,
            decoration: BoxDecoration(
              color: RefractionCategoryColors.of(context, dot).dot,
              shape: BoxShape.circle,
            ),
          ),
          Flexible(
            child: Text(
              label,
              style: text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (hint != null) ...[
            ExcludeSemantics(
              child: Text(
                '·',
                style: text.copyWith(
                  color: surface.foreground.withValues(alpha: 0.6),
                ),
              ),
            ),
            Flexible(
              child: Text(
                hint,
                style: text
                    .copyWith(fontWeight: FontWeight.w400)
                    .merge(look?.hintStyle),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
          if (onEdit != null)
            Icon(
              Icons.edit_outlined,
              size: look?.iconSize ?? theme.spacingMd,
              color: text.color,
            ),
        ],
      ),
    );
  }

  String? get _hint => hint == null || hint!.trim().isEmpty ? null : hint;

  @override
  Widget build(BuildContext context) {
    if (onEdit == null) return MergeSemantics(child: _chip(context));

    final name = editLabel ?? 'Edit $label';
    final tooltip = editTooltip ?? name;
    final description = [
      ?_hint,
      if (tooltip.isNotEmpty && tooltip != name) tooltip,
    ].join(', ');
    return LabelTooltip(
      label: tooltip,
      enabled: tooltip.isNotEmpty,
      child: PressLook(
        onPressed: onEdit,
        semanticHint: description.isEmpty ? null : description,
        builder: (context, hovered, focused, pressed) => Semantics(
          label: name,
          child: ExcludeSemantics(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: _minTapTarget,
                minHeight: _minTapTarget,
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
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
      ),
    );
  }
}
