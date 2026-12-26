import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The animated box that draws [of], or the only one there is.
AnimatedContainer drawnBox(WidgetTester tester, [Finder? of]) => tester.widget(
  of == null
      ? find.byType(AnimatedContainer)
      : find.ancestor(of: of, matching: find.byType(AnimatedContainer)).first,
);

/// Every animated box, in order.
Iterable<AnimatedContainer> drawnBoxes(WidgetTester tester) =>
    tester.widgetList(find.byType(AnimatedContainer));

/// The fill, outline and corners of [box].
BoxDecoration look(AnimatedContainer box) => box.decoration! as BoxDecoration;

/// The outline of [box].
BorderSide outline(AnimatedContainer box) => (look(box).border! as Border).top;

/// The focus ring over [box], if it shows one.
BorderSide? ring(AnimatedContainer box) {
  final decoration = box.foregroundDecoration as BoxDecoration?;
  return (decoration?.border as Border?)?.top;
}

/// Presses [key] and draws what comes of it.
Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
}
