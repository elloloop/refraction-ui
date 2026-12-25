import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(bottomNavigationBar: child),
      ),
    );
  }

  testWidgets(
    'RefractionEditorStatusBar renders convenience segments correctly',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionEditorStatusBar(
            line: 12,
            col: 34,
            indentation: 'Tab Size: 4',
            language: 'Flutter',
            encoding: 'UTF-16',
            eol: 'CRLF',
            status: 'Modified',
          ),
        ),
      );

      expect(find.text('Ln 12, Col 34'), findsOneWidget);
      expect(find.text('Tab Size: 4'), findsOneWidget);
      expect(find.text('Flutter'), findsOneWidget);
      expect(find.text('UTF-16'), findsOneWidget);
      expect(find.text('CRLF'), findsOneWidget);
      expect(find.text('Modified'), findsOneWidget);
    },
  );

  testWidgets(
    'RefractionEditorStatusBar renders custom segments list correctly',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionEditorStatusBar(
            segments: [
              StatusSegment(
                id: 's1',
                label: 'Custom Left',
                align: StatusSegmentAlign.left,
              ),
              StatusSegment(
                id: 's2',
                label: 'Custom Right',
                align: StatusSegmentAlign.right,
              ),
            ],
          ),
        ),
      );

      expect(find.text('Custom Left'), findsOneWidget);
      expect(find.text('Custom Right'), findsOneWidget);
    },
  );

  const full = RefractionEditorStatusBar(
    line: 12,
    col: 34,
    indentation: 'Spaces: 2',
    language: 'Dart',
    encoding: 'UTF-8',
    eol: 'LF',
    status: 'Modified',
  );

  testWidgets('a segment that does not fit is left out whole', (tester) async {
    tester.view
      ..physicalSize = const Size(260, 400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(buildTestApp(full));
    expect(tester.takeException(), isNull);
    final bar = tester.getRect(find.byType(RefractionEditorStatusBar));
    var out = 0;
    for (final text in tester.widgetList<Text>(find.byType(Text))) {
      final place = tester.getRect(find.byWidget(text));
      final inside = place.top >= bar.top && place.bottom <= bar.bottom;
      if (!inside) {
        out++;
        expect(place.top, greaterThanOrEqualTo(bar.bottom));
      }
    }
    expect(out, greaterThan(0));
    // Where the cursor is stays.
    final first = tester.getRect(find.text('Ln 12, Col 34'));
    expect(first.bottom, lessThanOrEqualTo(bar.bottom));
  });

  testWidgets('it grows with text that is scaled up', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: RefractionTheme(
            data: RefractionThemeData.minimalLight(),
            child: const Scaffold(body: Column(children: [full])),
          ),
        ),
      ),
    );
    final bar = tester.getRect(find.byType(RefractionEditorStatusBar));
    final text = tester.getRect(find.text('Ln 12, Col 34'));
    expect(bar.height, greaterThan(24));
    expect(text.top, greaterThanOrEqualTo(bar.top));
    expect(text.bottom, lessThanOrEqualTo(bar.bottom));
  });

  testWidgets('its own style wins over the theme, and the theme over the '
      'tokens', (tester) async {
    final light = RefractionThemeData.minimalLight();
    Future<(Color?, double)> look(
      List<RefractionComponentStyle<dynamic>> themed, [
      RefractionEditorStatusBarStyle? own,
    ]) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: light.copyWith(componentStyles: themed),
            child: Scaffold(
              body: Column(
                children: [
                  RefractionEditorStatusBar(line: 1, col: 1, style: own),
                ],
              ),
            ),
          ),
        ),
      );
      return (
        tester.widget<Text>(find.text('Ln 1, Col 1')).style!.color,
        tester.getSize(find.byType(RefractionEditorStatusBar)).height,
      );
    }

    expect(await look(const []), (light.colors.foreground, 24.0));
    const themed = <RefractionComponentStyle<dynamic>>[
      RefractionEditorStatusBarStyle(foreground: Color(0xFF112233), height: 30),
    ];
    expect(await look(themed), (const Color(0xFF112233), 30.0));
    expect(
      await look(
        themed,
        const RefractionEditorStatusBarStyle(foreground: Color(0xFF445566)),
      ),
      (const Color(0xFF445566), 30.0),
    );
  });

  expectReadableInEveryTheme(
    'a status bar',
    () => const RefractionEditorStatusBar(
      segments: [
        StatusSegment(id: 'a', label: 'Ln 1'),
        StatusSegment(id: 'b', label: 'LF', tone: StatusSegmentTone.muted),
        StatusSegment(
          id: 'c',
          label: 'Modified',
          tone: StatusSegmentTone.accent,
          align: StatusSegmentAlign.right,
        ),
      ],
    ),
  );
}
