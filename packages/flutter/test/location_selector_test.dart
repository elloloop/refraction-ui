import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/locations.dart';
import 'choice_helper.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.light(),
        child: Scaffold(
          body: Center(
            child: SizedBox(
              width: 800, // Ensure wide layout
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  Widget buildSmallTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.light(),
        child: Scaffold(
          body: Center(
            child: SizedBox(
              width: 300, // Ensure narrow layout
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('renders correctly with default options', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildTestApp(const RefractionLocationSelector()));

    // Labels
    expect(find.text('Country'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);

    // Default values
    expect(find.text('United States'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);

    // Layout is Row because width is 800
    expect(find.byType(Row), findsWidgets);
  });

  testWidgets('renders vertically on small screens', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildSmallTestApp(const RefractionLocationSelector()),
    );

    expect(find.text('Country'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);

    // Default values
    expect(find.text('United States'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);

    // Should NOT have a top level Row layout for the selectors
    // It's tricky to test LayoutBuilder result precisely, but we can verify Column is present
    expect(find.byType(Column), findsWidgets);
  });

  testWidgets('fires change callbacks', (WidgetTester tester) async {
    String? selectedCountry;
    String? selectedLanguage;

    await tester.pumpWidget(
      buildTestApp(
        RefractionLocationSelector(
          onCountryChange: (val) => selectedCountry = val,
          onLanguageChange: (val) => selectedLanguage = val,
        ),
      ),
    );

    // Open Country dropdown
    await tester.tap(find.text('United States'));
    await tester.pumpAndSettle();

    // Select Canada
    await tester.tap(find.text('Canada').last);
    await tester.pumpAndSettle();

    expect(selectedCountry, 'CA');
    expect(find.text('Canada'), findsOneWidget);

    // Open Language dropdown
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    // Select Spanish
    await tester.ensureVisible(find.text('Spanish').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Spanish').last);
    await tester.pumpAndSettle();

    expect(selectedLanguage, 'es');
    expect(find.text('Spanish'), findsOneWidget);
  });

  testWidgets('respects custom options', (WidgetTester tester) async {
    const customCountries = [
      RefractionLocationOption(code: 'ZZ', name: 'Zeta'),
    ];
    const customLanguages = [
      RefractionLocationOption(code: 'zz', name: 'Zetanese'),
    ];

    await tester.pumpWidget(
      buildTestApp(
        const RefractionLocationSelector(
          defaultCountry: 'ZZ',
          defaultLanguage: 'zz',
          countries: customCountries,
          languages: customLanguages,
        ),
      ),
    );

    expect(find.text('Zeta'), findsOneWidget);
    expect(find.text('Zetanese'), findsOneWidget);
  });

  test('offers what the web components offer', () {
    for (final (file, options) in [
      ('countries', allCountries),
      ('languages', allLanguages),
    ]) {
      final source = File('../i18n/src/$file.ts').readAsStringSync();
      expect(
        [for (final option in options) (option.code, option.name)],
        [
          for (final match in RegExp(
            r"code: '([^']+)',\s*name: '([^']+)'",
          ).allMatches(source))
            (match[1], match[2]),
        ],
        reason: file,
      );
    }
  });

  testWidgets('is stacked as soon as a field has no room for a name', (
    tester,
  ) async {
    for (final (width, gap, stacked) in [
      (400.0, null, false),
      (399.0, null, true),
      (420.0, 40.0, true),
    ]) {
      await tester.pumpWidget(
        themed(
          RefractionLocationSelector(
            style: RefractionLocationSelectorStyle(gap: gap),
          ),
          width: width,
        ),
      );
      final country = tester.getTopLeft(find.text('Country'));
      final language = tester.getTopLeft(find.text('Language'));
      expect(language.dy > country.dy, stacked, reason: '$width');
    }
  });

  testWidgets('takes its labels in your own words', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionLocationSelector(
          countryLabel: 'Land',
          languageLabel: 'Sprache',
        ),
      ),
    );
    expect(find.text('Land'), findsOneWidget);
    expect(find.text('Sprache'), findsOneWidget);
    expect(find.text('Country'), findsNothing);
  });

  testWidgets('stays closed while disabled', (tester) async {
    await tester.pumpWidget(
      buildTestApp(const RefractionLocationSelector(disabled: true)),
    );
    for (final name in ['United States', 'English']) {
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
      expect(find.text(name), findsOneWidget);
    }
    expect(find.text('Canada'), findsNothing);
    expect(find.text('Hindi'), findsNothing);
  });

  testWidgets('without any choices it shows empty fields', (tester) async {
    await tester.pumpWidget(
      buildTestApp(const RefractionLocationSelector(countries: [])),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Country'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
  });

  testWidgets('a screen reader hears the label with each field', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(buildTestApp(const RefractionLocationSelector()));
    expect(
      tester.getSemantics(find.text('United States')),
      isSemantics(label: 'Country', value: 'United States', isButton: true),
    );
    expect(
      tester.getSemantics(find.text('English')),
      isSemantics(label: 'Language', value: 'English', isButton: true),
    );
    handle.dispose();
  });

  testWidgets('typing goes to the country of that name', (tester) async {
    String? country;
    await tester.pumpWidget(
      buildTestApp(
        RefractionLocationSelector(onCountryChange: (code) => country = code),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    for (final key in [
      LogicalKeyboardKey.keyI,
      LogicalKeyboardKey.keyN,
      LogicalKeyboardKey.keyD,
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pump();
    }
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(country, 'IN');
    // The pause after which typing starts over.
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets("its style goes before the theme's, which goes before tokens", (
    tester,
  ) async {
    final tokens = RefractionThemeData.minimalLight();
    const own = Color(0xFF123456);
    const branded = Color(0xFF654321);
    Future<BoxDecoration> drawn({bool inTheme = false, bool ownOne = false}) {
      return tester
          .pumpWidget(
            themed(
              RefractionLocationSelector(
                style: ownOne
                    ? const RefractionLocationSelectorStyle(
                        select: RefractionSelectStyle(borderColor: own),
                      )
                    : null,
              ),
              width: 600,
              theme: inTheme
                  ? tokens.copyWith(
                      componentStyles: const [
                        RefractionLocationSelectorStyle(
                          gap: 40,
                          select: RefractionSelectStyle(
                            borderColor: branded,
                            background: branded,
                          ),
                        ),
                      ],
                    )
                  : tokens,
            ),
          )
          .then((_) => tester.pumpAndSettle())
          .then((_) => look(drawnBox(tester, find.text('English'))));
    }

    double gap() {
      final [first, second] = [
        for (final select in find.byType(RefractionSelect<String>).evaluate())
          tester.getRect(find.byWidget(select.widget)),
      ];
      return second.left - first.right;
    }

    expect((await drawn()).border!.top.color, tokens.colors.input);
    expect(gap(), tokens.spacingLg);
    expect((await drawn(inTheme: true)).border!.top.color, branded);
    expect(gap(), 40);
    final both = await drawn(inTheme: true, ownOne: true);
    expect(both.border!.top.color, own);
    expect(both.color, branded);
  });

  expectReadableInEveryTheme(
    'a location selector',
    () => const RefractionLocationSelector(),
  );
}
