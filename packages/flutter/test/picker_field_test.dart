import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/field_action.dart';

import 'widget_test_helper.dart';

void main() {
  testWidgets('the placeholder is not part of the name', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(themed(width: 300, const RefractionDatePicker()));
    final node = tester.getSemantics(find.byType(TextField));
    expect(node.hint, isNotEmpty);
    expect(node.label, isNot(contains(node.hint)));
    semantics.dispose();
  });

  testWidgets('a choice from the panel leaves the cursor at the end', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        width: 300,
        RefractionDatePicker(initialValue: DateTime(2026, 3, 10)),
      ),
    );
    final field = tester.widget<TextField>(find.byType(TextField));
    field.focusNode!.requestFocus();
    await tester.pump();
    await tester.tap(find.byType(FieldAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text('17'));
    await tester.pumpAndSettle();
    final text = field.controller!.text;
    expect(text, contains('17'));
    expect(field.focusNode!.hasFocus, isTrue);
    expect(
      field.controller!.selection,
      TextSelection.collapsed(offset: text.length),
    );
  });

  testWidgets('the pointer on the button is not on the field', (tester) async {
    await tester.pumpWidget(themed(width: 300, const RefractionDatePicker()));
    Color outline() =>
        ((tester
                            .widget<AnimatedContainer>(
                              find.byType(AnimatedContainer).first,
                            )
                            .decoration!
                        as BoxDecoration)
                    .border!
                as Border)
            .top
            .color;
    final rest = outline();
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: tester.getCenter(find.byType(TextField)));
    await tester.pumpAndSettle();
    expect(outline(), isNot(rest));
    await mouse.moveTo(tester.getCenter(find.byType(FieldAction)));
    await tester.pumpAndSettle();
    expect(outline(), rest);
  });

  testWidgets('the button is as far from the outer edge as on a page', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        themed(width: 300, direction: direction, const RefractionDatePicker()),
      );
      final field = tester.getRect(find.byType(RefractionDatePicker));
      final button = tester.getRect(find.byType(FieldAction));
      final theme = RefractionThemeData.minimalLight();
      expect(
        direction == TextDirection.ltr
            ? field.right - button.right
            : button.left - field.left,
        theme.spacingMd,
      );
    }
  });

  testWidgets('the clock is a part of the field, not a button beside it', (
    tester,
  ) async {
    await tester.pumpWidget(themed(width: 300, const RefractionTimePicker()));
    Color outline() =>
        ((tester
                            .widget<AnimatedContainer>(
                              find.byType(AnimatedContainer).first,
                            )
                            .decoration!
                        as BoxDecoration)
                    .border!
                as Border)
            .top
            .color;
    final rest = outline();
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(
      location: tester.getCenter(find.byType(RefractionIcon)),
    );
    await tester.pumpAndSettle();
    expect(outline(), isNot(rest));

    // A button in the same place is beside the field: its outline stays.
    await mouse.moveTo(Offset.zero);
    await tester.pumpWidget(themed(width: 300, const RefractionDatePicker()));
    await tester.pumpAndSettle();
    final still = outline();
    await mouse.moveTo(tester.getCenter(find.byType(RefractionIcon)));
    await tester.pumpAndSettle();
    expect(outline(), still);
  });
}
