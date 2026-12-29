import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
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

  testWidgets('RefractionMiniMap renders dots and viewport indicator', (
    WidgetTester tester,
  ) async {
    final items = [
      const MiniMapItem(id: '1', x: 50, y: 50, width: 20, height: 20),
      const MiniMapItem(id: '2', x: 150, y: 150, width: 20, height: 20),
    ];

    const viewport = MiniMapRect(x: 40, y: 40, width: 150, height: 150);

    await tester.pumpWidget(
      buildTestApp(
        RefractionMiniMap(
          items: items,
          viewport: viewport,
          width: 200,
          height: 140,
        ),
      ),
    );

    // Verify background box exists
    expect(find.byType(RefractionMiniMap), findsOneWidget);

    // Verify dots containers are rendered (we should have 3 Container widgets inside Stack including the viewport indicator)
    // There are 2 item dots and 1 viewport indicator
    expect(
      find.byType(Container),
      findsNWidgets(4),
    ); // 1 for outer box, 2 for dots, 1 for viewport
  });

  testWidgets('RefractionMiniMap fires onViewportChange callback on gesture', (
    WidgetTester tester,
  ) async {
    final items = [
      const MiniMapItem(id: '1', x: 0, y: 0, width: 100, height: 100),
    ];

    Offset? changedCenter;

    await tester.pumpWidget(
      buildTestApp(
        RefractionMiniMap(
          items: items,
          width: 200,
          height: 200,
          padding: 0,
          onViewportChange: (offset) => changedCenter = offset,
        ),
      ),
    );

    // Tap at local center of the minimap (100, 100)
    await tester.tapAt(tester.getCenter(find.byType(RefractionMiniMap)));
    await tester.pump();

    // Since width=200, height=200, padding=0, and content bounds is (0, 0, 100, 100),
    // scale = min(200/100, 200/100) = 2.0.
    // Local point (100, 100) translates to world coordinate:
    // x = (100 - 0)/2 + 0 = 50.0
    // y = (100 - 0)/2 + 0 = 50.0
    expect(changedCenter, isNotNull);
    expect(changedCenter!.dx, equals(50.0));
    expect(changedCenter!.dy, equals(50.0));
  });

  /// The places inside the map: the dots, then the viewport.
  List<Rect> places(WidgetTester tester) {
    final box = tester.getRect(find.byType(RefractionMiniMap));
    return [
      for (final element in find.byType(Positioned).evaluate())
        tester
            .getRect(find.byElementPredicate((e) => e == element))
            .shift(-box.topLeft),
    ];
  }

  Widget map({
    List<MiniMapItem> items = const [
      MiniMapItem(id: '1', x: 0, y: 0, width: 100, height: 100),
    ],
    MiniMapRect? viewport,
    ValueChanged<Offset>? onViewportChange,
    RefractionMiniMapStyle? style,
  }) => Align(
    alignment: Alignment.topLeft,
    child: RefractionMiniMap(
      items: items,
      viewport: viewport,
      width: 200,
      height: 100,
      padding: 0,
      onViewportChange: onViewportChange,
      style: style,
    ),
  );

  testWidgets('a theme without borders still has a line around the map', (
    tester,
  ) async {
    Future<double?> line([RefractionMiniMapStyle? style]) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.minimalLight().copyWith(borderWidth: 0),
            child: Scaffold(body: map(style: style)),
          ),
        ),
      );
      final box = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(RefractionMiniMap),
              matching: find.byType(Container),
            )
            .first,
      );
      final border = (box.foregroundDecoration! as BoxDecoration).border;
      return border?.top.width;
    }

    expect(await line(), 1);
    expect(await line(const RefractionMiniMapStyle(borderWidth: 0)), isNull);
  });

  testWidgets('an arrow key of a shortcut does not move the view', (
    tester,
  ) async {
    final moves = <Offset>[];
    await tester.pumpWidget(
      buildTestApp(
        map(
          viewport: const MiniMapRect(x: 0, y: 0, width: 50, height: 50),
          onViewportChange: moves.add,
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    expect(moves, isEmpty);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    expect(moves, const [Offset(30, 25)]);
  });

  testWidgets('its content lies in the middle, and a tap finds it there', (
    tester,
  ) async {
    Offset? centre;
    await tester.pumpWidget(
      buildTestApp(map(onViewportChange: (offset) => centre = offset)),
    );
    expect(places(tester).single, const Rect.fromLTWH(50, 0, 100, 100));
    await tester.tapAt(const Offset(60, 30));
    expect(centre, const Offset(10, 30));
    await tester.dragFrom(const Offset(100, 50), const Offset(40, 0));
    expect(centre, const Offset(90, 50));
  });

  testWidgets('a point is drawn around its place, and a line is fitted', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(map(items: const [MiniMapItem(id: '1', x: 7, y: 7)])),
    );
    expect(places(tester).single, const Rect.fromLTWH(96, 46, 8, 8));

    await tester.pumpWidget(
      buildTestApp(
        map(
          items: const [
            MiniMapItem(id: '1', x: 0, y: 5),
            MiniMapItem(id: '2', x: 400, y: 5),
          ],
        ),
      ),
    );
    expect(places(tester).map((r) => r.center), const [
      Offset(0, 50),
      Offset(200, 50),
    ]);
  });

  testWidgets('the corners of the viewport follow those of the box', (
    tester,
  ) async {
    for (final (box, viewport) in [(0.0, 0.0), (4.0, 3.0), (16.0, 13.0)]) {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.minimalLight().copyWith(
              borderRadius: box,
            ),
            child: Scaffold(
              body: map(
                viewport: const MiniMapRect(x: 0, y: 0, width: 50, height: 50),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final decorations = tester
          .widgetList<Container>(
            find.descendant(
              of: find.byType(RefractionMiniMap),
              matching: find.byType(Container),
            ),
          )
          .map((c) => c.decoration)
          .whereType<BoxDecoration>();
      expect(decorations.last.borderRadius, BorderRadius.circular(viewport));
    }
  });

  testWidgets('a viewport larger than the map keeps its four lines', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        map(
          viewport: const MiniMapRect(
            x: -500,
            y: -500,
            width: 2000,
            height: 2000,
          ),
        ),
      ),
    );
    expect(places(tester).last, const Rect.fromLTRB(3, 3, 197, 97));

    await tester.pumpWidget(
      buildTestApp(
        map(viewport: const MiniMapRect(x: 900, y: 900, width: 10, height: 10)),
      ),
    );
    expect(places(tester), hasLength(1), reason: 'none of it is on the map');
  });

  testWidgets('a drag in a page that scrolls moves the view, not the page', (
    tester,
  ) async {
    final centres = <Offset>[];
    await tester.pumpWidget(
      buildTestApp(
        SingleChildScrollView(
          child: Column(
            children: [
              map(onViewportChange: centres.add),
              const SizedBox(height: 1000),
            ],
          ),
        ),
      ),
    );
    await tester.dragFrom(const Offset(100, 60), const Offset(0, -40));
    await tester.pump();
    expect(tester.getTopLeft(find.byType(RefractionMiniMap)).dy, 0);
    expect(centres.length, greaterThan(1));
    expect(centres.last.dy, lessThan(centres.first.dy));
  });

  testWidgets('a click gives the map the keys, the right button nothing', (
    tester,
  ) async {
    final centres = <Offset>[];
    await tester.pumpWidget(
      buildTestApp(
        map(
          viewport: const MiniMapRect(x: 20, y: 20, width: 40, height: 40),
          onViewportChange: centres.add,
        ),
      ),
    );
    await tester.tapAt(
      const Offset(100, 50),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryButton,
    );
    await tester.pump();
    expect(centres, isEmpty);
    await tester.tapAt(const Offset(100, 50), kind: PointerDeviceKind.mouse);
    await tester.pump();
    centres.clear();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    expect(centres, hasLength(1));
  });

  testWidgets('keeps its width in a column that stretches', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const SizedBox(
          width: 500,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [RefractionMiniMap(items: [], width: 200, height: 100)],
          ),
        ),
      ),
    );
    final box = find
        .descendant(
          of: find.byType(RefractionMiniMap),
          matching: find.byType(Container),
        )
        .first;
    expect(tester.getSize(box), const Size(200, 100));
  });

  testWidgets('the arrow keys move the view by a tenth', (tester) async {
    final semantics = tester.ensureSemantics();
    Offset? centre;
    await tester.pumpWidget(
      buildTestApp(
        map(
          viewport: const MiniMapRect(x: 20, y: 20, width: 40, height: 40),
          onViewportChange: (offset) => centre = offset,
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    for (final (key, to) in const [
      (LogicalKeyboardKey.arrowRight, Offset(44, 40)),
      (LogicalKeyboardKey.arrowLeft, Offset(36, 40)),
      (LogicalKeyboardKey.arrowUp, Offset(40, 36)),
      (LogicalKeyboardKey.arrowDown, Offset(40, 44)),
    ]) {
      await tester.sendKeyEvent(key);
      expect(centre!.dx, closeTo(to.dx, 1e-9));
      expect(centre!.dy, closeTo(to.dy, 1e-9));
    }
    expect(
      tester.getSemantics(find.bySemanticsLabel('Minimap')),
      isSemantics(label: 'Minimap', hasScrollLeftAction: true),
    );
    tester.semantics.performAction(
      find.semantics.byLabel('Minimap'),
      SemanticsAction.scrollLeft,
    );
    expect(centre, const Offset(60, 40));
    semantics.dispose();
  });

  testWidgets('one that only shows is a picture, not a tab stop', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(buildTestApp(map()));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Minimap')),
      isSemantics(label: 'Minimap', isImage: true),
    );
    expect(find.byType(GestureDetector), findsNothing);
    semantics.dispose();
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const theme = RefractionMiniMapStyle(
      background: Color(0xFF112233),
      dotColor: Color(0xFF445566),
    );
    Color? fill(int index) =>
        (tester
                    .widgetList<Container>(find.byType(Container))
                    .elementAt(index)
                    .decoration!
                as BoxDecoration)
            .color;
    Future<void> pump(
      List<RefractionComponentStyle<dynamic>> styles,
      RefractionMiniMapStyle? style,
    ) => tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight().copyWith(
            componentStyles: styles,
          ),
          child: map(style: style),
        ),
      ),
    );

    await pump(const [], null);
    expect(fill(0), RefractionThemeData.minimalLight().colors.card);
    await pump(const [theme], null);
    expect(fill(0), const Color(0xFF112233));
    expect(fill(1), const Color(0xFF445566));
    await pump(const [
      theme,
    ], const RefractionMiniMapStyle(background: Color(0xFF778899)));
    expect(fill(0), const Color(0xFF778899));
    expect(fill(1), const Color(0xFF445566));
    expect(theme.merge(null), same(theme));
  });

  expectReadableInEveryTheme(
    'a mini map',
    () => map(
      viewport: const MiniMapRect(x: 20, y: 20, width: 40, height: 40),
      onViewportChange: (_) {},
    ),
  );

  testWidgets('a map that moves is a group with its name', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      buildTestApp(
        RefractionMiniMap(
          items: const [],
          semanticLabel: 'Overview',
          onViewportChange: (_) {},
        ),
      ),
    );
    expect(find.bySemanticsLabel('Overview'), findsOneWidget);
    semantics.dispose();
  });
}
