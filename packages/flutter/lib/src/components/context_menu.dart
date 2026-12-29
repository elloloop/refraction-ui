import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../internal/focus_ring.dart';
import '../internal/menu_host.dart';
import '../internal/menu_align.dart';
import '../internal/menu_look.dart';
import '../internal/touch_hold.dart';
import '../theme/refraction_theme.dart';
import 'dropdown_menu.dart';
import 'placement.dart';
import '../internal/line_icons.dart';

/// Says that [child] is on or off, or one of a set.
Widget _checkable({
  required bool checked,
  required Widget child,
  bool exclusive = false,
}) => MergeSemantics(
  child: Semantics(
    checked: checked,
    inMutuallyExclusiveGroup: exclusive ? true : null,
    child: child,
  ),
);

/// An action of a [RefractionContextMenu], the same as a
/// [RefractionDropdownItem].
///
/// ```dart
/// RefractionContextMenuItem(
///   label: 'Delete',
///   destructive: true,
///   onSelected: delete,
/// )
/// ```
class RefractionContextMenuItem extends RefractionDropdownEntry
    implements MenuEntryLabel {
  @override
  final String label;

  /// Before the label.
  final Widget? icon;

  /// The keys that do the same, as text.
  final String? shortcut;

  /// Whether it cannot be chosen.
  final bool disabled;

  /// Marks an action that cannot be undone.
  final bool destructive;

  /// Indents the label to line up with checkable rows.
  final bool inset;

  /// What choosing it does.
  final VoidCallback? onSelected;

  /// Creates an action.
  const RefractionContextMenuItem({
    required this.label,
    this.icon,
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

/// A row of a menu that is on or off.
///
/// ```dart
/// RefractionContextMenuCheckboxItem(
///   label: 'Show hidden files',
///   checked: showHidden,
///   onChanged: (value) => setState(() => showHidden = value),
/// )
/// ```
class RefractionContextMenuCheckboxItem extends RefractionDropdownEntry
    implements MenuEntryLabel {
  @override
  final String label;

  /// Whether it is on.
  final bool checked;

  /// Called with the value it would change to.
  final ValueChanged<bool>? onChanged;

  /// The keys that do the same, as text.
  final String? shortcut;

  /// Whether it cannot be changed.
  final bool disabled;

  /// Creates a row that is on or off.
  const RefractionContextMenuCheckboxItem({
    required this.label,
    required this.checked,
    required this.onChanged,
    this.shortcut,
    this.disabled = false,
  });

  @override
  List<Widget> build(BuildContext context) => [
    _checkable(
      checked: checked,
      child: MenuButtonRow(
        label: label,
        icon: checked
            ? const MenuIndicator(RefractionIcons.check)
            : const SizedBox.shrink(),
        shortcut: shortcut,
        onPressed: disabled || onChanged == null
            ? null
            : () => onChanged!(!checked),
      ),
    ),
  ];
}

/// One choice of a set: the one whose [value] equals [groupValue] is marked.
///
/// ```dart
/// for (final size in ['Small', 'Large'])
///   RefractionContextMenuRadioItem<String>(
///     label: size,
///     value: size,
///     groupValue: chosen,
///     onChanged: (value) => setState(() => chosen = value),
///   )
/// ```
class RefractionContextMenuRadioItem<T> extends RefractionDropdownEntry
    implements MenuEntryLabel {
  @override
  final String label;

  /// What this row chooses.
  final T value;

  /// What is chosen now.
  final T? groupValue;

  /// Called with [value] when the row is chosen.
  final ValueChanged<T>? onChanged;

  /// The keys that do the same, as text.
  final String? shortcut;

  /// Whether it cannot be chosen.
  final bool disabled;

  /// Creates a choice.
  const RefractionContextMenuRadioItem({
    required this.label,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.shortcut,
    this.disabled = false,
  });

  @override
  List<Widget> build(BuildContext context) => [
    _checkable(
      checked: value == groupValue,
      exclusive: true,
      child: MenuButtonRow(
        label: label,
        icon: value == groupValue
            ? const MenuIndicator(RefractionIcons.dot, size: 8)
            : const SizedBox.shrink(),
        shortcut: shortcut,
        onPressed: disabled || onChanged == null
            ? null
            : () => onChanged!(value),
      ),
    ),
  ];
}

/// A menu of actions for [child], opened where it is asked for.
///
/// A secondary click opens it at the pointer, a long press at the finger, and
/// the Menu key or Shift+F10 under [child] while something in it has the focus.
/// A screen reader opens it with its long press. The menu takes the entries of
/// [RefractionDropdownMenu], so one list serves both.
///
/// Escape or a press outside close it and the focus returns. Typing the start
/// of a label moves to that row.
///
/// On the web the browser's own menu also opens unless the app has called
/// `BrowserContextMenu.disableContextMenu()`.
///
/// ```dart
/// RefractionContextMenu(
///   items: [
///     RefractionDropdownItem(label: 'Rename', onSelected: rename),
///     const RefractionDropdownDivider(),
///     RefractionContextMenuItem(
///       label: 'Delete',
///       destructive: true,
///       onSelected: delete,
///     ),
///   ],
///   child: const Text('notes.txt'),
/// )
/// ```
class RefractionContextMenu extends StatefulWidget {
  /// What the menu is about.
  final Widget child;

  /// The rows.
  final List<RefractionDropdownEntry> items;

  /// Whether it opens.
  final bool enabled;

  /// Whether [child] takes the keyboard's focus itself. Turn it off when
  /// [child] already holds something that does.
  final bool focusable;

  /// The least width of the menu. By default it is that of the menu style, or
  /// 160 pixels.
  final double? width;

  /// How long a finger or a pen rests before the menu opens. 500 milliseconds
  /// by default.
  final Duration longPressDelay;

  /// What a screen reader calls opening the menu.
  final String openMenuHint;

  /// What a screen reader calls the menu.
  final String? semanticLabel;

  /// Called when the menu opens and closes.
  final ValueChanged<bool>? onOpenChanged;

  /// The look of this one menu, before the theme's own menu style. One
  /// [RefractionComponentStyle] serves every menu.
  final RefractionMenuStyle? style;

  /// Creates a menu for [child].
  const RefractionContextMenu({
    super.key,
    required this.child,
    required this.items,
    this.enabled = true,
    this.focusable = true,
    this.width,
    this.longPressDelay = kLongPressTimeout,
    this.openMenuHint = 'Open menu',
    this.semanticLabel,
    this.onOpenChanged,
    this.style,
  }) : assert(width == null || width > 0, 'width must be more than 0');

  @override
  State<RefractionContextMenu> createState() => _RefractionContextMenuState();
}

class _RefractionContextMenuState extends State<RefractionContextMenu> {
  final _menuFocus = FocusNode(skipTraversal: true);
  final _targetFocus = FocusNode();
  late final _menu = MenuHost(anchorFocus: _menuFocus);
  final _align = MenuAlign(atPoint: true);

  /// Where the menu opens, from the top left of the child.
  Offset _point = Offset.zero;
  bool _showFocus = false;

  @override
  void didUpdateWidget(RefractionContextMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && _menu.controller.isOpen) _menu.controller.close();
  }

  @override
  void dispose() {
    _menu.dispose();
    _menuFocus.dispose();
    _targetFocus.dispose();
    super.dispose();
  }

  void _openAt(Offset point, {bool focusFirst = false}) {
    if (!widget.enabled || widget.items.isEmpty) return;
    // A menu that is open moves: shut it so that it is placed again.
    if (_menu.controller.isOpen) _menu.controller.close();
    setState(() => _point = point);
    _menu.open(focusFirst: focusFirst);
  }

  /// Under the start of the child, as a keyboard has no pointer.
  void _openUnderChild() {
    final size = context.size!;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    _openAt(Offset(rtl ? size.width : 0, size.height), focusFirst: true);
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || !widget.enabled) {
      return KeyEventResult.ignored;
    }
    final asked =
        event.logicalKey == LogicalKeyboardKey.contextMenu ||
        (event.logicalKey == LogicalKeyboardKey.f10 &&
            HardwareKeyboard.instance.isShiftPressed);
    if (!asked) return KeyEventResult.ignored;
    _openUnderChild();
    return KeyEventResult.handled;
  }

  void _onClose() {
    _menu.restoreFocus();
    widget.onOpenChanged?.call(false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final look = MenuLook.of(context, widget.style);
    final enabled = widget.enabled && widget.items.isNotEmpty;
    final media = MediaQuery.of(context);

    final target = Semantics(
      onLongPress: enabled ? _openUnderChild : null,
      onLongPressHint: enabled ? widget.openMenuHint : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onSecondaryTapUp: enabled
            ? (details) => _openAt(details.localPosition)
            : null,
        child: TouchHold(
          delay: widget.longPressDelay,
          onHeld: enabled ? _openAt : null,
          child: widget.child,
        ),
      ),
    );

    return MenuStyleScope(
      style: widget.style,
      child: Stack(
        fit: StackFit.passthrough,
        clipBehavior: Clip.none,
        children: [
          Focus(
            canRequestFocus: false,
            skipTraversal: true,
            includeSemantics: false,
            onKeyEvent: _onKeyEvent,
            child: FocusableActionDetector(
              enabled: enabled && widget.focusable,
              focusNode: _targetFocus,
              includeFocusSemantics: widget.focusable,
              onShowFocusHighlight: (shown) =>
                  setState(() => _showFocus = shown),
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration:
                    focusRing(
                      shown: _showFocus,
                      color: theme.colors.ring,
                      width: theme.focusRingWidth,
                      borderRadius: BorderRadius.circular(theme.radiusMd),
                    ) ??
                    const BoxDecoration(),
                child: target,
              ),
            ),
          ),
          // The menu hangs from a point of its own, so that at the window's
          // edges it moves around that point, and not around the child.
          Positioned(
            left: _point.dx,
            top: _point.dy,
            // The menu keeps clear of what counts as covered, here also the
            // window's edges, and turns upwards where it would cross them.
            child: MediaQuery(
              data: media.copyWith(
                padding: media.padding + const EdgeInsets.all(MenuAlign.margin),
              ),
              child: MenuAnchor(
                controller: _menu.controller,
                style: look.menuStyle(
                  widget.width ?? look.width,
                  alignment: _align.alignment(
                    RefractionPlacementAlign.start,
                    Directionality.of(context),
                  ),
                ),
                // The surface draws its own shadow, outside of its box.
                clipBehavior: Clip.none,
                childFocusNode: _menuFocus,
                // Without this a menu ignores its width.
                crossAxisUnconstrained: false,
                onOpen: () => widget.onOpenChanged?.call(true),
                onClose: _onClose,
                menuChildren: [
                  _align.probe,
                  ..._menu.rows(
                    context,
                    widget.items,
                    label: widget.semanticLabel,
                  ),
                ],
                child: Focus(
                  focusNode: _menuFocus,
                  includeSemantics: false,
                  onKeyEvent: (_, event) => _menu.onAnchorKey(event),
                  child: const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
