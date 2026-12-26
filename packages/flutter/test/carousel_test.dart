import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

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
        activeIndicatorColor: themed,
        indicatorRadius: BorderRadius.zero,
      );
      expect((await dot(inTheme: inTheme)).color, themed);
      final both = await dot(
        inTheme: inTheme,
        style: const RefractionCarouselStyle(activeIndicatorColor: own),
      );
      expect(both.color, own);
      expect(both.borderRadius, BorderRadius.zero);
    });

    group('its pages', () {
      final pages = [for (var i = 0; i < 4; i++) Text('Page $i')];
      final left = find.byIcon(Icons.chevron_left);
      final right = find.byIcon(Icons.chevron_right);
      Finder dot(int i) => find.byType(AnimatedContainer).at(i);
      Widget carousel({
        int initialPage = 0,
        int? page,
        ValueChanged<int>? onPageChanged,
        TextDirection direction = TextDirection.ltr,
        List<Widget>? children,
        RefractionCarouselStyle? style,
        AlignmentGeometry indicatorAlignment = Alignment.bottomCenter,
        String Function(int page)? pageLabel,
      }) => themed(
        SizedBox(
          width: 400,
          child: RefractionCarousel(
            height: 200,
            initialPage: initialPage,
            page: page,
            onPageChanged: onPageChanged,
            semanticLabel: 'Tour',
            previousLabel: 'Back',
            nextLabel: 'On',
            pageLabel: pageLabel,
            indicatorAlignment: indicatorAlignment,
            style: style,
            children: children ?? pages,
          ),
        ),
        direction: direction,
      );

      testWidgets('start at a page, and at the last one when there are fewer', (
        tester,
      ) async {
        await tester.pumpWidget(carousel(initialPage: 2));
        expect(find.text('Page 2'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(carousel(initialPage: 9));
        expect(find.text('Page 3'), findsOneWidget);
      });

      testWidgets('move to the page they are given, without calling back', (
        tester,
      ) async {
        final heard = <int>[];
        await tester.pumpWidget(carousel(page: 0, onPageChanged: heard.add));
        await tester.pumpWidget(carousel(page: 3, onPageChanged: heard.add));
        await tester.pumpAndSettle();
        expect(find.text('Page 3'), findsOneWidget);
        expect(heard, isEmpty);

        // The reader moves on, and that is told.
        await tester.tap(left);
        await tester.pumpAndSettle();
        expect(find.text('Page 2'), findsOneWidget);
        expect(heard, [2]);
      });

      testWidgets('tell of the page asked for, not of those on the way', (
        tester,
      ) async {
        final heard = <int>[];
        await tester.pumpWidget(carousel(onPageChanged: heard.add));
        await tester.tap(dot(3));
        await tester.pump();
        expect(heard, [3]);
        await tester.pumpAndSettle();
        expect(heard, [3]);
      });

      testWidgets('follow a reader who takes them on the way', (tester) async {
        final heard = <int>[];
        await tester.pumpWidget(carousel(onPageChanged: heard.add));
        await tester.tap(dot(3));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        final finger = await tester.startGesture(
          tester.getCenter(find.byType(PageView)),
        );
        await finger.moveBy(const Offset(200, 0));
        await finger.moveBy(const Offset(800, 0));
        await finger.up();
        await tester.pumpAndSettle();
        expect(find.text('Page 0'), findsOneWidget);
        expect((heard.first, heard.last), (3, 0));
      });

      for (final direction in TextDirection.values) {
        testWidgets('turn with the arrow keys (${direction.name})', (
          tester,
        ) async {
          final (forward, back) = direction == TextDirection.ltr
              ? (LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowLeft)
              : (LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight);
          await tester.pumpWidget(carousel(direction: direction));
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.sendKeyEvent(forward);
          await tester.pumpAndSettle();
          expect(find.text('Page 1'), findsOneWidget);
          for (var i = 0; i < 2; i++) {
            await tester.sendKeyEvent(back);
            await tester.pumpAndSettle();
          }
          expect(find.text('Page 0'), findsOneWidget);
        });
      }

      testWidgets('leave the arrow keys to what is on them', (tester) async {
        await tester.pumpWidget(
          carousel(
            children: [
              TextField(controller: TextEditingController(text: 'abc')),
              const Text('Page 1'),
            ],
          ),
        );
        await tester.tap(find.byType(TextField));
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();
        expect(find.byType(TextField), findsOneWidget);
      });

      testWidgets('take the focus of an arrow that has nowhere left to go', (
        tester,
      ) async {
        await tester.pumpWidget(carousel(children: pages.take(2).toList()));
        for (var i = 0; i < 6; i++) {
          if (Focus.of(tester.element(right)).hasPrimaryFocus) break;
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
        }
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(find.text('Page 1'), findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await tester.pumpAndSettle();
        expect(find.text('Page 0'), findsOneWidget);
      });

      testWidgets('have nothing to turn when there are fewer than two', (
        tester,
      ) async {
        for (final children in [const <Widget>[], pages.take(1).toList()]) {
          await tester.pumpWidget(carousel(children: children));
          expect(left, findsNothing);
          expect(right, findsNothing);
          expect(find.byType(AnimatedContainer), findsNothing);
        }
      });

      testWidgets('are named, with the words that are given', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(carousel(pageLabel: (page) => 'Blatt $page'));
        expect(find.bySemanticsLabel('Back'), findsOneWidget);
        expect(find.bySemanticsLabel('On'), findsOneWidget);
        expect(find.bySemanticsLabel('Blatt 4'), findsOneWidget);
        expect(
          tester.getSemantics(find.bySemanticsLabel('Tour')),
          isSemantics(value: 'Blatt 1', isFocusable: true),
        );
        handle.dispose();
      });

      testWidgets('put the dots where they are told, by the text direction', (
        tester,
      ) async {
        for (final direction in TextDirection.values) {
          await tester.pumpWidget(
            carousel(
              indicatorAlignment: AlignmentDirectional.topStart,
              direction: direction,
            ),
          );
          final middle = tester.getCenter(find.byType(PageView));
          final first = tester.getCenter(dot(0));
          expect(first.dy, lessThan(middle.dy));
          expect(first.dx < middle.dx, direction == TextDirection.ltr);
        }
      });

      testWidgets('a dot has room for a finger, and its colours by state', (
        tester,
      ) async {
        await tester.pumpWidget(
          carousel(
            style: const RefractionCarouselStyle(
              hoverIndicatorColor: Color(0xFF010203),
              duration: Duration(seconds: 1),
            ),
          ),
        );
        expect(tester.getCenter(dot(2)).dx - tester.getCenter(dot(1)).dx, 24);
        expect(
          tester.widget<AnimatedContainer>(dot(1)).duration,
          const Duration(seconds: 1),
        );
        await hover(tester, dot(1));
        await tester.pump();
        expect(
          (tester.widget<AnimatedContainer>(dot(1)).decoration!
                  as BoxDecoration)
              .color,
          const Color(0xFF010203),
        );
      });

      testWidgets('show where the keyboard is', (tester) async {
        const ring = Color(0xFF040506);
        await tester.pumpWidget(
          carousel(style: const RefractionCarouselStyle(focusRingColor: ring)),
        );
        bool ringed() => tester
            .widgetList<DecoratedBox>(find.byType(DecoratedBox))
            .map((box) => box.decoration)
            .whereType<BoxDecoration>()
            .any((box) => box.border?.top.color == ring);
        expect(ringed(), isFalse);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(ringed(), isTrue);
      });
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

                    if (showArrows && count > 1) {
                      expect(find.byIcon(Icons.chevron_left), findsOneWidget);
                      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
                    } else {
                      expect(find.byIcon(Icons.chevron_left), findsNothing);
                      expect(find.byIcon(Icons.chevron_right), findsNothing);
                    }

                    if (showIndicators) {
                      expect(
                        find.byType(AnimatedContainer),
                        findsNWidgets(count > 1 ? count : 0),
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
