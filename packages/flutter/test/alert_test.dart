import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  Widget buildApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.light(),
        child: Scaffold(body: child),
      ),
    );
  }

  group('RefractionAlert', () {
    testWidgets('renders title and description', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionAlert(
            title: 'Could not save changes',
            description: 'Check your connection and retry.',
          ),
        ),
      );

      expect(find.text('Could not save changes'), findsOneWidget);
      expect(find.text('Check your connection and retry.'), findsOneWidget);
    });

    testWidgets('tints title with the destructive token for destructive '
        'variant', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionAlert(
            title: 'Delete failed',
            variant: RefractionAlertVariant.destructive,
          ),
        ),
      );

      final title = tester.widget<Text>(find.text('Delete failed'));
      expect(
        title.style!.color,
        RefractionThemeData.light().colors.destructiveText,
      );
    });

    testWidgets('renders icon and tappable action slot', (
      WidgetTester tester,
    ) async {
      var retries = 0;
      await tester.pumpWidget(
        buildApp(
          RefractionAlert(
            icon: const Icon(Icons.error_outline),
            title: 'Sync paused',
            action: GestureDetector(
              onTap: () => retries++,
              child: const Text('Retry'),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      await tester.tap(find.text('Retry'));
      expect(retries, 1);
    });
  });

  BoxDecoration boxOf(WidgetTester tester) =>
      tester
              .widget<Container>(
                find
                    .descendant(
                      of: find.byType(RefractionAlert),
                      matching: find.byType(Container),
                    )
                    .first,
              )
              .decoration!
          as BoxDecoration;

  testWidgets('warning and success have their own colors', (tester) async {
    final colors = RefractionThemeData.light().colors;
    for (final (variant, color) in [
      (RefractionAlertVariant.warning, colors.warningText),
      (RefractionAlertVariant.success, colors.successText),
      (RefractionAlertVariant.info, colors.infoText),
    ]) {
      await tester.pumpWidget(
        buildApp(RefractionAlert(title: 'Title', variant: variant)),
      );
      expect(tester.widget<Text>(find.text('Title')).style!.color, color);
    }
  });

  testWidgets('each status has an icon of its own, and a plain notice none', (
    tester,
  ) async {
    Future<RefractionIconShape?> iconOf(RefractionAlertVariant variant) async {
      await tester.pumpWidget(
        buildApp(RefractionAlert(title: 'Title', variant: variant)),
      );
      final icon = find.byType(RefractionIcon);
      return icon.evaluate().isEmpty
          ? null
          : tester.widget<RefractionIcon>(icon).shape;
    }

    expect(await iconOf(RefractionAlertVariant.standard), isNull);
    expect(
      await iconOf(RefractionAlertVariant.destructive),
      RefractionIcons.errorCircle,
    );
    expect(
      await iconOf(RefractionAlertVariant.warning),
      RefractionIcons.warningTriangle,
    );
    expect(
      await iconOf(RefractionAlertVariant.success),
      RefractionIcons.successCircle,
    );
    expect(
      await iconOf(RefractionAlertVariant.info),
      RefractionIcons.infoCircle,
    );
  });

  testWidgets('its action goes below the text where both do not fit', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        const RefractionAlert(
          title: 'Could not save the changes',
          action: SizedBox(key: Key('action'), width: 120, height: 32),
        ),
        width: 240,
      ),
    );
    expect(
      tester.getTopLeft(find.byKey(const Key('action'))).dy,
      moreOrLessEquals(
        tester.getBottomLeft(find.text('Could not save the changes')).dy + 12,
      ),
    );
  });

  testWidgets('holds a widget in the place of its description', (tester) async {
    await tester.pumpWidget(
      buildApp(
        const RefractionAlert(title: 'Title', child: Text('With a link')),
      ),
    );
    expect(
      DefaultTextStyle.of(tester.element(find.text('With a link'))).style.color,
      RefractionThemeData.light().colors.foreground,
    );
    expect(
      () => RefractionAlert(title: '', description: '', child: Text('')),
      throwsAssertionError,
    );
  });

  testWidgets('its icon can be replaced or left out', (tester) async {
    Widget draw({Widget? icon, bool showIcon = true}) => buildApp(
      RefractionAlert(
        title: 'Title',
        variant: RefractionAlertVariant.warning,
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

  testWidgets('is said by a screen reader when it appears', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(buildApp(const RefractionAlert(title: 'Offline')));
    expect(
      tester.getSemantics(find.text('Offline')).flagsCollection.isLiveRegion,
      isTrue,
    );
    handle.dispose();
  });

  testWidgets('the icon is in the middle of the first line, at any text size', (
    tester,
  ) async {
    for (final scale in [1.0, 2.0]) {
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: buildApp(
            const RefractionAlert(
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
        RefractionAlertStyle(
          background: themed,
          borderRadius: BorderRadius.zero,
          borderWidth: 0,
          variants: {
            RefractionAlertVariant.success: RefractionAlertStyle(
              foreground: themed,
            ),
          },
        ),
      ],
    );
    Widget draw(
      RefractionAlertVariant variant, [
      RefractionAlertStyle? style,
    ]) => MaterialApp(
      home: RefractionTheme(
        data: data,
        child: RefractionAlert(
          title: 'Title',
          description: 'Text',
          variant: variant,
          style: style,
        ),
      ),
    );
    Color? titleColor() => tester.widget<Text>(find.text('Title')).style!.color;

    await tester.pumpWidget(draw(RefractionAlertVariant.success));
    expect(boxOf(tester).color, themed);
    expect(boxOf(tester).borderRadius, BorderRadius.zero);
    expect(boxOf(tester).border, isNull);
    expect(titleColor(), themed);

    await tester.pumpWidget(draw(RefractionAlertVariant.warning));
    expect(titleColor(), data.colors.warningText);

    await tester.pumpWidget(
      draw(
        RefractionAlertVariant.success,
        const RefractionAlertStyle(background: own),
      ),
    );
    expect(boxOf(tester).color, own);
    expect(boxOf(tester).borderRadius, BorderRadius.zero);
    expect(titleColor(), themed);
  });

  expectReadableInEveryTheme(
    'every alert',
    () => Column(
      spacing: 8,
      children: [
        for (final variant in RefractionAlertVariant.values)
          RefractionAlert(
            icon: variant == RefractionAlertVariant.standard
                ? const Icon(Icons.info_outline)
                : null,
            action: IntrinsicWidth(
              child: RefractionButton(
                variant: RefractionButtonVariant.outline,
                size: RefractionButtonSize.sm,
                onPressed: () {},
                child: const Text('Retry'),
              ),
            ),
            title: 'Something about ${variant.name}',
            description: 'What it means, and what can be done about it.',
            variant: variant,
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

    testWidgets('can be a description alone', (tester) async {
      await tester.pumpWidget(
        host(const RefractionAlert(description: 'Saved just now')),
      );
      expect(find.text('Saved just now'), findsOneWidget);
    });

    testWidgets('takes the level of its title', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(const RefractionAlert(title: 'Offline', headingLevel: 2)),
      );
      expect(
        tester.getSemantics(find.text('Offline')).headingLevel,
        kIsWeb ? 2 : 0,
      );
      handle.dispose();
    });

    testWidgets('destructive is tinted with the shade that can be read', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const RefractionAlert(
            variant: RefractionAlertVariant.destructive,
            title: 'Gone',
          ),
        ),
      );
      final box = tester.widget<Container>(
        find.descendant(
          of: find.byType(RefractionAlert),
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
