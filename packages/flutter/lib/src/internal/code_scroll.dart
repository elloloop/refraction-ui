import 'package:flutter/widgets.dart';

import '../theme/refraction_syntax_colors.dart';
import '../theme/refraction_theme.dart';
import 'code_text.dart';
import 'keyboard_scroll_region.dart';

/// Lines of code in the colours of their [language], which scroll sideways,
/// with the arrow keys too. They run from left to right on every page.
class CodeScroll extends StatefulWidget {
  final String code;
  final String? language;

  /// The style of the code, on top of the theme's font for code.
  final TextStyle? style;

  /// The room around the code. It scrolls with it. 14 above and below and 16
  /// beside it by default.
  final EdgeInsetsGeometry? padding;
  final RefractionSyntaxColors? syntaxColors;
  final Color? ringColor;

  /// What a screen reader calls the code. The [language] by default, else
  /// "Code".
  final String? semanticLabel;

  const CodeScroll({
    super.key,
    required this.code,
    this.language,
    this.style,
    this.padding,
    this.syntaxColors,
    this.ringColor,
    this.semanticLabel,
  });

  @override
  State<CodeScroll> createState() => _CodeScrollState();
}

class _CodeScrollState extends State<CodeScroll> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    // The arrow keys scroll it as it is laid out.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: KeyboardScrollRegion(
        horizontal: _scroll,
        semanticLabel: widget.semanticLabel ?? widget.language ?? 'Code',
        ringColor: widget.ringColor,
        child: SingleChildScrollView(
          controller: _scroll,
          scrollDirection: Axis.horizontal,
          padding:
              widget.padding ??
              EdgeInsets.symmetric(horizontal: data.spacingLg, vertical: 14),
          child: Text.rich(
            highlightedCode(
              widget.code,
              language: widget.language,
              colors: colors,
              syntax: widget.syntaxColors,
            ),
            softWrap: false,
            style: codeText(data, data.resolvedTypography.body)
                .copyWith(color: colors.foreground, height: 1.625)
                .merge(widget.style),
          ),
        ),
      ),
    );
  }
}
