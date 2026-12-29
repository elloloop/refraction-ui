import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../components/button.dart';
import '../components/dropdown_menu.dart';
import '../components/icon_button.dart';
import '../components/placement.dart';
import '../theme/refraction_theme.dart';
import 'announce.dart';
import 'kanban_moves.dart';
import 'menu_align.dart';
import 'menu_host.dart';
import 'menu_look.dart';
import 'said_region.dart';
import 'line_icons.dart';

/// How far a press goes before it is a drag. Flutter's one pixel for a mouse
/// would take the click from a hand that is not still.
const _dragDistance = 5.0;

/// How long a finger rests on a card before it lifts it. One that moves sooner
/// scrolls.
const _holdTime = Duration(milliseconds: 250);

/// How far outside the board a card can still be dropped.
const _dropReach = 32.0;

/// Between a card and the line above or below it at the end of a column.
const _lineOffset = 4.0;

/// The room a finger needs for the button that moves a card.
const _buttonRoom = 44.0;

/// What a [KanbanMover] says and what it is drawn with.
class KanbanMoverLook {
  final String moveTo;
  final String moveUp;
  final String moveDown;

  /// The name of the button on a card.
  final String Function(String card) move;

  /// What is said once a card stands in its new place.
  final String Function(String card, KanbanColumnCards column, int position)
  moved;

  /// What is said when a move is refused.
  final String Function(String card) refused;

  final Color lineColor;
  final double lineWidth;
  final List<BoxShadow>? shadow;
  final double draggedOpacity;
  final BorderRadius cardBorderRadius;
  final BorderRadius columnBorderRadius;

  /// The room around the cards of a column.
  final EdgeInsets bodyPadding;

  final RefractionIconButtonStyle? button;

  const KanbanMoverLook({
    required this.moveTo,
    required this.moveUp,
    required this.moveDown,
    required this.move,
    required this.moved,
    required this.refused,
    required this.lineColor,
    required this.lineWidth,
    required this.shadow,
    required this.draggedOpacity,
    required this.cardBorderRadius,
    required this.columnBorderRadius,
    required this.bodyPadding,
    required this.button,
  });
}

/// Lets people move the cards of a board: with a mouse, with a finger, with
/// Shift and the arrow keys, and with the menu of the button on each card.
///
/// It reports a move and changes nothing itself. Around each column goes a
/// [KanbanMoverColumn], around each card a [KanbanMoverCard].
class KanbanMover extends StatefulWidget {
  final KanbanMoveRules rules;

  /// Told of each move that is not refused.
  final ValueChanged<KanbanMove> onMove;

  /// The name of a card.
  final String Function(String cardId) nameOf;

  /// Whether the names do not tell the cards apart, so that the button on each
  /// also says what its card shows.
  final bool describesCards;

  /// Draws a card once more, to go with the pointer.
  final Widget Function(String cardId) cardBuilder;

  final KanbanMoverLook look;

  /// Scrolls the board sideways.
  final ScrollController scroll;

  final Widget child;

  const KanbanMover({
    super.key,
    required this.rules,
    required this.onMove,
    required this.nameOf,
    this.describesCards = false,
    required this.cardBuilder,
    required this.look,
    required this.scroll,
    required this.child,
  });

  @override
  State<KanbanMover> createState() => _KanbanMoverState();
}

/// Where a widget is in the window, or null when it is not on screen.
Rect? _rectOf(BuildContext context) {
  final box = context.findRenderObject();
  if (box is! RenderBox || !box.attached || !box.hasSize) return null;
  final rect = MatrixUtils.transformRect(
    box.getTransformTo(null),
    Offset.zero & box.size,
  );
  // A card that a list keeps alive out of sight has no place.
  return rect.isFinite ? rect : null;
}

class _KanbanMoverState extends State<KanbanMover>
    with SingleTickerProviderStateMixin {
  final _cards = <String, _KanbanMoverCardState>{};
  final _columns = <String, _KanbanMoverColumnState>{};
  final _layer = OverlayPortalController();
  late final Ticker _ticker;

  /// When the board last scrolled under a dragged card.
  Duration _scrolled = Duration.zero;

  _Held? _held;

  /// The move the owner of the cards has been told of, until the board shows
  /// it: where the card stood, and whether it had the focus.
  ({KanbanMove move, int? index, bool focus})? _asked;

  /// What was said last, for a platform that reads it from the screen.
  String _said = '';

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_scrollAtEdges);
  }

  @override
  void didUpdateWidget(KanbanMover oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_asked == null && _held == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _settle();
      if (_held != null) _aim();
    });
  }

  @override
  void dispose() {
    _held = null;
    FocusManager.instance.removeEarlyKeyEventHandler(_onKeyWhileHeld);
    _ticker.dispose();
    super.dispose();
  }

  // --------------------------------------------------------------- Asking

  void _step(String cardId, AxisDirection direction) {
    final move = widget.rules.planToward(
      cardId,
      direction,
      Directionality.of(context),
    );
    if (move != null) _ask(move);
  }

  void _ask(KanbanMove move, {bool takesFocus = false}) {
    if (!widget.rules.allows(move)) {
      _say(widget.look.refused(widget.nameOf(move.cardId)));
      return;
    }
    _asked = (
      move: move,
      index: widget.rules.placeOf(move.cardId)?.index,
      // In another column the card is built anew, and the focus is lost.
      focus: takesFocus || (_cards[move.cardId]?._focus.hasFocus ?? false),
    );
    widget.onMove(move);
  }

  /// Once the card stands somewhere else, says so and gives it the focus back.
  void _settle() {
    final asked = _asked;
    if (asked == null) return;
    final (:move, index: before, :focus) = asked;
    final place = widget.rules.placeOf(move.cardId);
    if (place == null ||
        place.column.id != move.to ||
        (move.from == move.to && place.index == before)) {
      return;
    }
    _asked = null;
    _say(
      widget.look.moved(
        widget.nameOf(move.cardId),
        place.column,
        place.index + 1,
      ),
    );
    if (focus) _reveal(move);
  }

  void _reveal(KanbanMove move, {bool retry = true}) {
    final card = _cards[move.cardId];
    if (card != null) {
      if (!card._focus.hasFocus) card._focusButton();
      for (final policy in [
        ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      ]) {
        Scrollable.ensureVisible(card.context, alignmentPolicy: policy);
      }
      return;
    }
    final scroll = _columns[move.to]?._scroll;
    if (!retry || scroll == null || !scroll.hasClients) return;
    // A list builds only what is near. A card that has come from another
    // column is at the top.
    scroll.jumpTo(scroll.position.minScrollExtent);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _reveal(move, retry: false);
    });
  }

  void _say(String message) {
    announce(context, message);
    if (needsLiveRegion(context)) setState(() => _said = message);
  }

  // ------------------------------------------------------------- Dragging

  Drag? _lift(_KanbanMoverCardState card, Offset at) {
    final rect = _rectOf(card.context);
    if (_held != null || rect == null) return null;
    final held = _Held(
      this,
      card: card,
      at: at,
      grip: at - rect.topLeft,
      size: rect.size,
    );
    _held = held;
    card._hold(true);
    _layer.show();
    _scrolled = Duration.zero;
    _ticker.start();
    FocusManager.instance.addEarlyKeyEventHandler(_onKeyWhileHeld);
    _aim();
    return held;
  }

  /// Finds where the card would land, and brings its copy to the pointer.
  void _aim() {
    final held = _held;
    final board = _rectOf(context);
    final overlay = Overlay.of(context).context.findRenderObject();
    if (held == null || board == null || overlay is! RenderBox) return;
    final at = held.at;

    _KanbanMoverColumnState? column;
    if (board.inflate(_dropReach).contains(at)) {
      var least = double.infinity;
      for (final other in _columns.values) {
        final rect = _rectOf(other.context);
        if (rect == null) continue;
        final away = [
          0.0,
          rect.left - at.dx,
          at.dx - rect.right,
        ].reduce(math.max);
        if (away < least) (least, column) = (away, other);
      }
    }

    KanbanMove? move;
    Rect? line;
    if (column != null) {
      final shown = widget.rules.columnOf(column.widget.id)?.cardIds;
      final others = [
        for (final id in shown ?? const <String>[])
          if (id != held.cardId) _rectOfCard(id),
      ];
      // A list builds only what is near, so some have no place.
      final index =
          others.lastIndexWhere(
            (rect) => rect != null && at.dy > rect.center.dy,
          ) +
          1;
      move = widget.rules.plan(held.cardId, column.widget.id, index);
      if (move != null && !widget.rules.allows(move)) move = null;
      if (move != null) line = _lineAt(column, others, move.index);
    }

    setState(() {
      held.column = column?.widget.id;
      held.move = move;
      held.copyAt = overlay.globalToLocal(at - held.grip);
      held.line = line == null
          ? null
          : overlay.globalToLocal(line.topLeft) & line.size;
    });
  }

  Rect? _rectOfCard(String id) {
    final card = _cards[id];
    return card == null ? null : _rectOf(card.context);
  }

  /// The line between the cards of [column], without the one that is dragged.
  Rect? _lineAt(_KanbanMoverColumnState column, List<Rect?> cards, int index) {
    final body = column._bodyRect;
    if (body == null) return null;
    final above = index > 0 ? cards[index - 1] : null;
    final below = index < cards.length ? cards[index] : null;
    final beside = above ?? below ?? widget.look.bodyPadding.deflateRect(body);
    final middle = switch ((above, below)) {
      (final above?, final below?) => (above.bottom + below.top) / 2,
      (final above?, null) => above.bottom + _lineOffset,
      (null, final below?) => below.top - _lineOffset,
      (null, null) => beside.top,
    };
    final width = widget.look.lineWidth;
    // Beside a card that is scrolled out of sight the line stays at the edge.
    return Rect.fromLTWH(
      beside.left,
      middle.clamp(body.top, math.max(body.top, body.bottom)) - width / 2,
      beside.width,
      width,
    );
  }

  /// Scrolls while the card is held near an edge, frame by frame.
  void _scrollAtEdges(Duration elapsed) {
    final held = _held;
    final board = _rectOf(context);
    // A frame that took long does not make the board jump.
    final frames = math.min(
      3.0,
      (elapsed - _scrolled).inMicroseconds *
          60 /
          Duration.microsecondsPerSecond,
    );
    _scrolled = elapsed;
    if (held == null ||
        board == null ||
        !board.inflate(_dropReach).contains(held.at)) {
      return;
    }
    final column = _columns[held.column ?? held.card.columnId]?._scroll;
    final scrolled = [
      _scrollBy(widget.scroll, held.at, frames),
      if (column != null) _scrollBy(column, held.at, frames),
    ].contains(true);
    if (!scrolled) return;
    // The cards are in their new places once the frame is laid out.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _held != null) _aim();
    });
  }

  bool _scrollBy(ScrollController controller, Offset at, double frames) {
    if (!controller.hasClients) return false;
    final position = controller.position;
    final seen = _rectOf(
      position.context.storageContext,
    )?.intersect(Offset.zero & MediaQuery.sizeOf(context));
    if (seen == null) return false;
    final by = position.axis == Axis.vertical
        ? kanbanEdgeScroll(at.dy, seen.top, seen.bottom)
        : kanbanEdgeScroll(at.dx, seen.left, seen.right);
    final reversed = axisDirectionIsReversed(position.axisDirection);
    final to = (position.pixels + by * frames * (reversed ? -1 : 1)).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (to == position.pixels) return false;
    position.jumpTo(to);
    return true;
  }

  KeyEventResult _onKeyWhileHeld(KeyEvent event) {
    final held = _held;
    if (held == null || event.logicalKey != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) _stop(held);
    // A dialog around the board stays open.
    return KeyEventResult.handled;
  }

  void _drop(_Held held) {
    if (_held != held) return;
    final move = held.move;
    _stop(held);
    if (move != null) _ask(move);
  }

  void _stop(_Held held) {
    if (_held != held) return;
    _ticker.stop();
    FocusManager.instance.removeEarlyKeyEventHandler(_onKeyWhileHeld);
    _layer.hide();
    setState(() => _held = null);
    if (held.card.mounted) held.card._hold(false);
  }

  @override
  Widget build(BuildContext context) => _MoverScope(
    mover: this,
    rules: widget.rules,
    look: widget.look,
    dragged: _held?.cardId,
    over: _held?.move?.to,
    child: OverlayPortal(
      controller: _layer,
      overlayChildBuilder: _dragLayer,
      child: SaidRegion(said: _said, child: widget.child),
    ),
  );

  Widget _dragLayer(BuildContext context) {
    final held = _held;
    if (held == null) return const SizedBox.shrink();
    final look = widget.look;
    return Stack(
      children: [
        const Positioned.fill(
          child: MouseRegion(cursor: SystemMouseCursors.grabbing),
        ),
        if (held.line case final line?)
          Positioned.fromRect(
            rect: line,
            child: IgnorePointer(child: ColoredBox(color: look.lineColor)),
          ),
        Positioned.fromRect(
          rect: held.copyAt & held.size,
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: ExcludeFocus(
                // For a card with ink. The text keeps the style of the board.
                child: Material(
                  type: MaterialType.transparency,
                  textStyle: DefaultTextStyle.of(context).style,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: look.cardBorderRadius,
                      boxShadow: look.shadow,
                    ),
                    child: _CardSlot(
                      button: _MoveButton(
                        name: widget.nameOf(held.cardId),
                        look: look,
                        onPressed: () {},
                      ),
                      child: widget.cardBuilder(held.cardId),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The card under the pointer, for as long as it is dragged.
class _Held extends Drag {
  final _KanbanMoverState mover;
  final _KanbanMoverCardState card;

  /// Where in the card the pointer holds it.
  final Offset grip;
  final Size size;

  /// Where the pointer is in the window.
  Offset at;

  /// The column it is over.
  String? column;

  /// Where it would go, unless that is refused.
  KanbanMove? move;

  /// Where its copy and the line are drawn.
  Offset copyAt = Offset.zero;
  Rect? line;

  _Held(
    this.mover, {
    required this.card,
    required this.at,
    required this.grip,
    required this.size,
  });

  String get cardId => card.widget.id;

  @override
  void update(DragUpdateDetails details) {
    if (mover._held != this) return;
    // The first one counts from where the press began.
    at += details.delta;
    mover._aim();
  }

  @override
  void end(DragEndDetails details) => mover._drop(this);

  @override
  void cancel() => mover._stop(this);
}

/// Tells the columns and cards about the drag.
class _MoverScope extends InheritedWidget {
  final _KanbanMoverState mover;
  final KanbanMoveRules rules;
  final KanbanMoverLook look;

  /// The card that is dragged.
  final String? dragged;

  /// The column it would land in.
  final String? over;

  const _MoverScope({
    required this.mover,
    required this.rules,
    required this.look,
    required this.dragged,
    required this.over,
    required super.child,
  });

  static _MoverScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_MoverScope>()!;

  @override
  bool updateShouldNotify(_MoverScope old) =>
      rules != old.rules ||
      look != old.look ||
      dragged != old.dragged ||
      over != old.over;
}

// ------------------------------------------------------------------- Column

/// A column that takes cards, and has an edge while one is over it.
class KanbanMoverColumn extends StatefulWidget {
  final String id;
  final Widget child;

  const KanbanMoverColumn({super.key, required this.id, required this.child});

  /// What scrolls the cards of the column around [context], if they can move.
  static ScrollController? scrollOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ColumnScope>()?.scroll;

  @override
  State<KanbanMoverColumn> createState() => _KanbanMoverColumnState();
}

class _KanbanMoverColumnState extends State<KanbanMoverColumn> {
  final _scroll = ScrollController();
  late _KanbanMoverState _mover;

  /// What is seen of its cards.
  Rect? get _bodyRect => _scroll.hasClients
      ? _rectOf(_scroll.position.context.storageContext)
      : null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _mover = _MoverScope.of(context).mover;
    _mover._columns[widget.id] = this;
  }

  @override
  void didUpdateWidget(KanbanMoverColumn oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_mover._columns[oldWidget.id] == this) {
      _mover._columns.remove(oldWidget.id);
    }
    _mover._columns[widget.id] = this;
  }

  @override
  void dispose() {
    if (_mover._columns[widget.id] == this) _mover._columns.remove(widget.id);
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = _MoverScope.of(context);
    final look = scope.look;
    return _ColumnScope(
      id: widget.id,
      scroll: _scroll,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: look.columnBorderRadius,
          border: scope.over == widget.id
              ? Border.all(color: look.lineColor, width: look.lineWidth)
              : null,
        ),
        child: widget.child,
      ),
    );
  }
}

class _ColumnScope extends InheritedWidget {
  final String id;
  final ScrollController scroll;

  const _ColumnScope({
    required this.id,
    required this.scroll,
    required super.child,
  });

  @override
  bool updateShouldNotify(_ColumnScope old) =>
      id != old.id || scroll != old.scroll;
}

// --------------------------------------------------------------------- Card

/// A card that can be moved, with the button that does so in its corner.
class KanbanMoverCard extends StatefulWidget {
  final String id;
  final Widget child;

  const KanbanMoverCard({super.key, required this.id, required this.child});

  /// How far the words of the card around [context] stay from its end, where
  /// the button is.
  static double roomOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ButtonRoom>()?.room ?? 0;

  @override
  State<KanbanMoverCard> createState() => _KanbanMoverCardState();
}

class _KanbanMoverCardState extends State<KanbanMoverCard>
    with AutomaticKeepAliveClientMixin {
  static final _directions = {
    LogicalKeyboardKey.arrowUp: AxisDirection.up,
    LogicalKeyboardKey.arrowDown: AxisDirection.down,
    LogicalKeyboardKey.arrowLeft: AxisDirection.left,
    LogicalKeyboardKey.arrowRight: AxisDirection.right,
  };

  /// Around the card, to know whether the focus is in it.
  final _focus = FocusNode(canRequestFocus: false, skipTraversal: true);

  /// Around the button. It takes the focus only while the menu is open.
  final _anchor = FocusNode(canRequestFocus: false, skipTraversal: true);
  late final _menu = MenuHost(anchorFocus: _anchor);
  final _words = GlobalKey();
  String? _description;
  final _menuAlign = MenuAlign();

  late _KanbanMoverState _mover;
  late String columnId;

  bool _isHeld = false;

  /// The list must not let go of a card that is dragged, or the drag ends.
  @override
  bool get wantKeepAlive => _isHeld;

  void _hold(bool isHeld) {
    _isHeld = isHeld;
    updateKeepAlive();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _mover = _MoverScope.of(context).mover;
    _mover._cards[widget.id] = this;
    columnId = context.dependOnInheritedWidgetOfExactType<_ColumnScope>()!.id;
  }

  @override
  void didUpdateWidget(KanbanMoverCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_mover._cards[oldWidget.id] == this) _mover._cards.remove(oldWidget.id);
    _mover._cards[widget.id] = this;
  }

  @override
  void dispose() {
    final mover = _mover;
    if (mover._cards[widget.id] == this) mover._cards.remove(widget.id);
    final held = mover._held;
    if (held?.card == this) {
      // Somebody else took the card away.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mover.mounted) mover._stop(held!);
      });
    }
    _menu.dispose();
    _anchor.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// A card that can go nowhere from here has no button. Then something else
  /// in it takes the focus.
  void _focusButton() => [
    ..._anchor.descendants,
    ..._focus.descendants,
  ].where((node) => node.canRequestFocus).firstOrNull?.requestFocus();

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final direction = _directions[event.logicalKey];
    final keyboard = HardwareKeyboard.instance;
    if (direction == null ||
        event is KeyUpEvent ||
        !keyboard.isShiftPressed ||
        keyboard.isAltPressed ||
        keyboard.isControlPressed ||
        keyboard.isMetaPressed ||
        _menu.controller.isOpen ||
        // There they select text.
        FocusManager.instance.primaryFocus?.context
                ?.findAncestorStateOfType<EditableTextState>() !=
            null) {
      return KeyEventResult.ignored;
    }
    _mover._step(widget.id, direction);
    return KeyEventResult.handled;
  }

  // ---------------------------------------------------------------- Menu

  /// The first row takes the focus.
  void _toggleMenu() {
    if (_menu.controller.isOpen) {
      _menu.controller.close();
      return;
    }
    _anchor.canRequestFocus = true;
    _menu.open(focusFirst: true);
  }

  void _onMenuClose() {
    if (!mounted) return;
    _menu.restoreFocus();
    _anchor.canRequestFocus = false;
    setState(() {});
  }

  List<RefractionDropdownEntry> _choices(_MoverScope scope) {
    final rules = scope.rules;
    final look = scope.look;
    final text = Directionality.of(context);
    RefractionDropdownItem item(String label, KanbanMove? move) =>
        RefractionDropdownItem(
          label: label,
          disabled: move == null || !rules.allows(move),
          onSelected: () {
            if (move != null) _mover._ask(move, takesFocus: true);
          },
        );
    return [
      if (rules.columns.length > 1) ...[
        RefractionDropdownGroup(
          label: look.moveTo,
          children: [
            for (final column in rules.columns)
              if (column.id != columnId)
                item(column.title, rules.plan(widget.id, column.id)),
          ],
        ),
        const RefractionDropdownDivider(),
      ],
      item(look.moveUp, rules.planToward(widget.id, AxisDirection.up, text)),
      item(
        look.moveDown,
        rules.planToward(widget.id, AxisDirection.down, text),
      ),
    ];
  }

  /// Reads what the card shows, once it is built.
  void _describe() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final words = <String>[];
      void read(Element element) {
        if (element.widget case final RichText text) {
          final plain = text.text.toPlainText(includePlaceholders: false);
          if (plain.trim().isNotEmpty) words.add(plain.trim());
        }
        element.visitChildren(read);
      }

      _words.currentContext?.visitChildElements(read);
      final description = words.isEmpty ? null : words.join(' ');
      if (description != _description) {
        setState(() => _description = description);
      }
    });
  }

  Widget _button(_MoverScope scope) {
    final theme = context.refractionTheme;
    final menu = MenuLook.of(context);
    final direction = Directionality.of(context);
    // The button one sees is in the middle of its room for a finger.
    final inset = (_buttonRoom - RefractionIconButtonSize.xs.dimension) / 2;
    return RawGestureDetector(
      excludeFromSemantics: true,
      gestures: {
        // A finger drags the card by its button without a wait.
        _DragRecognizer: _recognizer(
          () => _DragRecognizer(debugOwner: this),
          haptic: false,
        ),
      },
      child: MenuAnchor(
        controller: _menu.controller,
        // As wide as its rows, and no narrower than other menus.
        style: menu.menuStyle(
          menu.width,
          alignment: _menuAlign.alignment(
            RefractionPlacementAlign.end,
            direction,
          ),
        ),
        // The surface draws its own shadow, outside of its box.
        clipBehavior: Clip.none,
        childFocusNode: _anchor,
        // Without this a menu ignores its width.
        crossAxisUnconstrained: false,
        // As far from the button one sees as every menu is from its trigger.
        alignmentOffset: Offset(
          direction == TextDirection.rtl ? inset : -inset,
          theme.spacingXs - inset,
        ),
        onOpen: () => setState(() {}),
        onClose: _onMenuClose,
        menuChildren: [
          _menuAlign.probe,
          ..._menu.rows(
            context,
            _choices(scope),
            label: scope.look.move(_mover.widget.nameOf(widget.id)),
          ),
        ],
        child: Focus(
          focusNode: _anchor,
          includeSemantics: false,
          onKeyEvent: (_, event) => _menu.onAnchorKey(event),
          child: MergeSemantics(
            child: Semantics(
              expanded: _menu.controller.isOpen,
              hint: _mover.widget.describesCards ? _description : null,
              child: _MoveButton(
                name: _mover.widget.nameOf(widget.id),
                look: scope.look,
                onPressed: _toggleMenu,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------------------- Dragging

  GestureRecognizerFactory _recognizer<R extends MultiDragGestureRecognizer>(
    R Function() create, {
    required bool haptic,
  }) => GestureRecognizerFactoryWithHandlers<R>(create, (recognizer) {
    recognizer.onStart = (at) {
      final drag = _mover._lift(this, at);
      // A resting finger feels that the card has come loose.
      if (drag != null && haptic) HapticFeedback.selectionClick();
      return drag;
    };
  });

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final scope = _MoverScope.of(context);
    final dragged = scope.dragged == widget.id;
    // A drag that has begun can end, whatever the rules say by then.
    final movable = dragged || scope.rules.isMovable(widget.id);
    if (movable && _mover.widget.describesCards) _describe();
    return Focus(
      focusNode: _focus,
      includeSemantics: false,
      onKeyEvent: movable ? _onKey : null,
      child: MouseRegion(
        cursor: movable ? SystemMouseCursors.grab : MouseCursor.defer,
        child: RawGestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          gestures: {
            if (movable) ...{
              _DragRecognizer: _recognizer(
                () => _DragRecognizer(
                  debugOwner: this,
                  supportedDevices: {PointerDeviceKind.mouse},
                ),
                haptic: false,
              ),
              DelayedMultiDragGestureRecognizer: _recognizer(
                () => DelayedMultiDragGestureRecognizer(
                  delay: _holdTime,
                  debugOwner: this,
                  supportedDevices: {
                    PointerDeviceKind.touch,
                    PointerDeviceKind.stylus,
                    PointerDeviceKind.invertedStylus,
                    PointerDeviceKind.unknown,
                  },
                ),
                haptic: true,
              ),
            },
          },
          child: Opacity(
            opacity: dragged ? scope.look.draggedOpacity : 1,
            child: _CardSlot(
              button: movable ? _button(scope) : null,
              child: KeyedSubtree(key: _words, child: widget.child),
            ),
          ),
        ),
      ),
    );
  }
}

/// A card with a button over its top corner.
class _CardSlot extends StatelessWidget {
  final Widget? button;
  final Widget child;

  const _CardSlot({required this.button, required this.child});

  @override
  Widget build(BuildContext context) => _ButtonRoom(
    room: button == null ? 0 : _buttonRoom,
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: button == null ? 0 : _buttonRoom),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          child,
          if (button case final button?)
            PositionedDirectional(top: 0, end: 0, child: button),
        ],
      ),
    ),
  );
}

class _ButtonRoom extends InheritedWidget {
  final double room;

  const _ButtonRoom({required this.room, required super.child});

  @override
  bool updateShouldNotify(_ButtonRoom old) => room != old.room;
}

class _MoveButton extends StatelessWidget {
  final String name;
  final KanbanMoverLook look;
  final VoidCallback onPressed;

  const _MoveButton({
    required this.name,
    required this.look,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.refractionTheme.colors;
    final quiet = RefractionIconButtonStyle(
      button: RefractionButtonStyle(
        foreground: colors.mutedForeground,
        hoverForeground: colors.foreground,
        hoverBackground: colors.foreground.withValues(alpha: 0.07),
      ),
    );
    return RefractionIconButton(
      icon: const RefractionIcon(RefractionIcons.cardGrip, size: 14),
      label: look.move(name),
      // Its menu says what it does, and a bubble would cover the next column.
      showTooltip: false,
      size: RefractionIconButtonSize.xs,
      minTapTarget: _buttonRoom,
      onPressed: onPressed,
      style: look.button?.merge(quiet) ?? quiet,
    );
  }
}

// ------------------------------------------------------------------ Gesture

/// Lifts a card as soon as the pointer has gone a few pixels.
class _DragRecognizer extends MultiDragGestureRecognizer {
  _DragRecognizer({required super.debugOwner, super.supportedDevices});

  @override
  MultiDragPointerState createNewPointerState(PointerDownEvent event) =>
      _DragPointer(event.position, event.kind, gestureSettings);

  @override
  String get debugDescription => 'kanban drag';
}

class _DragPointer extends MultiDragPointerState {
  _DragPointer(super.initialPosition, super.kind, super.gestureSettings);

  /// Nobody else wants the press, but it has not gone far yet.
  GestureMultiDragStartCallback? _starter;

  bool get _isFar => pendingDelta!.distance > _dragDistance;

  @override
  void checkForResolutionAfterMove() {
    if (!_isFar) return;
    final starter = _starter;
    if (starter == null) {
      resolve(GestureDisposition.accepted);
    } else {
      _starter = null;
      starter(initialPosition);
    }
  }

  @override
  void accepted(GestureMultiDragStartCallback starter) {
    if (_isFar) {
      starter(initialPosition);
    } else {
      _starter = starter;
    }
  }
}
