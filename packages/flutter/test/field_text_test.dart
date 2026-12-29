import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/field_text.dart';

/// Material sets the text of its own fields wider than other text; every field
/// here has the letter spacing of the theme, so that they line up.
void main() {
  test('a phone browser gets 16 px text on lines as high as before', () {
    const small = TextStyle(fontSize: 14, height: 20 / 14);
    for (final platform in TargetPlatform.values) {
      debugDefaultTargetPlatformOverride = platform;
      final touch =
          platform == TargetPlatform.android || platform == TargetPlatform.iOS;
      final web = fieldText(small, web: true);
      expect(web.fontSize, touch ? 16 : 14, reason: '$platform');
      expect(web.fontSize! * web.height!, closeTo(20, 0.001));
      expect(fieldText(small, web: false).fontSize, 14);
      expect(fieldText(const TextStyle(fontSize: 20), web: true).fontSize, 20);
    }
    debugDefaultTargetPlatformOverride = null;
  });

  const options = [RefractionComboboxItem(value: 'a', label: 'Apple')];
  final typed = <String, Widget>{
    'an input': const RefractionInput(placeholder: 'Hint'),
    'a text area': const RefractionTextarea(placeholder: 'Hint'),
    'a password': const RefractionPasswordInput(placeholder: 'Hint'),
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
