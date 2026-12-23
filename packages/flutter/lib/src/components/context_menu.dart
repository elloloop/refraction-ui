import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../internal/menu_host.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'dropdown_menu.dart';

Widget _menuRow(
  BuildContext context, {
  required String label,
  required bool disabled,
  required VoidCallback? onPressed,
  Widget? leading,
  String? shortcut,
  Color Function(RefractionThemeData theme)? color,
  bool? checked,
  bool exclusive = false,
}) {
  final theme = context.refractionTheme;
  final colors = theme.colors;
  final foreground = disabled
      ? colors.mutedForeground
      : color?.call(theme) ?? colors.foreground;
  final button = MenuItemButton(
    onPressed: disabled ? null : onPressed,
    leadingIcon: leading == null
        ? null
        : ExcludeSemantics(
            child: SizedBox.square(
              dimension: 16,
              child: IconTheme.merge(
                data: IconThemeData(size: 16, color: foreground),
                child: leading,
              ),
            ),
          ),
    trailingIcon: shortcut == null
        ? null
        : Text(
            shortcut,
            style: theme.textStyle.copyWith(
              color: colors.mutedForeground,
              fontSize: 12,
            ),
          ),
    style:
        MenuItemButton.styleFrom(
          foregroundColor: foreground,
          disabledForegroundColor: colors.mutedForeground,
          textStyle: theme.textStyle.copyWith(fontSize: 14),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        ).copyWith(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) =>
                states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.focused)
                ? color == null
                      ? colors.accent
                      : foreground.withValues(alpha: 0.1)
                : Colors.transparent,
          ),
        ),
    child: Text(label),
  );
  if (checked == null) return button;
  return MergeSemantics(
    child: Semantics(
      checked: checked,
      inMutuallyExclusiveGroup: exclusive ? true : null,
      child: button,
    ),
  );
}

/// An action of a [RefractionContextMenu] with a tone or an indent, for what
/// [RefractionDropdownItem] does not say.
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
    _menuRow(
      context,
      label: label,
      disabled: disabled,
      onPressed: onSelected,
      leading: icon ?? (inset ? const SizedBox.shrink() : null),
      shortcut: shortcut,
      color: destructive ? (theme) => theme.colors.destructive : null,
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
    _menuRow(
      context,
      label: label,
      disabled: disabled,
      onPressed: onChanged == null ? null : () => onChanged!(!checked),
      leading: checked ? const Icon(Icons.check) : const SizedBox.shrink(),
      shortcut: shortcut,
      checked: checked,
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

  /// Whether it cannot be chosen.
  final bool disabled;

  /// Creates a choice.
  const RefractionContextMenuRadioItem({
    required this.label,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.disabled = false,
  });

  @override
  List<Widget> build(BuildContext context) => [
    _menuRow(
      context,
      label: label,
      disabled: disabled,
      onPressed: onChanged == null ? null : () => onChanged!(value),
      leading: value == groupValue
          ? const Icon(Icons.circle, size: 8)
          : const SizedBox.shrink(),
      checked: value == groupValue,
      exclusive: true,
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

  /// The least width of the menu.
  final double width;

  /// What a screen reader calls opening the menu.
  final String openMenuHint;

  /// Called when the menu opens and closes.
  final ValueChanged<bool>? onOpenChanged;

  /// Creates a menu for [child].
  const RefractionContextMenu({
    super.key,
    required this.child,
    required this.items,
    this.enabled = true,
    this.focusable = true,
    this.width = 200,
    this.openMenuHint = 'Open menu',
    this.onOpenChanged,
  }) : assert(width > 0, 'width must be more than 0');

  @override
  State<RefractionContextMenu> createState() => _RefractionContextMenuState();
}

class _RefractionContextMenuState extends State<RefractionContextMenu> {
  final _menuFocus = FocusNode(skipTraversal: true);
  final _targetFocus = FocusNode();
  late final _menu = MenuHost(anchorFocus: _menuFocus);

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
    final enabled = widget.enabled && widget.items.isNotEmpty;

    final target = Semantics(
      onLongPress: enabled ? _openUnderChild : null,
      onLongPressHint: enabled ? widget.openMenuHint : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onSecondaryTapUp: enabled
            ? (details) => _openAt(details.localPosition)
            : null,
        child: GestureDetector(
          excludeFromSemantics: true,
          supportedDevices: const {
            PointerDeviceKind.touch,
            PointerDeviceKind.stylus,
            PointerDeviceKind.invertedStylus,
          },
          onLongPressStart: enabled
              ? (details) => _openAt(details.localPosition)
              : null,
          child: widget.child,
        ),
      ),
    );

    return _menu.themed(
      context,
      width: widget.width,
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
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(theme.radiusMd),
                  border: _showFocus
                      ? Border.all(color: theme.colors.ring, width: 2)
                      : null,
                ),
                child: target,
              ),
            ),
          ),
          // The menu hangs from a point of its own, so that at the window's
          // edges it moves around that point, and not around the child.
          Positioned(
            left: _point.dx,
            top: _point.dy,
            child: MenuAnchor(
              controller: _menu.controller,
              childFocusNode: _menuFocus,
              // Without this a menu ignores its width.
              crossAxisUnconstrained: false,
              onOpen: () => widget.onOpenChanged?.call(true),
              onClose: _onClose,
              menuChildren: _menu.rows(context, widget.items),
              child: Focus(
                focusNode: _menuFocus,
                includeSemantics: false,
                onKeyEvent: (_, event) => _menu.onAnchorKey(event),
                child: const SizedBox.shrink(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
