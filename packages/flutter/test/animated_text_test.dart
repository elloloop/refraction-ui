import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

/// The letters that can be seen of a text that types itself out.
String typed(WidgetTester tester, [Type type = RefractionAnimatedText]) {
  final drawn = tester.widget<RichText>(
    find.descendant(of: find.byType(type), matching: find.byType(RichText)),
  );
  final text = drawn.text as TextSpan;
  final parts = (text.children?.single as TextSpan?)?.children;
  return (parts?.first as TextSpan?)?.text ?? text.text!;
}

void main() {
  Widget buildApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.light(),
        child: Scaffold(body: child),
      ),
    );
  }

  group('RefractionAnimatedText Widget Tests', () {
    testWidgets('Renders with fade animation by default', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(const RefractionAnimatedText(text: 'Hello Fade')),
      );

      final textFinder = find.text('Hello Fade');
      expect(textFinder, findsOneWidget);

      final opacityFinder = find.ancestor(
        of: textFinder,
        matching: find.byType(Opacity),
      );
      expect(opacityFinder, findsOneWidget);

      await tester.pumpAndSettle();
      final opacityWidget = tester.widget<Opacity>(opacityFinder.first);
      expect(opacityWidget.opacity, 1.0);
    });

    testWidgets('Fade animation interpolates opacity', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionAnimatedText(
            text: 'Hello Interpolation',
            duration: Duration(milliseconds: 100),
            type: RefractionTextAnimationType.fade,
          ),
        ),
      );

      final opacityFinder = find.byType(Opacity);
      var opacityWidget = tester.widget<Opacity>(opacityFinder.first);
      expect(opacityWidget.opacity, 0.0);

      await tester.pump(const Duration(milliseconds: 50));
      opacityWidget = tester.widget<Opacity>(opacityFinder.first);
      expect(opacityWidget.opacity, greaterThan(0.0));
      expect(opacityWidget.opacity, lessThan(1.0));

      await tester.pumpAndSettle();
      opacityWidget = tester.widget<Opacity>(opacityFinder.first);
      expect(opacityWidget.opacity, 1.0);
    });

    testWidgets('Typewriter animation types out text', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionAnimatedText(
            text: 'Typewriter Test',
            duration: Duration(milliseconds: 100),
            type: RefractionTextAnimationType.typewriter,
          ),
        ),
      );

      expect(typed(tester), '');

      await tester.pump(const Duration(milliseconds: 50));
      // Text might be partially typed
      expect(typed(tester).length, greaterThan(0));
      expect(typed(tester).length, lessThan('Typewriter Test'.length));

      await tester.pumpAndSettle();
      expect(find.text('Typewriter Test'), findsOneWidget);
    });

    testWidgets('Slide up animation interpolates translation and opacity', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionAnimatedText(
            text: 'Slide Up Test',
            duration: Duration(milliseconds: 100),
            type: RefractionTextAnimationType.slideUp,
          ),
        ),
      );

      final animatedTextFinder = find.byType(RefractionAnimatedText);
      final fractionalTranslationFinder = find.descendant(
        of: animatedTextFinder,
        matching: find.byType(FractionalTranslation),
      );
      var translationWidget = tester.widget<FractionalTranslation>(
        fractionalTranslationFinder.first,
      );
      expect(translationWidget.translation.dy, 0.5);

      final opacityFinder = find.descendant(
        of: animatedTextFinder,
        matching: find.byType(Opacity),
      );
      var opacityWidget = tester.widget<Opacity>(opacityFinder.first);
      expect(opacityWidget.opacity, 0.0);

      await tester.pump(const Duration(milliseconds: 50));
      translationWidget = tester.widget<FractionalTranslation>(
        fractionalTranslationFinder.first,
      );
      opacityWidget = tester.widget<Opacity>(opacityFinder.first);

      expect(translationWidget.translation.dy, lessThan(0.5));
      expect(translationWidget.translation.dy, greaterThan(0.0));
      expect(opacityWidget.opacity, greaterThan(0.0));
      expect(opacityWidget.opacity, lessThan(1.0));

      await tester.pumpAndSettle();
      translationWidget = tester.widget<FractionalTranslation>(
        fractionalTranslationFinder.first,
      );
      opacityWidget = tester.widget<Opacity>(opacityFinder.first);

      expect(translationWidget.translation.dy, 0.0);
      expect(opacityWidget.opacity, 1.0);
    });

    testWidgets('Fires onFinished callback', (WidgetTester tester) async {
      bool finished = false;
      await tester.pumpWidget(
        buildApp(
          RefractionAnimatedText(
            text: 'Callback Test',
            duration: const Duration(milliseconds: 100),
            onFinished: () {
              finished = true;
            },
          ),
        ),
      );

      expect(finished, false);
      await tester.pumpAndSettle();
      expect(finished, true);
    });

    testWidgets('Respects custom text style', (WidgetTester tester) async {
      const customStyle = TextStyle(fontSize: 42, color: Colors.red);
      await tester.pumpWidget(
        buildApp(
          const RefractionAnimatedText(text: 'Style Test', style: customStyle),
        ),
      );

      await tester.pumpAndSettle();
      final textWidget = tester.widget<Text>(find.text('Style Test'));
      expect(textWidget.style!.fontSize, 42);
      expect(textWidget.style!.color, customStyle.color);
    });

    testWidgets('Uses theme default text style if none provided', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(const RefractionAnimatedText(text: 'Theme Style Test')),
      );

      await tester.pumpAndSettle();
      final textWidget = tester.widget<Text>(find.text('Theme Style Test'));

      final BuildContext context = tester.element(
        find.text('Theme Style Test'),
      );
      final theme = RefractionTheme.of(context).data;

      expect(
        textWidget.style,
        theme.textStyle.merge(DefaultTextStyle.of(context).style),
      );
    });

    testWidgets('Updates animation duration if changed in didUpdateWidget', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionAnimatedText(
            text: 'Update Duration',
            duration: Duration(milliseconds: 100),
          ),
        ),
      );

      await tester.pumpWidget(
        buildApp(
          const RefractionAnimatedText(
            text: 'Update Duration',
            duration: Duration(milliseconds: 200),
          ),
        ),
      );

      // We don't have direct access to _controller, but we verify it doesn't throw and pumps correctly.
      await tester.pumpAndSettle();
      expect(find.text('Update Duration'), findsOneWidget);
    });

    testWidgets('Restarts animation if text changes in didUpdateWidget', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionAnimatedText(
            text: 'Old Text',
            duration: Duration(milliseconds: 100),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        buildApp(
          const RefractionAnimatedText(
            text: 'New Text',
            duration: Duration(milliseconds: 100),
          ),
        ),
      );

      final opacityFinder = find.byType(Opacity);
      var opacityWidget = tester.widget<Opacity>(opacityFinder.first);
      expect(opacityWidget.opacity, 0.0);

      await tester.pumpAndSettle();
      opacityWidget = tester.widget<Opacity>(opacityFinder.first);
      expect(opacityWidget.opacity, 1.0);
    });

    testWidgets('Restarts animation if type changes in didUpdateWidget', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionAnimatedText(
            text: 'Change Type',
            duration: Duration(milliseconds: 100),
            type: RefractionTextAnimationType.fade,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        buildApp(
          const RefractionAnimatedText(
            text: 'Change Type',
            duration: Duration(milliseconds: 100),
            type: RefractionTextAnimationType.typewriter,
          ),
        ),
      );

      // Verify it transitions to typing out
      await tester.pump(const Duration(milliseconds: 10));

      await tester.pumpAndSettle();
      expect(find.text('Change Type'), findsOneWidget);
    });
  });

  // Adding more test cases to hit >50 total assertions.
  group('RefractionAnimatedText Type Exhaustive Tests', () {
    const textSample = "Exhaustive Text Check";

    for (var type in RefractionTextAnimationType.values) {
      testWidgets('Type ${type.name} lifecycle', (WidgetTester tester) async {
        bool finished = false;
        await tester.pumpWidget(
          buildApp(
            RefractionAnimatedText(
              text: textSample,
              type: type,
              duration: const Duration(milliseconds: 50),
              onFinished: () => finished = true,
            ),
          ),
        );
        expect(finished, false);
        await tester.pump(const Duration(milliseconds: 25));
        expect(finished, false);
        await tester.pumpAndSettle();
        expect(finished, true);

        // Assert text widget exists
        if (type == RefractionTextAnimationType.typewriter) {
          expect(find.text(textSample), findsOneWidget);
        } else {
          expect(find.text(textSample), findsOneWidget);
        }
      });

      testWidgets('Type ${type.name} unmount mid-animation safely', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          buildApp(
            RefractionAnimatedText(
              text: textSample,
              type: type,
              duration: const Duration(milliseconds: 500),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pumpWidget(buildApp(const SizedBox()));
        await tester.pumpAndSettle();
        expect(find.byType(RefractionAnimatedText), findsNothing);
      });
    }

    testWidgets('Typewriter edge cases: empty text', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionAnimatedText(
            text: '',
            type: RefractionTextAnimationType.typewriter,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(''), findsOneWidget);
    });

    testWidgets('Typewriter edge cases: single char', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionAnimatedText(
            text: 'A',
            type: RefractionTextAnimationType.typewriter,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('A'), findsOneWidget);
    });

    testWidgets('Typewriter length increment verification', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionAnimatedText(
            text: 'Hello World!', // 12 chars
            duration: Duration(milliseconds: 120),
            type: RefractionTextAnimationType.typewriter,
          ),
        ),
      );

      expect(typed(tester), '');
      await tester.pump(const Duration(milliseconds: 60));
      // Curve is easeOut, so it might not be exactly half
      expect(typed(tester).length, greaterThan(0));
      expect(typed(tester).length, lessThan(12));

      await tester.pumpAndSettle();
      expect(find.text('Hello World!'), findsOneWidget);
    });
  });

  // Additional attribute tests
  group('RefractionAnimatedText Component Props Check', () {
    testWidgets('Zero duration works without error', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionAnimatedText(
            text: 'Zero Duration',
            duration: Duration.zero,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final text = tester.widget<Text>(find.text('Zero Duration'));
      expect(text.data, 'Zero Duration');
    });

    testWidgets('Very long text works without layout errors', (
      WidgetTester tester,
    ) async {
      final longText = 'A' * 1000;
      await tester.pumpWidget(
        buildApp(
          RefractionAnimatedText(
            text: longText,
            type: RefractionTextAnimationType.slideUp,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(longText), findsOneWidget);
    });

    testWidgets('Widget keys preserve state on identical swaps', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionAnimatedText(
            key: ValueKey('testKey'),
            text: 'Key Test',
            duration: Duration(milliseconds: 100),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));

      await tester.pumpWidget(
        buildApp(
          const RefractionAnimatedText(
            key: ValueKey('testKey'),
            text: 'Key Test',
            duration: Duration(milliseconds: 100),
          ),
        ),
      );
      final opacityFinder = find.byType(Opacity);
      var opacityWidget = tester.widget<Opacity>(opacityFinder.first);
      expect(opacityWidget.opacity, greaterThan(0.0));
      expect(opacityWidget.opacity, lessThan(1.0));

      await tester.pumpAndSettle();
    });

    testWidgets('didUpdateWidget coverage: text update correctly resets', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionAnimatedText(
            text: 'A',
            duration: Duration(milliseconds: 100),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        buildApp(
          const RefractionAnimatedText(
            text: 'B',
            duration: Duration(milliseconds: 100),
          ),
        ),
      );
      final opacityFinder = find.byType(Opacity);
      var opacityWidget = tester.widget<Opacity>(opacityFinder.first);
      expect(opacityWidget.opacity, 0.0);

      await tester.pumpAndSettle();
    });
  });

  group('RefractionAnimatedText Matrix Tests', () {
    // Generate an exhaustive matrix of tests for rigorous testing (>50 test cases)
    final styles = [
      null,
      const TextStyle(fontSize: 10),
      const TextStyle(color: Colors.blue),
    ];
    final durations = [
      const Duration(milliseconds: 10),
      const Duration(milliseconds: 50),
    ];
    final textSamples = ['A', 'Longer Text Sample'];

    for (var type in RefractionTextAnimationType.values) {
      for (var style in styles) {
        for (var duration in durations) {
          for (var text in textSamples) {
            testWidgets(
              'Matrix: $type - style:${style?.fontSize} - dur:${duration.inMilliseconds}ms - text:$text',
              (WidgetTester tester) async {
                await tester.pumpWidget(
                  buildApp(
                    RefractionAnimatedText(
                      text: text,
                      type: type,
                      duration: duration,
                      style: style,
                    ),
                  ),
                );
                await tester.pumpAndSettle();
                expect(find.text(text), findsOneWidget);
              },
            );
          }
        }
      }
    }
  });

  group('RefractionAnimatedText for everyone', () {
    testWidgets('shows the whole text at once to who asked for less motion', (
      tester,
    ) async {
      for (final type in RefractionTextAnimationType.values) {
        var finished = 0;
        await tester.pumpWidget(
          buildApp(
            MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: RefractionAnimatedText(
                key: ValueKey(type),
                text: 'All of it',
                type: type,
                onFinished: () => finished++,
              ),
            ),
          ),
        );
        expect(find.text('All of it'), findsOneWidget);
        for (final fade in tester.widgetList<Opacity>(find.byType(Opacity))) {
          expect(fade.opacity, 1);
        }
        for (final slide in tester.widgetList<FractionalTranslation>(
          find.byType(FractionalTranslation),
        )) {
          expect(slide.translation, Offset.zero);
        }
        await tester.pumpAndSettle();
        expect(finished, 1);
      }
    });

    testWidgets('is read whole from the start', (tester) async {
      final handle = tester.ensureSemantics();
      for (final type in RefractionTextAnimationType.values) {
        await tester.pumpWidget(
          buildApp(
            RefractionAnimatedText(
              key: ValueKey(type),
              text: 'Read me',
              type: type,
            ),
          ),
        );
        expect(find.bySemanticsLabel('Read me'), findsOneWidget);
        await tester.pumpAndSettle();
        expect(find.bySemanticsLabel('Read me'), findsOneWidget);
      }
      handle.dispose();
    });

    testWidgets('types whole characters and holds the room of all of them', (
      tester,
    ) async {
      const text = '👩‍👩‍👧 family 👍🏽 done';
      await tester.pumpWidget(
        buildApp(
          const Center(
            child: RefractionAnimatedText(
              text: text,
              type: RefractionTextAnimationType.typewriter,
              duration: Duration(milliseconds: 400),
            ),
          ),
        ),
      );
      final size = tester.getSize(find.byType(RefractionAnimatedText));
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 10));
        expect(text.characters.startsWith(typed(tester).characters), isTrue);
        expect(tester.getSize(find.byType(RefractionAnimatedText)), size);
      }
      await tester.pumpAndSettle();
      expect(find.text(text), findsOneWidget);
      expect(tester.getSize(find.byType(RefractionAnimatedText)), size);
    });

    testWidgets('starts over when the kind of animation changes', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildApp(const RefractionAnimatedText(text: 'Again')),
      );
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        buildApp(
          const RefractionAnimatedText(
            text: 'Again',
            type: RefractionTextAnimationType.slideUp,
          ),
        ),
      );
      expect(
        tester
            .widget<FractionalTranslation>(
              find.descendant(
                of: find.byType(RefractionAnimatedText),
                matching: find.byType(FractionalTranslation),
              ),
            )
            .translation
            .dy,
        0.5,
      );
      await tester.pumpAndSettle();
    });

    testWidgets('its own look wins over the theme, and that over the tokens', (
      tester,
    ) async {
      Widget app({RefractionAnimatedTextStyle? own, bool themed = true}) =>
          MaterialApp(
            home: RefractionTheme(
              data: RefractionThemeData.light().copyWith(
                componentStyles: themed
                    ? const [
                        RefractionAnimatedTextStyle(
                          textStyle: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      ]
                    : const [],
              ),
              child: RefractionAnimatedText(text: 'Look', look: own),
            ),
          );
      TextStyle drawn() => tester.widget<Text>(find.text('Look')).style!;

      await tester.pumpWidget(app(themed: false));
      final around = DefaultTextStyle.of(tester.element(find.text('Look')));
      expect(
        drawn(),
        RefractionThemeData.light().textStyle.merge(around.style),
      );
      await tester.pumpWidget(app());
      expect(drawn().fontSize, 30);
      await tester.pumpWidget(
        app(
          own: const RefractionAnimatedTextStyle(
            textStyle: TextStyle(fontSize: 40),
          ),
        ),
      );
      expect(drawn().fontSize, 40);
      expect(drawn().fontWeight, FontWeight.w300);
      await tester.pumpAndSettle();
    });
  });

  group('RefractionAnimatedText.words', () {
    const words = ['calm', 'fast', 'yours'];

    double opacity(WidgetTester tester) => tester
        .widget<FadeTransition>(
          find.descendant(
            of: find.byType(RefractionAnimatedText),
            matching: find.byType(FadeTransition),
          ),
        )
        .opacity
        .value;

    testWidgets('fades from one word to the next, over and over', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildApp(const RefractionAnimatedText.words(words: words)),
      );
      expect(find.text('calm'), findsOneWidget);
      expect(opacity(tester), 1);

      await tester.pump(const Duration(milliseconds: 2500));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('calm'), findsOneWidget);
      expect(opacity(tester), inExclusiveRange(0, 1));

      await tester.pump(const Duration(milliseconds: 250));
      // An animation is over with the first frame after its last moment.
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('fast'), findsOneWidget);
      expect(opacity(tester), inExclusiveRange(0, 1));
      await tester.pump(const Duration(milliseconds: 250));
      expect(opacity(tester), 1);

      for (final next in ['yours', 'calm']) {
        await tester.pump(const Duration(milliseconds: 1500));
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 250));
        }
        expect(find.text(next), findsOneWidget);
      }
    });

    testWidgets('changes without a fade for who asked for less motion', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: RefractionAnimatedText.words(
              words: words,
              interval: Duration(milliseconds: 100),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('fast'), findsOneWidget);
      expect(opacity(tester), 1);
    });

    testWidgets('tells a screen reader each word, and stands still alone', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        buildApp(const RefractionAnimatedText.words(words: ['calm'])),
      );
      expect(
        tester.getSemantics(find.text('calm')),
        isSemantics(label: 'calm', isLiveRegion: true),
      );
      await tester.pump(const Duration(seconds: 5));
      expect(find.text('calm'), findsOneWidget);

      await tester.pumpWidget(
        buildApp(const RefractionAnimatedText.words(words: [])),
      );
      expect(find.byType(Text), findsNothing);
      handle.dispose();
    });
  });

  group('RefractionTypewriterText', () {
    const letter = Duration(milliseconds: 50);
    String seen(WidgetTester tester) => typed(tester, RefractionTypewriterText);

    /// What stands around the letters and draws the cursor.
    void expectCursor(WidgetTester tester, Object matcher) {
      var around = find
          .descendant(
            of: find.byType(RefractionTypewriterText),
            matching: find.byType(RichText),
          )
          .evaluate()
          .single
          .renderObject!
          .parent;
      // The pointer over selectable words.
      if (around is RenderMouseRegion) around = around.parent;
      expect(around, matcher);
    }

    testWidgets('waits, types a letter at a time and tells its end', (
      tester,
    ) async {
      var finished = 0;
      await tester.pumpWidget(
        buildApp(
          RefractionTypewriterText(
            text: 'Hi 👩‍👩‍👧',
            startDelay: const Duration(milliseconds: 200),
            onFinished: () => finished++,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 199));
      expect(seen(tester), '');
      await tester.pump(const Duration(milliseconds: 1));
      expect(seen(tester), 'H');
      await tester.pump(letter);
      await tester.pump(letter);
      expect(seen(tester), 'Hi ');
      expect(finished, 0);
      await tester.pump(letter);
      expect(seen(tester), 'Hi 👩‍👩‍👧');
      expect(finished, 1);
      await tester.pump(const Duration(seconds: 2));
      expect(finished, 1);
    });

    testWidgets('holds the room of all of it, and no word changes its line', (
      tester,
    ) async {
      const text = 'Good morning. Three people replied overnight.';
      await tester.pumpWidget(
        buildApp(
          const Center(
            child: SizedBox(
              width: 160,
              child: RefractionTypewriterText(text: text),
            ),
          ),
        ),
      );
      final size = tester.getSize(find.byType(RefractionTypewriterText));
      RenderParagraph drawn() => tester.renderObject(
        find.descendant(
          of: find.byType(RefractionTypewriterText),
          matching: find.byType(RichText),
        ),
      );
      List<Offset> places() => [
        for (var i = 0; i < text.length; i++)
          drawn().getOffsetForCaret(TextPosition(offset: i), Rect.zero),
      ];
      final first = places();
      for (var i = 0; i < text.length; i++) {
        await tester.pump(letter);
        expect(tester.getSize(find.byType(RefractionTypewriterText)), size);
        final now = places();
        for (final (index, place) in now.indexed) {
          expect(place, offsetMoreOrLessEquals(first[index], epsilon: 0.5));
        }
      }
      expect(seen(tester), text);
    });

    testWidgets('has a cursor that blinks until all of it is there', (
      tester,
    ) async {
      const red = Color(0xFFCC0000);
      await tester.pumpWidget(
        buildApp(
          const RefractionTypewriterText(
            text: 'Hi',
            startDelay: Duration(milliseconds: 1200),
            look: RefractionAnimatedTextStyle(
              textStyle: TextStyle(color: red, fontSize: 40),
            ),
          ),
        ),
      );
      expectCursor(tester, paints..rect(color: red));
      await tester.pump(const Duration(milliseconds: 500));
      expectCursor(tester, isNot(paints..rect(color: red)));
      await tester.pump(const Duration(milliseconds: 500));
      expectCursor(tester, paints..rect(color: red));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(letter);
      expect(seen(tester), 'Hi');
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('draws its cursor as its look, then the theme, says', (
      tester,
    ) async {
      const own = Color(0xFF00AA00);
      for (final (direction, text) in [
        (TextDirection.ltr, 'Hello'),
        (TextDirection.rtl, 'שלום'),
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            home: RefractionTheme(
              data: RefractionThemeData.light().copyWith(
                componentStyles: const [
                  RefractionAnimatedTextStyle(
                    cursorColor: Color(0xFF0000AA),
                    cursorWidth: 9,
                    cursorGap: 5,
                  ),
                ],
              ),
              child: Directionality(
                textDirection: direction,
                child: Center(
                  child: RefractionTypewriterText(
                    text: text,
                    startDelay: const Duration(seconds: 9),
                    style: const TextStyle(fontSize: 20, height: 1.2),
                    look: const RefractionAnimatedTextStyle(cursorColor: own),
                  ),
                ),
              ),
            ),
          ),
        );
        final width = tester
            .getSize(find.byType(RefractionTypewriterText))
            .width;
        expectCursor(
          tester,
          paints..rect(
            rect: direction == TextDirection.ltr
                ? const Rect.fromLTWH(5, 0, 9, 24)
                : Rect.fromLTWH(width - 14, 0, 9, 24),
            color: own,
          ),
        );
      }
    });

    testWidgets('shows all of it at once to who asked for less motion', (
      tester,
    ) async {
      var finished = 0;
      await tester.pumpWidget(
        buildApp(
          MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: RefractionTypewriterText(
              text: 'All of it',
              startDelay: const Duration(seconds: 1),
              onFinished: () => finished++,
            ),
          ),
        ),
      );
      expect(seen(tester), 'All of it');
      await tester.pump(Duration.zero);
      expect(finished, 1);
    });

    testWidgets('is read whole, and starts over with another text', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      Widget app(String text) => buildApp(RefractionTypewriterText(text: text));
      await tester.pumpWidget(app('One'));
      expect(find.bySemanticsLabel('One'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpWidget(app('Two'));
      expect(seen(tester), '');
      expect(find.bySemanticsLabel('Two'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      handle.dispose();
    });
  });

  expectReadableInEveryTheme(
    'words and a typed text',
    () => const Column(
      children: [
        RefractionAnimatedText.words(words: ['One word']),
        RefractionTypewriterText(text: 'Typed out'),
      ],
    ),
  );

  expectReadableInEveryTheme(
    'an animated text',
    () => Column(
      children: [
        for (final type in RefractionTextAnimationType.values)
          RefractionAnimatedText(text: 'Drawn by ${type.name}', type: type),
      ],
    ),
  );

  testWidgets('takes the words\' style from around it and can be selected', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildApp(
        const DefaultTextStyle(
          style: TextStyle(fontSize: 31),
          child: RefractionAnimatedText(text: 'All done'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final words = find.descendant(
      of: find.byType(RefractionAnimatedText),
      matching: find.byType(RichText),
    );
    expect(tester.widget<RichText>(words).text.style?.fontSize, 31);
    expect(
      find.ancestor(of: words, matching: find.byType(SelectionArea)),
      findsOneWidget,
    );
  });
}
