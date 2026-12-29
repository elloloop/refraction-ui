import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

void main() {
  Widget buildTestWidget(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.light(),
        child: Scaffold(body: Center(child: child)),
      ),
    );
  }

  testWidgets('RefractionInlineEditor renders in view mode by default', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestWidget(const RefractionInlineEditor(value: 'Initial value')),
    );

    // Should display the value text
    expect(find.text('Initial value'), findsOneWidget);
    // Should NOT display the toolbar buttons
    expect(find.text('Save'), findsNothing);
    expect(find.text('Cancel'), findsNothing);
  });

  testWidgets('RefractionInlineEditor switches to edit mode on tap', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestWidget(const RefractionInlineEditor(value: 'Initial value')),
    );

    // Tap to enter edit mode
    await tester.tap(find.text('Initial value'));
    await tester.pumpAndSettle();

    // Now it should show the editor, toolbar buttons
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.byTooltip('Bold'), findsOneWidget);

    // There should be a TextField
    expect(find.byType(TextField), findsOneWidget);
    // And it should have the value
    expect(find.text('Initial value'), findsWidgets); // Editor and Preview
  });

  testWidgets('RefractionInlineEditor cancels editing', (
    WidgetTester tester,
  ) async {
    bool cancelled = false;
    await tester.pumpWidget(
      buildTestWidget(
        RefractionInlineEditor(
          value: 'Initial value',
          onCancel: () {
            cancelled = true;
          },
        ),
      ),
    );

    await tester.tap(find.text('Initial value'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Changed value');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(cancelled, isTrue);
    // Should revert back to view mode showing initial value
    expect(find.text('Initial value'), findsOneWidget);
    expect(find.text('Changed value'), findsNothing);
    expect(find.text('Save'), findsNothing);
  });

  testWidgets('RefractionInlineEditor saves changes', (
    WidgetTester tester,
  ) async {
    String savedValue = '';
    await tester.pumpWidget(
      buildTestWidget(
        RefractionInlineEditor(
          value: 'Initial value',
          onSave: (val) {
            savedValue = val;
          },
        ),
      ),
    );

    await tester.tap(find.text('Initial value'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Changed value');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(savedValue, 'Changed value');
    // Should be back in view mode
    expect(find.text('Save'), findsNothing);
  });

  testWidgets('RefractionInlineEditor toolbar actions insert syntax', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestWidget(const RefractionInlineEditor(value: 'Text')),
    );

    await tester.tap(find.text('Text'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Bold'));
    await tester.pumpAndSettle();

    // The text field should now contain the syntax
    expect(find.text('Text**'), findsWidgets);

    await tester.tap(find.byTooltip('Heading'));
    await tester.pumpAndSettle();

    expect(find.text('Text**# '), findsWidgets);
  });

  testWidgets('is named by what a press does, and described by its text', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      buildTestWidget(const RefractionInlineEditor(value: 'Ship it.')),
    );
    expect(
      tester.getSemantics(find.text('Ship it.')),
      isSemantics(label: 'Click to edit', hint: 'Ship it.', isButton: true),
    );
    semantics.dispose();
  });

  testWidgets('its field stays its height, and is dragged higher', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestWidget(
        const SizedBox(
          width: 300,
          child: RefractionInlineEditor(value: 'a\nb\nc\nd\ne\nf\ng\nh'),
        ),
      ),
    );
    await tester.tap(find.byType(RefractionInlineEditor));
    await tester.pumpAndSettle();
    double height() => tester.getSize(find.byType(TextField)).height;
    // One above the other: the field does not grow with its text.
    expect(height(), 112 - 20);
    final grip = find.byWidgetPredicate(
      (widget) =>
          widget is MouseRegion &&
          widget.cursor == SystemMouseCursors.resizeUpDown,
    );
    await tester.drag(grip, const Offset(0, 60), kind: PointerDeviceKind.mouse);
    await tester.pump();
    expect(height(), 172 - 20);
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('rings of the toolbar lie inside and that of the closed editor '
      'half over its outline, as on the web', (tester) async {
    await tester.pumpWidget(
      buildTestWidget(const RefractionInlineEditor(value: 'Notes')),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final closed = tester.widget<AnimatedContainer>(
      find.descendant(
        of: find.byType(RefractionInlineEditor),
        matching: find.byType(AnimatedContainer),
      ),
    );
    final ring = closed.foregroundDecoration! as BoxDecoration;
    final side = (ring.border! as Border).top;
    // Half of its width outside: a gap of -1 with a ring of 2.
    expect(side.strokeAlign, 0);

    await tester.tap(find.text('Notes'));
    await tester.pumpAndSettle();
    // The first button is one of the toolbar's.
    final tool = tester.widget<RefractionButton>(
      find.byType(RefractionButton).first,
    );
    expect(tool.style?.focusRingInside, isTrue);
  });
}
