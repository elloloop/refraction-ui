import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

import 'line_icon_find.dart';

typedef _Corner = RefractionFloatingPanelCorner;

void main() {
  expectReadableInEveryTheme(
    'an open and a collapsed panel',
    () => SizedBox(
      width: 800,
      height: 400,
      child: Stack(
        children: [
          for (final (corner, collapsed) in [
            (_Corner.topLeft, false),
            (_Corner.bottomRight, true),
          ])
            Positioned.fill(
              child: RefractionFloatingPanel(
                label: 'Call',
                header: const Text('Ada Lovelace'),
                corner: corner,
                collapsed: collapsed,
                child: const Text('Sharing the screen'),
              ),
            ),
        ],
      ),
    ),
  );

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    Future<Material> drawn(
      List<RefractionComponentStyle<dynamic>> styles, [
      RefractionFloatingPanelStyle? style,
    ]) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light().copyWith(componentStyles: styles),
            child: Scaffold(
              body: RefractionFloatingPanel(
                label: 'Call',
                style: style,
                child: const Text('body'),
              ),
            ),
          ),
        ),
      );
      return tester
          .widgetList<Material>(
            find.descendant(
              of: find.byType(RefractionFloatingPanel),
              matching: find.byType(Material),
            ),
          )
          .first;
    }

    final light = RefractionThemeData.light();
    final plain = await drawn(const []);
    expect(plain.color, light.colors.card);
    expect(
      plain.shape,
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(light.radiusLg),
        side: BorderSide(color: light.colors.border),
      ),
    );
    const brand = [
      RefractionFloatingPanelStyle(
        background: themed,
        borderRadius: BorderRadius.zero,
        borderWidth: 0,
      ),
    ];
    final branded = await drawn(brand);
    expect(branded.color, themed);
    expect(branded.shape, const RoundedRectangleBorder());
    final corrected = await drawn(
      brand,
      const RefractionFloatingPanelStyle(background: own),
    );
    expect(corrected.color, own);
    expect(corrected.shape, const RoundedRectangleBorder());
  });

  final moves = <_Corner>[];
  final folds = <bool>[];
  setUp(() {
    moves.clear();
    folds.clear();
  });

  Widget app(
    Widget panel, {
    TextDirection direction = TextDirection.ltr,
    double scale = 1,
    bool still = false,
  }) => MaterialApp(
    builder: (context, app) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(scale),
        disableAnimations: still,
      ),
      child: Directionality(
        textDirection: direction,
        child: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: app!,
        ),
      ),
    ),
    home: Scaffold(
      body: Stack(
        children: [
          Align(
            child: TextButton(onPressed: () {}, child: const Text('page')),
          ),
          Positioned.fill(child: panel),
        ],
      ),
    ),
  );

  Widget panel({
    _Corner? corner,
    _Corner defaultCorner = _Corner.bottomRight,
    bool? collapsed,
    bool defaultCollapsed = false,
    Widget child = const SizedBox(height: 100, child: TextField()),
    Widget? header = const Text('Ada Lovelace'),
  }) => RefractionFloatingPanel(
    label: 'Call',
    header: header,
    corner: corner,
    defaultCorner: defaultCorner,
    onCornerChanged: moves.add,
    collapsed: collapsed,
    defaultCollapsed: defaultCollapsed,
    onCollapsedChanged: folds.add,
    child: child,
  );

  final window = find
      .descendant(
        of: find.byType(RefractionFloatingPanel),
        matching: find.byType(Material),
      )
      .first;
  final handle = findLineIcon(RefractionIcons.panelGrip);

  Rect rect(WidgetTester tester) => tester.getRect(window);

  Future<void> key(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  List<String> said(WidgetTester tester) => [
    for (final a in tester.takeAnnouncements()) a.message,
  ];

  testWidgets('rests in its corner and leaves the page usable', (tester) async {
    await tester.pumpWidget(app(panel()));
    expect(rect(tester).bottomRight, const Offset(784, 584));
    expect(rect(tester).width, 288);
    expect(find.text('page').hitTestable(), findsOneWidget);
    expect(FocusManager.instance.primaryFocus!.context!.widget, isNot(window));
  });

  testWidgets('dragged, it follows inside the window and snaps to a corner', (
    tester,
  ) async {
    await tester.pumpWidget(app(panel()));
    final start = rect(tester);
    final drag = await tester.startGesture(tester.getCenter(handle));
    await drag.moveBy(const Offset(-30, -30));
    await drag.moveBy(const Offset(-30, -30));
    await tester.pump();
    expect(rect(tester).topLeft.dx, closeTo(start.left - 60, 0.01));
    expect(rect(tester).topLeft.dy, closeTo(start.top - 60, 0.01));
    await drag.moveBy(const Offset(-2000, -2000));
    await tester.pump();
    expect(rect(tester).topLeft, const Offset(16, 16));
    await drag.up();
    await tester.pumpAndSettle();
    expect(rect(tester).topLeft, const Offset(16, 16));
    expect(moves, [_Corner.topLeft]);
    expect(said(tester), ['Panel moved to top left']);

    // A short drag goes back where it was.
    await tester.drag(handle, const Offset(50, 30));
    await tester.pumpAndSettle();
    expect(rect(tester).topLeft, const Offset(16, 16));
    expect(moves, hasLength(1));
  });

  testWidgets('a gesture that is taken away leaves it where it was', (
    tester,
  ) async {
    await tester.pumpWidget(app(panel()));
    final start = rect(tester);
    final press = await tester.startGesture(tester.getCenter(handle));
    await press.cancel();
    await tester.pumpAndSettle();
    final drag = await tester.startGesture(tester.getCenter(handle));
    await drag.moveBy(const Offset(-100, -100));
    await drag.moveBy(const Offset(-100, -100));
    await drag.cancel();
    await tester.pumpAndSettle();
    expect(rect(tester).bottomRight.dx, lessThanOrEqualTo(start.right));
  });

  testWidgets('arrows on the handle move it, and stop at an edge', (
    tester,
  ) async {
    await tester.pumpWidget(app(panel()));
    await tester.tap(handle);
    await tester.pumpAndSettle();
    await key(tester, LogicalKeyboardKey.arrowRight);
    expect(moves, isEmpty);
    await key(tester, LogicalKeyboardKey.arrowUp);
    await key(tester, LogicalKeyboardKey.arrowLeft);
    await key(tester, LogicalKeyboardKey.arrowDown);
    await key(tester, LogicalKeyboardKey.arrowRight);
    expect(moves, [
      _Corner.topRight,
      _Corner.topLeft,
      _Corner.bottomLeft,
      _Corner.bottomRight,
    ]);
    await key(tester, LogicalKeyboardKey.keyA);
    // Alt and Left is how a browser goes back.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await key(tester, LogicalKeyboardKey.arrowLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    expect(moves, hasLength(4));
  });

  testWidgets('the handle and the header have the measures of the web', (
    tester,
  ) async {
    const dots = Color(0xFF112233);
    const words = Color(0xFF445566);
    const corners = BorderRadius.all(Radius.circular(3));
    final colors = RefractionThemeData.minimalLight().colors;
    BoxDecoration fill() =>
        tester
                .widget<Container>(
                  find
                      .ancestor(of: handle, matching: find.byType(Container))
                      .first,
                )
                .decoration!
            as BoxDecoration;
    Color ink(String text) => tester
        .widget<RichText>(
          find.descendant(of: find.text(text), matching: find.byType(RichText)),
        )
        .text
        .style!
        .color!;

    await tester.pumpWidget(app(panel(child: const Text('body'))));
    expect(
      tester.getSize(drawnLineIcon(RefractionIcons.panelGrip)),
      const Size(16, 16),
    );
    expect(tester.widget<RefractionIcon>(handle).color, colors.mutedForeground);
    expect(fill().color!.a, 0);
    expect(ink('Ada Lovelace'), colors.cardForeground);
    expect(
      rect(tester).right -
          tester.getRect(find.byType(RefractionIconButton)).right,
      // The room after the button, and the outline.
      7,
    );
    // The header is as high as the handle, over its line and its outline.
    expect(
      tester.getCenter(handle) - rect(tester).topLeft,
      const Offset(23, 23),
    );
    await hover(tester, handle);
    expect(
      tester.widget<RefractionIcon>(handle).color,
      colors.accentForeground,
    );
    expect(fill().color, colors.accent);

    await tester.pumpWidget(
      app(
        RefractionFloatingPanel(
          label: 'Call',
          header: const Text('Ada Lovelace'),
          style: const RefractionFloatingPanelStyle(
            foreground: words,
            handleHoverColor: dots,
            handleBorderRadius: corners,
          ),
          child: const Text('body'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(ink('Ada Lovelace'), words);
    expect(ink('body'), words);
    expect(tester.widget<RefractionIcon>(handle).color, dots);
    expect(fill().borderRadius, corners);
  });

  testWidgets('a finger on the handle shows no focus ring, a key does', (
    tester,
  ) async {
    Decoration? ring() => tester
        .widget<Container>(
          find.ancestor(of: handle, matching: find.byType(Container)).first,
        )
        .foregroundDecoration;
    await tester.pumpWidget(app(panel()));
    await tester.tap(handle);
    await tester.pumpAndSettle();
    expect(ring(), isNull);
    await key(tester, LogicalKeyboardKey.arrowUp);
    expect(moves, [_Corner.topRight]);
    expect(ring(), isNotNull);
  });

  testWidgets('a field in the body keeps its arrows', (tester) async {
    await tester.pumpWidget(app(panel()));
    await tester.enterText(find.byType(TextField), 'ab');
    await key(tester, LogicalKeyboardKey.arrowLeft);
    await key(tester, LogicalKeyboardKey.arrowUp);
    expect(moves, isEmpty);
    expect(
      tester
          .widget<EditableText>(find.byType(EditableText))
          .controller
          .selection
          .extentOffset,
      0,
    );
  });

  testWidgets('a screen reader hears a name and can move it', (tester) async {
    await tester.pumpWidget(app(panel()));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Call')),
      isSemantics(label: 'Call'),
    );
    final node = tester.getSemantics(find.bySemanticsLabel('Move panel'));
    expect(node, isSemantics(isButton: true, label: 'Move panel'));
    final ids = node.getSemanticsData().customSemanticsActionIds!;
    final actions = [
      for (final id in ids) CustomSemanticsAction.getAction(id)!.label,
    ];
    expect(actions, [
      'Move to top left',
      'Move to top right',
      'Move to bottom left',
    ]);
    tester.binding.performSemanticsAction(
      SemanticsActionEvent(
        type: SemanticsAction.customAction,
        viewId: tester.view.viewId,
        nodeId: node.id,
        arguments: ids.first,
      ),
    );
    await tester.pumpAndSettle();
    expect(moves, [_Corner.topLeft]);
  });

  testWidgets('is as high as the web panel, outline and lines counted', (
    tester,
  ) async {
    await tester.pumpWidget(app(panel(child: const Text('body'))));
    final body = tester.getSize(find.text('body')).height;
    // Outline, header, line under it, body, outline.
    expect(rect(tester).height, 1 + 44 + 1 + body + 1);
    expect(rect(tester).width, 288);
    await tester.tap(findLineIcon(RefractionIcons.panelChevronDown));
    await tester.pumpAndSettle();
    expect(rect(tester).height, 1 + 44 + 1);
  });

  testWidgets('is a region whose button says whether it is open', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app(panel()));
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('^Call'))),
      isSemantics(role: SemanticsRole.region),
    );
    expect(
      tester.getSemantics(find.byType(RefractionIconButton)),
      isSemantics(
        label: 'Collapse panel',
        isButton: true,
        hasExpandedState: true,
        isExpanded: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('collapses and expands, keeping the body', (tester) async {
    await tester.pumpWidget(app(panel()));
    await tester.enterText(find.byType(TextField), 'kept');
    final open = rect(tester);
    await tester.tap(findLineIcon(RefractionIcons.panelChevronDown));
    await tester.pumpAndSettle();
    expect(rect(tester).height, lessThan(open.height));
    expect(rect(tester).bottomRight, open.bottomRight);
    expect(find.text('kept'), findsNothing);
    await tester.tap(findLineIcon(RefractionIcons.panelChevronUp));
    await tester.pumpAndSettle();
    expect(find.text('kept'), findsOneWidget);
    expect(folds, [true, false]);
  });

  testWidgets('a kept corner and fold are the owner\'s', (tester) async {
    await tester.pumpWidget(
      app(panel(corner: _Corner.topLeft, collapsed: true, header: null)),
    );
    await tester.tap(findLineIcon(RefractionIcons.panelChevronUp));
    await tester.tap(handle);
    await key(tester, LogicalKeyboardKey.arrowRight);
    expect(folds, [false]);
    expect(moves, [_Corner.topRight]);
    expect(rect(tester).left, 16);
    expect(said(tester), isEmpty);
    await tester.pumpWidget(
      app(panel(corner: _Corner.topRight, collapsed: true)),
    );
    await tester.pumpAndSettle();
    expect(rect(tester).right, 784);
    expect(said(tester), ['Panel moved to top right']);
  });

  testWidgets('glides to a corner, or jumps without animations', (
    tester,
  ) async {
    for (final still in [false, true]) {
      await tester.pumpWidget(
        app(panel(corner: _Corner.topLeft), still: still),
      );
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        app(panel(corner: _Corner.topRight), still: still),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(rect(tester).right, still ? 784 : lessThan(784));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('its style says how long it glides', (tester) async {
    Widget at(_Corner corner) => app(
      RefractionFloatingPanel(
        label: 'Call',
        corner: corner,
        style: const RefractionFloatingPanelStyle(
          duration: Duration(milliseconds: 600),
        ),
        child: const Text('body'),
      ),
    );
    await tester.pumpWidget(at(_Corner.topLeft));
    await tester.pumpWidget(at(_Corner.topRight));
    await tester.pump(const Duration(milliseconds: 400));
    expect(rect(tester).right, lessThan(784));
    await tester.pumpAndSettle();
    expect(rect(tester).right, 784);
  });

  testWidgets('stays inside a small window with large text, right to left', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(240, 200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        panel(
          defaultCorner: _Corner.topLeft,
          child: Text('A long body that has to scroll in here. ' * 4),
        ),
        direction: TextDirection.rtl,
        scale: 3,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(rect(tester).left, 16);
    expect(rect(tester).right, lessThanOrEqualTo(224));
    expect(rect(tester).bottom, lessThanOrEqualTo(184));
    // There is no room to move sideways, so a drag keeps it there.
    await tester.drag(handle, const Offset(100, 0));
    await tester.pumpAndSettle();
    expect(rect(tester).left, 16);
  });

  testWidgets('handle hover fade honors theme motionDuration', (tester) async {
    const custom = Duration(milliseconds: 320);
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.light().copyWith(motionDuration: custom),
          child: Scaffold(body: panel(child: const Text('Body'))),
        ),
      ),
    );
    final containers = tester
        .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
        .where((c) => c.duration == custom);
    expect(containers, isNotEmpty);
  });
}
