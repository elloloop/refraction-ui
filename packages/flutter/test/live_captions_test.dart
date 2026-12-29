import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(body: child),
      ),
    );
  }

  final List<RefractionCaptionCue> testCues = [
    const RefractionCaptionCue(
      id: '1',
      speaker: 'Sarah Connor',
      text: 'Hello John.',
      isFinal: true,
    ),
    const RefractionCaptionCue(
      id: '2',
      speaker: 'John Connor',
      text: 'Hey mom.',
      isFinal: true,
    ),
    const RefractionCaptionCue(
      id: '3',
      speaker: 'Terminator',
      text: 'Come with me',
      isFinal: false,
    ),
  ];

  testWidgets('RefractionLiveCaptions displays maxLines number of cues', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(RefractionLiveCaptions(cues: testCues, maxLines: 2)),
    );

    // Should display only the last 2 cues: John Connor: Hey mom, and Terminator: Come with me
    expect(
      find.byWidgetPredicate(
        (w) => w is RichText && w.text.toPlainText().contains('Sarah Connor'),
      ),
      findsNothing,
    );
    expect(
      find.byWidgetPredicate(
        (w) => w is RichText && w.text.toPlainText().contains('Hey mom'),
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (w) => w is RichText && w.text.toPlainText().contains('Come with me'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('RefractionLiveCaptions draws nothing before the first cue', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(const RefractionLiveCaptions(cues: [])),
    );

    final captions = find.byType(RefractionLiveCaptions);
    expect(
      find.descendant(of: captions, matching: find.byType(Container)),
      findsNothing,
    );
    expect(tester.getSize(captions).height, 0);
  });

  testWidgets('maxLines of 0 or less shows nothing', (tester) async {
    for (final maxLines in [0, -1]) {
      await tester.pumpWidget(
        buildTestApp(
          RefractionLiveCaptions(cues: testCues, maxLines: maxLines),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.textContaining('Come with me'), findsNothing);
    }
  });

  testWidgets('it stops growing at its width, in the middle', (tester) async {
    tester.view.physicalSize = const Size(1200, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      buildTestApp(
        SizedBox(width: 1200, child: RefractionLiveCaptions(cues: testCues)),
      ),
    );
    // The surface, inside the shadow and the blur.
    final box = tester.getRect(
      find
          .descendant(
            of: find.byType(RefractionLiveCaptions),
            matching: find.byType(Container),
          )
          .last,
    );
    expect(box.width, 672);
    expect(box.center.dx, 600);
  });

  expectReadableInEveryTheme(
    'live captions',
    () => Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        spacing: 16,
        children: [RefractionLiveCaptions(cues: testCues, maxLines: 3)],
      ),
    ),
  );

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    final data = RefractionThemeData.minimalLight().copyWith(
      componentStyles: const [
        RefractionLiveCaptionsStyle(foreground: themed, background: themed),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: data,
          child: Scaffold(
            body: RefractionLiveCaptions(
              cues: testCues,
              style: const RefractionLiveCaptionsStyle(foreground: own),
            ),
          ),
        ),
      ),
    );
    Color? colorOf(String text) => tester
        .widget<Text>(find.textContaining(text, findRichText: false))
        .style!
        .color;
    final box =
        tester
                .widget<Container>(
                  find
                      .descendant(
                        of: find.byType(RefractionLiveCaptions),
                        matching: find.byType(Container),
                      )
                      .last,
                )
                .decoration!
            as BoxDecoration;
    expect(colorOf('Hey mom'), own);
    expect(box.color, themed);
    expect(colorOf('Come with me'), data.colors.mutedForeground);
  });

  testWidgets('spaces and line ends show as one space', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionLiveCaptions(
          cues: [RefractionCaptionCue(id: '1', text: 'one\n\n two  three')],
        ),
      ),
    );
    expect(find.text('one two three', findRichText: true), findsOneWidget);
  });

  testWidgets('each caption is read by itself, over a blur', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      buildTestApp(
        const RefractionLiveCaptions(
          cues: [
            RefractionCaptionCue(id: '1', text: 'First'),
            RefractionCaptionCue(id: '2', text: 'Second'),
          ],
        ),
      ),
    );
    expect(find.bySemanticsLabel('First'), findsOneWidget);
    expect(find.bySemanticsLabel('Second'), findsOneWidget);
    expect(find.byType(BackdropFilter), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a cue is read once its words are final', (tester) async {
    final said = <String>[];
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
      SystemChannels.accessibility,
      (message) async {
        final event = message! as Map<Object?, Object?>;
        if (event['type'] == 'announce') {
          said.add((event['data']! as Map<Object?, Object?>)['message']! as String);
        }
        return null;
      },
    );
    Future<void> show(String text, {required bool isFinal}) =>
        tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: const MediaQueryData(supportsAnnounce: true),
              child: RefractionTheme(
                data: RefractionThemeData.minimalLight(),
                child: RefractionLiveCaptions(
                  cues: [
                    RefractionCaptionCue(
                      id: '1',
                      speaker: 'Ada',
                      text: text,
                      isFinal: isFinal,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
    await show('Hel', isFinal: false);
    expect(said, isEmpty);
    await show('Hello', isFinal: true);
    expect(said, ['Ada: Hello']);
    await show('Hello', isFinal: true);
    expect(said, ['Ada: Hello']);
  });

  testWidgets('long words fit 320 wide at large text, right to left', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const Directionality(
          textDirection: TextDirection.rtl,
          child: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(2)),
            child: SizedBox(
              width: 320,
              child: RefractionLiveCaptions(
                cues: [
                  RefractionCaptionCue(
                    id: '1',
                    speaker: 'Ada',
                    text: 'Donaudampfschifffahrtsgesellschaftskapitaensmuetze',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
