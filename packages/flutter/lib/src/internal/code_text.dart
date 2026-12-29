import 'package:flutter/painting.dart';

import '../theme/refraction_colors.dart';
import '../theme/refraction_syntax_colors.dart';
import '../theme/refraction_theme_data.dart';
import '../theme/refraction_typography.dart';
import 'code_highlighter.dart';

/// [role] in the theme's font for code, [RefractionFonts.mono] where it names
/// none. The rest of the list is for the letters those lack. Inter comes first
/// for the signs that the font of code has not (↵): the web takes them from it
/// too, and they are then the same on every device. After it come fonts of
/// equal widths where the platform has one: lines of code only line up in those.
TextStyle codeText(RefractionThemeData data, TextStyle role) => role.copyWith(
  fontFamily: data.typography.fontMono ?? RefractionFonts.mono,
  fontFamilyFallback: const [
    RefractionFonts.mono,
    RefractionFonts.sans,
    'SF Mono',
    'Menlo',
    'Consolas',
    'Roboto Mono',
    'monospace',
  ],
  letterSpacing: 0,
);

/// [style] with each line a whole number of pixels high, as a browser sets
/// it: 14 pixel code at 1.625 stands on lines of 23, not of 22.75. It adds up
/// over the lines of a block.
TextStyle wholeLines(TextStyle style) => switch (style) {
  TextStyle(:final fontSize?, :final height?) => style.copyWith(
    height: (fontSize * height).roundToDouble() / fontSize,
  ),
  _ => style,
};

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
