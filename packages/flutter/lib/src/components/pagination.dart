import 'package:flutter/material.dart';

import '../internal/button_look.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'button.dart';

/// The look of a [RefractionPagination]. What a field leaves out comes from the
/// theme's button style and its tokens.
class RefractionPaginationStyle
    extends RefractionComponentStyle<RefractionPaginationStyle> {
  /// The page numbers and the controls: outline buttons as high as a control of
  /// the theme.
  final RefractionButtonStyle? buttonStyle;

  /// The current page, on top of [buttonStyle].
  final RefractionButtonStyle? currentButtonStyle;

  /// The room between two items, and between two lines of them.
  final double? gap;

  /// The dots for the pages left out.
  final Color? ellipsisColor;

  /// Creates a style. Everything is optional.
  const RefractionPaginationStyle({
    this.buttonStyle,
    this.currentButtonStyle,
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
      gap: gap ?? other.gap,
      ellipsisColor: ellipsisColor ?? other.ellipsisColor,
    );
  }
}

/// Renders a responsive pagination control with page numbers, next/previous
/// buttons, and automatic ellipsis collapsing for large page ranges.
class RefractionPagination extends StatelessWidget {
  /// The currently active page, 1-indexed.
  final int currentPage;

  /// The total number of pages.
  final int totalPages;

  /// Called when the user taps a different page, previous, or next.
  final ValueChanged<int>? onPageChanged;

  /// The number of page numbers to show on either side of the [currentPage].
  final int siblingCount;

  /// The number of always-visible pages at the beginning and end.
  final int boundaryCount;

  /// Whether to render the previous and next buttons.
  final bool showControls;

  /// Custom icon for the previous button. Defaults to `Icons.chevron_left`.
  final Widget? previousIcon;

  /// Custom icon for the next button. Defaults to `Icons.chevron_right`.
  final Widget? nextIcon;

  /// Optional text label for the previous button. If provided, the button
  /// renders with text and an icon instead of just an icon.
  final String? previousLabel;

  /// Optional text label for the next button. If provided, the button
  /// renders with text and an icon instead of just an icon.
  final String? nextLabel;

  /// Custom widget for the ellipsis. Defaults to `Icons.more_horiz`.
  final Widget? ellipsisIcon;

  /// The look of this one pagination, before the theme's own pagination style.
  final RefractionPaginationStyle? style;

  /// Creates a [RefractionPagination].
  const RefractionPagination({
    super.key,
    required this.currentPage,
    required this.totalPages,
    this.onPageChanged,
    this.siblingCount = 1,
    this.boundaryCount = 1,
    this.showControls = true,
    this.previousIcon,
    this.nextIcon,
    this.previousLabel = 'Previous',
    this.nextLabel = 'Next',
    this.ellipsisIcon,
    this.style,
  }) : assert(currentPage > 0 || totalPages == 0),
       assert(totalPages >= 0),
       assert(totalPages == 0 || currentPage <= totalPages);

  /// The page numbers to show, with `null` where pages are left out.
  List<int?> _generatePagination() {
    if (totalPages == 0) return [];

    final List<int?> items = [];
    final totalPageNumbersVisible = boundaryCount * 2 + 3 + siblingCount * 2;

    if (totalPages <= totalPageNumbersVisible) {
      for (int i = 1; i <= totalPages; i++) {
        items.add(i);
      }
      return items;
    }

    final startPage = currentPage - siblingCount;
    final endPage = currentPage + siblingCount;

    final showLeftEllipsis = startPage > boundaryCount + 2;
    final showRightEllipsis = endPage < totalPages - boundaryCount - 1;

    if (!showLeftEllipsis && showRightEllipsis) {
      final leftItemCount = boundaryCount + 2 + 2 * siblingCount;
      for (int i = 1; i <= leftItemCount; i++) {
        items.add(i);
      }
      items.add(null);
      for (int i = totalPages - boundaryCount + 1; i <= totalPages; i++) {
        items.add(i);
      }
    } else if (showLeftEllipsis && !showRightEllipsis) {
      for (int i = 1; i <= boundaryCount; i++) {
        items.add(i);
      }
      items.add(null);
      final rightItemCount = boundaryCount + 2 + 2 * siblingCount;
      for (int i = totalPages - rightItemCount + 1; i <= totalPages; i++) {
        items.add(i);
      }
    } else if (showLeftEllipsis && showRightEllipsis) {
      for (int i = 1; i <= boundaryCount; i++) {
        items.add(i);
      }
      items.add(null);
      for (int i = startPage; i <= endPage; i++) {
        items.add(i);
      }
      items.add(null);
      for (int i = totalPages - boundaryCount + 1; i <= totalPages; i++) {
        items.add(i);
      }
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    if (totalPages == 0) return const SizedBox.shrink();

    final theme = context.refractionTheme;
    final colors = theme.colors;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final gap = style?.gap ?? theme.spacingXs;

    RefractionButtonStyle look(RefractionButtonStyle own) =>
        buttonLook(
          theme,
          [style?.buttonStyle],
          RefractionButtonVariant.outline,
          RefractionButtonSize.defaultSize,
        )?.merge(own) ??
        own;
    final button = look(
      RefractionButtonStyle(
        borderColor: colors.input,
        height: theme.controlHeightMd,
      ),
    );
    final page = look(
      RefractionButtonStyle(
        borderColor: colors.input,
        height: theme.controlHeightMd,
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
      page,
    );

    return Wrap(
      spacing: gap,
      runSpacing: gap,
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (showControls)
          _PaginationButton(
            icon: previousIcon ?? const Icon(Icons.chevron_left),
            label: previousLabel,
            isNext: false,
            style: button,
            onPressed: currentPage > 1
                ? () => onPageChanged?.call(currentPage - 1)
                : null,
          ),
        for (final item in _generatePagination())
          if (item == null)
            _PaginationEllipsis(
              icon: ellipsisIcon,
              color: style?.ellipsisColor ?? colors.mutedForeground,
              size: page.height!,
            )
          else
            _PaginationPage(
              page: item,
              isActive: item == currentPage,
              style: item == currentPage ? current : page,
              onPressed: () {
                if (item != currentPage) onPageChanged?.call(item);
              },
            ),
        if (showControls)
          _PaginationButton(
            icon: nextIcon ?? const Icon(Icons.chevron_right),
            label: nextLabel,
            isNext: true,
            style: button,
            onPressed: currentPage < totalPages
                ? () => onPageChanged?.call(currentPage + 1)
                : null,
          ),
      ],
    );
  }
}

class _PaginationButton extends StatelessWidget {
  final Widget icon;
  final String? label;
  final VoidCallback? onPressed;
  final RefractionButtonStyle style;
  final bool isNext;

  const _PaginationButton({
    required this.icon,
    this.label,
    required this.onPressed,
    required this.style,
    this.isNext = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final label = this.label;
    if (label == null || label.isEmpty) {
      return RefractionButton(
        variant: RefractionButtonVariant.ghost,
        size: RefractionButtonSize.icon,
        style: style,
        semanticLabel: isNext ? 'Next page' : 'Previous page',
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
      variant: RefractionButtonVariant.ghost,
      style: style.merge(RefractionButtonStyle(padding: padding)),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: theme.spacingXs,
        children: [
          if (!isNext) icon,
          Flexible(child: Text(label)),
          if (isNext) icon,
        ],
      ),
    );
  }
}

class _PaginationPage extends StatelessWidget {
  final int page;
  final bool isActive;
  final RefractionButtonStyle style;
  final VoidCallback? onPressed;

  const _PaginationPage({
    required this.page,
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
          child: RefractionButton(
            variant: isActive
                ? RefractionButtonVariant.outline
                : RefractionButtonVariant.ghost,
            style: style,
            semanticLabel: 'Page $page',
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
    );
  }
}

class _PaginationEllipsis extends StatelessWidget {
  final Widget? icon;
  final Color color;
  final double size;

  const _PaginationEllipsis({
    this.icon,
    required this.color,
    required this.size,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'More pages',
    child: SizedBox.square(
      dimension: size,
      child: Center(
        child: IconTheme.merge(
          data: IconThemeData(size: 16, color: color),
          child: DefaultTextStyle.merge(
            style: TextStyle(color: color),
            child: icon ?? const Icon(Icons.more_horiz),
          ),
        ),
      ),
    ),
  );
}
