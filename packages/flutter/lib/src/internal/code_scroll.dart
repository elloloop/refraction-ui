import 'package:flutter/widgets.dart';

import '../theme/refraction_syntax_colors.dart';
import '../theme/refraction_theme.dart';
import 'code_text.dart';
import 'keyboard_scroll_region.dart';
import 'selectable_words.dart';

/// [text] with each tab drawn out to the next multiple of [size] columns, as a
/// browser sets it. Flutter gives a tab no width of its own.
String expandTabs(String text, int size) {
  if (!text.contains('\t')) return text;
  final spaced = StringBuffer();
  var column = 0;
  for (final character in text.characters) {
    if (character == '\t') {
      final spaces = size - column % size;
      spaced.write(' ' * spaces);
      column += spaces;
    } else {
      spaced.write(character);
      column = character == '\n' || character == '\r\n' ? 0 : column + 1;
    }
  }
  return spaced.toString();
}

/// Lines of code in the colours of their [language], which scroll sideways,
/// with the keys too. They can be selected and copied, and they run from left
/// to right on every page.
class CodeScroll extends StatefulWidget {
  final String code;
  final String? language;

  /// The [code] already marked up, drawn in place of the colours of its
  /// [language].
  final InlineSpan? highlighted;

  /// The style of the code, on top of the theme's font for code.
  final TextStyle? style;

  /// The room around the code. It scrolls with it. 14 above and below and 16
  /// beside it by default.
  final EdgeInsetsGeometry? padding;
  final RefractionSyntaxColors? syntaxColors;
  final Color? ringColor;

  /// The corners the ring follows.
  final BorderRadius? borderRadius;

  /// What a screen reader calls the code. The [language] by default, else
  /// "Code".
  final String? semanticLabel;

  const CodeScroll({
    super.key,
    required this.code,
    this.language,
    this.highlighted,
    this.style,
    this.padding,
    this.syntaxColors,
    this.ringColor,
    this.borderRadius,
    this.semanticLabel,
  });

  @override
  State<CodeScroll> createState() => _CodeScrollState();
}

class _CodeScrollState extends State<CodeScroll> {
  /// The columns of a tab in code, as the web sets them.
  static const int _tabSize = 2;

  /// The thickness of a browser's thin scrollbar.
  static const double _scrollbar = 6;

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
    // As in a browser, a line break at the end starts no line, and no code at
    // all takes none.
    final code = widget.code.endsWith('\n')
        ? widget.code.substring(0, widget.code.length - 1)
        : widget.code;
    // The arrow keys scroll it as it is laid out.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: KeyboardScrollRegion(
        borderRadius: widget.borderRadius,
        horizontal: _scroll,
        semanticLabel: widget.semanticLabel ?? widget.language ?? 'Code',
        ringColor: widget.ringColor,
        child: RawScrollbar(
          controller: _scroll,
          thickness: _scrollbar,
          radius: const Radius.circular(_scrollbar / 2),
          thumbColor: colors.mutedForeground.withValues(alpha: 0.4),
          child: SelectableWords(
            child: SingleChildScrollView(
              controller: _scroll,
              scrollDirection: Axis.horizontal,
              padding:
                  widget.padding ??
                  EdgeInsets.symmetric(
                    horizontal: data.spacingLg,
                    vertical: 14,
                  ),
              child: widget.code.isEmpty
                  ? const SizedBox.shrink()
                  : Text.rich(
                      TextSpan(
                        children: [
                          widget.highlighted ??
                              highlightedCode(
                                expandTabs(code, _tabSize),
                                language: widget.language,
                                colors: colors,
                                syntax: widget.syntaxColors,
                              ),
                        ],
                      ),
                      softWrap: false,
                      style: wholeLines(
                        codeText(data, data.resolvedTypography.body)
                            .copyWith(color: colors.foreground, height: 1.625)
                            .merge(widget.style),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
