import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

void main() {
  Widget buildAppShell({
    Widget? header,
    Widget? footer,
    Widget? leftSidebar,
    Widget? rightSidebar,
    required Widget content,
    double mobileBreakpoint = 768.0,
    bool isLeftSidebarOpen = false,
    bool isRightSidebarOpen = false,
    ValueChanged<bool>? onLeftSidebarOpenChanged,
    ValueChanged<bool>? onRightSidebarOpenChanged,
    bool headerBesideSidebar = false,
    bool leftSidebarCollapsed = false,
    double leftSidebarWidth = 280,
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
      ); // Tap outside the 280px left sidebar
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
      const Rect.fromLTWH(0, 56, 280, 744),
    );

    await pump(beside: true);
    expect(
      tester.getRect(find.byKey(header)),
      const Rect.fromLTWH(280, 0, 720, 56),
    );
    expect(
      tester.getRect(find.byKey(left)),
      const Rect.fromLTWH(0, 0, 280, 800),
    );
    expect(
      tester.getRect(find.byKey(right)),
      const Rect.fromLTWH(720, 56, 280, 744),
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
      double width = 280,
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
      expect(tester.getSize(page).width, 1000 - 72);
      expect(tester.getSize(find.byType(RefractionSidebar)).width, 72);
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
            allOf(greaterThan(1000 - 280), lessThan(1000 - 72)),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(tester.getSize(page).width, 1000 - (collapsed ? 72 : 280));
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
      expect(tester.getSize(find.byType(RefractionSidebar)).width, 280);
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
        colors.background,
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
        ); // Tap outside the 280px sidebar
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
