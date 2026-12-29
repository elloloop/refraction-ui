import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../internal/focus_ring.dart';
import '../internal/link_address.dart';
import '../internal/pressable.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// A single heading item in the [RefractionTableOfContents].
class RefractionTocItem {
  /// Unique identifier for this heading.
  final String id;

  /// Display text for this heading.
  final String text;

  /// Heading level (e.g., 2 for h2, 3 for h3).
  /// Determines indentation in the table of contents.
  final int level;

  /// The key on the heading itself. With it the table follows the scroll and
  /// marks the section being read, and a press scrolls to the heading.
  final GlobalKey? heading;

  /// Creates a new TOC item.
  const RefractionTocItem({
    required this.id,
    required this.text,
    this.level = 2,
    this.heading,
  });
}

/// The look of a [RefractionTableOfContents]. What a field leaves out comes from
/// the theme's tokens.
class RefractionTableOfContentsStyle
    extends RefractionComponentStyle<RefractionTableOfContentsStyle> {
  /// The entries.
  final Color? foreground;

  /// An entry under the pointer.
  final Color? hoverForeground;

  /// The section being read.
  final Color? currentForeground;

  /// The entries, on top of the theme's text.
  final TextStyle? textStyle;

  /// The section being read, on top of [textStyle].
  final TextStyle? currentTextStyle;

  /// The line along the entries.
  final Color? lineColor;

  /// The width of that line.
  final double? lineWidth;

  /// The bar beside the section being read.
  final Color? currentLineColor;

  /// The width of that bar.
  final double? currentLineWidth;

  /// The room around an entry, from the line on.
  final EdgeInsetsGeometry? padding;

  /// How far each deeper level moves in.
  final double? indent;

  /// The corners of the ring in an entry with the keyboard's focus.
  final BorderRadiusGeometry? borderRadius;

  /// The ring in an entry with the keyboard's focus.
  final Color? focusRingColor;

  /// The time an entry takes to change.
  final Duration? duration;

  /// Creates a style. Everything is optional.
  const RefractionTableOfContentsStyle({
    this.foreground,
    this.hoverForeground,
    this.currentForeground,
    this.textStyle,
    this.currentTextStyle,
    this.lineColor,
    this.lineWidth,
    this.currentLineColor,
    this.currentLineWidth,
    this.padding,
    this.indent,
    this.borderRadius,
    this.focusRingColor,
    this.duration,
  });

  @override
  RefractionTableOfContentsStyle merge(RefractionTableOfContentsStyle? other) {
    if (other == null) return this;
    return RefractionTableOfContentsStyle(
      foreground: foreground ?? other.foreground,
      hoverForeground: hoverForeground ?? other.hoverForeground,
      currentForeground: currentForeground ?? other.currentForeground,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      currentTextStyle:
          other.currentTextStyle?.merge(currentTextStyle) ?? currentTextStyle,
      lineColor: lineColor ?? other.lineColor,
      lineWidth: lineWidth ?? other.lineWidth,
      currentLineColor: currentLineColor ?? other.currentLineColor,
      currentLineWidth: currentLineWidth ?? other.currentLineWidth,
      padding: padding ?? other.padding,
      indent: indent ?? other.indent,
      borderRadius: borderRadius ?? other.borderRadius,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      duration: duration ?? other.duration,
    );
  }
}

/// A table of contents: a line with an entry per heading beside it.
///
/// Takes a list of [RefractionTocItem]s and renders them as a vertical
/// list of links, each as wide as the table. In a web page an entry that can be
/// pressed has the address `#id`. Indentation is based on heading level. The piece of the line
/// beside the section being read takes another colour, so that the section is
/// told by more than the colour of its text.
///
/// Given the key of each heading, the table follows the scroll: the section
/// being read is the last one whose heading is above a line a fifth down the
/// box that scrolls, or at the end of the scroll the last one. A press scrolls
/// to the heading.
///
/// ```dart
/// RefractionTableOfContents(
///   items: [
///     RefractionTocItem(id: 'intro', text: 'Introduction', heading: _intro),
///     RefractionTocItem(id: 'setup', text: 'Setup', level: 3, heading: _setup),
///   ],
/// )
/// ```
class RefractionTableOfContents extends StatefulWidget {
  /// The list of heading items to display.
  final List<RefractionTocItem> items;

  /// The id of the entry to mark. Left out, it is the section being read, for
  /// entries that have the key of their heading.
  final String? activeId;

  /// For entries with the key of their heading: called with the id of the
  /// section being read, each time it changes.
  ///
  /// For the others: called with the id of an entry that is pressed, to show
  /// its section and make it the [activeId]. Without it they are disabled,
  /// because only the app knows where those headings are. It is also called
  /// for a press on an entry whose heading is not built, as one far away in a
  /// `ListView.builder`.
  final ValueChanged<String>? onActiveIdChange;

  /// What a screen reader calls the entries.
  final String semanticLabel;

  /// The look of this one table, before the theme's own table of contents
  /// style.
  final RefractionTableOfContentsStyle? style;

  /// Creates a table of contents.
  const RefractionTableOfContents({
    super.key,
    required this.items,
    this.activeId,
    this.onActiveIdChange,
    this.semanticLabel = 'Table of contents',
    this.style,
  });

  @override
  State<RefractionTableOfContents> createState() =>
      _RefractionTableOfContentsState();
}

class _RefractionTableOfContentsState extends State<RefractionTableOfContents> {
  /// How far down the box that scrolls a heading counts as read.
  static const double _readingLine = 0.2;

  /// The section being read, as the scroll says.
  String? _readId;

  /// What scrolls the headings.
  final _watched = <ScrollPosition>{};
  bool _scheduled = false;

  bool get _follows => widget.items.any((item) => item.heading != null);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A window of another size has its reading line elsewhere.
    if (_follows) MediaQuery.sizeOf(context);
    _schedule();
  }

  @override
  void didUpdateWidget(RefractionTableOfContents old) {
    super.didUpdateWidget(old);
    _schedule();
  }

  @override
  void dispose() {
    for (final position in _watched) {
      position.removeListener(_schedule);
    }
    super.dispose();
  }

  /// Reads where the headings are once they have been laid out.
  void _schedule() {
    if (_scheduled || (!_follows && _watched.isEmpty)) return;
    _scheduled = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        _scheduled = false;
        if (mounted) _read();
      })
      ..ensureVisualUpdate();
  }

  void _read() {
    final items = [
      for (final item in widget.items)
        if (item.heading != null) item,
    ];
    final watched = <ScrollPosition>{};
    final tops = <double?>[];
    // The nearest box around the first heading that does scroll; without one
    // the window is measured in.
    ScrollableState? box;
    var looked = false;
    for (final item in items) {
      final at = item.heading!.currentContext;
      final render = at?.findRenderObject();
      if (at == null || render is! RenderBox || !render.hasSize) {
        tops.add(null);
        continue;
      }
      tops.add(render.localToGlobal(Offset.zero).dy);
      var around = Scrollable.maybeOf(at);
      while (around != null) {
        watched.add(around.position);
        final position = around.position;
        if (!looked &&
            box == null &&
            position.axis == Axis.vertical &&
            position.hasContentDimensions &&
            position.maxScrollExtent > 0) {
          box = around;
        }
        around = Scrollable.maybeOf(around.context);
      }
      looked = true;
    }
    for (final position in _watched.difference(watched)) {
      position.removeListener(_schedule);
    }
    for (final position in watched.difference(_watched)) {
      position.addListener(_schedule);
    }
    _watched
      ..clear()
      ..addAll(watched);

    final reading = _readingOf(items, tops, box);
    if (reading == null || reading == _readId) return;
    setState(() => _readId = reading);
    widget.onActiveIdChange?.call(reading);
  }

  String? _readingOf(
    List<RefractionTocItem> items,
    List<double?> tops,
    ScrollableState? box,
  ) {
    final first = tops.indexWhere((top) => top != null);
    if (first < 0) return null;
    final position = box?.position;
    // At the end the last heading may never get to the line.
    if (position != null &&
        position.pixels > 0 &&
        position.pixels >= position.maxScrollExtent - 1) {
      return items.last.id;
    }
    final render = box?.context.findRenderObject() as RenderBox?;
    final line =
        (render?.localToGlobal(Offset.zero).dy ?? 0) +
        (position?.viewportDimension ?? MediaQuery.sizeOf(context).height) *
            _readingLine;
    final above = tops.lastIndexWhere((top) => top != null && top <= line);
    if (above >= 0) return items[above].id;
    // A list that builds what is near only has let go of the ones above.
    if (first > 0 && (position?.pixels ?? 0) > 0) return items[first - 1].id;
    // Back above the first heading.
    return _readId == null ? null : items.first.id;
  }

  /// A press on [item]: to its heading, or else the app is told.
  void _go(RefractionTocItem item) {
    final at = item.heading?.currentContext;
    if (at == null) {
      widget.onActiveIdChange?.call(item.id);
      return;
    }
    Scrollable.ensureVisible(at);
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = context.refractionTheme;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final onActiveIdChange = widget.onActiveIdChange;
    final currentId = widget.activeId ?? _readId;
    final lineWidth = style?.lineWidth ?? theme.lineWidth;
    // How often an id has come.
    final seen = <String, int>{};
    final entries = DecoratedBox(
      decoration: BoxDecoration(
        border: BorderDirectional(
          start: BorderSide(
            color: style?.lineColor ?? theme.colors.border,
            width: lineWidth,
          ),
        ),
      ),
      // The line takes its own room beside the entries.
      child: Padding(
        padding: EdgeInsetsDirectional.only(start: lineWidth),
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          role: SemanticsRole.list,
          child: _asWideAsItMayBe(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final item in items)
                  Semantics(
                    // Two entries of one id stay two.
                    key: ValueKey((
                      item.id,
                      seen.update(item.id, (n) => n + 1, ifAbsent: () => 0),
                    )),
                    container: true,
                    explicitChildNodes: true,
                    role: SemanticsRole.listItem,
                    child: _TocEntry(
                      item: item,
                      isActive: currentId == item.id,
                      lineWidth: lineWidth,
                      style: style,
                      onPressed:
                          item.heading == null && onActiveIdChange == null
                          ? null
                          : () => _go(item),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.navigation,
      label: widget.semanticLabel,
      child: entries,
    );
  }

  /// [column] across all the room it may take, so that the whole row of an
  /// entry is its link; where the room has no end, as wide as the longest
  /// entry.
  static Widget _asWideAsItMayBe(Widget column) => LayoutBuilder(
    builder: (context, constraints) => constraints.hasBoundedWidth
        ? SizedBox(width: constraints.maxWidth, child: column)
        : IntrinsicWidth(child: column),
  );
}

class _TocEntry extends StatelessWidget {
  final RefractionTocItem item;
  final bool isActive;

  /// The width of the line along the entries, which the bar covers.
  final double lineWidth;

  final RefractionTableOfContentsStyle? style;
  final VoidCallback? onPressed;

  const _TocEntry({
    required this.item,
    required this.isActive,
    required this.lineWidth,
    required this.style,
    required this.onPressed,
  });

  /// How many steps the entry moves in: none for a first or second level
  /// heading, one for a third, two for all below.
  int get _depth => (item.level - 2).clamp(0, 2);

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final direction = Directionality.of(context);
    final motion = motionOf(context, style?.duration);
    final bar = style?.currentLineColor ?? colors.primary;
    final indent = _depth * (style?.indent ?? theme.spacingLg);

    var text = DefaultTextStyle.of(context).style
        .merge(theme.resolvedTypography.body)
        .copyWith(
          color: style?.foreground ?? colors.mutedForeground,
          // Closer than running text, for a name that takes two lines.
          height: 1.375,
        )
        .merge(style?.textStyle);
    if (isActive) {
      text = text
          .copyWith(
            color: style?.currentForeground ?? colors.foreground,
            fontWeight: FontWeight.w500,
          )
          .merge(style?.currentTextStyle);
    }

    return Pressable(
      link: true,
      linkUrl: onPressed == null ? null : linkAddress('#${item.id}'),
      onPressed: onPressed,
      builder: (context, hovered, focused) => Semantics(
        selected: isActive,
        child: Stack(
          clipBehavior: Clip.none,
          // The row, and so the ring round it, is as wide as the list.
          fit: StackFit.passthrough,
          children: [
            DecoratedBox(
              position: DecorationPosition.foreground,
              decoration:
                  focusRing(
                    shown: focused,
                    color: style?.focusRingColor ?? colors.ring,
                    width: theme.focusRingWidth,
                    borderRadius:
                        (style?.borderRadius ??
                                BorderRadiusDirectional.horizontal(
                                  end: Radius.circular(theme.radiusSm),
                                ))
                            .resolve(direction),
                    gap: -theme.focusRingWidth,
                  ) ??
                  const BoxDecoration(),
              child: Padding(
                padding:
                    style?.padding ??
                    EdgeInsetsDirectional.fromSTEB(
                      theme.spacingMd,
                      theme.spacingXs,
                      theme.spacingXs,
                      theme.spacingXs,
                    ),
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: indent,
                  ).resolve(direction),
                  child: AnimatedDefaultTextStyle(
                    duration: motion,
                    curve: theme.motionCurve,
                    style: isActive || !hovered
                        ? text
                        : text.copyWith(
                            color: style?.hoverForeground ?? colors.foreground,
                          ),
                    child: _ExactLines(
                      lineHeight:
                          MediaQuery.textScalerOf(
                            context,
                          ).scale(text.fontSize ?? kDefaultFontSize) *
                          (text.height ?? 1),
                      child: Text(item.text),
                    ),
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              start: -lineWidth,
              top: 0,
              bottom: 0,
              width: style?.currentLineWidth ?? 2,
              child: AnimatedContainer(
                duration: motion,
                curve: theme.motionCurve,
                color: isActive ? bar : bar.withValues(alpha: 0),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Gives a text the height its lines have in a web page. A paragraph is laid
/// out a whole number of pixels high, and over a list of entries the parts of
/// pixels add up.
class _ExactLines extends SingleChildRenderObjectWidget {
  final double lineHeight;

  const _ExactLines({required this.lineHeight, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderExactLines(lineHeight);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderExactLines).lineHeight = lineHeight;
}

class _RenderExactLines extends RenderProxyBox {
  double _lineHeight;

  _RenderExactLines(this._lineHeight);

  set lineHeight(double value) {
    if (value == _lineHeight) return;
    _lineHeight = value;
    markNeedsLayout();
  }

  Size _sized(Size text, BoxConstraints constraints) => constraints.constrain(
    Size(text.width, (text.height / _lineHeight).round() * _lineHeight),
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _sized(child!.getDryLayout(constraints), constraints);

  @override
  void performLayout() {
    child!.layout(constraints, parentUsesSize: true);
    size = _sized(child!.size, constraints);
  }
}
