import 'package:flutter/material.dart';

import '../internal/corrected_style.dart';
import '../internal/select_field.dart';
import '../internal/select_size.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'dropdown_menu.dart';
import 'field.dart';

/// The height of a [RefractionSelect].
enum RefractionSelectSize {
  /// 32 high, with small text, for filter bars.
  sm,

  /// 40 high, like an input.
  defaultSize,

  /// 44 high, with larger text.
  lg,
}

/// The look of a [RefractionSelect], down to the pixel. What a field
/// leaves out comes from the theme's tokens.
class RefractionSelectStyle
    extends RefractionComponentStyle<RefractionSelectStyle>
    implements SelectFieldStyle {
  /// The fill of the field.
  @override
  final Color? background;

  /// The fill while the choice can only be read.
  final Color? readOnlyBackground;

  /// What was chosen.
  @override
  final Color? foreground;

  /// The words shown while nothing is chosen.
  @override
  final Color? placeholderColor;

  /// The arrow at the end.
  @override
  final Color? iconColor;

  /// The outline.
  @override
  final Color? borderColor;

  /// The outline under the pointer. Defaults to [borderColor].
  @override
  final Color? hoverBorderColor;

  /// The outline and ring of an invalid field.
  final Color? invalidColor;

  /// The ring while the field is open or has the keyboard's focus.
  @override
  final Color? focusRingColor;

  /// The width of the outline.
  @override
  final double? borderWidth;

  /// The corners.
  @override
  final BorderRadius? borderRadius;

  /// The least height. Replaces the one of the size.
  @override
  final double? height;

  /// The room inside the field.
  @override
  final EdgeInsetsGeometry? padding;

  /// The text, over the theme's body text.
  @override
  final TextStyle? textStyle;

  /// The shadows under the field.
  @override
  final List<BoxShadow>? shadow;

  /// The list, before the theme's menu style.
  @override
  final RefractionMenuStyle? menu;

  /// How much shows of a field that is disabled, from 0 to 1.
  final double? disabledOpacity;

  /// What is different in a field of one size, before the other fields of this
  /// style.
  final Map<RefractionSelectSize, RefractionSelectStyle> sizes;

  /// Creates a style. Everything is optional.
  const RefractionSelectStyle({
    this.background,
    this.readOnlyBackground,
    this.foreground,
    this.placeholderColor,
    this.iconColor,
    this.borderColor,
    this.hoverBorderColor,
    this.invalidColor,
    this.focusRingColor,
    this.borderWidth,
    this.borderRadius,
    this.height,
    this.padding,
    this.textStyle,
    this.shadow,
    this.menu,
    this.disabledOpacity,
    this.sizes = const {},
  });

  /// This style with what it says about [size].
  RefractionSelectStyle of(RefractionSelectSize size) =>
      sizes[size]?.merge(this) ?? this;

  @override
  RefractionSelectStyle merge(RefractionSelectStyle? other) {
    if (other == null) return this;
    return RefractionSelectStyle(
      background: background ?? other.background,
      readOnlyBackground: readOnlyBackground ?? other.readOnlyBackground,
      foreground: foreground ?? other.foreground,
      placeholderColor: placeholderColor ?? other.placeholderColor,
      iconColor: iconColor ?? other.iconColor,
      borderColor: borderColor ?? other.borderColor,
      hoverBorderColor:
          hoverBorderColor ?? borderColor ?? other.hoverBorderColor,
      invalidColor: invalidColor ?? other.invalidColor,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      height: height ?? other.height,
      padding: padding ?? other.padding,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      shadow: shadow ?? other.shadow,
      menu: menu?.merge(other.menu) ?? other.menu,
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
      sizes: sizes.isEmpty ? other.sizes : sizes,
    );
  }
}

/// A themed dropdown for choosing a single value out of a finite set.
///
/// The closed field lines up with a `RefractionInput` beside it. A press, Down,
/// Up, Enter or Space opens the list, at the value chosen now. There the arrows,
/// Home and End move, Enter and Space choose, and Escape or a press anywhere
/// else closes it.
///
/// The widget is generic in `T`; supply [items] of [DropdownMenuItem] for
/// the desired value type and bind [value] / [onChanged] in the usual
/// `setState` pattern:
///
/// ```dart
/// String? city = 'sf';
/// RefractionSelect<String>(
///   value: city,
///   placeholder: 'Choose a city',
///   onChanged: (v) => setState(() => city = v),
///   items: const [
///     DropdownMenuItem(value: 'sf', child: Text('San Francisco')),
///     DropdownMenuItem(value: 'nyc', child: Text('New York')),
///     DropdownMenuItem(value: 'tk', child: Text('Tokyo')),
///   ],
/// );
/// ```
///
/// Without a [value] it keeps the choice itself, from [initialValue] if given,
/// and [onChanged] only tells you of it.
///
/// Set [disabled] to `true` to render the control as inactive. Give [size] for
/// a filter bar or a large form. It is also the Flutter form of the web's
/// `NativeSelect`, whose sizes these are.
class RefractionSelect<T> extends StatefulWidget {
  /// The options in the list. Each one's child is drawn in its row, and in the
  /// field once it is chosen.
  final List<DropdownMenuItem<T>> items;

  /// The currently selected value, or `null` to show the [placeholder].
  final T? value;

  /// The value chosen at first, for a select that keeps the choice itself. Not
  /// together with [value].
  final T? initialValue;

  /// Called with the new value when the user picks a different option.
  ///
  /// Without it a field that was given a [value] can only be read.
  final ValueChanged<T?>? onChanged;

  /// Text shown while nothing is chosen.
  final String placeholder;

  /// When `true`, the field is rendered with reduced opacity and ignores
  /// taps.
  final bool disabled;

  /// Whether the choice is wrong, or missing: the outline and the ring say so,
  /// and so does a screen reader. It is also while the [RefractionField] around it
  /// has an error.
  final bool invalid;

  /// What a screen reader calls the field, where no [RefractionField] around it
  /// has a label.
  final String? semanticLabel;

  /// Optional externally-managed focus node, such as one to go to the first
  /// field that is wrong.
  final FocusNode? focusNode;

  /// The height, which grows with larger text. Without it the field has the
  /// usual one.
  final RefractionSelectSize? size;

  /// The look of this one select, before the theme's own select style.
  final RefractionSelectStyle? style;

  /// Creates a select dropdown bound to [value], or starting at
  /// [initialValue], over the given [items].
  const RefractionSelect({
    super.key,
    required this.items,
    this.value,
    this.initialValue,
    this.onChanged,
    String? placeholder,
    this.disabled = false,
    this.invalid = false,
    this.semanticLabel,
    this.focusNode,
    this.size,
    this.style,
  }) : placeholder = placeholder ?? 'Select an option',
       assert(
         value == null || initialValue == null,
         'A select has a value or an initialValue, not both.',
       );

  @override
  State<RefractionSelect<T>> createState() => _RefractionSelectState<T>();
}

class _RefractionSelectState<T> extends State<RefractionSelect<T>> {
  /// What was chosen last, for a select that was given no value.
  late T? _own = widget.initialValue;

  @override
  void didUpdateWidget(RefractionSelect<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A value that is taken away again leaves nothing chosen.
    if (oldWidget.value != null && widget.value == null) _own = null;
  }

  void _choose(DropdownMenuItem<T> item) {
    if (widget.value == null) setState(() => _own = item.value);
    item.onTap?.call();
    widget.onChanged?.call(item.value);
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    final disabled = widget.disabled;
    final readOnly =
        !disabled && widget.onChanged == null && widget.value != null;
    final value = widget.value ?? _own;
    final (height, text) = selectMeasures(context.refractionTheme, widget.size);
    final chosen = items.where((item) => item.value == value).firstOrNull;
    final look = correctedStyle(
      context,
      widget.style,
      (style) => style.of(widget.size ?? RefractionSelectSize.defaultSize),
    );
    return SelectField(
      style: look,
      semanticLabel: widget.semanticLabel,
      height: height,
      textStyle: text,
      maxListHeight: 384,
      dimmed: disabled,
      disabledOpacity: look?.disabledOpacity,
      invalid: widget.invalid,
      invalidColor: look?.invalidColor,
      readOnly: readOnly,
      readOnlyBackground: look?.readOnlyBackground,
      focusNode: widget.focusNode,
      canOpen: !disabled && !readOnly,
      empty: chosen == null,
      choices: [
        for (final item in items)
          SelectChoice(
            chosen: identical(item, chosen),
            enabled: item.enabled,
            onChosen: () => _choose(item),
            label: switch (item.child) {
              Text(:final data?) => data,
              _ => null,
            },
            // A long label is cut to one line, as a browser's list does.
            build: (_) => DefaultTextStyle.merge(
              style: identical(item, chosen)
                  ? const TextStyle(fontWeight: FontWeight.w500)
                  : null,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              child: _inPlace(item),
            ),
          ),
      ],
      child: chosen == null
          ? _spoken(widget.placeholder, Text(widget.placeholder))
          : switch (chosen.child) {
              Text(:final data?) => _spoken(data, _inPlace(chosen)),
              _ => _inPlace(chosen),
            },
    );
  }

  /// [shown], which a screen reader has as the value of the field and apart
  /// from its name.
  static Widget _spoken(String value, Widget shown) =>
      Semantics(value: value, excludeSemantics: true, child: shown);

  static Widget _inPlace(DropdownMenuItem<Object?> item) =>
      Align(alignment: item.alignment, heightFactor: 1, child: item.child);
}
