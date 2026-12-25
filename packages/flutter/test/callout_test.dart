import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

void main() {
  Widget buildApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.light(),
        child: Scaffold(body: child),
      ),
    );
  }

  /// The icon tint inside a [RefractionCallout] is the variant's foreground
  /// color, so sampling the IconTheme proves which token the variant read.
  IconThemeData iconThemeOf(WidgetTester tester) {
    return tester
        .widget<IconTheme>(
          find.descendant(
            of: find.byType(RefractionCallout),
            matching: find.byType(IconTheme),
          ),
        )
        .data;
  }

  group('RefractionCallout', () {
    testWidgets('renders title, description, and default standard icon', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionCallout(
            title: 'Tip',
            description: 'You can drag files into the editor.',
          ),
        ),
      );

      expect(find.text('Tip'), findsOneWidget);
      expect(find.text('You can drag files into the editor.'), findsOneWidget);
      expect(find.byIcon(Icons.lightbulb_outline), findsOneWidget);
    });

    testWidgets('status variants route through the theme color tokens', (
      WidgetTester tester,
    ) async {
      final colors = RefractionThemeData.light().colors;
      final cases = <(RefractionCalloutVariant, IconData, Color)>[
        (
          RefractionCalloutVariant.success,
          Icons.check_circle_outline,
          colors.successText,
        ),
        (
          RefractionCalloutVariant.warning,
          Icons.warning_amber_rounded,
          colors.warningText,
        ),
        (RefractionCalloutVariant.info, Icons.info_outline, colors.infoText),
        (
          RefractionCalloutVariant.error,
          Icons.cancel_outlined,
          colors.destructiveText,
        ),
      ];

      for (final (variant, icon, expectedColor) in cases) {
        await tester.pumpWidget(
          buildApp(RefractionCallout(description: 'msg', variant: variant)),
        );

        expect(find.byIcon(icon), findsOneWidget);
        expect(iconThemeOf(tester).color, expectedColor);
      }
      expect({for (final (_, icon, _) in cases) icon}, hasLength(cases.length));
    });

    testWidgets('its icon can be replaced or left out', (tester) async {
      Widget draw({Widget? icon, bool showIcon = true}) => buildApp(
        RefractionCallout(
          description: 'msg',
          variant: RefractionCalloutVariant.warning,
          icon: icon,
          showIcon: showIcon,
        ),
      );
      await tester.pumpWidget(draw(icon: const Icon(Icons.star)));
      expect(find.byIcon(Icons.star), findsOneWidget);
      expect(find.byType(Icon), findsOneWidget);

      await tester.pumpWidget(draw(showIcon: false));
      expect(find.byType(Icon), findsNothing);
    });

    testWidgets('has room for a button at its end', (tester) async {
      var presses = 0;
      await tester.pumpWidget(
        buildApp(
          RefractionCallout(
            description: 'Your trial ends in three days.',
            action: RefractionButton(
              onPressed: () => presses++,
              child: const Text('Choose a plan'),
            ),
          ),
        ),
      );
      final text = find.text('Your trial ends in three days.');
      final button = find.byType(RefractionButton);
      expect(
        tester.getTopLeft(button).dx,
        greaterThan(tester.getTopRight(text).dx),
      );
      await tester.tap(button);
      expect(presses, 1);
    });
  });

  BoxDecoration boxOf(WidgetTester tester) =>
      tester
              .widget<Container>(
                find
                    .descendant(
                      of: find.byType(RefractionCallout),
                      matching: find.byType(Container),
                    )
                    .first,
              )
              .decoration!
          as BoxDecoration;

  testWidgets('the icon is in the middle of the first line, at any text size', (
    tester,
  ) async {
    for (final scale in [1.0, 2.0]) {
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: buildApp(
            const RefractionCallout(
              icon: Icon(Icons.star, key: Key('icon')),
              title: 'One line',
              description: 'More below it',
            ),
          ),
        ),
      );
      expect(
        tester.getCenter(find.byKey(const Key('icon'))).dy,
        closeTo(tester.getCenter(find.text('One line')).dy, 0.51),
      );
    }
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    final data = RefractionThemeData.light().copyWith(
      componentStyles: const [
        RefractionCalloutStyle(
          background: themed,
          borderRadius: BorderRadius.zero,
          borderWidth: 0,
          variants: {
            RefractionCalloutVariant.success: RefractionCalloutStyle(
              foreground: themed,
            ),
          },
        ),
      ],
    );
    Widget draw(
      RefractionCalloutVariant variant, [
      RefractionCalloutStyle? style,
    ]) => MaterialApp(
      home: RefractionTheme(
        data: data,
        child: RefractionCallout(
          title: 'Title',
          description: 'Text',
          variant: variant,
          style: style,
        ),
      ),
    );
    Color? titleColor() => tester.widget<Text>(find.text('Title')).style!.color;

    await tester.pumpWidget(draw(RefractionCalloutVariant.success));
    expect(boxOf(tester).color, themed);
    expect(boxOf(tester).borderRadius, BorderRadius.zero);
    expect(boxOf(tester).border, isNull);
    expect(titleColor(), themed);

    await tester.pumpWidget(draw(RefractionCalloutVariant.warning));
    expect(titleColor(), data.colors.warningText);

    await tester.pumpWidget(
      draw(
        RefractionCalloutVariant.success,
        const RefractionCalloutStyle(background: own),
      ),
    );
    expect(boxOf(tester).color, own);
    expect(boxOf(tester).borderRadius, BorderRadius.zero);
    expect(titleColor(), themed);
  });

  expectReadableInEveryTheme(
    'every callout',
    () => Column(
      spacing: 8,
      children: [
        for (final variant in RefractionCalloutVariant.values)
          RefractionCallout(
            title: 'Something about ${variant.name}',
            description: 'What it means, and what can be done about it.',
            variant: variant,
            action: RefractionButton(
              variant: RefractionButtonVariant.outline,
              onPressed: () {},
              child: const Text('Do it'),
            ),
          ),
      ],
    ),
  );
}
