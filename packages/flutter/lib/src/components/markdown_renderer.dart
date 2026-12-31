import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:markdown/markdown.dart' as md;

import '../data/emoji_renderers.dart';
import '../data/emoji_types.dart';
import '../internal/code_scroll.dart';
import '../internal/code_text.dart';
import '../internal/link_address.dart';
import '../internal/linked_text.dart';
import '../internal/selectable_words.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_syntax_colors.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'emoji_text.dart';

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
  /// The fill behind the whole text. There is none by default.
  final Color? background;

  /// The text, on top of the theme's body. Headings, code and gaps follow its
  /// size, which comes before the one of [RefractionMarkdownRenderer.size].
  final TextStyle? textStyle;

  /// All headings, on top of the theme's title. Leave the size out, or all six
  /// get the same.
  final TextStyle? headingStyle;

  /// Bold words, on top of the text around them.
  final TextStyle? strongStyle;

  /// Links, on top of the text around them.
  final TextStyle? linkStyle;

  /// A link under the pointer, on top of [linkStyle]. Its line gets the full
  /// colour of the link by default.
  final TextStyle? linkHoverStyle;

  /// The focus ring of links and blocks of code.
  final Color? focusRingColor;

  /// Code in a sentence. Its fill is `backgroundColor`.
  final TextStyle? codeStyle;

  /// The corners of that fill, and of the focus ring of a link.
  final BorderRadius? codeBorderRadius;

  /// A block of code.
  final TextStyle? codeBlockStyle;

  /// The fill of a block of code.
  final Color? codeBlockBackground;

  /// The outline of a block of code.
  final Color? codeBlockBorderColor;

  /// The width of that outline. It is [borderWidth] by default.
  final double? codeBlockBorderWidth;

  /// The corners of a block of code.
  final BorderRadius? codeBlockBorderRadius;

  /// The room in a block of code. It scrolls with the code.
  final EdgeInsetsGeometry? codeBlockPadding;

  /// The colours that mark up blocks of code. Those it leaves out come from
  /// the theme.
  final RefractionSyntaxColors? syntaxColors;

  /// The text of a quote, on top of the text around it.
  final TextStyle? quoteStyle;

  /// The line beside a quote.
  final Color? quoteBorderColor;

  /// The width of that line.
  final double? quoteBorderWidth;

  /// The fill of a quote. There is none by default.
  final Color? quoteBackground;

  /// Bullets and numbers of lists.
  final TextStyle? markerStyle;

  /// The corners of a task checkbox.
  final double? taskRadius;

  /// The first row of a table.
  final TextStyle? tableHeaderStyle;

  /// Rules, and the lines of tables.
  final Color? lineColor;

  /// The width of the outline of a block of code, of rules and of the lines of
  /// tables.
  final double? borderWidth;

  /// The gap between paragraphs, lists and all other blocks. Without it each
  /// kind has its own, which grows with the text.
  final double? blockSpacing;

  /// What a heading adds to the gap above it. Without it and [blockSpacing],
  /// a heading stands near the text that it is over and far from the one before.
  final double? headingSpacing;

  /// Corrections for single sizes. They win over the fields beside them.
  final Map<RefractionMarkdownRendererSize, RefractionMarkdownRendererStyle>
  sizes;

  /// Creates a style. Everything is optional.
  const RefractionMarkdownRendererStyle({
    this.background,
    this.textStyle,
    this.headingStyle,
    this.strongStyle,
    this.linkStyle,
    this.linkHoverStyle,
    this.focusRingColor,
    this.codeStyle,
    this.codeBorderRadius,
    this.codeBlockStyle,
    this.codeBlockBackground,
    this.codeBlockBorderColor,
    this.codeBlockBorderWidth,
    this.codeBlockBorderRadius,
    this.codeBlockPadding,
    this.syntaxColors,
    this.quoteStyle,
    this.quoteBorderColor,
    this.quoteBorderWidth,
    this.quoteBackground,
    this.markerStyle,
    this.taskRadius,
    this.tableHeaderStyle,
    this.lineColor,
    this.borderWidth,
    this.blockSpacing,
    this.headingSpacing,
    this.sizes = const {},
  });

  @override
  RefractionMarkdownRendererStyle merge(
    RefractionMarkdownRendererStyle? other,
  ) {
    if (other == null) return this;
    return RefractionMarkdownRendererStyle(
      background: background ?? other.background,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      headingStyle: other.headingStyle?.merge(headingStyle) ?? headingStyle,
      strongStyle: other.strongStyle?.merge(strongStyle) ?? strongStyle,
      linkStyle: other.linkStyle?.merge(linkStyle) ?? linkStyle,
      linkHoverStyle:
          other.linkHoverStyle?.merge(linkHoverStyle) ?? linkHoverStyle,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      codeStyle: other.codeStyle?.merge(codeStyle) ?? codeStyle,
      codeBorderRadius: codeBorderRadius ?? other.codeBorderRadius,
      codeBlockStyle:
          other.codeBlockStyle?.merge(codeBlockStyle) ?? codeBlockStyle,
      codeBlockBackground: codeBlockBackground ?? other.codeBlockBackground,
      codeBlockBorderColor: codeBlockBorderColor ?? other.codeBlockBorderColor,
      codeBlockBorderWidth: codeBlockBorderWidth ?? other.codeBlockBorderWidth,
      codeBlockBorderRadius:
          codeBlockBorderRadius ?? other.codeBlockBorderRadius,
      codeBlockPadding: codeBlockPadding ?? other.codeBlockPadding,
      syntaxColors: other.syntaxColors?.merge(syntaxColors) ?? syntaxColors,
      quoteStyle: other.quoteStyle?.merge(quoteStyle) ?? quoteStyle,
      quoteBorderColor: quoteBorderColor ?? other.quoteBorderColor,
      quoteBorderWidth: quoteBorderWidth ?? other.quoteBorderWidth,
      quoteBackground: quoteBackground ?? other.quoteBackground,
      markerStyle: other.markerStyle?.merge(markerStyle) ?? markerStyle,
      taskRadius: taskRadius ?? other.taskRadius,
      tableHeaderStyle:
          other.tableHeaderStyle?.merge(tableHeaderStyle) ?? tableHeaderStyle,
      lineColor: lineColor ?? other.lineColor,
      borderWidth: borderWidth ?? other.borderWidth,
      blockSpacing: blockSpacing ?? other.blockSpacing,
      headingSpacing: headingSpacing ?? other.headingSpacing,
      sizes: sizes.isEmpty ? other.sizes : sizes,
    );
  }

  /// The style of a text in one size: the corrections for it, then the fields
  /// that hold for every size.
  RefractionMarkdownRendererStyle of(RefractionMarkdownRendererSize size) =>
      sizes[size]?.merge(this) ?? this;

  /// The style of a text in [context], with [own] before the theme's.
  static RefractionMarkdownRendererStyle? resolve(
    BuildContext context,
    RefractionMarkdownRendererStyle? own,
    RefractionMarkdownRendererSize size,
  ) {
    final themed = RefractionTheme.of(
      context,
    ).data.componentStyle<RefractionMarkdownRendererStyle>()?.of(size);
    return own?.of(size).merge(themed) ?? themed;
  }
}

/// How large the text of a [RefractionMarkdownRenderer] is, and with it
/// everything in it.
enum RefractionMarkdownRendererSize {
  /// The size of the theme's body text, for a message or a note.
  sm,

  /// One step larger, for a page that is read.
  defaultSize,

  /// Two steps larger, for a long text that stands alone.
  lg,
}

/// Shows Markdown in the look of the theme: headings, bold, italic and struck
/// text, links, lists in one another, tasks, quotes, tables, rules, pictures,
/// footnotes and code.
///
/// ```dart
/// RefractionMarkdownRenderer(
///   content: message.text,
///   size: RefractionMarkdownRendererSize.sm,
///   lineBreaks: true,
///   onTapLink: (text, href, title) => open(href),
/// )
/// ```
///
/// It does not scroll by itself, so that it can stand in any layout. HTML in
/// the text is shown as it was written.
class RefractionMarkdownRenderer extends StatefulWidget {
  /// The Markdown.
  final String content;

  /// The size of the text, and of everything that follows it.
  final RefractionMarkdownRendererSize size;

  /// Changes the address of each link before [onTapLink] gets it, for example
  /// one that begins in the folder of the text.
  final String Function(String url)? linkResolver;

  /// Starts a new line for each one in the text, as in a chat message. Without
  /// it, lines that follow each other are one paragraph.
  final bool lineBreaks;

  /// Whether pictures are shown, which are loaded from wherever the text says.
  /// Else each is a link of its description.
  final bool images;

  /// Says which pictures are shown, by their address as it was written, which
  /// may be relative. Any other is a link of its description, and is not loaded.
  final bool Function(String url)? allowImage;

  /// Whether the markdown should shrink-wrap its contents.
  /// True by default for embedding in scrollable views.
  final bool shrinkWrap;

  /// Callback when a link is tapped. Without it links do nothing.
  final void Function(String text, String? href, String title)? onTapLink;

  /// What a screen reader calls the whole text.
  final String semanticLabel;

  /// Whether the emoji in the words are drawn as pictures, so that they look
  /// the same everywhere. Those in code stay as they are.
  final bool emojiArtwork;

  /// Draws the emoji as pictures. By default the Twemoji pictures that come
  /// with the package. Giving one turns [emojiArtwork] on.
  final EmojiRenderer? emojiRenderer;

  /// The look of this text. It comes before the theme's
  /// [RefractionMarkdownRendererStyle].
  final RefractionMarkdownRendererStyle? style;

  /// Creates a [RefractionMarkdownRenderer].
  const RefractionMarkdownRenderer({
    super.key,
    required this.content,
    this.size = RefractionMarkdownRendererSize.defaultSize,
    this.linkResolver,
    this.lineBreaks = false,
    this.images = true,
    this.allowImage,
    this.shrinkWrap = true,
    this.onTapLink,
    this.semanticLabel = 'Rendered markdown content',
    this.emojiArtwork = false,
    this.emojiRenderer,
    this.style,
  });

  @override
  State<RefractionMarkdownRenderer> createState() =>
      _RefractionMarkdownRendererState();
}

class _RefractionMarkdownRendererState
    extends State<RefractionMarkdownRenderer> {
  late List<md.Node> _nodes = _read(widget.content);

  /// GitHub's Markdown, without the blocks of HTML that nothing here can show.
  static List<md.Node> _read(String content) => md.Document(
    extensionSet: md.ExtensionSet.none,
    withDefaultBlockSyntaxes: false,
    blockSyntaxes: const [
      md.EmptyBlockSyntax(),
      md.FencedCodeBlockSyntax(),
      md.TableSyntax(),
      md.SetextHeaderSyntax(),
      md.HeaderSyntax(),
      md.CodeBlockSyntax(),
      md.BlockquoteSyntax(),
      md.HorizontalRuleSyntax(),
      md.UnorderedListWithCheckboxSyntax(),
      md.OrderedListWithCheckboxSyntax(),
      md.FootnoteDefSyntax(),
      md.LinkReferenceDefinitionSyntax(),
      md.ParagraphSyntax(),
    ],
    inlineSyntaxes: [
      md.InlineHtmlSyntax(),
      md.StrikethroughSyntax(),
      md.AutolinkExtensionSyntax(),
    ],
    encodeHtml: false,
  ).parse(_outdented(content));

  /// A text that is indented as a whole, as it is in code, without that.
  static String _outdented(String text) {
    final lines = const LineSplitter().convert(text);
    int? indent;
    for (final line in lines) {
      final words = line.trimLeft();
      if (words.isEmpty) continue;
      final own = line.length - words.length;
      indent = math.min(indent ?? own, own);
    }
    if (indent == null || indent == 0) return text;
    return [
      for (final line in lines)
        line.length > indent ? line.substring(indent) : '',
    ].join('\n');
  }

  @override
  void didUpdateWidget(RefractionMarkdownRenderer old) {
    super.didUpdateWidget(old);
    if (old.content != widget.content) _nodes = _read(widget.content);
  }

  @override
  Widget build(BuildContext context) {
    final style = RefractionMarkdownRendererStyle.resolve(
      context,
      widget.style,
      widget.size,
    );
    final text = SelectableWords(
      child: _Writer(context, widget, style).write(_nodes),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: switch (style?.background) {
        final color? => ColoredBox(color: color, child: text),
        null => text,
      },
    );
  }
}

/// A heading's size, in the size of the text, and its line height and the room
/// around it, in its own size.
typedef _Heading = ({double size, double? height, double above, double below});

/// The measures of a size, in the size of its text. They are those that the web
/// takes from the typography plugin of Tailwind.
class _Measures {
  /// The size of the text, in the size of the theme's body text.
  final double text;

  /// Above and below paragraphs and lists.
  final double block;

  /// Above and below the same inside a list.
  final double nested;
  final double quote;
  final double quoteIndent;
  final double codeBlock;
  final List<_Heading> headings;

  const _Measures({
    required this.text,
    required this.block,
    required this.nested,
    required this.quote,
    required this.quoteIndent,
    required this.codeBlock,
    required this.headings,
  });

  /// Around a rule, and around a table.
  static const double rule = 2;

  /// Between the box of a task and its words.
  static const double taskGap = 0.4;

  /// Around an item of a list.
  static const double item = 0.375;

  static const _Heading _small = (
    size: 0.875,
    height: null,
    above: 1.5,
    below: 0.5,
  );

  static _Measures of(RefractionMarkdownRendererSize size) => switch (size) {
    RefractionMarkdownRendererSize.sm => const _Measures(
      text: 1,
      block: 8 / 7,
      nested: 4 / 7,
      quote: 4 / 3,
      quoteIndent: 10 / 9,
      codeBlock: 35 / 24,
      headings: [
        (size: 15 / 7, height: 1.2, above: 0, below: 0.8),
        (size: 10 / 7, height: 1.4, above: 1.6, below: 0.8),
        (size: 9 / 7, height: 14 / 9, above: 14 / 9, below: 4 / 9),
        (size: 1, height: 10 / 7, above: 10 / 7, below: 4 / 7),
        _small,
        _small,
      ],
    ),
    RefractionMarkdownRendererSize.defaultSize => const _Measures(
      text: 8 / 7,
      block: 1.25,
      nested: 0.75,
      quote: 1.6,
      quoteIndent: 1,
      codeBlock: 1.5,
      headings: [
        (size: 2.25, height: 10 / 9, above: 0, below: 8 / 9),
        (size: 1.5, height: 4 / 3, above: 2, below: 1),
        (size: 1.25, height: 1.6, above: 1.6, below: 0.6),
        (size: 1, height: 1.5, above: 1.5, below: 0.5),
        _small,
        _small,
      ],
    ),
    RefractionMarkdownRendererSize.lg => const _Measures(
      text: 9 / 7,
      block: 4 / 3,
      nested: 8 / 9,
      quote: 5 / 3,
      quoteIndent: 1,
      codeBlock: 1.75,
      headings: [
        (size: 8 / 3, height: 1, above: 0, below: 5 / 6),
        (size: 5 / 3, height: 4 / 3, above: 28 / 15, below: 16 / 15),
        (size: 4 / 3, height: 1.5, above: 5 / 3, below: 2 / 3),
        (size: 1, height: 14 / 9, above: 16 / 9, below: 4 / 9),
        _small,
        _small,
      ],
    ),
  };
}

/// A block with the room it keeps above and below. Of two that meet, the larger
/// one counts, as on the web.
class _Block {
  final Widget child;
  final double above;
  final double below;

  /// Whether only its own room counts below it: words belong to the heading
  /// over them.
  final bool leads;
  final bool heading;

  const _Block(
    this.child, {
    this.above = 0,
    this.below = 0,
    this.leads = false,
    this.heading = false,
  });

  /// [child] in place of this block's, with at least the room given.
  _Block around(Widget child, double room) =>
      _Block(child, above: math.max(above, room), below: math.max(below, room));
}

/// The columns of a table as a browser lays them out: what is left, or what is
/// missing, is shared in the measure of what their words ask for.
class _SharedByWords extends IntrinsicColumnWidth {
  const _SharedByWords();

  @override
  double? flex(Iterable<RenderBox> cells) {
    var widest = 0.0;
    for (final cell in cells) {
      widest = math.max(widest, cell.getMaxIntrinsicWidth(double.infinity));
    }
    return widest > 0 ? widest : null;
  }
}

/// Draws the blocks of a text.
class _Writer {
  final BuildContext context;
  final RefractionMarkdownRenderer widget;
  final RefractionMarkdownRendererStyle? style;
  final RefractionThemeData data;
  final _Measures measures;
  late final TextStyle text = data.resolvedTypography.body
      .copyWith(
        color: data.colors.foreground,
        fontSize: data.resolvedTypography.body.fontSize! * measures.text,
        height: 1.625,
        // The words in the middle of their line, as on the web.
        leadingDistribution: TextLeadingDistribution.even,
      )
      .merge(style?.textStyle);
  late final double em = text.fontSize!;
  late final BorderSide line = BorderSide(
    color: style?.lineColor ?? data.colors.border,
    width: style?.borderWidth ?? data.lineWidth,
  );

  _Writer(this.context, this.widget, this.style)
    : data = RefractionTheme.of(context).data,
      measures = _Measures.of(widget.size);

  static const _blocks = {
    'h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'p', 'ul', 'ol', 'blockquote', 'pre',
    'table', 'hr', 'section', //
  };

  Widget write(List<md.Node> nodes) =>
      _column(_read(nodes, text), whole: true).child;

  /// [blocks] under each other. The room of the first above it and of the last
  /// below it is that of the whole.
  _Block _column(List<_Block> blocks, {bool whole = false}) {
    if (blocks.isEmpty) return const _Block(SizedBox.shrink());
    final fills = !widget.shrinkWrap;
    if (blocks.length == 1 && !(whole && fills)) return blocks.single;
    final children = <Widget>[];
    for (final (index, block) in blocks.indexed) {
      if (index > 0) {
        children.add(SizedBox(height: _gap(blocks[index - 1], block)));
      }
      children.add(block.child);
    }
    return _Block(
      Column(
        mainAxisSize: whole && fills ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: fills
            ? CrossAxisAlignment.stretch
            : CrossAxisAlignment.start,
        children: children,
      ),
      above: blocks.first.above,
      below: blocks.last.below,
    );
  }

  double _gap(_Block upper, _Block lower) {
    final all = style?.blockSpacing;
    final heading = style?.headingSpacing;
    if (all == null && (heading == null || !lower.heading)) {
      return upper.leads ? upper.below : math.max(upper.below, lower.above);
    }
    return (all ?? em * measures.block) +
        (lower.heading ? heading ?? data.spacingMd : 0);
  }

  /// The blocks of [nodes], whose text is in the style [around] them. Words
  /// that stand between blocks, as in a list without gaps, are one of their
  /// own. [depth] counts the lists around them.
  List<_Block> _read(
    List<md.Node>? nodes,
    TextStyle around, {
    int depth = 0,
    bool? done,
  }) {
    final blocks = <_Block>[];
    var words = <md.Node>[];
    void flush() {
      final line = _line(words, around);
      if (line != null) blocks.add(_Block(line));
      words = [];
    }

    for (final node in nodes ?? const <md.Node>[]) {
      if (node is md.Element && _blocks.contains(node.tag)) {
        flush();
        blocks.add(_block(node, around, depth));
      } else {
        words.add(node);
      }
    }
    flush();
    if (done != null && blocks.isNotEmpty) {
      // The words of a task are the name of its box.
      final first = blocks.first;
      blocks.first = _Block(
        Semantics(
          container: true,
          checked: done,
          enabled: false,
          child: first.child,
        ),
        above: first.above,
        below: first.below,
      );
    }
    return blocks;
  }

  _Block _block(md.Element element, TextStyle around, int depth) {
    final colors = data.colors;
    final room = em * (depth == 0 ? measures.block : measures.nested);
    switch (element.tag) {
      case 'h1' || 'h2' || 'h3' || 'h4' || 'h5' || 'h6':
        return _heading(element, int.parse(element.tag[1]));
      case 'ul' || 'ol':
        final list = _list(element, around, depth);
        return list.around(list.child, room);
      case 'blockquote':
        final quote = _column(
          _read(
            element.children,
            around
                .copyWith(color: colors.mutedForeground)
                .merge(style?.quoteStyle),
            depth: depth,
          ),
        );
        return quote.around(
          Container(
            decoration: BoxDecoration(
              color: style?.quoteBackground,
              border: BorderDirectional(
                start: BorderSide(
                  color: style?.quoteBorderColor ?? colors.border,
                  width: style?.quoteBorderWidth ?? 3,
                ),
              ),
            ),
            padding: EdgeInsetsDirectional.only(
              start: em * measures.quoteIndent,
            ),
            child: quote.child,
          ),
          em * measures.quote,
        );
      case 'pre':
        return _codeBlock(element);
      case 'table':
        return _Block(
          _table(element, around),
          above: em * _Measures.rule,
          below: em * _Measures.rule,
        );
      case 'hr':
        return _Block(
          Container(height: line.width, color: line.color),
          above: em * _Measures.rule,
          below: em * _Measures.rule,
          leads: true,
        );
      case 'section':
        return _column(_read(element.children, around, depth: depth));
      default:
        return _Block(
          _line(element.children, around) ?? const SizedBox.shrink(),
          above: room,
          below: room,
        );
    }
  }

  _Block _heading(md.Element element, int level) {
    final heading = measures.headings[level - 1];
    final size = em * heading.size;
    final title = data.resolvedTypography.title;
    final weight = title.fontWeight ?? FontWeight.w600;
    final own = title
        .copyWith(
          fontSize: size,
          height: heading.height ?? text.height,
          leadingDistribution: TextLeadingDistribution.even,
          letterSpacing: size * -0.015,
          color: level == 6
              ? data.colors.mutedForeground
              : data.colors.foreground,
          // The last three are no larger than the text.
          fontWeight: level > 3 && weight.value < FontWeight.w500.value
              ? FontWeight.w500
              : weight,
        )
        .merge(style?.headingStyle);
    return _Block(
      Semantics(
        header: true,
        headingLevel: level,
        child: _line(element.children, own) ?? const SizedBox.shrink(),
      ),
      above: size * heading.above,
      below: size * heading.below,
      leads: level > 1,
      heading: true,
    );
  }

  _Block _list(md.Element element, TextStyle around, int depth) {
    final items = [
      for (final child in element.children ?? const <md.Node>[])
        if (child is md.Element) child,
    ];
    final ordered = element.tag == 'ol';
    final start = int.tryParse(element.attributes['start'] ?? '') ?? 1;
    final digits = '${start + items.length - 1}'.length;
    // The marks grow with the text of the device.
    final em = MediaQuery.textScalerOf(context).scale(this.em);
    final indent = em * (2 + 0.6 * math.max(0, (ordered ? digits : 1) - 2));
    final markStyle = text
        .copyWith(color: data.colors.mutedForeground)
        .merge(style?.markerStyle);

    final rows = <_Block>[];
    for (final (index, item) in items.indexed) {
      final done = _done(item);
      final blocks = _read(item.children, around, depth: depth + 1, done: done);
      final mark = switch (done) {
        final done? => SizedBox(
          height: em * (text.height ?? 1.625),
          child: Center(
            widthFactor: 1,
            child: CustomPaint(
              size: Size.square(em),
              painter: _TaskBox(
                done: done,
                color: markStyle.color ?? data.colors.mutedForeground,
                tick: data.colors.background,
                radius: style?.taskRadius ?? math.min(data.borderRadius, 3),
              ),
            ),
          ),
        ),
        null => Text(
          ordered ? '${start + index}.' : '•',
          style: markStyle,
          softWrap: false,
        ),
      };
      final content = _column(blocks);
      // The box of a task stands nearer its words than a bullet does.
      final beside = done == null ? 0.625 : _Measures.taskGap;
      // A paragraph of its own keeps the room of one, in the outer list.
      final loose =
          depth == 0 &&
          (item.children ?? const []).any(
            (child) => child is md.Element && child.tag == 'p',
          );
      rows.add(
        content.around(
          Semantics(
            role: SemanticsRole.listItem,
            container: true,
            explicitChildNodes: true,
            child: Row(
              mainAxisSize: widget.shrinkWrap
                  ? MainAxisSize.min
                  : MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: indent,
                  padding: EdgeInsetsDirectional.only(end: em * beside),
                  child: Align(
                    alignment: AlignmentDirectional.topEnd,
                    heightFactor: 1,
                    child: ExcludeSemantics(
                      child: UnselectableWords(child: mark),
                    ),
                  ),
                ),
                Flexible(
                  fit: widget.shrinkWrap ? FlexFit.loose : FlexFit.tight,
                  child: content.child,
                ),
              ],
            ),
          ),
          this.em * (loose ? measures.block : _Measures.item),
        ),
      );
    }
    final list = _column(rows);
    return list.around(
      Semantics(
        role: SemanticsRole.list,
        container: true,
        explicitChildNodes: true,
        child: list.child,
      ),
      0,
    );
  }

  /// Whether the task that [item] is is done; null if it is none.
  static bool? _done(md.Element item) {
    if (!(item.attributes['class']?.contains('task-list-item') ?? false)) {
      return null;
    }
    bool? find(List<md.Node>? nodes) {
      for (final node in nodes ?? const <md.Node>[]) {
        if (node is! md.Element) continue;
        if (node.tag == 'input') return node.attributes.containsKey('checked');
        if (node.tag == 'p') return find(node.children);
      }
      return null;
    }

    return find(item.children);
  }

  _Block _codeBlock(md.Element element) {
    final colors = data.colors;
    final width = style?.codeBlockBorderWidth ?? line.width;
    final radius =
        style?.codeBlockBorderRadius ?? BorderRadius.circular(data.radiusLg);
    final language = switch (element.children?.firstOrNull) {
      md.Element(attributes: {'class': final name})
          when name.startsWith('language-') =>
        name.substring('language-'.length),
      _ => null,
    };
    return _Block(
      Container(
        decoration: BoxDecoration(
          color: style?.codeBlockBackground ?? colors.surfaceSubtle,
          borderRadius: radius,
          border: Border.all(
            color: style?.codeBlockBorderColor ?? colors.border,
            width: width,
          ),
        ),
        child: ClipRRect(
          borderRadius: radius - BorderRadius.circular(width),
          // As wide as the text around it, where that has a width.
          child: Align(
            alignment: Alignment.topLeft,
            heightFactor: 1,
            child: CodeScroll(
              code: element.textContent.replaceFirst(RegExp(r'\n$'), ''),
              language: language,
              style: TextStyle(
                fontSize: em * 0.875,
              ).merge(style?.codeBlockStyle),
              padding: style?.codeBlockPadding,
              syntaxColors: style?.syntaxColors,
              ringColor: style?.focusRingColor,
              borderRadius: radius - BorderRadius.circular(width),
            ),
          ),
        ),
      ),
      above: em * measures.codeBlock,
      below: em * measures.codeBlock,
    );
  }

  Widget _table(md.Element element, TextStyle around) {
    final head = around
        .copyWith(color: data.colors.foreground, fontWeight: FontWeight.w600)
        .merge(style?.tableHeaderStyle);
    return Table(
      defaultColumnWidth: const _SharedByWords(),
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      border: TableBorder(horizontalInside: line, bottom: line),
      children: [
        for (final part in element.children ?? const <md.Node>[])
          if (part is md.Element)
            for (final row in part.children ?? const <md.Node>[])
              if (row is md.Element)
                TableRow(
                  children: [
                    for (final cell in row.children ?? const <md.Node>[])
                      if (cell is md.Element)
                        Padding(
                          padding: EdgeInsets.all(data.spacingSm),
                          child: _cell(
                            cell.tag == 'th',
                            _line(
                                  cell.children,
                                  cell.tag == 'th' ? head : around,
                                  align: switch (cell.attributes['align']) {
                                    'left' => TextAlign.left,
                                    'center' => TextAlign.center,
                                    'right' => TextAlign.right,
                                    _ => TextAlign.start,
                                  },
                                ) ??
                                const SizedBox.shrink(),
                          ),
                        ),
                  ],
                ),
      ],
    );
  }

  static Widget _cell(bool heads, Widget words) => heads
      ? Semantics(
          role: SemanticsRole.columnHeader,
          container: true,
          child: words,
        )
      : words;

  /// The words of [nodes] in one text that wraps; null if there are none.
  Widget? _line(List<md.Node>? nodes, TextStyle around, {TextAlign? align}) {
    final parts = <TextPart>[];
    _collect(nodes, around, null, parts);
    if (parts.isEmpty) return null;
    return LinkedText(
      parts: parts,
      style: around,
      textAlign: align,
      ringColor: style?.focusRingColor ?? data.colors.ring,
      ringWidth: data.focusRingWidth,
      borderRadius:
          style?.codeBorderRadius ??
          BorderRadius.circular(
            math.min(data.radiusMd, around.fontSize! * 0.875 * 0.375),
          ),
    );
  }

  void _collect(
    List<md.Node>? nodes,
    TextStyle around,
    TextLink? link,
    List<TextPart> parts,
  ) {
    for (final node in nodes ?? const <md.Node>[]) {
      if (node is! md.Element) {
        var words = node.textContent
            .replaceAll(RegExp(' *\n *'), widget.lineBreaks ? '\n' : ' ')
            // The arrow back from a footnote is a sign, not an emoji.
            .replaceAll('\u21a9', '\u21a9\ufe0e');
        if (parts.isEmpty || parts.last.text.endsWith('\n')) {
          words = words.trimLeft();
        }
        if (words.isNotEmpty) _words(words, around, link, parts);
        continue;
      }
      switch (node.tag) {
        case 'strong':
          final strong = around
              .copyWith(fontWeight: FontWeight.w600)
              .merge(style?.strongStyle);
          _collect(node.children, strong, link, parts);
        case 'em':
          final leaning = around.copyWith(fontStyle: FontStyle.italic);
          _collect(node.children, leaning, link, parts);
        case 'del':
          final struck = around.copyWith(
            decoration: TextDecoration.combine([
              ?around.decoration,
              TextDecoration.lineThrough,
            ]),
          );
          _collect(node.children, struck, link, parts);
        case 'sup':
          final raised = around.copyWith(
            fontFeatures: const [FontFeature.superscripts()],
          );
          _collect(node.children, raised, link, parts);
        case 'br':
          parts.add(TextPart('\n', style: around));
        case 'code':
          parts.add(_code(node.textContent, around, link));
        case 'img':
          _picture(node, around, link, parts);
        case 'a' when link == null:
          _link(
            node.attributes['href'],
            node.textContent,
            node.attributes['title'] ?? '',
            around,
            (style, link) => _collect(node.children, style, link, parts),
          );
        default:
          _collect(node.children, around, link, parts);
      }
    }
  }

  void _words(
    String words,
    TextStyle around,
    TextLink? link,
    List<TextPart> parts,
  ) {
    final renderer = widget.emojiRenderer;
    if (!widget.emojiArtwork && renderer == null) {
      parts.add(TextPart(words, style: around, link: link));
      return;
    }
    final size = around.fontSize!;
    for (final span in refractionEmojiTextSpans(
      words,
      size: size,
      renderer: renderer ?? twemojiEmojiRenderer,
    )) {
      parts.add(switch (span) {
        WidgetSpan(:final child) => TextPart.widget(
          child,
          style: around,
          link: link,
        ),
        _ => TextPart((span as TextSpan).text!, style: around, link: link),
      });
    }
  }

  /// Gives [add] the style and the press of a link to [href].
  void _link(
    String? href,
    String words,
    String title,
    TextStyle around,
    void Function(TextStyle style, TextLink? link) add,
  ) {
    // No app should run it, so nobody is led to it.
    if (href != null && _runs(href)) return add(around, null);
    final look = around
        .copyWith(
          color: data.colors.primaryText,
          fontWeight: FontWeight.w500,
          decoration: TextDecoration.combine([
            ?around.decoration,
            TextDecoration.underline,
          ]),
        )
        .merge(style?.linkStyle);
    final tap = widget.onTapLink;
    final to = href == null ? null : widget.linkResolver?.call(href) ?? href;
    final address = linkAddress(to);
    final browser = linkBrowser;
    // Without a callback a web page goes there by itself.
    final VoidCallback? open = tap != null
        ? () => tap(words, to, title)
        : browser == null || address == null
        ? null
        : () => browser.follow(address, newTab: opensElsewhere);
    final own = TextStyle(decorationColor: look.color);
    add(
      look.copyWith(
        decorationColor:
            style?.linkStyle?.decorationColor ??
            look.color?.withValues(alpha: look.color!.a * 0.4),
      ),
      open == null
          ? null
          : TextLink(
              hoverStyle: own.merge(style?.linkHoverStyle),
              address: address,
              onPressed: open,
            ),
    );
  }

  static final _script = RegExp(r'^(?:java|vb)script:', caseSensitive: false);

  /// What a browser leaves out of an address before it reads its scheme.
  static final _ignored = RegExp(r'[\x00-\x20\x7f-\x9f]');

  static bool _runs(String address) =>
      _script.hasMatch(address.replaceAll(_ignored, ''));

  TextPart _code(String code, TextStyle around, TextLink? link) {
    final own = codeText(
      data,
      around,
    ).copyWith(fontSize: around.fontSize! * 0.875).merge(style?.codeStyle);
    return TextPart(
      // Code runs from left to right, whatever it stands in.
      Directionality.of(context) == TextDirection.rtl
          ? '\u2066$code\u2069'
          : code,
      style: own.copyWith(
        fontWeight: style?.codeStyle?.fontWeight ?? FontWeight.w400,
        backgroundColor: Colors.transparent,
      ),
      link: link,
      room: 0.375,
      // A tint, so that it also shows on a muted surface.
      fill:
          own.backgroundColor ?? data.colors.foreground.withValues(alpha: 0.07),
    );
  }

  void _picture(
    md.Element node,
    TextStyle around,
    TextLink? link,
    List<TextPart> parts,
  ) {
    final source = node.attributes['src'] ?? '';
    final words = node.attributes['alt'] ?? '';
    if (_runs(source)) {
      parts.add(TextPart(words, style: around, link: link));
      return;
    }
    if (!widget.images || !(widget.allowImage?.call(source) ?? true)) {
      void add(TextStyle style, TextLink? link) => parts.add(
        TextPart(words.isEmpty ? source : words, style: style, link: link),
      );
      if (link != null) return add(around, link);
      return _link(source, words, node.attributes['title'] ?? '', around, add);
    }
    // `#100x50` at the end of an address is a size.
    final sized = RegExp(r'^(.*)#(\d+)x(\d+)$').firstMatch(source);
    final address = sized?[1] ?? source;
    final image = _image(address);
    final instead = Text(words, style: around);
    parts.add(
      TextPart.widget(
        image == null
            ? instead
            : Image(
                image: image,
                width: double.tryParse(sized?[2] ?? ''),
                height: double.tryParse(sized?[3] ?? ''),
                semanticLabel: words,
                excludeFromSemantics: words.isEmpty,
                errorBuilder: (_, _, _) => instead,
              ),
        style: around,
        link: link,
      ),
    );
  }

  static ImageProvider? _image(String address) {
    final uri = Uri.tryParse(address);
    switch (uri?.scheme) {
      case 'http' || 'https':
        return NetworkImage(address);
      case 'resource':
        return AssetImage(uri!.path);
      case 'data':
        try {
          return MemoryImage(uri!.data!.contentAsBytes());
        } on FormatException {
          return null;
        }
      // In a browser it begins at the page.
      case '' when kIsWeb:
        return NetworkImage(address);
      default:
        return null;
    }
  }
}

/// The box of a task, ticked where it is done. It cannot be pressed.
class _TaskBox extends CustomPainter {
  final bool done;
  final Color color;
  final Color tick;
  final double radius;

  const _TaskBox({
    required this.done,
    required this.color,
    required this.tick,
    required this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final em = size.width;
    const line = 2.0;
    final box = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    if (done) canvas.drawRRect(box, Paint()..color = color);
    canvas.drawRRect(
      box.deflate(line / 2),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = line,
    );
    if (!done) return;
    canvas.drawPath(
      Path()
        ..moveTo(em * 0.22, em * 0.52)
        ..lineTo(em * 0.42, em * 0.72)
        ..lineTo(em * 0.78, em * 0.3),
      Paint()
        ..color = tick
        ..style = PaintingStyle.stroke
        ..strokeWidth = line,
    );
  }

  @override
  bool shouldRepaint(_TaskBox old) =>
      done != old.done ||
      color != old.color ||
      tick != old.tick ||
      radius != old.radius;
}
