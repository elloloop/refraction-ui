import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

const _people = [
  RefractionAvatar(fallbackText: 'Ada'),
  RefractionAvatar(fallbackText: 'Grace'),
  RefractionAvatar(fallbackText: 'Alan'),
  RefractionAvatar(fallbackText: 'Edsger'),
  RefractionAvatar(fallbackText: 'Barbara'),
];

void main() {
  final frames = find.descendant(
    of: find.byType(RefractionAvatarGroup),
    matching: find.byWidgetPredicate(
      (widget) => widget is Container && widget.foregroundDecoration != null,
    ),
  );
  List<Rect> circles(WidgetTester tester) => [
    for (var i = 0; i < frames.evaluate().length; i++)
      tester.getRect(frames.at(i)),
  ];
  BoxShadow gap(WidgetTester tester) =>
      (tester
                  .widget<DecoratedBox>(
                    find
                        .ancestor(
                          of: frames.last,
                          matching: find.byType(DecoratedBox),
                        )
                        .first,
                  )
                  .decoration
              as BoxDecoration)
          .boxShadow!
          .single;

  expectReadableInEveryTheme(
    'every group',
    () => Column(
      children: [
        for (final size in [24.0, 40.0, 64.0])
          RefractionAvatarGroup(avatars: _people, size: size, max: 3),
        const RefractionAvatarGroup(avatars: _people, max: 5),
      ],
    ),
  );

  for (final direction in TextDirection.values) {
    testWidgets('is a row of even circles, ${direction.name}', (tester) async {
      await tester.pumpWidget(
        themed(
          const RefractionAvatarGroup(avatars: _people, size: 60, max: 3),
          direction: direction,
        ),
      );
      final all = circles(tester);
      expect(all, hasLength(4));
      final forward = direction == TextDirection.ltr ? 1 : -1;
      for (final (index, circle) in all.indexed) {
        expect(circle.size, const Size(60, 60));
        if (index > 0) {
          expect(
            circle.left - all[index - 1].left,
            moreOrLessEquals(49.0 * forward),
          );
        }
      }
      // The group is as wide as what it draws.
      expect(
        tester.getSize(find.byType(RefractionAvatarGroup)),
        const Size(207, 60),
      );
    });
  }

  testWidgets('has the sizes of an avatar and overlaps more as it grows', (
    tester,
  ) async {
    for (final (name, overlap) in [
      (RefractionAvatarSize.xs, 2.0),
      (RefractionAvatarSize.sm, 4.0),
      (RefractionAvatarSize.md, 6.0),
      (RefractionAvatarSize.lg, 8.0),
      (RefractionAvatarSize.xl, 12.0),
    ]) {
      await tester.pumpWidget(
        themed(RefractionAvatarGroup(avatars: _people, max: 3, sizeName: name)),
      );
      final all = circles(tester);
      expect(all.first.width, name.pixels);
      expect(all[1].left - all[0].left, name.pixels - overlap);
    }
    await tester.pumpWidget(
      themed(
        const RefractionAvatarGroup(
          avatars: _people,
          max: 3,
          sizeName: RefractionAvatarSize.xl,
          style: RefractionAvatarGroupStyle(
            overlap: 3,
            sizes: {
              RefractionAvatarSize.xl: RefractionAvatarGroupStyle(overlap: 20),
            },
          ),
        ),
      ),
    );
    expect(circles(tester)[1].left - circles(tester)[0].left, 44);
  });

  for (final direction in TextDirection.values) {
    testWidgets('shows who is there above the next avatar, ${direction.name}', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(
          const RefractionAvatarGroup(
            avatars: [
              RefractionAvatar(
                fallbackText: 'Ada',
                presence: RefractionPresenceStatus.online,
              ),
              RefractionAvatar(
                fallbackText: 'Grace',
                presence: RefractionPresenceStatus.busy,
              ),
              RefractionAvatar(fallbackText: 'Alan'),
            ],
          ),
          direction: direction,
        ),
      );
      final colors = RefractionThemeData.minimalLight().colors;
      final isLtr = direction == TextDirection.ltr;
      for (final (index, color) in [
        colors.success,
        colors.destructiveText,
      ].indexed) {
        final dot = tester.getRect(
          find.byWidgetPredicate(
            (widget) =>
                widget is Container &&
                (widget.decoration as BoxDecoration?)?.color == color,
          ),
        );
        final circle = circles(tester)[index];
        expect(dot.size, const Size(10, 10));
        expect(dot.bottom, circle.bottom);
        expect(
          isLtr ? dot.right : dot.left,
          moreOrLessEquals(isLtr ? circle.right : circle.left),
        );
      }
    });
  }

  testWidgets('tells a screen reader who is there and how many more', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(
        const RefractionAvatarGroup(
          max: 2,
          avatars: [
            RefractionAvatar(
              fallbackText: 'Ada Bell',
              presence: RefractionPresenceStatus.away,
            ),
            RefractionAvatar(fallbackText: 'GH', semanticLabel: 'Grace Hopper'),
            RefractionAvatar(fallbackText: 'Alan'),
          ],
        ),
      ),
    );
    for (final label in [
      '3 users',
      'Ada Bell (Away)',
      'Grace Hopper',
      '1 more user',
    ]) {
      expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
    }
    expect(find.bySemanticsLabel('AB'), findsNothing);

    await tester.pumpWidget(
      themed(
        const RefractionAvatarGroup(
          avatars: _people,
          max: 3,
          semanticLabel: 'Guests',
          overflowLabel: 'and two others',
        ),
      ),
    );
    expect(find.bySemanticsLabel('Guests'), findsOneWidget);
    expect(find.bySemanticsLabel('and two others'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('the count can be a button', (tester) async {
    final semantics = tester.ensureSemantics();
    BuildContext? trigger;
    const fill = Color(0xFF112233);
    await tester.pumpWidget(
      themed(
        RefractionAvatarGroup(
          avatars: _people,
          max: 3,
          onOverflowPressed: (context) => trigger = context,
          style: const RefractionAvatarGroupStyle(
            overflowHoverBackground: fill,
          ),
        ),
      ),
    );
    final button = find.bySemanticsLabel('2 more users');
    expect(
      tester.getSemantics(button),
      isSemantics(isButton: true, hasTapAction: true),
    );
    await tester.tap(find.text('+2'));
    expect(
      (trigger!.findRenderObject()! as RenderBox).size,
      const Size(40, 40),
    );

    trigger = null;
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(trigger, isNotNull);

    await hover(tester, find.text('+2'));
    expect(
      tester
          .widget<ColoredBox>(
            find.descendant(of: frames.last, matching: find.byType(ColoredBox)),
          )
          .color,
      fill,
    );
    semantics.dispose();
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const brand = Color(0xFF445566);
    final theme = RefractionThemeData.minimalLight().copyWith(
      componentStyles: const [
        RefractionAvatarGroupStyle(
          borderColor: brand,
          borderWidth: 4,
          overlap: 5,
          overflow: RefractionAvatarStyle(background: brand),
        ),
        RefractionAvatarStyle(size: 30, borderRadius: BorderRadius.zero),
      ],
    );
    await tester.pumpWidget(
      themed(
        const RefractionAvatarGroup(avatars: _people, max: 3),
        theme: theme,
      ),
    );
    expect(gap(tester).color, brand);
    expect(gap(tester).spreadRadius, 4);
    expect(circles(tester)[1].left - circles(tester)[0].left, 25);
    final overflow =
        tester.widget<Container>(frames.last).decoration! as BoxDecoration;
    expect(
      tester
          .widget<ColoredBox>(
            find.descendant(of: frames.last, matching: find.byType(ColoredBox)),
          )
          .color,
      brand,
    );
    expect(overflow.borderRadius, BorderRadius.zero);

    await tester.pumpWidget(
      themed(
        const RefractionAvatarGroup(
          avatars: _people,
          max: 3,
          size: 40,
          overlapSpacing: 12,
          style: RefractionAvatarGroupStyle(borderColor: own, overlap: 2),
        ),
        theme: theme,
      ),
    );
    expect(gap(tester).color, own);
    expect(gap(tester).spreadRadius, 4);
    expect(circles(tester)[1].left - circles(tester)[0].left, 28);
  });

  test('the gap is the old name of the outline', () {
    const color = Color(0xFF123456);
    const old = RefractionAvatarGroupStyle(
      // ignore: deprecated_member_use_from_same_package
      gapColor: color,
      // ignore: deprecated_member_use_from_same_package
      gapWidth: 3,
    );
    expect(old.borderColor, color);
    expect(old.borderWidth, 3);
  });

  testWidgets('shows everybody when no most is given, or one below 1', (
    tester,
  ) async {
    for (final group in const [
      RefractionAvatarGroup(avatars: _people),
      RefractionAvatarGroup(avatars: _people, max: -1),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: Scaffold(body: group),
          ),
        ),
      );
      expect(frames, findsNWidgets(_people.length));
    }
  });

  testWidgets('the count is set in figures of one width', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.light(),
          child: const Scaffold(
            body: RefractionAvatarGroup(avatars: _people, max: 3),
          ),
        ),
      ),
    );
    expect(
      tester.widget<Text>(find.text('+2')).style?.fontFeatures,
      contains(const FontFeature.tabularFigures()),
    );
  });
}
