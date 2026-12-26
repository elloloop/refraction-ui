import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

/// [child] in the middle of an app with a Refraction theme.
Widget themed(
  Widget child, {
  RefractionThemeData? theme,
  TextDirection direction = TextDirection.ltr,
  double? width,
}) => MaterialApp(
  home: RefractionTheme(
    data: theme ?? RefractionThemeData.minimalLight(),
    child: Directionality(
      textDirection: direction,
      child: Scaffold(
        body: Center(
          child: width == null ? child : SizedBox(width: width, child: child),
        ),
      ),
    ),
  ),
);

/// The square that [icon] is drawn in, where an [Icon] is as large as the box it
/// is in.
Finder drawnIcon(IconData icon) =>
    find.descendant(of: find.byIcon(icon), matching: find.byType(RichText));

/// Moves a mouse over [finder] and waits for what that shows.
Future<TestGesture> hover(WidgetTester tester, Finder finder) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  addTearDown(mouse.removePointer);
  await mouse.addPointer(location: Offset.zero);
  await mouse.moveTo(tester.getCenter(finder));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  return mouse;
}
