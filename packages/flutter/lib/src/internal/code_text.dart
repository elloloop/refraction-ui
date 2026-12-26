import 'package:flutter/painting.dart';

import '../theme/refraction_theme_data.dart';

/// [role] in the theme's font for code. A theme that names none gets the one
/// of the platform: `monospace` is a name that Apple's and Windows do not
/// know, and lines of code only line up in a font of equal widths.
TextStyle codeText(RefractionThemeData data, TextStyle role) => role.copyWith(
  fontFamily: data.typography.fontMono ?? 'monospace',
  fontFamilyFallback: const [
    'SF Mono',
    'Menlo',
    'Consolas',
    'Roboto Mono',
    'monospace',
  ],
  letterSpacing: 0,
);
