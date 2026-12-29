import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'chart_look.dart';
import 'chart_tooltip.dart';
import 'focus_ring.dart';
import 'modifier_keys.dart';

/// What one bar, point or slice says.
typedef ChartMark = ({Color color, String? name, String? label, String value});

/// Where it is in the drawing: its middle, or the free end of a bar, and how far
/// it reaches from there, sideways and up and down.
typedef ChartPlace = ({Offset at, Size reach});

/// How far beside a mark the pointer still finds it.
const double _pointerReach = 24;

/// The room between a mark and its tooltip.
const double _tooltipGap = 8;

/// A screen reader reads all of it at once, so it has an end.
const int _mostRead = 50;

/// A mark in words: "Costs, March: 1,200".
String chartMarkText(ChartMark mark) {
  final what = [
    mark.name,
    mark.label,
  ].nonNulls.where((text) => text.isNotEmpty).join(', ');
  return what.isEmpty ? mark.value : '$what: ${mark.value}';
}

/// The marks in words, for those who cannot see them.
String describeChartMarks(List<ChartMark> marks) => [
  ...marks.take(_mostRead).map(chartMarkText),
  if (marks.length > _mostRead) '…',
].join('; ');

/// Which of [places] is at [at], or near enough to mean.
int? nearestChartPlace(List<ChartPlace> places, Offset at) {
  int? found;
  var leastGap = _pointerReach;
  var leastDistance = double.infinity;
  for (final (i, place) in places.indexed) {
    final away = at - place.at;
    final gap = Offset(
      math.max(0, away.dx.abs() - place.reach.width),
      math.max(0, away.dy.abs() - place.reach.height),
    ).distance;
    if (gap > leastGap) continue;
    if (gap == leastGap && away.distance >= leastDistance) continue;
    found = i;
    leastGap = gap;
    leastDistance = away.distance;
  }
  return found;
}

/// Goes along the [count] places of a chart, of which [active] shows its values:
/// the arrow keys, Home and End go to another, and Escape lets it go. A chart
/// runs from left to right in every language, and so do the keys.
KeyEventResult onChartKey(
  KeyEvent event, {
  required int count,
  required int? active,
  required ValueChanged<int?> show,
}) {
  if (event is KeyUpEvent || count == 0 || shortcutModifierHeld()) {
    return KeyEventResult.ignored;
  }
  final last = count - 1;
  switch (event.logicalKey) {
    case LogicalKeyboardKey.escape when active != null:
      show(null);
    case LogicalKeyboardKey.arrowRight:
      show(active == null ? 0 : math.min(active + 1, last));
    case LogicalKeyboardKey.arrowLeft:
      show(active == null ? last : math.max(active - 1, 0));
    case LogicalKeyboardKey.home:
      show(0);
    case LogicalKeyboardKey.end:
      show(last);
    default:
      return KeyEventResult.ignored;
  }
  return KeyEventResult.handled;
}

/// Draws a chart, and knows what its bars, points or slices say and where they
/// are.
abstract class ChartPainter extends CustomPainter {
  /// In the order in which the arrow keys go through them.
  List<ChartMark> get marks;

  /// The padding around the drawing, in which the text along its axes may
  /// stand. The chart sets it before it lays out or paints.
  EdgeInsets room = EdgeInsets.zero;

  /// Where each of the [marks] is in a drawing of [size].
  List<ChartPlace> places(Size size);

  /// The mark that a pointer at [at] means.
  int? markAt(Size size, Offset at) => nearestChartPlace(places(size), at);
}

/// What tells which value is looked at.
typedef InteractiveChartLook = ({
  Color pointBorder,
  double pointBorderWidth,
  ChartTooltipLook tooltip,
  Color focusRing,
  double focusRingWidth,
  BorderRadius focusRingRadius,
});

/// The drawing of a chart that shows the value under a pointer, a tap or the
/// arrow keys, and is one image with all its values to a screen reader.
class InteractiveChart extends StatefulWidget {
  final ChartPainter painter;
  final EdgeInsetsGeometry padding;

  /// What the chart shows.
  final String? semanticLabel;

  /// Whether a screen reader and the keyboard get to the values: a chart that
  /// says nothing of what it shows is a decoration to them.
  final bool described;
  final InteractiveChartLook look;

  const InteractiveChart({
    super.key,
    required this.painter,
    required this.padding,
    required this.semanticLabel,
    required this.described,
    required this.look,
  });

  @override
  State<InteractiveChart> createState() => _InteractiveChartState();
}

class _InteractiveChartState extends State<InteractiveChart> {
  late final _focusNode = FocusNode(debugLabel: 'InteractiveChart')
    ..addListener(_onFocusChange);
  int? _active;

  /// Whether a press gave the focus: no ring shows then.
  bool _pressed = false;

  /// Where a finger came down.
  Offset? _down;

  List<ChartMark> get _marks => widget.painter.marks;

  EdgeInsets get _padding =>
      widget.padding.resolve(Directionality.maybeOf(context));

  /// Tells [painter] the room around its drawing.
  void _giveRoom() => widget.painter.room = _padding;

  void _onFocusChange() {
    setState(() {
      if (!_focusNode.hasFocus) {
        _active = null;
        _pressed = false;
      }
    });
  }

  void _show(int? index) {
    if (index != _active) setState(() => _active = index);
  }

  void _showAt(Offset at) {
    final size = _padding.deflateSize(context.size!);
    if (size.isEmpty) return;
    _show(widget.painter.markAt(size, at - _padding.topLeft));
  }

  /// A tap, and not the start of a scroll. It is only listened to, so that a
  /// card around the chart still gets it.
  void _onPointerUp(PointerUpEvent event) {
    final down = _down;
    _down = null;
    if (down == null || (event.position - down).distance > kTouchSlop) return;
    if (!_focusNode.hasFocus) setState(() => _pressed = true);
    _focusNode.requestFocus();
    _showAt(event.localPosition);
  }

  @override
  void didUpdateWidget(InteractiveChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_active != null && _active! >= _marks.length) _active = null;
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  ChartTooltipAnchor _anchor(int index, Size size) {
    final padding = _padding;
    final plot = padding.deflateSize(size);
    final (:at, :reach) = plot.isEmpty
        ? (at: plot.center(Offset.zero), reach: Size.zero)
        : widget.painter.places(plot)[index];
    return (
      x: at.dx + padding.left,
      y: at.dy + padding.top,
      gap: math.max(reach.width, chartActivePointRadius) + _tooltipGap,
    );
  }

  Widget _tooltip(int index) {
    final mark = _marks[index];
    return Positioned.fill(
      child: IgnorePointer(
        child: CustomSingleChildLayout(
          delegate: ChartTooltipPlace((size) => _anchor(index, size)),
          child: ChartTooltip(
            look: widget.look.tooltip,
            semanticLabel: chartMarkText(mark),
            label: mark.label,
            rows: [(color: mark.color, name: mark.name, value: mark.value)],
            lines: false,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _giveRoom();
    final look = widget.look;
    final active = _active;
    final described = widget.described && _marks.isNotEmpty;

    final chart = TapRegion(
      onTapOutside: active == null ? null : (_) => _show(null),
      child: Focus(
        focusNode: _focusNode,
        canRequestFocus: described,
        onKeyEvent: (_, event) {
          if (_pressed) setState(() => _pressed = false);
          return onChartKey(
            event,
            count: _marks.length,
            active: _active,
            show: _show,
          );
        },
        includeSemantics: false,
        child: MouseRegion(
          hitTestBehavior: HitTestBehavior.translucent,
          onHover: (event) => _showAt(event.localPosition),
          onExit: (_) => _show(null),
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: (event) => _down = event.position,
            onPointerUp: _onPointerUp,
            onPointerCancel: (_) => _down = null,
            child: Stack(
              alignment: Alignment.topLeft,
              fit: StackFit.passthrough,
              children: [
                _image(
                  described,
                  Padding(
                    padding: widget.padding,
                    child: CustomPaint(
                      size: Size.infinite,
                      painter: widget.painter,
                      foregroundPainter: active == null
                          ? null
                          : _ActivePoint(widget.painter, active, look),
                    ),
                  ),
                ),
                if (focusRing(
                      // Only for focus that came from the keyboard.
                      shown:
                          _focusNode.hasFocus &&
                          !_pressed &&
                          FocusManager.instance.highlightMode ==
                              FocusHighlightMode.traditional,
                      color: look.focusRing,
                      width: look.focusRingWidth,
                      borderRadius: look.focusRingRadius,
                    )
                    case final ring?)
                  Positioned.fill(
                    child: IgnorePointer(child: DecoratedBox(decoration: ring)),
                  ),
                if (active != null) _tooltip(active),
              ],
            ),
          ),
        ),
      ),
    );

    return chart;
  }

  /// The drawing as a screen reader gets it. The tooltip is beside this image,
  /// not in it: one that holds anything is read by its name twice on the web.
  Widget _image(bool described, Widget drawing) {
    if (!described && widget.semanticLabel == null) return drawing;
    return Semantics(
      container: true,
      image: true,
      label: widget.semanticLabel,
      value: described ? describeChartMarks(_marks) : null,
      focusable: described ? true : null,
      focused: described ? _focusNode.hasFocus : null,
      child: drawing,
    );
  }
}

/// The point on the mark that is looked at.
class _ActivePoint extends CustomPainter {
  final ChartPainter chart;
  final int index;
  final InteractiveChartLook look;

  const _ActivePoint(this.chart, this.index, this.look);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    paintChartPoint(
      canvas,
      chart.places(size)[index].at,
      radius: chartActivePointRadius,
      color: chart.marks[index].color,
      borderColor: look.pointBorder,
      borderWidth: look.pointBorderWidth,
    );
  }

  @override
  bool shouldRepaint(_ActivePoint oldDelegate) => true;
}
