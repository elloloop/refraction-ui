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

  final List<RefractionAudioParticipant> testParticipants = [
    const RefractionAudioParticipant(
      id: '1',
      name: 'Alice Cooper',
      speaking: true,
    ),
    const RefractionAudioParticipant(id: '2', name: 'Bob Marley', muted: true),
    const RefractionAudioParticipant(
      id: '3',
      name: 'Charlie Chaplin',
      handRaised: true,
    ),
  ];

  testWidgets(
    'RefractionAudioRoom renders all participants with appropriate badges',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(RefractionAudioRoom(participants: testParticipants)),
      );

      // Verify all names are displayed under the orbs
      expect(find.text('Alice Cooper'), findsOneWidget);
      expect(find.text('Bob Marley'), findsOneWidget);
      expect(find.text('Charlie Chaplin'), findsOneWidget);

      // Initials: AC, BM, CC
      expect(find.text('AC'), findsOneWidget);
      expect(find.text('BM'), findsOneWidget);
      expect(find.text('CC'), findsOneWidget);

      // Muted icon (mic_off) should render for Bob Marley
      expect(find.byIcon(Icons.mic_off), findsOneWidget);

      // Hand raised icon should render for Charlie Chaplin
      expect(find.byIcon(Icons.back_hand_outlined), findsOneWidget);
    },
  );

  expectReadableInEveryTheme(
    'an audio room',
    () => SizedBox(
      height: 500,
      child: RefractionAudioRoom(
        participants: [
          ...testParticipants,
          const RefractionAudioParticipant(
            id: '4',
            name: 'Somebody With A Very Long Name Indeed',
            speaking: true,
            muted: true,
            handRaised: true,
          ),
        ],
      ),
    ),
  );

  testWidgets('tells the states of a person to a screen reader', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      buildTestApp(
        const RefractionSpeakingOrb(name: 'Eve', muted: true, handRaised: true),
      ),
    );
    expect(find.bySemanticsLabel('Eve, Muted, Hand raised'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('takes initials from the letters of any script', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const Column(
          children: [
            RefractionSpeakingOrb(name: '李雷'),
            RefractionSpeakingOrb(name: 'Łukasz 2 Ångström'),
          ],
        ),
      ),
    );
    expect(find.text('李'), findsOneWidget);
    expect(find.text('ŁÅ'), findsOneWidget);
  });

  testWidgets('puts fewer in a row where the room is narrow', (tester) async {
    Future<void> pump(double width) => tester.pumpWidget(
      buildTestApp(
        Center(
          child: SizedBox(
            width: width,
            child: RefractionAudioRoom(participants: testParticipants),
          ),
        ),
      ),
    );
    double top(String initials) => tester.getCenter(find.text(initials)).dy;

    await pump(400);
    expect(top('AC'), top('BM'));
    // The one left over stands in the middle.
    expect(tester.getCenter(find.text('CC')).dx, closeTo(400, 0.5));

    await pump(200);
    expect(top('BM'), greaterThan(top('AC')));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    final light = RefractionThemeData.minimalLight();
    final themed = light.copyWith(
      componentStyles: [
        const RefractionAvatarStyle(borderRadius: BorderRadius.zero),
        RefractionAudioRoomStyle(
          orbSize: 60,
          mutedBadgeColor: light.colors.info,
        ),
      ],
    );
    Future<void> pump(
      RefractionThemeData data, [
      RefractionAudioRoomStyle? style,
    ]) => tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: data,
          child: Center(
            child: RefractionSpeakingOrb(
              name: 'Eve',
              muted: true,
              style: style,
            ),
          ),
        ),
      ),
    );
    final orb = find.byType(RefractionSpeakingOrb);
    BoxDecoration boxOf(Finder inside) =>
        tester
                .widget<Container>(
                  find
                      .ancestor(of: inside, matching: find.byType(Container))
                      .first,
                )
                .decoration!
            as BoxDecoration;
    final badge = find.byIcon(Icons.mic_off);

    await pump(light);
    expect(tester.getSize(orb), const Size(80, 80));
    expect(boxOf(badge).color, light.colors.destructive);
    expect(boxOf(find.text('E')).borderRadius, BorderRadius.circular(999));

    await pump(themed);
    expect(tester.getSize(orb), const Size(60, 60));
    expect(boxOf(badge).color, light.colors.info);
    expect(boxOf(find.text('E')).borderRadius, BorderRadius.zero);

    await pump(
      themed,
      RefractionAudioRoomStyle(
        mutedBadgeColor: light.colors.primary,
        avatar: RefractionAvatarStyle(borderRadius: BorderRadius.circular(8)),
      ),
    );
    expect(tester.getSize(orb), const Size(60, 60));
    expect(boxOf(badge).color, light.colors.primary);
    expect(boxOf(find.text('E')).borderRadius, BorderRadius.circular(8));
  });
}
