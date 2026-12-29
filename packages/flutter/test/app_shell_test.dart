import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

import 'line_icon_find.dart';

void main() {
  testWidgets('a listener alone leaves the drawer to the shell', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(400, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final told = <bool>[];
    await tester.pumpWidget(
      themed(
        RefractionAppShell(
          header: const RefractionAppShellHeader(),
          leftSidebar: const Text('Menu'),
          onLeftSidebarOpenChanged: told.add,
          content: const Text('Page'),
        ),
      ),
    );
    final closed = tester.getTopLeft(find.text('Menu', skipOffstage: false));
    await tester.tap(find.bySemanticsLabel('Toggle sidebar'));
    await tester.pumpAndSettle();
    expect(told, [true]);
    expect(tester.getTopLeft(find.text('Menu')), isNot(closed));
  });

  testWidgets('its sidebars are landmarks and its text is that around it', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    tester.view
      ..physicalSize = const Size(1200, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late TextStyle text;
    await tester.pumpWidget(
      themed(
        DefaultTextStyle(
          style: const TextStyle(fontSize: 19, height: 1.5),
          child: RefractionAppShell(
            leftSidebar: const Text('Menu'),
            rightSidebar: const Text('Aside'),
            footerBesideSidebar: true,
            footer: const SizedBox(
              key: Key('footer'),
              width: double.infinity,
              height: 20,
            ),
            content: Builder(
              builder: (context) {
                text = DefaultTextStyle.of(context).style;
                return const Text('Page');
              },
            ),
          ),
        ),
      ),
    );
    expect(text.fontSize, 19);
    expect(find.semantics.byLabel('Sidebar'), findsOne);
    expect(find.semantics.byLabel('Secondary'), findsOne);
    expect(tester.getTopLeft(find.byKey(const Key('footer'))).dx, 256);
    handle.dispose();
  });

  Widget buildAppShell({
    Widget? header,
    Widget? footer,
    Widget? leftSidebar,
    Widget? rightSidebar,
    required Widget content,
    double mobileBreakpoint = 768.0,
    bool? isLeftSidebarOpen,
    bool? isRightSidebarOpen,
    ValueChanged<bool>? onLeftSidebarOpenChanged,
    ValueChanged<bool>? onRightSidebarOpenChanged,
    bool headerBesideSidebar = false,
    bool? leftSidebarCollapsed,
    double leftSidebarWidth = 256,
    TextDirection textDirection = TextDirection.ltr,
    RefractionAppShellStyle? style,
    List<RefractionComponentStyle<dynamic>> themed = const [],
  }) {
    return RefractionTheme(
      data: RefractionThemeData.light().copyWith(componentStyles: themed),
      child: Directionality(
        textDirection: textDirection,
        child: Material(
          child: RefractionAppShell(
            header: header,
            footer: footer,
            leftSidebar: leftSidebar,
            rightSidebar: rightSidebar,
            content: content,
            mobileBreakpoint: mobileBreakpoint,
            isLeftSidebarOpen: isLeftSidebarOpen,
            isRightSidebarOpen: isRightSidebarOpen,
            onLeftSidebarOpenChanged: onLeftSidebarOpenChanged,
            onRightSidebarOpenChanged: onRightSidebarOpenChanged,
            headerBesideSidebar: headerBesideSidebar,
            leftSidebarCollapsed: leftSidebarCollapsed,
            leftSidebarWidth: leftSidebarWidth,
            style: style,
          ),
        ),
      ),
    );
  }

  group('RefractionAppShell', () {
    testWidgets('renders content', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildAppShell(content: const Text('Main Content')),
      );

      expect(find.text('Main Content'), findsOneWidget);
    });

    testWidgets('renders header when provided', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildAppShell(
          header: const Text('Header Widget'),
          content: const Text('Main Content'),
        ),
      );

      expect(find.text('Header Widget'), findsOneWidget);
    });

    testWidgets('renders footer when provided', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildAppShell(
          footer: const Text('Footer Widget'),
          content: const Text('Main Content'),
        ),
      );

      expect(find.text('Footer Widget'), findsOneWidget);
    });

    testWidgets('desktop mode: renders leftSidebar when provided', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1000, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());
      addTearDown(() => tester.view.resetDevicePixelRatio());

      await tester.pumpWidget(
        buildAppShell(
          leftSidebar: const Text('Left Sidebar'),
          content: const Text('Main Content'),
        ),
      );

      expect(find.text('Left Sidebar'), findsOneWidget);
    });

    testWidgets('desktop mode: renders rightSidebar when provided', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1000, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());
      addTearDown(() => tester.view.resetDevicePixelRatio());

      await tester.pumpWidget(
        buildAppShell(
          rightSidebar: const Text('Right Sidebar'),
          content: const Text('Main Content'),
        ),
      );

      expect(find.text('Right Sidebar'), findsOneWidget);
    });

    testWidgets('desktop mode: renders all sidebars and regions', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());
      addTearDown(() => tester.view.resetDevicePixelRatio());

      await tester.pumpWidget(
        buildAppShell(
          header: const Text('Header'),
          footer: const Text('Footer'),
          leftSidebar: const Text('Left Sidebar'),
          rightSidebar: const Text('Right Sidebar'),
          content: const Text('Content'),
        ),
      );

      expect(find.text('Header'), findsOneWidget);
      expect(find.text('Footer'), findsOneWidget);
      expect(find.text('Left Sidebar'), findsOneWidget);
      expect(find.text('Right Sidebar'), findsOneWidget);
      expect(find.text('Content'), findsOneWidget);
    });

    testWidgets('mobile mode: leftSidebar hidden when closed', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());
      addTearDown(() => tester.view.resetDevicePixelRatio());

      await tester.pumpWidget(
        buildAppShell(
          leftSidebar: const Text('Left Sidebar'),
          content: const Text('Content'),
          isLeftSidebarOpen: false,
        ),
      );

      // The widget is in the tree (AnimatedPositioned) but off-screen.
      final sidebarFinder = find.text('Left Sidebar');
      expect(sidebarFinder, findsOneWidget);

      final renderBox = tester.renderObject<RenderBox>(sidebarFinder);
      final offset = renderBox.localToGlobal(Offset.zero);
      expect(offset.dx < 0, true); // It should be off-screen to the left
    });

    testWidgets('mobile mode: leftSidebar visible when opened', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());
      addTearDown(() => tester.view.resetDevicePixelRatio());

      await tester.pumpWidget(
        buildAppShell(
          leftSidebar: const Text('Left Sidebar'),
          content: const Text('Content'),
          isLeftSidebarOpen: true,
        ),
      );

      // Wait for animation
      await tester.pumpAndSettle();

      final sidebarFinder = find.text('Left Sidebar');
      expect(sidebarFinder, findsOneWidget);

      final renderBox = tester.renderObject<RenderBox>(sidebarFinder);
      final offset = renderBox.localToGlobal(Offset.zero);
      expect(offset.dx, 0.0); // It should be on-screen
    });

    testWidgets('mobile mode: rightSidebar visible when opened', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());
      addTearDown(() => tester.view.resetDevicePixelRatio());

      await tester.pumpWidget(
        buildAppShell(
          rightSidebar: const Text('Right Sidebar'),
          content: const Text('Content'),
          isRightSidebarOpen: true,
        ),
      );

      await tester.pumpAndSettle();

      final sidebarFinder = find.text('Right Sidebar');
      expect(sidebarFinder, findsOneWidget);

      final renderBox = tester.renderObject<RenderBox>(sidebarFinder);
      final offset = renderBox.localToGlobal(Offset.zero);
      expect(offset.dx > 0, true); // It should be on the right side
    });

    testWidgets('mobile mode: tapping overlay closes sidebars with callbacks', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());
      addTearDown(() => tester.view.resetDevicePixelRatio());

      bool leftClosed = false;
      await tester.pumpWidget(
        buildAppShell(
          leftSidebar: const Text('Left Sidebar'),
          content: const Text('Content'),
          isLeftSidebarOpen: true,
          onLeftSidebarOpenChanged: (val) {
            if (!val) leftClosed = true;
          },
        ),
      );

      await tester.pumpAndSettle();

      // Tap top center (overlay area)
      await tester.tapAt(const Offset(350, 100));
      await tester.pumpAndSettle();

      expect(leftClosed, isTrue);
    });

    testWidgets('mobile mode: tapping overlay closes sidebars internally', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());
      addTearDown(() => tester.view.resetDevicePixelRatio());

      await tester.pumpWidget(
        buildAppShell(
          leftSidebar: const Text('Left Sidebar'),
          content: const Text('Content'),
          isLeftSidebarOpen: true, // initial state
        ),
      );

      await tester.pumpAndSettle();

      final sidebarFinder = find.text('Left Sidebar');
      final renderBoxBefore = tester.renderObject<RenderBox>(sidebarFinder);
      expect(renderBoxBefore.localToGlobal(Offset.zero).dx, 0.0);

      // Tap the overlay to close
      await tester.tapAt(
        const Offset(350, 100),
      ); // Tap outside the 256px left sidebar
      await tester.pumpAndSettle();

      final renderBoxAfter = tester.renderObject<RenderBox>(sidebarFinder);
      expect(renderBoxAfter.localToGlobal(Offset.zero).dx < 0, true);
    });

    testWidgets('AppShell state can be toggled via of(context)', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());
      addTearDown(() => tester.view.resetDevicePixelRatio());

      final GlobalKey key = GlobalKey();

      await tester.pumpWidget(
        buildAppShell(
          leftSidebar: const Text('Left Sidebar'),
          content: Builder(
            key: key,
            builder: (context) {
              return ElevatedButton(
                onPressed: () {
                  RefractionAppShell.of(context)?.toggleLeftSidebar();
                },
                child: const Text('Toggle'),
              );
            },
          ),
        ),
      );

      await tester.pumpAndSettle();

      final sidebarFinder = find.text('Left Sidebar');
      final renderBoxBefore = tester.renderObject<RenderBox>(sidebarFinder);
      expect(renderBoxBefore.localToGlobal(Offset.zero).dx < 0, true);

      // Tap toggle
      await tester.tap(find.text('Toggle'));
      await tester.pumpAndSettle();

      final renderBoxAfter = tester.renderObject<RenderBox>(sidebarFinder);
      expect(renderBoxAfter.localToGlobal(Offset.zero).dx, 0.0);
    });

    testWidgets('AppShell state can toggle right sidebar via of(context)', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());
      addTearDown(() => tester.view.resetDevicePixelRatio());

      final GlobalKey key = GlobalKey();

      await tester.pumpWidget(
        buildAppShell(
          rightSidebar: const Text('Right Sidebar'),
          content: Builder(
            key: key,
            builder: (context) {
              return ElevatedButton(
                onPressed: () {
                  RefractionAppShell.of(context)?.toggleRightSidebar();
                },
                child: const Text('Toggle Right'),
              );
            },
          ),
        ),
      );

      await tester.pumpAndSettle();

      final sidebarFinder = find.text('Right Sidebar');
      final renderBoxBefore = tester.renderObject<RenderBox>(sidebarFinder);
      expect(renderBoxBefore.localToGlobal(Offset.zero).dx > 300, true);

      // Tap toggle
      await tester.tap(find.text('Toggle Right'));
      await tester.pumpAndSettle();

      final renderBoxAfter = tester.renderObject<RenderBox>(sidebarFinder);
      expect(
        renderBoxAfter.localToGlobal(Offset.zero).dx < 400,
        true,
      ); // It should move in
    });

    testWidgets('didUpdateWidget updates internal state', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());
      addTearDown(() => tester.view.resetDevicePixelRatio());

      final stateValue = ValueNotifier<bool>(false);

      await tester.pumpWidget(
        ValueListenableBuilder<bool>(
          valueListenable: stateValue,
          builder: (context, isOpen, _) {
            return buildAppShell(
              leftSidebar: const Text('Left Sidebar'),
              content: const Text('Content'),
              isLeftSidebarOpen: isOpen,
            );
          },
        ),
      );

      await tester.pumpAndSettle();

      final sidebarFinder = find.text('Left Sidebar');
      expect(
        tester
                .renderObject<RenderBox>(sidebarFinder)
                .localToGlobal(Offset.zero)
                .dx <
            0,
        true,
      );

      // Update state
      stateValue.value = true;
      await tester.pumpAndSettle();

      expect(
        tester
            .renderObject<RenderBox>(sidebarFinder)
            .localToGlobal(Offset.zero)
            .dx,
        0.0,
      );
    });

    testWidgets('overlay is absent on desktop', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());
      addTearDown(() => tester.view.resetDevicePixelRatio());

      await tester.pumpWidget(
        buildAppShell(
          leftSidebar: const Text('Left Sidebar'),
          content: const Text('Content'),
          isLeftSidebarOpen:
              true, // Setting this should not cause an overlay on desktop
        ),
      );

      await tester.pumpAndSettle();

      // Check for IgnorePointer covering the screen, overlay only exists on mobile
      final overlayFinder = find.byWidgetPredicate(
        (widget) => widget is IgnorePointer && widget.ignoring == false,
      );
      expect(overlayFinder, findsNothing);
    });
  });

  void window(WidgetTester tester, double width) {
    tester.view
      ..physicalSize = Size(width, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('the header stands above the sidebar, or beside it', (
    tester,
  ) async {
    const left = ValueKey('left');
    const right = ValueKey('right');
    const header = ValueKey('header');
    Future<void> pump({required bool beside}) => tester.pumpWidget(
      MaterialApp(
        home: buildAppShell(
          headerBesideSidebar: beside,
          header: const SizedBox(
            key: header,
            height: 56,
            width: double.infinity,
          ),
          leftSidebar: const SizedBox.expand(key: left),
          rightSidebar: const SizedBox.expand(key: right),
          content: const TextField(),
        ),
      ),
    );

    window(tester, 1000);
    await pump(beside: false);
    expect(
      tester.getRect(find.byKey(header)),
      const Rect.fromLTWH(0, 0, 1000, 56),
    );
    expect(
      tester.getRect(find.byKey(left)),
      const Rect.fromLTWH(0, 56, 256, 744),
    );

    await pump(beside: true);
    expect(
      tester.getRect(find.byKey(header)),
      const Rect.fromLTWH(256, 0, 744, 56),
    );
    expect(
      tester.getRect(find.byKey(left)),
      const Rect.fromLTWH(0, 0, 256, 800),
    );
    expect(
      tester.getRect(find.byKey(right)),
      const Rect.fromLTWH(744, 56, 256, 744),
    );

    await tester.enterText(find.byType(TextField), 'half a sentence');
    tester.view.physicalSize = const Size(400, 800);
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(header)).width, 400);
    expect(find.text('half a sentence'), findsOneWidget);
  });

  group('RefractionAppShell with a collapsed sidebar', () {
    Widget shell({
      required bool collapsed,
      bool open = false,
      double width = 256,
      TextDirection textDirection = TextDirection.ltr,
    }) => MaterialApp(
      home: buildAppShell(
        leftSidebarCollapsed: collapsed,
        leftSidebarWidth: width,
        isLeftSidebarOpen: open,
        textDirection: textDirection,
        leftSidebar: const RefractionSidebar(
          sections: [
            SidebarSection(
              items: [
                SidebarItem(
                  label: 'Orders',
                  href: '/orders',
                  icon: Icon(Icons.inbox),
                ),
              ],
            ),
          ],
        ),
        content: const SizedBox.expand(key: ValueKey('the page')),
      ),
    );
    final page = find.byKey(const ValueKey('the page'));

    testWidgets('it has room for icons, and its sidebar shows only those', (
      tester,
    ) async {
      window(tester, 1000);
      await tester.pumpWidget(shell(collapsed: true));
      expect(tester.getSize(page).width, 1000 - 64);
      expect(tester.getSize(find.byType(RefractionSidebar)).width, 64);
      expect(find.text('Orders'), findsNothing);
      expect(find.byIcon(Icons.inbox), findsOneWidget);
    });

    testWidgets('it gets there within the motion, and nothing overflows', (
      tester,
    ) async {
      window(tester, 1000);
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          shell(collapsed: true, textDirection: direction),
        );
        await tester.pumpAndSettle();
        for (final collapsed in [false, true]) {
          await tester.pumpWidget(
            shell(collapsed: collapsed, textDirection: direction),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 50));
          expect(tester.takeException(), isNull);
          expect(
            tester.getSize(page).width,
            allOf(greaterThan(1000 - 256), lessThan(1000 - 64)),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(tester.getSize(page).width, 1000 - (collapsed ? 64 : 256));
        }
      }
    });

    testWidgets('a width that the app gives holds at once', (tester) async {
      window(tester, 1000);
      await tester.pumpWidget(shell(collapsed: false));
      await tester.pumpWidget(shell(collapsed: false, width: 300));
      expect(tester.getSize(page).width, 700);
    });

    testWidgets('the drawer of a phone keeps the width and the names', (
      tester,
    ) async {
      window(tester, 400);
      await tester.pumpWidget(shell(collapsed: true, open: true));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(RefractionSidebar)).width, 256);
      expect(find.text('Orders'), findsOneWidget);
    });
  });

  group('RefractionAppShell drawer', () {
    final field = GlobalKey();
    Widget phone({
      bool open = false,
      TextDirection textDirection = TextDirection.ltr,
      RefractionAppShellStyle? style,
      List<RefractionComponentStyle<dynamic>> themed = const [],
    }) => MaterialApp(
      home: buildAppShell(
        isLeftSidebarOpen: open,
        textDirection: textDirection,
        style: style,
        themed: themed,
        leftSidebar: TextButton(onPressed: () {}, child: const Text('Orders')),
        rightSidebar: const Text('Details'),
        content: Column(
          children: [
            Builder(
              builder: (context) => TextButton(
                onPressed: RefractionAppShell.of(context)!.toggleLeftSidebar,
                child: const Text('Menu'),
              ),
            ),
            TextField(key: field),
          ],
        ),
      ),
    );
    bool focused(WidgetTester tester, String label) =>
        Focus.of(tester.element(find.text(label))).hasPrimaryFocus;

    testWidgets('a closed one takes neither the keyboard nor a reader', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      window(tester, 400);
      await tester.pumpWidget(phone());
      expect(find.semantics.byLabel('Orders'), findsNothing);
      expect(find.semantics.byLabel('Menu'), findsOne);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      expect(focused(tester, 'Menu'), isTrue);
      handle.dispose();
    });

    testWidgets('an open one takes the focus, Escape closes it and gives the '
        'focus back', (tester) async {
      final handle = tester.ensureSemantics();
      window(tester, 400);
      await tester.pumpWidget(phone());
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Orders')).dx, greaterThan(0));
      expect(focused(tester, 'Menu'), isFalse);
      expect(find.semantics.byLabel('Menu'), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      expect(focused(tester, 'Orders'), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(tester.getTopRight(find.text('Orders')).dx, lessThan(0));
      expect(focused(tester, 'Menu'), isTrue);
      handle.dispose();
    });

    testWidgets('it leaves room beside it on a small phone', (tester) async {
      window(tester, 300);
      await tester.pumpWidget(phone(open: true));
      await tester.pumpAndSettle();
      final drawer = find.ancestor(
        of: find.text('Orders'),
        matching: find.byType(AnimatedPositionedDirectional),
      );
      expect(
        tester
            .getSize(
              find.byWidget(
                tester.widget<AnimatedPositionedDirectional>(drawer).child,
              ),
            )
            .width,
        255,
      );
    });

    testWidgets('from right to left it comes from the right', (tester) async {
      window(tester, 400);
      await tester.pumpWidget(phone(textDirection: TextDirection.rtl));
      expect(tester.getTopLeft(find.text('Orders')).dx, greaterThan(400));
      expect(tester.getTopRight(find.text('Details')).dx, lessThanOrEqualTo(0));
    });

    testWidgets('a window that becomes narrow keeps what is on the page', (
      tester,
    ) async {
      window(tester, 1000);
      await tester.pumpWidget(phone());
      await tester.enterText(find.byKey(field), 'half a sentence');
      tester.view.physicalSize = const Size(400, 800);
      await tester.pumpAndSettle();
      expect(find.text('half a sentence'), findsOneWidget);
    });

    testWidgets('its own style wins over the theme, and the theme over the '
        'tokens', (tester) async {
      window(tester, 400);
      Future<(Color?, Color?)> look([
        List<RefractionComponentStyle<dynamic>> themed = const [],
        RefractionAppShellStyle? own,
      ]) async {
        await tester.pumpWidget(phone(open: true, themed: themed, style: own));
        await tester.pumpAndSettle();
        return (
          tester
              .widget<ModalBarrier>(
                find.descendant(
                  of: find.byType(RefractionAppShell),
                  matching: find.byType(ModalBarrier),
                ),
              )
              .color,
          tester
              .widget<Material>(
                find
                    .ancestor(
                      of: find.byType(TextButton).last,
                      matching: find.byType(Material),
                    )
                    .first,
              )
              .color,
        );
      }

      final colors = RefractionThemeData.light().colors;
      expect(await look(), (
        colors.foreground.withValues(alpha: 0.5),
        colors.sidebarBackground,
      ));
      const themed = <RefractionComponentStyle<dynamic>>[
        RefractionAppShellStyle(
          scrimColor: Color(0x66112233),
          drawerBackground: Color(0xFFEEEEEE),
        ),
      ];
      expect(await look(themed), (
        const Color(0x66112233),
        const Color(0xFFEEEEEE),
      ));
      expect(
        await look(
          themed,
          const RefractionAppShellStyle(drawerBackground: Color(0xFFDDDDDD)),
        ),
        (const Color(0x66112233), const Color(0xFFDDDDDD)),
      );
    });

    expectReadableInEveryTheme(
      'an open drawer',
      () => const SizedBox(
        height: 500,
        child: RefractionAppShell(
          isLeftSidebarOpen: true,
          leftSidebar: Center(child: Text('Orders')),
          content: SizedBox.expand(),
        ),
      ),
      size: const Size(400, 600),
    );
  });

  group('RefractionAppShell parts', () {
    const page = ValueKey('what is on the page');
    RefractionAppShellLayout? layout;

    /// A shell with all its parts, in a window of [width].
    Future<void> pump(
      WidgetTester tester, {
      required double width,
      Widget? leftSidebar = const Text('Orders'),
      bool hideToggle = false,
      double? maxWidth,
      bool collapsible = true,
      bool collapsedOnTablet = false,
      bool collapsed = false,
      ValueChanged<bool>? onCollapsedChanged,
      ValueChanged<bool>? onOpenChanged,
      bool open = false,
      RefractionAppShellStyle? style,
      TextDirection textDirection = TextDirection.ltr,
      bool settle = true,
    }) async {
      window(tester, width);
      await tester.pumpWidget(
        themed(
          direction: textDirection,
          RefractionAppShell(
            style: style,
            leftSidebar: leftSidebar,
            isLeftSidebarOpen: open,
            onLeftSidebarOpenChanged: onOpenChanged,
            leftSidebarCollapsed: collapsed,
            onLeftSidebarCollapsedChanged: onCollapsedChanged,
            leftSidebarCollapsible: collapsible,
            leftSidebarCollapsedOnTablet: collapsedOnTablet,
            header: RefractionAppShellHeader(
              hideToggle: hideToggle,
              child: Builder(
                builder: (context) {
                  layout = RefractionAppShell.layoutOf(context);
                  return TextButton(
                    onPressed: RefractionAppShell.of(
                      context,
                    )!.toggleLeftSidebar,
                    child: const Text('Title'),
                  );
                },
              ),
            ),
            mobileNav: const RefractionAppShellMobileNav(
              children: [Text('Home'), Text('Search')],
            ),
            content: RefractionAppShellContent(
              maxWidth: maxWidth,
              child: const SizedBox(
                key: page,
                width: double.infinity,
                height: 20,
              ),
            ),
          ),
        ),
      );
      if (settle) await tester.pumpAndSettle();
    }

    late final toggle = find.bySemanticsLabel('Toggle sidebar');
    double sidebarStart(WidgetTester tester) =>
        tester.getTopLeft(find.text('Orders')).dx;

    testWidgets('the header of a phone has a button that opens the sidebar', (
      tester,
    ) async {
      await pump(tester, width: 400);
      expect(tester.getSize(find.byType(RefractionAppShellHeader)).height, 56);
      expect(tester.getSize(toggle), const Size(44, 44));
      // The icon and not its box lines up with the page.
      expect(tester.getTopLeft(drawnLineIcon(RefractionIcons.menuWide)).dx, 16);
      expect(
        tester.getSemantics(toggle),
        isSemantics(label: 'Toggle sidebar', isButton: true, isExpanded: false),
      );
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(sidebarStart(tester), 0);
      expect(layout!.leftSidebarOpen, isTrue);

      await pump(tester, width: 400, hideToggle: true);
      expect(toggle, findsNothing);
      await pump(tester, width: 400, leftSidebar: null);
      expect(toggle, findsNothing);
      await pump(tester, width: 1100);
      expect(toggle, findsNothing);
      expect(tester.getSize(find.byType(RefractionAppShellHeader)).height, 56);
    });

    testWidgets('from right to left the button is at the right', (
      tester,
    ) async {
      await pump(tester, width: 400, textDirection: TextDirection.rtl);
      expect(
        tester.getTopRight(drawnLineIcon(RefractionIcons.menuWide)).dx,
        400 - 16,
      );
    });

    testWidgets('the button shows the keyboard and the press', (tester) async {
      await pump(
        tester,
        width: 400,
        style: const RefractionAppShellStyle(
          togglePressedBackground: Color(0xFF112233),
          focusRingColor: Color(0xFF445566),
          duration: Duration(milliseconds: 40),
        ),
      );
      final box = find.ancestor(
        of: findLineIcon(RefractionIcons.menuWide),
        matching: find.byType(AnimatedContainer),
      );
      AnimatedContainer drawn() => tester.widget(box);
      expect(drawn().duration, const Duration(milliseconds: 40));
      final finger = await tester.startGesture(tester.getCenter(toggle));
      await tester.pump(const Duration(milliseconds: 200));
      expect(
        (drawn().decoration! as BoxDecoration).color,
        const Color(0xFF112233),
      );
      await finger.cancel();
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final ring = tester
          .widgetList<Container>(
            find.ancestor(of: box, matching: find.byType(Container)),
          )
          .map((it) => it.foregroundDecoration)
          .whereType<BoxDecoration>()
          .single;
      expect((ring.border! as Border).top.color, const Color(0xFF445566));
    });

    testWidgets('the page has the same room around it, which grows with the '
        'shell', (tester) async {
      for (final (width, gutter) in [(400.0, 16.0), (700.0, 24.0)]) {
        await pump(tester, width: width);
        expect(
          tester.getTopLeft(find.byKey(page)),
          Offset(gutter, 56 + 24),
          reason: '$width',
        );
        expect(tester.getSize(find.byKey(page)).width, width - 2 * gutter);
      }
      await pump(tester, width: 1100);
      expect(tester.getTopLeft(find.byKey(page)).dx, 256 + 32);

      await pump(tester, width: 1256, maxWidth: 600);
      expect(tester.getSize(find.byKey(page)).width, 600 - 2 * 32);
      expect(tester.getCenter(find.byKey(page)).dx, 256 + 500);

      await pump(
        tester,
        width: 400,
        style: const RefractionAppShellStyle(gutter: 8, contentPaddingY: 4),
      );
      expect(tester.getTopLeft(find.byKey(page)), const Offset(8, 56 + 4));
    });

    testWidgets('only a phone has the bar at the bottom', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(tester, width: 400);
      expect(
        tester.getRect(find.byType(RefractionAppShellMobileNav)),
        const Rect.fromLTWH(0, 800 - 56, 400, 56),
      );
      expect(find.semantics.byLabel('Mobile navigation'), findsOne);
      await pump(tester, width: 800);
      expect(find.byType(RefractionAppShellMobileNav), findsNothing);
      handle.dispose();
    });

    testWidgets('beside the page the toggle collapses the sidebar', (
      tester,
    ) async {
      await pump(tester, width: 1100);
      expect(layout!.isDesktop, isTrue);
      await tester.tap(find.text('Title'));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.byKey(page)).dx, 64 + 32);
      expect(layout!.leftSidebarCollapsed, isTrue);
      await tester.tap(find.text('Title'));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.byKey(page)).dx, 256 + 32);
    });

    testWidgets('an app that keeps the state is asked, and can forbid it', (
      tester,
    ) async {
      final asked = <bool>[];
      final opened = <bool>[];
      await pump(
        tester,
        width: 1100,
        onCollapsedChanged: asked.add,
        onOpenChanged: opened.add,
      );
      await tester.tap(find.text('Title'));
      await tester.pumpAndSettle();
      expect(asked, [true]);
      expect(opened, isEmpty);
      expect(tester.getTopLeft(find.byKey(page)).dx, 256 + 32);

      await pump(
        tester,
        width: 1100,
        collapsible: false,
        onCollapsedChanged: asked.add,
      );
      await tester.tap(find.text('Title'));
      await tester.pumpAndSettle();
      expect(asked, [true]);
    });

    testWidgets('a tablet can collapse it by itself, and a wider window gets '
        'back what it had', (tester) async {
      final asked = <bool>[];
      Future<void> at(double width) => pump(
        tester,
        width: width,
        collapsedOnTablet: true,
        onCollapsedChanged: asked.add,
      );
      await at(1100);
      expect(layout!.leftSidebarCollapsed, isFalse);
      await at(800);
      expect(layout!.isTablet, isTrue);
      expect(layout!.leftSidebarCollapsed, isTrue);
      await tester.tap(find.text('Title'));
      await tester.pumpAndSettle();
      expect(layout!.leftSidebarCollapsed, isFalse);
      expect(asked, isEmpty);
      await at(1100);
      expect(layout!.leftSidebarCollapsed, isFalse);
      await at(800);
      expect(layout!.leftSidebarCollapsed, isTrue);
    });

    testWidgets('a drawer is closed when the window gets wide', (tester) async {
      await pump(tester, width: 400, open: true);
      expect(sidebarStart(tester), 0);
      await pump(tester, width: 1100, open: true);
      await pump(tester, width: 400, open: true);
      expect(sidebarStart(tester), lessThan(0));
    });

    testWidgets('a sidebar beside the page has a fill, a line and the text of '
        'the body', (tester) async {
      Future<(Color?, Color?, BorderDirectional)> look([
        RefractionAppShellStyle? style,
      ]) async {
        await pump(tester, width: 1100, style: style);
        final material = tester.widget<Material>(
          find
              .ancestor(
                of: find.text('Orders'),
                matching: find.byType(Material),
              )
              .first,
        );
        final box = tester.widget<DecoratedBox>(
          find
              .ancestor(
                of: find.text('Orders'),
                matching: find.byType(DecoratedBox),
              )
              .first,
        );
        return (
          material.color,
          material.textStyle!.color,
          (box.decoration as BoxDecoration).border! as BorderDirectional,
        );
      }

      final colors = RefractionThemeData.minimalLight().colors;
      expect(await look(), (
        colors.background,
        colors.foreground,
        BorderDirectional(end: BorderSide(color: colors.border)),
      ));
      expect(
        await look(
          const RefractionAppShellStyle(
            sidebarBackground: Color(0xFF111111),
            sidebarForeground: Color(0xFFEEEEEE),
            sidebarBorderColor: Color(0xFF222222),
            borderWidth: 3,
          ),
        ),
        (
          const Color(0xFF111111),
          const Color(0xFFEEEEEE),
          const BorderDirectional(
            end: BorderSide(color: Color(0xFF222222), width: 3),
          ),
        ),
      );
    });

    testWidgets('its motion can be another one, or none', (tester) async {
      await pump(
        tester,
        width: 400,
        style: const RefractionAppShellStyle(
          duration: Duration(milliseconds: 40),
        ),
      );
      final drawer = find.byType(AnimatedPositionedDirectional);
      expect(
        tester.widget<AnimatedPositionedDirectional>(drawer).duration,
        const Duration(milliseconds: 40),
      );
    });

    expectReadableInEveryTheme(
      'a shell with a header, a page and a bar',
      () => const SizedBox(
        height: 600,
        child: RefractionAppShell(
          leftSidebar: Text('Orders'),
          header: RefractionAppShellHeader(child: Text('Title')),
          mobileNav: RefractionAppShellMobileNav(
            children: [Text('Home'), Text('Search')],
          ),
          content: RefractionAppShellContent(child: Text('The page')),
        ),
      ),
      size: const Size(400, 700),
    );
  });

  group('RefractionAppShell Parametric dimensions', () {
    for (var width in [300, 400, 500, 600, 700]) {
      testWidgets('width $width evaluates to mobile mode', (tester) async {
        tester.view.physicalSize = Size(width.toDouble(), 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());
        addTearDown(() => tester.view.resetDevicePixelRatio());

        await tester.pumpWidget(
          buildAppShell(
            leftSidebar: const Text('Left'),
            content: const Text('Content'),
            mobileBreakpoint: 768,
            isLeftSidebarOpen: true,
          ),
        );
        await tester.pumpAndSettle();
        // Tapping overlay should close it, meaning overlay is active
        await tester.tapAt(
          const Offset(290, 100),
        ); // Tap outside the 256px sidebar
        await tester.pumpAndSettle();
        final sidebarFinder = find.text('Left');
        expect(
          tester
                  .renderObject<RenderBox>(sidebarFinder)
                  .localToGlobal(Offset.zero)
                  .dx <
              0,
          true,
        );
      });
    }

    for (var width in [800, 900, 1000, 1200, 1600]) {
      testWidgets('width $width evaluates to desktop mode', (tester) async {
        tester.view.physicalSize = Size(width.toDouble(), 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());
        addTearDown(() => tester.view.resetDevicePixelRatio());

        await tester.pumpWidget(
          buildAppShell(
            leftSidebar: const Text('Left'),
            content: const Text('Content'),
            mobileBreakpoint: 768,
          ),
        );
        await tester.pumpAndSettle();
        final sidebarFinder = find.text('Left');
        expect(
          tester
              .renderObject<RenderBox>(sidebarFinder)
              .localToGlobal(Offset.zero)
              .dx,
          0.0,
        );
      });
    }
  });
}
