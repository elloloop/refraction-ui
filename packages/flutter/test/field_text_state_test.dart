import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

void main() {
  final fields = <String, Widget Function(TextEditingController?, FocusNode?)>{
    'an input': (controller, focusNode) =>
        RefractionInput(controller: controller, focusNode: focusNode),
    'a text area': (controller, focusNode) =>
        RefractionTextarea(controller: controller, focusNode: focusNode),
  };

  for (final MapEntry(key: name, value: field) in fields.entries) {
    testWidgets('$name follows the controller and focus node it is given now', (
      tester,
    ) async {
      Future<void> pump([
        TextEditingController? controller,
        FocusNode? focusNode,
      ]) => tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: Scaffold(body: field(controller, focusNode)),
          ),
        ),
      );
      EditableText text() =>
          tester.widget<EditableText>(find.byType(EditableText));

      final first = TextEditingController(text: 'first');
      final second = TextEditingController(text: 'second');
      final focusNode = FocusNode();
      addTearDown(first.dispose);
      addTearDown(second.dispose);
      addTearDown(focusNode.dispose);

      await pump();
      final own = text();
      await tester.enterText(find.byType(EditableText), 'own');
      expect(own.controller.text, 'own');

      await pump(first, focusNode);
      expect(text().controller, same(first));
      expect(text().focusNode, same(focusNode));
      // The field's own ones are gone with their last use.
      expect(() => own.controller.addListener(() {}), throwsFlutterError);
      expect(() => own.focusNode.addListener(() {}), throwsFlutterError);

      await pump(second, focusNode);
      expect(find.text('second'), findsOneWidget);
      // One that was given stays usable: it is its owner's to dispose of.
      first.text = 'changed';

      await pump();
      expect(text().controller, isNot(same(second)));
      await tester.pumpWidget(const SizedBox());
      second.text = 'changed';
      focusNode.addListener(() {});
    });
  }
}
