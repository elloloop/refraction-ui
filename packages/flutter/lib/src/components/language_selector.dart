import 'package:flutter/material.dart';
import '../internal/corrected_style.dart';
import '../internal/select_field.dart';
import '../internal/select_size.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'dropdown_menu.dart';
import 'select.dart';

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
  final Map<RefractionSelectSize, RefractionLanguageSelectorStyle> sizes;

  /// Creates a style. Everything is optional.
  const RefractionLanguageSelectorStyle({
    this.background,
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
  RefractionLanguageSelectorStyle of(RefractionSelectSize size) =>
      sizes[size]?.merge(this) ?? this;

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

/// A field to choose a language from a list, or several with [multiple].
///
/// ```dart
/// RefractionLanguageSelector(
///   options: const [
///     LanguageOption(value: 'en', label: 'English'),
///     LanguageOption(value: 'es', label: 'Español'),
///   ],
///   initialValue: const ['en'],
///   onChanged: (languages) => setLanguage(languages.single),
/// );
/// ```
///
/// Without a [value] it keeps the choice itself, from the [initialValue] on,
/// and [onChanged] only tells you of it.
///
/// It is as wide as its text, or as the box it is in, and lines up with a
/// `RefractionInput` beside it. A press, Down, Up, Enter or Space opens the
/// list; there the arrows, Home and End move, Enter and Space choose, and
/// Escape or a press anywhere else closes it. With [multiple] it stays open for
/// the next one.
class RefractionLanguageSelector extends StatefulWidget {
  /// The available language options to choose from.
  final List<LanguageOption> options;

  /// The currently selected value(s), an empty list for none. Without it the
  /// field keeps the choice itself.
  final List<String>? value;

  /// The languages chosen at first, for a field that keeps the choice itself.
  /// Not together with [value].
  final List<String>? initialValue;

  /// Called when the selection changes.
  final ValueChanged<List<String>>? onChanged;

  /// If true, multiple languages can be selected.
  final bool multiple;

  /// The placeholder text to show when no language is selected.
  final String placeholder;

  /// When `true`, the field is rendered with reduced opacity and ignores taps.
  final bool disabled;

  /// Whether the choice is wrong, or missing: the outline and the ring say so,
  /// and so does a screen reader. It is also while the `RefractionField` around
  /// it has an error.
  final bool invalid;

  /// What a screen reader calls the field, where no `RefractionField` around it
  /// has a label.
  final String semanticLabel;

  /// The height, which grows with larger text, and the least width. Without it
  /// the field has the usual ones.
  final RefractionSelectSize? size;

  /// The look of this one selector, before the theme's own style.
  final RefractionLanguageSelectorStyle? style;

  /// Creates a [RefractionLanguageSelector].
  const RefractionLanguageSelector({
    super.key,
    required this.options,
    this.value,
    this.initialValue,
    this.onChanged,
    this.multiple = false,
    this.placeholder = 'Select language...',
    this.disabled = false,
    this.invalid = false,
    this.semanticLabel = 'Language',
    this.size,
    this.style,
  }) : assert(
         value == null || initialValue == null,
         'A language selector has a value or an initialValue, not both.',
       );

  @override
  State<RefractionLanguageSelector> createState() =>
      _RefractionLanguageSelectorState();
}

class _RefractionLanguageSelectorState
    extends State<RefractionLanguageSelector> {
  late List<String> _own = widget.initialValue ?? const [];

  @override
  void didUpdateWidget(RefractionLanguageSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Taken back from outside: nothing is chosen, whatever was chosen here.
    if (widget.value == null && oldWidget.value != null) _own = const [];
  }

  List<String> get _now => widget.value ?? _own;

  void _choose(String chosen) {
    final now = _now;
    final next = !widget.multiple
        ? [chosen]
        : now.contains(chosen)
        ? [
            for (final language in now)
              if (language != chosen) language,
          ]
        : [...now, chosen];
    if (widget.value == null) setState(() => _own = next);
    widget.onChanged?.call(next);
  }

  /// Those of one group together, in the order the groups come in, and at the
  /// end those without one.
  List<LanguageOption> get _inGroups {
    final groups = <String, List<LanguageOption>>{};
    for (final option in widget.options) {
      groups.putIfAbsent(option.group ?? '', () => []).add(option);
    }
    final loose = groups.remove('');
    return [for (final group in groups.values) ...group, ...?loose];
  }

  @override
  Widget build(BuildContext context) {
    final now = _now;
    final names = [
      for (final option in widget.options)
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
          label: option.label,
          onChosen: () => _choose(option.value),
          build: (_) => ChoiceLabel(option.label, chosen: chosen),
        ),
      );
      group = own;
    }
    final (height, text) = selectMeasures(context.refractionTheme, widget.size);
    final look = correctedStyle(
      context,
      widget.style,
      (style) => style.of(widget.size ?? RefractionSelectSize.defaultSize),
    );
    return SelectField(
      style: look,
      semanticLabel: widget.semanticLabel,
      semanticValue: names.isEmpty ? widget.placeholder : names.join(', '),
      height: height,
      textStyle: text,
      fills: false,
      minWidth: switch (widget.size) {
        RefractionSelectSize.sm => 120,
        RefractionSelectSize.lg => 200,
        _ => 160,
      },
      dimmed: widget.disabled,
      disabledOpacity: look?.disabledOpacity,
      canOpen: !widget.disabled,
      invalid: widget.invalid,
      invalidColor: look?.invalidColor,
      maxListHeight: 240,
      staysOpen: widget.multiple,
      empty: names.isEmpty,
      choices: choices,
      child: Text(names.isEmpty ? widget.placeholder : names.join(', ')),
    );
  }
}
