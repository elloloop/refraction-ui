import 'package:flutter/material.dart';
import '../internal/locations.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'field.dart';
import 'select.dart';

/// A country or a language to choose.
class RefractionLocationOption {
  /// What tells it from the others, such as `US`.
  final String code;

  /// The name shown.
  final String name;

  /// Creates an option.
  const RefractionLocationOption({required this.code, required this.name});
}

/// The look of a [RefractionLocationSelector], down to the pixel. What a field
/// leaves out comes from the theme's tokens.
class RefractionLocationSelectorStyle
    extends RefractionComponentStyle<RefractionLocationSelectorStyle> {
  /// The labels and their distance, before the theme's field style.
  final RefractionFieldStyle? field;

  /// The two selects, before the theme's select style.
  final RefractionSelectStyle? select;

  /// The room between the two fields.
  final double? gap;

  /// Creates a style. Everything is optional.
  const RefractionLocationSelectorStyle({this.field, this.select, this.gap});

  @override
  RefractionLocationSelectorStyle merge(
    RefractionLocationSelectorStyle? other,
  ) {
    if (other == null) return this;
    return RefractionLocationSelectorStyle(
      field: field?.merge(other.field) ?? other.field,
      select: select?.merge(other.select) ?? other.select,
      gap: gap ?? other.gap,
    );
  }
}

/// Two fields to choose a country and a language, beside each other where each
/// has room for a name, else one above the other.
///
/// ```dart
/// RefractionLocationSelector(
///   defaultCountry: 'JP',
///   defaultLanguage: 'ja',
///   onCountryChange: setCountry,
///   onLanguageChange: setLanguage,
/// );
/// ```
class RefractionLocationSelector extends StatefulWidget {
  /// The code of the country chosen at first.
  final String defaultCountry;

  /// The code of the language chosen at first.
  final String defaultLanguage;

  /// Called with the code of a country when it is chosen.
  final ValueChanged<String>? onCountryChange;

  /// Called with the code of a language when it is chosen.
  final ValueChanged<String>? onLanguageChange;

  /// The countries to choose from. Defaults to a list of 56.
  final List<RefractionLocationOption>? countries;

  /// The languages to choose from. Defaults to a list of 48.
  final List<RefractionLocationOption>? languages;

  /// The words over the first field.
  final String countryLabel;

  /// The words over the second field.
  final String languageLabel;

  /// Dims both fields, which cannot be used then.
  final bool disabled;

  /// The look of this one selector, before the theme's own style.
  final RefractionLocationSelectorStyle? style;

  /// Creates a location selector.
  const RefractionLocationSelector({
    super.key,
    this.defaultCountry = 'US',
    this.defaultLanguage = 'en',
    this.onCountryChange,
    this.onLanguageChange,
    this.countries,
    this.languages,
    this.countryLabel = 'Country',
    this.languageLabel = 'Language',
    this.disabled = false,
    this.style,
  });

  @override
  State<RefractionLocationSelector> createState() =>
      _RefractionLocationSelectorState();
}

class _RefractionLocationSelectorState
    extends State<RefractionLocationSelector> {
  late String _country;
  late String _language;

  @override
  void initState() {
    super.initState();
    _country = widget.defaultCountry;
    _language = widget.defaultLanguage;
  }

  @override
  void didUpdateWidget(RefractionLocationSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.defaultCountry != widget.defaultCountry &&
        !_countryOptions.any((o) => o.code == _country)) {
      _country = widget.defaultCountry;
    }
    if (oldWidget.defaultLanguage != widget.defaultLanguage &&
        !_languageOptions.any((o) => o.code == _language)) {
      _language = widget.defaultLanguage;
    }
  }

  List<RefractionLocationOption> get _countryOptions =>
      widget.countries ?? allCountries;

  List<RefractionLocationOption> get _languageOptions =>
      widget.languages ?? allLanguages;

  @override
  Widget build(BuildContext context) {
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final gap = style?.gap ?? context.refractionTheme.spacingLg;
    final country = _field(
      style,
      label: widget.countryLabel,
      value: _country,
      options: _countryOptions,
      onChanged: (code) {
        setState(() => _country = code);
        widget.onCountryChange?.call(code);
      },
    );
    final language = _field(
      style,
      label: widget.languageLabel,
      value: _language,
      options: _languageOptions,
      onChanged: (code) {
        setState(() => _language = code);
        widget.onLanguageChange?.call(code);
      },
    );
    return LayoutBuilder(
      builder: (context, constraints) =>
          constraints.maxWidth < 2 * _leastWidth + gap
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              spacing: gap,
              children: [country, language],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: gap,
              children: [
                Expanded(child: country),
                Expanded(child: language),
              ],
            ),
    );
  }

  /// What a field needs for a name: with less for each they are stacked.
  static const double _leastWidth = 192;

  Widget _field(
    RefractionLocationSelectorStyle? style, {
    required String label,
    required String value,
    required List<RefractionLocationOption> options,
    required ValueChanged<String> onChanged,
  }) => RefractionField(
    label: label,
    style: style?.field,
    child: RefractionSelect<String>(
      style: style?.select,
      disabled: widget.disabled,
      value: options.any((option) => option.code == value)
          ? value
          : options.firstOrNull?.code,
      items: [
        for (final option in options)
          DropdownMenuItem(value: option.code, child: Text(option.name)),
      ],
      onChanged: (code) {
        if (code != null) onChanged(code);
      },
    ),
  );
}
