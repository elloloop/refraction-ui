import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'filled_text.dart';

/// Where a [TextPart] leads.
class TextLink {
  /// What a press on it does, or Enter while it has the focus.
  final VoidCallback onPressed;

  /// Its look under the pointer, on top of its own.
  final TextStyle? hoverStyle;

  /// Where it leads, for a web page to say so.
  final Uri? address;

  TextLink({required this.onPressed, this.hoverStyle, this.address});
}

/// A stretch of a [LinkedText] that looks the same from end to end.
class TextPart {
  final String text;

  /// Stands in the line in place of the [text].
  final Widget? child;

  /// The whole style of the [text].
  final TextStyle style;

  /// Parts of one link share it.
  final TextLink? link;

  /// A fill behind the [text], with round corners.
  final Color? fill;

  /// How far the [fill] reaches past the letters on each side, in their size.
  /// Plain words beside them make that room, as they do on a web page.
  final double room;

  const TextPart(
    this.text, {
    required this.style,
    this.link,
    this.fill,
    this.room = 0,
  }) : child = null;

  const TextPart.widget(Widget this.child, {required this.style, this.link})
    : text = '\uFFFC',
      fill = null,
      room = 0;
}

/// Text with links in it that wrap with the words around them, and that Tab
/// reaches one after the other.
///
/// Flutter gives a span no focus and no fill with corners. Each link has a
/// focus node over the text here, and rings and fills are painted where the
/// text says that its words are.
class LinkedText extends StatefulWidget {
  final List<TextPart> parts;
  final TextStyle style;
  final TextAlign? textAlign;
  final Color ringColor;
  final double ringWidth;

  /// The corners of fills and rings.
  final BorderRadius borderRadius;

  const LinkedText({
    super.key,
    required this.parts,
    required this.style,
    this.textAlign,
    required this.ringColor,
    required this.ringWidth,
    required this.borderRadius,
  });

  @override
  State<LinkedText> createState() => _LinkedTextState();
}

class _LinkedTextState extends State<LinkedText> {
  List<TextLink> _links = const [];
  final List<TapGestureRecognizer> _taps = [];
  int? _hovered;
  int? _focused;

  @override
  void initState() {
    super.initState();
    _collectLinks();
  }

  @override
  void didUpdateWidget(LinkedText old) {
    super.didUpdateWidget(old);
    _collectLinks();
  }

  void _collectLinks() {
    _links = {for (final part in widget.parts) ?part.link}.toList();
    while (_taps.length < _links.length) {
      final index = _taps.length;
      _taps.add(TapGestureRecognizer()..onTap = () => _press(index));
    }
    while (_taps.length > _links.length) {
      _taps.removeLast().dispose();
    }
    if ((_hovered ?? 0) >= _links.length) _hovered = null;
    if ((_focused ?? 0) >= _links.length) _focused = null;
  }

  @override
  void dispose() {
    for (final tap in _taps) {
      tap.dispose();
    }
    super.dispose();
  }

  void _press(int index) => _links[index].onPressed();

  void _hover(int index, bool hovered) {
    // A text that is taken away under the pointer still hears that it left.
    if (!mounted || (_hovered == index) == hovered) return;
    setState(() => _hovered = hovered ? index : null);
  }

  void _focus(int index, bool focused) {
    if ((_focused == index) == focused) return;
    setState(() => _focused = focused ? index : null);
  }

  KeyEventResult _onKeyEvent(int index, KeyEvent event) {
    if (event is! KeyDownEvent ||
        (event.logicalKey != LogicalKeyboardKey.enter &&
            event.logicalKey != LogicalKeyboardKey.numpadEnter)) {
      return KeyEventResult.ignored;
    }
    _press(index);
    return KeyEventResult.handled;
  }

  InlineSpan _span(
    TextPart part,
    int? link, {
    double before = 0,
    double after = 0,
  }) {
    final child = part.child;
    // A link is one stretch of text, so that it is read as one.
    if (child == null && link == null && (before > 0 || after > 0)) {
      return TextSpan(
        children: textWithRoom(
          part.text,
          style: part.style,
          spacing: part.style.letterSpacing ?? widget.style.letterSpacing ?? 0,
          before: before,
          after: after,
        ),
      );
    }
    if (child == null) {
      return TextSpan(
        text: part.text,
        style: link != null && link == _hovered
            ? part.style.merge(_links[link].hoverStyle)
            : part.style,
        recognizer: link == null ? null : _taps[link],
        onEnter: link == null ? null : (_) => _hover(link, true),
        onExit: link == null ? null : (_) => _hover(link, false),
      );
    }
    return WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: link == null
          ? child
          : Semantics(
              link: true,
              linkUrl: _links[link].address,
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(onTap: () => _press(link), child: child),
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final spans = <InlineSpan>[];
    final fills = <_Mark>[];
    final focused = <_Mark>[];
    var offset = 0;
    double room(TextPart part) =>
        part.room == 0 ? 0 : scaler.scale(part.style.fontSize!) * part.room;
    // What a part beside a filled one gives it.
    double given(int index) {
      if (index < 0 || index >= widget.parts.length) return 0;
      return room(widget.parts[index]);
    }

    for (final (index, part) in widget.parts.indexed) {
      final range = TextRange(start: offset, end: offset + part.text.length);
      final link = part.link == null ? null : _links.indexOf(part.link!);
      offset = range.end;
      final plain = part.fill == null;
      spans.add(
        _span(
          part,
          link,
          before: plain ? given(index - 1) : 0,
          after: plain ? given(index + 1) : 0,
        ),
      );
      final height = part.child == null && part.style.fontSize != null
          ? scaler.scale(part.style.fontSize!) * 1.42
          : null;
      if (part.fill case final fill?) {
        fills.add(
          _Mark(
            range,
            height,
            Paint()..color = fill,
            reach: part.room == 0 ? null : room(part),
          ),
        );
      }
      if (link != null && link == _focused) {
        focused.add(
          _Mark(
            range,
            height,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = widget.ringWidth
              ..color = widget.ringColor,
          ),
        );
      }
    }

    final text = Text.rich(
      TextSpan(children: spans),
      style: widget.style,
      textAlign: widget.textAlign,
    );
    if (fills.isEmpty && _links.isEmpty) return text;
    final marked = CustomPaint(
      painter: _Marks(this, fills, reach: 3),
      foregroundPainter: _Marks(
        this,
        widget.ringWidth > 0 ? focused : const [],
        reach: 1 + widget.ringWidth / 2,
      ),
      child: text,
    );
    if (_links.isEmpty) return marked;
    return Stack(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        marked,
        for (final (index, _) in _links.indexed)
          Positioned.fill(
            child: IgnorePointer(
              child: Focus(
                debugLabel: 'Link',
                // The words of the link tell a screen reader what it is.
                includeSemantics: false,
                onFocusChange: (focused) => _focus(index, focused),
                onKeyEvent: (_, event) => _onKeyEvent(index, event),
                child: const SizedBox.expand(),
              ),
            ),
          ),
      ],
    );
  }

  /// The text as it is laid out, for the painters.
  RenderParagraph? get _paragraph {
    RenderParagraph? found;
    void visit(RenderObject object) {
      if (found != null) return;
      if (object is RenderParagraph) {
        found = object;
      } else {
        object.visitChildren(visit);
      }
    }

    final own = context.findRenderObject();
    if (own != null) visit(own);
    return found;
  }
}

/// What is painted behind or over a stretch of text.
class _Mark {
  final TextRange range;

  /// How high it is in the middle of its line, which it fills without it.
  final double? height;
  final Paint paint;

  /// In place of the reach of its painter.
  final double? reach;

  const _Mark(this.range, this.height, this.paint, {this.reach});
}

class _Marks extends CustomPainter {
  final _LinkedTextState text;
  final List<_Mark> marks;

  /// How far a mark goes beyond the words on each side.
  final double reach;

  const _Marks(this.text, this.marks, {required this.reach});

  @override
  void paint(Canvas canvas, Size size) {
    if (marks.isEmpty) return;
    final paragraph = text._paragraph;
    if (paragraph == null) return;
    final radius = text.widget.borderRadius;
    for (final mark in marks) {
      final lines = <Rect>[];
      for (final box in paragraph.getBoxesForSelection(
        TextSelection(
          baseOffset: mark.range.start,
          extentOffset: mark.range.end,
        ),
      )) {
        final rect = box.toRect();
        final last = lines.lastOrNull;
        if (last != null &&
            rect.center.dy > last.top &&
            rect.center.dy < last.bottom) {
          lines.last = last.expandToInclude(rect);
        } else {
          lines.add(rect);
        }
      }
      for (final line in lines) {
        canvas.drawRRect(
          radius.toRRect(
            Rect.fromCenter(
              center: line.center,
              width: line.width + 2 * (mark.reach ?? reach),
              height: mark.height ?? line.height,
            ),
          ),
          mark.paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Marks old) => marks.isNotEmpty || old.marks.isNotEmpty;
}
