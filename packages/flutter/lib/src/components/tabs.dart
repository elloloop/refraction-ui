import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../internal/choice_area.dart';
import '../internal/choice_keys.dart';
import '../internal/focus_ring.dart';
import '../internal/inner_corners.dart';
import '../internal/pointer_focus.dart';
import '../internal/raised_fill.dart';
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

  /// The shadows of the track. None unless given.
  final List<BoxShadow>? shadow;

  /// The room between the track's edge and the tabs.
  final double? padding;

  /// That room above and below the tabs only. [padding] when left out.
  final double? verticalPadding;

  /// The room between tabs.
  final double? gap;

  /// The room between the track and the panel.
  final double? contentGap;

  /// The least height of a tab. Text that is scaled up may need more.
  final double? tabHeight;

  /// The room left and right in a tab.
  final double? tabPadding;

  /// The corners of a tab. Left out, they share a middle with the track's.
  final BorderRadius? tabBorderRadius;

  /// The room between the icon of a tab and its name.
  final double? iconGap;

  /// The name of a tab.
  final Color? foreground;

  /// The name of the tab under the pointer.
  final Color? hoverForeground;

  /// The fill of the tab under the pointer. Left out, half as light as the
  /// chosen one.
  final Color? hoverBackground;

  /// The name of the chosen tab.
  final Color? selectedForeground;

  /// The fill of the chosen tab. Left out, the page in a light theme and a
  /// lighter track in a dark one, so that it stands out in both.
  final Color? selectedBackground;

  /// The outline of the chosen tab.
  final Color? selectedBorderColor;

  /// The shadows under the chosen tab.
  final List<BoxShadow>? selectedShadow;

  /// The outline's width.
  final double? borderWidth;

  /// The ring around the tab that has the keyboard's focus.
  final Color? focusRingColor;

  /// How much of a disabled tab shows, from 0 to 1.
  final double? disabledOpacity;

  /// How long a change of colour takes.
  final Duration? duration;

  /// The names, on top of the theme's. Their color is one of the foregrounds.
  final TextStyle? textStyle;

  /// Creates a style. Everything is optional.
  const RefractionTabsStyle({
    this.background,
    this.borderRadius,
    this.shadow,
    this.padding,
    this.verticalPadding,
    this.gap,
    this.contentGap,
    this.tabHeight,
    this.tabPadding,
    this.tabBorderRadius,
    this.iconGap,
    this.foreground,
    this.hoverForeground,
    this.hoverBackground,
    this.selectedForeground,
    this.selectedBackground,
    this.selectedBorderColor,
    this.selectedShadow,
    this.borderWidth,
    this.focusRingColor,
    this.disabledOpacity,
    this.duration,
    this.textStyle,
  });

  @override
  RefractionTabsStyle merge(RefractionTabsStyle? other) {
    if (other == null) return this;
    return RefractionTabsStyle(
      background: background ?? other.background,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      verticalPadding: verticalPadding ?? other.verticalPadding,
      gap: gap ?? other.gap,
      contentGap: contentGap ?? other.contentGap,
      tabHeight: tabHeight ?? other.tabHeight,
      tabPadding: tabPadding ?? other.tabPadding,
      tabBorderRadius: tabBorderRadius ?? other.tabBorderRadius,
      iconGap: iconGap ?? other.iconGap,
      foreground: foreground ?? other.foreground,
      hoverForeground: hoverForeground ?? other.hoverForeground,
      hoverBackground: hoverBackground ?? other.hoverBackground,
      selectedForeground: selectedForeground ?? other.selectedForeground,
      selectedBackground: selectedBackground ?? other.selectedBackground,
      selectedBorderColor: selectedBorderColor ?? other.selectedBorderColor,
      selectedShadow: selectedShadow ?? other.selectedShadow,
      borderWidth: borderWidth ?? other.borderWidth,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
      duration: duration ?? other.duration,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
    );
  }
}

/// One tab of [RefractionTabs.items], with the panel that it opens.
class RefractionTabItem {
  /// The name of the tab.
  final String label;

  /// An icon in front of the name, 16 high unless it has a size of its own.
  final Widget? icon;

  /// Whether the tab can be chosen. The arrow keys pass over one that cannot.
  final bool enabled;

  /// The panel of the tab. Only that of the chosen tab is built.
  final Widget child;

  /// Creates a tab.
  const RefractionTabItem({
    required this.label,
    required this.child,
    this.icon,
    this.enabled = true,
  });
}

/// A pill-style tab bar with a swappable content panel.
///
/// `RefractionTabs` is the Flutter version of the `Tabs` parts of the React and
/// Astro Refraction UI packages (`Tabs`, `TabsList`, `TabsTrigger` and
/// `TabsContent`). It takes two parallel lists, [tabs] with the names and
/// [children] with the panels, or with [RefractionTabs.items] one list whose
/// tabs can have an icon or be disabled.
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
/// It remembers the chosen tab itself. To hold it yourself, give
/// [selectedIndex] and change it in [onChanged].
///
/// The chosen tab is lighter than its [RefractionColors.muted] track, in a
/// light theme as in a dark one, and the other names are in
/// [RefractionColors.mutedForeground]. A [RefractionTabsStyle] changes any of
/// it, for one widget or for the whole theme.
class RefractionTabs extends StatefulWidget {
  /// The names of the tabs.
  ///
  /// Must have the same length as [children]. Empty with
  /// [RefractionTabs.items].
  final List<String> tabs;

  /// The content panels, one per entry of [tabs].
  ///
  /// Must have the same length as [tabs]. Only the panel for the active
  /// tab is built.
  final List<Widget> children;

  /// The tabs with their panels, where [RefractionTabs.items] made this.
  final List<RefractionTabItem>? items;

  /// The index of the tab to show when first mounted. Defaults to `0`.
  final int initialIndex;

  /// The index of the chosen tab, when you hold it yourself.
  final int? selectedIndex;

  /// Called with the index of the tab that was chosen.
  final ValueChanged<int>? onChanged;

  /// Whether the tabs stand side by side over the panel, or under each other
  /// at its start. A vertical list needs a width to share with its panel.
  final Axis orientation;

  /// The look of these tabs, before the theme's own tabs style.
  final RefractionTabsStyle? style;

  /// Creates a tabs widget pairing each entry of [tabs] with the
  /// matching entry of [children].
  const RefractionTabs({
    super.key,
    required this.tabs,
    required this.children,
    this.initialIndex = 0,
    this.selectedIndex,
    this.onChanged,
    this.orientation = Axis.horizontal,
    this.style,
  }) : items = null,
       assert(tabs.length == children.length);

  /// Creates tabs that can have an icon or be disabled.
  const RefractionTabs.items({
    super.key,
    required List<RefractionTabItem> this.items,
    this.initialIndex = 0,
    this.selectedIndex,
    this.onChanged,
    this.orientation = Axis.horizontal,
    this.style,
  }) : tabs = const [],
       children = const [];

  @override
  State<RefractionTabs> createState() => _RefractionTabsState();
}

class _RefractionTabsState extends State<RefractionTabs> {
  late int _ownIndex = widget.initialIndex;
  final _keys = ChoiceKeys();

  List<RefractionTabItem> get _items =>
      widget.items ??
      [
        for (final (index, label) in widget.tabs.indexed)
          RefractionTabItem(label: label, child: widget.children[index]),
      ];

  @override
  void dispose() {
    _keys.dispose();
    super.dispose();
  }

  void _select(int index) {
    if (widget.selectedIndex == null) setState(() => _ownIndex = index);
    widget.onChanged?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final items = _items;
    final vertical = widget.orientation == Axis.vertical;
    final contentGap = style?.contentGap ?? theme.spacingLg;
    // The open tab may be gone since the last build.
    final last = math.max(0, items.length - 1);
    _ownIndex = _ownIndex.clamp(0, last);
    final chosen = (widget.selectedIndex ?? _ownIndex).clamp(0, last);
    _keys.update(
      count: items.length,
      chosen: items.isEmpty ? -1 : chosen,
      enabled: (index) => items[index].enabled,
    );

    final track = ChoiceKeyListener(
      onKeyEvent: (_, event) => _isAcross(event.logicalKey)
          // The keys that do not go along the tabs still scroll the page.
          ? KeyEventResult.ignored
          : _keys.onKey(
              event,
              direction: Directionality.of(context),
              onMove: _select,
            ),
      child: PointerFocus(
        builder: (context, pressed) =>
            _buildTrack(context, items, chosen, style, pressed: pressed),
      ),
    );
    final panel = Semantics(
      container: true,
      role: SemanticsRole.tabPanel,
      child: items.isEmpty ? null : items[chosen].child,
    );

    return vertical
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: contentGap,
            children: [
              track,
              Expanded(child: panel),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: contentGap,
            children: [track, panel],
          );
  }

  bool _isAcross(LogicalKeyboardKey key) => switch (widget.orientation) {
    Axis.horizontal =>
      key == LogicalKeyboardKey.arrowUp || key == LogicalKeyboardKey.arrowDown,
    Axis.vertical =>
      key == LogicalKeyboardKey.arrowLeft ||
          key == LogicalKeyboardKey.arrowRight,
  };

  Widget _buildTrack(
    BuildContext context,
    List<RefractionTabItem> items,
    int chosen,
    RefractionTabsStyle? style, {
    required bool pressed,
  }) {
    final theme = context.refractionTheme;
    final vertical = widget.orientation == Axis.vertical;
    final radius = style?.borderRadius ?? BorderRadius.circular(theme.radiusMd);
    final padding = style?.padding ?? theme.spacingXs;
    final gap = style?.gap ?? theme.spacingXs;
    final tabs = [
      for (final (index, item) in items.indexed)
        MergeSemantics(
          child: Semantics(
            role: SemanticsRole.tab,
            selected: index == chosen,
            enabled: item.enabled ? null : false,
            label: item.label,
            child: ChoiceArea(
              focusNode: _keys[index],
              disabled: !item.enabled,
              onPressed: () => _select(index),
              builder: (context, hovered, focused) => _Tab(
                item: item,
                selected: index == chosen,
                hovered: hovered,
                focused: focused && !pressed,
                stretched: vertical,
                radius: style?.tabBorderRadius ?? innerCorners(radius, padding),
                style: style,
              ),
            ),
          ),
        ),
    ];
    final bar = Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.tabBar,
      child: vertical
          // As wide as the longest name, and every tab as wide as that.
          ? IntrinsicWidth(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: gap,
                children: tabs,
              ),
            )
          : Row(mainAxisSize: MainAxisSize.min, spacing: gap, children: tabs),
    );
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: padding,
        vertical: style?.verticalPadding ?? padding,
      ),
      // What scrolls is cut at the round corners too.
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: style?.background ?? theme.colors.muted,
        borderRadius: radius,
        boxShadow: style?.shadow,
      ),
      child: vertical
          ? bar
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              child: bar,
            ),
    );
  }
}

/// How one tab looks.
class _Tab extends StatelessWidget {
  final RefractionTabItem item;
  final bool selected;
  final bool hovered;
  final bool focused;

  /// Whether it is as wide as the others, with its name at the start.
  final bool stretched;
  final BorderRadius radius;
  final RefractionTabsStyle? style;

  const _Tab({
    required this.item,
    required this.selected,
    required this.hovered,
    required this.focused,
    required this.stretched,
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
    final hoverFill = style?.hoverBackground ?? raisedHoverFill(colors);
    final outline = style?.selectedBorderColor ?? colors.border;

    final tab = AnimatedContainer(
      duration: motionOf(context, style?.duration),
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
            ? style?.selectedBackground ??
                  raisedFill(colors, style?.background ?? colors.muted)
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
        // Right on the edge of the tab: the next one is just beside it.
        gap: 0,
      ),
      child: Align(
        alignment: stretched
            ? AlignmentDirectional.centerStart
            : Alignment.center,
        widthFactor: 1,
        heightFactor: 1,
        // The tab has said it already.
        child: ExcludeSemantics(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: style?.iconGap ?? 6,
            children: [
              if (item.icon case final icon?)
                IconTheme.merge(
                  data: IconThemeData(color: foreground, size: 16),
                  child: icon,
                ),
              Text(
                item.label,
                maxLines: 1,
                style: type.body
                    .copyWith(fontWeight: type.label.fontWeight)
                    .merge(style?.textStyle)
                    .copyWith(color: foreground),
              ),
            ],
          ),
        ),
      ),
    );
    return item.enabled
        ? tab
        : Opacity(
            opacity: style?.disabledOpacity ?? theme.disabledOpacity,
            child: tab,
          );
  }
}
