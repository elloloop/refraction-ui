import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import '../internal/choice_area.dart';
import '../internal/choice_keys.dart';
import '../internal/focus_ring.dart';
import '../internal/inner_corners.dart';
import '../internal/pointer_focus.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of [RefractionTabs], down to the pixel. What a field leaves out
/// comes from the theme's tokens.
class RefractionTabsStyle
    extends RefractionComponentStyle<RefractionTabsStyle> {
  /// The track the tabs lie on.
  final Color? background;

  /// The corners of the track. Those of the tabs follow them.
  final BorderRadius? borderRadius;

  /// The room between the track's edge and the tabs.
  final double? padding;

  /// The room between tabs.
  final double? gap;

  /// The room between the track and the panel.
  final double? contentGap;

  /// The least height of a tab. Text that is scaled up may need more.
  final double? tabHeight;

  /// The room left and right in a tab.
  final double? tabPadding;

  /// The name of a tab.
  final Color? foreground;

  /// The name of the tab under the pointer.
  final Color? hoverForeground;

  /// The fill of the tab under the pointer.
  final Color? hoverBackground;

  /// The name of the chosen tab.
  final Color? selectedForeground;

  /// The fill of the chosen tab.
  final Color? selectedBackground;

  /// The outline of the chosen tab.
  final Color? selectedBorderColor;

  /// The shadows under the chosen tab.
  final List<BoxShadow>? selectedShadow;

  /// The outline's width.
  final double? borderWidth;

  /// The ring around the tab that has the keyboard's focus.
  final Color? focusRingColor;

  /// The names, on top of the theme's. Their color is one of the foregrounds.
  final TextStyle? textStyle;

  /// Creates a style. Everything is optional.
  const RefractionTabsStyle({
    this.background,
    this.borderRadius,
    this.padding,
    this.gap,
    this.contentGap,
    this.tabHeight,
    this.tabPadding,
    this.foreground,
    this.hoverForeground,
    this.hoverBackground,
    this.selectedForeground,
    this.selectedBackground,
    this.selectedBorderColor,
    this.selectedShadow,
    this.borderWidth,
    this.focusRingColor,
    this.textStyle,
  });

  @override
  RefractionTabsStyle merge(RefractionTabsStyle? other) {
    if (other == null) return this;
    return RefractionTabsStyle(
      background: background ?? other.background,
      borderRadius: borderRadius ?? other.borderRadius,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      contentGap: contentGap ?? other.contentGap,
      tabHeight: tabHeight ?? other.tabHeight,
      tabPadding: tabPadding ?? other.tabPadding,
      foreground: foreground ?? other.foreground,
      hoverForeground: hoverForeground ?? other.hoverForeground,
      hoverBackground: hoverBackground ?? other.hoverBackground,
      selectedForeground: selectedForeground ?? other.selectedForeground,
      selectedBackground: selectedBackground ?? other.selectedBackground,
      selectedBorderColor: selectedBorderColor ?? other.selectedBorderColor,
      selectedShadow: selectedShadow ?? other.selectedShadow,
      borderWidth: borderWidth ?? other.borderWidth,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
    );
  }
}

/// A pill-style tab bar with a swappable content panel.
///
/// `RefractionTabs` is the Flutter version of the `RefractionTabs` compound
/// component from the React and Astro Refraction UI packages
/// (a shadcn-equivalent pattern that bundles `Tabs`, `TabsList`,
/// `TabsTrigger` and `TabsContent`). Rather than expose those as separate
/// widgets, this Flutter API takes two parallel lists — [tabs] (the
/// trigger labels) and [children] (the content panels) — and shows the
/// child whose index matches the active tab.
///
/// The two lists must have the same length; this is enforced by an
/// `assert` in the constructor.
///
/// Tab stops at the bar once; the arrow keys, Home and End change the tab. A
/// bar that is too narrow for its tabs scrolls.
///
/// ```dart
/// RefractionTabs(
///   initialIndex: 0,
///   tabs: const ['Account', 'Password', 'Sessions'],
///   children: [
///     // Wired in the same order as `tabs`:
///     AccountForm(),
///     PasswordForm(),
///     SessionList(),
///   ],
/// );
/// ```
///
/// The active tab pill uses [RefractionColors.background] over a
/// [RefractionColors.muted] track, with the inactive labels rendered in
/// [RefractionColors.mutedForeground]. A [RefractionTabsStyle] changes any of
/// it, for one widget or for the whole theme.
class RefractionTabs extends StatefulWidget {
  /// The trigger labels rendered in the tab bar.
  ///
  /// Must have the same length as [children].
  final List<String> tabs;

  /// The content panels, one per entry of [tabs].
  ///
  /// Must have the same length as [tabs]. Only the panel for the active
  /// tab is built.
  final List<Widget> children;

  /// The index of the tab to show when first mounted. Defaults to `0`.
  final int initialIndex;

  /// The look of these tabs, before the theme's own tabs style.
  final RefractionTabsStyle? style;

  /// Creates a tabs widget pairing each entry of [tabs] with the
  /// matching entry of [children].
  const RefractionTabs({
    super.key,
    required this.tabs,
    required this.children,
    this.initialIndex = 0,
    this.style,
  }) : assert(tabs.length == children.length);

  @override
  State<RefractionTabs> createState() => _RefractionTabsState();
}

class _RefractionTabsState extends State<RefractionTabs> {
  late int _currentIndex = widget.initialIndex;
  final _keys = ChoiceKeys();

  @override
  void didUpdateWidget(RefractionTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_currentIndex >= widget.tabs.length) {
      _currentIndex = math.max(0, widget.tabs.length - 1);
    }
  }

  @override
  void dispose() {
    _keys.dispose();
    super.dispose();
  }

  void _select(int index) => setState(() => _currentIndex = index);

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final radius = style?.borderRadius ?? BorderRadius.circular(theme.radiusMd);
    final padding = style?.padding ?? theme.spacingXs;
    _keys.update(count: widget.tabs.length, chosen: _currentIndex);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ChoiceKeyListener(
          onKeyEvent: (_, event) => _keys.onKey(
            event,
            direction: Directionality.of(context),
            onMove: _select,
          ),
          child: PointerFocus(
            builder: (context, pressed) => Container(
              padding: EdgeInsets.all(padding),
              // What scrolls is cut at the round corners too.
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: style?.background ?? theme.colors.muted,
                borderRadius: radius,
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                child: Semantics(
                  container: true,
                  explicitChildNodes: true,
                  role: SemanticsRole.tabBar,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: style?.gap ?? theme.spacingXs,
                    children: [
                      for (final (index, label) in widget.tabs.indexed)
                        MergeSemantics(
                          child: Semantics(
                            role: SemanticsRole.tab,
                            selected: index == _currentIndex,
                            label: label,
                            child: ChoiceArea(
                              focusNode: _keys[index],
                              onPressed: () => _select(index),
                              builder: (context, hovered, focused) => _Tab(
                                label: label,
                                selected: index == _currentIndex,
                                hovered: hovered,
                                focused: focused && !pressed,
                                radius: innerCorners(radius, padding),
                                style: style,
                              ),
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
        SizedBox(height: style?.contentGap ?? theme.spacingLg),
        Semantics(
          container: true,
          role: SemanticsRole.tabPanel,
          child: widget.children[_currentIndex],
        ),
      ],
    );
  }
}

/// How one tab looks.
class _Tab extends StatelessWidget {
  final String label;
  final bool selected;
  final bool hovered;
  final bool focused;
  final BorderRadius radius;
  final RefractionTabsStyle? style;

  const _Tab({
    required this.label,
    required this.selected,
    required this.hovered,
    required this.focused,
    required this.radius,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final borderWidth = style?.borderWidth ?? theme.borderWidth;
    final foreground = selected
        ? style?.selectedForeground ?? colors.foreground
        : hovered
        ? style?.hoverForeground ?? colors.foreground
        : style?.foreground ?? colors.mutedForeground;
    final hoverFill =
        style?.hoverBackground ?? colors.background.withValues(alpha: 0.5);
    final outline = style?.selectedBorderColor ?? colors.border;

    return AnimatedContainer(
      duration: motionOf(context),
      curve: theme.motionCurve,
      constraints: BoxConstraints(
        minHeight: style?.tabHeight ?? theme.controlHeightSm,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: math.max(
          0,
          (style?.tabPadding ?? theme.spacingMd) - borderWidth,
        ),
      ),
      decoration: BoxDecoration(
        color: selected
            ? style?.selectedBackground ?? colors.background
            : hovered
            ? hoverFill
            : hoverFill.withValues(alpha: 0),
        borderRadius: radius,
        // Every tab has the outline, so none moves when it is chosen. Without
        // a width it would still be drawn, as thin as the screen can.
        border: borderWidth > 0
            ? Border.all(
                color: selected ? outline : outline.withValues(alpha: 0),
                width: borderWidth,
              )
            : null,
        boxShadow: selected ? style?.selectedShadow ?? theme.elevationSm : null,
      ),
      foregroundDecoration: focusRing(
        shown: focused,
        color: style?.focusRingColor ?? colors.ring,
        width: theme.focusRingWidth,
        borderRadius: radius,
        // On the tab's own edge: the next one is right beside it.
        gap: -theme.focusRingWidth,
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        // The tab has said it already.
        child: ExcludeSemantics(
          child: Text(
            label,
            maxLines: 1,
            style: type.body
                .copyWith(fontWeight: type.label.fontWeight)
                .merge(style?.textStyle)
                .copyWith(color: foreground),
          ),
        ),
      ),
    );
  }
}
