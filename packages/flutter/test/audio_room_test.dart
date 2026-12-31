import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

import 'line_icon_find.dart';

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
      expect(findLineIcon(RefractionIcons.roomMicOff), findsOneWidget);

      // Hand raised icon should render for Charlie Chaplin
      expect(findLineIcon(RefractionIcons.roomHand), findsOneWidget);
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

  testWidgets('has a name, which the app can change', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      buildTestApp(const RefractionAudioRoom(participants: [])),
    );
    expect(find.bySemanticsLabel('Audio room'), findsOneWidget);
    await tester.pumpWidget(
      buildTestApp(
        const RefractionAudioRoom(
          participants: [],
          semanticLabel: 'Friday talk',
        ),
      ),
    );
    expect(find.bySemanticsLabel('Friday talk'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('takes initials from the letters of any script', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const Column(
          children: [
            RefractionSpeakingOrb(name: '李雷'),
            RefractionSpeakingOrb(name: 'Łukasz 2 Ångström'),
            RefractionSpeakingOrb(name: 'Анна 2'),
          ],
        ),
      ),
    );
    expect(find.text('李'), findsOneWidget);
    expect(find.text('ŁÅ'), findsOneWidget);
    // The same as in an avatar.
    expect(find.text('А2'), findsOneWidget);
  });

  testWidgets(
    'the initials are three tenths of the orb, or as the style says',
    (tester) async {
      Future<double?> size([RefractionAudioRoomStyle? style]) async {
        await tester.pumpWidget(
          buildTestApp(RefractionSpeakingOrb(name: 'Eve', style: style)),
        );
        return tester.widget<Text>(find.text('E')).style!.fontSize;
      }

      expect(await size(), 24);
      expect(await size(const RefractionAudioRoomStyle(orbSize: 60)), 18);
      expect(
        await size(
          const RefractionAudioRoomStyle(
            avatar: RefractionAvatarStyle(textStyle: TextStyle(fontSize: 30)),
          ),
        ),
        30,
      );
    },
  );

  testWidgets('the ring takes 300 ms, or as long as the style says', (
    tester,
  ) async {
    Future<Duration> duration([RefractionAudioRoomStyle? style]) async {
      await tester.pumpWidget(
        buildTestApp(RefractionSpeakingOrb(name: 'Eve', style: style)),
      );
      return tester
          .widget<AnimatedOpacity>(find.byType(AnimatedOpacity))
          .duration;
    }

    expect(await duration(), const Duration(milliseconds: 300));
    expect(
      await duration(
        const RefractionAudioRoomStyle(duration: Duration(milliseconds: 80)),
      ),
      const Duration(milliseconds: 80),
    );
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
    final badge = findLineIcon(RefractionIcons.roomMicOff);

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

  testWidgets('a room in a column that scrolls is as high as its people', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const SingleChildScrollView(
          child: RefractionAudioRoom(
            participants: [
              RefractionAudioParticipant(id: 'a', name: 'Ada'),
              RefractionAudioParticipant(id: 'a', name: 'Grace'),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Ada'), findsOneWidget);
    expect(find.text('Grace'), findsOneWidget);
  });

  testWidgets('a long name stands on two lines of about one length', (
    tester,
  ) async {
    const name = 'Ada Augusta King Countess';
    await tester.pumpWidget(
      buildTestApp(
        const RefractionAudioRoom(
          participants: [RefractionAudioParticipant(id: 'a', name: name)],
        ),
      ),
    );
    final room = tester.getSize(find.byType(RefractionAudioRoom)).width;
    expect(tester.getSize(find.text(name)).width, lessThan(room * 0.75));
    expect(tester.getSize(find.text(name)).height, 40);
  });

  testWidgets('speaking ring honors theme motionDuration', (tester) async {
    const base = Duration(milliseconds: 250);
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.light().copyWith(motionDuration: base),
          child: const Scaffold(
            body: RefractionAudioRoom(
              participants: [
                RefractionAudioParticipant(
                  id: 'a',
                  name: 'Ada',
                  speaking: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final anim = tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity));
    expect(anim.duration, base * 2);
  });
}
