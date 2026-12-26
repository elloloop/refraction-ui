import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

  const items = [
    BreadcrumbItem(label: 'Home', href: '/'),
    BreadcrumbItem(label: 'Docs', href: '/docs'),
    BreadcrumbItem(label: 'Breadcrumbs'),
  ];

  group('RefractionBreadcrumbs', () {
    testWidgets('renders all segments with separators', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(const RefractionBreadcrumbs(items: items)),
      );

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Docs'), findsOneWidget);
      expect(find.text('Breadcrumbs'), findsOneWidget);
      expect(find.text('/'), findsNWidgets(2));
    });

    testWidgets('tapping a link segment emits its href', (
      WidgetTester tester,
    ) async {
      String? navigated;
      await tester.pumpWidget(
        buildApp(
          RefractionBreadcrumbs(
            items: items,
            onNavigate: (href) => navigated = href,
          ),
        ),
      );

      await tester.tap(find.text('Docs'));
      expect(navigated, '/docs');
    });

    testWidgets('the final segment is emphasized and not tappable', (
      WidgetTester tester,
    ) async {
      String? navigated;
      await tester.pumpWidget(
        buildApp(
          RefractionBreadcrumbs(
            items: items,
            onNavigate: (href) => navigated = href,
          ),
        ),
      );

      final current = tester.widget<Text>(find.text('Breadcrumbs'));
      expect(current.style!.fontWeight, FontWeight.w600);

      await tester.tap(find.text('Breadcrumbs'));
      expect(navigated, isNull);
    });
  });

  /// [child] in a theme that has [themed] as its own style.
  Widget styled(Widget child, [RefractionComponentStyle<dynamic>? themed]) =>
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight().copyWith(
            componentStyles: [?themed],
          ),
          child: Scaffold(
            body: Align(alignment: Alignment.topLeft, child: child),
          ),
        ),
      );

  TextStyle styleOf(WidgetTester tester, String text) => tester
      .widget<RichText>(
        find.descendant(of: find.text(text), matching: find.byType(RichText)),
      )
      .text
      .style!;

  const trail = [
    BreadcrumbItem(label: 'Home', href: '/'),
    BreadcrumbItem(label: 'Archive'),
    BreadcrumbItem(label: 'Reports'),
  ];

  expectReadableInEveryTheme(
    'a trail',
    () => const RefractionBreadcrumbs(
      items: trail,
      // The glyph is lighter than text on purpose.
      separator: '',
    ),
  );

  testWidgets('its style goes before the theme, and the theme before tokens', (
    tester,
  ) async {
    const red = Color(0xFFB00020);
    const blue = Color(0xFF0040C0);
    await tester.pumpWidget(styled(const RefractionBreadcrumbs(items: trail)));
    expect(
      styleOf(tester, 'Home').color,
      RefractionColors.minimalLight.mutedForeground,
    );

    const themed = RefractionBreadcrumbsStyle(
      foreground: red,
      currentForeground: red,
    );
    await tester.pumpWidget(
      styled(const RefractionBreadcrumbs(items: trail), themed),
    );
    await tester.pumpAndSettle();
    expect(styleOf(tester, 'Home').color, red);

    await tester.pumpWidget(
      styled(
        const RefractionBreadcrumbs(
          items: trail,
          style: RefractionBreadcrumbsStyle(foreground: blue),
        ),
        themed,
      ),
    );
    await tester.pumpAndSettle();
    expect(styleOf(tester, 'Home').color, blue);
    expect(styleOf(tester, 'Reports').color, red);
  });

  testWidgets('a link is reached and followed by the keyboard', (tester) async {
    final semantics = tester.ensureSemantics();
    String? navigated;
    await tester.pumpWidget(
      styled(
        RefractionBreadcrumbs(
          items: trail,
          onNavigate: (href) => navigated = href,
        ),
      ),
    );
    expect(
      tester.getSemantics(find.text('Home')),
      isSemantics(label: 'Home', isLink: true, hasTapAction: true),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(
      styleOf(tester, 'Home').color,
      RefractionColors.minimalLight.foreground,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(navigated, '/');
    semantics.dispose();
  });

  testWidgets('a long trail wraps, and a long name ends in an ellipsis', (
    tester,
  ) async {
    await tester.pumpWidget(
      styled(
        const SizedBox(
          width: 160,
          child: RefractionBreadcrumbs(
            items: [
              BreadcrumbItem(label: 'Home', href: '/'),
              BreadcrumbItem(label: 'Documentation', href: '/docs'),
              BreadcrumbItem(label: 'How to write a very long page title'),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final last = find.text('How to write a very long page title');
    expect(
      tester.getTopLeft(last).dy,
      greaterThan(tester.getTopLeft(find.text('Home')).dy),
    );
    expect(tester.getTopRight(last).dx, lessThanOrEqualTo(160));
    // The separator is on the line of the step after it.
    expect(tester.getCenter(find.text('/').last).dy, tester.getCenter(last).dy);
  });
}
