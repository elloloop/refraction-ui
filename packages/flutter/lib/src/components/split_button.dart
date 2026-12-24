import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../internal/button_colors.dart';
import '../internal/label_tooltip.dart';
import '../internal/menu_host.dart';
import '../internal/pressable.dart';
import '../theme/refraction_theme.dart';
import 'button.dart';
import 'dropdown_menu.dart';

/// Where the menu of a [RefractionSplitButton] lines up with the button.
enum RefractionSplitButtonMenuAlign {
  /// The menu starts where the button starts.
  start,

  /// The menu is centred under the button.
  center,

  /// The menu ends where the button ends.
  end,
}

/// A main action joined to a caret that opens a menu of other actions.
///
/// The two parts are separate buttons, each with its own name: [child] names
/// the action and [menuLabel] the caret. Enter, Space or the Down key on the
/// caret open the menu; Escape or a press outside close it.
///
/// ```dart
/// RefractionSplitButton(
///   onPressed: save,
///   items: [
///     RefractionDropdownItem(label: 'Save a copy', onSelected: saveCopy),
///   ],
///   child: const Text('Save'),
/// )
/// ```
///
/// See also:
///
///  * [RefractionButton], a single action.
///  * [RefractionDropdownMenu], a menu without a main action.
class RefractionSplitButton extends StatefulWidget {
  /// The main action's content, usually a [Text].
  final Widget child;

  /// What the main action does. Without it that part is disabled.
  final VoidCallback? onPressed;

  /// The other actions. Without any the caret is disabled.
  final List<RefractionDropdownEntry> items;

  /// The colours of both parts.
  final RefractionButtonVariant variant;

  /// The height and padding of both parts.
  final RefractionButtonSize size;

  /// Turns both parts off and closes the menu.
  final bool enabled;

  /// Whether the caret answers while the button is [enabled].
  final bool menuEnabled;

  /// The caret's name, for a screen reader and its tooltip. A blank one falls
  /// back to the default.
  final String menuLabel;

  /// Where the menu lines up, following the reading direction.
  final RefractionSplitButtonMenuAlign menuAlign;

  /// The menu's width.
  final double menuWidth;

  /// The least width and height of each part that answer to a press.
  final double minTapTarget;

  /// Called when the menu opens and closes.
  final ValueChanged<bool>? onOpenChanged;

  /// Creates a split button.
  const RefractionSplitButton({
    super.key,
    required this.child,
    required this.onPressed,
    required this.items,
    this.variant = RefractionButtonVariant.primary,
    this.size = RefractionButtonSize.defaultSize,
    this.enabled = true,
    this.menuEnabled = true,
    this.menuLabel = 'More options',
    this.menuAlign = RefractionSplitButtonMenuAlign.end,
    this.menuWidth = 220,
    this.minTapTarget = 44,
    this.onOpenChanged,
  }) : assert(menuWidth > 0, 'menuWidth must be more than 0'),
       assert(minTapTarget >= 0, 'minTapTarget must not be negative');

  @override
  State<RefractionSplitButton> createState() => _RefractionSplitButtonState();
}

class _RefractionSplitButtonState extends State<RefractionSplitButton> {
  final _caretFocus = FocusNode();
  late final _menu = MenuHost(anchorFocus: _caretFocus);

  bool get _menuUsable =>
      widget.enabled && widget.menuEnabled && widget.items.isNotEmpty;

  @override
  void didUpdateWidget(RefractionSplitButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A disabled caret can no longer close its menu.
    if (!_menuUsable && _menu.controller.isOpen) _menu.controller.close();
  }

  @override
  void dispose() {
    _menu.dispose();
    _caretFocus.dispose();
    super.dispose();
  }

  void _onOpenChanged(bool open) {
    if (!open) _menu.restoreFocus();
    if (mounted) setState(() {});
    widget.onOpenChanged?.call(open);
  }

  /// A press on the caret opens the menu or shuts it. From the keyboard the
  /// first row takes the focus.
  void _toggle() {
    if (_menu.controller.isOpen) {
      _menu.controller.close();
    } else {
      _menu.open(
        focusFirst:
            FocusManager.instance.highlightMode ==
                FocusHighlightMode.traditional &&
            _caretFocus.hasPrimaryFocus,
      );
    }
  }

  KeyEventResult _onCaretKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (_menu.controller.isOpen) return _menu.onAnchorKey(event);
    if (_menuUsable && event.logicalKey == LogicalKeyboardKey.arrowDown) {
      _menu.open(focusFirst: true);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Widget _part({
    required bool isCaret,
    required VoidCallback? onPressed,
    required bool hovered,
    required bool focused,
    required Widget child,
  }) {
    final theme = context.refractionTheme;
    final size = widget.size;
    final height = switch (size) {
      RefractionButtonSize.sm => theme.controlHeightSm,
      RefractionButtonSize.lg => theme.controlHeightLg,
      _ => theme.controlHeightMd,
    };
    final padding = switch (size) {
      RefractionButtonSize.sm => theme.spacingMd,
      RefractionButtonSize.lg => 32.0,
      RefractionButtonSize.icon => 0.0,
      RefractionButtonSize.defaultSize => theme.spacingLg,
    };
    final enabled = onPressed != null;
    final colors = buttonColors(
      widget.variant,
      theme.colors,
      hovered: hovered,
      enabled: enabled,
    );
    final outlined = colors.border != null;
    final line = BorderSide(color: colors.border ?? Colors.transparent);
    // The parts share one edge where they meet: the caret draws it.
    final border = focused
        ? Border.all(color: theme.colors.ring, width: 2)
        : BorderDirectional(
            top: outlined ? line : BorderSide.none,
            bottom: outlined ? line : BorderSide.none,
            start: isCaret
                ? BorderSide(
                    color:
                        colors.border ??
                        colors.foreground.withValues(
                          alpha: colors.foreground.a * 0.25,
                        ),
                  )
                : outlined
                ? line
                : BorderSide.none,
            end: isCaret && outlined ? line : BorderSide.none,
          );
    final radius = Radius.circular(theme.radiusMd);

    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: widget.minTapTarget,
        minHeight: widget.minTapTarget,
      ),
      child: Align(
        // Any extra room for a finger is on the outer side, never between the
        // two parts.
        alignment: isCaret
            ? AlignmentDirectional.centerStart
            : AlignmentDirectional.centerEnd,
        widthFactor: 1,
        heightFactor: 1,
        child: Container(
          constraints: BoxConstraints(
            minHeight: height,
            minWidth: isCaret || size == RefractionButtonSize.icon ? height : 0,
          ),
          padding: EdgeInsets.symmetric(horizontal: isCaret ? 0 : padding),
          decoration: BoxDecoration(
            color: colors.background,
            borderRadius: BorderRadiusDirectional.horizontal(
              start: isCaret ? Radius.zero : radius,
              end: isCaret ? radius : Radius.zero,
            ),
            border: border,
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: IconTheme.merge(
              data: IconThemeData(size: 16, color: colors.foreground),
              child: DefaultTextStyle(
                style: theme.textStyle.copyWith(
                  color: colors.foreground,
                  fontSize: switch (size) {
                    RefractionButtonSize.sm => 12,
                    RefractionButtonSize.lg => 16,
                    _ => 14,
                  },
                  fontWeight: FontWeight.w500,
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final onPressed = widget.enabled ? widget.onPressed : null;
    final onCaret = _menuUsable ? _toggle : null;
    final label = widget.menuLabel.trim().isEmpty
        ? 'More options'
        : widget.menuLabel;
    final open = _menu.controller.isOpen;
    final width = widget.menuWidth;
    final (alignment, shift) = switch (widget.menuAlign) {
      RefractionSplitButtonMenuAlign.start => (
        AlignmentDirectional.bottomStart,
        0.0,
      ),
      RefractionSplitButtonMenuAlign.center => (
        AlignmentDirectional.bottomCenter,
        -width / 2,
      ),
      RefractionSplitButtonMenuAlign.end => (
        AlignmentDirectional.bottomEnd,
        -width,
      ),
    };

    return _menu.themed(
      context,
      width: width,
      child: MenuAnchor(
        controller: _menu.controller,
        childFocusNode: _caretFocus,
        // Without this a menu ignores its width.
        crossAxisUnconstrained: false,
        style: MenuStyle(
          alignment: alignment,
          maximumSize: WidgetStatePropertyAll(Size(width, double.infinity)),
        ),
        alignmentOffset: Offset(shift, 0),
        onOpen: () => _onOpenChanged(true),
        onClose: () => _onOpenChanged(false),
        menuChildren: _menu.rows(context, widget.items),
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Pressable(
                  onPressed: onPressed,
                  builder: (context, hovered, focused) => _part(
                    isCaret: false,
                    onPressed: onPressed,
                    hovered: hovered,
                    focused: focused,
                    child: widget.child,
                  ),
                ),
              ),
              LabelTooltip(
                label: label,
                enabled: onCaret != null && !open,
                child: Focus(
                  canRequestFocus: false,
                  skipTraversal: true,
                  includeSemantics: false,
                  onKeyEvent: _onCaretKey,
                  child: Pressable(
                    focusNode: _caretFocus,
                    onPressed: onCaret,
                    builder: (context, hovered, focused) => Semantics(
                      label: label,
                      expanded: open,
                      child: _part(
                        isCaret: true,
                        onPressed: onCaret,
                        hovered: hovered || open,
                        focused: focused,
                        child: const ExcludeSemantics(
                          child: Icon(Icons.keyboard_arrow_down),
                        ),
                      ),
                    ),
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
