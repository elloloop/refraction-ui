import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../internal/button_colors.dart';
import '../internal/button_look.dart';
import '../internal/button_parts.dart';
import '../internal/label_tooltip.dart';
import '../internal/menu_align.dart';
import '../internal/menu_host.dart';
import '../internal/menu_look.dart';
import '../internal/pressable.dart';
import '../internal/theme_measures.dart';
import '../internal/touch_area.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'button.dart';
import 'dropdown_menu.dart';
import 'placement.dart';
import 'shortcut_listener.dart';
import '../internal/line_icons.dart';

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

  /// The gap between the part with the keyboard's focus and its ring, which
  /// keeps the ring apart from the other part. Defaults to the page's fill.
  final Color? ringGapColor;

  /// Creates a style. Everything is optional.
  const RefractionSplitButtonStyle({
    this.button,
    this.dividerColor,
    this.dividerWidth,
    this.caretWidth,
    this.caretSize,
    this.caretOpenTint,
    this.ringGapColor,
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
      ringGapColor: ringGapColor ?? other.ringGapColor,
    );
  }
}

/// A main action joined to a caret that opens a menu of other actions.
///
/// The two parts are separate buttons, each with its own name: [child] names
/// the action and [menuLabel] the caret. Enter, Space or the Down key on the
/// caret open the menu; Escape or a press outside close it.
///
/// With [isLoading] a spinner is in the place of the action's words. Give
/// [isOpen] to keep the state of the menu in the app.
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

  /// Whether a spinner is in the place of the main action's [child]. The action
  /// takes no press meanwhile, and keeps its width and the focus. The caret
  /// still answers, unless [menuEnabled] is false.
  final bool isLoading;

  /// The words beside that spinner, such as "Saving…".
  final String? loadingLabel;

  /// The keys that press the main action, as in [RefractionButton.shortcut].
  final String? shortcut;

  /// In place of [shortcut]: a common action with its usual keys.
  final RefractionShortcutAction? action;

  /// Whether the caret answers while the button is [enabled].
  final bool menuEnabled;

  /// Whether the menu is open, for an app that keeps this itself and changes it
  /// in [onOpenChanged]. Without it the button does.
  final bool? isOpen;

  /// Whether the menu is open at first. Only used if [isOpen] is null.
  final bool defaultOpen;

  /// The caret's name, for a screen reader and its tooltip. A blank one falls
  /// back to the default.
  final String menuLabel;

  /// Drawn on the caret in place of its arrow.
  final Widget? caret;

  /// Where the menu lines up, following the reading direction.
  final RefractionSplitButtonMenuAlign menuAlign;

  /// The least width of the menu. The default is that of every menu, 160 or what
  /// the theme's [RefractionMenuStyle.width] says.
  final double? menuWidth;

  /// The least width and height of each part that answer to a press.
  final double minTapTarget;

  /// Called when the menu opens and closes, or with [isOpen] when a press asks
  /// for it.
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
    this.isLoading = false,
    this.loadingLabel,
    this.shortcut,
    this.action,
    this.menuEnabled = true,
    this.isOpen,
    this.defaultOpen = false,
    this.menuLabel = 'More options',
    this.caret,
    this.menuAlign = RefractionSplitButtonMenuAlign.end,
    this.menuWidth,
    this.minTapTarget = 44,
    this.onOpenChanged,
    this.style,
  }) : assert(
         menuWidth == null || menuWidth > 0,
         'menuWidth must be more than 0',
       ),
       assert(minTapTarget >= 0, 'minTapTarget must not be negative');

  @override
  State<RefractionSplitButton> createState() => _RefractionSplitButtonState();
}

class _RefractionSplitButtonState extends State<RefractionSplitButton> {
  final _caretFocus = FocusNode();
  late final _menu = MenuHost(anchorFocus: _caretFocus);
  final _align = MenuAlign();

  /// What the app knows of the menu.
  late bool _told = _menuUsable && (widget.isOpen ?? widget.defaultOpen);

  /// Whether the next opening came from the keyboard.
  bool _focusFirst = false;

  /// Whether the focus ring is around the main action.
  bool _actionRing = false;

  bool get _menuUsable =>
      widget.enabled && widget.menuEnabled && widget.items.isNotEmpty;

  @override
  void initState() {
    super.initState();
    if (_told) _follow(true);
  }

  @override
  void didUpdateWidget(RefractionSplitButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _told = widget.isOpen ?? _told;
    _follow();
  }

  /// Opens or closes the menu as the widget says, or as [open] does where it
  /// leaves that to the menu. After the frame, as the app may rebuild when it
  /// hears of it.
  void _follow([bool? open]) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final shown = _menu.controller.isOpen;
      // A disabled caret can no longer close its menu.
      final wanted = _menuUsable && (widget.isOpen ?? open ?? shown);
      if (wanted == shown) return;
      if (wanted) {
        _menu.open(focusFirst: _focusFirst);
      } else {
        _menu.controller.close();
      }
    });
  }

  @override
  void dispose() {
    _menu.dispose();
    _caretFocus.dispose();
    super.dispose();
  }

  void _onOpenChanged(bool open) {
    if (!open) _menu.restoreFocus();
    _focusFirst = false;
    if (mounted) setState(() {});
    if (open == _told) return;
    _told = open;
    widget.onOpenChanged?.call(open);
    // The app may have said no.
    if (widget.isOpen case final wanted?) {
      _told = wanted;
      _follow();
    }
  }

  /// Opens the menu, or asks the app to.
  void _open({required bool focusFirst}) {
    if (widget.isOpen == null) {
      _menu.open(focusFirst: focusFirst);
    } else {
      _focusFirst = focusFirst;
      widget.onOpenChanged?.call(true);
    }
  }

  /// A press on the caret opens the menu or shuts it. From the keyboard the
  /// first row takes the focus.
  void _toggle() {
    if (_menu.controller.isOpen) {
      _menu.controller.close();
    } else {
      _open(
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
      _open(focusFirst: true);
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
    return _button?.height ?? widget.size.heightIn(theme);
  }

  double get _caretWidth => _look?.caretWidth ?? _height;

  Widget _part({
    required bool isCaret,
    required VoidCallback? onPressed,
    required bool hovered,
    required bool focused,
    required Widget child,
  }) {
    final theme = context.refractionTheme;
    final look = _look;
    final button = _button;
    final size = widget.size;
    final height = _height;
    final loading = !isCaret && widget.isLoading;
    final enabled = onPressed != null && !loading;
    final colors = buttonColors(
      widget.variant,
      theme,
      hovered: hovered,
      // A part fades as one piece below, not colour by colour.
      enabled: true,
      style: button,
    );
    final open = isCaret && _menu.controller.isOpen;
    Color ink(double strength) =>
        colors.foreground.withValues(alpha: colors.foreground.a * strength);
    final background = open
        ? Color.alphaBlend(look?.caretOpenTint ?? ink(0.12), colors.background)
        : colors.background;

    final borderWidth = button?.borderWidth ?? theme.lineWidth;
    final outlined = colors.border != null && borderWidth > 0;
    final shadow = button?.shadow ?? widget.variant.shadowIn(theme);
    final line = outlined
        ? BorderSide(color: colors.border!, width: borderWidth)
        : BorderSide.none;
    // Square where the parts meet, on the right of the action or on its left.
    final corners =
        button?.borderRadius ?? BorderRadius.circular(theme.buttonRadius);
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

    final textStyle = size
        .textIn(theme)
        .copyWith(
          decoration: widget.variant == RefractionButtonVariant.link && hovered
              ? TextDecoration.underline
              : null,
        )
        .merge(button?.textStyle)
        .copyWith(color: colors.foreground);
    final iconSize = isCaret ? look?.caretSize ?? 16 : button?.iconSize ?? 16;

    Widget content = DefaultTextStyle.merge(
      style: textStyle,
      // Words that need more than one line are centred, as a button's are.
      textAlign: TextAlign.center,
      child: IconTheme.merge(
        data: IconThemeData(size: iconSize, color: colors.foreground),
        child: ButtonContent(
          isLoading: loading,
          loadingLabel: widget.loadingLabel,
          square: size.isSquare,
          iconSize: iconSize,
          gap: button?.gap,
          color: colors.foreground,
          child: child,
        ),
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
                width: look?.dividerWidth ?? theme.lineWidth,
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

    Widget part = Opacity(
      opacity: enabled ? 1 : button?.disabledOpacity ?? theme.disabledOpacity,
      child: ButtonBox(
        focusRing: focused ? button?.focusRingColor ?? theme.colors.ring : null,
        // The ring lies over the other part, often in the colour of its fill.
        ringGapColor: look?.ringGapColor ?? theme.colors.background,
        constraints: BoxConstraints(
          // The caret is as high as the action, whatever the label needs.
          minHeight: isCaret ? double.infinity : height,
          minWidth: isCaret
              ? _caretWidth
              : size.isSquare
              ? height
              : 0,
          maxWidth: isCaret ? _caretWidth : double.infinity,
        ),
        padding: isCaret ? null : button?.padding ?? size.paddingIn(theme),
        decoration: BoxDecoration(
          color: background,
          borderRadius: borderRadius,
          // The part with the ring is in front, and its shadow would lie on the
          // other one.
          boxShadow: focused ? null : shadow,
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
    if (isCaret && (shadow?.isNotEmpty ?? false)) {
      // Its shadow would lie on the action, which is painted first.
      part = ClipRect(
        clipper: _OutwardClipper(ltr: ltr, off: focused),
        child: part,
      );
    }
    return part;
  }

  @override
  Widget build(BuildContext context) {
    final onPressed = widget.enabled ? widget.onPressed : null;
    final onCaret = _menuUsable ? _toggle : null;
    final label = widget.menuLabel.trim().isEmpty
        ? 'More options'
        : widget.menuLabel;
    final open = _menu.controller.isOpen;

    final action = Padding(
      key: const ValueKey('action'),
      padding: EdgeInsetsDirectional.only(end: _caretWidth),
      child: ButtonShortcut(
        shortcut: widget.shortcut,
        action: widget.action,
        onPressed: widget.isLoading ? null : onPressed,
        inset: widget.size.isSquare
            ? context.refractionTheme.spacingSm
            : context.refractionTheme.spacingLg,
        child: Pressable(
          onPressed: onPressed,
          busy: widget.enabled && widget.isLoading,
          semanticHint: onPressed == null || widget.isLoading
              ? null
              : ButtonShortcut.hintOf(widget.shortcut, widget.action),
          onFocusShown: (shown) => setState(() => _actionRing = shown),
          builder: (context, hovered, focused) => Semantics(
            label: widget.isLoading ? widget.loadingLabel : null,
            child: _part(
              isCaret: false,
              onPressed: onPressed,
              hovered: hovered,
              focused: focused,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
    final caret = PositionedDirectional(
      key: const ValueKey('caret'),
      top: 0,
      bottom: 0,
      end: 0,
      width: _caretWidth,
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
                child: ExcludeSemantics(
                  child:
                      widget.caret ??
                      const RefractionIcon(RefractionIcons.chevronDown),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final look = MenuLook.of(context);

    final button = MenuAnchor(
      controller: _menu.controller,
      childFocusNode: _caretFocus,
      // Without this a menu ignores its width.
      crossAxisUnconstrained: false,
      style: look.menuStyle(
        widget.menuWidth ?? look.width,
        alignment: _align.alignment(switch (widget.menuAlign) {
          RefractionSplitButtonMenuAlign.start =>
            RefractionPlacementAlign.start,
          RefractionSplitButtonMenuAlign.center =>
            RefractionPlacementAlign.center,
          RefractionSplitButtonMenuAlign.end => RefractionPlacementAlign.end,
        }, Directionality.of(context)),
      ),
      // The surface draws its own shadow, outside of its box.
      clipBehavior: Clip.none,
      // As far from the button as every menu is from its trigger.
      alignmentOffset: Offset(0, look.theme.spacingXs),
      onOpen: () => _onOpenChanged(true),
      onClose: () => _onOpenChanged(false),
      menuChildren: [
        _align.probe,
        ..._menu.rows(context, widget.items, label: label),
      ],
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          // The action gives the height, and the caret fills it. The part with
          // the focus ring comes last, or the other one would hide a side of it.
          child: Stack(
            children: _actionRing ? [caret, action] : [action, caret],
          ),
        ),
      ),
    );
    // Presses around the button count, with a mouse too, without it taking
    // more room than it is drawn with. Each part's area is pinned to the edge
    // where the two meet, so what it lacks in width it gets on its outer side.
    double short(double width) => math.max(0, widget.minTapTarget - width);
    return TouchArea(
      least: widget.minTapTarget,
      extend: EdgeInsetsDirectional.only(
        // Only a square action is known to be as narrow as it is high.
        start: widget.size.isSquare ? short(_height) : 0,
        end: short(_caretWidth),
      ),
      mouse: true,
      child: button,
    );
  }
}

/// Lets everything through but what lies before the caret's start.
class _OutwardClipper extends CustomClipper<Rect> {
  final bool ltr;

  /// Lets everything through, for a ring that goes all around.
  final bool off;

  const _OutwardClipper({required this.ltr, required this.off});

  @override
  Rect getClip(Size size) {
    const far = 1000.0;
    return Rect.fromLTRB(
      ltr && !off ? 0 : -far,
      -far,
      ltr || off ? size.width + far : size.width,
      size.height + far,
    );
  }

  @override
  bool shouldReclip(_OutwardClipper oldClipper) =>
      oldClipper.ltr != ltr || oldClipper.off != off;
}
