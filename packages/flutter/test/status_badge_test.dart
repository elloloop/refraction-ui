import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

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
}
