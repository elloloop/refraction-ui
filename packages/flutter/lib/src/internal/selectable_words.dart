import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../theme/refraction_theme.dart';

/// Makes the words of [child] ones a person can select and copy, as the text
/// of a web page is: by dragging a mouse or holding a finger, with the keyboard
/// or the platform's menu. Words that are set one below the other are copied
/// on lines of their own.
///
/// For the package's own widgets. A press target inside it keeps its presses.
/// One around it, such as a row that opens, would lose them to the selection,
/// so there it adds none. Keep what is not part of the words, such as line
/// numbers, prompts and the labels of buttons, in [UnselectableWords].
///
/// Inside a selection area of the app it adds none, so that one selection runs
/// through the app's words and these. It adds none either where there is no
/// [Overlay] or no Material localizations for the menu, as outside an app.
class SelectableWords extends StatelessWidget {
  final Widget child;

  /// What is painted behind selected words. A wash of the theme's primary
  /// colour by default; give one on a surface of that colour.
  final Color? color;

  /// Whether a press around the words may be lost to them, because it only
  /// gives the focus.
  final bool takesPresses;

  const SelectableWords({
    super.key,
    this.color,
    this.takesPresses = false,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (context.dependOnInheritedWidgetOfExactType<_Unselectable>() != null) {
      return child;
    }
    final inArea = SelectionContainer.maybeOf(context) != null;
    if (!inArea &&
        (!takesPresses && _isPressed(context) ||
            Overlay.maybeOf(context) == null ||
            Localizations.of<MaterialLocalizations>(
                  context,
                  MaterialLocalizations,
                ) ==
                null)) {
      return child;
    }
    final words = DefaultSelectionStyle.merge(
      selectionColor:
          color ?? context.refractionColors.primary.withValues(alpha: 0.2),
      child: _Lines(endsLine: false, child: child),
    );
    return inArea ? words : _Area(child: words);
  }
}

/// Whether a press on what stands at [context] is for a widget around it. What
/// is around a scroll view or a whole screen, such as a detector that closes
/// the keyboard, does not count.
bool _isPressed(BuildContext context) {
  var pressed = false;
  context.visitAncestorElements((element) {
    final widget = element.widget;
    if (widget is Scrollable || widget is Scaffold || widget is Overlay) {
      return false;
    }
    pressed =
        widget is GestureDetector &&
        (widget.onTap != null ||
            widget.onTapUp != null ||
            widget.onTapDown != null);
    return !pressed;
  });
  return pressed;
}

/// A row of a list inside [SelectableWords], which is copied on a line of its
/// own. A scroll view runs the words of its rows together without it.
class SelectableLine extends StatelessWidget {
  final Widget child;

  const SelectableLine({super.key, required this.child});

  @override
  Widget build(BuildContext context) => _Lines(endsLine: true, child: child);
}

/// Words that are no part of what a person selects, in [SelectableWords] or in
/// a selection area of the app.
class UnselectableWords extends StatelessWidget {
  final Widget child;

  const UnselectableWords({super.key, required this.child});

  @override
  Widget build(BuildContext context) =>
      _Unselectable(child: SelectionContainer.disabled(child: child));
}

/// The focus a selection takes when its words are pressed. It is no tab stop,
/// and a scroll region around it goes on answering its keys.
class SelectionFocusNode extends FocusNode {
  SelectionFocusNode()
    : super(debugLabel: 'SelectableWords', skipTraversal: true);
}

class _Unselectable extends InheritedWidget {
  const _Unselectable({required super.child});

  @override
  bool updateShouldNotify(_Unselectable oldWidget) => false;
}

class _Area extends StatefulWidget {
  final Widget child;

  const _Area({required this.child});

  @override
  State<_Area> createState() => _AreaState();
}

class _AreaState extends State<_Area> {
  final _focus = SelectionFocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      SelectionArea(focusNode: _focus, child: widget.child);
}

class _Lines extends StatefulWidget {
  final bool endsLine;
  final Widget child;

  const _Lines({required this.endsLine, required this.child});

  @override
  State<_Lines> createState() => _LinesState();
}

class _LinesState extends State<_Lines> {
  late final _delegate = _LinesDelegate(endsLine: widget.endsLine);

  @override
  void dispose() {
    _delegate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      SelectionContainer(delegate: _delegate, child: widget.child);
}

/// Flutter joins what is selected in separate widgets with nothing between.
/// This sets a new line where one stands below the other.
class _LinesDelegate extends StaticSelectionContainerDelegate {
  /// Words on one line that stand further apart than this have a space between
  /// them when they are copied.
  static const double _gap = 0.5;

  final bool endsLine;

  _LinesDelegate({required this.endsLine});

  static Rect _onScreen(Selectable selectable, Rect box) =>
      MatrixUtils.transformRect(selectable.getTransformTo(null), box);

  @override
  SelectedContent? getSelectedContent() {
    final text = StringBuffer();
    Rect? before;
    var lineEnded = false;
    for (final selectable in selectables) {
      final words = selectable.getSelectedContent()?.plainText;
      if (words == null || words.isEmpty) continue;
      final boxes = selectable.boundingBoxes;
      final first = _onScreen(selectable, boxes.first);
      if (before != null && !lineEnded) {
        final middle = first.center.dy;
        if (middle <= before.top || middle >= before.bottom) {
          text.write('\n');
        } else if (first.left - before.right > _gap ||
            before.left - first.right > _gap) {
          text.write(' ');
        }
      }
      text.write(words);
      lineEnded = words.endsWith('\n');
      before = _onScreen(selectable, boxes.last);
    }
    if (before == null) return null;
    var plain = text.toString();
    if (endsLine) {
      if (!lineEnded) plain = '$plain\n';
    } else if (lineEnded) {
      // The last row of a list ends the words, not a line.
      plain = plain.substring(0, plain.length - 1);
    }
    return SelectedContent(plainText: plain);
  }
}
