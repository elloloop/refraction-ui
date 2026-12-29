import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../internal/menu_align.dart';
import '../internal/menu_host.dart';
import '../internal/menu_look.dart';
import '../internal/press_trigger.dart';
import '../theme/refraction_component_style.dart';
import 'placement.dart';

/// The look of every menu, down to the pixel: [RefractionDropdownMenu],
/// `RefractionContextMenu`, the command palettes, and the lists of a select.
///
/// In a theme's `componentStyles` it changes all of them alike; given to one
/// of them it changes that one. What a field leaves out comes from the theme's
/// tokens.
///
/// ```dart
/// RefractionMenuStyle(
///   borderRadius: BorderRadius.circular(16),
///   padding: const EdgeInsets.all(8),
///   activeBackground: brand.withValues(alpha: 0.1),
///   activeForeground: brand,
/// )
/// ```
class RefractionMenuStyle
    extends RefractionComponentStyle<RefractionMenuStyle> {
  /// The surface.
  final Color? background;

  /// The text of the rows.
  final Color? foreground;

  /// The edge of the surface.
  final Color? borderColor;

  /// The width of the edge.
  final double? borderWidth;

  /// The corners of the surface.
  final BorderRadius? borderRadius;

  /// The shadows under the surface.
  final List<BoxShadow>? shadow;

  /// The least width of a menu that has none of its own.
  final double? width;

  /// The room between the edge and the rows.
  final EdgeInsets? padding;

  /// The least height of a row. By default more on a phone, for the finger.
  final double? itemHeight;

  /// The room inside a row.
  final EdgeInsets? itemPadding;

  /// The room between icon, label and shortcut.
  final double? itemGap;

  /// The corners of a row. By default they follow those of the surface.
  final BorderRadius? itemBorderRadius;

  /// The text of a row, on top of the theme's. Its color is [foreground].
  final TextStyle? itemTextStyle;

  /// The fill of the row that the pointer or the keyboard is on.
  final Color? activeBackground;

  /// The text and icon of that row.
  final Color? activeForeground;

  /// The text and icon of an action that cannot be undone.
  final Color? destructiveColor;

  /// The fill of the row of such an action while the pointer or the keyboard is
  /// on it. By default a tint of [destructiveColor].
  final Color? destructiveActiveBackground;

  /// The opacity of a row that cannot be chosen.
  final double? disabledOpacity;

  /// The ring inside a row that has the keyboard's focus.
  final Color? focusRingColor;

  /// The icons of the rows.
  final Color? iconColor;

  /// Their size.
  final double? iconSize;

  /// The check or the dot of a chosen row. By default in the color of its text.
  final Color? indicatorColor;

  /// The letters that match a search. By default in the row's own color,
  /// heavier and without a fill.
  final TextStyle? matchStyle;

  /// The heading of a group, on top of the theme's.
  final TextStyle? labelStyle;

  /// The keys at the end of a row, on top of the theme's.
  final TextStyle? shortcutStyle;

  /// The line between groups.
  final Color? separatorColor;

  /// Creates a style. Everything is optional.
  const RefractionMenuStyle({
    this.background,
    this.foreground,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.width,
    this.padding,
    this.itemHeight,
    this.itemPadding,
    this.itemGap,
    this.itemBorderRadius,
    this.itemTextStyle,
    this.activeBackground,
    this.activeForeground,
    this.destructiveColor,
    this.destructiveActiveBackground,
    this.disabledOpacity,
    this.focusRingColor,
    this.iconColor,
    this.iconSize,
    this.indicatorColor,
    this.matchStyle,
    this.labelStyle,
    this.shortcutStyle,
    this.separatorColor,
  });

  @override
  RefractionMenuStyle merge(RefractionMenuStyle? other) {
    if (other == null) return this;
    return RefractionMenuStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      width: width ?? other.width,
      padding: padding ?? other.padding,
      itemHeight: itemHeight ?? other.itemHeight,
      itemPadding: itemPadding ?? other.itemPadding,
      itemGap: itemGap ?? other.itemGap,
      itemBorderRadius: itemBorderRadius ?? other.itemBorderRadius,
      itemTextStyle: other.itemTextStyle?.merge(itemTextStyle) ?? itemTextStyle,
      activeBackground: activeBackground ?? other.activeBackground,
      activeForeground: activeForeground ?? other.activeForeground,
      destructiveColor: destructiveColor ?? other.destructiveColor,
      destructiveActiveBackground:
          destructiveActiveBackground ?? other.destructiveActiveBackground,
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      iconColor: iconColor ?? other.iconColor,
      iconSize: iconSize ?? other.iconSize,
      indicatorColor: indicatorColor ?? other.indicatorColor,
      matchStyle: other.matchStyle?.merge(matchStyle) ?? matchStyle,
      labelStyle: other.labelStyle?.merge(labelStyle) ?? labelStyle,
      shortcutStyle: other.shortcutStyle?.merge(shortcutStyle) ?? shortcutStyle,
      separatorColor: separatorColor ?? other.separatorColor,
    );
  }
}

/// A row, a line or a group of a [RefractionDropdownMenu] or a
/// `RefractionContextMenu`.
abstract class RefractionDropdownEntry {
  /// Creates an entry.
  const RefractionDropdownEntry();

  /// The widgets it is drawn with.
  List<Widget> build(BuildContext context);
}

/// An action of a menu.
class RefractionDropdownItem extends RefractionDropdownEntry {
  /// Before the label.
  final Widget? icon;

  /// What it says. Typing the start of it moves to this row.
  final String label;

  /// The keys that do the same, as text.
  final String? shortcut;

  /// Whether it cannot be chosen.
  final bool disabled;

  /// Marks an action that cannot be undone.
  final bool destructive;

  /// Indents the label to line up with rows that have an icon or a check.
  final bool inset;

  /// What choosing it does.
  final VoidCallback? onSelected;

  /// Creates an action.
  const RefractionDropdownItem({
    this.icon,
    required this.label,
    this.shortcut,
    this.disabled = false,
    this.destructive = false,
    this.inset = false,
    this.onSelected,
  });

  @override
  List<Widget> build(BuildContext context) => [
    MenuButtonRow(
      label: label,
      icon: icon ?? (inset ? const SizedBox.shrink() : null),
      shortcut: shortcut,
      destructive: destructive,
      onPressed: disabled ? null : onSelected,
    ),
  ];
}

/// A line between the rows of a menu.
class RefractionDropdownDivider extends RefractionDropdownEntry {
  /// Creates a line.
  const RefractionDropdownDivider();

  @override
  List<Widget> build(BuildContext context) => const [MenuSeparator()];
}

/// Rows of a menu under a heading.
class RefractionDropdownGroup extends RefractionDropdownEntry {
  /// The heading.
  final String label;

  /// Indents the heading to line up with rows that have an icon or a check.
  final bool inset;

  /// The rows.
  final List<RefractionDropdownEntry> children;

  /// Creates a group.
  const RefractionDropdownGroup({
    required this.label,
    this.inset = false,
    required this.children,
  });

  @override
  List<Widget> build(BuildContext context) => [
    Builder(
      builder: (context) => MenuHeading(
        label,
        inset: MenuLook.of(context).rowInset,
        indented: inset,
      ),
    ),
    ...children.expand((e) => e.build(context)),
  ];
}

/// A row that opens another menu beside it.
class RefractionDropdownSubmenu extends RefractionDropdownEntry {
  /// Before the label.
  final Widget? icon;

  /// What it says.
  final String label;

  /// Whether it cannot be opened.
  final bool disabled;

  /// Indents the label to line up with rows that have an icon or a check.
  final bool inset;

  /// The rows of the other menu.
  final List<RefractionDropdownEntry> children;

  /// Creates a submenu.
  const RefractionDropdownSubmenu({
    this.icon,
    required this.label,
    this.disabled = false,
    this.inset = false,
    required this.children,
  });

  @override
  List<Widget> build(BuildContext context) => [
    MenuButtonRow(
      label: label,
      icon: icon ?? (inset ? const SizedBox.shrink() : null),
      submenu: disabled
          ? const []
          : children.expand((e) => e.build(context)).toList(),
    ),
  ];
}

/// A menu of actions that opens under its trigger.
///
/// Give it a [trigger] and it opens by a tap, Enter or Space on it, also when
/// the trigger is a button of its own, and a screen reader hears whether it is
/// open. With [triggerBuilder] the trigger itself says when.
///
/// The menu is at least as wide as the trigger, and opens above it where there
/// is no room below. The keyboard starts on the first row: the arrows, Home and
/// End move, typing the start of a label finds a row, and Escape and Tab close
/// the menu and give the focus back. The rows may also be the checkable ones of
/// a `RefractionContextMenu`, so one list serves both.
///
/// ```dart
/// RefractionDropdownMenu(
///   trigger: RefractionButton(
///     onPressed: () {},
///     child: const Text('Actions'),
///   ),
///   items: [
///     RefractionDropdownItem(label: 'Rename', onSelected: rename),
///     const RefractionDropdownDivider(),
///     RefractionDropdownItem(
///       label: 'Delete',
///       destructive: true,
///       onSelected: delete,
///     ),
///   ],
/// )
/// ```
class RefractionDropdownMenu extends StatefulWidget {
  /// What opens it. A button does its own work as well.
  final Widget? trigger;

  /// Builds an interactive trigger using the menu's own open/close action.
  /// Supply this instead of [trigger] when the trigger handles its own taps.
  final Widget Function(BuildContext context, VoidCallback toggle)?
  triggerBuilder;

  /// The rows.
  final List<RefractionDropdownEntry> items;

  /// The least width of the menu, which is never less than that of the trigger.
  /// By default it is that of the menu style, or 160 pixels.
  final double? width;

  /// Which of its edges is in line with the trigger.
  final RefractionPlacementAlign align;

  /// The gap to the trigger. By default it is 4 pixels.
  final double? sideOffset;

  /// The gap to the trigger in its `dy`, and a shift along it in its `dx`.
  @Deprecated('Use sideOffset and align')
  // ignore: deprecated_member_use_from_same_package
  final AlignmentOffset? alignmentOffset;

  /// Whether a press on the trigger also closes it.
  final bool closeOnTriggerTap;

  /// Opens and closes it from code.
  final MenuController? controller;

  /// Called when it opens and when it closes.
  final ValueChanged<bool>? onOpenChanged;

  /// What a screen reader calls the menu.
  final String? semanticLabel;

  /// The look of this one menu, before the theme's own menu style.
  final RefractionMenuStyle? style;

  /// Creates a menu with either a [trigger] or a [triggerBuilder].
  const RefractionDropdownMenu({
    super.key,
    this.trigger,
    this.triggerBuilder,
    required this.items,
    this.width,
    this.align = RefractionPlacementAlign.start,
    this.sideOffset,
    @Deprecated('Use sideOffset and align') this.alignmentOffset,
    this.closeOnTriggerTap = true,
    this.controller,
    this.onOpenChanged,
    this.semanticLabel,
    this.style,
  }) : assert(
         (trigger == null) != (triggerBuilder == null),
         'Provide exactly one of trigger or triggerBuilder.',
       ),
       assert(width == null || width > 0, 'width must be more than 0');

  @override
  State<RefractionDropdownMenu> createState() => _RefractionDropdownMenuState();
}

class _RefractionDropdownMenuState extends State<RefractionDropdownMenu> {
  /// Around the trigger. A menu opened with a mouse leaves the focus here.
  final _anchor = FocusNode(skipTraversal: true);
  final _align = MenuAlign();

  /// In place of one from the page.
  final _own = MenuController();
  late final _menu = MenuHost(
    anchorFocus: _anchor,
    controller: widget.controller ?? _own,
  );
  double _triggerWidth = 0;

  @override
  void didUpdateWidget(RefractionDropdownMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    _menu.controller = widget.controller ?? _own;
  }

  @override
  void dispose() {
    _menu.dispose();
    _anchor.dispose();
    super.dispose();
  }

  void _toggle() {
    final controller = _menu.controller;
    if (!controller.isOpen) {
      controller.open();
    } else if (widget.closeOnTriggerTap) {
      controller.close();
    }
  }

  void _onOpen() {
    setState(() => _triggerWidth = context.size!.width);
    // With a finger the focus stays where it is: taken from a field, the
    // on-screen keyboard would close.
    if (FocusManager.instance.highlightMode == FocusHighlightMode.traditional) {
      // The keyboard, which is on something in the trigger, starts on the first
      // row. A mouse does not.
      _menu.onOpen(focusFirst: _anchor.hasFocus && !_anchor.hasPrimaryFocus);
    }
    widget.onOpenChanged?.call(true);
  }

  void _onClose() {
    _menu.restoreFocus();
    widget.onOpenChanged?.call(false);
  }

  @override
  Widget build(BuildContext context) {
    final look = MenuLook.of(context, widget.style);
    // ignore: deprecated_member_use_from_same_package
    final offset = widget.alignmentOffset?.offset;
    final direction = Directionality.of(context);
    final shift = offset?.dx ?? 0;

    return MenuStyleScope(
      style: widget.style,
      child: MenuAnchor(
        controller: _menu.controller,
        style: look.menuStyle(
          math.max(widget.width ?? look.width, _triggerWidth),
          alignment: _align.alignment(widget.align, direction),
        ),
        // The surface draws its own shadow, outside of its box.
        clipBehavior: Clip.none,
        // Without this a menu ignores its width.
        crossAxisUnconstrained: false,
        alignmentOffset: Offset(
          direction == TextDirection.rtl ? -shift : shift,
          widget.sideOffset ?? offset?.dy ?? look.theme.spacingXs,
        ),
        onOpen: _onOpen,
        onClose: _onClose,
        menuChildren: [
          _align.probe,
          ..._menu.rows(context, widget.items, label: widget.semanticLabel),
        ],
        builder: (context, controller, _) => Focus(
          focusNode: _anchor,
          includeSemantics: false,
          onKeyEvent: (_, event) => _menu.onAnchorKey(event),
          child:
              widget.triggerBuilder?.call(context, _toggle) ??
              PressTrigger(
                isOpen: controller.isOpen,
                onPressed: _toggle,
                child: widget.trigger!,
              ),
        ),
      ),
    );
  }
}

/// How far from the bottom start of its trigger a [RefractionDropdownMenu]
/// opens.
@Deprecated('Use sideOffset and align of RefractionDropdownMenu')
class AlignmentOffset {
  /// The gap below the trigger, and the shift along it.
  final Offset offset;

  /// Creates an offset.
  const AlignmentOffset(this.offset);
}
