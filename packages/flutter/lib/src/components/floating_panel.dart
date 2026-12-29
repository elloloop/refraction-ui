import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../internal/announce.dart';
import '../internal/focus_ring.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'icon_button.dart';
import '../internal/line_icons.dart';

/// Where a [RefractionFloatingPanel] rests. A corner of the screen, not of the
/// text: left is left in every language.
enum RefractionFloatingPanelCorner {
  /// The top left corner.
  topLeft(Alignment.topLeft),

  /// The top right corner.
  topRight(Alignment.topRight),

  /// The bottom left corner.
  bottomLeft(Alignment.bottomLeft),

  /// The bottom right corner.
  bottomRight(Alignment.bottomRight);

  const RefractionFloatingPanelCorner(this._alignment);
  final Alignment _alignment;

  static RefractionFloatingPanelCorner _at({
    required bool right,
    required bool bottom,
  }) => values[(bottom ? 2 : 0) + (right ? 1 : 0)];
}

/// The words that a [RefractionFloatingPanel] shows and says.
class RefractionFloatingPanelMessages {
  /// The name of the drag handle.
  final String handle;

  /// What the handle's keys do.
  final String handleHint;

  /// The button that hides the body.
  final String collapse;

  /// The button that shows it again.
  final String expand;

  /// The name of a corner.
  final String Function(RefractionFloatingPanelCorner corner) corner;

  /// What is said after the panel moved, given the corner's name.
  final String Function(String corner) moved;

  /// What a screen reader offers as an action, given a corner's name.
  final String Function(String corner) moveTo;

  /// Creates a set of words, English unless said otherwise.
  const RefractionFloatingPanelMessages({
    this.handle = 'Move panel',
    this.handleHint = 'Use the arrow keys to move the panel to another corner.',
    this.collapse = 'Collapse panel',
    this.expand = 'Expand panel',
    this.corner = _corner,
    this.moved = _moved,
    this.moveTo = _moveTo,
  });

  static String _corner(RefractionFloatingPanelCorner corner) =>
      switch (corner) {
        RefractionFloatingPanelCorner.topLeft => 'top left',
        RefractionFloatingPanelCorner.topRight => 'top right',
        RefractionFloatingPanelCorner.bottomLeft => 'bottom left',
        RefractionFloatingPanelCorner.bottomRight => 'bottom right',
      };

  static String _moved(String corner) => 'Panel moved to $corner';

  static String _moveTo(String corner) => 'Move to $corner';
}

/// The look of a [RefractionFloatingPanel], down to the pixel. What a field
/// leaves out comes from the theme's tokens.
class RefractionFloatingPanelStyle
    extends RefractionComponentStyle<RefractionFloatingPanelStyle> {
  /// The fill under the body.
  final Color? background;

  /// The text of the header and of the body.
  final Color? foreground;

  /// The outline, and the line under the header.
  final Color? borderColor;

  /// The width of both.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The shadows under the panel.
  final List<BoxShadow>? shadow;

  /// The fill of the header, none unless said otherwise.
  final Color? headerBackground;

  /// The header, on top of the theme's label text.
  final TextStyle? headerStyle;

  /// The body, on top of the theme's body text.
  final TextStyle? bodyStyle;

  /// The dots of the drag handle.
  final Color? handleColor;

  /// The dots under the pointer and while dragged.
  final Color? handleHoverColor;

  /// The fill of the drag handle under the pointer and while dragged.
  final Color? handleHoverBackground;

  /// The corners of that fill, a button's unless said otherwise.
  final BorderRadius? handleBorderRadius;

  /// The ring in the drag handle that has the focus.
  final Color? focusRingColor;

  /// How long it glides into its corner, 200 ms unless said otherwise. With
  /// animations turned off it is there at once.
  final Duration? duration;

  /// Creates a style. Everything is optional.
  const RefractionFloatingPanelStyle({
    this.background,
    this.foreground,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.headerBackground,
    this.headerStyle,
    this.bodyStyle,
    this.handleColor,
    this.handleHoverColor,
    this.handleHoverBackground,
    this.handleBorderRadius,
    this.focusRingColor,
    this.duration,
  });

  @override
  RefractionFloatingPanelStyle merge(RefractionFloatingPanelStyle? other) {
    if (other == null) return this;
    return RefractionFloatingPanelStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      headerBackground: headerBackground ?? other.headerBackground,
      headerStyle: other.headerStyle?.merge(headerStyle) ?? headerStyle,
      bodyStyle: other.bodyStyle?.merge(bodyStyle) ?? bodyStyle,
      handleColor: handleColor ?? other.handleColor,
      handleHoverColor: handleHoverColor ?? other.handleHoverColor,
      handleHoverBackground:
          handleHoverBackground ?? other.handleHoverBackground,
      handleBorderRadius: handleBorderRadius ?? other.handleBorderRadius,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      duration: duration ?? other.duration,
    );
  }
}

/// A small window that rests in a corner while the page stays usable, such as
/// a call preview.
///
/// It fills the space that it is given and places itself in it, so put it in a
/// [Stack] over the page, inside the screen. Dragged by its handle it snaps to
/// the nearest corner; the arrow keys on the handle move it too. It never takes
/// or holds the focus, and so has nothing for Escape to close.
///
/// ```dart
/// Stack(
///   children: const [
///     Editor(),
///     Positioned.fill(
///       child: RefractionFloatingPanel(
///         label: 'Call with Ada Lovelace',
///         header: Text('Ada Lovelace'),
///         child: CallPreview(),
///       ),
///     ),
///   ],
/// )
/// ```
class RefractionFloatingPanel extends StatefulWidget {
  /// The name that a screen reader hears.
  final String label;

  /// Shown beside the handle, on one line.
  final Widget? header;

  /// The body, which collapsing hides and keeps.
  final Widget child;

  /// The corner, when the owner keeps it.
  final RefractionFloatingPanelCorner? corner;

  /// The first corner, when it does not.
  final RefractionFloatingPanelCorner defaultCorner;

  /// Called with the corner that the panel was moved to.
  final ValueChanged<RefractionFloatingPanelCorner>? onCornerChanged;

  /// Whether the body is hidden, when the owner keeps it.
  final bool? collapsed;

  /// Whether it starts hidden, when it does not.
  final bool defaultCollapsed;

  /// Called when the collapse button is pressed.
  final ValueChanged<bool>? onCollapsedChanged;

  /// The space kept between the panel and the edges.
  final double margin;

  /// How wide the panel is, or as wide as there is room for.
  final double width;

  /// The words that it shows.
  final RefractionFloatingPanelMessages messages;

  /// The look of this one panel, before the theme's own.
  final RefractionFloatingPanelStyle? style;

  /// Creates a panel.
  const RefractionFloatingPanel({
    super.key,
    required this.label,
    required this.child,
    this.header,
    this.corner,
    this.defaultCorner = RefractionFloatingPanelCorner.bottomRight,
    this.onCornerChanged,
    this.collapsed,
    this.defaultCollapsed = false,
    this.onCollapsedChanged,
    this.margin = 16,
    this.width = 288,
    this.messages = const RefractionFloatingPanelMessages(),
    this.style,
  }) : assert(margin >= 0, 'margin must not be < 0'),
       assert(width > 0, 'width must be more than 0');

  @override
  State<RefractionFloatingPanel> createState() =>
      _RefractionFloatingPanelState();
}

class _RefractionFloatingPanelState extends State<RefractionFloatingPanel> {
  /// The square that a finger can grab.
  static const double _handleSize = 44;

  /// How far the fill of the handle, and the button at the other end, stay
  /// from the edge of the header.
  static const double _inset = 6;

  /// The curves of the web panel's glide and of its handle's change of colour.
  static const _glide = Cubic(0, 0, 0.2, 1);
  static const _fade = Cubic(0.4, 0, 0.2, 1);
  static const _fadeDuration = Duration(milliseconds: 150);

  final _panel = GlobalKey();
  late RefractionFloatingPanelCorner _ownCorner = widget.defaultCorner;
  late bool _ownCollapsed = widget.defaultCollapsed;
  bool _handleFocused = false;
  bool _handleHovered = false;

  /// While dragged: where it is, and where it and the pointer were at the start.
  Alignment? _dragged;
  Alignment _from = Alignment.center;
  Offset _grabbed = Offset.zero;

  /// The room that the panel moves in.
  Size _area = Size.zero;

  RefractionFloatingPanelCorner get _corner => widget.corner ?? _ownCorner;
  bool get _collapsed => widget.collapsed ?? _ownCollapsed;

  @override
  void didUpdateWidget(RefractionFloatingPanel old) {
    super.didUpdateWidget(old);
    final before = old.corner ?? _ownCorner;
    if (_corner != before) _sayMoved(_corner);
  }

  void _sayMoved(RefractionFloatingPanelCorner corner) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      announce(context, widget.messages.moved(widget.messages.corner(corner)));
    });
  }

  void _moveTo(RefractionFloatingPanelCorner corner) {
    if (corner == _corner) return;
    // A kept corner is the owner's to change; it is said once it has.
    if (widget.corner == null) {
      setState(() => _ownCorner = corner);
      _sayMoved(corner);
    }
    widget.onCornerChanged?.call(corner);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final keys = HardwareKeyboard.instance;
    // With a modifier an arrow is the app's, or the browser's to go back.
    if (event is KeyUpEvent ||
        keys.isAltPressed ||
        keys.isControlPressed ||
        keys.isMetaPressed ||
        keys.isShiftPressed) {
      return KeyEventResult.ignored;
    }
    final at = _corner._alignment;
    var right = at.x > 0;
    var bottom = at.y > 0;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowLeft) {
      right = false;
    } else if (key == LogicalKeyboardKey.arrowRight) {
      right = true;
    } else if (key == LogicalKeyboardKey.arrowUp) {
      bottom = false;
    } else if (key == LogicalKeyboardKey.arrowDown) {
      bottom = true;
    } else {
      return KeyEventResult.ignored;
    }
    // Taken at an edge as well, so the page does not scroll.
    _moveTo(RefractionFloatingPanelCorner._at(right: right, bottom: bottom));
    return KeyEventResult.handled;
  }

  void _dragStart(DragStartDetails details) {
    setState(() {
      _from = _corner._alignment;
      _dragged = _from;
      _grabbed = details.globalPosition;
    });
  }

  void _dragUpdate(DragUpdateDetails details) {
    final size = _panel.currentContext!.size!;
    final moved = details.globalPosition - _grabbed;
    // An alignment of -1 to 1 spans the room left over, so it stays inside.
    double along(double from, double by, double free) =>
        free <= 0 ? from : (from + 2 * by / free).clamp(-1, 1);
    setState(() {
      _dragged = Alignment(
        along(_from.x, moved.dx, _area.width - size.width),
        along(_from.y, moved.dy, _area.height - size.height),
      );
    });
  }

  void _dragEnd() {
    final at = _dragged;
    if (at == null) return;
    setState(() => _dragged = null);
    _moveTo(
      RefractionFloatingPanelCorner._at(right: at.x > 0, bottom: at.y > 0),
    );
  }

  void _toggle() {
    final next = !_collapsed;
    if (widget.collapsed == null) setState(() => _ownCollapsed = next);
    widget.onCollapsedChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final style = RefractionComponentStyle.resolve(context, widget.style);
    return SafeArea(
      minimum: EdgeInsets.all(widget.margin),
      child: LayoutBuilder(
        builder: (context, constraints) {
          _area = constraints.biggest;
          return AnimatedAlign(
            alignment: _dragged ?? _corner._alignment,
            // A drag follows the pointer at once.
            duration: _dragged != null
                ? Duration.zero
                : motionOf(
                    context,
                    style?.duration ?? const Duration(milliseconds: 200),
                  ),
            curve: _glide,
            child: _window(context, style),
          );
        },
      ),
    );
  }

  Widget _window(BuildContext context, RefractionFloatingPanelStyle? style) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final messages = widget.messages;
    final collapsed = _collapsed;
    final type = theme.resolvedTypography;
    final text = style?.foreground ?? colors.cardForeground;
    final radius = style?.borderRadius ?? BorderRadius.circular(theme.radiusLg);
    final shadow = style?.shadow ?? theme.dialogShadow;
    final outline = style?.borderWidth ?? theme.borderWidth;
    final line = outline == 0
        ? BorderSide.none
        : BorderSide(
            color: style?.borderColor ?? colors.border,
            width: outline,
          );

    return Semantics(
      role: SemanticsRole.region,
      container: true,
      explicitChildNodes: true,
      label: widget.label,
      child: DecoratedBox(
        key: _panel,
        decoration: BoxDecoration(borderRadius: radius, boxShadow: shadow),
        child: Material(
          color: style?.background ?? colors.card,
          surfaceTintColor: Colors.transparent,
          // A theme without shadows of its own still lifts the panel.
          elevation: shadow == null ? 8 : 0,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(borderRadius: radius, side: line),
          // The outline takes room of its own, inside the width.
          child: Container(
            width: widget.width,
            padding: EdgeInsets.all(outline),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ColoredBox(
                  color: style?.headerBackground ?? Colors.transparent,
                  child: Row(
                    children: [
                      _handle(context, style),
                      Expanded(
                        child: DefaultTextStyle.merge(
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type.label
                              .copyWith(color: text)
                              .merge(style?.headerStyle),
                          child: widget.header ?? const SizedBox.shrink(),
                        ),
                      ),
                      MergeSemantics(
                        child: Semantics(
                          expanded: !collapsed,
                          child: RefractionIconButton(
                            icon: RefractionIcon(
                              collapsed
                                  ? RefractionIcons.panelChevronUp
                                  : RefractionIcons.panelChevronDown,
                            ),
                            label: collapsed
                                ? messages.expand
                                : messages.collapse,
                            size: RefractionIconButtonSize.sm,
                            onPressed: _toggle,
                          ),
                        ),
                      ),
                      const SizedBox(width: _inset),
                    ],
                  ),
                ),
                Flexible(
                  child: Visibility(
                    visible: !collapsed,
                    maintainState: true,
                    // A container, so the line takes room of its own.
                    child: Container(
                      decoration: BoxDecoration(border: Border(top: line)),
                      child: SingleChildScrollView(
                        primary: false,
                        child: DefaultTextStyle.merge(
                          style: type.body
                              .copyWith(color: text)
                              .merge(style?.bodyStyle),
                          child: widget.child,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _handle(BuildContext context, RefractionFloatingPanelStyle? style) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final messages = widget.messages;
    final active = _handleHovered || _dragged != null;
    final corners =
        style?.handleBorderRadius ?? BorderRadius.circular(theme.buttonRadius);
    final fade = motionOf(context, _fadeDuration);
    return Semantics(
      button: true,
      label: messages.handle,
      hint: messages.handleHint,
      // A screen reader on a touch screen has no arrow keys.
      customSemanticsActions: {
        for (final corner in RefractionFloatingPanelCorner.values)
          if (corner != _corner)
            CustomSemanticsAction(
              label: messages.moveTo(messages.corner(corner)),
            ): () =>
                _moveTo(corner),
      },
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onKeyEvent: _onKey,
        child: MouseRegion(
          cursor: _dragged == null
              ? SystemMouseCursors.grab
              : SystemMouseCursors.grabbing,
          onEnter: (_) => setState(() => _handleHovered = true),
          onExit: (_) => setState(() => _handleHovered = false),
          child: FocusableActionDetector(
            mouseCursor: MouseCursor.defer,
            onShowFocusHighlight: (shown) =>
                setState(() => _handleFocused = shown),
            child: Builder(
              builder: (context) => GestureDetector(
                behavior: HitTestBehavior.opaque,
                dragStartBehavior: DragStartBehavior.down,
                onTap: Focus.of(context).requestFocus,
                onPanStart: _dragStart,
                onPanUpdate: _dragUpdate,
                onPanEnd: (_) => _dragEnd(),
                // A gesture that is taken away leaves the panel where it was.
                onPanCancel: () => setState(() => _dragged = null),
                child: AnimatedContainer(
                  duration: fade,
                  curve: _fade,
                  width: _handleSize - 2 * _inset,
                  height: _handleSize - 2 * _inset,
                  margin: const EdgeInsets.all(_inset),
                  decoration: BoxDecoration(
                    // Clear of the same colour, so the fill only fades.
                    color: active
                        ? style?.handleHoverBackground ?? colors.accent
                        : (style?.handleHoverBackground ?? colors.accent)
                              .withValues(alpha: 0),
                    borderRadius: corners,
                  ),
                  foregroundDecoration: focusRing(
                    shown: _handleFocused,
                    color: style?.focusRingColor ?? colors.ring,
                    width: theme.focusRingWidth,
                    borderRadius: corners,
                    gap: 0,
                  ),
                  child: ExcludeSemantics(
                    child: TweenAnimationBuilder<Color?>(
                      tween: ColorTween(
                        end: active
                            ? style?.handleHoverColor ?? colors.accentForeground
                            : style?.handleColor ?? colors.mutedForeground,
                      ),
                      duration: fade,
                      curve: _fade,
                      builder: (context, color, _) => RefractionIcon(
                        RefractionIcons.panelGrip,
                        size: 16,
                        color: color,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
