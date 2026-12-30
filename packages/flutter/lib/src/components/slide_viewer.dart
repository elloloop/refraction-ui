import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../internal/announce.dart';
import '../internal/card_surface.dart';
import '../internal/code_text.dart';
import '../internal/focus_ring.dart';
import '../internal/link_address.dart';
import '../internal/linked_text.dart';
import '../internal/selectable_words.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_category_colors.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'badge.dart';
import 'button.dart';
import '../internal/line_icons.dart';

/// What kind of slide a [SlideData] is. It is written on the slide's badge.
enum SlideType { lesson, quiz, exercise, intro, summary }

enum BookmarkType { important, difficult, toRevise }

/// One slide of a deck.
class SlideData {
  /// Tells the slide apart from the others.
  final String id;

  /// What kind of slide it is.
  final SlideType type;

  /// The text of the slide.
  final String content;

  const SlideData({
    required this.id,
    required this.type,
    required this.content,
  });
}

/// How wide a [RefractionSlideViewer] gets at most, from the side the text
/// starts on.
enum RefractionSlideViewerSize {
  /// 672.
  compact(672),

  /// 896.
  defaultSize(896),

  /// All the room there is.
  full(double.infinity);

  const RefractionSlideViewerSize(this.maxWidth);

  /// The width at which it stops growing.
  final double maxWidth;
}

/// The look of a [RefractionSlideViewer].
///
/// What a field leaves out comes from the theme's tokens. The buttons follow
/// the theme's [RefractionButtonStyle] and the type its [RefractionBadgeStyle].
class RefractionSlideViewerStyle
    extends RefractionComponentStyle<RefractionSlideViewerStyle> {
  /// The fill.
  final Color? background;

  /// The outline, and the lines under the header and over the buttons.
  final Color? borderColor;

  /// The width of those lines.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The shadows. None by default.
  final List<BoxShadow>? shadow;

  /// The ring around the viewer while it has the keyboard's focus.
  final Color? focusRingColor;

  /// The room around a slide.
  final EdgeInsetsGeometry? padding;

  /// The room in the header and in the row of buttons.
  final EdgeInsetsGeometry? barPadding;

  /// The text of a slide, on top of the theme's.
  final TextStyle? textStyle;

  /// Which slide of how many, on top of the theme's text.
  final TextStyle? counterStyle;

  /// The part of the progress bar that is done.
  final Color? progressColor;

  /// The part of the progress bar that is to come.
  final Color? progressTrackColor;

  /// The height of the progress bar.
  final double? progressHeight;

  /// How long the progress bar takes to move. Defaults to 300 ms. A person who asked for less motion sees none.
  final Duration? duration;

  /// The badge with the slide's type.
  final RefractionBadgeStyle? badge;

  /// The badge of single types. It wins over [badge].
  final Map<SlideType, RefractionBadgeStyle> badges;

  /// The bookmark button.
  final RefractionButtonStyle? bookmark;

  /// The bookmark button of a slide that is bookmarked. It wins over
  /// [bookmark].
  final RefractionButtonStyle? bookmarked;

  /// Creates a style. Everything is optional.
  const RefractionSlideViewerStyle({
    this.background,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.focusRingColor,
    this.padding,
    this.barPadding,
    this.textStyle,
    this.counterStyle,
    this.progressColor,
    this.progressTrackColor,
    this.progressHeight,
    this.duration,
    this.badge,
    this.badges = const {},
    this.bookmark,
    this.bookmarked,
  });

  @override
  RefractionSlideViewerStyle merge(RefractionSlideViewerStyle? other) {
    if (other == null) return this;
    return RefractionSlideViewerStyle(
      background: background ?? other.background,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      padding: padding ?? other.padding,
      barPadding: barPadding ?? other.barPadding,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      counterStyle: other.counterStyle?.merge(counterStyle) ?? counterStyle,
      progressColor: progressColor ?? other.progressColor,
      progressTrackColor: progressTrackColor ?? other.progressTrackColor,
      progressHeight: progressHeight ?? other.progressHeight,
      duration: duration ?? other.duration,
      badge: badge?.merge(other.badge) ?? other.badge,
      badges: badges.isEmpty ? other.badges : badges,
      bookmark: bookmark?.merge(other.bookmark) ?? other.bookmark,
      bookmarked: bookmarked?.merge(other.bookmarked) ?? other.bookmarked,
    );
  }
}

/// Shows a deck one slide at a time: the kind of slide, the place in the deck,
/// a bookmark, and buttons to go back and forth.
///
/// A swipe and the left and right arrow keys turn the page too, both in the
/// reading direction. It fills the height it is given, and a slide that is
/// longer than that scrolls. It grows as wide as its [size] lets it.
///
/// ```dart
/// RefractionSlideViewer(
///   slides: const [
///     SlideData(id: '1', type: SlideType.intro, content: 'Welcome'),
///     SlideData(id: '2', type: SlideType.lesson, content: 'The first lesson'),
///   ],
///   onComplete: _finish,
/// )
/// ```
class RefractionSlideViewer extends StatefulWidget {
  /// The deck. While it is empty, the viewer says that there are no slides.
  final List<SlideData> slides;

  /// The slide to start on, counted from 0.
  final int initialSlide;

  /// Called with the slide that was gone to.
  final ValueChanged<int>? onSlideChange;

  /// Called when the last slide's button is pressed.
  final VoidCallback? onComplete;

  /// Custom renderer for slide content.
  ///
  /// What it returns stands in the padding of a slide and scrolls, as on a web
  /// page, so it is as high as it asks to be: it cannot fill the height with an
  /// [Expanded], and a list in it needs `shrinkWrap`.
  final Widget Function(BuildContext context, SlideData slide, int index)?
  renderSlide;

  /// How wide it gets at most.
  final RefractionSlideViewerSize size;

  /// The look of this one viewer. What it leaves out comes from the
  /// [RefractionSlideViewerStyle] of the theme, and then from its tokens.
  final RefractionSlideViewerStyle? style;

  /// Creates a viewer that shows [slides] one at a time.
  const RefractionSlideViewer({
    super.key,
    required this.slides,
    this.initialSlide = 0,
    this.onSlideChange,
    this.onComplete,
    this.renderSlide,
    this.size = RefractionSlideViewerSize.defaultSize,
    this.style,
  });

  @override
  State<RefractionSlideViewer> createState() => _RefractionSlideViewerState();
}

class _RefractionSlideViewerState extends State<RefractionSlideViewer> {
  late PageController _controller;
  late int _currentSlide;
  final Map<int, BookmarkType> _bookmarks = {};
  late final FocusNode _focusNode;

  /// Whether the focus came from a tap, which needs no ring.
  bool _tapped = false;

  @override
  void initState() {
    super.initState();
    _currentSlide = _inDeck(widget.initialSlide);
    _controller = PageController(initialPage: _currentSlide);
    _focusNode = FocusNode(onKeyEvent: _onKeyEvent);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(RefractionSlideViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    final moved =
        oldWidget.initialSlide != widget.initialSlide ||
        oldWidget.slides.isEmpty;
    final slide = _inDeck(moved ? widget.initialSlide : _currentSlide);
    if (slide == _currentSlide) return;
    _currentSlide = slide;
    if (_controller.hasClients) {
      _controller.jumpToPage(slide);
    } else {
      _controller.dispose();
      _controller = PageController(initialPage: slide);
    }
  }

  int _inDeck(int slide) => widget.slides.isEmpty
      ? 0
      : slide.clamp(0, widget.slides.length - 1).toInt();

  bool get _isLast => _currentSlide >= widget.slides.length - 1;

  /// What a screen reader says of a slide.
  String _nameOf(int slide) => widget.slides.isEmpty
      ? 'No slides'
      : 'Slide ${slide + 1} of ${widget.slides.length}: '
            '${widget.slides[slide].type.name} slide';

  Duration get _progressTime => motionOf(
    context,
    RefractionComponentStyle.resolve<RefractionSlideViewerStyle>(
          context,
          widget.style,
        )?.duration ??
        const Duration(milliseconds: 300),
  );

  void _onPageChanged(int index) {
    setState(() => _currentSlide = index);
    announce(context, _nameOf(index));
    widget.onSlideChange?.call(index);
  }

  /// A button or a key puts the slide there at once, so that the next press
  /// counts from it. Only a finger drags a page along.
  void _goTo(int slide) => _controller.jumpToPage(slide);

  void _next() {
    if (widget.slides.isEmpty) return;
    if (_isLast) {
      widget.onComplete?.call();
    } else {
      _goTo(_currentSlide + 1);
    }
  }

  void _prev() {
    if (_currentSlide > 0) _goTo(_currentSlide - 1);
  }

  void _pressPrev() {
    // The button turns off on the first slide and would drop the focus.
    if (_currentSlide == 1 && _focusNode.hasFocus) _focusNode.requestFocus();
    _prev();
  }

  void _toggleBookmark(BookmarkType type) {
    setState(() {
      if (_bookmarks[_currentSlide] == type) {
        _bookmarks.remove(_currentSlide);
      } else {
        _bookmarks[_currentSlide] = type;
      }
    });
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    final keys = HardwareKeyboard.instance;
    // A held key goes on turning.
    if (event is KeyUpEvent ||
        keys.isAltPressed ||
        keys.isControlPressed ||
        keys.isMetaPressed ||
        keys.isShiftPressed) {
      return KeyEventResult.ignored;
    }
    // In a field on a slide the arrows move the cursor.
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused?.findAncestorStateOfType<EditableTextState>() != null) {
      return KeyEventResult.ignored;
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final (on, back) = rtl
        ? (LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight)
        : (LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowLeft);
    if (event.logicalKey == on) {
      _next();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == back) {
      _prev();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  double get _progress {
    if (widget.slides.isEmpty) return 0;
    if (widget.slides.length == 1) return 1;
    return _currentSlide / (widget.slides.length - 1);
  }

  bool get _showsRing =>
      _focusNode.hasPrimaryFocus &&
      !_tapped &&
      FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final style = RefractionComponentStyle.resolve<RefractionSlideViewerStyle>(
      context,
      widget.style,
    );
    final type = theme.resolvedTypography;
    final isEmpty = widget.slides.isEmpty;
    final lineWidth = style?.borderWidth ?? theme.lineWidth;
    final line = lineWidth > 0
        ? BorderSide(
            color: style?.borderColor ?? theme.colors.border,
            width: lineWidth,
          )
        : BorderSide.none;
    final radius = style?.borderRadius ?? BorderRadius.circular(theme.radiusLg);
    // The same at the sides of the header, the slide and the buttons.
    final side = theme.spacingLg + theme.spacingXs;
    final barPadding =
        style?.barPadding ??
        EdgeInsets.symmetric(horizontal: side, vertical: theme.spacingMd);
    final counterStyle = type.body
        .copyWith(
          color: theme.colors.mutedForeground,
          fontFeatures: const [FontFeature.tabularFigures()],
        )
        .merge(style?.counterStyle);

    final viewer = Focus(
      focusNode: _focusNode,
      onFocusChange: (_) => setState(() {
        if (!_focusNode.hasPrimaryFocus) _tapped = false;
      }),
      child: GestureDetector(
        onTap: () {
          if (_focusNode.hasFocus) return;
          _tapped = true;
          _focusNode.requestFocus();
        },
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration:
              focusRing(
                shown: _showsRing,
                color: style?.focusRingColor ?? theme.colors.ring,
                width: theme.focusRingWidth,
                borderRadius: radius,
              ) ??
              const BoxDecoration(),
          child: Container(
            decoration: cardSurface(
              theme,
              background: style?.background,
              borderColor: style?.borderColor,
              borderWidth: style?.borderWidth ?? theme.lineWidth,
              borderRadius: radius,
              shadow: style?.shadow ?? const [],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ColoredBox(
                  color: style?.progressTrackColor ?? theme.colors.muted,
                  child: AnimatedFractionallySizedBox(
                    duration: _progressTime,
                    curve: const Cubic(0, 0, 0.2, 1),
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: _progress,
                    child: ColoredBox(
                      color: style?.progressColor ?? theme.colors.primary,
                      child: SizedBox(
                        height: style?.progressHeight ?? theme.spacingXs,
                      ),
                    ),
                  ),
                ),
                Container(
                  // The bookmark has room of its own, so that its text ends
                  // where the buttons below end.
                  padding:
                      style?.barPadding ??
                      EdgeInsetsDirectional.fromSTEB(
                        side,
                        theme.spacingMd,
                        side - theme.spacingSm,
                        theme.spacingMd,
                      ),
                  decoration: BoxDecoration(border: Border(bottom: line)),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: theme.spacingMd,
                    runSpacing: theme.spacingXs,
                    children: [
                      Wrap(
                        spacing: theme.spacingSm,
                        runSpacing: theme.spacingXs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (!isEmpty)
                            _TypeBadge(
                              type: widget.slides[_currentSlide].type,
                              style: style,
                            ),
                          Text(
                            isEmpty
                                ? '0 / 0'
                                : '${_currentSlide + 1} / ${widget.slides.length}',
                            style: counterStyle,
                          ),
                        ],
                      ),
                      _BookmarkButton(
                        bookmarked: _bookmarks.containsKey(_currentSlide),
                        onPressed: isEmpty
                            ? null
                            : () => _toggleBookmark(BookmarkType.important),
                        style: style,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Semantics(
                    container: true,
                    explicitChildNodes: true,
                    liveRegion: needsLiveRegion(context),
                    role: SemanticsRole.region,
                    label: _nameOf(_currentSlide),
                    child: isEmpty
                        ? Center(
                            child: ExcludeSemantics(
                              child: Text('No slides', style: counterStyle),
                            ),
                          )
                        : DefaultTextStyle.merge(
                            style: type.body
                                .apply(fontSizeFactor: 8 / 7)
                                .copyWith(
                                  color: theme.colors.cardForeground,
                                  height: 1.625,
                                )
                                .merge(style?.textStyle),
                            child: SelectableWords(
                              takesPresses: true,
                              child: PageView.builder(
                                controller: _controller,
                                onPageChanged: _onPageChanged,
                                itemCount: widget.slides.length,
                                itemBuilder: (context, index) {
                                  final slide = widget.slides[index];
                                  final render = widget.renderSlide;
                                  return SingleChildScrollView(
                                    padding:
                                        style?.padding ??
                                        EdgeInsets.symmetric(
                                          horizontal: side,
                                          vertical: theme.spacingXl,
                                        ),
                                    child: render == null
                                        ? _SlideContent(slide.content)
                                        : render(context, slide, index),
                                  );
                                },
                              ),
                            ),
                          ),
                  ),
                ),
                Container(
                  padding: barPadding,
                  decoration: BoxDecoration(border: Border(top: line)),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: theme.spacingMd,
                    runSpacing: theme.spacingMd,
                    children: [
                      RefractionButton(
                        semanticLabel: 'Previous slide',
                        variant: RefractionButtonVariant.outline,
                        onPressed: isEmpty || _currentSlide == 0
                            ? null
                            : _pressPrev,
                        child: const ExcludeSemantics(child: Text('Previous')),
                      ),
                      RefractionButton(
                        semanticLabel: !isEmpty && _isLast
                            ? 'Complete'
                            : 'Next slide',
                        onPressed: isEmpty ? null : _next,
                        child: ExcludeSemantics(
                          child: Text(
                            !isEmpty && _isLast ? 'Complete' : 'Next',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (widget.size.maxWidth == double.infinity) return viewer;
    return Align(
      alignment: AlignmentDirectional.topStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: widget.size.maxWidth),
        child: viewer,
      ),
    );
  }
}

class _TypeBadge extends StatelessWidget {
  final SlideType type;
  final RefractionSlideViewerStyle? style;

  const _TypeBadge({required this.type, required this.style});

  @override
  Widget build(BuildContext context) {
    // A type is a category, not a status, so it has the category colours.
    final category = switch (type) {
      SlideType.lesson => 5,
      SlideType.quiz => 8,
      SlideType.exercise => 6,
      SlideType.summary => 3,
      SlideType.intro => null,
    };
    final colors = category == null
        ? null
        : RefractionCategoryColors.of(context, category);
    final tokens = context.refractionColors;
    final look = RefractionBadgeStyle(
      background: colors?.wash ?? tokens.muted,
      foreground: colors?.foreground ?? tokens.foreground,
    );
    final own = style?.badges[type]?.merge(style?.badge) ?? style?.badge;
    return RefractionBadge(
      variant: RefractionBadgeVariant.secondary,
      style: own?.merge(look) ?? look,
      child: Text(type.name[0].toUpperCase() + type.name.substring(1)),
    );
  }
}

class _BookmarkButton extends StatelessWidget {
  final bool bookmarked;
  final VoidCallback? onPressed;
  final RefractionSlideViewerStyle? style;

  const _BookmarkButton({
    required this.bookmarked,
    required this.onPressed,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final look = RefractionButtonStyle(
      textStyle: TextStyle(fontSize: theme.resolvedTypography.body.fontSize),
      background: bookmarked ? theme.colors.accent : null,
      foreground: bookmarked
          ? theme.colors.accentForeground
          : theme.colors.mutedForeground,
      hoverForeground: theme.colors.accentForeground,
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacingSm,
        vertical: theme.spacingXs,
      ),
    );
    final own = bookmarked
        ? style?.bookmarked?.merge(style?.bookmark) ?? style?.bookmark
        : style?.bookmark;
    return MergeSemantics(
      child: Semantics(
        toggled: bookmarked,
        enabled: onPressed != null,
        child: RefractionButton(
          variant: RefractionButtonVariant.ghost,
          size: RefractionButtonSize.sm,
          // The name stays while it is on: that it is on is said beside it.
          semanticLabel: 'Toggle bookmark',
          onPressed: onPressed,
          style: own?.merge(look) ?? look,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: theme.spacingXs * 1.5,
            children: [
              RefractionIcon(
                bookmarked
                    ? RefractionIcons.bookmarked
                    : RefractionIcons.bookmark,
                size: 16,
              ),
              Flexible(
                child: ExcludeSemantics(
                  child: Text(bookmarked ? 'Bookmarked' : 'Bookmark'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final _tags = RegExp(
  r"""<!--[\s\S]*?-->|<(/?)([a-zA-Z][a-zA-Z0-9]*)((?:[^<>"']|"[^"]*"|'[^']*')*)>""",
);

/// A block of a slide given as HTML.
class _Block {
  /// The level of a heading, or 0.
  final int heading;

  /// The bullet or number of an item of a list, and how deep the list lies.
  final String? marker;
  final int depth;
  final List<(String, Set<String>, String?)> words = [];

  _Block({this.heading = 0, this.marker, this.depth = 0});
}

String _decode(String text) => text.replaceAllMapped(
  RegExp(r'&(#x[0-9a-fA-F]+|#[0-9]+|amp|lt|gt|quot|apos|nbsp);'),
  (match) {
    final name = match[1]!;
    if (name.startsWith('#')) {
      final code = name.startsWith('#x')
          ? int.tryParse(name.substring(2), radix: 16)
          : int.tryParse(name.substring(1));
      // Half of a pair is no character, and no text can be drawn with it.
      return code == null ||
              code > 0x10ffff ||
              (code >= 0xd800 && code <= 0xdfff)
          ? match[0]!
          : String.fromCharCode(code);
    }
    return const {
      'amp': '&',
      'lt': '<',
      'gt': '>',
      'quot': '"',
      'apos': "'",
      'nbsp': '\u00a0',
    }[name]!;
  },
);

/// The blocks of [html]: paragraphs, headings and lists, with bold, italic,
/// code and links in them. Other tags are left out and their words kept.
List<_Block> _blocksOf(String html) {
  final blocks = <_Block>[];
  final formats = <String>[];
  final lists = <int?>[];
  String? href;
  var skipped = 0;
  _Block? block;

  void write(String raw) {
    if (skipped > 0) return;
    var words = _decode(raw.replaceAll(RegExp(r'[ \t\r\n\f]+'), ' '));
    final open = block;
    if (open == null ||
        open.words.isEmpty ||
        open.words.last.$1.endsWith('\n')) {
      words = words.trimLeft();
    }
    if (words.isEmpty) return;
    if (open == null) blocks.add(block = _Block());
    block!.words.add((words, formats.toSet(), href));
  }

  var from = 0;
  for (final tag in _tags.allMatches(html)) {
    write(html.substring(from, tag.start));
    from = tag.end;
    final name = tag[2]?.toLowerCase();
    if (name == null) continue;
    final closes = tag[1] == '/';
    switch (name) {
      case 'script' || 'style':
        // A stray end tag must not let the next one show.
        skipped = closes ? (skipped > 0 ? skipped - 1 : 0) : skipped + 1;
      case 'strong' || 'b' || 'em' || 'i' || 'code':
        final format = name == 'strong'
            ? 'b'
            : name == 'em'
            ? 'i'
            : name;
        if (closes) {
          formats.remove(format);
        } else {
          formats.add(format);
        }
      case 'a':
        href = closes
            ? null
            : RegExp(
                r"""href\s*=\s*["']([^"']*)["']""",
              ).firstMatch(tag[3]!)?[1];
        if (href != null) href = _decode(href);
      case 'ul' || 'ol':
        if (!closes) {
          lists.add(name == 'ol' ? 0 : null);
        } else if (lists.isNotEmpty) {
          lists.removeLast();
        }
        block = null;
      case 'li':
        block = null;
        if (closes) break;
        var marker = '\u2022';
        if (lists.isNotEmpty && lists.last != null) {
          lists.last = lists.last! + 1;
          marker = '${lists.last}.';
        }
        blocks.add(block = _Block(marker: marker, depth: lists.length));
      case 'h1' || 'h2' || 'h3':
        block = null;
        if (!closes) {
          blocks.add(block = _Block(heading: int.parse(name.substring(1))));
        }
      case 'br':
        if (skipped == 0) block?.words.add(('\n', const {}, null));
      case 'p' || 'div' || 'blockquote' || 'h4' || 'h5' || 'h6':
        // A paragraph in an item is the item's.
        if (block?.marker == null || block!.words.isNotEmpty) block = null;
    }
  }
  write(html.substring(from));
  return blocks.where((block) => block.words.isNotEmpty).toList();
}

/// A slide's text: as it stands, or as the web shows it where it is HTML.
class _SlideContent extends StatelessWidget {
  final String content;

  const _SlideContent(this.content);

  @override
  Widget build(BuildContext context) {
    if (!_tags.hasMatch(content)) return Text(content);
    final theme = context.refractionTheme;
    final base = DefaultTextStyle.of(context).style;
    final blocks = _blocksOf(content);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, block) in blocks.indexed)
          Padding(
            padding: EdgeInsets.only(
              top: index == 0
                  ? 0
                  : block.marker != null && blocks[index - 1].marker != null
                  ? 4
                  : 12,
            ),
            child: _block(theme, base, block),
          ),
      ],
    );
  }

  Widget _block(RefractionThemeData theme, TextStyle base, _Block block) {
    final style = block.heading == 0
        ? base
        : base.copyWith(
            fontSize: const [24.0, 20.0, 18.0][block.heading - 1],
            fontWeight: FontWeight.w600,
            height: 1.375,
          );
    final links = <String, TextLink>{};
    final words = LinkedText(
      style: style,
      ringColor: theme.colors.ring,
      ringWidth: theme.focusRingWidth,
      borderRadius: BorderRadius.circular(math.min(theme.radiusSm, 2)),
      parts: [
        for (final (text, formats, href) in block.words)
          TextPart(
            text,
            style: (formats.contains('code') ? codeText(theme, style) : style)
                .copyWith(
                  fontWeight: formats.contains('b') ? FontWeight.w700 : null,
                  fontStyle: formats.contains('i') ? FontStyle.italic : null,
                ),
            // Without a browser there is nothing to follow it with.
            link: linkBrowser == null || linkAddress(href) == null
                ? null
                : links.putIfAbsent(
                    href!,
                    () => TextLink(
                      address: linkAddress(href),
                      onPressed: () => linkBrowser!.follow(
                        linkAddress(href)!,
                        newTab: opensElsewhere,
                      ),
                    ),
                  ),
          ),
      ],
    );
    final heading = block.heading == 0
        ? words
        : Semantics(header: true, child: words);
    if (block.marker == null) return heading;
    return Padding(
      padding: EdgeInsetsDirectional.only(start: 20.0 * (block.depth - 1)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 20,
            child: UnselectableWords(
              child: ExcludeSemantics(child: Text(block.marker!, style: style)),
            ),
          ),
          Expanded(child: heading),
        ],
      ),
    );
  }
}
