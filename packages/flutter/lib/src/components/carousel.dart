import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OrdinalSortKey;
import 'package:flutter/services.dart';

import '../internal/button_colors.dart';
import '../internal/button_look.dart';
import '../internal/focus_ring.dart';
import '../internal/pressable.dart';
import '../internal/theme_measures.dart';
import '../internal/touch_area.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'button.dart';
import 'icon_button.dart';
import '../internal/line_icons.dart';

/// The look of a [RefractionCarousel].
///
/// What a field leaves out comes from the theme's tokens.
class RefractionCarouselStyle
    extends RefractionComponentStyle<RefractionCarouselStyle> {
  /// The two arrows. What it leaves out comes from the theme's
  /// [RefractionIconButtonStyle].
  final RefractionIconButtonStyle? arrow;

  /// The room between an arrow and the edge of the carousel.
  final double? arrowInset;

  /// The dot of the page that is shown.
  final Color? activeIndicatorColor;

  /// The other dots.
  final Color? indicatorColor;

  /// One of the other dots under the pointer. [indicatorColor] when that is set
  /// and this is not.
  final Color? hoverIndicatorColor;

  /// The surface behind the dots, so that they can be told from any picture.
  final Color? indicatorsBackground;

  /// The height of the dots, and the width of the ones that are not shown.
  final double? indicatorSize;

  /// The width of the dot of the page that is shown.
  final double? activeIndicatorWidth;

  /// The corners of the dots.
  final BorderRadius? indicatorRadius;

  /// The room between the dots and the edge of the carousel.
  final double? indicatorInset;

  /// The outline of the pages, and of a dot, that has the keyboard's focus.
  final Color? focusRingColor;

  /// How long a dot takes to grow and to change its colour.
  final Duration? duration;

  /// Creates a style. Everything is optional.
  const RefractionCarouselStyle({
    this.arrow,
    this.arrowInset,
    this.activeIndicatorColor,
    this.indicatorColor,
    this.hoverIndicatorColor,
    this.indicatorsBackground,
    this.indicatorSize,
    this.activeIndicatorWidth,
    this.indicatorRadius,
    this.indicatorInset,
    this.focusRingColor,
    this.duration,
  });

  @override
  RefractionCarouselStyle merge(RefractionCarouselStyle? other) {
    if (other == null) return this;
    return RefractionCarouselStyle(
      arrow: arrow?.merge(other.arrow) ?? other.arrow,
      arrowInset: arrowInset ?? other.arrowInset,
      activeIndicatorColor: activeIndicatorColor ?? other.activeIndicatorColor,
      indicatorColor: indicatorColor ?? other.indicatorColor,
      hoverIndicatorColor: hoverIndicatorColor ?? other.hoverIndicatorColor,
      indicatorsBackground: indicatorsBackground ?? other.indicatorsBackground,
      indicatorSize: indicatorSize ?? other.indicatorSize,
      activeIndicatorWidth: activeIndicatorWidth ?? other.activeIndicatorWidth,
      indicatorRadius: indicatorRadius ?? other.indicatorRadius,
      indicatorInset: indicatorInset ?? other.indicatorInset,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      duration: duration ?? other.duration,
    );
  }
}

/// Pages side by side, one at a time: swiped, turned with the arrows and the
/// dots, or by themselves with [autoPlay].
///
/// ```dart
/// RefractionCarousel(
///   height: 240,
///   semanticLabel: 'Tour',
///   children: [for (final step in steps) TourPage(step)],
/// )
/// ```
///
/// The pages are one stop for the keyboard, where the arrow keys turn them. A
/// carousel with fewer than two pages has no arrows and no dots.
class RefractionCarousel extends StatefulWidget {
  /// The pages.
  final List<Widget> children;

  /// Turns the pages from outside. Without it the carousel makes its own.
  final PageController? controller;

  /// The page that is shown first, from 0. A [controller] brings its own.
  final int initialPage;

  /// The page that is shown, from 0. Change it to move there, which does not
  /// call [onPageChanged]. A reader still moves on, and that does.
  final int? page;

  /// Called with the page, from 0, that a reader or the time moved it to, as
  /// the move begins. The pages passed on the way there are not told of.
  final ValueChanged<int>? onPageChanged;

  /// Whether there is a dot for each page. Defaults to true.
  final bool showIndicators;

  /// Whether there are arrows at the sides. Defaults to true.
  final bool showArrows;

  /// What a screen reader calls the carousel.
  final String? semanticLabel;

  /// Name of the arrow to the page before.
  final String previousLabel;

  /// Name of the arrow to the page after.
  final String nextLabel;

  /// What a screen reader calls a page, counted from 1. "Page 1" by default.
  final String Function(int page)? pageLabel;

  /// Whether the carousel should automatically scroll to the next page.
  ///
  /// It waits while the pointer or the keyboard's focus is on it, and it does
  /// not move at all for someone who asked for less motion.
  final bool autoPlay;

  /// The duration to wait before scrolling to the next page when [autoPlay] is true.
  final Duration autoPlayInterval;

  /// The duration of the page transition animation.
  final Duration animationDuration;

  /// The curve of the page transition animation.
  final Curve animationCurve;

  /// The height of the pages. Without it they fill the height they are given,
  /// and where none is given, as in a column, they are as high as the highest
  /// one. That takes pages that can tell their height before they are laid
  /// out, which a `LayoutBuilder` cannot.
  final double? height;

  /// Where the dots stand. An [AlignmentDirectional] follows the direction of
  /// the text.
  final AlignmentGeometry indicatorAlignment;

  /// The look of this one carousel. What it leaves out comes from the
  /// [RefractionCarouselStyle] of the theme, and then from its tokens.
  final RefractionCarouselStyle? style;

  /// Creates a [RefractionCarousel].
  const RefractionCarousel({
    super.key,
    required this.children,
    this.controller,
    this.initialPage = 0,
    this.page,
    this.onPageChanged,
    this.showIndicators = true,
    this.showArrows = true,
    this.semanticLabel,
    this.previousLabel = 'Previous',
    this.nextLabel = 'Next',
    this.pageLabel,
    this.autoPlay = false,
    this.autoPlayInterval = const Duration(seconds: 4),
    this.animationDuration = const Duration(milliseconds: 300),
    this.animationCurve = Curves.easeInOut,
    this.height,
    this.indicatorAlignment = Alignment.bottomCenter,
    this.style,
  });

  @override
  State<RefractionCarousel> createState() => _RefractionCarouselState();
}

class _RefractionCarouselState extends State<RefractionCarousel> {
  /// Made here when the widget is given none, and then thrown away here too.
  PageController? _ownController;
  int _currentPage = 0;
  Timer? _timer;
  bool _hovered = false;
  bool _focused = false;

  /// Takes the arrow keys that turn the pages.
  late final FocusNode _pages = FocusNode(debugLabel: 'RefractionCarousel')
    ..addListener(() => setState(() {}));

  /// Whether it is on its way to [_currentPage], past pages that nobody asked
  /// for, and the count of such moves: a new one takes over from the last.
  bool _gliding = false;
  int _moves = 0;

  int get _last => widget.children.isEmpty ? 0 : widget.children.length - 1;

  PageController get _controller =>
      widget.controller ??
      (_ownController ??= PageController(initialPage: _currentPage));

  @override
  void initState() {
    super.initState();
    _currentPage =
        widget.controller?.initialPage ??
        (widget.page ?? widget.initialPage).clamp(0, _last);
    if (widget.autoPlay) _startTimer();
  }

  @override
  void didUpdateWidget(RefractionCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != null && _ownController != null) {
      final unused = _ownController!;
      _ownController = null;
      // The page view lets go of it in the build that follows.
      WidgetsBinding.instance.addPostFrameCallback((_) => unused.dispose());
    }
    final page = widget.page;
    if (page != null && page != oldWidget.page) {
      _currentPage = page;
      // The page view hears of its new pages in the build that follows.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _moveTo(_currentPage);
      });
    }
    _currentPage = _currentPage.clamp(0, _last);
    if (widget.autoPlay != oldWidget.autoPlay ||
        widget.autoPlayInterval != oldWidget.autoPlayInterval) {
      _stopTimer();
      if (widget.autoPlay) _startTimer();
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(widget.autoPlayInterval, (timer) {
      if (!mounted || !_controller.hasClients) return;
      if (_hovered || _focused || widget.children.length < 2) return;
      if (MediaQuery.disableAnimationsOf(context)) return;
      _goTo((_currentPage + 1) % widget.children.length);
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _stopTimer();
    _ownController?.dispose();
    _pages.dispose();
    super.dispose();
  }

  void _arrive(int page) {
    if (page == _currentPage) return;
    setState(() => _currentPage = page);
    widget.onPageChanged?.call(page);
  }

  void _onPageChanged(int page) {
    if (!_gliding) _arrive(page);
  }

  Future<void> _moveTo(int page) async {
    if (!_controller.hasClients) return;
    final move = ++_moves;
    if (MediaQuery.disableAnimationsOf(context)) {
      _gliding = false;
      _controller.jumpToPage(page);
      return;
    }
    _gliding = true;
    await _controller.animateToPage(
      page,
      duration: widget.animationDuration,
      curve: widget.animationCurve,
    );
    if (!mounted || move != _moves) return;
    _gliding = false;
    // A reader may have taken the pages on the way.
    if (_controller.hasClients) _arrive(_controller.page!.round());
  }

  void _goTo(int page) {
    _arrive(page);
    _moveTo(page);
  }

  /// The pages side by side in a row that is as high as the highest of them,
  /// which a [PageView] cannot be: it takes the height it is given.
  Widget _asHighAsThePages(double width) =>
      NotificationListener<ScrollUpdateNotification>(
        onNotification: (notification) {
          final metrics = notification.metrics;
          if (notification.depth == 0 && metrics.viewportDimension > 0) {
            _onPageChanged(
              (metrics.pixels / metrics.viewportDimension).round().clamp(
                0,
                _last,
              ),
            );
          }
          return false;
        },
        child: SingleChildScrollView(
          controller: _controller,
          scrollDirection: Axis.horizontal,
          physics: const PageScrollPhysics(),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final child in widget.children)
                  SizedBox(width: width, child: child),
              ],
            ),
          ),
        ),
      );

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    // What is on a page keeps its own arrow keys.
    if (event is KeyUpEvent || !node.hasPrimaryFocus) {
      return KeyEventResult.ignored;
    }
    final forward = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    final step = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowRight => forward,
      LogicalKeyboardKey.arrowLeft => -forward,
      _ => 0,
    };
    if (step == 0) return KeyEventResult.ignored;
    final page = _currentPage + step;
    if (page >= 0 && page <= _last) _goTo(page);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final style = RefractionComponentStyle.resolve<RefractionCarouselStyle>(
      context,
      widget.style,
    );

    final turns = widget.children.length > 1;
    final pageLabel = widget.pageLabel ?? (page) => 'Page $page';
    final ringColor = style?.focusRingColor ?? theme.colors.ring;

    final arrowSize =
        style?.arrow?.dimension ??
        theme.componentStyle<RefractionIconButtonStyle>()?.dimension ??
        _arrowSize;

    Widget content = Focus(
      focusNode: _pages,
      canRequestFocus: turns,
      skipTraversal: !turns,
      includeSemantics: false,
      onKeyEvent: _onKeyEvent,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration:
            // Inside the edge: a card around the pages would cut it off.
            focusRing(
              shown: _pages.hasPrimaryFocus,
              color: ringColor,
              width: theme.focusRingWidth,
              gap: -theme.focusRingWidth,
            ) ??
            const BoxDecoration(),
        child: LayoutBuilder(
          builder: (context, constraints) =>
              widget.height == null &&
                  !constraints.hasBoundedHeight &&
                  widget.children.isNotEmpty
              ? _asHighAsThePages(constraints.maxWidth)
              : PageView.builder(
                  controller: _controller,
                  onPageChanged: _onPageChanged,
                  itemCount: widget.children.length,
                  itemBuilder: (context, index) =>
                      _KeptPage(child: widget.children[index]),
                ),
        ),
      ),
    );
    if (widget.height != null) {
      content = SizedBox(height: widget.height, child: content);
    }

    final carousel = MouseRegion(
      onEnter: (_) => _hovered = true,
      onExit: (_) => _hovered = false,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (focused) => _focused = focused,
        child: Stack(
          alignment: Alignment.center,
          children: [
            _inOrder(
              0,
              Semantics(
                container: true,
                explicitChildNodes: true,
                label: widget.children.isEmpty
                    ? null
                    : pageLabel(_currentPage + 1),
                focusable: turns ? true : null,
                focused: turns ? _pages.hasPrimaryFocus : null,
                child: content,
              ),
            ),
            if (widget.showArrows && turns)
              Positioned.fill(
                child: _inOrder(
                  1,
                  Padding(
                    // To the arrow that is seen: the room it has for a finger
                    // takes no space.
                    padding: EdgeInsets.symmetric(
                      horizontal: style?.arrowInset ?? theme.spacingXs,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _Arrow(
                          icon: RefractionIcons.chevronLeft,
                          label: widget.previousLabel,
                          onPressed: () => _goTo(_currentPage - 1),
                          atEnd: _currentPage <= 0,
                          dimension: arrowSize,
                          style: style?.arrow,
                        ),
                        _Arrow(
                          icon: RefractionIcons.chevronRight,
                          label: widget.nextLabel,
                          onPressed: () => _goTo(_currentPage + 1),
                          atEnd: _currentPage >= _last,
                          dimension: arrowSize,
                          style: style?.arrow,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            if (widget.showIndicators && turns)
              Positioned.fill(
                child: _inOrder(
                  2,
                  Padding(
                    padding: EdgeInsets.all(
                      style?.indicatorInset ?? theme.spacingSm,
                    ),
                    child: Align(
                      alignment: widget.indicatorAlignment,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color:
                              style?.indicatorsBackground ??
                              theme.colors.background.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(theme.radiusPill),
                        ),
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          children: [
                            for (var i = 0; i < widget.children.length; i++)
                              _Dot(
                                label: pageLabel(i + 1),
                                active: i == _currentPage,
                                onPressed: () => _goTo(i),
                                ringColor: ringColor,
                                style: style,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: carousel,
    );
  }

  /// A part that a screen reader comes to at this place: the pages, then the
  /// arrows, then the dots, wherever each of them lies.
  Widget _inOrder(double place, Widget child) => Semantics(
    container: true,
    explicitChildNodes: true,
    sortKey: OrdinalSortKey(place),
    child: child,
  );
}

/// A page that stays as it was left, with its text and its scroll place, while
/// another one is shown.
class _KeptPage extends StatefulWidget {
  const _KeptPage({required this.child});

  final Widget child;

  @override
  State<_KeptPage> createState() => _KeptPageState();
}

class _KeptPageState extends State<_KeptPage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

/// The height and width of an arrow.
const double _arrowSize = 36;

/// The size of the chevron in it.
const double _arrowIconSize = 20;

/// The button to the page before or after. [atEnd], with no page that way, it
/// stays, faint and unpressable, so that the focus stays on it.
class _Arrow extends StatelessWidget {
  final RefractionIconShape icon;
  final String label;
  final VoidCallback onPressed;
  final bool atEnd;
  final double dimension;
  final RefractionIconButtonStyle? style;

  const _Arrow({
    required this.icon,
    required this.label,
    required this.onPressed,
    required this.atEnd,
    required this.dimension,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final themed = theme.componentStyle<RefractionIconButtonStyle>();
    final button =
        buttonLook(
          theme,
          [style?.button, themed?.button],
          RefractionButtonVariant.outline,
          RefractionButtonSize.icon,
        ) ??
        const RefractionButtonStyle();
    // A surface of its own: an arrow lies on whatever the page shows.
    final look = button.merge(
      RefractionButtonStyle(
        background: theme.colors.background,
        hoverBackground: theme.colors.accent,
        borderColor: theme.colors.border,
      ),
    );
    return TouchArea(
      mouse: true,
      child: Pressable(
        onPressed: onPressed,
        busy: atEnd,
        builder: (context, hovered, focused) {
          final colors = buttonColors(
            RefractionButtonVariant.outline,
            theme,
            hovered: hovered,
            enabled: true,
            style: look,
          );
          return Semantics(
            label: label,
            child: Opacity(
              opacity: atEnd
                  ? look.disabledOpacity ?? theme.disabledOpacity
                  : 1,
              child: ButtonBox(
                constraints: BoxConstraints.tightFor(
                  width: dimension,
                  height: dimension,
                ),
                focusRing: focused
                    ? look.focusRingColor ?? theme.colors.ring
                    : null,
                decoration: BoxDecoration(
                  color: colors.background,
                  borderRadius:
                      look.borderRadius ??
                      BorderRadius.circular(theme.radiusPill),
                  boxShadow: atEnd
                      ? const []
                      : look.shadow ?? theme.elevationSm,
                  border: Border.all(
                    color: colors.border ?? theme.colors.border,
                    width: look.borderWidth ?? theme.lineWidth,
                  ),
                ),
                child: Center(
                  child: ExcludeSemantics(
                    child: RefractionIcon(
                      icon,
                      size: style?.iconSize ?? _arrowIconSize,
                      color: colors.foreground,
                      mirrorsInRtl: true,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onPressed;
  final Color ringColor;
  final RefractionCarouselStyle? style;

  const _Dot({
    required this.label,
    required this.active,
    required this.onPressed,
    required this.ringColor,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final size = style?.indicatorSize ?? theme.spacingSm;
    final activeColor = style?.activeIndicatorColor ?? theme.colors.primary;
    final radius =
        style?.indicatorRadius ?? BorderRadius.circular(theme.radiusPill);
    return Pressable(
      onPressed: onPressed,
      builder: (context, hovered, focused) => Semantics(
        label: label,
        selected: active,
        child: Padding(
          // Room for a finger around a dot that is small.
          padding: EdgeInsets.all(theme.spacingSm),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration:
                focusRing(
                  shown: focused,
                  color: ringColor,
                  width: theme.focusRingWidth,
                  borderRadius: radius,
                ) ??
                const BoxDecoration(),
            child: AnimatedContainer(
              duration: motionOf(context, style?.duration),
              curve: theme.motionCurve,
              width: active ? style?.activeIndicatorWidth ?? size * 3 : size,
              height: size,
              decoration: BoxDecoration(
                color: active
                    ? activeColor
                    : (hovered ? style?.hoverIndicatorColor : null) ??
                          style?.indicatorColor ??
                          theme.colors.mutedForeground.withValues(
                            alpha: hovered ? 1 : 0.6,
                          ),
                borderRadius: radius,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
