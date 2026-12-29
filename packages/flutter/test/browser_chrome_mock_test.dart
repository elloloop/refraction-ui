import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(body: child),
      ),
    );
  }

  testWidgets('RefractionBrowserChromeMock renders domain, path, and child', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        RefractionBrowserChromeMock(
          url: 'app.example.com/path/to/page',
          child: const Text('PORTPORT'),
        ),
      ),
    );

    expect(find.text('PORTPORT'), findsOneWidget);

    final richTextFinder = find.byWidgetPredicate(
      (widget) =>
          widget is RichText &&
          widget.text.toPlainText().contains('app.example.com'),
    );
    expect(richTextFinder, findsOneWidget);

    final RichText richText = tester.widget(richTextFinder);
    final textSpan = richText.text as TextSpan;
    expect(textSpan.children![0].toPlainText(), 'app.example.com');
    expect(textSpan.children![1].toPlainText(), '/path/to/page');
  });

  testWidgets('RefractionBrowserChromeMock renders live/rec status', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionBrowserChromeMock(
          url: 'app.example.com',
          status: RefractionBrowserChromeStatus.live,
          child: SizedBox(),
        ),
      ),
    );

    expect(find.text('LIVE'), findsOneWidget);

    await tester.pumpWidget(
      buildTestApp(
        const RefractionBrowserChromeMock(
          url: 'app.example.com',
          status: RefractionBrowserChromeStatus.rec,
          child: SizedBox(),
        ),
      ),
    );

    expect(find.text('REC'), findsOneWidget);
  });

  RichText address(WidgetTester tester) => tester.widget<RichText>(
    find.byWidgetPredicate(
      (w) => w is RichText && w.text.toPlainText().contains('app.example.com'),
    ),
  );

  testWidgets('keeps the scheme with the domain', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionBrowserChromeMock(
          url: 'https://app.example.com/r/7k2f?tab=1',
          child: SizedBox(),
        ),
      ),
    );
    final parts = (address(tester).text as TextSpan).children!;
    expect(parts[0].toPlainText(), 'https://app.example.com');
    expect(parts[1].toPlainText(), '/r/7k2f?tab=1');
  });

  testWidgets('keeps the address in the middle of the window', (tester) async {
    for (final status in [null, ...RefractionBrowserChromeStatus.values]) {
      await tester.pumpWidget(
        buildTestApp(
          Center(
            child: SizedBox(
              width: 700,
              child: RefractionBrowserChromeMock(
                url: 'app.example.com',
                status: status,
                child: const SizedBox(height: 40),
              ),
            ),
          ),
        ),
      );
      final text = find.byWidget(address(tester));
      expect(
        tester.getCenter(text).dx,
        moreOrLessEquals(400, epsilon: 0.5),
        reason: '$status',
      );
    }
  });

  testWidgets('a long address, a narrow window and large text all fit', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(2)),
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 260,
              child: RefractionBrowserChromeMock(
                url: 'app.example.com/recordings/a-walk-through-the-dashboard',
                status: RefractionBrowserChromeStatus.rec,
                child: SizedBox(height: 40),
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(address(tester).maxLines, 1);
  });

  testWidgets('is named once for a screen reader', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      buildTestApp(
        const RefractionBrowserChromeMock(
          url: 'app.example.com',
          child: Text('The page'),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Browser preview'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'app\.example\.com')), findsOneWidget);
    expect(find.bySemanticsLabel('The page'), findsOneWidget);

    await tester.pumpWidget(
      buildTestApp(
        const RefractionBrowserChromeMock(
          url: 'app.example.com',
          status: RefractionBrowserChromeStatus.live,
          semanticLabel: 'The dashboard',
          child: SizedBox(),
        ),
      ),
    );
    expect(find.bySemanticsLabel('The dashboard'), findsOneWidget);
    expect(find.bySemanticsLabel('Browser preview'), findsNothing);
    expect(find.bySemanticsLabel('live'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('the dot of a recording breathes, unless motion is reduced', (
    tester,
  ) async {
    Widget app({required bool still}) => buildTestApp(
      MediaQuery(
        data: MediaQueryData(disableAnimations: still),
        child: const RefractionBrowserChromeMock(
          url: 'app.example.com',
          status: RefractionBrowserChromeStatus.rec,
          child: SizedBox(),
        ),
      ),
    );
    double opacity() => tester
        .widget<FadeTransition>(
          find.descendant(
            of: find.byType(RefractionBadge),
            matching: find.byType(FadeTransition),
          ),
        )
        .opacity
        .value;

    await tester.pumpWidget(app(still: false));
    expect(opacity(), 1);
    await tester.pump(const Duration(seconds: 1));
    expect(opacity(), 0.5);

    await tester.pumpWidget(app(still: true));
    expect(opacity(), 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('each dot and each status can have its own colours', (
    tester,
  ) async {
    const brand = Color(0xFF123456);
    const style = RefractionBrowserChromeMockStyle(
      closeDotColor: brand,
      minimizeDotColor: brand,
      zoomDotColor: brand,
      statuses: {
        RefractionBrowserChromeStatus.live: RefractionBrowserChromeMockStyle(
          badge: RefractionBadgeStyle(background: brand),
        ),
      },
    );
    Finder filled(BoxShape shape) => find.byWidgetPredicate(
      (w) =>
          w is DecoratedBox &&
          w.decoration is BoxDecoration &&
          (w.decoration as BoxDecoration).color == brand &&
          (w.decoration as BoxDecoration).shape == shape,
    );
    for (final status in RefractionBrowserChromeStatus.values) {
      await tester.pumpWidget(
        buildTestApp(
          RefractionBrowserChromeMock(
            url: 'app.example.com',
            status: status,
            style: style,
            child: const SizedBox(),
          ),
        ),
      );
      expect(filled(BoxShape.circle), findsNWidgets(3));
      expect(
        filled(BoxShape.rectangle),
        status == RefractionBrowserChromeStatus.live
            ? findsOneWidget
            : findsNothing,
      );
    }
  });

  testWidgets('the status is 20 high', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionBrowserChromeMock(
          url: 'app.example.com',
          status: RefractionBrowserChromeStatus.live,
          child: SizedBox(),
        ),
      ),
    );
    expect(tester.getSize(find.byType(RefractionBadge)).height, 20);
  });

  testWidgets('its own style wins over the theme, and that over the tokens', (
    tester,
  ) async {
    Widget app({RefractionBrowserChromeMockStyle? own, bool themed = true}) =>
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light().copyWith(
              componentStyles: themed
                  ? const [
                      RefractionBrowserChromeMockStyle(
                        background: Color(0xFF123456),
                        radius: 30,
                      ),
                    ]
                  : const [],
            ),
            child: RefractionBrowserChromeMock(
              url: 'app.example.com',
              style: own,
              child: const SizedBox(),
            ),
          ),
        );
    BoxDecoration window() =>
        tester
                .widget<Container>(
                  find
                      .descendant(
                        of: find.byType(RefractionBrowserChromeMock),
                        matching: find.byType(Container),
                      )
                      .first,
                )
                .decoration!
            as BoxDecoration;
    final theme = RefractionThemeData.light();

    await tester.pumpWidget(app(themed: false));
    expect(window().color, theme.colors.card);
    expect(window().borderRadius, BorderRadius.circular(theme.radiusLg));

    await tester.pumpWidget(app());
    expect(window().color, const Color(0xFF123456));
    expect(window().borderRadius, BorderRadius.circular(30));

    await tester.pumpWidget(
      app(own: const RefractionBrowserChromeMockStyle(radius: 4)),
    );
    expect(window().color, const Color(0xFF123456));
    expect(window().borderRadius, BorderRadius.circular(4));
  });

  expectReadableInEveryTheme(
    'a browser window',
    () => Column(
      children: [
        for (final status in [null, ...RefractionBrowserChromeStatus.values])
          RefractionBrowserChromeMock(
            url: 'app.example.com/r/7k2f',
            status: status,
            child: const SizedBox(height: 60),
          ),
      ],
    ),
  );

  testWidgets('the status is 12 from the address and said in small letters', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const Center(
          child: SizedBox(
            width: 340,
            child: RefractionBrowserChromeMock(
              url: 'https://app.example/a/very/long/address/indeed',
              status: RefractionBrowserChromeStatus.rec,
              child: SizedBox(height: 20),
            ),
          ),
        ),
      ),
    );
    final address = tester.getRect(
      find
          .ancestor(
            of: find.byWidgetPredicate(
              (widget) =>
                  widget is RichText &&
                  widget.maxLines == 1 &&
                  widget.text.toPlainText().startsWith('https'),
            ),
            matching: find.byType(Container),
          )
          .first,
    );
    final badge = tester.getRect(find.byType(RefractionBadge));
    expect(badge.left - address.right, moreOrLessEquals(12, epsilon: 0.5));
    expect(tester.widget<Text>(find.text('REC')).semanticsLabel, 'rec');
    await tester.pumpWidget(const SizedBox());
  });
}
