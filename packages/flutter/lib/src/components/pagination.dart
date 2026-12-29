import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../internal/button_look.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'button.dart';
import '../internal/line_icons.dart';

/// The look of a [RefractionPagination]. What a field leaves out comes from the
/// theme's button style and its tokens.
class RefractionPaginationStyle
    extends RefractionComponentStyle<RefractionPaginationStyle> {
  /// The page numbers and the controls: outline buttons as high as a control of
  /// the theme.
  final RefractionButtonStyle? buttonStyle;

  /// The current page, on top of [buttonStyle].
  final RefractionButtonStyle? currentButtonStyle;

  /// Where the items stand in a room wider than they are. At its start unless
  /// given.
  final WrapAlignment? alignment;

  /// The room between two items, and between two lines of them.
  final double? gap;

  /// The dots for the pages left out.
  final Color? ellipsisColor;

  /// Creates a style. Everything is optional.
  const RefractionPaginationStyle({
    this.buttonStyle,
    this.currentButtonStyle,
    this.alignment,
    this.gap,
    this.ellipsisColor,
  });

  @override
  RefractionPaginationStyle merge(RefractionPaginationStyle? other) {
    if (other == null) return this;
    return RefractionPaginationStyle(
      buttonStyle: buttonStyle?.merge(other.buttonStyle) ?? other.buttonStyle,
      currentButtonStyle:
          currentButtonStyle?.merge(other.currentButtonStyle) ??
          other.currentButtonStyle,
      alignment: alignment ?? other.alignment,
      gap: gap ?? other.gap,
      ellipsisColor: ellipsisColor ?? other.ellipsisColor,
    );
  }
}

/// Moves between pages: previous and next, the page numbers between them, and
/// dots where pages are left out.
///
/// It keeps the page itself, from [initialPage] on. An app that keeps it gives
/// [page] and changes it in [onPageChanged]:
///
/// ```dart
/// RefractionPagination(
///   page: page,
///   totalPages: 24,
///   onPageChanged: (value) => setState(() => page = value),
/// )
/// ```
class RefractionPagination extends StatefulWidget {
  /// The page shown, from 1, where the app keeps it. The nearest page there is
  /// takes the place of one that is not there.
  final int? page;

  /// The page to start with, where the widget keeps it.
  final int initialPage;

  /// The number of pages. With none, nothing is shown.
  final int totalPages;

  /// Called with the page a person goes to.
  final ValueChanged<int>? onPageChanged;

  /// Whether it can be used. Switch it off while a page loads, for example.
  final bool enabled;

  /// The number of page numbers to show on either side of the current one.
  final int siblingCount;

  /// The number of always-visible pages at the beginning and end.
  final int boundaryCount;

  /// Whether to render the previous and next buttons.
  final bool showControls;

  /// Custom icon for the previous button. Defaults to
  /// [RefractionIcons.chevronLeft], which points the other way in a
  /// right-to-left page.
  final Widget? previousIcon;

  /// Custom icon for the next button. Defaults to
  /// [RefractionIcons.chevronRight], which points the other way in a
  /// right-to-left page.
  final Widget? nextIcon;

  final String? _previousLabel;
  final String? _nextLabel;

  /// The text of the previous button, which also names it. Left out it reads
  /// "Previous" and is named "Previous page"; `null` leaves the arrow alone.
  String? get previousLabel =>
      identical(_previousLabel, _unset) ? 'Previous' : _previousLabel;

  /// The text of the next button, which also names it. Left out it reads
  /// "Next" and is named "Next page"; `null` leaves the arrow alone.
  String? get nextLabel => identical(_nextLabel, _unset) ? 'Next' : _nextLabel;

  /// Custom widget for the ellipsis. Defaults to the text `…`.
  final Widget? ellipsisIcon;

  /// What a screen reader calls a page number. "Page 3" by default.
  final String Function(int page)? pageLabel;

  /// What a screen reader calls the whole control.
  final String semanticLabel;

  /// Controls of the app's own, in place of the drawn ones.
  final List<Widget>? children;

  /// The look of this one pagination, before the theme's own pagination style.
  final RefractionPaginationStyle? style;

  /// Creates a [RefractionPagination].
  const RefractionPagination({
    super.key,
    int? page,
    @Deprecated('Use page') int? currentPage,
    this.initialPage = 1,
    required this.totalPages,
    this.onPageChanged,
    this.enabled = true,
    this.siblingCount = 1,
    this.boundaryCount = 1,
    this.showControls = true,
    this.previousIcon,
    this.nextIcon,
    String? previousLabel = _unset,
    String? nextLabel = _unset,
    this.ellipsisIcon,
    this.pageLabel,
    this.semanticLabel = 'Pagination',
    this.children,
    this.style,
  }) : page = page ?? currentPage,
       _previousLabel = previousLabel,
       _nextLabel = nextLabel;

  /// Stands for a label that was not given, which no text of an app is.
  static const _unset = '\u0000';

  /// The page it was given.
  @Deprecated('Use page')
  int get currentPage => page ?? initialPage;

  @override
  State<RefractionPagination> createState() => _RefractionPaginationState();
}

class _RefractionPaginationState extends State<RefractionPagination> {
  late int _kept = widget.initialPage;

  int get _page => (widget.page ?? _kept).clamp(1, widget.totalPages);

  void _goTo(int page) {
    if (page == _page) return;
    if (widget.page == null) setState(() => _kept = page);
    widget.onPageChanged?.call(page);
  }

  /// The page numbers to show, with `null` where pages are left out: two or
  /// more, as a single one is shown instead. There are as many items on each
  /// page, so that the buttons do not move.
  List<int?> _items() {
    final total = widget.totalPages;
    final siblings = math.max(0, widget.siblingCount);
    final ends = math.max(0, widget.boundaryCount);
    List<int> range(int start, int end) => [
      for (var page = start; page <= end; page++) page,
    ];

    // Both ends, the current page with its siblings, and the dots twice.
    if (total <= ends * 2 + siblings * 2 + 3) return range(1, total);
    final start = range(1, ends);
    final end = range(total - ends + 1, total);
    // From an end to the current page and its siblings, with one page in place
    // of the dots.
    final run = ends + siblings * 2 + 2;
    if (_page - siblings <= ends + 2) return [...range(1, run), null, ...end];
    if (_page + siblings >= total - ends - 1) {
      return [...start, null, ...range(total - run + 1, total)];
    }
    return [
      ...start,
      null,
      ...range(_page - siblings, _page + siblings),
      null,
      ...end,
    ];
  }

  @override
  Widget build(BuildContext context) {
    if (widget.totalPages <= 0 && widget.children == null) {
      return const SizedBox.shrink();
    }

    final theme = context.refractionTheme;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final gap = style?.gap ?? theme.spacingXs;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.navigation,
      label: widget.semanticLabel,
      child: Wrap(
        spacing: gap,
        runSpacing: gap,
        alignment: style?.alignment ?? WrapAlignment.start,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: widget.children ?? _controls(theme, style),
      ),
    );
  }

  List<Widget> _controls(
    RefractionThemeData theme,
    RefractionPaginationStyle? style,
  ) {
    final colors = theme.colors;
    RefractionButtonStyle look(RefractionButtonStyle own) =>
        buttonLook(
          theme,
          [style?.buttonStyle],
          RefractionButtonVariant.outline,
          RefractionButtonSize.defaultSize,
        )?.merge(own) ??
        own;
    final button = look(
      RefractionButtonStyle(borderColor: colors.input, height: theme.rowHeight),
    );
    final number = look(
      RefractionButtonStyle(
        borderColor: colors.input,
        height: theme.rowHeight,
        padding: EdgeInsets.symmetric(horizontal: theme.spacingSm),
      ),
    );
    // Filled, and it does not answer the pointer: it leads nowhere.
    final fill = RefractionButtonStyle(
      background: colors.primary,
      hoverBackground: colors.primary,
      foreground: colors.primaryForeground,
      hoverForeground: colors.primaryForeground,
      borderColor: Colors.transparent,
    );
    final current = (style?.currentButtonStyle?.merge(fill) ?? fill).merge(
      number,
    );
    final page = _page;
    VoidCallback? to(int target) => widget.enabled ? () => _goTo(target) : null;
    final items = _items();
    final firstGap = items.indexOf(null);

    return [
      if (widget.showControls)
        _PaginationButton(
          key: const ValueKey('previous'),
          icon:
              widget.previousIcon ??
              const RefractionIcon(
                RefractionIcons.chevronLeft,
                mirrorsInRtl: true,
              ),
          label: widget.previousLabel,
          semanticLabel: 'Previous page',
          named: !identical(widget._previousLabel, RefractionPagination._unset),
          isNext: false,
          style: button,
          onPressed: page > 1 ? to(page - 1) : null,
        ),
      for (final (index, item) in items.indexed)
        if (item == null)
          _PaginationEllipsis(
            // The dots before the current page, or those after it.
            key: ValueKey(index == firstGap ? 'gap' : 'second gap'),
            icon: widget.ellipsisIcon,
            color: style?.ellipsisColor ?? colors.mutedForeground,
            size: number.height!,
          )
        else
          _PaginationPage(
            key: ValueKey(item),
            page: item,
            label: widget.pageLabel?.call(item) ?? 'Page $item',
            isActive: item == page,
            style: item == page ? current : number,
            onPressed: to(item),
          ),
      if (widget.showControls)
        _PaginationButton(
          key: const ValueKey('next'),
          icon:
              widget.nextIcon ??
              const RefractionIcon(
                RefractionIcons.chevronRight,
                mirrorsInRtl: true,
              ),
          label: widget.nextLabel,
          semanticLabel: 'Next page',
          named: !identical(widget._nextLabel, RefractionPagination._unset),
          isNext: true,
          style: button,
          onPressed: page < widget.totalPages ? to(page + 1) : null,
        ),
    ];
  }
}

class _PaginationButton extends StatelessWidget {
  final Widget icon;
  final String? label;

  /// What a screen reader says for the arrow alone, and for a [label] that is
  /// not [named] by the app.
  final String semanticLabel;
  final bool named;
  final VoidCallback? onPressed;
  final RefractionButtonStyle style;
  final bool isNext;

  const _PaginationButton({
    super.key,
    required this.icon,
    required this.label,
    required this.semanticLabel,
    required this.named,
    required this.onPressed,
    required this.style,
    required this.isNext,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final label = this.label;
    if (label == null || label.isEmpty) {
      return RefractionButton(
        variant: RefractionButtonVariant.outline,
        size: RefractionButtonSize.icon,
        style: style,
        semanticLabel: semanticLabel,
        onPressed: onPressed,
        child: icon,
      );
    }
    // The arrow is lighter than the text and stands nearer to the edge, so
    // that the two look centred.
    final padding = EdgeInsetsDirectional.only(
      start: isNext ? theme.spacingMd : theme.spacingSm,
      end: isNext ? theme.spacingSm : theme.spacingMd,
    );
    return RefractionButton(
      variant: RefractionButtonVariant.outline,
      style: style.merge(RefractionButtonStyle(padding: padding)),
      semanticLabel: named ? null : semanticLabel,
      onPressed: onPressed,
      child: ExcludeSemantics(
        excluding: !named,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: theme.spacingXs,
          children: [
            if (!isNext) icon,
            Flexible(child: Text(label)),
            if (isNext) icon,
          ],
        ),
      ),
    );
  }
}

class _PaginationPage extends StatelessWidget {
  final int page;
  final String label;
  final bool isActive;
  final RefractionButtonStyle style;
  final VoidCallback? onPressed;

  const _PaginationPage({
    super.key,
    required this.page,
    required this.label,
    required this.isActive,
    required this.style,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        selected: isActive,
        // Square, and wider for a number with many digits.
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: style.height!),
          // The current page leads nowhere: no hand and no press over it.
          child: IgnorePointer(
            ignoring: isActive && onPressed != null,
            child: RefractionButton(
              variant: RefractionButtonVariant.outline,
              style: style,
              semanticLabel: label,
              onPressed: onPressed,
              child: ExcludeSemantics(
                child: Text(
                  '$page',
                  style: const TextStyle(
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PaginationEllipsis extends StatelessWidget {
  final Widget? icon;
  final Color color;
  final double size;

  const _PaginationEllipsis({
    super.key,
    this.icon,
    required this.color,
    required this.size,
  });

  @override
  // The numbers beside it say that pages are left out.
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: Center(
        child: IconTheme.merge(
          data: IconThemeData(size: 16, color: color),
          child: DefaultTextStyle.merge(
            style: context.refractionTheme.resolvedTypography.body.copyWith(
              color: color,
            ),
            child: icon ?? const Text('\u2026'),
          ),
        ),
      ),
    ),
  );
}
