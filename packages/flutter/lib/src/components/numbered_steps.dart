import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../internal/selectable_words.dart';
import '../internal/card_surface.dart';
import '../internal/code_text.dart';
import '../internal/even_grid.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// Data structure representing a single step in the [RefractionNumberedSteps].
class RefractionNumberedStepItem {
  /// Step title displayed prominently below the ordinal badge.
  final Widget title;

  /// Step body copy displayed below the title.
  final Widget body;

  /// Creates a [RefractionNumberedStepItem].
  const RefractionNumberedStepItem({required this.title, required this.body});
}

/// The look of a [RefractionNumberedSteps], down to the pixel. What a field
/// leaves out comes from the theme's tokens.
class RefractionNumberedStepsStyle
    extends RefractionComponentStyle<RefractionNumberedStepsStyle> {
  /// The fill of a card.
  final Color? background;

  /// The outline of a card.
  final Color? borderColor;

  /// The outline's width of a card. `0` draws none.
  final double? borderWidth;

  /// The corners of a card.
  final BorderRadius? borderRadius;

  /// The shadows under a card.
  final List<BoxShadow>? shadow;

  /// The room inside a card.
  final EdgeInsetsGeometry? padding;

  /// The room between two cards. Defaults to 20.
  final double? gap;

  /// The least width of a card. With less there are fewer columns.
  final double? minCardWidth;

  /// The number of a step.
  final Color? ordinalColor;

  /// The numbers, on top of the theme's body text in its font for code. Their
  /// color is [ordinalColor].
  final TextStyle? ordinalStyle;

  /// The title of a step.
  final Color? titleColor;

  /// The titles, on top of the theme's body text. Their color is [titleColor].
  final TextStyle? titleStyle;

  /// The body of a step.
  final Color? bodyColor;

  /// The bodies, on top of the theme's body text. Their color is [bodyColor].
  final TextStyle? bodyStyle;

  /// Creates a style. Everything is optional.
  const RefractionNumberedStepsStyle({
    this.background,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.padding,
    this.gap,
    this.minCardWidth,
    this.ordinalColor,
    this.ordinalStyle,
    this.titleColor,
    this.titleStyle,
    this.bodyColor,
    this.bodyStyle,
  });

  @override
  RefractionNumberedStepsStyle merge(RefractionNumberedStepsStyle? other) {
    if (other == null) return this;
    return RefractionNumberedStepsStyle(
      background: background ?? other.background,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      minCardWidth: minCardWidth ?? other.minCardWidth,
      ordinalColor: ordinalColor ?? other.ordinalColor,
      ordinalStyle: other.ordinalStyle?.merge(ordinalStyle) ?? ordinalStyle,
      titleColor: titleColor ?? other.titleColor,
      titleStyle: other.titleStyle?.merge(titleStyle) ?? titleStyle,
      bodyColor: bodyColor ?? other.bodyColor,
      bodyStyle: other.bodyStyle?.merge(bodyStyle) ?? bodyStyle,
    );
  }
}

/// RefractionNumberedSteps — a static how-it-works step grid.
///
/// Renders a responsive grid of step cards, each with a zero-padded ordinal badge
/// (01, 02…), a title, and body copy.
///
/// Mirrors the react-numbered-steps / astro-numbered-steps equivalents.
class RefractionNumberedSteps extends StatelessWidget {
  /// The step items to display.
  final List<RefractionNumberedStepItem> items;

  /// Number of columns. Defaults to auto calculation clamped between 2 and 5.
  /// There are fewer where the cards would get too narrow, and then as many as
  /// fill the rows best: four steps become two and two, not three and one.
  final int? columns;

  /// The room between two cards, before that of [style].
  @Deprecated('Use RefractionNumberedStepsStyle.gap')
  final double? gap;

  /// The level the titles have as headings, from 1 to 6, so that a screen
  /// reader can go from one to the next. Without one they are no headings.
  final int? headingLevel;

  /// What a screen reader calls the list of steps.
  final String? semanticLabel;

  /// The look of these steps, before the theme's own numbered steps style.
  final RefractionNumberedStepsStyle? style;

  /// Creates a [RefractionNumberedSteps].
  const RefractionNumberedSteps({
    super.key,
    required this.items,
    this.columns,
    @Deprecated('Use RefractionNumberedStepsStyle.gap') this.gap,
    this.headingLevel,
    this.semanticLabel,
    this.style,
  }) : assert(
         headingLevel == null || (headingLevel >= 1 && headingLevel <= 6),
         'headingLevel must be from 1 to 6',
       );

  /// The number of columns to go down to where [columns] do not fit: the one
  /// that leaves the fewest places empty, and of two such the larger.
  static int _fewerColumns(int count, int columns) {
    int empty(int cols) => (cols - count % cols) % cols;
    var best = math.max(1, columns - 1);
    for (var cols = best - 1; cols >= 2; cols--) {
      if (empty(cols) < empty(best)) best = cols;
    }
    return best;
  }

  @override
  Widget build(BuildContext context) => SelectableWords(child: _steps(context));

  Widget _steps(BuildContext context) {
    final style = RefractionComponentStyle.resolve(context, this.style);
    final wanted = columns ?? items.length.clamp(2, 5);
    // ignore: deprecated_member_use_from_same_package
    final gap = this.gap ?? style?.gap ?? 20;
    final minWidth = style?.minCardWidth ?? 192;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.list,
      label: semanticLabel,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final fit = columnsThatFit(
            constraints.maxWidth,
            columns: wanted,
            minWidth: minWidth,
            gap: gap,
          );
          return EvenGrid(
            columns: fit == wanted
                ? wanted
                : math.min(fit, _fewerColumns(items.length, wanted)),
            minWidth: minWidth,
            columnGap: gap,
            rowGap: gap,
            children: [
              for (var index = 0; index < items.length; index++)
                _card(context, index, style),
            ],
          );
        },
      ),
    );
  }

  Widget _card(
    BuildContext context,
    int index,
    RefractionNumberedStepsStyle? style,
  ) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final type = data.resolvedTypography;
    // As much room above the first line as below the last one.
    final body = type.body.copyWith(
      leadingDistribution: TextLeadingDistribution.even,
    );
    final ordinal = (index + 1).toString().padLeft(2, '0');
    final item = items[index];

    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.listItem,
      child: Container(
        padding: style?.padding ?? EdgeInsets.all(data.cardPadding / 1.2),
        decoration: cardSurface(
          data,
          background: style?.background,
          borderColor: style?.borderColor,
          borderWidth: style?.borderWidth,
          borderRadius: style?.borderRadius,
          shadow: style?.shadow ?? const [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              ordinal,
              style: codeText(data, body)
                  .copyWith(
                    height: 20 / body.fontSize!,
                    fontWeight: type.label.fontWeight,
                  )
                  .merge(style?.ordinalStyle)
                  .copyWith(color: style?.ordinalColor ?? colors.primaryText),
            ),
            SizedBox(height: data.spacingMd),
            DefaultTextStyle(
              style: body
                  .copyWith(height: 1.375, fontWeight: FontWeight.w600)
                  .merge(style?.titleStyle)
                  .copyWith(color: style?.titleColor ?? colors.cardForeground),
              child: headingLevel == null
                  ? item.title
                  : Semantics(
                      header: true,
                      headingLevel: headingLevel,
                      child: item.title,
                    ),
            ),
            SizedBox(height: data.spacingXs),
            DefaultTextStyle(
              style: body
                  .merge(style?.bodyStyle)
                  .copyWith(color: style?.bodyColor ?? colors.mutedForeground),
              child: item.body,
            ),
          ],
        ),
      ),
    );
  }
}
