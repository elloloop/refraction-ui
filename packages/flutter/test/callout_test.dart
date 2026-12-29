import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

import 'line_icon_find.dart';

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
    testWidgets('renders title and description, and no icon without a status', (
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
      expect(find.byType(Icon), findsNothing);
    });

    testWidgets('status variants route through the theme color tokens', (
      WidgetTester tester,
    ) async {
      final colors = RefractionThemeData.light().colors;
      final cases = <(RefractionCalloutVariant, RefractionIconShape, Color)>[
        (
          RefractionCalloutVariant.success,
          RefractionIcons.successCircle,
          colors.successText,
        ),
        (
          RefractionCalloutVariant.warning,
          RefractionIcons.warningTriangle,
          colors.warningText,
        ),
        (
          RefractionCalloutVariant.info,
          RefractionIcons.infoCircle,
          colors.infoText,
        ),
        (
          RefractionCalloutVariant.destructive,
          RefractionIcons.errorCircle,
          colors.destructiveText,
        ),
      ];

      for (final (variant, icon, expectedColor) in cases) {
        await tester.pumpWidget(
          buildApp(RefractionCallout(description: 'msg', variant: variant)),
        );

        expect(findLineIcon(icon), findsOneWidget);
        expect(iconThemeOf(tester).color, expectedColor);
        expect(iconThemeOf(tester).size, 18);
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

  testWidgets('its action goes below the text where both do not fit', (
    tester,
  ) async {
    Future<(Rect, Rect)> draw(double width, TextDirection direction) async {
      await tester.pumpWidget(
        themed(
          RefractionCallout(
            title: 'Your trial ends in three days',
            description: 'Choose a plan to keep your projects.',
            variant: RefractionCalloutVariant.warning,
            action: const SizedBox(key: Key('action'), width: 120, height: 32),
          ),
          direction: direction,
          width: width,
        ),
      );
      return (
        tester.getRect(find.byType(RefractionCallout)),
        tester.getRect(find.byKey(const Key('action'))),
      );
    }

    for (final direction in TextDirection.values) {
      final rtl = direction == TextDirection.rtl;
      var (box, action) = await draw(500, direction);
      expect(action.center.dy, moreOrLessEquals(box.center.dy));

      (box, action) = await draw(300, direction);
      final text = tester.getRect(
        find.text('Choose a plan to keep your projects.'),
      );
      expect(action.top, moreOrLessEquals(text.bottom + 12));
      expect(
        rtl ? action.left - box.left : box.right - action.right,
        moreOrLessEquals(17),
      );
    }
  });

  testWidgets('holds a widget in the place of its description', (tester) async {
    await tester.pumpWidget(
      buildApp(
        const RefractionCallout(title: 'Title', child: Text('With a link')),
      ),
    );
    final style = DefaultTextStyle.of(
      tester.element(find.text('With a link')),
    ).style;
    final data = RefractionThemeData.light();
    expect(style.fontSize, data.resolvedTypography.body.fontSize);
    expect(style.color, data.colors.foreground);
  });

  test('needs something to say, once', () {
    expect(() => RefractionCallout(icon: Text('!')), throwsAssertionError);
    expect(
      () => RefractionCallout(description: 'Text', child: Text('Text')),
      throwsAssertionError,
    );
  });

  testWidgets('its title is a heading before the text', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      buildApp(
        const RefractionCallout(
          title: 'Title',
          description: 'Text',
          headingLevel: 2,
        ),
      ),
    );
    final title = tester.getSemantics(find.text('Title'));
    expect(title.label, 'Title');
    expect(title.flagsCollection.isHeader, isTrue);
    expect(title.headingLevel, 2);
    expect(tester.getSemantics(find.text('Text')).label, 'Text');
    handle.dispose();
  });

  testWidgets('a destructive one is said when it appears, as one text', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    Future<bool> said(RefractionCalloutVariant variant, {bool? live}) async {
      await tester.pumpWidget(
        buildApp(
          RefractionCallout(
            title: 'Title',
            description: 'Text',
            variant: variant,
            liveRegion: live,
          ),
        ),
      );
      final node = tester.getSemantics(find.text('Title'));
      if (!node.flagsCollection.isLiveRegion) return false;
      expect(node.label, 'Title\nText');
      expect(node.flagsCollection.isHeader, isFalse);
      return true;
    }

    for (final variant in RefractionCalloutVariant.values) {
      expect(
        await said(variant),
        variant == RefractionCalloutVariant.destructive,
      );
    }
    expect(await said(RefractionCalloutVariant.success, live: true), isTrue);
    expect(
      await said(RefractionCalloutVariant.destructive, live: false),
      isFalse,
    );
    handle.dispose();
  });

  test('error is the old name of destructive', () {
    expect(
      // ignore: deprecated_member_use_from_same_package
      RefractionCalloutVariant.error,
      RefractionCalloutVariant.destructive,
    );
  });

  testWidgets('its style sets the room under the title', (tester) async {
    for (final (gap, expected) in [(null, 2.0), (10.0, 10.0)]) {
      await tester.pumpWidget(
        buildApp(
          RefractionCallout(
            title: 'Title',
            description: 'Text',
            style: RefractionCalloutStyle(titleGap: gap),
          ),
        ),
      );
      expect(
        tester.getTopLeft(find.text('Text')).dy -
            tester.getBottomLeft(find.text('Title')).dy,
        moreOrLessEquals(expected),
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

  group('as the web draws it', () {
    Widget host(Widget child, {TextDirection direction = TextDirection.ltr}) =>
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: Directionality(
              textDirection: direction,
              child: Scaffold(body: child),
            ),
          ),
        );

    Color? colorOf(WidgetTester tester, String words) =>
        DefaultTextStyle.of(tester.element(find.text(words))).style.color;

    testWidgets('a bare body has the colour of its status', (tester) async {
      await tester.pumpWidget(
        host(
          const RefractionCallout(
            variant: RefractionCalloutVariant.success,
            child: Text('Saved'),
          ),
        ),
      );
      expect(
        colorOf(tester, 'Saved'),
        RefractionThemeData.light().colors.successText,
      );
    });

    testWidgets('destructive is tinted with the shade that can be read', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const RefractionCallout(
            variant: RefractionCalloutVariant.destructive,
            title: 'Gone',
          ),
        ),
      );
      final box = tester.widget<Container>(
        find.descendant(
          of: find.byType(RefractionCallout),
          matching: find.byType(Container),
        ),
      );
      expect(
        (box.decoration! as BoxDecoration).color,
        RefractionThemeData.light().colors.destructiveText.withValues(
          alpha: 0.08,
        ),
      );
    });
  });
}
