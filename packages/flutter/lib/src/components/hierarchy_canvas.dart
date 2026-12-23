import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../internal/hierarchy_layout.dart';
import '../internal/keyboard_scroll_region.dart';
import '../theme/refraction_theme.dart';

/// One card of a [RefractionHierarchyCanvas].
@immutable
class RefractionHierarchyItem {
  /// Names the card. Not empty, and no other card has it.
  final String id;

  /// The card above this one. Null for a card at the top.
  final String? parentId;

  /// Creates a card.
  const RefractionHierarchyItem({required this.id, this.parentId});

  @override
  bool operator ==(Object other) =>
      other is RefractionHierarchyItem &&
      other.id == id &&
      other.parentId == parentId;

  @override
  int get hashCode => Object.hash(id, parentId);
}

/// Cards arranged as a tree, such as who reports to whom, joined by lines, in
/// a view that scrolls both ways.
///
/// The canvas places the cards; [itemBuilder] draws them, each in [cardSize]
/// grown with the reader's text size. It starts with the first top card in the
/// middle, and keeps the card that has the focus in view when the tree changes.
/// Without a bounded height it takes most of the window's.
///
/// Items with an empty or repeated id, a missing parent or a cycle throw an
/// [ArgumentError].
///
/// ```dart
/// RefractionHierarchyCanvas(
///   items: const [
///     RefractionHierarchyItem(id: 'ada'),
///     RefractionHierarchyItem(id: 'alan', parentId: 'ada'),
///   ],
///   itemBuilder: (context, id) => RefractionCard(child: Text(names[id]!)),
/// )
/// ```
///
/// See also:
///
///  * [RefractionGraphView], a graph whose nodes are placed by hand.
class RefractionHierarchyCanvas extends StatefulWidget {
  /// The cards. Their order is the order of the cards beside each other.
  final List<RefractionHierarchyItem> items;

  /// Draws one card.
  final Widget Function(BuildContext context, String id) itemBuilder;

  /// The way the levels follow each other: top to bottom, or from the start of
  /// the reading direction to its end.
  final Axis orientation;

  /// How much the whole tree is magnified.
  final double scale;

  /// The size of every card at normal text size.
  final Size cardSize;

  /// The space between cards beside each other.
  final double siblingGap;

  /// The space between levels, which the lines cross.
  final double levelGap;

  /// The space around the tree.
  final double padding;

  /// What a screen reader says after a card, from its level, 1 at the top.
  final String Function(int level) levelLabel;

  /// Creates a tree of cards.
  const RefractionHierarchyCanvas({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.orientation = Axis.vertical,
    this.scale = 1,
    this.cardSize = const Size(248, 164),
    this.siblingGap = 24,
    this.levelGap = 64,
    this.padding = 24,
    this.levelLabel = _level,
  }) : assert(scale > 0 && scale < double.infinity, 'scale must be positive'),
       assert(
         siblingGap >= 0 && levelGap >= 0 && padding >= 0,
         'gaps and padding must not be negative',
       );

  static String _level(int level) => 'Level $level';

  @override
  State<RefractionHierarchyCanvas> createState() =>
      _RefractionHierarchyCanvasState();
}

class _RefractionHierarchyCanvasState extends State<RefractionHierarchyCanvas> {
  final _horizontal = ScrollController();
  final _vertical = ScrollController();

  /// What the view was last placed for.
  (List<RefractionHierarchyItem>, Axis, double, Size)? _placed;

  @override
  void dispose() {
    _horizontal.dispose();
    _vertical.dispose();
    super.dispose();
  }

  /// Brings the focused card into view, or the first top card to the middle.
  void _place(HierarchyPlaces places, Size card, Size viewport) {
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused != null &&
        focused.findAncestorStateOfType<_RefractionHierarchyCanvasState>() ==
            this) {
      Scrollable.ensureVisible(
        focused,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
      return;
    }
    final root = widget.items.where((item) => item.parentId == null).first;
    final centre = places.cards[root.id]! + card.center(Offset.zero);
    void jump(ScrollController controller, double offset) =>
        controller.jumpTo(offset.clamp(0, controller.position.maxScrollExtent));
    final down = widget.orientation == Axis.vertical;
    // Offsets count from the start side, so this holds in right-to-left too.
    jump(_horizontal, down ? centre.dx * widget.scale - viewport.width / 2 : 0);
    jump(_vertical, down ? 0 : centre.dy * widget.scale - viewport.height / 2);
  }

  Map<String, int> _levels() {
    final parents = {for (final i in widget.items) i.id: i.parentId};
    final levels = <String, int>{};
    int level(String id) => levels[id] ??= switch (parents[id]) {
      null => 1,
      final parent => level(parent) + 1,
    };
    for (final item in widget.items) {
      level(item.id);
    }
    return levels;
  }

  @override
  Widget build(BuildContext context) {
    final grow = math.max(1.0, MediaQuery.textScalerOf(context).scale(14) / 14);
    final card = widget.cardSize * grow;
    final places = layoutHierarchy(
      [for (final i in widget.items) (id: i.id, parentId: i.parentId)],
      orientation: widget.orientation,
      card: card,
      siblingGap: widget.siblingGap,
      levelGap: widget.levelGap,
      padding: widget.padding,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final window = MediaQuery.sizeOf(context).height;
        final viewport = Size(
          constraints.maxWidth,
          constraints.hasBoundedHeight
              ? constraints.maxHeight
              : math.max(360, math.min(window * 0.68, 680)),
        );
        final placed = (
          widget.items,
          widget.orientation,
          widget.scale,
          places.size,
        );
        final last = _placed;
        if (widget.items.isNotEmpty &&
            (last == null ||
                !listEquals(last.$1, placed.$1) ||
                last.$2 != placed.$2 ||
                last.$3 != placed.$3 ||
                last.$4 != placed.$4)) {
          _placed = (List.of(widget.items), placed.$2, placed.$3, placed.$4);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _place(places, card, viewport);
          });
        }
        return SizedBox(height: viewport.height, child: _view(places, card));
      },
    );
  }

  Widget _view(HierarchyPlaces places, Size card) => KeyboardScrollRegion(
    horizontal: _horizontal,
    vertical: _vertical,
    child: LayoutBuilder(
      builder: (context, constraints) => Scrollbar(
        controller: _vertical,
        child: Scrollbar(
          controller: _horizontal,
          notificationPredicate: (n) => n.depth == 1,
          child: SingleChildScrollView(
            controller: _vertical,
            child: SingleChildScrollView(
              controller: _horizontal,
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: constraints.maxWidth,
                  minHeight: constraints.maxHeight,
                ),
                child: Align(
                  alignment: Alignment.topCenter,
                  widthFactor: 1,
                  heightFactor: 1,
                  child: _tree(places, card),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _tree(HierarchyPlaces places, Size card) {
    if (widget.items.isEmpty) return const SizedBox.shrink();
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final levels = _levels();
    Rect rect(String id) {
      final at = places.cards[id]!;
      final left = rtl ? places.size.width - at.dx - card.width : at.dx;
      return Offset(left, at.dy) & card;
    }

    return SizedBox.fromSize(
      size: places.size * widget.scale,
      child: FittedBox(
        fit: BoxFit.fill,
        child: SizedBox.fromSize(
          size: places.size,
          child: CustomPaint(
            painter: _HierarchyLines(
              edges: [
                for (final item in widget.items)
                  if (item.parentId case final parent?)
                    (rect(parent), rect(item.id)),
              ],
              orientation: widget.orientation,
              levelGap: widget.levelGap,
              rtl: rtl,
              color: context.refractionColors.mutedForeground.withValues(
                alpha: 0.5,
              ),
            ),
            child: Stack(
              children: [
                for (final item in widget.items)
                  Positioned.fromRect(
                    key: ValueKey(item.id),
                    rect: rect(item.id),
                    child: Semantics(
                      container: true,
                      explicitChildNodes: true,
                      hint: widget.levelLabel(levels[item.id]!),
                      child: widget.itemBuilder(context, item.id),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The elbows from every card to the cards below it.
class _HierarchyLines extends CustomPainter {
  final List<(Rect, Rect)> edges;
  final Axis orientation;
  final double levelGap;
  final bool rtl;
  final Color color;

  const _HierarchyLines({
    required this.edges,
    required this.orientation,
    required this.levelGap,
    required this.rtl,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final (parent, child) in edges) {
      final List<Offset> points;
      if (orientation == Axis.vertical) {
        final middle = parent.bottom + levelGap / 2;
        points = [
          parent.bottomCenter,
          Offset(parent.center.dx, middle),
          Offset(child.center.dx, middle),
          child.topCenter,
        ];
      } else {
        final from = rtl ? parent.centerLeft : parent.centerRight;
        final middle = from.dx + (rtl ? -levelGap : levelGap) / 2;
        points = [
          from,
          Offset(middle, from.dy),
          Offset(middle, child.center.dy),
          rtl ? child.centerRight : child.centerLeft,
        ];
      }
      canvas.drawPath(Path()..addPolygon(points, false), paint);
    }
  }

  // The edges are a new list at every build.
  @override
  bool shouldRepaint(_HierarchyLines oldDelegate) => true;
}
