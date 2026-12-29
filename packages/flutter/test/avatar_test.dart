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

  Color fill(WidgetTester tester) => tester
      .widget<ColoredBox>(
        find.descendant(
          of: find.byType(RefractionAvatar),
          matching: find.byType(ColoredBox),
        ),
      )
      .color;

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

  // Only the dot has a gap around it.
  final dots = find.byWidgetPredicate(
    (widget) =>
        widget is Container &&
        (widget.decoration as BoxDecoration?)?.boxShadow != null,
  );

  expectReadableInEveryTheme(
    'every avatar',
    () => Wrap(
      spacing: 8,
      children: [
        for (final size in [20.0, 24.0, 32.0, 40.0, 64.0])
          RefractionAvatar(fallbackText: 'WM', size: size),
        const RefractionAvatar(fallbackText: ''),
        const RefractionAvatar(fallbackText: 'AL', radius: 8),
        for (final name in RefractionAvatarSize.values)
          RefractionAvatar(
            fallbackText: 'WM',
            sizeName: name,
            shape: RefractionAvatarShape.square,
          ),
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
      final dot = tester.getRect(dots);
      expect(avatar.size, const Size(40, 40), reason: 'the dot takes no room');
      expect(dot.size, const Size(10, 10));
      expect(dot.bottom, avatar.bottom);
      final isLtr = direction == TextDirection.ltr;
      expect(isLtr ? dot.right : dot.left, isLtr ? avatar.right : avatar.left);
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
            presenceBorderColor: gap,
            presenceBorderWidth: 3,
            presenceRadius: BorderRadius.all(Radius.circular(3)),
          ),
        ),
      ),
    );
    expect(tester.getSize(dots), const Size(14, 14));
    expect(find.bySemanticsLabel(RegExp('Erreichbar')), findsOneWidget);
    final look = tester.widget<Container>(dots).decoration! as BoxDecoration;
    final shadow = look.boxShadow!.single;
    expect(shadow.color, gap);
    expect(shadow.spreadRadius, 3);
    expect(look.borderRadius, BorderRadius.circular(3));
  });

  testWidgets('has five sizes with a name', (tester) async {
    for (final (name, size, text) in [
      (RefractionAvatarSize.xs, 24.0, 10.0),
      (RefractionAvatarSize.sm, 32.0, 12.0),
      (RefractionAvatarSize.md, 40.0, 14.0),
      (RefractionAvatarSize.lg, 48.0, 16.0),
      (RefractionAvatarSize.xl, 64.0, 20.0),
    ]) {
      await tester.pumpWidget(
        themed(RefractionAvatar(fallbackText: 'Ada Bell', sizeName: name)),
      );
      expect(tester.getSize(find.byType(RefractionAvatar)), Size(size, size));
      expect(tester.widget<Text>(find.text('AB')).style!.fontSize, text);
    }
    // A number of pixels wins over the name.
    await tester.pumpWidget(
      themed(
        const RefractionAvatar(
          fallbackText: 'Ada Bell',
          size: 90,
          sizeName: RefractionAvatarSize.xs,
        ),
      ),
    );
    expect(tester.getSize(find.byType(RefractionAvatar)), const Size(90, 90));
  });

  testWidgets('a theme sets the look of single sizes', (tester) async {
    final theme = RefractionThemeData.minimalLight().copyWith(
      componentStyles: const [
        RefractionAvatarStyle(
          size: 44,
          sizes: {
            RefractionAvatarSize.xs: RefractionAvatarStyle(
              size: 20,
              presenceSize: 5,
              textStyle: TextStyle(fontSize: 9),
            ),
          },
        ),
      ],
    );
    Future<Size> sizeOf(RefractionAvatarSize? name) async {
      await tester.pumpWidget(
        themed(
          RefractionAvatar(
            fallbackText: 'Ada Bell',
            presence: RefractionPresenceStatus.online,
            sizeName: name,
          ),
          theme: theme,
        ),
      );
      return tester.getSize(find.byType(RefractionAvatar));
    }

    expect(await sizeOf(null), const Size(44, 44));
    expect(await sizeOf(RefractionAvatarSize.md), const Size(44, 44));
    // The plain size is not that of the other names.
    expect(await sizeOf(RefractionAvatarSize.xl), const Size(64, 64));
    expect(await sizeOf(RefractionAvatarSize.xs), const Size(20, 20));
    expect(tester.getSize(dots), const Size(5, 5));
    expect(tester.widget<Text>(find.text('AB')).style!.fontSize, 9);
  });

  testWidgets('a team is a square with rounded corners', (tester) async {
    Widget team([RefractionAvatarStyle? style]) => buildTestApp(
      RefractionAvatar(
        fallbackText: 'Design team',
        shape: RefractionAvatarShape.square,
        style: style,
      ),
    );
    await tester.pumpWidget(team());
    expect(
      box(tester).borderRadius,
      BorderRadius.circular(RefractionThemeData.minimalLight().radiusSm),
    );
    await tester.pumpWidget(
      team(
        const RefractionAvatarStyle(
          borderRadius: BorderRadius.zero,
          squareRadius: BorderRadius.all(Radius.circular(3)),
        ),
      ),
    );
    expect(box(tester).borderRadius, BorderRadius.circular(3));
  });

  testWidgets('its presence joins the name that you give it', (tester) async {
    final semantics = tester.ensureSemantics();
    Widget avatar(RefractionPresenceStatus? presence) => themed(
      RefractionAvatar(
        fallbackText: 'Ada Bell',
        semanticLabel: 'Ada Bell',
        presence: presence,
      ),
    );
    await tester.pumpWidget(avatar(RefractionPresenceStatus.away));
    expect(find.bySemanticsLabel('Ada Bell (Away)'), findsOneWidget);
    expect(find.bySemanticsLabel('AB'), findsNothing);
    await tester.pumpWidget(avatar(null));
    expect(find.bySemanticsLabel('Ada Bell'), findsOneWidget);
    semantics.dispose();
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
    expect(fill(tester), brand);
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
    expect(fill(tester), own);
    expect(box(tester).borderRadius, BorderRadius.circular(7));
    expect(tester.getSize(find.byType(RefractionAvatar)), const Size(60, 60));
  });

  test('the gap of the dot is the old name of its outline', () {
    const color = Color(0xFF123456);
    const old = RefractionAvatarStyle(
      // ignore: deprecated_member_use_from_same_package
      presenceGapColor: color,
      // ignore: deprecated_member_use_from_same_package
      presenceGapWidth: 3,
    );
    expect(old.presenceBorderColor, color);
    expect(old.presenceBorderWidth, 3);
  });

  testWidgets('a photo lies on the page, not on the fill of the initials', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(const RefractionAvatar(fallbackText: 'JD')),
    );
    final frame = tester.widget<Container>(
      find.descendant(
        of: find.byType(RefractionAvatar),
        matching: find.byType(Container),
      ),
    );
    expect((frame.decoration! as BoxDecoration).color, isNull);
    // The fill goes with the initials.
    expect(
      find.ancestor(of: find.text('JD'), matching: find.byType(ColoredBox)),
      findsWidgets,
    );
  });
}
