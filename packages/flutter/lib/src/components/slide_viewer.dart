import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../internal/card_surface.dart';
import '../internal/focus_ring.dart';
import '../theme/refraction_category_colors.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'badge.dart';
import 'button.dart';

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

  /// The room around the text of a slide. A slide drawn by
  /// [RefractionSlideViewer.renderSlide] sets its own.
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
/// A swipe and the left and right arrow keys turn the page too. It fills the
/// height it is given, and a slide that is longer than that scrolls.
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
  final Widget Function(BuildContext context, SlideData slide, int index)?
  renderSlide;

  /// The look of this one viewer. What it leaves out comes from the
  /// [RefractionSlideViewerStyle] of the theme, and then from its tokens.
  final RefractionSlideViewerStyle? style;

  const RefractionSlideViewer({
    super.key,
    required this.slides,
    this.initialSlide = 0,
    this.onSlideChange,
    this.onComplete,
    this.renderSlide,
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

  void _onPageChanged(int index) {
    setState(() => _currentSlide = index);
    widget.onSlideChange?.call(index);
  }

  void _goTo(int slide) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToPage(slide);
    } else {
      _controller.animateToPage(
        slide,
        duration: _pageTurn,
        curve: Curves.easeInOut,
      );
    }
  }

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
    if (event is! KeyDownEvent ||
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
    if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
      _next();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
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
    final lineWidth = style?.borderWidth ?? theme.borderWidth;
    final line = lineWidth > 0
        ? BorderSide(
            color: style?.borderColor ?? theme.colors.border,
            width: lineWidth,
          )
        : BorderSide.none;
    final radius = style?.borderRadius ?? BorderRadius.circular(theme.radiusLg);
    final barPadding =
        style?.barPadding ??
        EdgeInsets.symmetric(
          horizontal: theme.spacingLg,
          vertical: theme.spacingMd,
        );
    final counterStyle = type.body
        .copyWith(
          color: theme.colors.mutedForeground,
          fontFeatures: const [FontFeature.tabularFigures()],
        )
        .merge(style?.counterStyle);

    return Focus(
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
              borderWidth: style?.borderWidth,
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
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : _pageTurn,
                    curve: Curves.easeInOut,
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
                        theme.spacingLg,
                        theme.spacingMd,
                        theme.spacingLg - theme.spacingSm,
                        theme.spacingMd,
                      ),
                  decoration: BoxDecoration(border: Border(bottom: line)),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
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
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              isEmpty
                                  ? '0 / 0'
                                  : '${_currentSlide + 1} / ${widget.slides.length}',
                              style: counterStyle,
                            ),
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
                  child: isEmpty
                      ? Center(child: Text('No slides', style: counterStyle))
                      : DefaultTextStyle.merge(
                          style: type.body
                              .apply(fontSizeFactor: 8 / 7)
                              .copyWith(color: theme.colors.cardForeground)
                              .merge(style?.textStyle),
                          child: PageView.builder(
                            controller: _controller,
                            onPageChanged: _onPageChanged,
                            itemCount: widget.slides.length,
                            itemBuilder: (context, index) {
                              final slide = widget.slides[index];
                              final render = widget.renderSlide;
                              if (render != null) {
                                return render(context, slide, index);
                              }
                              return SingleChildScrollView(
                                padding:
                                    style?.padding ??
                                    EdgeInsets.symmetric(
                                      horizontal: theme.spacingLg,
                                      vertical: theme.spacingXl,
                                    ),
                                child: Text(slide.content),
                              );
                            },
                          ),
                        ),
                ),
                Container(
                  padding: barPadding,
                  decoration: BoxDecoration(border: Border(top: line)),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: theme.spacingSm,
                    runSpacing: theme.spacingSm,
                    children: [
                      RefractionButton(
                        variant: RefractionButtonVariant.outline,
                        onPressed: isEmpty || _currentSlide == 0
                            ? null
                            : _pressPrev,
                        child: const Text('Previous'),
                      ),
                      RefractionButton(
                        onPressed: isEmpty ? null : _next,
                        child: Text(!isEmpty && _isLast ? 'Complete' : 'Next'),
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
  }
}

/// How long a page takes to turn.
const _pageTurn = Duration(milliseconds: 300);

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
          onPressed: onPressed,
          style: own?.merge(look) ?? look,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: theme.spacingXs * 1.5,
            children: [
              Icon(bookmarked ? Icons.bookmark : Icons.bookmark_border),
              Flexible(child: Text(bookmarked ? 'Bookmarked' : 'Bookmark')),
            ],
          ),
        ),
      ),
    );
  }
}
