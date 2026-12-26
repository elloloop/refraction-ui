import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The height of one line of text in [style], as large as a person has scaled
/// it.
double lineHeightOf(BuildContext context, TextStyle style) =>
    _measure(context, style).height;

/// How far a mark of [markSize] and the text beside it go down, so that the
/// middle of the mark is level with the middle of the first line's capitals.
/// One of the two stays where it is, whatever the size of the text and however
/// far a person has scaled it.
({double mark, double text}) firstLineInsets(
  BuildContext context, {
  required double markSize,
  required TextStyle style,
}) {
  final difference = _measure(context, style).middle - markSize / 2;
  return (mark: math.max(0, difference), text: math.max(0, -difference));
}

({double height, double middle}) _measure(
  BuildContext context,
  TextStyle style,
) {
  final scaler = MediaQuery.textScalerOf(context);
  final painter = TextPainter(
    text: TextSpan(text: '\u200B', style: style),
    textDirection: Directionality.of(context),
    textScaler: scaler,
  )..layout();
  final baseline = painter.computeDistanceToActualBaseline(
    TextBaseline.alphabetic,
  );
  // Capitals are close to 0.72 of the size of the text in the fonts of every
  // platform. The middle of the line itself is lower or higher than theirs,
  // depending on the font.
  final capitals = 0.72 * scaler.scale(style.fontSize ?? kDefaultFontSize);
  final measured = (height: painter.height, middle: baseline - capitals / 2);
  painter.dispose();
  return measured;
}
