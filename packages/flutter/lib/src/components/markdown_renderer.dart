import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:markdown/markdown.dart' as md;
import '../internal/code_text.dart';
import '../internal/keyboard_scroll_region.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of a [RefractionMarkdownRenderer], down to the pixel.
///
/// What a field leaves out comes from the theme's tokens.
///
/// ```dart
/// RefractionMarkdownRenderer(
///   style: const RefractionMarkdownRendererStyle(
///     textStyle: TextStyle(fontSize: 16),
///     quoteBorderColor: Color(0xFF7C3AED),
///   ),
///   content: text,
/// )
/// ```
class RefractionMarkdownRendererStyle
    extends RefractionComponentStyle<RefractionMarkdownRendererStyle> {
  /// The text, on top of the theme's body. Headings and code follow its size.
  final TextStyle? textStyle;

  /// All headings, on top of the theme's title. Leave the size out, or all six
  /// get the same.
  final TextStyle? headingStyle;

  /// Bold words, on top of the text around them.
  final TextStyle? strongStyle;

  /// Links, on top of the text around them.
  final TextStyle? linkStyle;

  /// Code in a sentence. Its fill is `backgroundColor`.
  final TextStyle? codeStyle;

  /// A block of code.
  final TextStyle? codeBlockStyle;

  /// The fill of a block of code.
  final Color? codeBlockBackground;

  /// The outline of a block of code.
  final Color? codeBlockBorderColor;

  /// The corners of a block of code.
  final BorderRadius? codeBlockBorderRadius;

  /// The room in a block of code. It scrolls with the code.
  final EdgeInsetsGeometry? codeBlockPadding;

  /// The line beside a quote.
  final Color? quoteBorderColor;

  /// The width of that line.
  final double? quoteBorderWidth;

  /// The fill of a quote. There is none by default.
  final Color? quoteBackground;

  /// Bullets and numbers of lists.
  final TextStyle? markerStyle;

  /// The first row of a table.
  final TextStyle? tableHeaderStyle;

  /// Rules, and the lines of tables.
  final Color? lineColor;

  /// The width of the outline of a block of code, of rules and of the lines of
  /// tables.
  final double? borderWidth;

  /// The gap between paragraphs, lists and all other blocks.
  final double? blockSpacing;

  /// What a heading adds to the gap above it.
  final double? headingSpacing;

  /// Creates a style. Everything is optional.
  const RefractionMarkdownRendererStyle({
    this.textStyle,
    this.headingStyle,
    this.strongStyle,
    this.linkStyle,
    this.codeStyle,
    this.codeBlockStyle,
    this.codeBlockBackground,
    this.codeBlockBorderColor,
    this.codeBlockBorderRadius,
    this.codeBlockPadding,
    this.quoteBorderColor,
    this.quoteBorderWidth,
    this.quoteBackground,
    this.markerStyle,
    this.tableHeaderStyle,
    this.lineColor,
    this.borderWidth,
    this.blockSpacing,
    this.headingSpacing,
  });

  @override
  RefractionMarkdownRendererStyle merge(
    RefractionMarkdownRendererStyle? other,
  ) {
    if (other == null) return this;
    return RefractionMarkdownRendererStyle(
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      headingStyle: other.headingStyle?.merge(headingStyle) ?? headingStyle,
      strongStyle: other.strongStyle?.merge(strongStyle) ?? strongStyle,
      linkStyle: other.linkStyle?.merge(linkStyle) ?? linkStyle,
      codeStyle: other.codeStyle?.merge(codeStyle) ?? codeStyle,
      codeBlockStyle:
          other.codeBlockStyle?.merge(codeBlockStyle) ?? codeBlockStyle,
      codeBlockBackground: codeBlockBackground ?? other.codeBlockBackground,
      codeBlockBorderColor: codeBlockBorderColor ?? other.codeBlockBorderColor,
      codeBlockBorderRadius:
          codeBlockBorderRadius ?? other.codeBlockBorderRadius,
      codeBlockPadding: codeBlockPadding ?? other.codeBlockPadding,
      quoteBorderColor: quoteBorderColor ?? other.quoteBorderColor,
      quoteBorderWidth: quoteBorderWidth ?? other.quoteBorderWidth,
      quoteBackground: quoteBackground ?? other.quoteBackground,
      markerStyle: other.markerStyle?.merge(markerStyle) ?? markerStyle,
      tableHeaderStyle:
          other.tableHeaderStyle?.merge(tableHeaderStyle) ?? tableHeaderStyle,
      lineColor: lineColor ?? other.lineColor,
      borderWidth: borderWidth ?? other.borderWidth,
      blockSpacing: blockSpacing ?? other.blockSpacing,
      headingSpacing: headingSpacing ?? other.headingSpacing,
    );
  }
}

/// A component that renders Markdown content using Refraction's typography
/// and colors, making it fit seamlessly into the design system.
///
/// It uses [MarkdownBody] under the hood, meaning it does not inject its
/// own scrolling by default, allowing it to be easily placed inside any layout.
class RefractionMarkdownRenderer extends StatelessWidget {
  /// The raw markdown content to render.
  final String content;

  /// Whether the markdown should shrink-wrap its contents.
  /// True by default for embedding in scrollable views.
  final bool shrinkWrap;

  /// Callback when a link is tapped.
  final void Function(String text, String? href, String title)? onTapLink;

  /// The look of this text. It comes before the theme's
  /// [RefractionMarkdownRendererStyle].
  final RefractionMarkdownRendererStyle? style;

  /// Creates a [RefractionMarkdownRenderer].
  const RefractionMarkdownRenderer({
    super.key,
    required this.content,
    this.shrinkWrap = true,
    this.onTapLink,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final type = data.resolvedTypography;
    final style = RefractionComponentStyle.resolve(context, this.style);

    final text = type.body
        .copyWith(color: colors.foreground)
        .merge(style?.textStyle);
    final size = text.fontSize!;
    TextStyle heading(double scale, double height) => type.title
        .copyWith(
          fontSize: size * scale,
          height: height,
          color: colors.foreground,
        )
        .merge(style?.headingStyle);

    final code = codeText(data, const TextStyle())
        .copyWith(
          color: colors.foreground,
          // A tint, so that it also shows on a muted surface.
          backgroundColor: colors.foreground.withValues(alpha: 0.07),
        )
        .merge(style?.codeStyle);
    final link = TextStyle(
      color: colors.primaryText,
      fontWeight: FontWeight.w500,
      decoration: TextDecoration.underline,
    ).merge(style?.linkStyle);

    final line = BorderSide(
      color: style?.lineColor ?? colors.border,
      width: style?.borderWidth ?? data.borderWidth,
    );
    final gap = style?.blockSpacing ?? data.spacingMd;

    final styleSheet = MarkdownStyleSheet(
      p: text,
      h1: heading(2, 1.2),
      h2: heading(1.5, 1.3),
      h3: heading(1.25, 1.4),
      h4: heading(1.125, 1.4),
      h5: heading(1, 1.5),
      h6: heading(0.875, 1.5),
      a: link.copyWith(
        decorationColor:
            link.decorationColor ??
            link.color?.withValues(alpha: link.color!.a * 0.4),
      ),
      strong: const TextStyle(
        fontWeight: FontWeight.w600,
      ).merge(style?.strongStyle),
      em: const TextStyle(fontStyle: FontStyle.italic),
      del: const TextStyle(decoration: TextDecoration.lineThrough),
      // Without a size it would be that of the app's Material theme.
      code: code.copyWith(fontSize: code.fontSize ?? size * 0.875),
      codeblockDecoration: BoxDecoration(
        color: style?.codeBlockBackground ?? colors.surfaceSubtle,
        borderRadius:
            style?.codeBlockBorderRadius ??
            BorderRadius.circular(data.radiusMd),
        border: Border.all(
          color: style?.codeBlockBorderColor ?? colors.border,
          width: line.width,
        ),
      ),
      blockquoteDecoration: BoxDecoration(
        color: style?.quoteBackground,
        border: BorderDirectional(
          start: BorderSide(
            color: style?.quoteBorderColor ?? colors.border,
            width: style?.quoteBorderWidth ?? 3,
          ),
        ),
      ),
      blockquotePadding: EdgeInsetsDirectional.only(
        start: data.spacingLg,
        top: data.spacingXs,
        bottom: data.spacingXs,
      ).resolve(Directionality.of(context)),
      blockquote: text,
      horizontalRuleDecoration: BoxDecoration(border: Border(top: line)),
      listBullet: text
          .copyWith(color: colors.mutedForeground)
          .merge(style?.markerStyle),
      listIndent: data.spacingXl,
      checkbox: text.copyWith(color: colors.mutedForeground),
      tableHead: text
          .copyWith(fontWeight: FontWeight.w600)
          .merge(style?.tableHeaderStyle),
      tableHeadAlign: TextAlign.start,
      tableBody: text,
      tableBorder: TableBorder(horizontalInside: line, bottom: line),
      tableCellsPadding: EdgeInsets.symmetric(
        horizontal: data.spacingSm,
        vertical: data.spacingSm,
      ),
      blockSpacing: gap,
    );

    final top = _Top();
    final codeBuilder = _CodeBuilder(
      top: top,
      link: styleSheet.a!,
      code: code,
      blockStyle: codeText(data, text)
          .copyWith(fontSize: size * 0.875, color: colors.foreground)
          .merge(style?.codeBlockStyle),
      blockPadding:
          style?.codeBlockPadding ??
          EdgeInsets.symmetric(
            horizontal: data.spacingLg,
            vertical: data.spacingMd,
          ),
    );
    final headings = _BlockPadding(
      top,
      above: style?.headingSpacing ?? data.spacingMd,
    );
    final block = _BlockPadding(top);

    return Semantics(
      label: 'Rendered markdown content',
      child: MarkdownBody(
        data: content,
        styleSheet: styleSheet,
        onTapLink: onTapLink,
        shrinkWrap: shrinkWrap,
        extensionSet: md.ExtensionSet.gitHubFlavored,
        builders: {'code': codeBuilder, 'pre': codeBuilder},
        paddingBuilders: {
          for (final tag in const ['h1', 'h2', 'h3', 'h4', 'h5', 'h6'])
            tag: headings,
          for (final tag in const [
            'p',
            'ul',
            'ol',
            'blockquote',
            'pre',
            'table',
            'hr',
          ])
            tag: block,
        },
      ),
    );
  }
}

/// Whether anything is drawn yet.
class _Top {
  bool passed = false;
}

/// The room [above] a kind of block, on top of the gap between all of them.
/// The first block of a text has none, so that it starts where it is put.
class _BlockPadding extends MarkdownPaddingBuilder {
  final _Top top;
  final double above;
  bool _first = false;

  _BlockPadding(this.top, {this.above = 0});

  @override
  void visitElementBefore(md.Element element) {
    _first = !top.passed;
    top.passed = true;
  }

  @override
  EdgeInsets getPadding() => EdgeInsets.only(top: _first ? 0 : above);
}

/// Draws code: in a sentence a little smaller than the words around it, in a
/// block with a scroll region that the arrow keys move too.
class _CodeBuilder extends MarkdownElementBuilder {
  final _Top top;

  /// The style of links.
  final TextStyle link;

  /// The style of code in a sentence, without a size unless it was given one.
  final TextStyle code;
  final TextStyle blockStyle;
  final EdgeInsetsGeometry blockPadding;
  bool _inBlock = false;

  _CodeBuilder({
    required this.top,
    required this.link,
    required this.code,
    required this.blockStyle,
    required this.blockPadding,
  });

  /// Each reading of the text begins with this question, a second one of the
  /// same widget too.
  @override
  bool isBlockElement() {
    top.passed = false;
    return false;
  }

  @override
  void visitElementBefore(md.Element element) {
    if (element.tag == 'pre') _inBlock = true;
  }

  /// Only a block of code gets here, not code in a sentence.
  @override
  Widget visitText(md.Text text, TextStyle? preferredStyle) => _CodeScroll(
    code: text.text.replaceAll(RegExp(r'\n$'), ''),
    style: blockStyle,
    padding: blockPadding,
  );

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    if (element.tag == 'pre') {
      _inBlock = false;
      return null;
    }
    final size = parentStyle?.fontSize;
    // What is returned here cannot be pressed, so code in a link is left as it
    // is: in the size of the link.
    final inLink =
        parentStyle?.color == link.color &&
        parentStyle?.decorationColor == link.decorationColor;
    if (_inBlock || inLink || size == null) return null;
    return Text.rich(
      TextSpan(
        text: element.textContent,
        style: parentStyle!.copyWith(fontSize: size * 0.875).merge(code),
      ),
    );
  }
}

class _CodeScroll extends StatefulWidget {
  final String code;
  final TextStyle style;
  final EdgeInsetsGeometry padding;

  const _CodeScroll({
    required this.code,
    required this.style,
    required this.padding,
  });

  @override
  State<_CodeScroll> createState() => _CodeScrollState();
}

class _CodeScrollState extends State<_CodeScroll> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => KeyboardScrollRegion(
    horizontal: _scroll,
    semanticLabel: 'Code',
    child: SingleChildScrollView(
      controller: _scroll,
      scrollDirection: Axis.horizontal,
      padding: widget.padding,
      child: Text(widget.code, softWrap: false, style: widget.style),
    ),
  );
}
