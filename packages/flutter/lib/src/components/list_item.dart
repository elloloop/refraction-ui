import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../internal/choice_area.dart';
import '../internal/link_address.dart';
import '../internal/press_look.dart';
import '../internal/pressable.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'button.dart';
import 'icon_button.dart';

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

  /// The fill of a row while it is held down.
  final Color? pressedBackground;

  /// The fill of the selected row.
  final Color? selectedBackground;

  /// The title of a row, and every line of an emphasized one, before the
  /// colours of the text styles.
  final Color? foreground;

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

  /// What the selected row adds to [subtitleTextStyle].
  final TextStyle? selectedSubtitleTextStyle;

  /// The time at the end of the first line, on top of the theme's text.
  final TextStyle? metaTextStyle;

  /// What an emphasized row adds to [metaTextStyle].
  final TextStyle? emphasizedMetaTextStyle;

  /// What the selected row adds to [metaTextStyle] and [trailingTextStyle].
  final TextStyle? selectedMetaTextStyle;

  /// The trailing slot, on top of the theme's text.
  final TextStyle? trailingTextStyle;

  /// The [RefractionListItemAction] of a row. What it leaves out comes from
  /// the theme's own icon button style.
  final RefractionIconButtonStyle? actionStyle;

  /// Corrections for single densities.
  final Map<RefractionListItemDensity, RefractionListItemStyle> densities;

  /// Creates a style. Everything is optional.
  const RefractionListItemStyle({
    this.spacing,
    this.background,
    this.hoverBackground,
    this.pressedBackground,
    this.selectedBackground,
    this.foreground,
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
    this.selectedSubtitleTextStyle,
    this.metaTextStyle,
    this.emphasizedMetaTextStyle,
    this.selectedMetaTextStyle,
    this.trailingTextStyle,
    this.actionStyle,
    this.densities = const {},
  });

  @override
  RefractionListItemStyle merge(RefractionListItemStyle? other) {
    if (other == null) return this;
    return RefractionListItemStyle(
      spacing: spacing ?? other.spacing,
      background: background ?? other.background,
      hoverBackground: hoverBackground ?? background ?? other.hoverBackground,
      pressedBackground: pressedBackground ?? other.pressedBackground,
      selectedBackground: selectedBackground ?? other.selectedBackground,
      foreground: foreground ?? other.foreground,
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
      selectedSubtitleTextStyle:
          other.selectedSubtitleTextStyle?.merge(selectedSubtitleTextStyle) ??
          selectedSubtitleTextStyle,
      metaTextStyle: other.metaTextStyle?.merge(metaTextStyle) ?? metaTextStyle,
      emphasizedMetaTextStyle:
          other.emphasizedMetaTextStyle?.merge(emphasizedMetaTextStyle) ??
          emphasizedMetaTextStyle,
      selectedMetaTextStyle:
          other.selectedMetaTextStyle?.merge(selectedMetaTextStyle) ??
          selectedMetaTextStyle,
      trailingTextStyle:
          other.trailingTextStyle?.merge(trailingTextStyle) ??
          trailingTextStyle,
      actionStyle: actionStyle?.merge(other.actionStyle) ?? other.actionStyle,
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

  /// Whether more than one row of a [RefractionListKind.choice] group may be
  /// selected. A screen reader then hears of a box to tick in each row.
  final bool multiselectable;

  /// What a screen reader calls the list.
  final String? semanticLabel;

  /// The rows.
  final List<Widget> children;

  /// The look of the rows of this one group, before the theme's own style.
  final RefractionListItemStyle? style;

  /// Creates a column of rows.
  const RefractionListItemGroup({
    super.key,
    this.kind = RefractionListKind.navigation,
    required this.children,
    this.multiselectable = false,
    this.semanticLabel,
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
        // Every choice is one, whether or not a press on it does anything.
        if (_isChoice || row.widget.onTap != null) row,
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
    multiselectable: widget.multiselectable,
    style: widget.style,
    child: Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: _onKeyEvent,
      child: Semantics(
        role: SemanticsRole.list,
        label: widget.semanticLabel,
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
  final bool multiselectable;
  final RefractionListItemStyle? style;

  const _GroupScope({
    required this.group,
    required this.kind,
    required this.multiselectable,
    required this.style,
    required super.child,
  });

  @override
  bool updateShouldNotify(_GroupScope oldWidget) =>
      kind != oldWidget.kind ||
      multiselectable != oldWidget.multiselectable ||
      style != oldWidget.style;
}

/// Hands the style of a row to the action at its end.
class _ActionStyle extends InheritedWidget {
  final RefractionIconButtonStyle? style;

  const _ActionStyle({required this.style, required super.child});

  @override
  bool updateShouldNotify(_ActionStyle oldWidget) => style != oldWidget.style;
}

/// A button of its own at the end of a [RefractionListItem], as its
/// [RefractionListItem.action]: only an icon, 44 pixels wide and high, and its
/// fill under the pointer is seen on that of the row.
///
/// ```dart
/// RefractionListItemAction(
///   icon: const Icon(Icons.done_all),
///   label: 'Mark as read',
///   onPressed: markAsRead,
/// )
/// ```
class RefractionListItemAction extends StatelessWidget {
  /// The icon. An [Icon] takes its size and colour from the button.
  final Widget icon;

  /// The button's name, which a screen reader says.
  final String label;

  /// What a press does. Without it the button is disabled.
  final VoidCallback? onPressed;

  /// The look of this one button, before [RefractionListItemStyle.actionStyle]
  /// and the theme's own icon button style.
  final RefractionIconButtonStyle? style;

  /// Creates a button for the end of a row.
  const RefractionListItemAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final row = context
        .dependOnInheritedWidgetOfExactType<_ActionStyle>()
        ?.style;
    final own = style?.merge(row) ?? row;
    final radius = BorderRadius.circular(theme.radiusSm);
    final ring = own?.button?.focusRingColor ?? colors.ring;
    final tokens = RefractionIconButtonStyle(
      button: RefractionButtonStyle(
        foreground: colors.mutedForeground,
        hoverForeground: colors.foreground,
        hoverBackground: colors.foreground.withValues(alpha: 0.08),
        borderRadius: radius,
      ),
      dimension: theme.controlHeightLg,
      iconSize: 20,
    );
    final look = own?.merge(tokens) ?? tokens;
    return _InsideRing(
      color: ring,
      width: theme.focusRingWidth,
      borderRadius: look.button?.borderRadius ?? radius,
      child: RefractionIconButton(
        icon: icon,
        label: label,
        onPressed: onPressed,
        showTooltip: false,
        // The ring of the button stands outside it, over the next row.
        style: const RefractionIconButtonStyle(
          button: RefractionButtonStyle(focusRingColor: Colors.transparent),
        ).merge(look),
      ),
    );
  }
}

/// Draws the ring of the keyboard's focus just inside what holds it.
class _InsideRing extends StatefulWidget {
  final Color color;
  final double width;
  final BorderRadius borderRadius;
  final Widget child;

  const _InsideRing({
    required this.color,
    required this.width,
    required this.borderRadius,
    required this.child,
  });

  @override
  State<_InsideRing> createState() => _InsideRingState();
}

class _InsideRingState extends State<_InsideRing> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onFocusChange: (focused) => setState(() => _focused = focused),
    child: DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: widget.borderRadius,
        border:
            _focused &&
                widget.width > 0 &&
                FocusManager.instance.highlightMode ==
                    FocusHighlightMode.traditional
            ? Border.all(color: widget.color, width: widget.width)
            : null,
      ),
      child: widget.child,
    ),
  );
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
  /// [RefractionListItemAction]. Not in a [RefractionListKind.choice] group,
  /// whose rows are one choice each.
  final Widget? action;

  /// Whether this is the chosen row, or the one that is open.
  final bool selected;

  /// Sets the row apart, for one that has not been read.
  final bool emphasized;

  /// What a press does. Without it, and without an [href], the row is only
  /// text, unless it is a choice.
  final VoidCallback? onTap;

  /// The place the row leads to. In a web page the row is then a link: the
  /// browser shows the address and opens it in a new tab like any link.
  /// [onTap] still runs, and is all a press does elsewhere. Not in a
  /// [RefractionListKind.choice] group.
  final String? href;

  /// Whether [onTap] opens another place: a screen reader then says "link",
  /// not "button". A row with an [href] is one without this. Not in a
  /// [RefractionListKind.choice] group.
  final bool isLink;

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
    this.href,
    this.isLink = false,
    this.semanticLabel,
    this.density = RefractionListItemDensity.comfortable,
    this.style,
  });

  @override
  State<RefractionListItem> createState() => _RefractionListItemState();
}

final _letter = RegExp(r'\p{L}', unicode: true);
final _rightToLeft = RegExp(r'[\u0590-\u08FF\uFB1D-\uFDFF\uFE70-\uFEFF]');

/// The way [text] reads, which is that of its first letter; null when it has
/// none.
TextDirection? _directionOf(String text) {
  final letter = _letter.stringMatch(text);
  if (letter == null) return null;
  return _rightToLeft.hasMatch(letter) ? TextDirection.rtl : TextDirection.ltr;
}

class _RefractionListItemState extends State<RefractionListItem> {
  late final _focusNode = FocusNode()..addListener(_onFocusChange);
  _RefractionListItemGroupState? _group;
  RefractionListItemStyle? _groupStyle;

  /// Whether the row is one of several that may be selected together.
  bool _isTicked = false;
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
    _isTicked =
        scope != null &&
        scope.multiselectable &&
        scope.kind == RefractionListKind.choice;
    final group = scope?.group;
    if (group == _group) return;
    _group?._remove(this);
    _group = group;
    group?._add(this);
  }

  @override
  void didUpdateWidget(RefractionListItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((widget.onTap == null && widget.href == null) !=
        (oldWidget.onTap == null && oldWidget.href == null)) {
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
    final selected = widget.selected;
    final strong = selected
        ? style?.selectedForeground ?? colors.accentForeground
        : style?.foreground ?? colors.foreground;
    // A quieter colour is hard to read on the fill of the selected row.
    final soft = selected ? strong : colors.mutedForeground;
    final quiet = emphasized ? strong : soft;
    const figures = [FontFeature.tabularFigures()];

    final rightToLeft = Directionality.of(context) == TextDirection.rtl;
    Widget line(Widget child, TextStyle style) {
      // Words read the way their first letter does, so that what is cut off is
      // their end. A line that fits stands on the side the row starts from; one
      // that is cut starts where its own words start, as in a web page.
      final direction = child is Text && child.data != null
          ? _directionOf(child.data!)
          : null;
      final text = DefaultTextStyle(
        style: style,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: direction != null
            ? TextAlign.start
            : rightToLeft
            ? TextAlign.right
            : TextAlign.left,
        child: child,
      );
      if (direction == null) return text;
      return Align(
        alignment: rightToLeft ? Alignment.centerRight : Alignment.centerLeft,
        heightFactor: 1,
        child: Directionality(textDirection: direction, child: text),
      );
    }

    return Semantics(
      label: widget.semanticLabel,
      selected: _group?._isChoice ?? false ? null : selected,
      // One of a choice is said as a radio button is, or as a box to tick.
      checked: _group?._isChoice ?? false ? selected : null,
      inMutuallyExclusiveGroup: (_group?._isChoice ?? false) && !_isTicked
          ? true
          : null,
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
            if (widget.leading case final leading?)
              IconTheme.merge(
                data: IconThemeData(color: strong),
                child: leading,
              ),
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
                                height: type.label.height,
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
                              .merge(style?.metaTextStyle)
                              .merge(
                                emphasized
                                    ? style?.emphasizedMetaTextStyle
                                    : null,
                              )
                              .merge(
                                selected ? style?.selectedMetaTextStyle : null,
                              ),
                        ),
                    ],
                  ),
                  if (widget.subtitle != null)
                    line(
                      widget.subtitle!,
                      type.body
                          .copyWith(height: type.label.height, color: quiet)
                          .merge(style?.subtitleTextStyle)
                          .merge(
                            selected ? style?.selectedSubtitleTextStyle : null,
                          ),
                    ),
                ],
              ),
            ),
            if (widget.trailing != null)
              DefaultTextStyle(
                style: type.caption
                    .copyWith(color: soft, fontFeatures: figures)
                    .merge(style?.trailingTextStyle)
                    .merge(selected ? style?.selectedMetaTextStyle : null),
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
  ) => style?.borderRadius ?? BorderRadius.circular(theme.radiusSm);

  /// The part of the row that takes the press.
  Widget _control(
    VoidCallback? onTap,
    Widget Function(BuildContext context, bool hovered, bool focused) builder,
  ) => _isTicked
      ? MergeSemantics(
          child: Semantics(
            enabled: true,
            child: ChoiceArea(
              focusNode: _focusNode,
              onPressed: onTap,
              builder: builder,
            ),
          ),
        )
      : Pressable(
          focusNode: _focusNode,
          link: widget.isLink || widget.href != null,
          linkUrl: linkAddress(widget.href),
          onPressed: onTap,
          builder: builder,
        );

  @override
  Widget build(BuildContext context) {
    assert(
      !(_group?._isChoice ?? false) ||
          (widget.action == null && !widget.isLink && widget.href == null),
      'a row of a choice group is one choice, so it cannot hold an action and '
      'cannot be a link',
    );
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final density = widget.density;
    final group = _groupStyle?.of(density);
    final style = RefractionComponentStyle.resolve(
      context,
      widget.style?.of(density).merge(group) ?? group,
    )?.of(density);
    // A choice can be reached and pressed even where nothing comes of it.
    final onTap = widget.onTap ?? ((_group?._isChoice ?? false) ? () {} : null);
    final pressable = onTap != null || widget.href != null;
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
                : pressable && _pressed
                ? style?.pressedBackground ??
                      PressLook.fill(hoverBackground, colors.foreground)
                : pressable && _hovered
                ? hoverBackground
                : style?.background,
            borderRadius: _borderRadius(theme, style),
          ),
          child: Stack(
            children: [
              Row(
                children: [
                  Expanded(
                    child: !pressable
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
                            child: _control(
                              onTap,
                              (context, _, focused) =>
                                  _content(theme, style, focused: focused),
                            ),
                          ),
                  ),
                  if (widget.action != null)
                    Padding(
                      padding: EdgeInsetsDirectional.only(end: theme.spacingXs),
                      child: _ActionStyle(
                        style: style?.actionStyle,
                        child: widget.action!,
                      ),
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
