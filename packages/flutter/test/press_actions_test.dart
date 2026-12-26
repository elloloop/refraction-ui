import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

void main() {
  // The keys as Flutter gives them out in a browser.
  Widget inBrowser(Widget child) => RefractionTheme(
    data: RefractionThemeData.light(),
    child: MaterialApp(
      home: Shortcuts(
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.enter): ButtonActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        child: Scaffold(body: child),
      ),
    ),
  );

  testWidgets('Enter and Space press a row in a browser', (tester) async {
    var pressed = 0;
    await tester.pumpWidget(
      inBrowser(
        RefractionListItem(title: const Text('Row'), onTap: () => pressed++),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(pressed, 1);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(pressed, 2);
  });
}
