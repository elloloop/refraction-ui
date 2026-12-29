import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../internal/choice_mark.dart';
import '../internal/corrected_style.dart';
import '../internal/focus_ring.dart';
import '../internal/press_look.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'checkbox.dart';

/// The look of a [RefractionChecklist], down to the pixel. What a field leaves
/// out comes from the theme's tokens.
class RefractionChecklistStyle
    extends RefractionComponentStyle<RefractionChecklistStyle> {
  /// The boxes, on top of the theme's own [RefractionCheckboxStyle].
  final RefractionCheckboxStyle? checkbox;

  /// The fill of the item under the pointer or held down.
  final Color? hoverBackground;

  /// The label of an item that is still to do.
  final Color? foreground;

  /// The label of an item that is done.
  final Color? checkedForeground;

  /// The descriptions, and the progress below the list.
  final Color? descriptionColor;

  /// The ring in the item that has the keyboard's focus.
  final Color? focusRingColor;

  /// The labels, on top of the theme's body text. Their colors are
  /// [foreground] and [checkedForeground].
  final TextStyle? textStyle;

  /// The descriptions and the progress, on top of the theme's caption. Their
  /// color is [descriptionColor].
  final TextStyle? descriptionStyle;

  /// The corners of an item.
  final BorderRadius? borderRadius;

  /// The room around the content of an item.
  final EdgeInsetsGeometry? padding;

  /// The room between a box and its label.
  final double? gap;

  /// The room between two items.
  final double? itemGap;

  /// How long a change of color takes.
  final Duration? duration;

  /// The opacity while disabled.
  final double? disabledOpacity;

  /// Creates a style. Everything is optional.
  const RefractionChecklistStyle({
    this.checkbox,
    this.hoverBackground,
    this.foreground,
    this.checkedForeground,
    this.descriptionColor,
    this.focusRingColor,
    this.textStyle,
    this.descriptionStyle,
    this.borderRadius,
    this.padding,
    this.gap,
    this.itemGap,
    this.duration,
    this.disabledOpacity,
  });

  @override
  RefractionChecklistStyle merge(RefractionChecklistStyle? other) {
    if (other == null) return this;
    return RefractionChecklistStyle(
      checkbox: checkbox?.merge(other.checkbox) ?? other.checkbox,
      hoverBackground: hoverBackground ?? other.hoverBackground,
      foreground: foreground ?? other.foreground,
      checkedForeground: checkedForeground ?? other.checkedForeground,
      descriptionColor: descriptionColor ?? other.descriptionColor,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      descriptionStyle:
          other.descriptionStyle?.merge(descriptionStyle) ?? descriptionStyle,
      borderRadius: borderRadius ?? other.borderRadius,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      itemGap: itemGap ?? other.itemGap,
      duration: duration ?? other.duration,
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
    );
  }
}

/// Data describing a single item in a checklist.
class RefractionChecklistItemData {
  /// Unique identifier for this item.
  final String id;

  /// Display label for the item.
  final String label;

  /// Whether the item is checked.
  final bool checked;

  /// Optional additional description text.
  final String? description;

  /// Whether the item takes no press and looks faded. Its tick still shows.
  final bool disabled;

  /// Creates a [RefractionChecklistItemData].
  const RefractionChecklistItemData({
    required this.id,
    required this.label,
    this.checked = false,
    this.description,
    this.disabled = false,
  });

  /// Copy with helper to easily toggle/update checked status.
  RefractionChecklistItemData copyWith({bool? checked}) {
    return RefractionChecklistItemData(
      id: id,
      label: label,
      checked: checked ?? this.checked,
      description: description,
      disabled: disabled,
    );
  }
}

/// An interactive task list with optional progress summary.
///
/// Mirrors the React/Astro `Checklist` component. Supports controlled (`items`)
/// and uncontrolled (`defaultItems`) usage. Clicking an item toggles its state,
/// and checked items are visually rendered with strikethrough/muted colors.
///
/// ```dart
/// RefractionChecklist(
///   items: checklistItems,
///   onItemToggle: (id) => print('Toggled item $id'),
///   showProgress: true,
/// )
/// ```
class RefractionChecklist extends StatefulWidget {
  /// Controlled list of items.
  final List<RefractionChecklistItemData>? items;

  /// Initial items for uncontrolled usage.
  final List<RefractionChecklistItemData>? defaultItems;

  /// Called when an item is toggled, with the updated items list.
  final ValueChanged<List<RefractionChecklistItemData>>? onChange;

  /// Called with the id of the item that was toggled.
  final ValueChanged<String>? onItemToggle;

  /// Show a "completed/total completed" progress summary below the list.
  final bool showProgress;

  /// Turns every item off. One item alone has its own
  /// [RefractionChecklistItemData.disabled].
  final bool disabled;

  /// What the list is, for a screen reader, such as the title above it.
  final String? semanticLabel;

  /// The look of this one checklist, before the theme's own checklist style.
  final RefractionChecklistStyle? style;

  /// Creates a [RefractionChecklist].
  const RefractionChecklist({
    super.key,
    this.items,
    this.defaultItems,
    this.onChange,
    this.onItemToggle,
    this.showProgress = false,
    this.disabled = false,
    this.semanticLabel,
    this.style,
  });

  @override
  State<RefractionChecklist> createState() => _RefractionChecklistState();
}

class _RefractionChecklistState extends State<RefractionChecklist> {
  List<RefractionChecklistItemData>? _internalItems;

  bool get _isControlled => widget.items != null;
  List<RefractionChecklistItemData> get _activeItems =>
      _isControlled ? widget.items! : (_internalItems ?? const []);

  @override
  void initState() {
    super.initState();
    if (!_isControlled) {
      _internalItems = List.from(widget.defaultItems ?? const []);
    }
  }

  void _handleToggle(String id) {
    final nextItems = _activeItems.map((item) {
      if (item.id == id) {
        return item.copyWith(checked: !item.checked);
      }
      return item;
    }).toList();

    if (!_isControlled) {
      setState(() {
        _internalItems = nextItems;
      });
    }

    widget.onChange?.call(nextItems);
    widget.onItemToggle?.call(id);
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final padding = (style?.padding ?? EdgeInsets.all(data.spacingSm)).resolve(
      Directionality.of(context),
    );
    final items = _activeItems;
    final completed = items.where((item) => item.checked).length;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.list,
      label: widget.semanticLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            spacing: style?.itemGap ?? 2,
            children: [
              for (final (key, item) in _keyed(items))
                _ChecklistItem(
                  key: key,
                  item: item,
                  style: style,
                  padding: padding,
                  disabled: widget.disabled || item.disabled,
                  onTap: () => _handleToggle(item.id),
                ),
            ],
          ),
          if (widget.showProgress)
            Padding(
              // In line with the boxes above it.
              padding: EdgeInsets.only(
                left: padding.left,
                right: padding.right,
                top: data.spacingSm,
              ),
              child: Text(
                '$completed/${items.length} completed',
                style: _descriptionStyle(data, style).copyWith(
                  // The count keeps its width as it goes up.
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Each item with a key by its id, so that a row keeps its focus when the
/// list changes. Ids that repeat get a number each.
Iterable<(Key, RefractionChecklistItemData)> _keyed(
  List<RefractionChecklistItemData> items,
) sync* {
  final seen = <String, int>{};
  for (final item in items) {
    final again = seen.update(item.id, (n) => n + 1, ifAbsent: () => 0);
    yield (ValueKey((item.id, again)), item);
  }
}

/// The line heights of the web's list, in the sizes of its texts.
const double _labelLine = 20 / 14;
const double _descriptionLine = 16 / 12;

TextStyle _descriptionStyle(
  RefractionThemeData data,
  RefractionChecklistStyle? style,
) => data.resolvedTypography.caption
    .copyWith(height: _descriptionLine)
    .merge(style?.descriptionStyle)
    .copyWith(color: style?.descriptionColor ?? data.colors.mutedForeground);

class _ChecklistItem extends StatefulWidget {
  final RefractionChecklistItemData item;
  final RefractionChecklistStyle? style;
  final EdgeInsets padding;
  final bool disabled;
  final VoidCallback onTap;

  const _ChecklistItem({
    super.key,
    required this.item,
    required this.style,
    required this.padding,
    required this.disabled,
    required this.onTap,
  });

  @override
  State<_ChecklistItem> createState() => _ChecklistItemState();
}

class _ChecklistItemState extends State<_ChecklistItem> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final type = data.resolvedTypography;
    final style = widget.style;
    // The boxes follow the theme's checkboxes, in the time of the list.
    final ownBox = RefractionCheckboxStyle(duration: style?.duration);
    final box = correctedStyle(
      context,
      style?.checkbox?.merge(ownBox) ?? ownBox,
      (style) => style.of(RefractionCheckboxSize.defaultSize),
    );
    final checked = widget.item.checked;
    final radius = style?.borderRadius ?? BorderRadius.circular(data.radiusSm);
    final ink = checked
        ? style?.checkedForeground ?? colors.mutedForeground
        : style?.foreground ?? colors.foreground;
    final labelStyle = type.body
        .copyWith(fontWeight: type.label.fontWeight, height: _labelLine)
        .merge(style?.textStyle)
        .copyWith(
          color: ink,
          decoration: checked ? TextDecoration.lineThrough : null,
          // Without it the line has the color of the app's own text style.
          decorationColor: ink,
        );

    return MergeSemantics(
      child: Semantics(
        checked: checked,
        enabled: !widget.disabled,
        child: SpaceOnce(
          child: ChoiceLook(
            disabled: widget.disabled,
            focusNode: _focusNode,
            onPressed: widget.onTap,
            builder: (context, hovered, focused, pressed) => Opacity(
              opacity: widget.disabled
                  ? style?.disabledOpacity ?? data.disabledOpacity
                  : 1,
              child: AnimatedContainer(
                duration: motionOf(context, style?.duration),
                curve: data.motionCurve,
                padding: widget.padding,
                decoration: BoxDecoration(
                  color: hovered || pressed
                      ? style?.hoverBackground ?? colors.muted
                      : Colors.transparent,
                  borderRadius: radius,
                ),
                foregroundDecoration: focusRing(
                  shown: focused,
                  color: style?.focusRingColor ?? colors.ring,
                  width: data.focusRingWidth,
                  borderRadius: radius,
                  // Inside the item: a list is often clipped at its edges.
                  gap: -data.focusRingWidth,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: style?.gap ?? 10,
                  children: [
                    OnFirstLine(
                      style: labelStyle,
                      child: CheckMark(
                        checked: checked,
                        // Only an empty box answers to the pointer on its row.
                        hovered: hovered && !checked,
                        style: box,
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        spacing: 2,
                        children: [
                          Text(widget.item.label, style: labelStyle),
                          if (widget.item.description case final description?
                              when description.isNotEmpty)
                            Text(
                              description,
                              style: _descriptionStyle(data, style),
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
    );
  }
}
