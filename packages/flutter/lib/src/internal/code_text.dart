import 'package:flutter/painting.dart';

import '../theme/refraction_colors.dart';
import '../theme/refraction_syntax_colors.dart';
import '../theme/refraction_theme_data.dart';
import 'code_highlighter.dart';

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

/// [code] in the colours of its [language], for a text in the style of
/// [codeText]. What [syntax] leaves out comes from [colors].
TextSpan highlightedCode(
  String code, {
  required String? language,
  required RefractionColors colors,
  RefractionSyntaxColors? syntax,
}) => TextSpan(
  children: [
    for (final token in highlightCode(code, language))
      TextSpan(
        text: token.text,
        style: switch (token.kind) {
          final kind? => TextStyle(color: syntaxColor(kind, colors, syntax)),
          null => null,
        },
      ),
  ],
);

/// The colour of a [kind] of code. What [syntax] leaves out comes from
/// [colors].
Color syntaxColor(
  CodeTokenKind kind,
  RefractionColors colors,
  RefractionSyntaxColors? syntax,
) => switch (kind) {
  CodeTokenKind.comment => syntax?.comment ?? colors.mutedForeground,
  CodeTokenKind.keyword => syntax?.keyword ?? colors.primaryText,
  CodeTokenKind.string => syntax?.string ?? colors.successText,
  CodeTokenKind.number => syntax?.number ?? colors.pendingText,
  CodeTokenKind.type => syntax?.type ?? colors.infoText,
  CodeTokenKind.function => syntax?.function ?? colors.infoText,
  CodeTokenKind.punctuation => syntax?.punctuation ?? colors.mutedForeground,
};
