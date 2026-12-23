import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(body: child),
      ),
    );
  }

  testWidgets('RefractionPreCallLobby renders camera, mic controls and triggers callbacks', (
    WidgetTester tester,
  ) async {
    bool cameraToggled = false;
    bool micToggled = false;
    bool joinTapped = false;

    await tester.pumpWidget(
      buildTestApp(
        RefractionPreCallLobby(
          cameraOn: true,
          micOn: true,
          micLevel: 0.5,
          cameras: const [
            RefractionMediaDeviceOption(id: 'c1', label: 'FaceTime Cam'),
          ],
          microphones: const [
            RefractionMediaDeviceOption(id: 'm1', label: 'Internal Mic'),
          ],
          selectedCamera: 'c1',
          selectedMicrophone: 'm1',
          onToggleCamera: () {
            cameraToggled = true;
          },
          onToggleMic: () {
            micToggled = true;
          },
          onJoin: () {
            joinTapped = true;
          },
          onDeviceChange: (kind, id) {},
          previewSlot: const Text('Live Camera Preview'),
        ),
      ),
    );

    // Verify camera preview slot renders
    expect(find.text('Live Camera Preview'), findsOneWidget);

    // Verify mic level meter text is present
    expect(find.text('Mic'), findsOneWidget);

    // Verify Dropdowns render FaceTime Cam and Internal Mic
    expect(find.text('FaceTime Cam'), findsOneWidget);
    expect(find.text('Internal Mic'), findsOneWidget);

    // Tap toggle camera button
    final cameraToggleFinder = find.bySemanticsLabel('Camera Toggle');
    expect(cameraToggleFinder, findsOneWidget);
    await tester.ensureVisible(cameraToggleFinder);
    await tester.tap(cameraToggleFinder);
    expect(cameraToggled, isTrue);

    // Tap toggle mic button
    final micToggleFinder = find.bySemanticsLabel('Mic Toggle');
    expect(micToggleFinder, findsOneWidget);
    await tester.ensureVisible(micToggleFinder);
    await tester.tap(micToggleFinder);
    expect(micToggled, isTrue);

    // Tap Join button
    final joinButtonFinder = find.text('Join');
    await tester.ensureVisible(joinButtonFinder);
    await tester.tap(joinButtonFinder);
    expect(joinTapped, isTrue);
  });

  testWidgets('writes the chosen device in the theme font', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.light().copyWith(fontFamily: 'Example'),
          child: Scaffold(
            body: RefractionPreCallLobby(
              cameraOn: true,
              micOn: true,
              cameras: const [
                RefractionMediaDeviceOption(id: 'c1', label: 'Desk camera'),
              ],
              selectedCamera: 'c1',
              onToggleCamera: () {},
              onToggleMic: () {},
              onJoin: () {},
              onDeviceChange: (kind, id) {},
            ),
          ),
        ),
      ),
    );

    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.text('Desk camera'),
        matching: find.byType(RichText),
      ),
    );
    expect(paragraph.text.style?.fontFamily, 'Example');
  });
}
