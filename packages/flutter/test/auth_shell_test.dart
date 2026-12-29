import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  testWidgets('its words are as large as those around it', (tester) async {
    late TextStyle text;
    await tester.pumpWidget(
      themed(
        DefaultTextStyle(
          style: const TextStyle(fontSize: 19),
          child: RefractionAuthShell(
            child: RefractionAuthShellCard(
              child: Builder(
                builder: (context) {
                  text = DefaultTextStyle.of(context).style;
                  return const Text('Form');
                },
              ),
            ),
          ),
        ),
      ),
    );
    expect(text.fontSize, 19);
  });

  void window(WidgetTester tester, double width, [double height = 800]) {
    tester.view
      ..physicalSize = Size(width, height)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Widget page({
    RefractionAuthShellMaxWidth maxWidth = RefractionAuthShellMaxWidth.sm,
    RefractionAuthShellPosition position = RefractionAuthShellPosition.center,
    bool showBackground = true,
    RefractionAuthShellStyle? style,
    double height = 200,
    TextDirection direction = TextDirection.ltr,
  }) => themed(
    direction: direction,
    RefractionAuthShell(
      maxWidth: maxWidth,
      position: position,
      showBackground: showBackground,
      style: style,
      child: RefractionAuthShellCard(
        child: SizedBox(height: height, child: const Text('Form')),
      ),
    ),
  );

  final card = find.byType(RefractionAuthShellCard);

  testWidgets('the card stands in the middle and has three widths', (
    tester,
  ) async {
    window(tester, 1200);
    for (final (maxWidth, width) in [
      (RefractionAuthShellMaxWidth.xs, 320.0),
      (RefractionAuthShellMaxWidth.sm, 384.0),
      (RefractionAuthShellMaxWidth.md, 448.0),
    ]) {
      await tester.pumpWidget(page(maxWidth: maxWidth));
      expect(tester.getSize(card).width, width);
      expect(tester.getCenter(card), const Offset(600, 400));
    }
    window(tester, 360);
    await tester.pumpWidget(page());
    expect(tester.getSize(card).width, 360 - 32);
  });

  testWidgets('it can stand at the start, with more room beside it in a wider '
      'window', (tester) async {
    for (final (width, start) in [
      (500.0, 16.0),
      (700.0, 64.0),
      (1200.0, 96.0),
    ]) {
      window(tester, width);
      await tester.pumpWidget(page(position: RefractionAuthShellPosition.left));
      expect(tester.getTopLeft(card).dx, start, reason: '$width');
    }
    await tester.pumpWidget(
      page(
        position: RefractionAuthShellPosition.left,
        direction: TextDirection.rtl,
      ),
    );
    expect(tester.getTopRight(card).dx, 1200 - 96);
  });

  testWidgets('a card that is higher than the window scrolls', (tester) async {
    window(tester, 400, 300);
    await tester.pumpWidget(page(height: 600));
    expect(tester.takeException(), isNull);
    expect(tester.getTopLeft(card).dy, 16);
    await tester.dragFrom(const Offset(200, 150), const Offset(0, -200));
    await tester.pump();
    expect(tester.getTopLeft(card).dy, lessThan(0));
  });

  testWidgets('its colours, corners and room can be other ones', (
    tester,
  ) async {
    window(tester, 1000);
    BoxDecoration surface() =>
        tester
                .widget<Container>(
                  find
                      .descendant(of: card, matching: find.byType(Container))
                      .first,
                )
                .decoration!
            as BoxDecoration;
    Color? fill() => tester
        .widget<Material>(
          find
              .descendant(
                of: find.byType(RefractionAuthShell),
                matching: find.byType(Material),
              )
              .first,
        )
        .color;
    Color? text() =>
        DefaultTextStyle.of(tester.element(find.text('Form'))).style.color;
    double room() =>
        tester.getTopLeft(find.text('Form')).dx - tester.getTopLeft(card).dx;

    final theme = RefractionThemeData.minimalLight();
    await tester.pumpWidget(page());
    expect(fill(), theme.colors.muted);
    expect(surface().color, theme.colors.card);
    expect(surface().boxShadow, theme.elevationSm);
    expect(text(), theme.colors.cardForeground);
    expect(room(), 24 + 1);

    await tester.pumpWidget(page(showBackground: false));
    expect(fill(), isNull);

    await tester.pumpWidget(
      page(
        style: const RefractionAuthShellStyle(
          background: Color(0xFF111111),
          cardBackground: Color(0xFF222222),
          cardForeground: Color(0xFF333333),
          cardBorderColor: Color(0xFF444444),
          borderWidth: 2,
          cardBorderRadius: BorderRadius.zero,
          cardPadding: 10,
          cardShadow: [],
          gutter: 40,
        ),
      ),
    );
    // The text changes its color over a moment.
    await tester.pumpAndSettle();
    expect(fill(), const Color(0xFF111111));
    expect(surface().color, const Color(0xFF222222));
    expect(
      surface().border,
      Border.all(color: const Color(0xFF444444), width: 2),
    );
    expect(surface().borderRadius, BorderRadius.zero);
    expect(surface().boxShadow, isEmpty);
    expect(text(), const Color(0xFF333333));
    expect(room(), 10 + 2);
    window(tester, 360);
    await tester.pumpWidget(
      page(style: const RefractionAuthShellStyle(gutter: 40)),
    );
    expect(tester.getTopLeft(card).dx, 40);
  });

  testWidgets('a screen reader is told what the page is for', (tester) async {
    final handle = tester.ensureSemantics();
    window(tester, 1000);
    await tester.pumpWidget(page());
    expect(find.semantics.byLabel('Authentication'), findsOne);
    handle.dispose();
  });

  expectReadableInEveryTheme(
    'a page to sign in',
    () => const SizedBox(
      height: 600,
      child: RefractionAuthShell(
        child: RefractionAuthShellCard(child: Text('Form')),
      ),
    ),
  );

  testWidgets('large text fits a small phone', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 800)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(page());
    expect(tester.takeException(), isNull);
    expect(tester.getSize(card).width, lessThanOrEqualTo(320));
  });
}
