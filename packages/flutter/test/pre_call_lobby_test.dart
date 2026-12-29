import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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

  testWidgets(
    'RefractionPreCallLobby renders camera, mic controls and triggers callbacks',
    (WidgetTester tester) async {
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
      final cameraToggleFinder = find.bySemanticsLabel('Turn camera off');
      expect(cameraToggleFinder, findsOneWidget);
      await tester.ensureVisible(cameraToggleFinder);
      await tester.tap(cameraToggleFinder);
      expect(cameraToggled, isTrue);

      // Tap toggle mic button
      final micToggleFinder = find.bySemanticsLabel('Mute microphone');
      expect(micToggleFinder, findsOneWidget);
      await tester.ensureVisible(micToggleFinder);
      await tester.tap(micToggleFinder);
      expect(micToggled, isTrue);

      // Tap Join button
      final joinButtonFinder = find.text('Join');
      await tester.ensureVisible(joinButtonFinder);
      await tester.tap(joinButtonFinder);
      expect(joinTapped, isTrue);
    },
  );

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

  RefractionPreCallLobby lobby({
    bool cameraOn = false,
    bool micOn = false,
    RefractionPreCallLobbyStyle? style,
    void Function(RefractionDeviceKind, String)? onDeviceChange,
  }) => RefractionPreCallLobby(
    cameraOn: cameraOn,
    micOn: micOn,
    micLevel: 0.6,
    cameras: const [
      RefractionMediaDeviceOption(id: 'c1', label: 'Desk camera'),
      RefractionMediaDeviceOption(id: 'c2', label: 'Laptop camera'),
    ],
    speakers: const [
      RefractionMediaDeviceOption(id: 's1', label: 'Headphones'),
    ],
    selectedCamera: 'c1',
    onToggleCamera: () {},
    onToggleMic: () {},
    onDeviceChange: onDeviceChange ?? (_, _) {},
    onJoin: () {},
    style: style,
  );

  expectReadableInEveryTheme(
    'a lobby with everything on and one with everything off',
    () => Wrap(
      spacing: 16,
      children: [
        SizedBox(width: 400, child: lobby(cameraOn: true, micOn: true)),
        SizedBox(width: 400, child: lobby()),
      ],
    ),
  );

  testWidgets('says what the picture and the level show', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(buildTestApp(lobby()));
    expect(find.text('Camera is off'), findsOneWidget);
    expect(find.text('Choose a speaker'), findsOneWidget);
    expect(find.bySemanticsLabel('Mic level: 5 of 8'), findsOneWidget);
    expect(find.bySemanticsLabel('Device setup'), findsOneWidget);
    expect(find.bySemanticsLabel('Turn camera on'), findsOneWidget);
    expect(find.bySemanticsLabel('Unmute microphone'), findsOneWidget);

    await tester.pumpWidget(buildTestApp(lobby(cameraOn: true)));
    expect(find.text('Camera is off'), findsNothing);
    expect(find.text('No preview'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a picture of the app has the text color of the panel', (
    tester,
  ) async {
    Color? color;
    Future<void> pump([RefractionPreCallLobbyStyle? style]) =>
        tester.pumpWidget(
          buildTestApp(
            RefractionPreCallLobby(
              cameraOn: true,
              micOn: true,
              style: style,
              previewSlot: Builder(
                builder: (context) {
                  color = DefaultTextStyle.of(context).style.color;
                  return const SizedBox();
                },
              ),
            ),
          ),
        );
    await pump();
    expect(color, RefractionThemeData.minimalLight().colors.cardForeground);
    const own = Color(0xFF112233);
    await pump(const RefractionPreCallLobbyStyle(foreground: own));
    expect(color, own);
  });

  testWidgets('reports the device that is picked', (tester) async {
    final picked = <(RefractionDeviceKind, String)>[];
    await tester.pumpWidget(
      buildTestApp(lobby(onDeviceChange: (kind, id) => picked.add((kind, id)))),
    );
    await tester.ensureVisible(find.text('Desk camera'));
    await tester.tap(find.text('Desk camera'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Laptop camera').last);
    await tester.pumpAndSettle();
    expect(picked, [(RefractionDeviceKind.camera, 'c2')]);
  });

  testWidgets('fits a narrow place with large text', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(3)),
          child: Center(
            child: SizedBox(width: 260, height: 500, child: lobby()),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    final light = RefractionThemeData.minimalLight();
    final themed = light.copyWith(
      componentStyles: [
        RefractionPreCallLobbyStyle(
          background: light.colors.secondary,
          borderRadius: BorderRadius.zero,
          joinButton: const RefractionButtonStyle(height: 60),
        ),
      ],
    );
    Future<void> pump(
      RefractionThemeData data, [
      RefractionPreCallLobbyStyle? style,
    ]) => tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: data,
          child: Scaffold(body: lobby(style: style)),
        ),
      ),
    );
    BoxDecoration panel() =>
        tester
                .widget<Container>(
                  find
                      .descendant(
                        of: find.byType(RefractionPreCallLobby),
                        matching: find.byType(Container),
                      )
                      .first,
                )
                .decoration!
            as BoxDecoration;
    double join() => tester.getSize(find.byType(RefractionButton)).height;

    await pump(light);
    expect(panel().color, light.colors.card);
    expect(panel().borderRadius, BorderRadius.circular(light.radiusLg));
    expect(join(), light.controlHeightLg);

    await pump(themed);
    expect(panel().color, light.colors.secondary);
    expect(panel().borderRadius, BorderRadius.zero);
    expect(join(), 60);

    await pump(
      themed,
      RefractionPreCallLobbyStyle(
        background: light.colors.muted,
        joinButton: const RefractionButtonStyle(height: 70),
      ),
    );
    expect(panel().color, light.colors.muted);
    expect(panel().borderRadius, BorderRadius.zero);
    expect(join(), 70);
  });

  testWidgets('a level past all measure fills the meter', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const SingleChildScrollView(
          child: RefractionPreCallLobby(
            cameraOn: false,
            micOn: true,
            micLevel: double.infinity,
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.bySemanticsLabel('Mic level: 8 of 8'), findsOneWidget);
  });

  testWidgets('its buttons work without callbacks and keep their look', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const SingleChildScrollView(
          child: RefractionPreCallLobby(cameraOn: true, micOn: true),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.text('Join')),
      isSemantics(isButton: true, isEnabled: true),
    );
  });

  testWidgets('stands in the middle of a wider place', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const SingleChildScrollView(
          child: RefractionPreCallLobby(cameraOn: true, micOn: true),
        ),
      ),
    );
    expect(
      tester.getCenter(find.text('Join')).dx,
      tester.getCenter(find.byType(Scaffold)).dx,
    );
  });

  testWidgets('the name of a device list gives it the focus', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        SingleChildScrollView(
          child: RefractionPreCallLobby(
            cameraOn: true,
            micOn: true,
            cameras: const [
              RefractionMediaDeviceOption(id: 'c1', label: 'Desk'),
            ],
            onDeviceChange: (_, _) {},
          ),
        ),
      ),
    );
    await tester.ensureVisible(find.text('Camera'));
    await tester.pump();
    await tester.tap(find.text('Camera'));
    await tester.pump();
    final list = tester.widget<RefractionSelect<String>>(
      find.byType(RefractionSelect<String>),
    );
    expect(list.focusNode!.hasFocus, isTrue);
  });

  testWidgets('a device the user picks stays without a value from the app', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const SingleChildScrollView(
          child: RefractionPreCallLobby(
            cameraOn: true,
            micOn: true,
            cameras: [
              RefractionMediaDeviceOption(id: 'c1', label: 'Desk'),
              RefractionMediaDeviceOption(id: 'c2', label: 'Laptop'),
            ],
          ),
        ),
      ),
    );
    await tester.ensureVisible(find.byType(RefractionSelect<String>));
    await tester.pump();
    await tester.tap(find.byType(RefractionSelect<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Laptop').last);
    await tester.pumpAndSettle();
    expect(find.text('Laptop'), findsOneWidget);
    expect(find.text('Choose a camera'), findsNothing);
  });
}
