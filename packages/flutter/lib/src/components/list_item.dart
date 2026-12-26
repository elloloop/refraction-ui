import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import '../internal/pressable.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';

/// What the rows of a [RefractionListItemGroup] are for.
enum RefractionListKind {
  /// Places to go, such as conversations. Tab stops at every row.
  navigation,

  /// Things to choose from, such as people. Tab stops at the list once, and
  /// the arrow keys, Home and End move between the rows.
  choice,
}

/// How tall a [RefractionListItem] is.
enum RefractionListItemDensity {
  /// At least 44 pixels.
  compact,

  /// At least 56 pixels.
  comfortable,
}

/// The look of a [RefractionListItem], down to the pixel.
///
/// What a field leaves out comes from the theme's tokens. [densities] corrects
/// single densities, and wins over the fields beside it. A style given to a
/// [RefractionListItemGroup] holds for its rows as well.
class RefractionListItemStyle
    extends RefractionComponentStyle<RefractionListItemStyle> {
  /// The room between the rows of a group.
  final double? spacing;

  /// The fill of a row.
  final Color? background;

  /// The fill of the row under the pointer. Defaults to [background].
  final Color? hoverBackground;

  /// The fill of the selected row.
  final Color? selectedBackground;

  /// The text of the selected row, before the colours of the text styles.
  final Color? selectedForeground;

  /// The corners of a row.
  final BorderRadius? borderRadius;

  /// The ring around the row that has the keyboard's focus.
  final Color? focusRingColor;

  /// The bar at the start of the selected row.
  final Color? barColor;

  /// The width of the bar. Zero leaves it out.
  final double? barWidth;

  /// The least height of a row.
  final double? minHeight;

  /// The room around the content of a row.
  final EdgeInsetsGeometry? padding;

  /// The room between the leading slot, the text and the trailing slot.
  final double? gap;

  /// The title, on top of the theme's text.
  final TextStyle? titleTextStyle;

  /// What an emphasized row adds to [titleTextStyle].
  final TextStyle? emphasizedTitleTextStyle;

  /// The second line, on top of the theme's text.
  final TextStyle? subtitleTextStyle;

  /// The time at the end of the first line, on top of the theme's text.
  final TextStyle? metaTextStyle;

  /// The trailing slot, on top of the theme's text.
  final TextStyle? trailingTextStyle;

  /// Corrections for single densities.
  final Map<RefractionListItemDensity, RefractionListItemStyle> densities;

  /// Creates a style. Everything is optional.
  const RefractionListItemStyle({
    this.spacing,
    this.background,
    this.hoverBackground,
    this.selectedBackground,
    this.selectedForeground,
    this.borderRadius,
    this.focusRingColor,
    this.barColor,
    this.barWidth,
    this.minHeight,
    this.padding,
    this.gap,
    this.titleTextStyle,
    this.emphasizedTitleTextStyle,
    this.subtitleTextStyle,
    this.metaTextStyle,
    this.trailingTextStyle,
    this.densities = const {},
  });

  @override
  RefractionListItemStyle merge(RefractionListItemStyle? other) {
    if (other == null) return this;
    return RefractionListItemStyle(
      spacing: spacing ?? other.spacing,
      background: background ?? other.background,
      hoverBackground: hoverBackground ?? background ?? other.hoverBackground,
      selectedBackground: selectedBackground ?? other.selectedBackground,
      selectedForeground: selectedForeground ?? other.selectedForeground,
      borderRadius: borderRadius ?? other.borderRadius,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      barColor: barColor ?? other.barColor,
      barWidth: barWidth ?? other.barWidth,
      minHeight: minHeight ?? other.minHeight,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      titleTextStyle:
          other.titleTextStyle?.merge(titleTextStyle) ?? titleTextStyle,
      emphasizedTitleTextStyle:
          other.emphasizedTitleTextStyle?.merge(emphasizedTitleTextStyle) ??
          emphasizedTitleTextStyle,
      subtitleTextStyle:
          other.subtitleTextStyle?.merge(subtitleTextStyle) ??
          subtitleTextStyle,
      metaTextStyle: other.metaTextStyle?.merge(metaTextStyle) ?? metaTextStyle,
      trailingTextStyle:
          other.trailingTextStyle?.merge(trailingTextStyle) ??
          trailingTextStyle,
      densities: densities.isEmpty ? other.densities : densities,
    );
  }

  /// The style of a row of this [density].
  RefractionListItemStyle of(RefractionListItemDensity density) =>
      densities[density]?.merge(this) ?? this;
}

/// A column of [RefractionListItem]s that says what they are for.
///
/// ```dart
/// RefractionListItemGroup(
///   kind: RefractionListKind.choice,
///   children: [
///     for (final person in people)
///       RefractionListItem(
///         title: Text(person.name),
///         selected: chosen == person,
///         onTap: () => choose(person),
///       ),
///   ],
/// )
/// ```
class RefractionListItemGroup extends StatefulWidget {
  /// What the rows are for.
  final RefractionListKind kind;

  /// The rows.
  final List<Widget> children;

  /// The look of the rows of this one group, before the theme's own style.
  final RefractionListItemStyle? style;

  /// Creates a column of rows.
  const RefractionListItemGroup({
    super.key,
    required this.kind,
    required this.children,
    this.style,
  });

  @override
  State<RefractionListItemGroup> createState() =>
      _RefractionListItemGroupState();
}

class _RefractionListItemGroupState extends State<RefractionListItemGroup> {
  final _rows = <_RefractionListItemState>{};
  _RefractionListItemState? _tabStop;
  bool _scheduled = false;

  bool get _isChoice => widget.kind == RefractionListKind.choice;

  void _add(_RefractionListItemState row) {
    _rows.add(row);
    _scheduleTabStop();
  }

  void _remove(_RefractionListItemState row) {
    _rows.remove(row);
    if (_tabStop == row) _tabStop = null;
    _scheduleTabStop();
  }

  /// The rows that can have focus, from top to bottom.
  List<_RefractionListItemState> _inOrder() {
    double top(_RefractionListItemState row) =>
        (row.context.findRenderObject()! as RenderBox)
            .localToGlobal(Offset.zero, ancestor: context.findRenderObject())
            .dy;
    return [
      for (final row in _rows)
        if (row.widget.onTap != null) row,
    ]..sort((a, b) => top(a).compareTo(top(b)));
  }

  /// The order of the rows is known once they are laid out.
  void _scheduleTabStop() {
    if (_scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (mounted) _placeTabStop();
    });
  }

  void _placeTabStop() {
    final rows = _inOrder();
    if (!rows.contains(_tabStop)) {
      _tabStop =
          rows.where((row) => row.widget.selected).firstOrNull ??
          rows.firstOrNull;
    }
    for (final row in _rows) {
      row._focusNode.skipTraversal = _isChoice && row != _tabStop;
    }
  }

  void _onRowFocused(_RefractionListItemState row) {
    _tabStop = row;
    // The focus manager still goes through its nodes, and they may not change
    // before it is done.
    scheduleMicrotask(() {
      if (mounted) _placeTabStop();
    });
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    final keyboard = HardwareKeyboard.instance;
    if (!_isChoice ||
        event is KeyUpEvent ||
        keyboard.isAltPressed ||
        keyboard.isControlPressed ||
        keyboard.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    final rows = _inOrder();
    final now = rows.indexWhere((row) => row._focusNode.hasPrimaryFocus);
    if (now == -1) return KeyEventResult.ignored;
    final next = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowDown => now + 1,
      LogicalKeyboardKey.arrowUp => now - 1,
      LogicalKeyboardKey.home => 0,
      LogicalKeyboardKey.end => rows.length - 1,
      _ => null,
    };
    if (next == null) return KeyEventResult.ignored;
    final row = rows[next.clamp(0, rows.length - 1)];
    row._focusNode.requestFocus();
    Scrollable.ensureVisible(
      row.context,
      alignmentPolicy: next < now
          ? ScrollPositionAlignmentPolicy.keepVisibleAtStart
          : ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    );
    return KeyEventResult.handled;
  }

  @override
  void didUpdateWidget(RefractionListItemGroup oldWidget) {
    super.didUpdateWidget(oldWidget);
    _scheduleTabStop();
  }

  @override
  Widget build(BuildContext context) => _GroupScope(
    group: this,
    kind: widget.kind,
    style: widget.style,
    child: Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: _onKeyEvent,
      child: Semantics(
        role: SemanticsRole.list,
        explicitChildNodes: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing:
              RefractionComponentStyle.resolve(
                context,
                widget.style,
              )?.spacing ??
              context.refractionTheme.spacingXs / 2,
          children: widget.children,
        ),
      ),
    ),
  );
}

class _GroupScope extends InheritedWidget {
  final _RefractionListItemGroupState group;
  final RefractionListKind kind;
  final RefractionListItemStyle? style;

  const _GroupScope({
    required this.group,
    required this.kind,
    required this.style,
    required super.child,
  });

  @override
  bool updateShouldNotify(_GroupScope oldWidget) =>
      kind != oldWidget.kind || style != oldWidget.style;
}

/// A row that can be opened or chosen: a [title] with a [meta] at its end, a
/// [subtitle], and slots before and after them.
///
/// The [selected] row has a bar as well as a colour. [emphasized] sets a row
/// apart that has not been read. Without [onTap] the row is only text.
///
/// ```dart
/// RefractionListItem(
///   leading: RefractionAvatar(fallback: 'AL'),
///   title: const Text('Ada Lovelace'),
///   subtitle: const Text('The notes are ready'),
///   meta: const Text('09:41'),
///   emphasized: true,
///   onTap: openConversation,
/// )
/// ```
///
/// See also:
///
///  * [RefractionListItemGroup], which holds the rows and moves the focus.
///  * [RefractionNavItem], a destination of the whole application.
class RefractionListItem extends StatefulWidget {
  /// The first line, such as a name. Cut to one line.
  final Widget title;

  /// The second line, such as the start of a message. Cut to one line.
  final Widget? subtitle;

  /// At the end of the first line, such as a time. Never cut.
  final Widget? meta;

  /// Before the text, such as an avatar.
  final Widget? leading;

  /// After the text, such as a count. It must not be a control: see [action].
  final Widget? trailing;

  /// A control of its own at the end of the row, such as a
  /// [RefractionIconButton]. Not in a [RefractionListKind.choice] group, whose
  /// rows are one choice each.
  final Widget? action;

  /// Whether this is the chosen row, or the one that is open.
  final bool selected;

  /// Sets the row apart, for one that has not been read.
  final bool emphasized;

  /// What a press does. Without it the row is only text.
  final VoidCallback? onTap;

  /// Replaces what a screen reader says for the row, other than its [action].
  final String? semanticLabel;

  /// How tall the row is.
  final RefractionListItemDensity density;

  /// The look of this one row, before the group's and the theme's own style.
  final RefractionListItemStyle? style;

  /// Creates a row.
  const RefractionListItem({
    super.key,
    required this.title,
    this.subtitle,
    this.meta,
    this.leading,
    this.trailing,
    this.action,
    this.selected = false,
    this.emphasized = false,
    this.onTap,
    this.semanticLabel,
    this.density = RefractionListItemDensity.comfortable,
    this.style,
  });

  @override
  State<RefractionListItem> createState() => _RefractionListItemState();
}

class _RefractionListItemState extends State<RefractionListItem> {
  late final _focusNode = FocusNode()..addListener(_onFocusChange);
  _RefractionListItemGroupState? _group;
  RefractionListItemStyle? _groupStyle;
  bool _hovered = false;
  bool _pressed = false;

  void _onFocusChange() {
    if (_focusNode.hasPrimaryFocus) _group?._onRowFocused(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = context.dependOnInheritedWidgetOfExactType<_GroupScope>();
    _groupStyle = scope?.style;
    final group = scope?.group;
    if (group == _group) return;
    _group?._remove(this);
    _group = group;
    group?._add(this);
  }

  @override
  void didUpdateWidget(RefractionListItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((widget.onTap == null) != (oldWidget.onTap == null)) {
      _group?._scheduleTabStop();
    }
  }

  @override
  void dispose() {
    _group?._remove(this);
    _focusNode.dispose();
    super.dispose();
  }

  Widget _content(
    RefractionThemeData theme,
    RefractionListItemStyle? style, {
    required bool focused,
  }) {
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final emphasized = widget.emphasized;
    final strong = widget.selected
        ? style?.selectedForeground ?? colors.accentForeground
        : colors.foreground;
    // A quieter colour is hard to read on the fill of the selected row.
    final soft = widget.selected ? strong : colors.mutedForeground;
    final quiet = emphasized ? strong : soft;
    const figures = [FontFeature.tabularFigures()];

    Widget line(Widget child, TextStyle style) => DefaultTextStyle(
      style: style,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      child: child,
    );

    return Semantics(
      label: widget.semanticLabel,
      selected: widget.selected,
      excludeSemantics: widget.semanticLabel != null,
      child: Container(
        constraints: BoxConstraints(
          minHeight:
              style?.minHeight ??
              switch (widget.density) {
                RefractionListItemDensity.compact => theme.controlHeightLg,
                RefractionListItemDensity.comfortable =>
                  theme.controlHeightLg + theme.spacingMd,
              },
        ),
        padding:
            style?.padding ??
            EdgeInsets.symmetric(
              horizontal: theme.spacingMd,
              vertical: switch (widget.density) {
                RefractionListItemDensity.compact => theme.spacingXs,
                RefractionListItemDensity.comfortable => theme.spacingSm,
              },
            ),
        foregroundDecoration: focused
            ? BoxDecoration(
                borderRadius: _borderRadius(theme, style),
                border: Border.all(
                  color: style?.focusRingColor ?? colors.ring,
                  width: theme.focusRingWidth,
                ),
              )
            : null,
        child: Row(
          spacing: style?.gap ?? theme.spacingMd,
          children: [
            ?widget.leading,
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    spacing: theme.spacingSm,
                    children: [
                      Expanded(
                        child: line(
                          widget.title,
                          type.body
                              .copyWith(
                                color: strong,
                                fontWeight: emphasized
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              )
                              .merge(style?.titleTextStyle)
                              .merge(
                                emphasized
                                    ? style?.emphasizedTitleTextStyle
                                    : null,
                              ),
                        ),
                      ),
                      if (widget.meta != null)
                        line(
                          widget.meta!,
                          type.caption
                              .copyWith(
                                color: quiet,
                                fontWeight: emphasized ? FontWeight.w600 : null,
                                fontFeatures: figures,
                              )
                              .merge(style?.metaTextStyle),
                        ),
                    ],
                  ),
                  if (widget.subtitle != null)
                    line(
                      widget.subtitle!,
                      type.body
                          .copyWith(color: quiet)
                          .merge(style?.subtitleTextStyle),
                    ),
                ],
              ),
            ),
            if (widget.trailing != null)
              DefaultTextStyle(
                style: type.caption
                    .copyWith(color: soft, fontFeatures: figures)
                    .merge(style?.trailingTextStyle),
                child: widget.trailing!,
              ),
          ],
        ),
      ),
    );
  }

  BorderRadius _borderRadius(
    RefractionThemeData theme,
    RefractionListItemStyle? style,
  ) => style?.borderRadius ?? BorderRadius.circular(theme.radiusMd);

  @override
  Widget build(BuildContext context) {
    assert(
      widget.action == null || !(_group?._isChoice ?? false),
      'a row of a choice group is one choice, so it cannot hold an action',
    );
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final density = widget.density;
    final group = _groupStyle?.of(density);
    final style = RefractionComponentStyle.resolve(
      context,
      widget.style?.of(density).merge(group) ?? group,
    )?.of(density);
    final onTap = widget.onTap;
    final hoverBackground =
        style?.hoverBackground ?? style?.background ?? colors.muted;
    final barWidth = style?.barWidth ?? theme.spacingXs;

    return Semantics(
      role: _group == null ? null : SemanticsRole.listItem,
      container: true,
      explicitChildNodes: true,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: widget.selected
                ? style?.selectedBackground ?? colors.accent
                : onTap != null && _pressed
                ? Color.lerp(hoverBackground, colors.foreground, 0.06)
                : onTap != null && _hovered
                ? hoverBackground
                : style?.background,
            borderRadius: _borderRadius(theme, style),
          ),
          child: Stack(
            children: [
              Row(
                children: [
                  Expanded(
                    child: onTap == null
                        ? MergeSemantics(
                            child: _content(theme, style, focused: false),
                          )
                        : Listener(
                            onPointerDown: (_) =>
                                setState(() => _pressed = true),
                            onPointerUp: (_) =>
                                setState(() => _pressed = false),
                            onPointerCancel: (_) =>
                                setState(() => _pressed = false),
                            child: Pressable(
                              focusNode: _focusNode,
                              onPressed: onTap,
                              builder: (context, _, focused) =>
                                  _content(theme, style, focused: focused),
                            ),
                          ),
                  ),
                  if (widget.action != null)
                    Padding(
                      padding: EdgeInsetsDirectional.only(end: theme.spacingXs),
                      child: widget.action,
                    ),
                ],
              ),
              if (widget.selected && barWidth > 0)
                PositionedDirectional(
                  start: 0,
                  top: theme.spacingSm,
                  bottom: theme.spacingSm,
                  width: barWidth,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: style?.barColor ?? colors.primary,
                      borderRadius: BorderRadius.circular(theme.radiusPill),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
