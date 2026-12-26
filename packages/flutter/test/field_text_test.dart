import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

/// Material sets the text of its own fields wider than other text; every field
/// here has the letter spacing of the theme, so that they line up.
void main() {
  const options = [RefractionComboboxItem(value: 'a', label: 'Apple')];
  final typed = <String, Widget>{
    'an input': const RefractionInput(placeholder: 'Hint'),
    'a text area': const RefractionTextarea(placeholder: 'Hint'),
    'a password': const RefractionPasswordField(placeholder: 'Hint'),
    'a search bar': const RefractionSearchBar(placeholder: 'Hint'),
    'a combobox': const RefractionCombobox<String>(
      items: options,
      searchPlaceholder: 'Hint',
    ),
    'a multi combobox': const RefractionMultiCombobox(
      options: [],
      placeholder: 'Hint',
    ),
  };

  Future<void> pump(WidgetTester tester, Widget field, {TextStyle? body}) =>
      tester.pumpWidget(
        RefractionTheme(
          data: RefractionThemeData.light().copyWith(
            typography: RefractionTypography(body: body),
          ),
          child: MaterialApp(
            home: Scaffold(body: Center(child: field)),
          ),
        ),
      );

  /// The letter spacing [text] is painted with.
  double? spacing(WidgetTester tester, String text) => tester
      .renderObject<RenderParagraph>(find.text(text))
      .text
      .style
      ?.letterSpacing;

  for (final MapEntry(key: name, value: field) in typed.entries) {
    for (final (body, wanted) in [
      (null, 0.0),
      (const TextStyle(fontSize: 14, letterSpacing: 0.3), 0.3),
    ]) {
      testWidgets('$name has the letter spacing $wanted of its theme', (
        tester,
      ) async {
        await pump(tester, field, body: body);
        if (field is RefractionCombobox) {
          await tester.tap(find.byType(RefractionCombobox<String>));
          await tester.pumpAndSettle();
        }
        final text = tester.widget<EditableText>(find.byType(EditableText));
        expect(text.style.letterSpacing, wanted);
        expect(spacing(tester, 'Hint'), wanted);
      });
    }
  }

  testWidgets('a closed select has the letter spacing of an input', (
    tester,
  ) async {
    await pump(
      tester,
      const RefractionSelect<String>(items: [], placeholder: 'Hint'),
    );
    expect(spacing(tester, 'Hint'), 0);
  });

  testWidgets('a style can say another letter spacing', (tester) async {
    await pump(
      tester,
      const RefractionInput(
        placeholder: 'Hint',
        style: RefractionInputStyle(textStyle: TextStyle(letterSpacing: 1)),
      ),
    );
    expect(spacing(tester, 'Hint'), 1);
  });
}
