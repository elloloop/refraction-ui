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
    final label = tester.getRect(find.text('or'));
    expect(tester.getRect(lines.first).right, lessThan(label.left));
    expect(tester.getRect(lines.last).left, greaterThan(label.right));
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const brand = Color(0xFF445566);
    final theme = RefractionThemeData.minimalLight().copyWith(
      componentStyles: const [
        RefractionSeparatorStyle(color: brand, thickness: 3),
      ],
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
