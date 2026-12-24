import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../theme/refraction_theme.dart';
import 'icon_button.dart';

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
  }) : assert(margin >= 0, 'margin must not be < 0'),
       assert(width > 0, 'width must be more than 0');

  @override
  State<RefractionFloatingPanel> createState() =>
      _RefractionFloatingPanelState();
}

class _RefractionFloatingPanelState extends State<RefractionFloatingPanel> {
  static const _snapTime = Duration(milliseconds: 200);

  final _panel = GlobalKey();
  late RefractionFloatingPanelCorner _ownCorner = widget.defaultCorner;
  late bool _ownCollapsed = widget.defaultCollapsed;
  bool _handleFocused = false;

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
    if (_corner != before) _announce(_corner);
  }

  void _announce(RefractionFloatingPanelCorner corner) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      SemanticsService.sendAnnouncement(
        View.of(context),
        widget.messages.moved(widget.messages.corner(corner)),
        Directionality.of(context),
      );
    });
  }

  void _moveTo(RefractionFloatingPanelCorner corner) {
    if (corner == _corner) return;
    // A kept corner is the owner's to change; it is said once it has.
    if (widget.corner == null) {
      setState(() => _ownCorner = corner);
      _announce(corner);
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
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return SafeArea(
      minimum: EdgeInsets.all(widget.margin),
      child: LayoutBuilder(
        builder: (context, constraints) {
          _area = constraints.biggest;
          return AnimatedAlign(
            alignment: _dragged ?? _corner._alignment,
            // A drag follows the pointer at once.
            duration: _dragged != null || still ? Duration.zero : _snapTime,
            curve: Curves.easeOut,
            child: _window(context),
          );
        },
      ),
    );
  }

  Widget _window(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final messages = widget.messages;
    final collapsed = _collapsed;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.label,
      child: Material(
        key: _panel,
        color: colors.card,
        elevation: 8,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(theme.radiusMd),
          side: BorderSide(color: colors.border),
        ),
        child: SizedBox(
          width: widget.width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ColoredBox(
                color: colors.muted,
                child: Row(
                  spacing: 4,
                  children: [
                    _handle(context),
                    Expanded(
                      child: DefaultTextStyle.merge(
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textStyle.copyWith(
                          color: colors.foreground,
                          fontWeight: FontWeight.w500,
                        ),
                        child: widget.header ?? const SizedBox.shrink(),
                      ),
                    ),
                    Semantics(
                      expanded: !collapsed,
                      child: RefractionIconButton(
                        icon: Icon(
                          collapsed
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                        ),
                        label: collapsed ? messages.expand : messages.collapse,
                        onPressed: _toggle,
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: Visibility(
                  visible: !collapsed,
                  maintainState: true,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: colors.border)),
                    ),
                    child: SingleChildScrollView(
                      primary: false,
                      child: DefaultTextStyle.merge(
                        style: theme.textStyle.copyWith(
                          color: colors.cardForeground,
                        ),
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
    );
  }

  Widget _handle(BuildContext context) {
    final colors = context.refractionColors;
    final messages = widget.messages;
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
        onKeyEvent: _onKey,
        onFocusChange: (focused) => setState(() => _handleFocused = focused),
        child: MouseRegion(
          cursor: _dragged == null
              ? SystemMouseCursors.grab
              : SystemMouseCursors.grabbing,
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
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: _handleFocused ? colors.ring : Colors.transparent,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(
                    context.refractionTheme.radiusSm,
                  ),
                ),
                child: ExcludeSemantics(
                  child: Icon(
                    Icons.drag_indicator,
                    size: 18,
                    color: colors.mutedForeground,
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
