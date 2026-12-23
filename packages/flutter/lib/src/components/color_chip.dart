import 'package:flutter/material.dart';
import '../internal/label_tooltip.dart';
import '../internal/pressable.dart';
import '../theme/refraction_category_colors.dart';
import '../theme/refraction_theme.dart';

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
  });

  static const double _minTapTarget = 44;

  Widget _chip(
    BuildContext context, {
    bool hovered = false,
    bool focused = false,
  }) {
    final theme = context.refractionTheme;
    final dot = this.dot ?? RefractionCategoryColors.categoryFor(label);
    final surface = RefractionCategoryColors.of(context, wash ?? dot);
    final hint = _hint;
    final style = theme.textStyle.copyWith(
      color: surface.foreground,
      fontSize: 12,
      fontWeight: FontWeight.w500,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: surface.wash,
        borderRadius: BorderRadius.circular(theme.radiusPill),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(theme.radiusPill),
        border: focused
            ? Border.all(color: theme.colors.ring, width: 2)
            : hovered
            ? Border.all(color: surface.foreground)
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: RefractionCategoryColors.of(context, dot).dot,
              shape: BoxShape.circle,
            ),
          ),
          Flexible(
            child: Text(
              label,
              style: style,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (hint != null) ...[
            ExcludeSemantics(
              child: Text(
                '·',
                style: style.copyWith(
                  color: surface.foreground.withValues(alpha: 0.6),
                ),
              ),
            ),
            Flexible(
              child: Text(
                hint,
                style: style.copyWith(fontWeight: FontWeight.w400),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
          if (onEdit != null)
            Icon(Icons.edit_outlined, size: 12, color: surface.foreground),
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
      child: Pressable(
        onPressed: onEdit,
        semanticHint: description.isEmpty ? null : description,
        builder: (context, hovered, focused) => Semantics(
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
                child: _chip(context, hovered: hovered, focused: focused),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
