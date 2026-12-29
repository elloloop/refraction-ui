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

  final List<RefractionTranscriptEntry> testEntries = [
    const RefractionTranscriptEntry(
      id: '1',
      speaker: 'Sarah Connor',
      text: 'First line from Sarah',
      timestamp: '12:00',
      speakerColor: Colors.blue,
    ),
    const RefractionTranscriptEntry(
      id: '2',
      speaker: 'Sarah Connor',
      text: 'Second line from Sarah',
      timestamp: '12:01',
    ),
    const RefractionTranscriptEntry(
      id: '3',
      speaker: 'John Doe',
      text: 'Response from John',
      timestamp: '12:02',
    ),
  ];

  testWidgets('RefractionLiveTranscript groups consecutive entries by speaker', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(RefractionLiveTranscript(entries: testEntries)),
    );

    // Sarah Connor's name should only be rendered once (as the header of the merged block)
    expect(find.text('Sarah Connor'), findsOneWidget);

    // Both lines from Sarah should be displayed
    expect(find.text('First line from Sarah'), findsOneWidget);
    expect(find.text('Second line from Sarah'), findsOneWidget);

    // John's name and message should be displayed
    expect(find.text('John Doe'), findsOneWidget);
    expect(find.text('Response from John'), findsOneWidget);
  });

  const plain = [
    RefractionTranscriptEntry(
      id: '1',
      speaker: 'Sarah Connor',
      text: 'First line from Sarah',
      timestamp: '12:00',
    ),
    RefractionTranscriptEntry(
      id: '2',
      speaker: 'A speaker with a name that does not fit on one line of it',
      text: 'Response',
      timestamp: '12:02',
    ),
  ];

  const sides = [
    RefractionTranscriptEntry(
      id: '1',
      speaker: 'Sam',
      side: RefractionTranscriptSide.them,
      text: 'Thanks for making the time.',
      timestamp: '0:00',
    ),
    RefractionTranscriptEntry(
      id: '2',
      speaker: 'You',
      side: RefractionTranscriptSide.me,
      text: 'Happy to.',
      timestamp: '0:03',
    ),
    RefractionTranscriptEntry(
      id: '3',
      speaker: 'You',
      side: RefractionTranscriptSide.me,
      text: 'Shall we start with',
      interim: true,
    ),
  ];

  expectReadableInEveryTheme(
    'a transcript with sides and a line still being heard',
    () => const SizedBox(
      height: 260,
      child: RefractionLiveTranscript(entries: sides),
    ),
  );

  expectReadableInEveryTheme(
    'live transcript',
    () => const Column(
      children: [
        SizedBox(
          width: 260,
          height: 260,
          child: RefractionLiveTranscript(entries: plain),
        ),
        SizedBox(
          height: 200,
          child: RefractionLiveTranscript(entries: plain, compact: true),
        ),
      ],
    ),
  );

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    final data = RefractionThemeData.minimalLight().copyWith(
      componentStyles: const [
        RefractionLiveTranscriptStyle(foreground: themed, speakerColor: themed),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: data,
          child: const Scaffold(
            body: RefractionLiveTranscript(
              entries: plain,
              style: RefractionLiveTranscriptStyle(foreground: own),
            ),
          ),
        ),
      ),
    );
    Color? colorOf(String text) =>
        tester.widget<Text>(find.text(text)).style!.color;
    expect(colorOf('Response'), own);
    expect(colorOf('Sarah Connor'), themed);
    expect(colorOf('12:00'), data.colors.mutedForeground);
  });

  group('applyTranscriptUpdate', () {
    RefractionTranscriptEntry line(
      String id,
      String text, {
      RefractionTranscriptSide? side,
      bool interim = false,
      int? startMs,
    }) => RefractionTranscriptEntry(
      id: id,
      speaker: side?.name ?? 'S',
      text: text,
      side: side,
      interim: interim,
      startMs: startMs,
    );
    const me = RefractionTranscriptSide.me;
    const them = RefractionTranscriptSide.them;
    List<String> texts(List<RefractionTranscriptEntry> entries) => [
      for (final entry in entries) entry.text,
    ];

    test('keeps one interim line of a side, and replaces it by its final', () {
      final empty = <RefractionTranscriptEntry>[];
      var next = applyTranscriptUpdate(empty, line('1', 'he', interim: true));
      expect(empty, isEmpty);
      next = applyTranscriptUpdate(next, line('1', ' hello ', interim: true));
      expect(texts(next), ['hello']);
      expect(next.single.interim, isTrue);
      next = applyTranscriptUpdate(next, line('1', 'Hello.'));
      expect(texts(next), ['Hello.']);
      expect(next.single.interim, isFalse);
    });

    test('puts interim lines last: me, them, then without a side', () {
      var next = [line('0', 'none', interim: true)];
      next = applyTranscriptUpdate(
        next,
        line('1', 'them', side: them, interim: true),
      );
      next = applyTranscriptUpdate(
        next,
        line('2', 'me', side: me, interim: true),
      );
      next = applyTranscriptUpdate(next, line('3', 'final', side: them));
      expect(texts(next), ['final', 'me', 'none']);
    });

    test('orders finals by when they were spoken', () {
      var next = [
        line('1', 'first', side: me, startMs: 0),
        line('2', 'third', side: them, startMs: 9000),
      ];
      next = applyTranscriptUpdate(
        next,
        line('3', 'second', side: me, startMs: 4000),
      );
      next = applyTranscriptUpdate(next, line('4', 'no time', side: me));
      expect(texts(next), ['first', 'second', 'third', 'no time']);
    });

    test('a blank result only removes the interim line of its side', () {
      final before = [
        line('1', 'said', side: me),
        line('2', 'me', side: me, interim: true),
        line('3', 'them', side: them, interim: true),
      ];
      expect(texts(applyTranscriptUpdate(before, line('2', '  ', side: me))), [
        'said',
        'them',
      ]);
      expect(before, hasLength(3));
    });
  });

  Rect bubble(WidgetTester tester, String text) => tester.getRect(
    find
        .ancestor(of: find.text(text), matching: find.byType(DecoratedBox))
        .first,
  );

  testWidgets('gives each side its own edge and its own bubble', (
    tester,
  ) async {
    final colors = RefractionThemeData.minimalLight().colors;
    Color? fill(String text) =>
        (tester
                    .widget<DecoratedBox>(
                      find
                          .ancestor(
                            of: find.text(text),
                            matching: find.byType(DecoratedBox),
                          )
                          .first,
                    )
                    .decoration
                as BoxDecoration)
            .color;
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        buildTestApp(
          Directionality(
            textDirection: direction,
            child: const RefractionLiveTranscript(entries: sides),
          ),
        ),
      );
      final them = bubble(tester, 'Thanks for making the time.');
      final me = bubble(tester, 'Happy to.');
      if (direction == TextDirection.ltr) {
        expect(them.left, 16);
        expect(me.right, 800 - 16);
      } else {
        expect(them.right, 800 - 16);
        expect(me.left, 16);
      }
      expect(them.width, lessThan(500));
    }
    expect(fill('Happy to.'), colors.primarySoft.withValues(alpha: 0.9));
    expect(fill('Thanks for making the time.'), colors.muted);
    // One bubble for what one side says in a row, the interim line too.
    expect(find.text('You'), findsOneWidget);
    expect(bubble(tester, 'Shall we start with'), bubble(tester, 'Happy to.'));
  });

  testWidgets('a long bubble leaves room beside it', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        RefractionLiveTranscript(
          entries: [
            RefractionTranscriptEntry(
              id: '1',
              speaker: 'Sam',
              side: RefractionTranscriptSide.them,
              text: 'word ' * 200,
            ),
          ],
        ),
      ),
    );
    expect(
      bubble(tester, 'word ' * 200).width,
      closeTo((800 - 32) * 0.85, 0.1),
    );
  });

  testWidgets('one speaker on two sides has two names', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionLiveTranscript(
          entries: [
            RefractionTranscriptEntry(
              id: '1',
              speaker: 'Guest',
              side: RefractionTranscriptSide.me,
              text: 'a',
            ),
            RefractionTranscriptEntry(
              id: '2',
              speaker: 'Guest',
              side: RefractionTranscriptSide.them,
              text: 'b',
            ),
          ],
        ),
      ),
    );
    expect(find.text('Guest'), findsNWidgets(2));
  });

  testWidgets('marks a line that is still being heard', (tester) async {
    final handle = tester.ensureSemantics();
    final colors = RefractionThemeData.minimalLight().colors;
    await tester.pumpWidget(
      buildTestApp(const RefractionLiveTranscript(entries: sides)),
    );
    final style = tester.widget<Text>(find.text('Shall we start with')).style!;
    expect(style.color, colors.mutedForeground);
    expect(style.decorationStyle, TextDecorationStyle.dotted);
    expect(style.decorationColor, colors.primary.withValues(alpha: 0.6));
    expect(
      find.bySemanticsLabel(RegExp(r'Shall we start with \(still listening\)')),
      findsOneWidget,
    );
    expect(
      tester.widget<Text>(find.text('Happy to.')).style!.decoration,
      isNot(TextDecoration.underline),
    );

    await tester.pumpWidget(
      buildTestApp(
        const RefractionLiveTranscript(entries: sides, interimLabel: 'écoute'),
      ),
    );
    expect(
      find.bySemanticsLabel(RegExp(r'Shall we start with \(écoute\)')),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('says each line once, when it is final', (tester) async {
    final handle = tester.ensureSemantics();
    var announces = true;
    var entries = const [
      RefractionTranscriptEntry(id: '1', speaker: 'Sam', text: 'Hello.'),
    ];
    Future<void> show() => tester.pumpWidget(
      buildTestApp(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(supportsAnnounce: announces),
            child: RefractionLiveTranscript(entries: entries),
          ),
        ),
      ),
    );
    Future<void> hear(RefractionTranscriptEntry result) {
      entries = applyTranscriptUpdate(entries, result);
      return show();
    }

    List<String> said() => [
      for (final said in tester.takeAnnouncements()) said.message,
    ];

    await show();
    expect(said(), isEmpty);
    await hear(
      const RefractionTranscriptEntry(
        id: '2',
        speaker: 'Sam',
        text: 'shall',
        interim: true,
      ),
    );
    expect(said(), isEmpty);
    await hear(
      const RefractionTranscriptEntry(
        id: '2',
        speaker: 'Sam',
        text: 'Shall we?',
      ),
    );
    expect(said(), ['Shall we?']);
    await hear(
      const RefractionTranscriptEntry(id: '3', speaker: 'You', text: 'Yes.'),
    );
    expect(said(), ['You: Yes.']);

    // Where nothing can be told to a screen reader, a live region has it.
    announces = false;
    await hear(
      const RefractionTranscriptEntry(id: '4', speaker: 'Sam', text: 'Good.'),
    );
    expect(said(), isEmpty);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Sam: Good.')),
      isSemantics(isLiveRegion: true),
    );
    handle.dispose();
  });

  group('auto-follow', () {
    List<RefractionTranscriptEntry> talk(int count) => [
      for (var i = 0; i < count; i++)
        RefractionTranscriptEntry(id: '$i', speaker: 'S$i', text: 'Line $i'),
    ];

    Future<void> show(
      WidgetTester tester,
      int count, {
      bool follow = true,
      bool still = true,
      String? label,
    }) => tester.pumpWidget(
      buildTestApp(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: still),
            child: SizedBox(
              height: 200,
              child: RefractionLiveTranscript(
                entries: talk(count),
                autoFollow: follow,
                jumpToLiveLabel: label ?? 'Jump to live',
              ),
            ),
          ),
        ),
      ),
    );
    ScrollPosition position(WidgetTester tester) =>
        tester.state<ScrollableState>(find.byType(Scrollable)).position;
    final jump = find.text('Jump to live');

    testWidgets('starts at the newest line and stays there', (tester) async {
      await show(tester, 20);
      await tester.pump();
      expect(find.text('Line 19'), findsOneWidget);
      expect(jump, findsNothing);
      await tester.pumpAndSettle();

      await show(tester, 24);
      await tester.pumpAndSettle();
      expect(find.text('Line 23'), findsOneWidget);
      expect(position(tester).extentAfter, 0);
      expect(jump, findsNothing);
    });

    testWidgets('leaves the reader where they scrolled to, and goes back', (
      tester,
    ) async {
      for (final still in [true, false]) {
        await tester.pumpWidget(const SizedBox());
        await show(tester, 20, still: still);
        await tester.pumpAndSettle();
        await tester.drag(find.byType(ListView), const Offset(0, 150));
        await tester.pumpAndSettle();
        expect(jump, findsOneWidget);

        final before = position(tester).pixels;
        await show(tester, 24, still: still);
        await tester.pumpAndSettle();
        expect(position(tester).pixels, before);
        // It stands over the lines, above the 16 of room at their end and 8
        // more.
        expect(
          tester.getRect(find.byType(RefractionButton)).bottom,
          tester.getRect(find.byType(RefractionLiveTranscript)).bottom - 24,
        );

        await tester.tap(jump);
        await tester.pumpAndSettle();
        expect(position(tester).extentAfter, 0);
        expect(jump, findsNothing);
        await show(tester, 26, still: still);
        await tester.pumpAndSettle();
        expect(position(tester).extentAfter, 0);
      }
    });

    testWidgets('goes on once the reader is back at the end', (tester) async {
      await show(tester, 20);
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, 150));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(jump, findsNothing);
      await show(tester, 21);
      await tester.pumpAndSettle();
      expect(find.text('Line 20'), findsOneWidget);
    });

    testWidgets('keeps the keyboard in the transcript', (tester) async {
      final handle = tester.ensureSemantics();
      await show(tester, 20);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final panel = find.semantics.byLabel('Live transcript');
      expect(panel, isSemantics(isFocused: true));

      await tester.sendKeyEvent(LogicalKeyboardKey.pageUp);
      await tester.pumpAndSettle();
      expect(jump, findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(jump, findsNothing);
      expect(panel, isSemantics(isFocused: true));
      handle.dispose();
    });

    testWidgets('can start and stop, and takes other words', (tester) async {
      await show(tester, 20, follow: false);
      await tester.pumpAndSettle();
      expect(position(tester).pixels, 0);
      expect(jump, findsNothing);

      await show(tester, 20);
      await tester.pumpAndSettle();
      expect(position(tester).extentAfter, 0);
      await tester.drag(find.byType(ListView), const Offset(0, 150));
      await tester.pumpAndSettle();
      await show(tester, 20, label: 'Zurück');
      expect(find.text('Zurück'), findsOneWidget);

      await show(tester, 20, follow: false);
      await tester.pumpAndSettle();
      expect(find.byType(RefractionButton), findsNothing);
    });
  });

  testWidgets('is as high as its lines where nothing limits it', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const SingleChildScrollView(
          child: RefractionLiveTranscript(entries: sides),
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(RefractionLiveTranscript)).height,
      lessThan(300),
    );
  });

  testWidgets('each new part of the style reaches the transcript', (
    tester,
  ) async {
    const style = RefractionLiveTranscriptStyle(
      padding: EdgeInsets.all(30),
      compactPadding: EdgeInsets.all(6),
      gap: 40,
      compactGap: 3,
      meBackground: Color(0xFF010203),
      themBackground: Color(0xFF020304),
      bubbleRadius: BorderRadius.zero,
      bubblePadding: EdgeInsets.all(20),
      interimColor: Color(0xFF030405),
      interimDecorationColor: Color(0xFF040506),
      focusRingColor: Color(0xFF050607),
    );
    Future<void> show({bool compact = false}) => tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight().copyWith(
            componentStyles: const [style],
          ),
          child: Scaffold(
            body: SizedBox(
              height: 120,
              child: RefractionLiveTranscript(entries: sides, compact: compact),
            ),
          ),
        ),
      ),
    );
    await show();
    var them = bubble(tester, 'Thanks for making the time.');
    expect(them.topLeft, const Offset(30, 30));
    expect(tester.getTopLeft(find.text('Sam')), const Offset(50, 50));
    await show(compact: true);
    them = bubble(tester, 'Thanks for making the time.');
    expect(them.topLeft, const Offset(6, 6));
    expect(bubble(tester, 'Happy to.').top, them.bottom + 3);

    BoxDecoration box(String text) =>
        tester
                .widget<DecoratedBox>(
                  find
                      .ancestor(
                        of: find.text(text),
                        matching: find.byType(DecoratedBox),
                      )
                      .first,
                )
                .decoration
            as BoxDecoration;
    expect(box('Happy to.').color, style.meBackground);
    expect(box('Happy to.').borderRadius, BorderRadius.zero);
    expect(box('Thanks for making the time.').color, style.themBackground);
    final interim = tester
        .widget<Text>(find.text('Shall we start with'))
        .style!;
    expect(interim.color, style.interimColor);
    expect(interim.decorationColor, style.interimDecorationColor);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(
      tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(RefractionLiveTranscript),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((b) => (b.decoration as BoxDecoration).border)
          .whereType<Border>()
          .single
          .top
          .color,
      style.focusRingColor,
    );
  });

  testWidgets('each name and each line is a node of its own', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      buildTestApp(
        const SizedBox(
          height: 300,
          child: RefractionLiveTranscript(
            entries: [
              RefractionTranscriptEntry(
                id: '1',
                speaker: 'Ada',
                text: 'Hello there',
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Hello there'), findsOneWidget);
    expect(find.byType(SelectionArea), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a corrected line is read again', (tester) async {
    final said = <String>[];
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
      SystemChannels.accessibility,
      (message) async {
        final event = message! as Map<Object?, Object?>;
        if (event['type'] == 'announce') {
          said.add(
            (event['data']! as Map<Object?, Object?>)['message']! as String,
          );
        }
        return null;
      },
    );
    Future<void> show(String text) => tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(supportsAnnounce: true),
          child: RefractionTheme(
            data: RefractionThemeData.minimalLight(),
            child: Scaffold(
              body: SizedBox(
                height: 300,
                child: RefractionLiveTranscript(
                  entries: [
                    RefractionTranscriptEntry(
                      id: '1',
                      speaker: 'Ada',
                      text: text,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await show('Their');
    await show('There');
    expect(said, ['Ada: There']);
  });

  testWidgets('the panel is a Tab stop also while nothing scrolls', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(RefractionLiveTranscript(entries: testEntries)),
    );
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(
      FocusManager.instance.primaryFocus?.debugLabel,
      'RefractionLiveTranscript',
    );
  });
}
