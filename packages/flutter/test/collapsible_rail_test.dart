import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  final remembered = <bool>[];
  late RefractionCollapsibleRailController rail;

  setUp(() {
    remembered.clear();
    rail = RefractionCollapsibleRailController(
      onCollapsedChanged: remembered.add,
    );
  });
  tearDown(() => rail.dispose());

  Finder shadeFill() => find.byWidgetPredicate(
    (widget) => widget is ColoredBox && widget.child is SizedBox,
  );

  void window(WidgetTester tester, double width) {
    tester.view
      ..physicalSize = Size(width, 600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Widget app({
    RefractionCollapsibleRailController? controller,
    RefractionRailTone tone = RefractionRailTone.normal,
    TextDirection direction = TextDirection.ltr,
    bool still = false,
    bool empty = false,
    RefractionCollapsibleRailStyle? style,
    List<RefractionComponentStyle<dynamic>> themed = const [],
  }) => MaterialApp(
    home: RefractionTheme(
      data: RefractionThemeData.minimalLight().copyWith(
        componentStyles: themed,
      ),
      child: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: still),
          child: Directionality(
            textDirection: direction,
            child: RefractionCollapsibleRail(
              controller: controller ?? rail,
              tone: tone,
              showEdgeToggle: !empty,
              style: style,
              railBuilder: (context) => Material(
                key: const Key('rail content'),
                child: empty
                    ? const SizedBox.expand()
                    : Align(
                        alignment: Alignment.topCenter,
                        child: TextButton(
                          onPressed: () {},
                          child: const Text('Go'),
                        ),
                      ),
              ),
              child: Material(
                key: const Key('page'),
                child: Center(
                  child: TextButton(
                    autofocus: true,
                    onPressed: rail.open,
                    child: const Text('Menu'),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  final arrow = find.byType(RefractionIcon);
  AnimatedContainer button(WidgetTester tester) => tester.widget(
    find.ancestor(of: arrow, matching: find.byType(AnimatedContainer)),
  );

  Rect railRect(WidgetTester tester) =>
      tester.getRect(find.byKey(const Key('rail content')));
  Rect page(WidgetTester tester) =>
      tester.getRect(find.byKey(const Key('page')));

  testWidgets('it is beside the page, wide or small', (tester) async {
    window(tester, 1000);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(railRect(tester).width, 224);
    expect(page(tester).left, 224);
    expect(rail.isOverlay, isFalse);

    await tester.tap(find.bySemanticsLabel('Collapse navigation'));
    await tester.pumpAndSettle();
    expect(railRect(tester).width, 64);
    expect(page(tester).left, 64);
    expect(remembered, [true]);

    // The half of the button over the page works too.
    await tester.tapAt(const Offset(72, 24));
    await tester.pumpAndSettle();
    expect(railRect(tester).width, 224);
    expect(remembered, [true, false]);
  });

  testWidgets('a press on an empty place flips it, one on a button does not', (
    tester,
  ) async {
    window(tester, 1000);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Go'));
    expect(rail.isCollapsed, isFalse);
    await tester.tapAt(const Offset(100, 400));
    expect(rail.isCollapsed, isTrue);
    await tester.pumpAndSettle();
  });

  testWidgets('in a narrow window it opens over the page', (tester) async {
    window(tester, 500);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(rail.isOverlay, isTrue);
    expect(rail.isOpen, isFalse);
    expect(page(tester), const Rect.fromLTWH(0, 0, 500, 600));
    // Off the page by its own width, without the button on its edge.
    expect(railRect(tester).right, 0);
    expect(find.byType(RefractionIcon), findsNothing);
    expect(find.semantics.byLabel('Go'), findsNothing);

    final menu = Focus.of(tester.element(find.text('Menu')));
    expect(menu.hasPrimaryFocus, isTrue);
    await tester.tap(find.text('Menu'));
    await tester.pumpAndSettle();
    expect(railRect(tester), const Rect.fromLTWH(0, 0, 64, 600));
    expect(
      Focus.of(tester.element(find.text('Go'))).hasPrimaryFocus,
      isTrue,
      reason: 'the focus goes into the rail',
    );
    expect(find.semantics.byLabel('Menu'), findsNothing);

    // Wide over the page, and not remembered.
    rail.toggle();
    await tester.pumpAndSettle();
    expect(railRect(tester).width, 224);
    expect(page(tester).left, 0);
    expect(remembered, isEmpty);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(rail.isOpen, isFalse);
    expect(menu.hasPrimaryFocus, isTrue, reason: 'and comes back');

    // Escape does nothing to a closed one.
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(rail.isOpen, isFalse);
  });

  testWidgets('a press beside it closes it', (tester) async {
    window(tester, 500);
    await tester.pumpWidget(app());
    rail.toggle();
    await tester.pumpAndSettle();
    expect(rail.isOpen, isTrue);
    await tester.tapAt(const Offset(400, 500));
    await tester.pumpAndSettle();
    expect(rail.isOpen, isFalse);
  });

  testWidgets('Escape closes one without buttons', (tester) async {
    window(tester, 500);
    await tester.pumpWidget(app(empty: true));
    rail.open();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(rail.isOpen, isFalse);
  });

  testWidgets('beside it there is always a place to press', (tester) async {
    window(tester, 200);
    await tester.pumpWidget(app());
    rail
      ..open()
      ..expand();
    await tester.pumpAndSettle();
    expect(railRect(tester).width, 160);
  });

  testWidgets('a wide window gets back what the reader chose there', (
    tester,
  ) async {
    window(tester, 1000);
    await tester.pumpWidget(app());
    rail.collapse();
    await tester.pumpAndSettle();
    tester.view.physicalSize = const Size(500, 600);
    await tester.pumpAndSettle();
    rail
      ..open()
      ..expand();
    await tester.pumpAndSettle();
    tester.view.physicalSize = const Size(1000, 600);
    await tester.pumpAndSettle();
    expect(rail.isOpen, isTrue);
    expect(rail.isCollapsed, isTrue);
    expect(remembered, [true]);

    // These are only for a narrow window.
    rail
      ..close()
      ..open();
    expect(rail.isOpen, isTrue);
    expect(rail.isCollapsed, isTrue);
  });

  testWidgets('from right to left it is at the right', (tester) async {
    window(tester, 1000);
    await tester.pumpWidget(app(direction: TextDirection.rtl));
    await tester.pumpAndSettle();
    expect(railRect(tester).right, 1000);
    expect(page(tester).right, 776);
  });

  testWidgets('nothing moves for a reader who wants less motion', (
    tester,
  ) async {
    window(tester, 1000);
    await tester.pumpWidget(app(still: true));
    await tester.pump();
    rail.collapse();
    await tester.pump();
    await tester.pump();
    expect(railRect(tester).width, 64);
  });

  testWidgets('the button matches the surface and shows the mouse', (
    tester,
  ) async {
    window(tester, 1000);
    final colors = RefractionThemeData.minimalLight().colors;
    Color? color(WidgetTester tester) =>
        (button(tester).decoration! as BoxDecoration).color;
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(color(tester), colors.card);
    await tester.pumpWidget(app(tone: RefractionRailTone.tertiary));
    await tester.pumpAndSettle();
    expect(color(tester), colors.tertiary);
    await hover(tester, arrow);
    expect(color(tester), colors.primary);
  });

  testWidgets(
    'a finger beside the button presses it, a mouse the page',
    (tester) async {
      window(tester, 1000);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      // The button ends at 236.
      await tester.tapAt(const Offset(244, 24));
      await tester.pumpAndSettle();
      final byFinger = switch (defaultTargetPlatform) {
        TargetPlatform.android || TargetPlatform.iOS => true,
        _ => false,
      };
      expect(rail.isCollapsed, byFinger);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.linux,
    }),
  );

  testWidgets('over the page it has a fill and a text colour, and beside it '
      'those of what is in it', (tester) async {
    final colors = RefractionThemeData.minimalLight().colors;
    (Color?, Color?) look() {
      final content = find.byKey(const Key('rail content'));
      final box = tester.widget<DecoratedBox>(
        find.ancestor(of: content, matching: find.byType(DecoratedBox)).first,
      );
      return (
        (box.decoration as BoxDecoration).color,
        IconTheme.of(tester.element(content)).color,
      );
    }

    window(tester, 500);
    await tester.pumpWidget(app());
    rail.open();
    await tester.pumpAndSettle();
    expect(look(), (colors.card, colors.cardForeground));
    await tester.pumpWidget(
      app(
        style: const RefractionCollapsibleRailStyle(
          overlayBackground: Color(0xFF112233),
          overlayForeground: Color(0xFFDDEEFF),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(look(), (const Color(0xFF112233), const Color(0xFFDDEEFF)));

    tester.view.physicalSize = const Size(1000, 600);
    await tester.pumpAndSettle();
    expect(look().$1, isNull);
    expect(look().$2, isNot(const Color(0xFFDDEEFF)));
  });

  testWidgets('a style sets the size, the corners and the time', (
    tester,
  ) async {
    window(tester, 1000);
    await tester.pumpWidget(
      app(
        style: RefractionCollapsibleRailStyle(
          toggleSize: 32,
          toggleBorderRadius: BorderRadius.circular(4),
          duration: const Duration(seconds: 1),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final box = find.ancestor(
      of: arrow,
      matching: find.byType(AnimatedContainer),
    );
    expect(tester.getRect(box), const Rect.fromLTWH(208, 12, 32, 32));
    expect(
      (button(tester).decoration! as BoxDecoration).borderRadius,
      BorderRadius.circular(4),
    );
    rail.collapse();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(railRect(tester).width, inExclusiveRange(64, 224));
    await tester.pumpAndSettle();
    expect(railRect(tester).width, 64);
  });

  testWidgets('the button works from the keyboard and shows it', (
    tester,
  ) async {
    window(tester, 1000);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    Decoration? ring() => button(tester).foregroundDecoration;
    expect(ring(), isNull);
    while (ring() == null) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(
      ((ring()! as BoxDecoration).border! as Border).top.color,
      RefractionThemeData.minimalLight().colors.ring,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(rail.isCollapsed, isTrue);
  });

  testWidgets('it follows another controller', (tester) async {
    window(tester, 1000);
    await tester.pumpWidget(app());
    final other = RefractionCollapsibleRailController(collapsed: true);
    addTearDown(other.dispose);
    await tester.pumpWidget(app(controller: other));
    await tester.pumpAndSettle();
    expect(railRect(tester).width, 64);
    other.expand();
    await tester.pumpAndSettle();
    expect(railRect(tester).width, 224);
  });

  testWidgets('its own style wins over the theme, and the theme over the '
      'tokens', (tester) async {
    window(tester, 500);
    rail
      ..toggle()
      ..open();
    Future<(Color?, Color?, Color?)> look([
      List<RefractionComponentStyle<dynamic>> themed = const [],
      RefractionCollapsibleRailStyle? own,
    ]) async {
      await tester.pumpWidget(app(themed: themed, style: own));
      rail.open();
      await tester.pumpAndSettle();
      final shade = tester.widget<ColoredBox>(shadeFill());
      return (
        shade.color,
        (button(tester).decoration! as BoxDecoration).color,
        tester.widget<RefractionIcon>(arrow).color,
      );
    }

    final colors = RefractionThemeData.minimalLight().colors;
    expect(await look(), (
      colors.foreground.withValues(alpha: 0.5),
      colors.card,
      colors.mutedForeground,
    ));
    const themed = <RefractionComponentStyle<dynamic>>[
      RefractionCollapsibleRailStyle(
        scrimColor: Color(0x66112233),
        toggleBackground: Color(0xFFEEEEEE),
      ),
    ];
    expect(await look(themed), (
      const Color(0x66112233),
      const Color(0xFFEEEEEE),
      colors.mutedForeground,
    ));
    expect(
      await look(
        themed,
        const RefractionCollapsibleRailStyle(
          toggleBackground: Color(0xFFDDDDDD),
          toggleForeground: Color(0xFF111111),
        ),
      ),
      (
        const Color(0x66112233),
        const Color(0xFFDDDDDD),
        const Color(0xFF111111),
      ),
    );
  });

  for (final tone in RefractionRailTone.values) {
    expectReadableInEveryTheme(
      'a rail in the ${tone.name} tone',
      () => SizedBox(
        height: 300,
        child: RefractionCollapsibleRail(
          controller: rail,
          tone: tone,
          railBuilder: (context) => const SizedBox.expand(),
          child: const Center(child: Text('Page')),
        ),
      ),
      size: const Size(900, 600),
    );
  }

  testWidgets('a screen reader can close the rail by the shade', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    window(tester, 500);
    await tester.pumpWidget(app());
    rail.open();
    await tester.pumpAndSettle();
    final shade = tester.getSemantics(
      find.bySemanticsLabel('Close navigation'),
    );
    expect(shade, isSemantics(isButton: true, hasTapAction: true));
    tester.semantics.tap(find.semantics.byLabel('Close navigation'));
    await tester.pumpAndSettle();
    expect(rail.isOpen, isFalse);
    semantics.dispose();
  });

  testWidgets('Escape closes it wherever the focus is', (tester) async {
    window(tester, 500);
    await tester.pumpWidget(app(empty: true));
    rail.open();
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(rail.isOpen, isFalse);
  });

  testWidgets('the rail and the shade show that a press does something', (
    tester,
  ) async {
    window(tester, 500);
    await tester.pumpWidget(app(empty: true));
    rail.open();
    await tester.pumpAndSettle();
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(20, 300));
    addTearDown(mouse.removePointer);
    await tester.pump();
    MouseCursor cursor() =>
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1)!;
    expect(cursor(), SystemMouseCursors.click);
    await mouse.moveTo(const Offset(450, 300));
    await tester.pump();
    expect(cursor(), SystemMouseCursors.click);
  });

  testWidgets('a press on an entry that is turned off leaves the width', (
    tester,
  ) async {
    window(tester, 1000);
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: RefractionCollapsibleRail(
            controller: rail,
            railBuilder: (context) => const Material(
              child: Align(
                alignment: Alignment.topCenter,
                child: TextButton(onPressed: null, child: Text('Off')),
              ),
            ),
            child: const SizedBox(),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Off'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(rail.isCollapsed, isFalse);
  });

  testWidgets('a mouse just beside the button presses the button', (
    tester,
  ) async {
    window(tester, 1000);
    await tester.pumpWidget(app(empty: false));
    final edge = tester.getRect(arrow).center;
    await tester.tapAt(
      edge + const Offset(18, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(rail.isCollapsed, isTrue);
  });
}
