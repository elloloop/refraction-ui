import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/src/components/field.dart';
import 'package:refraction_ui/src/internal/field_frame.dart';
import 'package:refraction_ui/src/theme/refraction_theme_data.dart';

import 'widget_test_helper.dart';

void main() {
  testWidgets('its ring lies half over its edge', (tester) async {
    await tester.pumpWidget(
      themed(
        FieldFrame(
          focused: true,
          disabled: false,
          onTap: () {},
          child: const SizedBox(height: 20),
        ),
      ),
    );
    final box = tester.widget<AnimatedContainer>(
      find.byType(AnimatedContainer),
    );
    final ring = box.foregroundDecoration! as BoxDecoration;
    expect(
      (ring.border! as Border).top.strokeAlign,
      BorderSide.strokeAlignCenter,
    );
  });

  testWidgets('a wider ring still lies 1 px over the edge', (tester) async {
    await tester.pumpWidget(
      themed(
        FieldFrame(
          focused: true,
          disabled: false,
          onTap: () {},
          child: const SizedBox(height: 20),
        ),
        theme: RefractionThemeData.minimalLight().copyWith(focusRingWidth: 4),
      ),
    );
    final box = tester.widget<AnimatedContainer>(
      find.byType(AnimatedContainer),
    );
    final ring = box.foregroundDecoration! as BoxDecoration;
    expect((ring.border! as Border).top.strokeAlign, 0.5);
  });

  testWidgets('the pointer on its label is one on the field', (tester) async {
    await tester.pumpWidget(
      themed(
        RefractionField(
          label: 'Name',
          child: RefractionFieldControl(
            child: FieldFrame(
              focused: false,
              disabled: false,
              onTap: () {},
              child: const SizedBox(height: 20),
            ),
          ),
        ),
      ),
    );
    Color outline() {
      final box = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      return ((box.decoration! as BoxDecoration).border! as Border).top.color;
    }

    final resting = outline();
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(find.text('Name')));
    await tester.pumpAndSettle();
    expect(outline(), isNot(resting));
    await mouse.removePointer();
  });
}
