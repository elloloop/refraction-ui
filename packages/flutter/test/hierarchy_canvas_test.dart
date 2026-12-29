import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/hierarchy_layout.dart';

import 'theme_sweep.dart';

void main() {
  const items = [
    RefractionHierarchyItem(id: 'root'),
    RefractionHierarchyItem(id: 'a', parentId: 'root'),
    RefractionHierarchyItem(id: 'b', parentId: 'root'),
    RefractionHierarchyItem(id: 'c', parentId: 'a'),
    RefractionHierarchyItem(id: 'd', parentId: 'a'),
    RefractionHierarchyItem(id: 'other'),
  ];

  HierarchyPlaces layout(
    List<({String id, String? parentId})> list, {
    Axis orientation = Axis.vertical,
  }) => layoutHierarchy(
    list,
    orientation: orientation,
    card: const Size(180, 96),
    siblingGap: 10,
    levelGap: 30,
    padding: 12,
  );

  Widget app(
    Widget child, {
    TextDirection direction = TextDirection.ltr,
    double textScale = 1,
  }) => MaterialApp(
    home: RefractionTheme(
      data: RefractionThemeData.minimalLight(),
      child: Directionality(
        textDirection: direction,
        child: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: Scaffold(body: Center(child: child)),
          ),
        ),
      ),
    ),
  );

  Widget canvas({
    List<RefractionHierarchyItem> list = items,
    Axis orientation = Axis.vertical,
    double scale = 1,
    double width = 400,
    double? height = 300,
    bool buttons = false,
  }) {
    final child = RefractionHierarchyCanvas(
      items: list,
      orientation: orientation,
      scale: scale,
      cardSize: const Size(100, 60),
      itemBuilder: (context, id) => buttons
          ? TextButton(onPressed: () {}, child: Text(id))
          : ColoredBox(color: Colors.white, child: Text(id)),
    );
    return SizedBox(
      width: width,
      height: height,
      child: height == null ? SingleChildScrollView(child: child) : child,
    );
  }

  Finder cardOf(String id) =>
      find.ancestor(of: find.text(id), matching: find.byType(ColoredBox)).first;

  ScrollPosition scroll(WidgetTester tester, Axis axis) => tester
      .stateList<ScrollableState>(find.byType(Scrollable))
      .map((state) => state.position)
      .firstWhere(
        (position) => axisDirectionToAxis(position.axisDirection) == axis,
      );

  group('layoutHierarchy', () {
    const pairs = [
      (id: 'root', parentId: null),
      (id: 'child', parentId: 'root'),
    ];

    test('centres a parent over its children and follows the orientation', () {
      final places = layout([
        for (final i in items) (id: i.id, parentId: i.parentId),
      ]);
      final cards = places.cards;
      expect(cards, hasLength(6));
      expect(cards['a']!.dx, (cards['c']!.dx + cards['d']!.dx) / 2);
      expect(cards['root']!.dx, (cards['a']!.dx + cards['b']!.dx) / 2);
      expect(cards['a']!.dy, greaterThan(cards['root']!.dy));
      final sideways = layout(pairs, orientation: Axis.horizontal);
      expect(sideways.cards['child']!.dx, 222);
      expect(sideways.size, const Size(414, 120));
      expect(layout([]).size, Size.zero);
    });

    test('rejects ids, parents and cycles it cannot draw', () {
      for (final bad in [
        [(id: '', parentId: null)],
        [(id: 'a', parentId: null), (id: 'a', parentId: null)],
        [(id: 'a', parentId: 'missing')],
        [(id: 'a', parentId: 'b'), (id: 'b', parentId: 'a')],
      ]) {
        expect(() => layout(bad), throwsArgumentError);
      }
    });
  });

  testWidgets('starts with the first top card in the middle', (tester) async {
    await tester.pumpWidget(app(canvas()));
    await tester.pump();
    final view = tester.getRect(find.byType(RefractionHierarchyCanvas));
    expect(tester.getCenter(cardOf('root')).dx, view.center.dx);
    expect(scroll(tester, Axis.vertical).pixels, 0);
    expect(scroll(tester, Axis.horizontal).pixels, greaterThan(0));
  });

  testWidgets('grows to the side and centres top to bottom', (tester) async {
    await tester.pumpWidget(
      app(canvas(orientation: Axis.horizontal, height: 120)),
    );
    await tester.pump();
    final view = tester.getRect(find.byType(RefractionHierarchyCanvas));
    expect(tester.getCenter(cardOf('root')).dy, view.center.dy);
    expect(
      tester.getCenter(cardOf('a')).dx,
      greaterThan(tester.getCenter(cardOf('root')).dx),
    );
  });

  testWidgets('mirrors in right-to-left', (tester) async {
    for (final orientation in Axis.values) {
      await tester.pumpWidget(
        app(
          canvas(orientation: orientation, width: 700, height: 600),
          direction: TextDirection.rtl,
        ),
      );
      await tester.pump();
      final root = tester.getCenter(cardOf('root'));
      final b = tester.getCenter(cardOf('b'));
      if (orientation == Axis.vertical) {
        expect(b.dx, lessThan(tester.getCenter(cardOf('a')).dx));
      } else {
        expect(b.dx, lessThan(root.dx));
      }
    }
  });

  testWidgets('centres a small tree and magnifies it', (tester) async {
    const one = [RefractionHierarchyItem(id: 'root')];
    await tester.pumpWidget(app(canvas(list: one, scale: 2)));
    await tester.pump();
    expect(tester.getRect(cardOf('root')).size, const Size(200, 120));
    expect(tester.getCenter(cardOf('root')).dx, 400);
  });

  testWidgets('grows its cards with the text size', (tester) async {
    await tester.pumpWidget(app(canvas(), textScale: 2));
    await tester.pump();
    expect(tester.getSize(cardOf('root')), const Size(200, 120));
    expect(tester.takeException(), isNull);
  });

  testWidgets('scrolls with the arrow keys', (tester) async {
    await tester.pumpWidget(app(canvas(height: 200)));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final down = scroll(tester, Axis.vertical);
    final across = scroll(tester, Axis.horizontal);
    final x = across.pixels;
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    expect(down.pixels, 40);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    expect(down.pixels, 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    expect(across.pixels, x + 40);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    expect(across.pixels, x);
  });

  testWidgets('keeps the focused card in view when the tree changes', (
    tester,
  ) async {
    await tester.pumpWidget(app(canvas(buttons: true)));
    await tester.pump();
    final button = find.widgetWithText(TextButton, 'other');
    Focus.of(tester.element(find.text('other'))).requestFocus();
    await tester.pumpAndSettle();
    await tester.pumpWidget(app(canvas(buttons: true, scale: 1.5)));
    await tester.pumpAndSettle();
    final view = tester.getRect(find.byType(RefractionHierarchyCanvas));
    expect(view.overlaps(tester.getRect(button)), isTrue);
    expect(tester.getRect(button).right, lessThanOrEqualTo(view.right));
  });

  testWidgets('leaves the scroll alone when nothing changed', (tester) async {
    await tester.pumpWidget(app(canvas()));
    await tester.pump();
    scroll(tester, Axis.horizontal).jumpTo(3);
    await tester.pumpWidget(app(canvas()));
    await tester.pump();
    expect(scroll(tester, Axis.horizontal).pixels, 3);
  });

  testWidgets('takes a height when it is given none', (tester) async {
    await tester.pumpWidget(app(canvas(height: null)));
    await tester.pump();
    expect(
      tester.getSize(find.byType(RefractionHierarchyCanvas)).height,
      600 * 0.68,
    );
  });

  testWidgets('a style can give it a height, a least height and a ring', (
    tester,
  ) async {
    const ring = Color(0xFF123456);
    Future<double> height(RefractionHierarchyCanvasStyle style) async {
      await tester.pumpWidget(
        app(
          SingleChildScrollView(
            child: RefractionHierarchyCanvas(
              items: items,
              style: style,
              itemBuilder: (context, id) => Text(id),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getSize(find.byType(RefractionHierarchyCanvas)).height;
    }

    expect(
      await height(const RefractionHierarchyCanvasStyle(height: 420)),
      420,
    );
    expect(
      await height(const RefractionHierarchyCanvasStyle(height: 200)),
      360,
    );
    expect(
      await height(
        const RefractionHierarchyCanvasStyle(
          height: 200,
          minHeight: 0,
          focusRingColor: ring,
        ),
      ),
      200,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final rings = tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(RefractionHierarchyCanvas),
            matching: find.byType(DecoratedBox),
          ),
        )
        .map((box) => box.decoration)
        .whereType<BoxDecoration>()
        .map((look) => look.border)
        .whereType<Border>()
        .map((border) => border.top.color);
    expect(rings, contains(ring));
  });

  testWidgets('says each card and its level', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(app(canvas(width: 700, height: 600)));
    await tester.pump();
    expect(
      find.semantics.byPredicate((n) => n.label == 'Level 3'),
      findsExactly(2),
    );
    expect(
      find.semantics.byPredicate((n) => n.label == 'Level 1'),
      findsExactly(2),
    );
    expect(find.bySemanticsLabel('root'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('draws nothing for no items', (tester) async {
    await tester.pumpWidget(app(canvas(list: const [])));
    expect(find.byType(Text), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a tree to the side stands in the middle of its height', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(canvas(orientation: Axis.horizontal, width: 700, height: 600)),
    );
    await tester.pump();
    final view = tester.getRect(find.byType(RefractionHierarchyCanvas));
    final first = tester.getRect(cardOf('c'));
    final last = tester.getRect(cardOf('other'));
    expect(first.top - view.top, closeTo(view.bottom - last.bottom, 0.5));
  });

  group('its lines', () {
    const pair = [
      RefractionHierarchyItem(id: 'root'),
      RefractionHierarchyItem(id: 'a', parentId: 'root'),
      RefractionHierarchyItem(id: 'b', parentId: 'root'),
    ];
    Finder lines() => find
        .descendant(
          of: find.byType(RefractionHierarchyCanvas),
          matching: find.byWidgetPredicate(
            (w) => w is CustomPaint && w.child is Stack,
          ),
        )
        .first;

    Widget styled({
      RefractionHierarchyCanvasStyle? style,
      RefractionHierarchyCanvasStyle? theme,
    }) => MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight().copyWith(
          componentStyles: [?theme],
        ),
        child: RefractionHierarchyCanvas(
          items: pair,
          cardSize: const Size(100, 60),
          style: style,
          itemBuilder: (context, id) => Text(id),
        ),
      ),
    );

    testWidgets('a style beats the theme style, which beats the tokens', (
      tester,
    ) async {
      final muted = RefractionThemeData.minimalLight().colors.mutedForeground;
      await tester.pumpWidget(styled());
      expect(
        lines(),
        paints
          ..something((method, _) => method == #saveLayer)
          ..path(color: muted.withValues(alpha: 1), strokeWidth: 1.5),
      );
      const theme = RefractionHierarchyCanvasStyle(
        lineColor: Color(0xFF112233),
        lineWidth: 3,
      );
      await tester.pumpWidget(styled(theme: theme));
      expect(
        lines(),
        paints..path(color: const Color(0xFF112233), strokeWidth: 3),
      );
      await tester.pumpWidget(
        styled(
          theme: theme,
          style: const RefractionHierarchyCanvasStyle(
            lineColor: Color(0xFF445566),
            lineCornerRadius: 0,
          ),
        ),
      );
      expect(
        lines(),
        paints..path(color: const Color(0xFF445566), strokeWidth: 3),
      );
      expect(theme.merge(null), same(theme));

      // How strong a layer of lines is, whatever their colour.
      Future<double> strength(RefractionHierarchyCanvasStyle? style) async {
        await tester.pumpWidget(styled(style: style));
        var seen = 0.0;
        expect(
          lines(),
          paints..something((method, arguments) {
            if (method != #saveLayer) return false;
            seen = (arguments[1] as Paint).color.a;
            return true;
          }),
        );
        return seen;
      }

      expect(await strength(null), closeTo(0.5, 0.01));
      const own = Color(0xFF445566);
      expect(
        await strength(const RefractionHierarchyCanvasStyle(lineColor: own)),
        closeTo(0.5, 0.01),
      );
      expect(
        await strength(
          const RefractionHierarchyCanvasStyle(lineColor: own, lineOpacity: .2),
        ),
        closeTo(0.2, 0.01),
      );
    });
  });

  expectReadableInEveryTheme(
    'a hierarchy canvas',
    () => SizedBox(
      height: 400,
      child: RefractionHierarchyCanvas(
        items: items,
        cardSize: const Size(160, 100),
        itemBuilder: (context, id) => RefractionCard(child: Text('Team $id')),
      ),
    ),
  );

  test('items are equal by their ids', () {
    expect(
      const RefractionHierarchyItem(id: 'a'),
      RefractionHierarchyItem(id: ['a'].first),
    );
    expect(
      const RefractionHierarchyItem(id: 'a').hashCode,
      RefractionHierarchyItem(id: ['a'].first).hashCode,
    );
  });

  testWidgets('the words of the cards can be selected', (tester) async {
    await tester.pumpWidget(app(canvas()));
    expect(find.byType(SelectionArea), findsOneWidget);
  });
}
