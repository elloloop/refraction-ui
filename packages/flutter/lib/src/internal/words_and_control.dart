import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Puts a control at the end of the row and its words at the start, or the
/// control below the words where they would get less than [wordsMinWidth].
///
/// A layout builder could not do this: it has no size of its own, which a
/// dialog around it asks for, and it would build the control anew.
class WordsAndControl extends MultiChildRenderObjectWidget {
  final double wordsMinWidth;

  /// The part of the width that is enough for the words, where that is less
  /// than [wordsMinWidth].
  final double wordsMinShare;

  /// The room at the start of the words that counts on top of their least
  /// width, such as that of an icon.
  final double wordsLead;

  /// The room between the two in a row.
  final double gap;

  /// The room between the two when the control is below.
  final double belowGap;

  /// Whether the control stays at the end when it is below.
  final bool belowAtEnd;

  /// Whether the words also need the width of their longest line: the control
  /// goes below rather than break them.
  final bool wholeWords;

  /// Whether the two start at the same height in a row, where they are centred
  /// on each other without it.
  final bool besideAtTop;

  WordsAndControl({
    super.key,
    required this.wordsMinWidth,
    this.wordsMinShare = 1,
    this.wordsLead = 0,
    required this.gap,
    required this.belowGap,
    this.belowAtEnd = false,
    this.besideAtTop = false,
    this.wholeWords = false,
    required Widget words,
    required Widget control,
  }) : super(children: [words, control]);

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderWordsAndControl(
        wordsMinWidth: wordsMinWidth,
        wordsMinShare: wordsMinShare,
        wordsLead: wordsLead,
        gap: gap,
        belowGap: belowGap,
        belowAtEnd: belowAtEnd,
        besideAtTop: besideAtTop,
        wholeWords: wholeWords,
        textDirection: Directionality.of(context),
      );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderWordsAndControl).update(
      wordsMinWidth: wordsMinWidth,
      wordsMinShare: wordsMinShare,
      wordsLead: wordsLead,
      gap: gap,
      belowGap: belowGap,
      belowAtEnd: belowAtEnd,
      besideAtTop: besideAtTop,
      wholeWords: wholeWords,
      textDirection: Directionality.of(context),
    );
  }
}

class _ParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderWordsAndControl extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ParentData> {
  _RenderWordsAndControl({
    required double wordsMinWidth,
    required double wordsMinShare,
    required double wordsLead,
    required double gap,
    required double belowGap,
    required bool belowAtEnd,
    required bool besideAtTop,
    required bool wholeWords,
    required TextDirection textDirection,
  }) : _wholeWords = wholeWords,
       _wordsMinWidth = wordsMinWidth,
       _wordsMinShare = wordsMinShare,
       _wordsLead = wordsLead,
       _gap = gap,
       _belowGap = belowGap,
       _belowAtEnd = belowAtEnd,
       _besideAtTop = besideAtTop,
       _textDirection = textDirection;

  double _wordsMinWidth;
  double _wordsMinShare;
  double _wordsLead;
  double _gap;
  double _belowGap;
  bool _belowAtEnd;
  bool _besideAtTop;
  bool _wholeWords;
  TextDirection _textDirection;

  void update({
    required double wordsMinWidth,
    required double wordsMinShare,
    required double wordsLead,
    required double gap,
    required double belowGap,
    required bool belowAtEnd,
    required bool besideAtTop,
    required bool wholeWords,
    required TextDirection textDirection,
  }) {
    if (wordsMinWidth == _wordsMinWidth &&
        wordsMinShare == _wordsMinShare &&
        wordsLead == _wordsLead &&
        gap == _gap &&
        belowGap == _belowGap &&
        belowAtEnd == _belowAtEnd &&
        besideAtTop == _besideAtTop &&
        wholeWords == _wholeWords &&
        textDirection == _textDirection) {
      return;
    }
    _wordsMinWidth = wordsMinWidth;
    _wordsMinShare = wordsMinShare;
    _wordsLead = wordsLead;
    _gap = gap;
    _belowGap = belowGap;
    _belowAtEnd = belowAtEnd;
    _besideAtTop = besideAtTop;
    _wholeWords = wholeWords;
    _textDirection = textDirection;
    markNeedsLayout();
  }

  RenderBox get _words => firstChild!;
  RenderBox get _control => lastChild!;

  /// A row with room between its children asks for less than nothing when it has
  /// none of them.
  double get _controlWidth =>
      math.max(0, _control.getMaxIntrinsicWidth(double.infinity));

  /// The width of the words beside the control, or null where it goes below.
  double? _besideWidth(double width) {
    final words = width - _controlWidth - _gap;
    var enough = math.min(_wordsMinWidth, _wordsMinShare * width);
    if (_wholeWords) {
      enough = math.max(enough, _words.getMaxIntrinsicWidth(double.infinity));
    }
    return words >= enough + _wordsLead ? words : null;
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ParentData) child.parentData = _ParentData();
  }

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _words.getMinIntrinsicWidth(double.infinity),
    _control.getMinIntrinsicWidth(double.infinity),
  );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      math.max(
        _wordsMinWidth + _wordsLead,
        _words.getMaxIntrinsicWidth(double.infinity),
      ) +
      _gap +
      _controlWidth;

  double _heightFor(
    double width,
    double Function(RenderBox child, double width) heightOf,
  ) {
    final words = _besideWidth(width);
    return words == null
        ? heightOf(_words, width) + _belowGap + heightOf(_control, width)
        : math.max(heightOf(_words, words), heightOf(_control, _controlWidth));
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _heightFor(width, (child, width) => child.getMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _heightFor(width, (child, width) => child.getMaxIntrinsicHeight(width));

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToFirstActualBaseline(baseline);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _layout(constraints, ChildLayoutHelper.dryLayoutChild, place: false);

  @override
  void performLayout() {
    size = _layout(constraints, ChildLayoutHelper.layoutChild, place: true);
  }

  Size _layout(
    BoxConstraints constraints,
    Size Function(RenderBox child, BoxConstraints constraints) layoutChild, {
    required bool place,
  }) {
    final width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : getMaxIntrinsicWidth(double.infinity);
    final beside = _besideWidth(width);
    final words = layoutChild(
      _words,
      BoxConstraints(maxWidth: beside ?? width),
    );
    final control = layoutChild(
      _control,
      BoxConstraints(maxWidth: beside == null ? width : _controlWidth),
    );
    final height = beside == null
        ? words.height + _belowGap + control.height
        : math.max(words.height, control.height);
    if (place) {
      final rtl = _textDirection == TextDirection.rtl;
      void put(RenderBox child, Size size, {required bool atEnd, double? top}) {
        (child.parentData! as _ParentData).offset = Offset(
          atEnd == rtl ? 0 : width - size.width,
          top ?? (_besideAtTop ? 0 : (height - size.height) / 2),
        );
      }

      if (beside == null) {
        put(_words, words, atEnd: false, top: 0);
        put(
          _control,
          control,
          atEnd: _belowAtEnd,
          top: words.height + _belowGap,
        );
      } else {
        put(_words, words, atEnd: false);
        put(_control, control, atEnd: true);
      }
    }
    return constraints.constrain(Size(width, height));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
