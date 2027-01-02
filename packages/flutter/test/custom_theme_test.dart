import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/theme/hsl_color.dart';

import 'fixtures/custom_theme/theme.g.dart' as custom;

/// The custom properties of every rule of the stylesheet, by its first selector.
Map<String, Map<String, String>> _read(String css) => {
  for (final rule in RegExp(r'([^{}]+)\{([^{}]*)\}').allMatches(css))
    rule[1]!.replaceAll(RegExp(r'/\*.*?\*/'), '').trim().split(',').first: {
      for (final value in RegExp(r'--([\w-]+): ([^;]+);').allMatches(rule[2]!))
        value[1]!: value[2]!,
    },
};

void main() {
  final css = _read(
    File('test/fixtures/custom_theme/theme.css').readAsStringSync(),
  );
  final dart = File(
    'test/fixtures/custom_theme/theme.g.dart',
  ).readAsStringSync();

  // `refraction theme build` writes both files from one. This is what a person
  // sees of that: a custom theme is the same on the web and here.
  for (final (selector, name, theme) in [
    (':root', 'brandLight', custom.brandLight),
    ('.dark', 'brandDark', custom.brandDark),
    ('.theme-high-noon', 'highNoonLight', custom.highNoonLight),
    ('.theme-high-noon.dark', 'highNoonDark', custom.highNoonDark),
  ]) {
    test('$name has the colors that its CSS has', () {
      final constant = dart.split('const $name = ').last.split('\n);').first;
      final written = {
        for (final color in RegExp(
          r'^    (\w+): Color\(0x(\w+)\)',
          multiLine: true,
        ).allMatches(constant))
          color[1]!: int.parse(color[2]!, radix: 16),
      };
      var compared = 0;
      css[selector]!.forEach((token, value) {
        final field = token.replaceAllMapped(
          RegExp(r'-(\w)'),
          (match) => match[1]!.toUpperCase(),
        );
        if (!written.containsKey(field)) return;
        compared++;
        expect(written[field], HslColor.parse(value).toARGB32(), reason: token);
      });
      expect(compared, 65);
      expect(theme.colors.primary.toARGB32(), written['primary']);
    });
  }

  test('has the shape, the fonts and the motion of the theme file', () {
    const theme = custom.brandLight;
    expect(theme.borderRadius, 20);
    expect(theme.radiusLg, 20);
    expect(theme.buttonRadius, 0);
    expect(theme.typography.fontBody, 'Lora');
    expect(theme.typography.fontDisplay, RefractionFonts.sans);
    expect(theme.motionDuration, const Duration(milliseconds: 250));
    expect(theme.cardShadow!.single.offset, const Offset(0, 8));
    expect(theme.cardShadow!.single.blurSigma, closeTo(12, 0.001));
    expect(theme.overlayOpacity, 0.5);
    expect(custom.brandDark.overlayOpacity, 0.7);
    expect(custom.highNoonLight.controlHeightMd, 48);
  });

  test('has the colors of the app itself', () {
    expect(custom.brandLightExtra.calendarWork, const Color(0xFFAA3300));
    expect(custom.brandDarkExtra.calendarWork, const Color(0xFFFF9966));
    expect(
      custom.brandDarkExtra.calendarHome,
      custom.brandLightExtra.calendarHome,
    );
    expect(custom.themes.keys, ['brand', 'high-noon']);
  });
}
