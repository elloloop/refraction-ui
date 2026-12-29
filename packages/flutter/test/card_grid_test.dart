import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

/// Shows a grid of [heights] in a room [width] wide, and says where each card
/// is.
Future<List<Rect>> _places(
  WidgetTester tester, {
  required double width,
  List<double> heights = const [40, 40, 40, 40],
  int? columns,
  RefractionCardGridStyle? style,
  List<RefractionComponentStyle> themed = const [],
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view.physicalSize = const Size(2000, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.light().copyWith(componentStyles: themed),
        child: Directionality(
          textDirection: direction,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              child: RefractionCardGrid(
                columns: columns,
                style: style,
                children: [
                  for (final (index, height) in heights.indexed)
                    SizedBox(
                      key: ValueKey(index),
                      child: Column(children: [SizedBox(height: height)]),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  return [
    for (var i = 0; i < heights.length; i++)
      tester.getRect(find.byKey(ValueKey(i))),
  ];
}

void main() {
  group('RefractionCardGrid', () {
    testWidgets('renders successfully with zero children', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: RefractionCardGrid(children: const [])),
        ),
      );
      expect(find.byType(RefractionCardGrid), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('three cards stand side by side at most, or as many as told', (
      tester,
    ) async {
      final three = await _places(tester, width: 1400);
      expect(three[2], const Rect.fromLTWH(944, 0, 456, 40));
      expect(three[3].topLeft, const Offset(0, 56));

      final four = await _places(tester, width: 1400, columns: 4);
      expect(four.map((card) => card.top).toSet(), {0});
    });

    testWidgets('fewer do where a card would get too narrow', (tester) async {
      final two = await _places(tester, width: 600);
      expect(two[1], const Rect.fromLTWH(308, 0, 292, 40));
      expect(two[2].topLeft, const Offset(0, 56));

      final one = await _places(tester, width: 300);
      expect(one.map((card) => card.left).toSet(), {0});
      expect(one.first.width, 300);
    });

    testWidgets('the cards of a row are as high as the tallest one', (
      tester,
    ) async {
      final cards = await _places(
        tester,
        width: 600,
        heights: const [40, 90, 20, 30],
      );
      expect(cards.map((card) => card.height), [90, 90, 30, 30]);
      expect(cards[2].top, 90 + 16);
    });

    testWidgets('the first card is at the right in a right-to-left page', (
      tester,
    ) async {
      final cards = await _places(
        tester,
        width: 600,
        direction: TextDirection.rtl,
      );
      expect(cards[0].right, 600);
      expect(cards[1].left, 0);
    });

    testWidgets('own style beats the theme style, which beats the defaults', (
      tester,
    ) async {
      const themed = [
        RefractionCardGridStyle(gap: 10, columns: 2, minCardWidth: 100),
      ];
      final fromTheme = await _places(tester, width: 610, themed: themed);
      expect(fromTheme[1].left, 310);
      expect(fromTheme[2].topLeft, const Offset(0, 50));

      final own = await _places(
        tester,
        width: 610,
        style: const RefractionCardGridStyle(gap: 20, minCardWidth: 400),
        themed: themed,
      );
      expect(own[1].topLeft, const Offset(0, 60));
    });

    testWidgets('a dialog around it can ask for its size', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: IntrinsicHeight(
              child: RefractionCardGrid(
                children: const [SizedBox(height: 40), SizedBox(height: 60)],
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(RefractionCardGrid)).height, 60);
    });

    expectReadableInEveryTheme(
      'a grid of cards',
      () => RefractionCardGrid(
        children: [
          for (final variant in RefractionCardVariant.values)
            RefractionCard(
              variant: variant,
              children: const [
                RefractionCardHeader(
                  children: [
                    RefractionCardTitle('Seats'),
                    RefractionCardDescription('Three of ten are left.'),
                  ],
                ),
              ],
            ),
        ],
      ),
    );

    testWidgets('renders successfully with single child', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RefractionCardGrid(children: const [Text('Child 1')]),
          ),
        ),
      );
      expect(find.text('Child 1'), findsOneWidget);
    });

    testWidgets('renders successfully with multiple children', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: RefractionCardGrid(
                children: List.generate(10, (i) => Text('Child $i')),
              ),
            ),
          ),
        ),
      );
      expect(find.text('Child 0'), findsOneWidget);
      expect(find.text('Child 1'), findsOneWidget);
    });

    group('Responsive CrossAxisCount Calculation', () {
      void testCrossAxisCount({
        required double width,
        required double minCardWidth,
        required double spacing,
        required int expectedCount,
      }) {
        testWidgets(
          'width: $width, minCardWidth: $minCardWidth, spacing: $spacing expects $expectedCount columns',
          (tester) async {
            int capturedCrossAxisCount = -1;

            await tester.pumpWidget(
              MaterialApp(
                home: Scaffold(
                  body: Center(
                    child: OverflowBox(
                      maxWidth: width,
                      minWidth: width,
                      maxHeight: 1000,
                      minHeight: 1000,
                      child: RefractionCardGrid(
                        columns: 100,
                        childAspectRatio: 1,
                        minCardWidth: minCardWidth,
                        crossAxisSpacing: spacing,
                        children: [
                          Builder(
                            builder: (context) {
                              final grid = context
                                  .findAncestorWidgetOfExactType<GridView>()!;
                              final delegate =
                                  grid.gridDelegate
                                      as SliverGridDelegateWithFixedCrossAxisCount;
                              capturedCrossAxisCount = delegate.crossAxisCount;
                              return const SizedBox();
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );

            expect(capturedCrossAxisCount, expectedCount);
          },
        );
      }

      // With as many columns as there is room for.
      testCrossAxisCount(
        width: 400,
        minCardWidth: 250,
        spacing: 16,
        expectedCount: 1,
      );
      testCrossAxisCount(
        width: 600,
        minCardWidth: 250,
        spacing: 16,
        expectedCount: 2,
      );
      testCrossAxisCount(
        width: 800,
        minCardWidth: 250,
        spacing: 16,
        expectedCount: 3,
      );
      testCrossAxisCount(
        width: 1200,
        minCardWidth: 250,
        spacing: 16,
        expectedCount: 4,
      );

      // Testing with different minCardWidth
      testCrossAxisCount(
        width: 600,
        minCardWidth: 100,
        spacing: 10,
        expectedCount: 5,
      );
      testCrossAxisCount(
        width: 600,
        minCardWidth: 100,
        spacing: 0,
        expectedCount: 6,
      );
      testCrossAxisCount(
        width: 600,
        minCardWidth: 600,
        spacing: 10,
        expectedCount: 1,
      );
      testCrossAxisCount(
        width: 600,
        minCardWidth: 800,
        spacing: 10,
        expectedCount: 1,
      );

      // More tests for rigorous calculation
      for (int i = 1; i <= 20; i++) {
        double w = i * 150.0;
        int expected = ((w + 16.0) / (250.0 + 16.0)).floor();
        if (expected < 1) expected = 1;
        testCrossAxisCount(
          width: w,
          minCardWidth: 250,
          spacing: 16,
          expectedCount: expected,
        );
      }
    });

    group('GridView Delegation Properties', () {
      void testDelegation({
        double? mainAxisSpacing,
        double? crossAxisSpacing,
        double? childAspectRatio,
        bool? shrinkWrap,
        ScrollPhysics? physics,
      }) {
        testWidgets(
          'passes properties correctly $mainAxisSpacing $crossAxisSpacing $childAspectRatio $shrinkWrap $physics',
          (tester) async {
            await tester.pumpWidget(
              MaterialApp(
                home: Scaffold(
                  body: RefractionCardGrid(
                    mainAxisSpacing: mainAxisSpacing ?? 16.0,
                    crossAxisSpacing: crossAxisSpacing ?? 16.0,
                    childAspectRatio: childAspectRatio ?? 1.0,
                    shrinkWrap: shrinkWrap ?? true,
                    physics: physics ?? const NeverScrollableScrollPhysics(),
                    children: const [Text('Child')],
                  ),
                ),
              ),
            );

            final gridView = tester.widget<GridView>(find.byType(GridView));
            expect(gridView.shrinkWrap, shrinkWrap ?? true);
            expect(
              gridView.physics,
              physics ?? const NeverScrollableScrollPhysics(),
            );

            final delegate =
                gridView.gridDelegate
                    as SliverGridDelegateWithFixedCrossAxisCount;
            expect(delegate.mainAxisSpacing, mainAxisSpacing ?? 16.0);
            expect(delegate.crossAxisSpacing, crossAxisSpacing ?? 16.0);
            expect(delegate.childAspectRatio, childAspectRatio ?? 1.0);
          },
        );
      }

      // Test default values
      testDelegation();

      // Test different values (rigorous)
      for (double spacing = 5.0; spacing <= 40.0; spacing += 5.0) {
        testDelegation(mainAxisSpacing: spacing, crossAxisSpacing: spacing);
      }

      for (double ratio = 0.5; ratio <= 2.5; ratio += 0.5) {
        testDelegation(childAspectRatio: ratio);
      }

      testDelegation(shrinkWrap: false);
      testDelegation(shrinkWrap: true);
      testDelegation(physics: const BouncingScrollPhysics());
      testDelegation(physics: const ClampingScrollPhysics());
      testDelegation(physics: const AlwaysScrollableScrollPhysics());
    });
  });

  testWidgets('long words stay inside at twice the text size', (tester) async {
    await tester.pumpWidget(
      _small(
        const RefractionCardGrid(
          children: [
            RefractionCard(
              child: Text('Donaudampfschifffahrtsgesellschaftskapitaensmuetze'),
            ),
            RefractionCard(child: Text('Two')),
          ],
        ),
        scale: 2,
      ),
    );
    expect(tester.takeException(), isNull);
  });
}

Widget _small(
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  double width = 320,
  double scale = 1,
  bool still = false,
}) => MaterialApp(
  home: RefractionTheme(
    data: RefractionThemeData.light(),
    child: MediaQuery(
      data: MediaQueryData(
        textScaler: TextScaler.linear(scale),
        disableAnimations: still,
      ),
      child: Directionality(
        textDirection: direction,
        child: Scaffold(
          body: SingleChildScrollView(
            child: Align(
              alignment: AlignmentDirectional.topStart,
              child: SizedBox(width: width, child: child),
            ),
          ),
        ),
      ),
    ),
  ),
);
