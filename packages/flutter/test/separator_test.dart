import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  final lines = find.descendant(
    of: find.byType(RefractionSeparator),
    matching: find.byType(ColoredBox),
  );
  Color color(WidgetTester tester) =>
      tester.widget<ColoredBox>(lines.first).color;

  expectReadableInEveryTheme(
    'every separator',
    () => const Column(
      children: [
        RefractionSeparator(),
        RefractionSeparator(label: Text('or')),
        RefractionSeparator(tone: RefractionSeparatorTone.subtle),
        SizedBox(
          height: 24,
          child: RefractionSeparator(
            orientation: RefractionSeparatorOrientation.vertical,
          ),
        ),
      ],
    ),
  );

  testWidgets('fills the way it runs', (tester) async {
    await tester.pumpWidget(themed(const RefractionSeparator(), width: 200));
    expect(tester.getSize(lines), const Size(200, 1));
    await tester.pumpWidget(
      themed(
        const SizedBox(
          height: 40,
          child: RefractionSeparator(
            orientation: RefractionSeparatorOrientation.vertical,
          ),
        ),
      ),
    );
    expect(tester.getSize(lines), const Size(1, 40));
  });

  testWidgets('a label stands between two equal lines', (tester) async {
    await tester.pumpWidget(
      themed(const RefractionSeparator(label: Text('or')), width: 300),
    );
    expect(lines, findsNWidgets(2));
    expect(tester.getSize(lines.first), tester.getSize(lines.last));
    final label = tester.getRect(find.text('OR'));
    expect(tester.getRect(lines.first).right, lessThan(label.left));
    expect(tester.getRect(lines.last).left, greaterThan(label.right));
  });

  testWidgets('a long label goes on to a second line and leaves room for the '
      'lines', (tester) async {
    await tester.pumpWidget(
      themed(
        const RefractionSeparator(label: Text('or go on with your account')),
        width: 160,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(lines.first).width, greaterThanOrEqualTo(16));
    expect(tester.getSize(find.byType(Text)).height, greaterThan(24));
  });

  testWidgets('a label is in capitals, on lines of 16, and read as written', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(const RefractionSeparator(label: Text('Today')), width: 300),
    );
    expect(tester.getSize(find.text('TODAY')).height, 16);
    expect(find.bySemanticsLabel('Today'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a label has a height a row can ask for', (tester) async {
    await tester.pumpWidget(
      themed(
        const IntrinsicHeight(child: RefractionSeparator(label: Text('or'))),
        width: 300,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(RefractionSeparator)).width, 300);
  });

  testWidgets('a subtle line has the subtle border, or its own colour', (
    tester,
  ) async {
    const subtle = RefractionSeparator(tone: RefractionSeparatorTone.subtle);
    await tester.pumpWidget(themed(subtle));
    expect(
      color(tester),
      RefractionThemeData.minimalLight().colors.borderSubtle,
    );
    const own = Color(0xFF112233);
    await tester.pumpWidget(
      themed(
        subtle,
        theme: RefractionThemeData.minimalLight().copyWith(
          componentStyles: const [RefractionSeparatorStyle(subtleColor: own)],
        ),
      ),
    );
    expect(color(tester), own);
  });

  testWidgets('upright, it can be seen where the height is unknown', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        const SingleChildScrollView(
          child: RefractionSeparator(
            orientation: RefractionSeparatorOrientation.vertical,
          ),
        ),
      ),
    );
    expect(tester.getSize(lines), const Size(1, 12));
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const brand = Color(0xFF445566);
    final theme = RefractionThemeData.minimalLight().copyWith(
      componentStyles: const [RefractionSeparatorStyle(color: brand, size: 3)],
    );
    await tester.pumpWidget(themed(const RefractionSeparator()));
    expect(color(tester), RefractionThemeData.minimalLight().colors.border);
    await tester.pumpWidget(themed(const RefractionSeparator(), theme: theme));
    expect(color(tester), brand);
    expect(tester.getSize(lines).height, 3);
    await tester.pumpWidget(
      themed(
        const RefractionSeparator(style: RefractionSeparatorStyle(color: own)),
        theme: theme,
      ),
    );
    expect(color(tester), own);
    expect(tester.getSize(lines).height, 3);
  });

  testWidgets('stays visible in a theme without borders', (tester) async {
    await tester.pumpWidget(
      themed(
        const RefractionSeparator(),
        theme: RefractionThemeData.minimalLight().copyWith(borderWidth: 0),
      ),
    );
    expect(tester.getSize(lines).height, 1);
  });
}
