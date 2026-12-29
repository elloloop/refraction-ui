import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../internal/focus_ring.dart';
import '../internal/heading_button.dart';
import '../internal/pressable.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../internal/line_icons.dart';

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

  /// How long an item takes to open or close.
  final Duration? duration;

  /// The opacity of the title of an item that is not enabled.
  final double? disabledOpacity;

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
    this.duration,
    this.disabledOpacity,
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
      duration: duration ?? other.duration,
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
    );
  }
}

/// A vertically stacked set of expandable sections.
///
/// Each section is provided as a [RefractionAccordionItem] and toggles open
/// or closed when its header is tapped. By default only one item can be open
/// at a time; set [allowMultiple] to `true` to allow several open simultaneously.
///
/// Give [initialValue] the items that are open at the start. To decide yourself
/// which are open, give [value] and change it in [onChanged].
///
/// ```dart
/// RefractionAccordion(
///   initialValue: const ['cancel'],
///   children: const [
///     RefractionAccordionItem(
///       value: 'cancel',
///       title: Text('Can I cancel at any time?'),
///       content: Text('Yes. Nothing is charged after that.'),
///     ),
///     RefractionAccordionItem(
///       value: 'data',
///       title: Text('Where is my data kept?'),
///       content: Text('In the region you choose for the workspace.'),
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

  /// Whether the open item can be closed again. With `false`, one item stays
  /// open until another is. Without a meaning where [allowMultiple] is `true`.
  final bool collapsible;

  /// The open items, by their [RefractionAccordionItem.value], when your own
  /// state decides. Of several, only the first is open where [allowMultiple] is
  /// `false`.
  final List<String>? value;

  /// The items open at the start, by their [RefractionAccordionItem.value].
  final List<String>? initialValue;

  /// Called with the open items after each change.
  final ValueChanged<List<String>>? onChanged;

  /// The level of the titles as headings for a screen reader, from 1 to 6.
  final int headingLevel;

  /// The look of this one accordion, before the theme's own accordion style.
  final RefractionAccordionStyle? style;

  /// Creates a [RefractionAccordion].
  ///
  /// [children] is required and provides each collapsible section.
  const RefractionAccordion({
    super.key,
    required this.children,
    this.allowMultiple = false,
    this.collapsible = true,
    this.value,
    this.initialValue,
    this.onChanged,
    this.headingLevel = 3,
    this.style,
  }) : assert(
         headingLevel >= 1 && headingLevel <= 6,
         'headingLevel must be from 1 to 6',
       );

  @override
  State<RefractionAccordion> createState() => _RefractionAccordionState();
}

class _RefractionAccordionState extends State<RefractionAccordion> {
  late List<String> _own;

  /// The names of the items that are open now.
  List<String> get _open {
    final open = widget.value ?? _own;
    return widget.allowMultiple ? open : open.take(1).toList();
  }

  @override
  void initState() {
    super.initState();
    _own = widget.initialValue ?? const [];
  }

  String _nameOf(int index, RefractionAccordionItem item) =>
      item.value ?? '$index';

  void _toggle(String name) {
    final open = _open;
    final closes = open.contains(name);
    if (closes && !widget.allowMultiple && !widget.collapsible) return;
    final next = closes
        ? [...open.where((other) => other != name)]
        : [if (widget.allowMultiple) ...open, name];
    if (widget.value == null) setState(() => _own = next);
    widget.onChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final open = _open;
    // How often a name has come, so that two items of one name stay two.
    final seen = <String, int>{};
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: style?.gap ?? 0,
      children: List.generate(widget.children.length, (index) {
        final item = widget.children[index];
        final name = _nameOf(index, item);

        return _AccordionItemView(
          key: ValueKey((
            name,
            seen.update(name, (n) => n + 1, ifAbsent: () => 0),
          )),
          item: item,
          isOpen: open.contains(name),
          onToggle: () => _toggle(name),
          isLast: index == widget.children.length - 1,
          headingLevel: widget.headingLevel,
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
  /// Names the item in [RefractionAccordion.value],
  /// [RefractionAccordion.initialValue] and [RefractionAccordion.onChanged].
  /// Without one its name is its place in the list, from `'0'`.
  final String? value;

  /// The widget rendered in the header row, typically a [Text] label.
  final Widget title;

  /// The widget rendered in the expanded body of the item.
  final Widget content;

  /// Whether the item can be opened and closed. One that cannot keeps its place
  /// in the list.
  final bool enabled;

  /// Creates a [RefractionAccordionItem] with the supplied [title] and [content].
  const RefractionAccordionItem({
    this.value,
    required this.title,
    required this.content,
    this.enabled = true,
  });
}

class _AccordionItemView extends StatefulWidget {
  final RefractionAccordionItem item;
  final bool isOpen;
  final VoidCallback onToggle;
  final bool isLast;
  final int headingLevel;
  final RefractionAccordionStyle? style;

  const _AccordionItemView({
    super.key,
    required this.item,
    required this.isOpen,
    required this.onToggle,
    required this.isLast,
    required this.headingLevel,
    required this.style,
  });

  @override
  State<_AccordionItemView> createState() => _AccordionItemViewState();
}

class _AccordionItemViewState extends State<_AccordionItemView> {
  /// Names the content to a screen reader, for the title that opens it.
  late final String _contentId =
      'refraction-accordion-${identityHashCode(this)}';

  /// The words of the title, where it is a text, to name its content by.
  static String? _words(Widget title) =>
      title is Text ? title.data ?? title.textSpan?.toPlainText() : null;

  @override
  Widget build(BuildContext context) {
    final _AccordionItemView(
      :item,
      :isOpen,
      :onToggle,
      :isLast,
      :headingLevel,
      :style,
    ) = widget;
    final words = _words(item.title);
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final duration = motionOf(context, style?.duration);
    final borderWidth = style?.borderWidth ?? theme.lineWidth;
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
          HeadingButton(
            level: headingLevel,
            child: Pressable(
              onPressed: item.enabled ? onToggle : null,
              builder: (context, hovered, focused) => Semantics(
                expanded: isOpen,
                controlsNodes: isOpen ? {_contentId} : null,
                child: Opacity(
                  opacity: item.enabled
                      ? 1
                      : style?.disabledOpacity ?? theme.disabledOpacity,
                  child: AnimatedContainer(
                    duration: duration,
                    curve: theme.motionCurve,
                    padding: titlePadding,
                    decoration: BoxDecoration(
                      color: hovered
                          ? style?.hoverBackground
                          : style?.hoverBackground?.withValues(alpha: 0),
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
                                  height: 1.375,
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
                          child: TweenAnimationBuilder<Color?>(
                            tween: ColorTween(
                              end: hovered
                                  ? style?.hoverChevronColor ??
                                        colors.foreground
                                  : style?.chevronColor ??
                                        colors.mutedForeground,
                            ),
                            duration: duration,
                            curve: theme.motionCurve,
                            builder: (context, color, _) => RefractionIcon(
                              RefractionIcons.chevronDown,
                              color: color,
                              size: style?.chevronSize ?? 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity, height: 0),
            secondChild: Semantics(
              identifier: _contentId,
              container: true,
              explicitChildNodes: true,
              // A region that its question names, which only words can do.
              role: isOpen && words != null ? SemanticsRole.region : null,
              label: isOpen ? words : null,
              child: Padding(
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
