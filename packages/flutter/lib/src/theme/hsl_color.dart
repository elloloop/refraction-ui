import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Parses an HSL string defined in the Refraction CSS tokens (e.g. "250 50% 50%")
/// and converts it to a Flutter [Color].
///
/// Our CSS variables use the format `H S% L%` without the `hsl()` wrapper.
class HslColor {
  /// Parses a string like "240 10% 4%" into a Flutter Color.
  static Color parse(String hslString) {
    try {
      final parts = hslString.split(' ').where((p) => p.isNotEmpty).toList();
      if (parts.length != 3) {
        throw FormatException('Expected H S L format, got: $hslString');
      }

      final h = double.parse(parts[0]);
      final s = double.parse(parts[1].replaceAll('%', '')) / 100;
      final l = double.parse(parts[2].replaceAll('%', '')) / 100;

      return HSLColor.fromAHSL(1.0, h, s, l).toColor();
    } catch (e) {
      debugPrint('Failed to parse HSL color: $hslString. Error: $e');
      return Colors.transparent;
    }
  }
}

/// Small, dependency-free color transforms used to derive the extended
/// semantic roles (hover/active steps, soft tints, hairline borders, a
/// categorical chart ramp) from the base palette tokens.
///
/// These are the fallbacks behind [RefractionColors]' derived getters: when a
/// consumer does not supply an explicit value for an extended role, the getter
/// computes a sensible default from an existing token via one of these
/// operations, so a bare palette still exposes the full vocabulary.
class ColorMath {
  const ColorMath._();

  /// Darkens [color] by [amount] (0.0–1.0) by reducing its HSL lightness.
  ///
  /// Used for the `primaryHover` (~6%) and `primaryActive` (~12%) brand
  /// depth steps. The result is clamped to a valid lightness range.
  static Color darken(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    final lightness = (hsl.lightness - amount).clamp(0.0, 1.0);
    return hsl.withLightness(lightness).toColor();
  }

  /// Returns [overlay] laid over [base] at opacity [amount] (0.0 = [base],
  /// 1.0 = [overlay]).
  ///
  /// Used for soft brand/second-hue tints (e.g. `primarySoft` = the brand at
  /// ~12% over the background) and the hairline `borderSubtle` (the border
  /// pulled toward the surface behind it).
  static Color mix(Color base, Color overlay, double amount) {
    return Color.lerp(base, overlay, amount)!;
  }

  /// Rotates the hue of [color] by [degrees] around the color wheel, keeping
  /// saturation and lightness.
  ///
  /// Seeds a categorical chart ramp (`chart1`–`chart5`) from a single brand
  /// color so a bare palette still yields visually distinct series colors.
  static Color rotateHue(Color color, double degrees) {
    final hsl = HSLColor.fromColor(color);
    final hue = (hsl.hue + degrees) % 360.0;
    return hsl.withHue(hue < 0 ? hue + 360.0 : hue).toColor();
  }

  /// The WCAG contrast ratio between two opaque colors, from 1 to 21.
  static double contrast(Color a, Color b) {
    final first = a.computeLuminance();
    final second = b.computeLuminance();
    return (math.max(first, second) + 0.05) / (math.min(first, second) + 0.05);
  }

  /// The WCAG AA minimum for body text.
  static const double textContrast = 4.5;

  /// White or near-black, whichever is easier to read on [background].
  static Color onColor(Color background) {
    const ink = Color(0xFF17171C);
    const white = Color(0xFFFFFFFF);
    return contrast(white, background) >= textContrast ||
            contrast(white, background) >= contrast(ink, background)
        ? white
        : ink;
  }

  /// [color], made only as much darker or lighter as it takes to be read on
  /// every one of [surfaces]. A color that can be read already is unchanged.
  static Color readableOn(
    Color color,
    Iterable<Color> surfaces, {
    double minimum = textContrast,
  }) {
    double worst(Color candidate) =>
        surfaces.map((surface) => contrast(candidate, surface)).reduce(math.min);
    if (worst(color) >= minimum) return color;
    final hsl = HSLColor.fromColor(color);
    // Away from the surfaces: lighter on a dark theme, darker on a light one.
    final lighter = surfaces.first.computeLuminance() < 0.18;
    for (var step = 1; step <= 100; step++) {
      final lightness = hsl.lightness + (lighter ? step : -step) / 100;
      if (lightness <= 0 || lightness >= 1) break;
      final candidate = hsl.withLightness(lightness).toColor();
      if (worst(candidate) >= minimum) return candidate;
    }
    return lighter ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
  }

  /// How much color [color] has: 0.0 for black, white and every gray, 1.0 for
  /// a pure hue. Unlike HSL saturation it is low for a near-black tint too.
  static double chroma(Color color) =>
      math.max(color.r, math.max(color.g, color.b)) -
      math.min(color.r, math.min(color.g, color.b));
}
