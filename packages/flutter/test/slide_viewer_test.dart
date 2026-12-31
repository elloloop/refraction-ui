import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

void main() {
  Widget buildTestApp({
    required List<SlideData> slides,
    int initialSlide = 0,
    ValueChanged<int>? onSlideChange,
    VoidCallback? onComplete,
    Widget Function(BuildContext context, SlideData slide, int index)?
    renderSlide,
    TextDirection textDirection = TextDirection.ltr,
    RefractionSlideViewerSize size = RefractionSlideViewerSize.defaultSize,
    RefractionSlideViewerStyle? style,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: RefractionTheme(
          data: RefractionThemeData.light(),
          child: Directionality(
            textDirection: textDirection,
            child: RefractionSlideViewer(
              slides: slides,
              initialSlide: initialSlide,
              onSlideChange: onSlideChange,
              onComplete: onComplete,
              renderSlide: renderSlide,
              size: size,
              style: style,
            ),
          ),
        ),
      ),
    );
  }

  final testSlides = [
    const SlideData(id: '1', type: SlideType.intro, content: 'Slide 1 Content'),
    const SlideData(
      id: '2',
      type: SlideType.lesson,
      content: 'Slide 2 Content',
    ),
    const SlideData(id: '3', type: SlideType.quiz, content: 'Slide 3 Content'),
  ];

  group('RefractionSlideViewer', () {
    testWidgets('renders empty gracefully when no slides', (tester) async {
      await tester.pumpWidget(buildTestApp(slides: []));
      expect(find.byType(RefractionSlideViewer), findsOneWidget);
      expect(find.byType(PageView), findsNothing);
    });

    testWidgets('renders initial slide correctly', (tester) async {
      await tester.pumpWidget(buildTestApp(slides: testSlides));
      expect(find.text('Slide 1 Content'), findsOneWidget);
      expect(find.text('Slide 2 Content'), findsNothing);
      expect(find.text('1 / 3'), findsOneWidget);
      expect(find.text('Intro'), findsOneWidget);
    });

    testWidgets('respects initialSlide parameter', (tester) async {
      await tester.pumpWidget(
        buildTestApp(slides: testSlides, initialSlide: 1),
      );
      expect(find.text('Slide 2 Content'), findsOneWidget);
      expect(find.text('2 / 3'), findsOneWidget);
      expect(find.text('Lesson'), findsOneWidget);
    });

    testWidgets('clamps initialSlide if out of bounds (negative)', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(slides: testSlides, initialSlide: -5),
      );
      expect(find.text('Slide 1 Content'), findsOneWidget);
      expect(find.text('1 / 3'), findsOneWidget);
    });

    testWidgets('clamps initialSlide if out of bounds (too large)', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(slides: testSlides, initialSlide: 10),
      );
      expect(find.text('Slide 3 Content'), findsOneWidget);
      expect(find.text('3 / 3'), findsOneWidget);
    });

    testWidgets('next button goes to next slide', (tester) async {
      int? slideChangedTo;
      await tester.pumpWidget(
        buildTestApp(
          slides: testSlides,
          onSlideChange: (index) => slideChangedTo = index,
        ),
      );

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.text('Slide 2 Content'), findsOneWidget);
      expect(slideChangedTo, 1);
      expect(find.text('2 / 3'), findsOneWidget);
    });

    testWidgets('prev button disabled on first slide', (tester) async {
      await tester.pumpWidget(buildTestApp(slides: testSlides));
      final prevButton = tester.widget<RefractionButton>(
        find.widgetWithText(RefractionButton, 'Previous'),
      );
      expect(prevButton.onPressed, isNull);
    });

    testWidgets('prev button enabled on second slide, goes back', (
      tester,
    ) async {
      int? slideChangedTo;
      await tester.pumpWidget(
        buildTestApp(
          slides: testSlides,
          initialSlide: 1,
          onSlideChange: (index) => slideChangedTo = index,
        ),
      );

      await tester.tap(find.text('Previous'));
      await tester.pumpAndSettle();

      expect(find.text('Slide 1 Content'), findsOneWidget);
      expect(slideChangedTo, 0);
    });

    testWidgets('next button says Complete on last slide', (tester) async {
      await tester.pumpWidget(
        buildTestApp(slides: testSlides, initialSlide: 2),
      );
      expect(find.text('Complete'), findsOneWidget);
      expect(find.text('Next'), findsNothing);
    });

    testWidgets('tapping Complete fires onComplete', (tester) async {
      bool completeFired = false;
      await tester.pumpWidget(
        buildTestApp(
          slides: testSlides,
          initialSlide: 2,
          onComplete: () => completeFired = true,
        ),
      );

      await tester.tap(find.text('Complete'));
      await tester.pumpAndSettle();

      expect(completeFired, isTrue);
    });

    testWidgets('toggling bookmark', (tester) async {
      await tester.pumpWidget(buildTestApp(slides: testSlides));

      expect(find.text('Bookmark'), findsOneWidget);
      expect(find.text('Bookmarked'), findsNothing);

      await tester.tap(find.text('Bookmark'));
      await tester.pump();

      expect(find.text('Bookmarked'), findsOneWidget);
      expect(find.text('Bookmark'), findsNothing);

      await tester.tap(find.text('Bookmarked'));
      await tester.pump();

      expect(find.text('Bookmark'), findsOneWidget);
      expect(find.text('Bookmarked'), findsNothing);
    });

    testWidgets('bookmarks are per-slide', (tester) async {
      await tester.pumpWidget(buildTestApp(slides: testSlides));

      await tester.tap(find.text('Bookmark'));
      await tester.pump();
      expect(find.text('Bookmarked'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.text('Bookmark'), findsOneWidget);
      expect(find.text('Bookmarked'), findsNothing);

      await tester.tap(find.text('Previous'));
      await tester.pumpAndSettle();

      expect(find.text('Bookmarked'), findsOneWidget);
    });

    testWidgets('swipe left goes to next slide', (tester) async {
      int? slideChangedTo;
      await tester.pumpWidget(
        buildTestApp(
          slides: testSlides,
          onSlideChange: (index) => slideChangedTo = index,
        ),
      );

      await tester.drag(find.byType(PageView), const Offset(-500, 0));
      await tester.pumpAndSettle();

      expect(find.text('Slide 2 Content'), findsOneWidget);
      expect(slideChangedTo, 1);
    });

    testWidgets('swipe right goes to prev slide', (tester) async {
      int? slideChangedTo;
      await tester.pumpWidget(
        buildTestApp(
          slides: testSlides,
          initialSlide: 1,
          onSlideChange: (index) => slideChangedTo = index,
        ),
      );

      await tester.drag(find.byType(PageView), const Offset(500, 0));
      await tester.pumpAndSettle();

      expect(find.text('Slide 1 Content'), findsOneWidget);
      expect(slideChangedTo, 0);
    });

    testWidgets('updates current slide when initialSlide property changes', (
      tester,
    ) async {
      int slideIndex = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return Column(
                  children: [
                    Expanded(
                      child: RefractionTheme(
                        data: RefractionThemeData.light(),
                        child: RefractionSlideViewer(
                          slides: testSlides,
                          initialSlide: slideIndex,
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          slideIndex = 2;
                        });
                      },
                      child: const Text('Update Prop'),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      );

      expect(find.text('Slide 1 Content'), findsOneWidget);

      await tester.tap(find.text('Update Prop'));
      await tester.pumpAndSettle();

      expect(find.text('Slide 3 Content'), findsOneWidget);
    });

    testWidgets('custom renderSlide is used', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          slides: testSlides,
          renderSlide: (context, slide, index) {
            return Text('Custom: ${slide.content}');
          },
        ),
      );

      expect(find.text('Custom: Slide 1 Content'), findsOneWidget);
    });
  });

  group('Keyboard navigation', () {
    testWidgets('right arrow goes to next slide', (tester) async {
      int? slideChangedTo;
      await tester.pumpWidget(
        buildTestApp(
          slides: testSlides,
          onSlideChange: (index) => slideChangedTo = index,
        ),
      );

      await tester.tap(find.byType(RefractionSlideViewer));
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();

      expect(find.text('Slide 2 Content'), findsOneWidget);
      expect(slideChangedTo, 1);
    });

    testWidgets('left arrow goes to prev slide', (tester) async {
      int? slideChangedTo;
      await tester.pumpWidget(
        buildTestApp(
          slides: testSlides,
          initialSlide: 1,
          onSlideChange: (index) => slideChangedTo = index,
        ),
      );

      await tester.tap(find.byType(RefractionSlideViewer));
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();

      expect(find.text('Slide 1 Content'), findsOneWidget);
      expect(slideChangedTo, 0);
    });
  });

  testWidgets('the arrow keys follow the reading direction', (tester) async {
    await tester.pumpWidget(
      buildTestApp(slides: testSlides, textDirection: TextDirection.rtl),
    );
    await tester.tap(find.byType(RefractionSlideViewer));
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(find.text('2 / 3'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(find.text('1 / 3'), findsOneWidget);
  });

  group('Slide Viewer Types', () {
    final types = SlideType.values;
    for (int i = 0; i < types.length; i++) {
      testWidgets('Type ${types[i].name} renders correct badge', (
        tester,
      ) async {
        final slide = SlideData(id: 't_$i', type: types[i], content: 'Content');
        await tester.pumpWidget(buildTestApp(slides: [slide]));
        final name = types[i].name;
        expect(
          find.text(name[0].toUpperCase() + name.substring(1)),
          findsOneWidget,
        );
        expect(find.text('Content'), findsOneWidget);
      });
    }
  });

  group('Look', () {
    testWidgets('grows as wide as its size lets it', (tester) async {
      tester.view.physicalSize = const Size(1600, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final progress = find.byType(AnimatedFractionallySizedBox);

      for (final (size, width) in [
        (RefractionSlideViewerSize.compact, 672.0),
        (RefractionSlideViewerSize.defaultSize, 896.0),
        (RefractionSlideViewerSize.full, 1600.0),
      ]) {
        await tester.pumpWidget(buildTestApp(slides: testSlides, size: size));
        // The line around it takes one pixel on each side.
        expect(tester.getSize(progress).width, width - 2, reason: size.name);
        expect(tester.getTopLeft(progress).dx, 1, reason: size.name);
      }
    });

    testWidgets('header, slide and buttons keep to the same sides', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(slides: testSlides, initialSlide: 1),
      );
      expect(tester.getTopLeft(find.byType(RefractionBadge)).dx, 21);
      expect(tester.getTopLeft(find.text('Slide 2 Content')).dx, 21);
      expect(
        tester.getTopLeft(find.widgetWithText(RefractionButton, 'Previous')).dx,
        21,
      );
    });

    testWidgets('a style sets how long a page takes to turn', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          slides: testSlides,
          style: const RefractionSlideViewerStyle(
            duration: Duration(seconds: 2),
          ),
        ),
      );
      await tester.tap(find.text('Next'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpAndSettle();
      expect(find.text('2 / 3'), findsOneWidget);
      expect(
        tester
            .widget<AnimatedFractionallySizedBox>(
              find.byType(AnimatedFractionallySizedBox),
            )
            .duration,
        const Duration(seconds: 2),
      );
    });

    BoxDecoration surface(WidgetTester tester) =>
        tester
                .widget<Container>(
                  find
                      .descendant(
                        of: find.byType(RefractionSlideViewer),
                        matching: find.byType(Container),
                      )
                      .first,
                )
                .decoration!
            as BoxDecoration;

    testWidgets('a style beats the theme style, which beats the tokens', (
      tester,
    ) async {
      const own = Color(0xFF112233);
      const themed = Color(0xFF445566);
      Future<void> pump({
        RefractionSlideViewerStyle? inTheme,
        RefractionSlideViewerStyle? style,
      }) => tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RefractionTheme(
              data: RefractionThemeData.light().copyWith(
                componentStyles: [?inTheme],
              ),
              child: RefractionSlideViewer(slides: testSlides, style: style),
            ),
          ),
        ),
      );

      await pump();
      expect(surface(tester).color, RefractionThemeData.light().colors.card);

      const inTheme = RefractionSlideViewerStyle(
        background: themed,
        borderRadius: BorderRadius.zero,
      );
      await pump(inTheme: inTheme);
      expect(surface(tester).color, themed);

      await pump(
        inTheme: inTheme,
        style: const RefractionSlideViewerStyle(background: own),
      );
      expect(surface(tester).color, own);
      expect(surface(tester).borderRadius, BorderRadius.zero);
    });

    expectReadableInEveryTheme(
      'every type and place and an empty deck',
      () => Wrap(
        children: [
          const SizedBox(
            width: 300,
            height: 300,
            child: RefractionSlideViewer(slides: []),
          ),
          for (final type in SlideType.values)
            SizedBox(
              width: 300,
              height: 300,
              child: RefractionSlideViewer(
                initialSlide: 1,
                slides: [
                  const SlideData(id: 'a', type: SlideType.intro, content: 'A'),
                  SlideData(
                    id: 'b',
                    type: type,
                    content: 'What it says. ' * 60,
                  ),
                  if (type != SlideType.summary)
                    const SlideData(
                      id: 'c',
                      type: SlideType.summary,
                      content: 'C',
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  });

  group('Decks that change', () {
    testWidgets('slides that arrive later start at the initial slide', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestApp(slides: [], initialSlide: 2));
      expect(find.text('No slides'), findsOneWidget);
      expect(find.text('0 / 0'), findsOneWidget);

      await tester.pumpWidget(
        buildTestApp(slides: testSlides, initialSlide: 2),
      );
      await tester.pumpAndSettle();
      expect(find.text('Slide 3 Content'), findsOneWidget);
      expect(find.text('3 / 3'), findsOneWidget);
    });

    testWidgets('a deck that gets shorter stays on a slide it has', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(slides: testSlides, initialSlide: 2),
      );
      await tester.pumpWidget(
        buildTestApp(slides: testSlides.sublist(0, 2), initialSlide: 2),
      );
      await tester.pumpAndSettle();
      expect(find.text('Slide 2 Content'), findsOneWidget);
      expect(find.text('2 / 2'), findsOneWidget);
    });
  });

  group('Keys, focus and motion', () {
    testWidgets('arrow keys in a field on a slide move its cursor', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          slides: testSlides,
          renderSlide: (context, slide, index) => const TextField(),
        ),
      );
      await tester.enterText(find.byType(TextField), 'answer');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(find.text('1 / 3'), findsOneWidget);
    });

    testWidgets('keys still work after Previous turned off', (tester) async {
      await tester.pumpWidget(
        buildTestApp(slides: testSlides, initialSlide: 1),
      );
      // The viewer, then the bookmark, then Previous.
      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('1 / 3'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(find.text('2 / 3'), findsOneWidget);
    });

    testWidgets('turns the page at once for someone who wants less motion', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            home: Scaffold(
              body: RefractionTheme(
                data: RefractionThemeData.light(),
                child: RefractionSlideViewer(slides: testSlides),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Next'));
      await tester.pump();
      expect(find.text('2 / 3'), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('a screen reader hears that a slide is bookmarked', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(buildTestApp(slides: testSlides));
      await tester.tap(find.text('Bookmark'));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.bySemanticsLabel('Toggle bookmark')),
        matchesSemantics(
          label: 'Toggle bookmark',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasToggledState: true,
          isToggled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });
  });

  testWidgets('a screen reader hears the slide and what the buttons do', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(buildTestApp(slides: testSlides, initialSlide: 1));
    expect(find.bySemanticsLabel('Slide 2 of 3: lesson slide'), findsOneWidget);
    expect(find.bySemanticsLabel('Previous slide'), findsOneWidget);
    tester.takeAnnouncements();

    await tester.tap(find.bySemanticsLabel('Next slide'));
    await tester.pumpAndSettle();
    expect(tester.takeAnnouncements().map((said) => said.message), [
      'Slide 3 of 3: quiz slide',
    ]);
    expect(find.bySemanticsLabel('Complete'), findsOneWidget);
    handle.dispose();
  });

  group('as the React one', () {
    const slides = [
      SlideData(id: '1', type: SlideType.intro, content: 'Slide 1 Content'),
      SlideData(id: '2', type: SlideType.lesson, content: 'Slide 2 Content'),
    ];

    testWidgets('a button turns to the next slide at once', (tester) async {
      await tester.pumpWidget(buildTestApp(slides: slides));
      await tester.tap(find.bySemanticsLabel(RegExp('Next')));
      await tester.pump();
      expect(find.text('Slide 2 Content'), findsOneWidget);
      expect(find.text('Slide 1 Content'), findsNothing);
    });

    testWidgets('the words of a slide can be selected', (tester) async {
      await tester.pumpWidget(buildTestApp(slides: slides));
      expect(
        find.ancestor(
          of: find.text('Slide 1 Content'),
          matching: find.byType(SelectionArea),
        ),
        findsOneWidget,
      );
    });
  });

  testWidgets('a slide given as HTML shows its words, not its tags', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        slides: const [
          SlideData(
            id: '1',
            type: SlideType.lesson,
            content:
                '<h2>Tides</h2><p>High &amp; <strong>low</strong></p>'
                '<ol><li>one</li><li>two</li></ol>',
          ),
        ],
      ),
    );
    for (final words in ['Tides', 'High & low', 'one', 'two']) {
      expect(find.text(words, findRichText: true), findsOneWidget);
    }
    expect(find.text('2.'), findsOneWidget);
    expect(find.textContaining('<', findRichText: true), findsNothing);
  });

  testWidgets('a line break starts a line, and odd input draws nothing wrong', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        slides: const [
          SlideData(
            id: '1',
            type: SlideType.lesson,
            content:
                '<p>one<br> two &#xD800;</p>'
                '</script><script>hidden()</script><p>after</p>',
          ),
        ],
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('one\ntwo &#xD800;', findRichText: true), findsOneWidget);
    expect(find.text('after', findRichText: true), findsOneWidget);
    expect(find.textContaining('hidden', findRichText: true), findsNothing);
  });

  testWidgets('slide link focus radius follows theme radiusSm', (tester) async {
    Future<BorderRadius> focusRadius(double borderRadius) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RefractionTheme(
              data: RefractionThemeData.light().copyWith(
                borderRadius: borderRadius,
              ),
              child: const RefractionSlideViewer(
                slides: [
                  SlideData(
                    id: '1',
                    type: SlideType.lesson,
                    content: '<p>See <a href="https://example.com">docs</a></p>',
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      final linked = tester.widget<StatefulWidget>(
        find.byWidgetPredicate((w) => w.runtimeType.toString() == 'LinkedText'),
      );
      return (linked as dynamic).borderRadius as BorderRadius;
    }

    expect(await focusRadius(0), BorderRadius.zero);
    expect(await focusRadius(6), BorderRadius.circular(2));
  });
}
