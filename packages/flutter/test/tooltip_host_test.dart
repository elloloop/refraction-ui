import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/src/internal/tooltip_host.dart';
import 'package:refraction_ui/src/internal/tooltip_look.dart';

import 'widget_test_helper.dart';

void main() {
  testWidgets('a mouse press keeps it away until the pointer leaves', (
    tester,
  ) async {
    var presses = 0;
    await tester.pumpWidget(
      themed(
        Builder(
          builder: (context) => TooltipHost(
            look: TooltipLook.of(context),
            content: const Text('Copies it'),
            waitDuration: const Duration(milliseconds: 100),
            child: TextButton(
              onPressed: () => presses++,
              child: const Text('Copy'),
            ),
          ),
        ),
      ),
    );
    final button = tester.getCenter(find.text('Copy'));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(button);
    await tester.pump(const Duration(milliseconds: 20));
    await mouse.down(button);
    await mouse.up();
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    expect(presses, 1);
    expect(find.text('Copies it'), findsNothing);

    await mouse.moveTo(Offset.zero);
    await tester.pump();
    await mouse.moveTo(button);
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    expect(find.text('Copies it'), findsOneWidget);
    await mouse.removePointer();
  });

  testWidgets('it shows again when it is turned on under the focus', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    Widget host(bool enabled) => themed(
      Builder(
        builder: (context) => TooltipHost(
          look: TooltipLook.of(context),
          content: const Text('More ways'),
          enabled: enabled,
          child: TextButton(
            focusNode: focus,
            onPressed: () {},
            child: const Text('Caret'),
          ),
        ),
      ),
    );
    await tester.pumpWidget(host(false));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    focus.requestFocus();
    await tester.pumpAndSettle();
    expect(find.text('More ways'), findsNothing);
    await tester.pumpWidget(host(true));
    await tester.pumpAndSettle();
    expect(find.text('More ways'), findsOneWidget);
  });
}
