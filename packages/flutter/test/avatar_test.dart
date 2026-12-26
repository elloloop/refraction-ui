import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(body: child),
      ),
    );
  }

  testWidgets('RefractionAvatar displays fallback text when imageUrl is null', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(const RefractionAvatar(fallbackText: 'JD')),
    );

    expect(find.text('JD'), findsOneWidget);
  });

  testWidgets(
    'RefractionAvatarGroup displays max avatars and remaining count',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionAvatarGroup(
            max: 2,
            avatars: [
              RefractionAvatar(fallbackText: 'A'),
              RefractionAvatar(fallbackText: 'B'),
              RefractionAvatar(fallbackText: 'C'),
            ],
          ),
        ),
      );

      expect(find.text('A'), findsOneWidget);
      expect(find.text('B'), findsOneWidget);
      expect(find.text('C'), findsNothing);
      expect(find.text('+1'), findsOneWidget);
    },
  );

  BoxDecoration box(WidgetTester tester) =>
      tester
              .widget<Container>(
                find.descendant(
                  of: find.byType(RefractionAvatar),
                  matching: find.byType(Container),
                ),
              )
              .decoration!
          as BoxDecoration;

  expectReadableInEveryTheme(
    'every avatar',
    () => Wrap(
      spacing: 8,
      children: [
        for (final size in [20.0, 24.0, 32.0, 40.0, 64.0])
          RefractionAvatar(fallbackText: 'WM', size: size),
        const RefractionAvatar(fallbackText: ''),
        const RefractionAvatar(fallbackText: 'AL', radius: 8),
        const RefractionAvatar(fallbackText: 'Team', icon: Icon(Icons.groups)),
        for (final status in RefractionPresenceStatus.values)
          RefractionAvatar(fallbackText: 'Ada Bell', presence: status),
      ],
    ),
  );

  testWidgets('keeps a letter of several code units whole', (tester) async {
    await tester.pumpWidget(
      buildTestApp(const RefractionAvatar(fallbackText: '👩🏽‍🚀 Ada')),
    );
    expect(find.text('👩🏽‍🚀A'), findsOneWidget);
  });

  for (final MapEntry(key: name, value: initials) in {
    'Jane Doe': 'JD',
    'mary jane watson': 'MW',
    '  Ada ': 'A',
    'JD': 'JD',
    '李雷': '李',
    'анна каренина': 'АК',
    ' ': '?',
  }.entries) {
    testWidgets('shows "$initials" for "$name"', (tester) async {
      await tester.pumpWidget(
        buildTestApp(RefractionAvatar(fallbackText: name)),
      );
      expect(find.text(initials), findsOneWidget);
    });
  }

  testWidgets('shows the initials until there is a photo', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionAvatar(
          fallbackText: 'JD',
          imageUrl: 'https://example.com/jane.png',
        ),
      ),
    );
    expect(find.text('JD'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('JD'), findsOneWidget, reason: 'the photo failed');
  });

  testWidgets('an icon takes the place of the initials', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionAvatar(
          fallbackText: 'Support team',
          icon: Icon(Icons.groups),
        ),
      ),
    );
    expect(find.text('ST'), findsNothing);
    final icon = tester.element(find.byIcon(Icons.groups));
    expect(IconTheme.of(icon).size, 20);
    expect(
      IconTheme.of(icon).color,
      RefractionThemeData.minimalLight().colors.mutedForeground,
    );
    expect(find.bySemanticsLabel('Support team'), findsOneWidget);

    // Also in a group, and while there is no photo.
    await tester.pumpWidget(
      buildTestApp(
        const RefractionAvatarGroup(
          avatars: [
            RefractionAvatar(
              fallbackText: 'Support team',
              icon: Icon(Icons.groups),
              imageUrl: 'https://example.com/team.png',
            ),
          ],
        ),
      ),
    );
    expect(find.byIcon(Icons.groups), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byIcon(Icons.groups), findsOneWidget, reason: 'no photo came');
  });

  for (final direction in TextDirection.values) {
    testWidgets('shows who is there at the end corner, $direction', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(
          const RefractionAvatar(
            fallbackText: 'Ada Bell',
            presence: RefractionPresenceStatus.away,
          ),
          direction: direction,
        ),
      );
      final avatar = tester.getRect(find.byType(RefractionAvatar));
      final dot = tester.getRect(find.byType(RefractionPresenceIndicator));
      expect(avatar.size, const Size(40, 40), reason: 'the dot takes no room');
      expect(dot.size, const Size(10, 10));
      expect(dot.bottom, avatar.bottom);
      final isLtr = direction == TextDirection.ltr;
      expect(
        isLtr ? dot.right : dot.left,
        isLtr ? avatar.right : avatar.left,
      );
      expect(find.bySemanticsLabel(RegExp('Away')), findsOneWidget);
    });
  }

  testWidgets('the presence dot has a style and words of its own', (
    tester,
  ) async {
    const gap = Color(0xFF123456);
    await tester.pumpWidget(
      themed(
        const RefractionAvatar(
          fallbackText: 'Ada Bell',
          presence: RefractionPresenceStatus.online,
          presenceLabel: 'Erreichbar',
          style: RefractionAvatarStyle(
            presenceSize: 14,
            presenceGapColor: gap,
            presenceGapWidth: 3,
          ),
        ),
      ),
    );
    final dot = find.byType(RefractionPresenceIndicator);
    expect(tester.getSize(dot), const Size(14, 14));
    expect(find.bySemanticsLabel(RegExp('Erreichbar')), findsOneWidget);
    final around = tester.widget<DecoratedBox>(
      find.ancestor(of: dot, matching: find.byType(DecoratedBox)).first,
    );
    final shadow = (around.decoration as BoxDecoration).boxShadow!.single;
    expect(shadow.color, gap);
    expect(shadow.spreadRadius, 3);
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const brand = Color(0xFF445566);
    final theme = RefractionThemeData.minimalLight().copyWith(
      componentStyles: const [
        RefractionAvatarStyle(
          background: brand,
          borderRadius: BorderRadius.zero,
          size: 50,
        ),
      ],
    );
    await tester.pumpWidget(
      themed(const RefractionAvatar(fallbackText: 'JD'), theme: theme),
    );
    expect(box(tester).color, brand);
    expect(box(tester).borderRadius, BorderRadius.zero);
    expect(tester.getSize(find.byType(RefractionAvatar)), const Size(50, 50));

    await tester.pumpWidget(
      themed(
        const RefractionAvatar(
          fallbackText: 'JD',
          size: 60,
          radius: 7,
          style: RefractionAvatarStyle(background: own, size: 70),
        ),
        theme: theme,
      ),
    );
    expect(box(tester).color, own);
    expect(box(tester).borderRadius, BorderRadius.circular(7));
    expect(tester.getSize(find.byType(RefractionAvatar)), const Size(60, 60));
  });
}
