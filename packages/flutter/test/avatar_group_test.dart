import 'package:flutter/material.dart';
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
          RefractionAvatarGroup(avatars: _people, size: size),
        const RefractionAvatarGroup(avatars: _people, max: 5),
      ],
    ),
  );

  for (final direction in TextDirection.values) {
    testWidgets('is a row of even circles, ${direction.name}', (tester) async {
      await tester.pumpWidget(
        themed(
          const RefractionAvatarGroup(avatars: _people, size: 60),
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
            moreOrLessEquals(51.0 * forward),
          );
        }
      }
      // The group is as wide as what it draws.
      expect(
        tester.getSize(find.byType(RefractionAvatarGroup)),
        const Size(213, 60),
      );
    });
  }

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const brand = Color(0xFF445566);
    final theme = RefractionThemeData.minimalLight().copyWith(
      componentStyles: const [
        RefractionAvatarGroupStyle(
          gapColor: brand,
          gapWidth: 4,
          overlap: 5,
          overflow: RefractionAvatarStyle(background: brand),
        ),
        RefractionAvatarStyle(size: 30, borderRadius: BorderRadius.zero),
      ],
    );
    await tester.pumpWidget(
      themed(const RefractionAvatarGroup(avatars: _people), theme: theme),
    );
    expect(gap(tester).color, brand);
    expect(gap(tester).spreadRadius, 4);
    expect(circles(tester)[1].left - circles(tester)[0].left, 25);
    final overflow =
        tester.widget<Container>(frames.last).decoration! as BoxDecoration;
    expect(overflow.color, brand);
    expect(overflow.borderRadius, BorderRadius.zero);

    await tester.pumpWidget(
      themed(
        const RefractionAvatarGroup(
          avatars: _people,
          size: 40,
          overlapSpacing: 12,
          style: RefractionAvatarGroupStyle(gapColor: own, overlap: 2),
        ),
        theme: theme,
      ),
    );
    expect(gap(tester).color, own);
    expect(gap(tester).spreadRadius, 4);
    expect(circles(tester)[1].left - circles(tester)[0].left, 28);
  });
}
