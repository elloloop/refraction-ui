import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../internal/button_colors.dart';
import '../internal/button_look.dart';
import '../internal/label_tooltip.dart';
import '../internal/menu_host.dart';
import '../internal/menu_look.dart';
import '../internal/pressable.dart';
import '../theme/refraction_component_style.dart';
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

/// The look of a [RefractionSplitButton], down to the pixel.
///
/// What a field leaves out comes from the theme's tokens.
class RefractionSplitButtonStyle
    extends RefractionComponentStyle<RefractionSplitButtonStyle> {
  /// The look of both parts. The corners where they meet stay square, and the
  /// caret has no padding. What it leaves out comes from the theme's
  /// [RefractionButtonStyle].
  final RefractionButtonStyle? button;

  /// The line between the parts, where they have no outline to share. Defaults
  /// to a quarter of the text's colour.
  final Color? dividerColor;

  /// The width of that line.
  final double? dividerWidth;

  /// The width of the caret part. It is as wide as it is high by default.
  final double? caretWidth;

  /// The size of the arrow.
  final double? caretSize;

  /// The tint over the caret part while its menu is open. Defaults to a hint of
  /// the arrow's colour.
  final Color? caretOpenTint;

  /// Creates a style. Everything is optional.
  const RefractionSplitButtonStyle({
    this.button,
    this.dividerColor,
    this.dividerWidth,
    this.caretWidth,
    this.caretSize,
    this.caretOpenTint,
  });

  @override
  RefractionSplitButtonStyle merge(RefractionSplitButtonStyle? other) {
    if (other == null) return this;
    return RefractionSplitButtonStyle(
      button: button?.merge(other.button) ?? other.button,
      dividerColor: dividerColor ?? other.dividerColor,
      dividerWidth: dividerWidth ?? other.dividerWidth,
      caretWidth: caretWidth ?? other.caretWidth,
      caretSize: caretSize ?? other.caretSize,
      caretOpenTint: caretOpenTint ?? other.caretOpenTint,
    );
  }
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

  /// The look of this one split button, before the theme's own style.
  final RefractionSplitButtonStyle? style;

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
    this.style,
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

  RefractionSplitButtonStyle? get _themed =>
      context.refractionTheme.componentStyle<RefractionSplitButtonStyle>();

  RefractionSplitButtonStyle? get _look =>
      widget.style?.merge(_themed) ?? _themed;

  /// The look both parts have in common.
  RefractionButtonStyle? get _button => buttonLook(
    context.refractionTheme,
    [widget.style?.button, _themed?.button],
    widget.variant,
    widget.size,
  );

  double get _height {
    final theme = context.refractionTheme;
    return _button?.height ??
        switch (widget.size) {
          RefractionButtonSize.sm => theme.controlHeightSm,
          RefractionButtonSize.lg => theme.controlHeightLg,
          _ => theme.controlHeightMd,
        };
  }

  /// The caret's painted width. [_caretRoom] is what it takes with the extra
  /// room for a finger.
  double get _caretWidth => _look?.caretWidth ?? _height;

  double get _caretRoom => math.max(_caretWidth, widget.minTapTarget);

  /// The room for a finger above the button, and below it.
  double get _roomAround => math.max(0, (widget.minTapTarget - _height) / 2);

  Widget _part({
    required bool isCaret,
    required VoidCallback? onPressed,
    required bool hovered,
    required bool focused,
    required Widget child,
  }) {
    final theme = context.refractionTheme;
    final type = theme.resolvedTypography;
    final look = _look;
    final button = _button;
    final size = widget.size;
    final height = _height;
    final enabled = onPressed != null;
    final colors = buttonColors(
      widget.variant,
      theme,
      hovered: hovered,
      enabled: enabled,
      style: button,
    );
    final open = isCaret && _menu.controller.isOpen;
    Color ink(double strength) =>
        colors.foreground.withValues(alpha: colors.foreground.a * strength);
    final background = open
        ? Color.alphaBlend(look?.caretOpenTint ?? ink(0.12), colors.background)
        : colors.background;

    final borderWidth = button?.borderWidth ?? theme.borderWidth;
    final outlined = colors.border != null && borderWidth > 0;
    final line = outlined
        ? BorderSide(color: colors.border!, width: borderWidth)
        : BorderSide.none;
    // Square where the parts meet, on the right of the action or on its left.
    final corners =
        button?.borderRadius ?? BorderRadius.circular(theme.radiusMd);
    final ltr = Directionality.of(context) == TextDirection.ltr;
    final borderRadius = isCaret == ltr
        ? BorderRadius.only(
            topRight: corners.topRight,
            bottomRight: corners.bottomRight,
          )
        : BorderRadius.only(
            topLeft: corners.topLeft,
            bottomLeft: corners.bottomLeft,
          );

    final padding =
        button?.padding ??
        switch (size) {
          RefractionButtonSize.sm => EdgeInsets.symmetric(
            horizontal: theme.spacingMd,
            vertical: theme.spacingXs,
          ),
          RefractionButtonSize.lg => EdgeInsets.symmetric(
            horizontal: theme.spacingLg * 2,
            vertical: theme.spacingSm,
          ),
          RefractionButtonSize.icon => EdgeInsets.zero,
          RefractionButtonSize.defaultSize => EdgeInsets.symmetric(
            horizontal: theme.spacingLg,
            vertical: theme.spacingXs,
          ),
        };
    final textStyle =
        switch (size) {
              RefractionButtonSize.sm => type.caption,
              RefractionButtonSize.lg => type.body.apply(fontSizeFactor: 8 / 7),
              _ => type.body,
            }
            .copyWith(
              fontWeight: type.label.fontWeight,
              decoration:
                  widget.variant == RefractionButtonVariant.link && hovered
                  ? TextDecoration.underline
                  : TextDecoration.none,
            )
            .merge(button?.textStyle)
            .copyWith(color: colors.foreground);

    Widget content = DefaultTextStyle.merge(
      style: textStyle,
      child: IconTheme.merge(
        data: IconThemeData(
          size: isCaret ? look?.caretSize ?? 16 : 16,
          color: colors.foreground,
        ),
        child: child,
      ),
    );
    if (isCaret && !outlined) {
      // Without a fill there are no edges for the line to run between, so it is
      // a short one.
      final filled =
          buttonColors(
            widget.variant,
            theme,
            hovered: false,
            enabled: true,
            style: button,
          ).background.a >
          0;
      content = Stack(
        alignment: Alignment.center,
        fit: StackFit.passthrough,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FractionallySizedBox(
              heightFactor: filled ? 1 : 0.5,
              child: SizedBox(
                width: look?.dividerWidth ?? math.max(1, theme.borderWidth),
                child: ColoredBox(color: look?.dividerColor ?? ink(0.25)),
              ),
            ),
          ),
          Center(child: content),
        ],
      );
    } else {
      content = Center(widthFactor: 1, heightFactor: 1, child: content);
    }

    Widget part = Padding(
      // Room for a finger above and below. The parts stay equally high when a
      // label takes more than one line.
      padding: EdgeInsets.symmetric(vertical: _roomAround),
      child: ButtonBox(
        focusRing: focused ? button?.focusRingColor ?? theme.colors.ring : null,
        constraints: BoxConstraints(
          // The caret is as high as the action, whatever the label needs.
          minHeight: isCaret ? double.infinity : height,
          minWidth: isCaret
              ? _caretWidth
              : size == RefractionButtonSize.icon
              ? height
              : 0,
          maxWidth: isCaret ? _caretWidth : double.infinity,
        ),
        padding: isCaret ? null : padding,
        decoration: BoxDecoration(
          color: background,
          borderRadius: borderRadius,
          boxShadow: button?.shadow,
          border: outlined
              ? BorderDirectional(
                  top: line,
                  bottom: line,
                  start: line,
                  // The parts share the edge where they meet: the caret has it.
                  end: isCaret ? line : BorderSide.none,
                )
              : null,
        ),
        child: content,
      ),
    );
    if (isCaret && (button?.shadow?.isNotEmpty ?? false)) {
      // Its shadow would lie on the action, which is painted first.
      part = ClipRect(
        clipper: _OutwardClipper(ltr: ltr),
        child: part,
      );
    }
    return ConstrainedBox(
      constraints: BoxConstraints(minWidth: widget.minTapTarget),
      child: Align(
        // Any extra room for a finger is on the outer side, never between the
        // two parts.
        alignment: isCaret
            ? AlignmentDirectional.centerStart
            : AlignmentDirectional.centerEnd,
        widthFactor: 1,
        heightFactor: 1,
        child: part,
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

    final look = MenuLook.of(context);

    return MenuAnchor(
      controller: _menu.controller,
      childFocusNode: _caretFocus,
      // Without this a menu ignores its width.
      crossAxisUnconstrained: false,
      style: look
          .menuStyle(width)
          .copyWith(
            alignment: alignment,
            maximumSize: WidgetStatePropertyAll(Size(width, double.infinity)),
          ),
      // The surface draws its own shadow, outside of its box.
      clipBehavior: Clip.none,
      // As far from the button one sees as every menu is from its trigger.
      alignmentOffset: Offset(shift, look.theme.spacingXs - _roomAround),
      onOpen: () => _onOpenChanged(true),
      onClose: () => _onOpenChanged(false),
      menuChildren: _menu.rows(context, widget.items),
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          // The action gives the height, and the caret fills it.
          child: Stack(
            children: [
              Padding(
                padding: EdgeInsetsDirectional.only(end: _caretRoom),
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
              PositionedDirectional(
                top: 0,
                bottom: 0,
                end: 0,
                width: _caretRoom,
                child: LabelTooltip(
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
                          hovered: hovered,
                          focused: focused,
                          child: const ExcludeSemantics(
                            child: Icon(Icons.keyboard_arrow_down),
                          ),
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

/// Lets everything through but what lies before the caret's start.
class _OutwardClipper extends CustomClipper<Rect> {
  final bool ltr;

  const _OutwardClipper({required this.ltr});

  @override
  Rect getClip(Size size) {
    const far = 1000.0;
    return Rect.fromLTRB(
      ltr ? 0 : -far,
      -far,
      ltr ? size.width + far : size.width,
      size.height + far,
    );
  }

  @override
  bool shouldReclip(_OutwardClipper oldClipper) => oldClipper.ltr != ltr;
}
