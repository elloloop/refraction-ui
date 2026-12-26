import 'dart:async';
import 'package:flutter/material.dart';
import '../internal/focus_ring.dart';
import '../internal/pressable.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'button.dart';
import 'icon_button.dart';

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
  final Color? activeColor;

  /// The other dots.
  final Color? inactiveColor;

  /// The surface behind the dots, so that they can be told from any picture.
  final Color? indicatorBackground;

  /// The height of the dots, and the width of the ones that are not shown.
  final double? indicatorSize;

  /// The width of the dot of the page that is shown.
  final double? activeIndicatorWidth;

  /// The corners of the dots.
  final BorderRadius? indicatorRadius;

  /// The room between the dots and the edge of the carousel.
  final double? indicatorInset;

  /// Creates a style. Everything is optional.
  const RefractionCarouselStyle({
    this.arrow,
    this.arrowInset,
    this.activeColor,
    this.inactiveColor,
    this.indicatorBackground,
    this.indicatorSize,
    this.activeIndicatorWidth,
    this.indicatorRadius,
    this.indicatorInset,
  });

  @override
  RefractionCarouselStyle merge(RefractionCarouselStyle? other) {
    if (other == null) return this;
    return RefractionCarouselStyle(
      arrow: arrow?.merge(other.arrow) ?? other.arrow,
      arrowInset: arrowInset ?? other.arrowInset,
      activeColor: activeColor ?? other.activeColor,
      inactiveColor: inactiveColor ?? other.inactiveColor,
      indicatorBackground: indicatorBackground ?? other.indicatorBackground,
      indicatorSize: indicatorSize ?? other.indicatorSize,
      activeIndicatorWidth: activeIndicatorWidth ?? other.activeIndicatorWidth,
      indicatorRadius: indicatorRadius ?? other.indicatorRadius,
      indicatorInset: indicatorInset ?? other.indicatorInset,
    );
  }
}

/// A carousel widget for swiping through a list of items.
///
/// Under the hood, this uses a [PageView] and provides built-in arrow controls
/// and dot indicators.
class RefractionCarousel extends StatefulWidget {
  /// The widgets to display in the carousel.
  final List<Widget> children;

  /// Optional controller to manage the page state externally.
  final PageController? controller;

  /// Called whenever the page changes.
  final ValueChanged<int>? onPageChanged;

  /// Whether to show the dot indicators. Defaults to true.
  final bool showIndicators;

  /// Whether to show the navigation arrows. Defaults to true.
  final bool showArrows;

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

  /// Optional fixed height for the carousel. If null, takes up available space or intrinsic size of children.
  final double? height;

  /// The alignment of the dot indicators.
  final Alignment indicatorAlignment;

  /// The look of this one carousel. What it leaves out comes from the
  /// [RefractionCarouselStyle] of the theme, and then from its tokens.
  final RefractionCarouselStyle? style;

  /// Creates a [RefractionCarousel].
  const RefractionCarousel({
    super.key,
    required this.children,
    this.controller,
    this.onPageChanged,
    this.showIndicators = true,
    this.showArrows = true,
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

  PageController get _controller =>
      widget.controller ??
      (_ownController ??= PageController(initialPage: _currentPage));

  @override
  void initState() {
    super.initState();
    _currentPage = widget.controller?.initialPage ?? 0;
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
    if (_currentPage >= widget.children.length) {
      _currentPage = widget.children.isEmpty ? 0 : widget.children.length - 1;
    }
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
      _goToPage((_currentPage + 1) % widget.children.length);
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
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() => _currentPage = index);
    widget.onPageChanged?.call(index);
  }

  void _goToPage(int index) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToPage(index);
    } else {
      _controller.animateToPage(
        index,
        duration: widget.animationDuration,
        curve: widget.animationCurve,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final style = RefractionComponentStyle.resolve<RefractionCarouselStyle>(
      context,
      widget.style,
    );

    Widget content = PageView.builder(
      controller: _controller,
      onPageChanged: _onPageChanged,
      itemCount: widget.children.length,
      itemBuilder: (context, index) => widget.children[index],
    );
    if (widget.height != null) {
      content = SizedBox(height: widget.height, child: content);
    }

    return MouseRegion(
      onEnter: (_) => _hovered = true,
      onExit: (_) => _hovered = false,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (focused) => _focused = focused,
        child: Stack(
          alignment: Alignment.center,
          children: [
            content,
            if (widget.showArrows)
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: style?.arrowInset ?? theme.spacingXs,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _Arrow(
                        icon: Icons.chevron_left,
                        label: 'Previous',
                        onPressed: _currentPage > 0
                            ? () => _goToPage(_currentPage - 1)
                            : null,
                        style: style?.arrow,
                      ),
                      _Arrow(
                        icon: Icons.chevron_right,
                        label: 'Next',
                        onPressed: _currentPage < widget.children.length - 1
                            ? () => _goToPage(_currentPage + 1)
                            : null,
                        style: style?.arrow,
                      ),
                    ],
                  ),
                ),
              ),
            if (widget.showIndicators && widget.children.isNotEmpty)
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.all(
                    style?.indicatorInset ?? theme.spacingSm,
                  ),
                  child: Align(
                    alignment: widget.indicatorAlignment,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color:
                            style?.indicatorBackground ??
                            theme.colors.background.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(theme.radiusPill),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: theme.spacingXs,
                        ),
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          children: [
                            for (var i = 0; i < widget.children.length; i++)
                              _Dot(
                                label: 'Page ${i + 1}',
                                active: i == _currentPage,
                                onPressed: () => _goToPage(i),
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
  }
}

class _Arrow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final RefractionIconButtonStyle? style;

  const _Arrow({
    required this.icon,
    required this.label,
    required this.onPressed,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    // A surface of its own: an arrow lies on whatever the page shows.
    final look = RefractionIconButtonStyle(
      button: RefractionButtonStyle(
        background: theme.colors.background,
        hoverBackground: theme.colors.accent,
        borderColor: theme.colors.border,
        borderRadius: BorderRadius.circular(theme.radiusPill),
        shadow: onPressed == null ? const [] : theme.elevationSm,
      ),
      iconSize: 20,
    );
    return RefractionIconButton(
      icon: Icon(icon),
      label: label,
      showTooltip: false,
      variant: RefractionButtonVariant.outline,
      onPressed: onPressed,
      style: style?.merge(look) ?? look,
    );
  }
}

class _Dot extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onPressed;
  final RefractionCarouselStyle? style;

  const _Dot({
    required this.label,
    required this.active,
    required this.onPressed,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final size = style?.indicatorSize ?? theme.spacingSm;
    final activeColor = style?.activeColor ?? theme.colors.primary;
    final radius =
        style?.indicatorRadius ?? BorderRadius.circular(theme.radiusPill);
    return Pressable(
      onPressed: onPressed,
      builder: (context, hovered, focused) => Semantics(
        label: label,
        selected: active,
        child: Padding(
          // Room for a finger around a dot that is small.
          padding: EdgeInsets.symmetric(
            horizontal: theme.spacingXs,
            vertical: theme.spacingSm,
          ),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration:
                focusRing(
                  shown: focused,
                  color: theme.colors.ring,
                  width: theme.focusRingWidth,
                  borderRadius: radius,
                ) ??
                const BoxDecoration(),
            child: AnimatedContainer(
              duration: motionOf(context),
              curve: theme.motionCurve,
              width: active ? style?.activeIndicatorWidth ?? size * 3 : size,
              height: size,
              decoration: BoxDecoration(
                color: active
                    ? activeColor
                    : style?.inactiveColor ??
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
