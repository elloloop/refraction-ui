import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../internal/announce.dart';
import '../internal/code_scroll.dart';
import '../internal/code_text.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_syntax_colors.dart';
import '../theme/refraction_theme.dart';
import 'button.dart';
import '../internal/line_icons.dart';
import 'code_block/copy_field.dart'
    if (dart.library.js_interop) 'code_block/copy_field_web.dart';

/// The look of a [RefractionCodeBlock], down to the pixel.
///
/// What a field leaves out comes from the theme's tokens. The copy button is a
/// [RefractionButton] and takes its look from the theme's button style.
///
/// ```dart
/// RefractionCodeBlock(
///   style: const RefractionCodeBlockStyle(
///     borderRadius: BorderRadius.zero,
///     codeStyle: TextStyle(fontSize: 13),
///   ),
///   code: source,
/// )
/// ```
class RefractionCodeBlockStyle
    extends RefractionComponentStyle<RefractionCodeBlockStyle> {
  /// The fill.
  final Color? background;

  /// The outline, and the line under the header.
  final Color? borderColor;

  /// The width of both.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The shadow. There is none by default.
  final List<BoxShadow>? shadow;

  /// The room around the code. It scrolls with the code.
  final EdgeInsetsGeometry? padding;

  /// The code, on top of the theme's body in its font for code.
  final TextStyle? codeStyle;

  /// The colours of the code that [RefractionCodeBlock.language] can read.
  final RefractionSyntaxColors? syntaxColors;

  /// The ring around code that has the focus. The theme's ring by default.
  final Color? focusRingColor;

  /// The fill of the header.
  final Color? headerBackground;

  /// The least height of the header.
  final double? headerHeight;

  /// The language, on top of the theme's caption.
  final TextStyle? headerStyle;

  /// The copy button. Its [RefractionButtonStyle.foreground] is also the color
  /// of its icon.
  final RefractionButtonStyle? copyButtonStyle;

  /// The copy button once the code is copied.
  final Color? copiedColor;

  /// Creates a style. Everything is optional.
  const RefractionCodeBlockStyle({
    this.background,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.padding,
    this.codeStyle,
    this.syntaxColors,
    this.focusRingColor,
    this.headerBackground,
    this.headerHeight,
    this.headerStyle,
    this.copyButtonStyle,
    this.copiedColor,
  });

  @override
  RefractionCodeBlockStyle merge(RefractionCodeBlockStyle? other) {
    if (other == null) return this;
    return RefractionCodeBlockStyle(
      background: background ?? other.background,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      codeStyle: other.codeStyle?.merge(codeStyle) ?? codeStyle,
      syntaxColors:
          syntaxColors?.merge(other.syntaxColors) ?? other.syntaxColors,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      headerBackground: headerBackground ?? other.headerBackground,
      headerHeight: headerHeight ?? other.headerHeight,
      headerStyle: other.headerStyle?.merge(headerStyle) ?? headerStyle,
      copyButtonStyle:
          copyButtonStyle?.merge(other.copyButtonStyle) ??
          other.copyButtonStyle,
      copiedColor: copiedColor ?? other.copiedColor,
    );
  }
}

/// Code in a frame: its language above, a button that copies it, and the
/// colours of its syntax.
///
/// Long lines scroll sideways, with the arrow keys too. Code runs from left to
/// right in every language of the page.
class RefractionCodeBlock extends StatefulWidget {
  /// The string of code to display.
  final String code;

  /// Colours the [code], and stands at the start of the header. The common
  /// languages are known by their names and by the endings of their files,
  /// such as `dart`, `TypeScript`, `py` or `yaml`.
  final String? language;

  /// Stands in the header in place of the [language], such as the name of a
  /// file.
  final Widget? header;

  /// Whether a button in the header copies the [code]. Defaults to true.
  final bool showCopyButton;

  /// What a screen reader calls the code, said when it takes the focus to be
  /// scrolled with the arrow keys. The [language] by default, else "Code".
  final String? semanticLabel;

  /// The [code] as your own highlighter marked it up, drawn in place of the
  /// colours that [language] gives. What is copied is still the [code].
  final InlineSpan? highlighted;

  /// The look of this block. It comes before the theme's
  /// [RefractionCodeBlockStyle].
  final RefractionCodeBlockStyle? style;

  /// Creates a [RefractionCodeBlock].
  const RefractionCodeBlock({
    super.key,
    required this.code,
    this.language,
    this.header,
    this.showCopyButton = true,
    this.semanticLabel,
    this.highlighted,
    this.style,
  });

  @override
  State<RefractionCodeBlock> createState() => _RefractionCodeBlockState();
}

/// [span] with each tab drawn out to its stop, two columns apart, as the code
/// itself is: Flutter gives a tab no width of its own.
InlineSpan _withTabStops(InlineSpan span) {
  const size = 2;
  // What stands on the line so far, which may come from several spans.
  var line = '';
  InlineSpan spaced(InlineSpan span) {
    if (span is! TextSpan) return span;
    String? text;
    if (span.text case final own?) {
      text = expandTabs(
        line + own,
        size,
      ).substring(expandTabs(line, size).length);
      line = (line + own).split('\n').last;
    }
    return TextSpan(
      text: text,
      style: span.style,
      recognizer: span.recognizer,
      semanticsLabel: span.semanticsLabel,
      children: span.children?.map(spaced).toList(),
    );
  }

  return spaced(span);
}

class _RefractionCodeBlockState extends State<RefractionCodeBlock> {
  Timer? _reset;

  bool get _copied => _reset?.isActive ?? false;

  @override
  void dispose() {
    _reset?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    try {
      await Clipboard.setData(ClipboardData(text: widget.code));
    } on PlatformException {
      // A web page can be refused the clipboard. Where the old way fails too,
      // the button goes on saying "Copy".
      if (!copyFromField(widget.code)) return;
    }
    if (!mounted) return;
    announce(context, 'Copied');
    _reset?.cancel();
    setState(() {
      _reset = Timer(const Duration(seconds: 2), () => setState(() {}));
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final type = data.resolvedTypography;
    final style = RefractionComponentStyle.resolve(context, widget.style);

    final radius = style?.borderRadius ?? BorderRadius.circular(data.radiusLg);
    final line = BorderSide(
      color: style?.borderColor ?? colors.border,
      width: style?.borderWidth ?? data.lineWidth,
    );
    final header =
        widget.header ??
        switch (widget.language) {
          final language? => Text(
            language,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: style?.headerStyle?.fontWeight ?? FontWeight.w500,
            ),
          ),
          null => null,
        };

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: style?.background ?? colors.surfaceSubtle,
        borderRadius: radius,
        border: Border.fromBorderSide(line),
        boxShadow: style?.shadow,
      ),
      child: ClipRRect(
        // Inside the outline, so that the header follows its inner edge.
        borderRadius: radius - BorderRadius.circular(line.width),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (header != null || widget.showCopyButton)
              Container(
                constraints: BoxConstraints(
                  minHeight:
                      style?.headerHeight ??
                      data.controlHeightSm + data.spacingSm,
                ),
                padding: EdgeInsetsDirectional.only(
                  start: data.spacingLg,
                  // The button's fill reaches past the edge of the code, its
                  // text does not.
                  end: widget.showCopyButton ? data.spacingSm : data.spacingLg,
                ),
                decoration: BoxDecoration(
                  color: style?.headerBackground,
                  border: Border(bottom: line),
                ),
                child: Row(
                  spacing: data.spacingMd,
                  children: [
                    Expanded(
                      child: DefaultTextStyle.merge(
                        style: wholeLines(
                          type.caption
                              .copyWith(
                                color: colors.mutedForeground,
                                height: 1.5,
                              )
                              .merge(style?.headerStyle),
                        ),
                        child: header ?? const SizedBox.shrink(),
                      ),
                    ),
                    if (widget.showCopyButton) _copyButton(context, style),
                  ],
                ),
              ),
            CodeScroll(
              code: widget.code,
              language: widget.language,
              highlighted: switch (widget.highlighted) {
                final span? => _withTabStops(span),
                null => null,
              },
              style: style?.codeStyle,
              padding: style?.padding,
              syntaxColors: style?.syntaxColors,
              ringColor: style?.focusRingColor,
              semanticLabel: widget.semanticLabel,
            ),
          ],
        ),
      ),
    );
  }

  Widget _copyButton(BuildContext context, RefractionCodeBlockStyle? style) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final copied = style?.copiedColor ?? colors.successText;
    final quiet = RefractionButtonStyle(
      foreground: colors.mutedForeground,
      hoverForeground: colors.accentForeground,
      borderRadius: BorderRadius.circular(data.radiusSm),
      height: data.controlHeightSm - data.spacingXs,
      padding: EdgeInsets.symmetric(horizontal: data.spacingSm),
      ringGap: 0,
    );
    final own = style?.copyButtonStyle?.merge(quiet) ?? quiet;
    return RefractionButton(
      variant: RefractionButtonVariant.ghost,
      size: RefractionButtonSize.sm,
      onPressed: _copy,
      style: _copied
          ? RefractionButtonStyle(
              foreground: copied,
              // The pointer is still over it; its fill would dull the color.
              hoverBackground: Colors.transparent,
            ).merge(own)
          : own,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: data.spacingXs,
        children: [
          RefractionIcon(
            _copied ? RefractionIcons.check : RefractionIcons.copy,
            size: data.resolvedTypography.body.fontSize,
          ),
          Semantics(
            liveRegion: needsLiveRegion(context),
            child: Text(_copied ? 'Copied' : 'Copy'),
          ),
        ],
      ),
    );
  }
}
