import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../internal/docked_bar.dart';
import '../internal/nav_look.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'badge.dart';
import 'nav_item.dart';

/// One section of an app in a [RefractionAdaptiveTabNav].
@immutable
class RefractionAdaptiveTabItem<T> {
  /// What tells this section from the others.
  final T value;

  /// The name of the section.
  final String label;

  /// Drawn before the name, or above it at the bottom of the screen.
  final Widget? icon;

  /// How many things wait there. Zero or less draws no badge.
  final int count;

  /// Words the count for a screen reader. Defaults to "2 unread".
  final RefractionNavCountLabel countLabel;

  /// Creates a section.
  const RefractionAdaptiveTabItem({
    required this.value,
    required this.label,
    this.icon,
    this.count = 0,
    this.countLabel = navUnread,
  });
}

/// The look of a [RefractionAdaptiveTabNav]. What a field leaves out comes from the
/// theme's tokens.
class RefractionAdaptiveTabNavStyle
    extends RefractionComponentStyle<RefractionAdaptiveTabNavStyle> {
  /// The colours, corners and text of the tabs, which every navigation
  /// entry has.
  final RefractionNavStyle? entry;

  /// The fill of the bar at the bottom of the screen; at the top there is none.
  final Color? background;

  /// The line between the bar and the page.
  final Color? borderColor;

  /// The width of that line. Zero leaves it out.
  final double? borderWidth;

  /// The shadow of the bar.
  final List<BoxShadow>? shadow;

  /// The room around the tabs of the bar at the bottom.
  final EdgeInsetsGeometry? padding;

  /// The room between the tabs.
  final double? spacing;

  /// The least height of a tab.
  final double? tabHeight;

  /// The corners of a tab in a bar at the top. At the bottom of the screen it
  /// has those of [entry].
  final BorderRadius? pillBorderRadius;

  /// The room around the content of a tab in a bar at the top.
  final EdgeInsetsGeometry? pillPadding;

  /// The size of an icon that has none of its own.
  final double? iconSize;

  /// The names in the bar at the bottom, on top of the theme's small text. They
  /// stand under an icon, so the size of [entry] in the theme, which is one for
  /// a row, is not theirs.
  final TextStyle? dockedTextStyle;

  /// The count of a tab, on top of the look of every badge.
  final RefractionBadgeStyle? badge;

  /// Creates a style. Everything is optional.
  const RefractionAdaptiveTabNavStyle({
    this.entry,
    this.background,
    this.borderColor,
    this.borderWidth,
    this.shadow,
    this.padding,
    this.spacing,
    this.tabHeight,
    this.pillBorderRadius,
    this.pillPadding,
    this.iconSize,
    this.dockedTextStyle,
    this.badge,
  });

  @override
  RefractionAdaptiveTabNavStyle merge(RefractionAdaptiveTabNavStyle? other) {
    if (other == null) return this;
    return RefractionAdaptiveTabNavStyle(
      entry: entry?.merge(other.entry) ?? other.entry,
      background: background ?? other.background,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      spacing: spacing ?? other.spacing,
      tabHeight: tabHeight ?? other.tabHeight,
      pillBorderRadius: pillBorderRadius ?? other.pillBorderRadius,
      pillPadding: pillPadding ?? other.pillPadding,
      iconSize: iconSize ?? other.iconSize,
      dockedTextStyle:
          other.dockedTextStyle?.merge(dockedTextStyle) ?? dockedTextStyle,
      badge: badge?.merge(other.badge) ?? other.badge,
    );
  }
}

/// The navigation between the few main sections of an app: a row of pills in
/// the bar at the top of a wide window, and a tab bar at the bottom of a narrow
/// one.
///
/// It draws itself for the place; the app puts it there with [isDocked]:
///
/// ```dart
/// final docked = RefractionAdaptiveTabNav.isDocked(context);
/// final nav = RefractionAdaptiveTabNav(
///   items: const [
///     RefractionAdaptiveTabItem(value: 'home', label: 'Home'),
///     RefractionAdaptiveTabItem(value: 'search', label: 'Search'),
///   ],
///   active: section,
///   onSelected: open,
/// );
/// return Scaffold(
///   appBar: docked ? null : AppBar(title: nav),
///   bottomNavigationBar: docked ? nav : null,
///   body: ...,
/// );
/// ```
///
/// See also:
///
///  * [RefractionBottomNav], a bar that is always at the bottom.
class RefractionAdaptiveTabNav<T> extends StatelessWidget {
  /// The width of a window from which the navigation is in the bar at the top.
  static const double breakpoint = 768;

  /// The sections, in order. Each should have its own value: of two with the
  /// same one, only the first is shown as [active].
  final List<RefractionAdaptiveTabItem<T>> items;

  /// The section on screen, or null when it is none of them.
  final T? active;

  /// Called with the section that the reader chooses.
  final ValueChanged<T> onSelected;

  /// Whether it is drawn for the bottom of the screen. Defaults to [isDocked].
  final bool? docked;

  /// The name of the navigation for a screen reader.
  final String? semanticLabel;

  /// The look of this one navigation. What it leaves out comes from the
  /// [RefractionAdaptiveTabNavStyle] of the theme, and then from its tokens.
  final RefractionAdaptiveTabNavStyle? style;

  /// Creates the navigation between the sections of an app.
  const RefractionAdaptiveTabNav({
    super.key,
    required this.items,
    required this.active,
    required this.onSelected,
    this.docked,
    this.semanticLabel = 'Main navigation',
    this.style,
  });

  /// Whether the window is so narrow that the navigation goes to the bottom.
  static bool isDocked(BuildContext context) =>
      MediaQuery.sizeOf(context).width < breakpoint;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final look = NavLook.of(
      context,
      own: style?.entry,
      iconSize: style?.iconSize,
      smallTextStyle: style?.dockedTextStyle,
    );
    final docked = this.docked ?? isDocked(context);
    final line = style?.borderWidth ?? theme.lineWidth;
    final background = style?.background ?? theme.colors.card;
    final gap = style?.spacing ?? theme.spacingXs;
    final pillPadding =
        style?.pillPadding ?? EdgeInsets.symmetric(horizontal: theme.spacingLg);
    final current = items.indexWhere((item) => item.value == active);
    final tabs = docked
        ? Row(
            spacing: gap,
            children: [
              for (final (index, item) in items.indexed)
                Expanded(
                  child: NavTabEntry(
                    look: look,
                    label: item.label,
                    icon: item.icon,
                    count: item.count,
                    countLabel: item.countLabel,
                    badge: style?.badge,
                    surface: background,
                    selected: index == current,
                    minHeight: style?.tabHeight ?? theme.controlHeightLg,
                    verticalPadding: theme.spacingXs * 1.5,
                    onPressed: () => onSelected(item.value),
                  ),
                ),
            ],
          )
        : _PillRow(
            spacing: gap,
            padding: pillPadding.resolve(Directionality.of(context)).horizontal,
            children: [
              for (final (index, item) in items.indexed)
                _pill(
                  context,
                  item,
                  look,
                  style,
                  pillPadding,
                  index == current,
                ),
            ],
          );
    return Semantics(
      role: SemanticsRole.navigation,
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: !docked
          ? tabs
          : DockedBar(
              // A Container, so that the line adds to the height of the bar.
              child: Container(
                decoration: BoxDecoration(
                  color: background,
                  border: line == 0
                      ? null
                      : Border(
                          top: BorderSide(
                            color: style?.borderColor ?? theme.colors.border,
                            width: line,
                          ),
                        ),
                  boxShadow: style?.shadow,
                ),
                child: SafeArea(
                  top: false,
                  minimum: EdgeInsets.only(bottom: theme.spacingMd),
                  child: Padding(
                    padding:
                        style?.padding ??
                        EdgeInsets.fromLTRB(
                          theme.spacingSm,
                          theme.spacingXs * 1.5,
                          theme.spacingSm,
                          0,
                        ),
                    child: tabs,
                  ),
                ),
              ),
            ),
    );
  }

  Widget _pill(
    BuildContext context,
    RefractionAdaptiveTabItem<T> item,
    NavLook look,
    RefractionAdaptiveTabNavStyle? style,
    EdgeInsetsGeometry padding,
    bool selected,
  ) {
    final theme = context.refractionTheme;
    return NavEntry(
      look: look,
      selected: selected,
      onPressed: () => onSelected(item.value),
      label: navCountName(item.label, item.count, item.countLabel),
      borderRadius:
          style?.pillBorderRadius ?? BorderRadius.circular(theme.radiusPill),
      builder: (context, text, _) => ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: style?.tabHeight ?? theme.controlHeightLg,
        ),
        child: Padding(
          padding: padding,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: theme.spacingSm,
            children: [
              ?item.icon,
              Flexible(
                child: NavLabel(look: look, label: item.label, style: text),
              ),
              if (item.count > 0)
                NavCount(
                  navCountText(item.count),
                  onIcon: false,
                  style: style?.badge,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The pills side by side, each as wide as its content. Where the row is too
/// narrow they all give up the same part of what is between their side
/// [padding], so that a short name is not cut while a long one has room.
class _PillRow extends MultiChildRenderObjectWidget {
  const _PillRow({
    required this.spacing,
    required this.padding,
    required super.children,
  });

  final double spacing;

  /// The room left and right in a pill, together.
  final double padding;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPillRow(spacing, padding, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderPillRow renderObject) =>
      renderObject.update(spacing, padding, Directionality.of(context));
}

class _PillParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderPillRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _PillParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _PillParentData> {
  _RenderPillRow(this._spacing, this._padding, this._textDirection);

  double _spacing;
  double _padding;
  TextDirection _textDirection;

  void update(double spacing, double padding, TextDirection textDirection) {
    if (spacing == _spacing &&
        padding == _padding &&
        textDirection == _textDirection) {
      return;
    }
    _spacing = spacing;
    _padding = padding;
    _textDirection = textDirection;
    markNeedsLayout();
  }

  /// What lies between the pills, together.
  double get _spaces => _spacing * math.max(0, childCount - 1);

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _PillParentData) {
      child.parentData = _PillParentData();
    }
  }

  /// The width of each pill in a row of at most [max].
  List<double> _widths(double max) {
    final wanted = [
      for (final child in getChildrenAsList())
        child.getMaxIntrinsicWidth(double.infinity),
    ];
    final over = wanted.fold(_spaces, (sum, width) => sum + width) - max;
    if (over <= 0) return wanted;
    final inner = [for (final width in wanted) math.max(0.0, width - _padding)];
    final all = inner.fold(0.0, (sum, width) => sum + width);
    if (all == 0) return wanted;
    final kept = math.max(0.0, 1 - over / all);
    return [
      for (final (index, width) in wanted.indexed)
        width - inner[index] * (1 - kept),
    ];
  }

  Size _layout(
    BoxConstraints constraints,
    Size Function(RenderBox child, BoxConstraints constraints) layoutChild, {
    required bool place,
  }) {
    final widths = _widths(constraints.maxWidth);
    final children = getChildrenAsList();
    final sizes = [
      for (final (index, child) in children.indexed)
        layoutChild(child, BoxConstraints.tightFor(width: widths[index])),
    ];
    final size = constraints.constrain(
      Size(
        widths.fold(_spaces, (sum, width) => sum + width),
        sizes.fold(0.0, (height, box) => math.max(height, box.height)),
      ),
    );
    if (place) {
      var x = 0.0;
      for (final (index, child) in children.indexed) {
        final box = sizes[index];
        (child.parentData! as _PillParentData).offset = Offset(
          _textDirection == TextDirection.rtl ? size.width - x - box.width : x,
          (size.height - box.height) / 2,
        );
        x += box.width + _spacing;
      }
    }
    return size;
  }

  @override
  void performLayout() {
    size = _layout(constraints, ChildLayoutHelper.layoutChild, place: true);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _layout(constraints, ChildLayoutHelper.dryLayoutChild, place: false);

  @override
  double computeMaxIntrinsicWidth(double height) => getChildrenAsList().fold(
    _spaces,
    (sum, child) => sum + child.getMaxIntrinsicWidth(double.infinity),
  );

  @override
  double computeMinIntrinsicWidth(double height) =>
      computeMaxIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicHeight(double width) {
    final widths = _widths(width);
    return [
      for (final (index, child) in getChildrenAsList().indexed)
        child.getMaxIntrinsicHeight(widths[index]),
    ].fold(0.0, math.max);
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeMaxIntrinsicHeight(width);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToFirstActualBaseline(baseline);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
