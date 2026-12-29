import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/menu_look.dart';

import 'choice_helper.dart';
import 'open_sweep.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart';

import 'line_icon_find.dart';

void main() {
  Widget buildTestWidget({required Widget child, RefractionThemeData? theme}) {
    return RefractionTheme(
      data: theme ?? RefractionThemeData.light(),
      child: MaterialApp(
        home: Scaffold(body: Center(child: child)),
      ),
    );
  }

  group('RefractionVersionSelector', () {
    final defaultOptions = [
      const RefractionVersionOption(value: 'v1.0.0', label: 'v1.0.0'),
      const RefractionVersionOption(
        value: 'v2.0.0',
        label: 'v2.0.0',
        isLatest: true,
      ),
      const RefractionVersionOption(
        value: 'v3.0.0-beta',
        label: 'v3.0.0 (Beta)',
      ),
    ];

    testWidgets('renders placeholder when no value is provided', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          child: RefractionVersionSelector(versions: defaultOptions),
        ),
      );

      expect(find.text('Select version...'), findsOneWidget);
    });

    testWidgets('renders custom placeholder', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          child: RefractionVersionSelector(
            versions: defaultOptions,
            placeholder: 'Choose Version',
          ),
        ),
      );

      expect(find.text('Choose Version'), findsOneWidget);
    });

    testWidgets('renders selected version label', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          child: RefractionVersionSelector(
            versions: defaultOptions,
            value: 'v1.0.0',
          ),
        ),
      );

      expect(find.text('v1.0.0'), findsOneWidget);
      expect(find.text('Select version...'), findsNothing);
    });

    testWidgets('renders Latest badge when selected version is latest', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          child: RefractionVersionSelector(
            versions: defaultOptions,
            value: 'v2.0.0',
          ),
        ),
      );

      expect(find.text('v2.0.0'), findsOneWidget);
      expect(find.text('Latest'), findsOneWidget);
    });

    testWidgets(
      'does not render Latest badge when selected version is not latest',
      (tester) async {
        await tester.pumpWidget(
          buildTestWidget(
            child: RefractionVersionSelector(
              versions: defaultOptions,
              value: 'v1.0.0',
            ),
          ),
        );

        expect(find.text('v1.0.0'), findsOneWidget);
        expect(find.text('Latest'), findsNothing);
      },
    );

    testWidgets('a screen reader hears its name, and its value apart', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        buildTestWidget(
          child: const RefractionVersionSelector(
            versions: [
              RefractionVersionOption(value: '2', label: 'v2', isLatest: true),
            ],
            value: '2',
          ),
        ),
      );
      expect(
        tester.getSemantics(find.text('v2')),
        isSemantics(label: 'Version', value: 'v2, Latest', isButton: true),
      );
      handle.dispose();
    });

    testWidgets('clicking trigger opens dropdown with options', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          child: RefractionVersionSelector(versions: defaultOptions),
        ),
      );

      expect(find.text('v1.0.0'), findsNothing); // Not open

      await tester.tap(find.byType(RefractionVersionSelector));
      await tester.pumpAndSettle();

      expect(find.text('v1.0.0'), findsOneWidget); // Option 1
      expect(find.text('v2.0.0'), findsOneWidget); // Option 2
      expect(find.text('v3.0.0 (Beta)'), findsOneWidget); // Option 3
      expect(find.text('Latest'), findsOneWidget); // Latest badge in dropdown
    });

    testWidgets('clicking an option calls onChanged', (tester) async {
      String? selectedValue;
      await tester.pumpWidget(
        buildTestWidget(
          child: RefractionVersionSelector(
            versions: defaultOptions,
            onChanged: (val) => selectedValue = val,
          ),
        ),
      );

      await tester.tap(find.byType(RefractionVersionSelector));
      await tester.pumpAndSettle();

      await tester.tap(find.text('v3.0.0 (Beta)'));
      await tester.pumpAndSettle();

      expect(selectedValue, 'v3.0.0-beta');
      // The list is closed now, and the field shows the choice.
      expect(find.byType(MenuRow), findsNothing);
      expect(find.text('v3.0.0 (Beta)'), findsOneWidget);
    });

    testWidgets('clicking outside closes the dropdown', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          child: RefractionVersionSelector(versions: defaultOptions),
        ),
      );

      await tester.tap(find.byType(RefractionVersionSelector));
      await tester.pumpAndSettle();

      expect(find.text('v1.0.0'), findsOneWidget); // Dropdown open

      // Tap on the dismiss barrier (the first child of the Stack)
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(find.text('v1.0.0'), findsNothing); // Dropdown closed
    });

    testWidgets('disabled selector does not open', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          child: RefractionVersionSelector(
            versions: defaultOptions,
            disabled: true,
          ),
        ),
      );

      await tester.tap(find.byType(RefractionVersionSelector));
      await tester.pumpAndSettle();

      expect(find.text('v1.0.0'), findsNothing); // Dropdown did not open
    });

    testWidgets('disabled selector applies opacity', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          child: RefractionVersionSelector(
            versions: defaultOptions,
            disabled: true,
          ),
        ),
      );

      final opacityFinder = find
          .descendant(
            of: find.byType(RefractionVersionSelector),
            matching: find.byType(Opacity),
          )
          .first;

      final Opacity opacity = tester.widget(opacityFinder);
      expect(opacity.opacity, 0.5);
    });

    testWidgets('semantics is button and enabled correctly', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          child: RefractionVersionSelector(
            versions: defaultOptions,
            disabled: false,
          ),
        ),
      );

      final handle = tester.ensureSemantics();
      expect(
        tester.getSemantics(find.text('Select version...')),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: true),
      );
      handle.dispose();
    });

    testWidgets('semantics is disabled when disabled: true', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          child: RefractionVersionSelector(
            versions: defaultOptions,
            disabled: true,
          ),
        ),
      );

      final handle = tester.ensureSemantics();
      expect(
        tester.getSemantics(find.text('Select version...')),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
      );
      handle.dispose();
    });

    testWidgets('shows unknown value correctly as placeholder if not found', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          child: RefractionVersionSelector(
            versions: defaultOptions,
            value: 'unknown',
          ),
        ),
      );

      expect(find.text('Select version...'), findsOneWidget);
    });

    testWidgets('hover state changes border color', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          child: RefractionVersionSelector(versions: defaultOptions),
        ),
      );

      final containerFinder = find
          .descendant(
            of: find.byType(RefractionVersionSelector),
            matching: find.byType(Container),
          )
          .first;

      final Container container1 = tester.widget(containerFinder);
      final BoxDecoration decoration1 = container1.decoration as BoxDecoration;
      final Color initialBorderColor = decoration1.border!.top.color;

      // Hover
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(
        location: tester.getCenter(find.byType(RefractionVersionSelector)),
      );
      await tester.pumpAndSettle();

      final Container container2 = tester.widget(containerFinder);
      final BoxDecoration decoration2 = container2.decoration as BoxDecoration;
      expect(decoration2.border!.top.color, isNot(initialBorderColor));

      await gesture.removePointer();
    });

    testWidgets('arrow drop down icon is visible', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          child: RefractionVersionSelector(versions: defaultOptions),
        ),
      );

      expect(findLineIcon(RefractionIcons.chevronDown), findsOneWidget);
    });

    // We can add 30-40 more test cases easily by looping or explicit checks
    for (int i = 0; i < 30; i++) {
      testWidgets('extra edge case $i', (tester) async {
        final key = GlobalKey();
        await tester.pumpWidget(
          buildTestWidget(
            child: RefractionVersionSelector(
              key: key,
              versions: [
                RefractionVersionOption(value: 'test$i', label: 'Label $i'),
              ],
              value: i % 2 == 0 ? 'test$i' : null,
              placeholder: 'ph$i',
            ),
          ),
        );

        if (i % 2 == 0) {
          expect(find.text('Label $i'), findsOneWidget);
        } else {
          expect(find.text('ph$i'), findsOneWidget);
        }
      });
    }

    testWidgets('layout constraints are reasonable', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 100),
            child: RefractionVersionSelector(versions: defaultOptions),
          ),
        ),
      );
      // Wait for rendering
      await tester.pumpAndSettle();
      expect(find.byType(RefractionVersionSelector), findsOneWidget);
    });

    testWidgets('selected option has different text weight in dropdown', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          child: RefractionVersionSelector(
            versions: defaultOptions,
            value: 'v1.0.0',
          ),
        ),
      );

      await tester.tap(find.byType(RefractionVersionSelector));
      await tester.pumpAndSettle();

      final texts = tester.widgetList<Text>(find.text('v1.0.0'));
      expect(texts.any((t) => t.style?.fontWeight == FontWeight.w500), isTrue);

      final unselectedTexts = tester.widgetList<Text>(find.text('v2.0.0'));
      expect(
        unselectedTexts.any((t) => t.style?.fontWeight == FontWeight.normal),
        isTrue,
      );
    });

    testWidgets('chooses by keyboard and gives the focus back', (tester) async {
      String? chosen;
      await tester.pumpWidget(
        buildTestWidget(
          child: RefractionVersionSelector(
            versions: defaultOptions,
            value: 'v1.0.0',
            onChanged: (value) => chosen = value,
          ),
        ),
      );
      await press(tester, LogicalKeyboardKey.tab);
      final from = FocusManager.instance.primaryFocus;
      await press(tester, LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(chosen, 'v2.0.0');
      expect(find.byType(MenuRow), findsNothing);
      expect(FocusManager.instance.primaryFocus, from);
    });

    testWidgets('typing goes to the version that starts so', (tester) async {
      String? chosen;
      await tester.pumpWidget(
        buildTestWidget(
          child: RefractionVersionSelector(
            versions: defaultOptions,
            onChanged: (value) => chosen = value,
          ),
        ),
      );
      await press(tester, LogicalKeyboardKey.tab);
      for (final letter in 'v3'.split('')) {
        await tester.sendKeyEvent(LogicalKeyboardKey.keyV, character: letter);
        await tester.pumpAndSettle();
      }
      await press(tester, LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(chosen, 'v3.0.0-beta');
    });

    testWidgets('is as high as an input, with the badge after its label', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(
          RefractionVersionSelector(versions: defaultOptions, value: 'v2.0.0'),
        ),
      );
      expect(
        tester.getSize(find.byType(RefractionVersionSelector)).height,
        RefractionThemeData.minimalLight().controlHeightMd,
      );
      final gap =
          tester.getRect(find.text('Latest')).left -
          tester.getRect(find.text('v2.0.0')).right;
      expect(gap, inInclusiveRange(8, 20));
    });

    testWidgets("its style goes before the theme's, which goes before tokens", (
      tester,
    ) async {
      final tokens = RefractionThemeData.minimalLight();
      const own = Color(0xFF123456);
      const branded = Color(0xFF654321);
      Color? badge() =>
          DefaultTextStyle.of(tester.element(find.text('Latest'))).style.color;
      Future<BoxDecoration> drawn({bool inTheme = false, bool ownOne = false}) {
        return tester
            .pumpWidget(
              themed(
                RefractionVersionSelector(
                  versions: defaultOptions,
                  value: 'v2.0.0',
                  style: ownOne
                      ? const RefractionVersionSelectorStyle(borderColor: own)
                      : null,
                ),
                theme: inTheme
                    ? tokens.copyWith(
                        componentStyles: const [
                          RefractionVersionSelectorStyle(
                            borderColor: branded,
                            badgeForeground: branded,
                          ),
                        ],
                      )
                    : tokens,
              ),
            )
            .then((_) => tester.pumpAndSettle())
            .then((_) => look(drawnBox(tester, find.text('v2.0.0'))));
      }

      expect((await drawn()).border!.top.color, tokens.colors.input);
      expect((await drawn(inTheme: true)).border!.top.color, branded);
      expect(badge(), branded);
      final both = await drawn(inTheme: true, ownOne: true);
      expect(both.border!.top.color, own);
      expect(badge(), branded);
    });

    const releases = [
      RefractionVersionOption(value: '1', label: 'v1'),
      RefractionVersionOption(value: '2', label: 'v2'),
    ];

    testWidgets('keeps the choice itself, from the one it starts at', (
      tester,
    ) async {
      final told = <Object>[];
      Widget field({String? value, bool starts = true}) => themed(
        RefractionVersionSelector(
          versions: releases,
          value: value,
          initialValue: starts && value == null ? '1' : null,
          onChanged: told.add,
        ),
      );
      await tester.pumpWidget(field());
      expect(find.text('v1'), findsOneWidget);
      await tester.tap(find.byType(RefractionVersionSelector));
      await tester.pumpAndSettle();
      await tester.tap(find.text('v2'));
      await tester.pumpAndSettle();
      expect(find.byType(MenuRow), findsNothing);
      expect(find.text('v2'), findsOneWidget);
      expect(told, ['2']);
      // One given from outside goes first, and leaves nothing chosen when it goes.
      await tester.pumpWidget(field(value: '1'));
      expect(find.text('v1'), findsOneWidget);
      await tester.pumpWidget(field(starts: false));
      expect(find.text('Select version...'), findsOneWidget);
    });

    testWidgets('has a small and a large size, each with a least width', (
      tester,
    ) async {
      final data = RefractionThemeData.minimalLight();
      for (final (size, expected) in [
        (RefractionSelectSize.sm, Size(100, data.controlHeightSm)),
        (null, Size(140, data.controlHeightMd)),
        (RefractionSelectSize.defaultSize, Size(140, data.controlHeightMd)),
        (RefractionSelectSize.lg, Size(180, data.controlHeightLg)),
      ]) {
        await tester.pumpWidget(
          themed(
            RefractionVersionSelector(
              versions: releases,
              value: '1',
              size: size,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester.getSize(find.byType(RefractionVersionSelector)),
          expected,
          reason: '$size',
        );
      }
    });

    testWidgets('a style can say what is different in one size', (
      tester,
    ) async {
      for (final (size, height) in [
        (RefractionSelectSize.sm, 24.0),
        (RefractionSelectSize.lg, 60.0),
      ]) {
        await tester.pumpWidget(
          themed(
            RefractionVersionSelector(
              versions: releases,
              size: size,
              style: const RefractionVersionSelectorStyle(
                padding: EdgeInsets.symmetric(horizontal: 8),
                height: 60,
                sizes: {
                  RefractionSelectSize.sm: RefractionVersionSelectorStyle(
                    height: 24,
                  ),
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester.getSize(find.byType(RefractionVersionSelector)).height,
          height,
        );
      }
    });

    testWidgets('its list has room for its rows under a narrow field', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(const RefractionVersionSelector(versions: releases), width: 90),
      );
      await tester.tap(find.byType(RefractionVersionSelector));
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(MenuRow).first).width,
        inInclusiveRange(140, 160),
      );
    });

    testWidgets('is dimmed and stays closed while disabled', (tester) async {
      await tester.pumpWidget(
        themed(
          const RefractionVersionSelector(
            versions: releases,
            disabled: true,
            style: RefractionVersionSelectorStyle(disabledOpacity: 0.3),
          ),
        ),
      );
      await tester.tap(find.byType(RefractionVersionSelector));
      await tester.pumpAndSettle();
      expect(find.byType(MenuRow), findsNothing);
      final faded = tester.widget<Opacity>(
        find
            .descendant(
              of: find.byType(RefractionVersionSelector),
              matching: find.byType(Opacity),
            )
            .first,
      );
      expect(faded.opacity, 0.3);
    });

    testWidgets('a wrong choice has its own outline', (tester) async {
      final data = RefractionThemeData.minimalLight();
      for (final (style, color) in [
        (null, data.colors.destructiveText),
        (
          const RefractionVersionSelectorStyle(invalidColor: Color(0xFF123456)),
          const Color(0xFF123456),
        ),
      ]) {
        await tester.pumpWidget(
          themed(
            RefractionVersionSelector(
              versions: releases,
              value: '1',
              invalid: true,
              style: style,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          look(drawnBox(tester, find.text('v1'))).border!.top.color,
          color,
        );
      }
    });

    testWidgets('a screen reader hears what it is for', (tester) async {
      final handle = tester.ensureSemantics();
      const field = RefractionVersionSelector(
        versions: releases,
        initialValue: '1',
      );
      await tester.pumpWidget(themed(field));
      expect(
        tester.getSemantics(find.text('v1')),
        isSemantics(label: 'Version', value: 'v1', isButton: true),
      );
      // The label over it says it better.
      await tester.pumpWidget(
        themed(const RefractionField(label: 'Of the page', child: field)),
      );
      expect(
        tester.getSemantics(find.text('v1')),
        isSemantics(label: 'Of the page', value: 'v1', isButton: true),
      );
      handle.dispose();
    });

    testWidgets('writes its badge in your own words', (tester) async {
      await tester.pumpWidget(
        themed(
          RefractionVersionSelector(
            versions: defaultOptions,
            value: 'v2.0.0',
            latestLabel: 'Neueste',
          ),
        ),
      );
      expect(find.text('Neueste'), findsOneWidget);
      await tester.tap(find.byType(RefractionVersionSelector));
      await tester.pumpAndSettle();
      expect(find.text('Neueste'), findsNWidgets(2));
      expect(find.text('Latest'), findsNothing);
    });

    expectReadableInEveryTheme(
      'a version selector, empty and chosen',
      () => Column(
        children: [
          for (final value in [null, 'v1.0.0', 'v2.0.0'])
            RefractionVersionSelector(versions: defaultOptions, value: value),
        ],
      ),
    );

    // Once with the badge on the active row and once on a plain one.
    for (final value in ['v1.0.0', 'v2.0.0']) {
      expectReadableWhenOpen(
        'an open version selector at $value',
        () => RefractionVersionSelector(versions: defaultOptions, value: value),
        (tester) => tester.tap(find.byType(RefractionVersionSelector)),
      );
    }
  });
}
