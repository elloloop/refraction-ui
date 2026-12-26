import 'package:flutter/material.dart';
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
}
