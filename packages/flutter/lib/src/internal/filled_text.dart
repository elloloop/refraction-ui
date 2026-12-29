import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A fill behind the letters of a text from [start] up to [end], which count
/// like those of a [TextSelection].
///
/// It reaches [padding] past the letters and takes no room for that.
typedef TextFill = ({
  int start,
  int end,
  Color color,
  BorderRadius borderRadius,
  EdgeInsets padding,
});

/// [text] with [before] more room in front of it and [after] more behind it,
/// which a fill that reaches past the letters beside it lies in. [spacing] is
/// the letter spacing it has anyway.
///
/// The room is letter spacing of its first and last letter, so the text stays
/// the same to copy, to hear and to break into lines.
List<TextSpan> textWithRoom(
  String text, {
  TextStyle? style,
  double spacing = 0,
  double before = 0,
  double after = 0,
}) {
  TextSpan span(String words, [double room = 0]) => TextSpan(
    text: words,
    style: room == 0
        ? style
        : (style ?? const TextStyle()).copyWith(letterSpacing: spacing + room),
  );
  if (text.isEmpty) return [span(text)];
  final letters = text.characters;
  // A line that ends here has no room to give.
  final first = before > 0 && !text.startsWith('\n') ? letters.first : '';
  final last = after > 0 && !text.endsWith('\n') ? letters.last : '';
  if (letters.length < 2) {
    return [
      span(text, (first.isEmpty ? 0 : before) + (last.isEmpty ? 0 : after)),
    ];
  }
  final middle = text.substring(first.length, text.length - last.length);
  return [
    if (first.isNotEmpty) span(first, before),
    if (middle.isNotEmpty) span(middle),
    if (last.isNotEmpty) span(last, after),
  ];
}

/// The text that [box] draws, or null when it draws none.
RenderParagraph? paragraphIn(RenderObject? box) {
  if (box == null || box is RenderParagraph) return box as RenderParagraph?;
  RenderParagraph? found;
  box.visitChildren((child) => found ??= paragraphIn(child));
  return found;
}

/// A [Text] with fills behind some of its letters.
///
/// The `backgroundColor` of a [TextStyle] is as high as its line and has square
/// corners. A fill is as high as its letters, has corners, and starts anew on
/// each line, like the background of an inline element on the web.
class FilledText extends SingleChildRenderObjectWidget {
  final List<TextFill> fills;

  const FilledText({
    super.key,
    required this.fills,
    required Widget super.child,
  });

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFilledText(fills);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderFilledText).fills = fills;
}

class _RenderFilledText extends RenderProxyBox {
  List<TextFill> _fills;

  _RenderFilledText(this._fills);

  set fills(List<TextFill> value) {
    if (listEquals(value, _fills)) return;
    _fills = value;
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_fills.isNotEmpty) {
      if (paragraphIn(child) case final paragraph?) {
        _paintFills(
          context.canvas,
          paragraph,
          offset + paragraph.localToGlobal(Offset.zero, ancestor: this),
        );
      }
    }
    super.paint(context, offset);
  }

  void _paintFills(Canvas canvas, RenderParagraph paragraph, Offset place) {
    for (final fill in _fills) {
      final paint = Paint()..color = fill.color;
      for (final letters in _lines(paragraph, fill)) {
        // What does not fit is cut off, and its fill with it.
        final shown = letters.intersect(Offset.zero & paragraph.size);
        if (shown.width <= 0 || shown.height <= 0) continue;
        canvas.drawRRect(
          fill.borderRadius.toRRect(
            fill.padding.inflateRect(shown.shift(place)),
          ),
          paint,
        );
      }
    }
  }

  static final _pieces = RegExp(r'(\s+)|\S+');

  /// One box for each line that [fill] is on. The letters of a line come in
  /// several where the font changes, such as at an emoji.
  static List<Rect> _lines(RenderParagraph paragraph, TextFill fill) {
    final lines = <Rect>[];
    void add(Rect letters) {
      final last = lines.lastOrNull;
      if (last != null &&
          _onOneLine(letters, last) &&
          letters.left < last.right + 1 &&
          letters.right > last.left - 1) {
        lines.last = last.expandToInclude(letters);
      } else {
        lines.add(letters);
      }
    }

    final text = paragraph.text.toPlainText(includeSemanticsLabels: false);
    var space = const <Rect>[];
    for (final piece in _pieces.allMatches(
      text.substring(fill.start, fill.end),
    )) {
      final boxes = [
        for (final box in paragraph.getBoxesForSelection(
          TextSelection(
            baseOffset: fill.start + piece.start,
            extentOffset: fill.start + piece.end,
          ),
        ))
          box.toRect(),
      ];
      if (piece[1] != null) {
        space = boxes;
        continue;
      }
      if (boxes.isEmpty) continue;
      // The space where a line ends has no fill.
      space.where((box) => _onOneLine(box, boxes.first)).forEach(add);
      space = const [];
      boxes.forEach(add);
    }
    space.forEach(add);
    return lines;
  }

  static bool _onOneLine(Rect a, Rect b) =>
      a.center.dy > b.top && a.center.dy < b.bottom;
}
