import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

void main() {
  group('RefractionCarousel Rigorous Tests', () {
    Widget buildCarousel({
      required List<Widget> children,
      PageController? controller,
      ValueChanged<int>? onPageChanged,
      bool showIndicators = true,
      bool showArrows = true,
      bool autoPlay = false,
      Duration autoPlayInterval = const Duration(milliseconds: 100),
      Duration animationDuration = const Duration(milliseconds: 10),
      double? height,
      Alignment indicatorAlignment = Alignment.bottomCenter,
    }) {
      return MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.light(),
          child: Scaffold(
            body: RefractionCarousel(
              controller: controller,
              onPageChanged: onPageChanged,
              showIndicators: showIndicators,
              showArrows: showArrows,
              autoPlay: autoPlay,
              autoPlayInterval: autoPlayInterval,
              animationDuration: animationDuration,
              height: height,
              indicatorAlignment: indicatorAlignment,
              children: children,
            ),
          ),
        ),
      );
    }

    testWidgets('renders without children safely', (WidgetTester tester) async {
      await tester.pumpWidget(buildCarousel(children: []));
      expect(find.byType(PageView), findsOneWidget);
    });

    testWidgets('renders multiple children', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildCarousel(
          children: [
            const Text('Page 0'),
            const Text('Page 1'),
            const Text('Page 2'),
          ],
        ),
      );
      expect(find.text('Page 0'), findsOneWidget);
      expect(
        find.text('Page 1'),
        findsNothing,
      ); // Offstage initially depending on viewport, but actually PageView builds them. Wait, PageView builds lazy. So Page 1 is likely offstage or not built.
    });

    testWidgets('swiping changes page', (WidgetTester tester) async {
      int? changedTo;
      await tester.pumpWidget(
        buildCarousel(
          onPageChanged: (v) => changedTo = v,
          children: [
            const Center(child: Text('Page 0')),
            const Center(child: Text('Page 1')),
            const Center(child: Text('Page 2')),
          ],
        ),
      );

      await tester.drag(find.text('Page 0'), const Offset(-500, 0));
      await tester.pump(const Duration(milliseconds: 300));

      expect(changedTo, 1);
      expect(find.text('Page 1'), findsOneWidget);
    });

    testWidgets('arrows navigation', (WidgetTester tester) async {
      int? changedTo;
      await tester.pumpWidget(
        buildCarousel(
          onPageChanged: (v) => changedTo = v,
          children: [
            const Text('Page 0'),
            const Text('Page 1'),
            const Text('Page 2'),
          ],
        ),
      );

      // Right arrow should exist
      final rightArrow = find.byIcon(Icons.chevron_right);
      expect(rightArrow, findsOneWidget);

      await tester.tap(rightArrow);
      await tester.pumpAndSettle();

      expect(changedTo, 1);

      final leftArrow = find.byIcon(Icons.chevron_left);
      await tester.tap(leftArrow);
      await tester.pumpAndSettle();

      expect(changedTo, 0);
    });

    testWidgets('indicator navigation', (WidgetTester tester) async {
      int? changedTo;
      await tester.pumpWidget(
        buildCarousel(
          onPageChanged: (v) => changedTo = v,
          children: [
            const Text('Page 0'),
            const Text('Page 1'),
            const Text('Page 2'),
          ],
        ),
      );

      // 3 indicators
      final indicatorContainers = find.byType(AnimatedContainer);
      expect(indicatorContainers, findsNWidgets(3));

      // Tap the last indicator
      await tester.tap(indicatorContainers.last);
      await tester.pumpAndSettle();

      expect(changedTo, 2);
    });

    testWidgets('autoPlay works', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildCarousel(
          autoPlay: true,
          autoPlayInterval: const Duration(seconds: 1),
          animationDuration: const Duration(milliseconds: 10),
          children: [
            const Text('Page 0'),
            const Text('Page 1'),
            const Text('Page 2'),
          ],
        ),
      );

      expect(find.text('Page 0'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Page 1'), findsOneWidget);

      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Page 2'), findsOneWidget);
    });

    testWidgets('autoPlay waits for the pointer and for less motion', (
      tester,
    ) async {
      final pages = [for (var i = 0; i < 3; i++) Text('Page $i')];
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer();
      addTearDown(mouse.removePointer);
      await tester.pumpWidget(buildCarousel(autoPlay: true, children: pages));
      await mouse.moveTo(tester.getCenter(find.byType(RefractionCarousel)));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Page 0'), findsOneWidget);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: buildCarousel(autoPlay: true, children: pages),
        ),
      );
      await mouse.moveTo(const Offset(-10, -10));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Page 0'), findsOneWidget);
    });

    testWidgets('arrows and dots have names and say which page is shown', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        buildCarousel(children: [const SizedBox(), const SizedBox()]),
      );
      expect(find.bySemanticsLabel('Previous'), findsOneWidget);
      expect(find.bySemanticsLabel('Next'), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Page 1')),
        isSemantics(isSelected: true, isButton: true),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Page 2')),
        isSemantics(isSelected: false, isButton: true),
      );
      handle.dispose();
    });

    testWidgets('fewer pages than before keep a page that is there', (
      tester,
    ) async {
      List<Widget> pages(int count) => [
        for (var i = 0; i < count; i++) Text('Page $i'),
      ];
      await tester.pumpWidget(buildCarousel(children: pages(3)));
      await tester.tap(find.byType(AnimatedContainer).last);
      await tester.pumpAndSettle();
      expect(find.text('Page 2'), findsOneWidget);

      await tester.pumpWidget(buildCarousel(children: pages(2)));
      await tester.pumpAndSettle();
      expect(find.text('Page 1'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.chevron_left));
      await tester.pumpAndSettle();
      expect(find.text('Page 0'), findsOneWidget);
    });

    testWidgets('a controller given later takes over', (tester) async {
      final pages = [for (var i = 0; i < 3; i++) Text('Page $i')];
      await tester.pumpWidget(buildCarousel(children: pages));
      final controller = PageController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        buildCarousel(controller: controller, children: pages),
      );
      controller.jumpToPage(2);
      await tester.pumpAndSettle();
      expect(find.text('Page 2'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a style beats the theme style, which beats the tokens', (
      tester,
    ) async {
      const own = Color(0xFF112233);
      const themed = Color(0xFF445566);
      final light = RefractionThemeData.light();
      Future<BoxDecoration> dot({
        RefractionCarouselStyle? inTheme,
        RefractionCarouselStyle? style,
      }) async {
        await tester.pumpWidget(
          MaterialApp(
            home: RefractionTheme(
              data: light.copyWith(componentStyles: [?inTheme]),
              child: Scaffold(
                body: RefractionCarousel(
                  style: style,
                  children: const [SizedBox(), SizedBox()],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        return tester
                .widget<AnimatedContainer>(find.byType(AnimatedContainer).first)
                .decoration!
            as BoxDecoration;
      }

      expect((await dot()).color, light.colors.primary);
      const inTheme = RefractionCarouselStyle(
        activeColor: themed,
        indicatorRadius: BorderRadius.zero,
      );
      expect((await dot(inTheme: inTheme)).color, themed);
      final both = await dot(
        inTheme: inTheme,
        style: const RefractionCarouselStyle(activeColor: own),
      );
      expect(both.color, own);
      expect(both.borderRadius, BorderRadius.zero);
    });

    expectReadableInEveryTheme(
      'the first, a middle and the last page, and no page',
      () => Column(
        children: [
          for (final page in [0, 1, 2])
            RefractionCarousel(
              controller: PageController(initialPage: page),
              height: 120,
              children: const [
                Center(child: Text('One')),
                Center(child: Text('Two')),
                Center(child: Text('Three')),
              ],
            ),
          const RefractionCarousel(height: 60, children: []),
        ],
      ),
    );

    // Generate 100 combination tests
    final booleans = [true, false];
    int testCount = 0;
    for (final showIndicators in booleans) {
      for (final showArrows in booleans) {
        for (final autoPlay in booleans) {
          for (final count in [0, 1, 3]) {
            for (final height in [null, 200.0]) {
              for (final alignment in [
                Alignment.bottomCenter,
                Alignment.topCenter,
              ]) {
                testCount++;
                testWidgets(
                  'Combo Test $testCount: indicators=$showIndicators, arrows=$showArrows, autoplay=$autoPlay, count=$count, height=$height, align=$alignment',
                  (tester) async {
                    await tester.pumpWidget(
                      buildCarousel(
                        showIndicators: showIndicators,
                        showArrows: showArrows,
                        autoPlay: autoPlay,
                        height: height,
                        indicatorAlignment: alignment,
                        children: List.generate(count, (i) => Text('Item $i')),
                      ),
                    );

                    expect(find.byType(PageView), findsOneWidget);

                    if (showArrows) {
                      expect(find.byIcon(Icons.chevron_left), findsOneWidget);
                      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
                    } else {
                      expect(find.byIcon(Icons.chevron_left), findsNothing);
                      expect(find.byIcon(Icons.chevron_right), findsNothing);
                    }

                    if (showIndicators) {
                      expect(
                        find.byType(AnimatedContainer),
                        findsNWidgets(count),
                      );
                    } else {
                      expect(find.byType(AnimatedContainer), findsNothing);
                    }

                    if (autoPlay && count > 1) {
                      await tester.pump(const Duration(milliseconds: 150));
                      await tester.pump(const Duration(milliseconds: 300));
                    }
                  },
                );
              }
            }
          }
        }
      }
    }
  });
}
