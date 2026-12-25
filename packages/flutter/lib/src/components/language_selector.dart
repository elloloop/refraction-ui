import 'package:flutter/material.dart';
import '../internal/select_field.dart';
import '../theme/refraction_component_style.dart';
import 'dropdown_menu.dart';

/// Represents a single selectable language option.
class LanguageOption {
  /// The unique value of the language.
  final String value;

  /// The human-readable label for the language.
  final String label;

  /// An optional grouping category for the language.
  final String? group;

  /// Creates a [LanguageOption].
  const LanguageOption({required this.value, required this.label, this.group});
}

/// The look of a [RefractionLanguageSelector], down to the pixel. What a field
/// leaves out comes from the theme's tokens.
class RefractionLanguageSelectorStyle
    extends RefractionComponentStyle<RefractionLanguageSelectorStyle>
    implements SelectFieldStyle {
  /// The fill of the field.
  @override
  final Color? background;

  /// The languages chosen.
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

  /// The ring while the field is open or has the keyboard's focus.
  @override
  final Color? focusRingColor;

  /// The width of the outline.
  @override
  final double? borderWidth;

  /// The corners.
  @override
  final BorderRadius? borderRadius;

  /// The least height.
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
  const RefractionLanguageSelectorStyle({
    this.background,
    this.foreground,
    this.placeholderColor,
    this.iconColor,
    this.borderColor,
    this.hoverBorderColor,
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
  RefractionLanguageSelectorStyle merge(
    RefractionLanguageSelectorStyle? other,
  ) {
    if (other == null) return this;
    return RefractionLanguageSelectorStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      placeholderColor: placeholderColor ?? other.placeholderColor,
      iconColor: iconColor ?? other.iconColor,
      borderColor: borderColor ?? other.borderColor,
      hoverBorderColor:
          hoverBorderColor ?? borderColor ?? other.hoverBorderColor,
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

/// A field to choose a language from a list, or several with [multiple].
///
/// It is as wide as its text, or as the box it is in, and lines up with a
/// `RefractionInput` beside it. A press, Down, Up, Enter or Space opens the
/// list; there the arrows, Home and End move, Enter and Space choose, and
/// Escape or a press anywhere else closes it. With [multiple] it stays open for
/// the next one.
class RefractionLanguageSelector extends StatelessWidget {
  /// The available language options to choose from.
  final List<LanguageOption> options;

  /// The currently selected value(s).
  final List<String>? value;

  /// Called when the selection changes.
  final ValueChanged<List<String>>? onChanged;

  /// If true, multiple languages can be selected.
  final bool multiple;

  /// The placeholder text to show when no language is selected.
  final String placeholder;

  /// The look of this one selector, before the theme's own style.
  final RefractionLanguageSelectorStyle? style;

  /// Creates a [RefractionLanguageSelector].
  const RefractionLanguageSelector({
    super.key,
    required this.options,
    this.value,
    this.onChanged,
    this.multiple = false,
    this.placeholder = 'Select language...',
    this.style,
  });

  void _choose(String chosen) {
    final now = value ?? const [];
    onChanged?.call(
      !multiple
          ? [chosen]
          : now.contains(chosen)
          ? [
              for (final language in now)
                if (language != chosen) language,
            ]
          : [...now, chosen],
    );
  }

  /// Those of one group together, in the order the groups come in, and at the
  /// end those without one.
  List<LanguageOption> get _inGroups {
    final groups = <String, List<LanguageOption>>{};
    for (final option in options) {
      groups.putIfAbsent(option.group ?? '', () => []).add(option);
    }
    final loose = groups.remove('');
    return [for (final group in groups.values) ...group, ...?loose];
  }

  @override
  Widget build(BuildContext context) {
    final now = value ?? const [];
    final names = [
      for (final option in options)
        if (now.contains(option.value)) option.label,
    ];
    final choices = <SelectChoice>[];
    String? group;
    for (final option in _inGroups) {
      final chosen = now.contains(option.value);
      final own = option.group ?? '';
      choices.add(
        SelectChoice(
          heading: own.isNotEmpty && own != group ? own : null,
          chosen: chosen,
          onChosen: () => _choose(option.value),
          build: (_) => ChoiceLabel(option.label, chosen: chosen),
        ),
      );
      group = own;
    }
    final look = RefractionComponentStyle.resolve(context, style);
    return SelectField(
      style: look,
      fills: false,
      staysOpen: multiple,
      listWidth: 200,
      empty: names.isEmpty,
      choices: choices,
      child: Text(names.isEmpty ? placeholder : names.join(', ')),
    );
  }
}
