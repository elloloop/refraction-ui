import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  final theme = RefractionThemeData.minimalLight();

  Widget app(Widget child, {double? width}) => MaterialApp(
    home: RefractionTheme(
      data: theme,
      child: Center(
        child: SizedBox(width: width, child: child),
      ),
    ),
  );

  RefractionLiveDot dot(WidgetTester tester) =>
      tester.widget(find.byType(RefractionLiveDot));

  testWidgets('shows only its label by default, on an outline', (tester) async {
    await tester.pumpWidget(app(const RefractionStatusBadge(label: 'Off')));
    expect(find.text('Off'), findsOneWidget);
    expect(find.byType(RefractionLiveDot), findsNothing);
    expect(
      tester.widget<RefractionBadge>(find.byType(RefractionBadge)).variant,
      RefractionBadgeVariant.outline,
    );
  });

  testWidgets('shows a still dot in its colour', (tester) async {
    await tester.pumpWidget(
      app(
        RefractionStatusBadge(label: 'Allowed', dotColor: theme.colors.success),
      ),
    );
    expect(dot(tester).live, isFalse);
    expect(dot(tester).color, theme.colors.success);
  });

  testWidgets('a destructive dot has the colour of destructive words', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        RefractionStatusBadge(
          label: 'Failed',
          dotColor: theme.colors.destructive,
        ),
      ),
    );
    expect(dot(tester).color, theme.colors.destructiveText);
  });

  testWidgets('breathes while pulsing, also in place of an icon', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const RefractionStatusBadge(
          label: 'Checking…',
          pulsing: true,
          icon: Icon(Icons.check),
        ),
      ),
    );
    expect(find.byIcon(Icons.check), findsNothing);
    expect(dot(tester).live, isTrue);
    expect(dot(tester).color, theme.colors.pending);

    await tester.pumpWidget(
      app(
        RefractionStatusBadge(
          label: 'Checking…',
          pulsing: true,
          dotColor: theme.colors.info,
        ),
      ),
    );
    expect(dot(tester).color, theme.colors.info);
  });

  testWidgets('a pulsing dot on a coloured fill has the label colour', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const RefractionStatusBadge(
          label: 'Checking…',
          variant: RefractionBadgeVariant.destructive,
          pulsing: true,
        ),
      ),
    );
    expect(dot(tester).color, theme.colors.destructiveForeground);
  });

  testWidgets('draws an icon in the label colour, in place of a still dot', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        RefractionStatusBadge(
          label: 'Blocked',
          variant: RefractionBadgeVariant.destructive,
          icon: const Icon(Icons.block),
          dotColor: theme.colors.info,
        ),
      ),
    );
    expect(find.byType(RefractionLiveDot), findsNothing);
    final icon = IconTheme.of(tester.element(find.byIcon(Icons.block)));
    expect(icon.color, theme.colors.destructiveForeground);
    expect(icon.size, 12);
  });

  testWidgets('a mark lies a little nearer to the end than a label does', (
    tester,
  ) async {
    Future<(double, double)> room(
      Widget child, {
      TextDirection direction = TextDirection.ltr,
    }) async {
      await tester.pumpWidget(themed(child, direction: direction));
      final badge = tester.getRect(find.byType(RefractionBadge));
      final row = tester.getRect(
        find.descendant(
          of: find.byType(RefractionBadge),
          matching: find.byType(Row),
        ),
      );
      return (row.left - badge.left, badge.right - row.right);
    }

    final dot = RefractionStatusBadge(
      label: 'On',
      dotColor: theme.colors.success,
    );
    expect(await room(const RefractionStatusBadge(label: 'On')), (10, 10));
    expect(await room(dot), (8, 10));
    expect(await room(dot, direction: TextDirection.rtl), (10, 8));

    // Also beside a padding of the badge's own.
    const style = RefractionStatusBadgeStyle(
      paddingStart: 3,
      badge: RefractionBadgeStyle(padding: EdgeInsets.all(20)),
    );
    expect(
      await room(
        RefractionStatusBadge(
          label: 'On',
          dotColor: theme.colors.success,
          style: style,
        ),
      ),
      (4, 21),
    );
  });

  testWidgets('leaves out the spaces around its label', (tester) async {
    await tester.pumpWidget(app(const RefractionStatusBadge(label: ' Off ')));
    expect(find.text('Off'), findsOneWidget);
  });

  testWidgets('cuts a long label short instead of overflowing', (tester) async {
    await tester.pumpWidget(
      app(
        const RefractionStatusBadge(
          label: 'Waiting for the administrator to allow it',
          pulsing: true,
        ),
        width: 120,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(RefractionBadge)).width, 120);
  });

  testWidgets('its text is in the font of the theme', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight().copyWith(
            fontFamily: 'Example Sans',
          ),
          child: const Center(child: RefractionStatusBadge(label: 'Online')),
        ),
      ),
    );
    final style = DefaultTextStyle.of(
      tester.element(find.text('Online')),
    ).style;
    expect(style.fontFamily, 'Example Sans');
    expect(style.fontSize, 12);
  });

  expectReadableInEveryTheme(
    'every status badge',
    () => Wrap(
      spacing: 8,
      children: [
        for (final variant in RefractionBadgeVariant.values) ...[
          RefractionStatusBadge(label: 'Off', variant: variant),
          RefractionStatusBadge(
            label: 'Allowed',
            variant: variant,
            icon: const Icon(Icons.check),
          ),
          RefractionStatusBadge(
            label: 'Checking…',
            variant: variant,
            pulsing: true,
          ),
        ],
      ],
    ),
  );

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    final brand = RefractionThemeData.minimalLight().copyWith(
      componentStyles: const [
        RefractionStatusBadgeStyle(gap: 9, iconSize: 15, dotSize: 5),
        RefractionBadgeStyle(padding: EdgeInsets.all(20)),
      ],
    );
    Future<void> pump(RefractionStatusBadgeStyle? style, {Widget? icon}) =>
        tester.pumpWidget(
          themed(
            RefractionStatusBadge(
              label: 'On',
              dotColor: brand.colors.success,
              icon: icon,
              style: style,
            ),
            theme: brand,
          ),
        );
    double gap(Finder mark) =>
        tester.getRect(find.text('On')).left - tester.getRect(mark).right;

    await pump(null);
    expect(dot(tester).size, 5);
    expect(gap(find.byType(RefractionLiveDot)), 9);
    // The padding of the theme's badges holds here too.
    expect(
      tester.getRect(find.byType(RefractionLiveDot)).left -
          tester.getRect(find.byType(RefractionBadge)).left,
      21,
    );

    await pump(const RefractionStatusBadgeStyle(gap: 3));
    expect(dot(tester).size, 5);
    expect(gap(find.byType(RefractionLiveDot)), 3);

    await pump(null, icon: const Icon(Icons.check));
    expect(tester.getSize(find.byIcon(Icons.check)), const Size(15, 15));
  });
}
