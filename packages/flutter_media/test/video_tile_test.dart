import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui_media/refraction_ui_media.dart';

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
    'RefractionVideoTile displays name and initials fallback when mediaSlot is null',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(const RefractionVideoTile(name: 'Sarah Connor')),
      );

      expect(find.text('Sarah Connor'), findsOneWidget);
      // Initials: SC
      expect(find.text('SC'), findsOneWidget);
    },
  );

  testWidgets('RefractionVideoTile displays mediaSlot when provided', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionVideoTile(
          name: 'Sarah Connor',
          mediaSlot: Text('Custom Video Feed'),
        ),
      ),
    );

    expect(find.text('Sarah Connor'), findsOneWidget);
    expect(find.text('SC'), findsNothing);
    expect(find.text('Custom Video Feed'), findsOneWidget);
  });

  testWidgets('RefractionVideoTile displays mic off icon when muted', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionVideoTile(
          name: 'Sarah Connor',
          micState: RefractionVideoTileMicState.muted,
        ),
      ),
    );

    expect(find.byIcon(Icons.mic_off), findsOneWidget);
  });

  testWidgets('RefractionVideoTile displays reaction badge', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionVideoTile(name: 'Sarah Connor', reaction: Text('🔥')),
      ),
    );

    expect(find.text('🔥'), findsOneWidget);
  });

  Border edge(WidgetTester tester) =>
      (tester
                      .widget<AnimatedContainer>(find.byType(AnimatedContainer))
                      .decoration!
                  as BoxDecoration)
              .border!
          as Border;

  final colors = RefractionThemeData.minimalLight().colors;

  testWidgets('says the name and the states, and marks each one', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionVideoTile(
          name: 'Ada Lovelace',
          speaking: true,
          pinned: true,
          handRaised: true,
          micState: RefractionVideoTileMicState.muted,
          reaction: Text('yes'),
        ),
      ),
    );

    expect(
      find.bySemanticsLabel(
        'Ada Lovelace, Speaking, Microphone muted, Hand raised, Pinned',
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('AL'), findsNothing);
    expect(find.bySemanticsLabel('yes'), findsNothing);
    expect(find.byIcon(Icons.graphic_eq), findsOneWidget);
    expect(find.byIcon(Icons.back_hand_outlined), findsOneWidget);
    expect(find.byIcon(Icons.push_pin_outlined), findsOneWidget);
    expect(edge(tester).top.color, colors.success);
  });

  testWidgets('draws the edge for a pin, and none for an idle tile', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(const RefractionVideoTile(name: 'Ada', pinned: true)),
    );
    expect(edge(tester).top.color, colors.primary);

    await tester.pumpWidget(
      buildTestApp(const RefractionVideoTile(name: 'Ada')),
    );
    await tester.pumpAndSettle();
    expect(edge(tester).top.color.a, 0);
  });

  testWidgets('names a shared screen apart from the camera, in any words', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionVideoTile(
          name: 'Ada',
          screenShare: true,
          labels: RefractionVideoTileLabels(screenShare: 'Sharing'),
        ),
      ),
    );

    expect(find.text('Ada (Sharing)'), findsOneWidget);
    expect(find.byIcon(Icons.screen_share_outlined), findsOneWidget);
  });

  testWidgets('keeps its menu pressable and fills the parent when asked', (
    tester,
  ) async {
    var pressed = 0;
    final tile = RefractionVideoTile(name: 'Ada', fill: true, handRaised: true);
    await tester.pumpWidget(
      buildTestApp(
        SizedBox(
          width: 200,
          height: 300,
          child: tile.copyWith(
            menu: TextButton(
              onPressed: () => pressed++,
              child: const Text('More'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('More'));
    expect(pressed, 1);
    expect(tester.getSize(find.byType(RefractionVideoTile)).height, 300);
  });

  testWidgets('falls back to initials when the avatar cannot load', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionVideoTile(
          name: 'Ada Lovelace',
          avatarUrl: 'https://example.invalid/a.png',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('AL'), findsOneWidget);
  });

  testWidgets('fits a long name in a small right-to-left tile at large text', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const Directionality(
          textDirection: TextDirection.rtl,
          child: MediaQuery(
            data: MediaQueryData(
              textScaler: TextScaler.linear(2),
              disableAnimations: true,
            ),
            child: SizedBox(
              width: 144,
              height: 81,
              child: RefractionVideoTile(
                name: 'Augusta Ada King, Countess of Lovelace',
                speaking: true,
                handRaised: true,
                pinned: true,
                micState: RefractionVideoTileMicState.muted,
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.getCenter(find.byIcon(Icons.graphic_eq)).dx,
      greaterThan(tester.getCenter(find.byIcon(Icons.mic_off)).dx),
    );
  });
}
