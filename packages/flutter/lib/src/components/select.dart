import 'package:flutter/material.dart';
import '../internal/select_field.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'dropdown_menu.dart';
import 'field.dart';

/// The height of a [RefractionSelect].
enum RefractionSelectSize {
  /// 32 high, with small text, for filter bars.
  sm,

  /// 36 high, like an input.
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
  });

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
/// Set [disabled] to `true` to render the control as inactive. Give [size] for
/// a filter bar or a large form. It is also the Flutter form of the web's
/// `NativeSelect`, whose sizes these are.
class RefractionSelect<T> extends StatelessWidget {
  /// The options in the list. Each one's child is drawn in its row, and in the
  /// field once it is chosen.
  final List<DropdownMenuItem<T>> items;

  /// The currently selected value, or `null` to show the [placeholder].
  final T? value;

  /// Called with the new value when the user picks a different option.
  ///
  /// Set to `null` to render the field as read-only.
  final ValueChanged<T?>? onChanged;

  /// Text shown when [value] is `null`.
  final String? placeholder;

  /// When `true`, the field is rendered with reduced opacity and ignores
  /// taps.
  final bool disabled;

  /// Whether the choice is wrong, or missing: the outline and the ring say so,
  /// and so does a screen reader. It is also while the [RefractionField] around it
  /// has an error.
  final bool invalid;

  /// Optional externally-managed focus node, such as one to go to the first
  /// field that is wrong.
  final FocusNode? focusNode;

  /// The height, which grows with larger text. Without it the field has the
  /// usual one.
  final RefractionSelectSize? size;

  /// The look of this one select, before the theme's own select style.
  final RefractionSelectStyle? style;

  /// Creates a select dropdown bound to [value] over the given [items].
  const RefractionSelect({
    super.key,
    required this.items,
    this.value,
    this.onChanged,
    this.placeholder,
    this.disabled = false,
    this.invalid = false,
    this.focusNode,
    this.size,
    this.style,
  });

  void _choose(DropdownMenuItem<T> item) {
    item.onTap?.call();
    onChanged?.call(item.value);
  }

  @override
  Widget build(BuildContext context) {
    final data = context.refractionTheme;
    final type = data.resolvedTypography;
    final (height, text) = switch (size) {
      RefractionSelectSize.sm => (
        data.controlHeightSm,
        type.body.copyWith(fontSize: type.caption.fontSize),
      ),
      RefractionSelectSize.lg => (
        data.controlHeightLg,
        type.body.apply(fontSizeDelta: 2),
      ),
      _ => (data.controlHeightMd, type.body),
    };
    final chosen = items.where((item) => item.value == value).firstOrNull;
    final look = RefractionComponentStyle.resolve(context, style);
    return SelectField(
      style: look,
      height: height,
      textStyle: text,
      dimmed: disabled,
      invalid: invalid,
      invalidColor: look?.invalidColor,
      readOnly: !disabled && onChanged == null,
      readOnlyBackground: look?.readOnlyBackground,
      focusNode: focusNode,
      canOpen: !disabled && onChanged != null,
      empty: chosen == null,
      choices: [
        for (final item in items)
          SelectChoice(
            chosen: identical(item, chosen),
            enabled: item.enabled,
            onChosen: () => _choose(item),
            build: (_) => DefaultTextStyle.merge(
              style: identical(item, chosen)
                  ? const TextStyle(fontWeight: FontWeight.w500)
                  : null,
              child: _inPlace(item),
            ),
          ),
      ],
      child: chosen == null ? Text(placeholder ?? '') : _inPlace(chosen),
    );
  }

  static Widget _inPlace(DropdownMenuItem<Object?> item) =>
      Align(alignment: item.alignment, heightFactor: 1, child: item.child);
}
