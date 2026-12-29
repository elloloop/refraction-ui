import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

final Map<String, WidgetBuilder> examples = {
  'basic': (context) => const RefractionLocationSelector(),
  'chosen': (context) => const RefractionLocationSelector(
    defaultCountry: 'IN',
    defaultLanguage: 'hi',
  ),
  'own': (context) => const RefractionLocationSelector(
    defaultCountry: 'long',
    defaultLanguage: 'fr',
    countries: [
      RefractionLocationOption(
        code: 'long',
        name: 'The United Kingdom of Great Britain and Northern Ireland',
      ),
      RefractionLocationOption(code: 'fr', name: 'France'),
    ],
    languages: [
      RefractionLocationOption(code: 'fr', name: 'Français'),
      RefractionLocationOption(code: 'de', name: 'Deutsch'),
    ],
    countryLabel: 'Where you live',
    languageLabel: 'The language you would like to read in',
  ),
  'disabled': (context) => const RefractionLocationSelector(disabled: true),
  'narrow': (context) =>
      const SizedBox(width: 240, child: RefractionLocationSelector()),
  'rtl': (context) => const Directionality(
    textDirection: TextDirection.rtl,
    child: RefractionLocationSelector(),
  ),
};
