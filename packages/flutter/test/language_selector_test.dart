import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/menu_look.dart';
import 'choice_helper.dart';
import 'open_sweep.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  Widget buildTestWidget({
    List<LanguageOption>? options,
    List<String>? value,
    ValueChanged<List<String>>? onChanged,
    bool multiple = false,
  }) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.light(),
        child: Scaffold(
          body: Center(
            child: RefractionLanguageSelector(
              options:
                  options ??
                  const [
                    LanguageOption(
                      value: 'en',
                      label: 'English',
                      group: 'Popular',
                    ),
                    LanguageOption(
                      value: 'es',
                      label: 'Spanish',
                      group: 'Popular',
                    ),
                    LanguageOption(
                      value: 'fr',
                      label: 'French',
                      group: 'Other',
                    ),
                    LanguageOption(
                      value: 'zh',
                      label: 'Chinese',
                      group: 'Other',
                    ),
                  ],
              value: value,
              onChanged: onChanged,
              multiple: multiple,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('renders placeholder when no value is selected', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildTestWidget());

    expect(find.text('Select language...'), findsOneWidget);
  });

  testWidgets('renders selected value', (WidgetTester tester) async {
    await tester.pumpWidget(buildTestWidget(value: ['en']));

    expect(find.text('English'), findsOneWidget);
  });

  testWidgets('renders multiple selected values', (WidgetTester tester) async {
    await tester.pumpWidget(
      buildTestWidget(value: ['en', 'es'], multiple: true),
    );

    expect(find.text('English, Spanish'), findsOneWidget);
  });

  testWidgets('opens dropdown and displays options', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildTestWidget());

    await tester.tap(find.byType(RefractionLanguageSelector));
    await tester.pumpAndSettle();

    expect(find.text('Popular'), findsOneWidget);
    expect(find.text('Other'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Spanish'), findsOneWidget);
  });

  testWidgets('selects single value and closes dropdown', (
    WidgetTester tester,
  ) async {
    List<String> selectedValue = [];
    await tester.pumpWidget(
      buildTestWidget(
        onChanged: (val) {
          selectedValue = val;
        },
      ),
    );

    await tester.tap(find.byType(RefractionLanguageSelector));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Spanish'));
    await tester.pumpAndSettle();

    expect(selectedValue, ['es']);
    expect(find.text('Popular'), findsNothing); // Dropdown closed
  });

  testWidgets('selects multiple values without closing dropdown', (
    WidgetTester tester,
  ) async {
    List<String> selectedValues = ['en'];

    await tester.pumpWidget(
      StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
          return buildTestWidget(
            value: selectedValues,
            multiple: true,
            onChanged: (val) {
              setState(() {
                selectedValues = val;
              });
            },
          );
        },
      ),
    );

    await tester.tap(find.byType(RefractionLanguageSelector));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    // Ensure French is found. If it's out of viewport, tester.ensureVisible helps,
    // though SingleChildScrollView should render it.
    final frenchFinder = find.text('French');
    expect(frenchFinder, findsOneWidget);

    await tester.ensureVisible(frenchFinder);
    await tester.tap(frenchFinder);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    expect(selectedValues, ['en', 'fr']);
    expect(find.text('Popular'), findsOneWidget); // Dropdown remains open
  });

  const languages = [
    LanguageOption(value: 'cy', label: 'Welsh'),
    LanguageOption(value: 'en', label: 'English', group: 'Popular'),
    LanguageOption(value: 'fr', label: 'French', group: 'Other'),
    LanguageOption(value: 'es', label: 'Spanish', group: 'Popular'),
  ];

  testWidgets('keeps each group together, and those without one at the end', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestWidget(options: languages));
    await tester.tap(find.byType(RefractionLanguageSelector));
    await tester.pumpAndSettle();
    final tops = [
      for (final text in [
        'Popular',
        'English',
        'Spanish',
        'Other',
        'French',
        'Welsh',
      ])
        tester.getTopLeft(find.text(text)).dy,
    ];
    expect(tops, [...tops]..sort());
  });

  testWidgets('chooses by keyboard and gives the focus back', (tester) async {
    List<String>? chosen;
    await tester.pumpWidget(
      buildTestWidget(value: ['en'], onChanged: (value) => chosen = value),
    );
    await press(tester, LogicalKeyboardKey.tab);
    final from = FocusManager.instance.primaryFocus;
    await press(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await press(tester, LogicalKeyboardKey.end);
    await press(tester, LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(chosen, ['zh']);
    expect(find.byType(MenuRow), findsNothing);
    expect(FocusManager.instance.primaryFocus, from);
  });

  testWidgets('with several, a key drops one and the list stays', (
    tester,
  ) async {
    List<String>? chosen;
    await tester.pumpWidget(
      buildTestWidget(
        value: ['en', 'fr'],
        multiple: true,
        onChanged: (value) => chosen = value,
      ),
    );
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await press(tester, LogicalKeyboardKey.enter);
    expect(chosen, ['fr']);
    await press(tester, LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(MenuRow), findsNothing);
  });

  testWidgets('long text ends in the field, which is as high as an input', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        const RefractionLanguageSelector(
          options: languages,
          value: ['cy', 'en', 'fr', 'es'],
          multiple: true,
        ),
        width: 140,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(RefractionLanguageSelector)),
      Size(140, RefractionThemeData.minimalLight().controlHeightMd),
    );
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
              RefractionLanguageSelector(
                options: languages,
                value: const ['en'],
                style: ownOne
                    ? const RefractionLanguageSelectorStyle(borderColor: own)
                    : null,
              ),
              theme: inTheme
                  ? tokens.copyWith(
                      componentStyles: const [
                        RefractionLanguageSelectorStyle(
                          borderColor: branded,
                          background: branded,
                        ),
                      ],
                    )
                  : tokens,
            ),
          )
          .then((_) => tester.pumpAndSettle())
          .then((_) => look(drawnBox(tester, find.text('English'))));
    }

    expect((await drawn()).border!.top.color, tokens.colors.input);
    expect((await drawn(inTheme: true)).border!.top.color, branded);
    final both = await drawn(inTheme: true, ownOne: true);
    expect(both.border!.top.color, own);
    expect(both.color, branded);
  });

  expectReadableInEveryTheme(
    'a language selector, empty and chosen',
    () => const Column(
      children: [
        RefractionLanguageSelector(options: languages),
        RefractionLanguageSelector(options: languages, value: ['en']),
      ],
    ),
  );

  expectReadableWhenOpen(
    'an open language selector',
    () => const RefractionLanguageSelector(
      options: languages,
      value: ['en', 'fr'],
      multiple: true,
    ),
    (tester) => tester.tap(find.byType(RefractionLanguageSelector)),
  );
}
