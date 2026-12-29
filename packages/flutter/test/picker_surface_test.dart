import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/src/internal/anchored_panel.dart';
import 'package:refraction_ui/src/internal/picker_surface.dart';

import 'widget_test_helper.dart';

void main() {
  for (final below in [true, false]) {
    testWidgets('it grows from the edge toward its picker, below: $below', (
      tester,
    ) async {
      final panel = OverlayPortalController();
      await tester.pumpWidget(
        themed(
          Align(
            alignment: below ? Alignment.topCenter : Alignment.bottomCenter,
            child: AnchoredPanel(
              controller: panel,
              maxHeight: 200,
              width: 200,
              panelBuilder: (context) =>
                  const PickerSurface(child: SizedBox(height: 100)),
              child: const SizedBox(width: 100, height: 20),
            ),
          ),
        ),
      );
      panel.show();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final transform = tester.widget<Transform>(
        find
            .descendant(
              of: find.byType(PickerSurface),
              matching: find.byType(Transform),
            )
            .first,
      );
      expect(
        transform.alignment,
        below ? Alignment.topCenter : Alignment.bottomCenter,
      );
      final scale = transform.transform.entry(0, 0);
      expect(scale, inExclusiveRange(0.95, 1));
    });
  }

  testWidgets('its outline takes room of its own', (tester) async {
    await tester.pumpWidget(
      themed(
        const Center(
          child: SizedBox(
            width: 200,
            child: PickerSurface(child: SizedBox(height: 100)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(PickerSurface)).height, 102);
  });
}
