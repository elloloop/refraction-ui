import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../internal/focus_ring.dart';
import '../internal/pressable.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of a [RefractionAccordion], down to the pixel. What a field leaves
/// out comes from the theme's tokens.
class RefractionAccordionStyle
    extends RefractionComponentStyle<RefractionAccordionStyle> {
  /// The room between items.
  final double? gap;

  /// The line between items.
  final Color? borderColor;

  /// The width of that line. Zero leaves it out.
  final double? borderWidth;

  /// The fill of an item.
  final Color? itemBackground;

  /// The corners of an item.
  final BorderRadius? itemBorderRadius;

  /// The ring around the title that has the keyboard's focus.
  final Color? focusRingColor;

  /// The fill of a title under the pointer.
  final Color? hoverBackground;

  /// The corners of a title, seen on its fill and its focus ring.
  final BorderRadius? titleBorderRadius;

  /// The room around a title. Its left and right also hold for the content.
  final EdgeInsets? titlePadding;

  /// The room between a title and its chevron.
  final double? titleGap;

  /// The titles, on top of the theme's text.
  final TextStyle? titleTextStyle;

  /// The chevron.
  final Color? chevronColor;

  /// The chevron of a title under the pointer.
  final Color? hoverChevronColor;

  /// The size of the chevron.
  final double? chevronSize;

  /// The content, on top of the theme's text.
  final TextStyle? contentTextStyle;

  /// The room below the content.
  final double? contentPadding;

  /// Creates a style. Everything is optional.
  const RefractionAccordionStyle({
    this.gap,
    this.borderColor,
    this.borderWidth,
    this.itemBackground,
    this.itemBorderRadius,
    this.focusRingColor,
    this.hoverBackground,
    this.titleBorderRadius,
    this.titlePadding,
    this.titleGap,
    this.titleTextStyle,
    this.chevronColor,
    this.hoverChevronColor,
    this.chevronSize,
    this.contentTextStyle,
    this.contentPadding,
  });

  @override
  RefractionAccordionStyle merge(RefractionAccordionStyle? other) {
    if (other == null) return this;
    return RefractionAccordionStyle(
      gap: gap ?? other.gap,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      itemBackground: itemBackground ?? other.itemBackground,
      itemBorderRadius: itemBorderRadius ?? other.itemBorderRadius,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      hoverBackground: hoverBackground ?? other.hoverBackground,
      titleBorderRadius: titleBorderRadius ?? other.titleBorderRadius,
      titlePadding: titlePadding ?? other.titlePadding,
      titleGap: titleGap ?? other.titleGap,
      titleTextStyle:
          other.titleTextStyle?.merge(titleTextStyle) ?? titleTextStyle,
      chevronColor: chevronColor ?? other.chevronColor,
      hoverChevronColor: hoverChevronColor ?? other.hoverChevronColor,
      chevronSize: chevronSize ?? other.chevronSize,
      contentTextStyle:
          other.contentTextStyle?.merge(contentTextStyle) ?? contentTextStyle,
      contentPadding: contentPadding ?? other.contentPadding,
    );
  }
}

/// A vertically stacked set of expandable sections.
///
/// Each section is provided as a [RefractionAccordionItem] and toggles open
/// or closed when its header is tapped. By default only one item can be open
/// at a time; set [allowMultiple] to `true` to allow several open simultaneously.
///
/// Mirrors the `Accordion` primitive from the React and Astro
/// Refraction UI packages (which wrap shadcn-ui's `Accordion`).
///
/// ```dart
/// RefractionAccordion(
///   allowMultiple: false,
///   children: const [
///     RefractionAccordionItem(
///       title: Text('Is it accessible?'),
///       content: Text('Yes. It uses keyboard focus and ARIA labels.'),
///     ),
///     RefractionAccordionItem(
///       title: Text('Is it themeable?'),
///       content: Text('Yes. It reads tokens from RefractionTheme.'),
///     ),
///   ],
/// )
/// ```
///
/// Visual styling — borders, text and chevron color — comes from
/// [RefractionTheme.of] tokens such as [RefractionColors.border] and
/// [RefractionColors.mutedForeground]. A [RefractionAccordionStyle] changes any
/// of it, for one accordion or for the whole theme.
class RefractionAccordion extends StatefulWidget {
  /// The collapsible sections to display in order.
  final List<RefractionAccordionItem> children;

  /// Whether multiple items may be expanded at once.
  ///
  /// When `false` (the default), opening one item collapses any other open
  /// item. When `true`, items expand and collapse independently.
  final bool allowMultiple;

  /// The look of this one accordion, before the theme's own accordion style.
  final RefractionAccordionStyle? style;

  /// Creates a [RefractionAccordion].
  ///
  /// [children] is required and provides each collapsible section.
  const RefractionAccordion({
    super.key,
    required this.children,
    this.allowMultiple = false,
    this.style,
  });

  @override
  State<RefractionAccordion> createState() => _RefractionAccordionState();
}

class _RefractionAccordionState extends State<RefractionAccordion> {
  final Set<int> _openIndexes = {};

  @override
  void initState() {
    super.initState();
    for (final (index, item) in widget.children.indexed) {
      if (!item.defaultOpen) continue;
      _openIndexes.add(index);
      if (!widget.allowMultiple) break;
    }
  }

  void _toggle(int index) {
    setState(() {
      if (_openIndexes.contains(index)) {
        _openIndexes.remove(index);
      } else {
        if (!widget.allowMultiple) {
          _openIndexes.clear();
        }
        _openIndexes.add(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final style = RefractionComponentStyle.resolve(context, widget.style);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: style?.gap ?? 0,
      children: List.generate(widget.children.length, (index) {
        final item = widget.children[index];
        final isOpen = _openIndexes.contains(index);

        return _AccordionItemView(
          item: item,
          isOpen: isOpen,
          onToggle: () => _toggle(index),
          isLast: index == widget.children.length - 1,
          style: style,
        );
      }),
    );
  }
}

/// A single collapsible section displayed inside a [RefractionAccordion].
///
/// Holds the [title] shown in the always-visible header row and the [content]
/// revealed when the section is expanded.
class RefractionAccordionItem {
  /// The widget rendered in the header row, typically a [Text] label.
  final Widget title;

  /// The widget rendered in the expanded body of the item.
  final Widget content;

  /// Whether the item is open at the start. Of several, only the first is
  /// where [RefractionAccordion.allowMultiple] is `false`.
  final bool defaultOpen;

  /// Creates a [RefractionAccordionItem] with the supplied [title] and [content].
  const RefractionAccordionItem({
    required this.title,
    required this.content,
    this.defaultOpen = false,
  });
}

class _AccordionItemView extends StatelessWidget {
  final RefractionAccordionItem item;
  final bool isOpen;
  final VoidCallback onToggle;
  final bool isLast;
  final RefractionAccordionStyle? style;

  const _AccordionItemView({
    required this.item,
    required this.isOpen,
    required this.onToggle,
    required this.isLast,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final duration = motionOf(context);
    final borderWidth = style?.borderWidth ?? math.max(1, theme.borderWidth);
    final titlePadding =
        style?.titlePadding ?? EdgeInsets.symmetric(vertical: theme.spacingLg);
    final titleRadius =
        style?.titleBorderRadius ?? BorderRadius.circular(theme.radiusSm);

    return Container(
      decoration: BoxDecoration(
        color: style?.itemBackground,
        border: isLast || borderWidth <= 0
            ? null
            : Border(
                bottom: BorderSide(
                  color: style?.borderColor ?? colors.border,
                  width: borderWidth,
                ),
              ),
        borderRadius: style?.itemBorderRadius,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Pressable(
            onPressed: onToggle,
            builder: (context, hovered, focused) => Semantics(
              expanded: isOpen,
              child: Container(
                padding: titlePadding,
                decoration: BoxDecoration(
                  color: hovered ? style?.hoverBackground : null,
                  borderRadius: titleRadius,
                ),
                foregroundDecoration: focusRing(
                  shown: focused,
                  color: style?.focusRingColor ?? colors.ring,
                  width: theme.focusRingWidth,
                  borderRadius: titleRadius,
                ),
                child: Row(
                  spacing: style?.titleGap ?? theme.spacingMd,
                  children: [
                    Expanded(
                      child: DefaultTextStyle.merge(
                        style: type.body
                            .copyWith(
                              fontWeight: type.label.fontWeight,
                              height: 1.4,
                              color: colors.foreground,
                            )
                            .merge(style?.titleTextStyle),
                        child: item.title,
                      ),
                    ),
                    AnimatedRotation(
                      turns: isOpen ? 0.5 : 0,
                      duration: duration,
                      curve: theme.motionCurve,
                      child: Icon(
                        Icons.keyboard_arrow_down,
                        color: hovered
                            ? style?.hoverChevronColor ?? colors.foreground
                            : style?.chevronColor ?? colors.mutedForeground,
                        size: style?.chevronSize ?? 20,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity, height: 0),
            secondChild: Padding(
              padding: EdgeInsets.only(
                left: titlePadding.left,
                right: titlePadding.right,
                bottom: style?.contentPadding ?? theme.spacingLg,
              ),
              child: DefaultTextStyle.merge(
                style: type.body
                    .copyWith(color: colors.mutedForeground)
                    .merge(style?.contentTextStyle),
                child: item.content,
              ),
            ),
            crossFadeState: isOpen
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: duration,
            sizeCurve: theme.motionCurve,
          ),
        ],
      ),
    );
  }
}
