import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'shown_once.dart';
import 'theme_sweep.dart';

import 'line_icon_find.dart';

void main() {
  /// A page with one button that shows the snackbar, and keeps why it closed.
  Widget page({
    required List<RefractionSnackbarCloseReason> closed,
    String message = 'Item archived',
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = RefractionSnackbar.defaultDuration,
    String dismissLabel = 'Dismiss',
    bool still = false,
    RefractionThemeData? data,
    RefractionSnackbarStyle? style,
    Widget? docked,
  }) {
    return MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: still),
        child: child!,
      ),
      home: RefractionTheme(
        data: data ?? RefractionThemeData.minimalLight(),
        child: Scaffold(
          bottomNavigationBar: docked,
          body: Builder(
            builder: (context) => RefractionButton(
              onPressed: () async {
                closed.add(
                  await RefractionSnackbar.show(
                    context: context,
                    message: message,
                    actionLabel: actionLabel,
                    onAction: onAction,
                    duration: duration,
                    dismissLabel: dismissLabel,
                    style: style,
                  ),
                );
              },
              child: const Text('Archive'),
            ),
          ),
        ),
      ),
    );
  }

  // Far enough for the bar to come in or to leave, and little beside its time.
  const move = Duration(milliseconds: 250);

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.text('Archive'));
    await tester.pump();
    await tester.pump(move);
  }

  Future<void> leave(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(move);
    await tester.pump();
  }

  testWidgets('a long message has the room of the web around it', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 800);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      page(closed: [], message: 'word ' * 40, duration: Duration.zero),
    );
    await open(tester);
    // 14 above and below, and the outline.
    expect(
      tester.getSize(_bar()).height,
      tester.getSize(find.textContaining('word')).height + 30,
    );
  });

  testWidgets('shows the message and closes by itself', (tester) async {
    final closed = <RefractionSnackbarCloseReason>[];
    await tester.pumpWidget(page(closed: closed));
    expect(find.text('Item archived'), findsNothing);

    await open(tester);
    expect(find.text('Item archived'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    expect(find.text('Item archived'), findsOneWidget);
    expect(closed, isEmpty);

    await tester.pump(const Duration(seconds: 1));
    await leave(tester);
    expect(find.text('Item archived'), findsNothing);
    expect(closed, [RefractionSnackbarCloseReason.timeout]);
  });

  testWidgets('lets the page rest while it waits', (tester) async {
    await tester.pumpWidget(page(closed: []));
    await tester.tap(find.text('Archive'));
    await tester.pumpAndSettle();
    expect(find.text('Item archived'), findsOneWidget);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('takes its one action, then closes', (tester) async {
    final closed = <RefractionSnackbarCloseReason>[];
    var restored = 0;
    await tester.pumpWidget(
      page(closed: closed, actionLabel: 'Undo', onAction: () => restored++),
    );
    await open(tester);

    await tester.tap(find.text('Undo'));
    await leave(tester);
    expect(restored, 1);
    expect(closed, [RefractionSnackbarCloseReason.action]);
    expect(find.text('Item archived'), findsNothing);

    // Its time does not close it a second time.
    await tester.pump(const Duration(seconds: 10));
    expect(closed, hasLength(1));
  });

  testWidgets('offers no action without something to do', (tester) async {
    final closed = <RefractionSnackbarCloseReason>[];
    await tester.pumpWidget(page(closed: closed, actionLabel: 'Undo'));
    await open(tester);
    expect(find.text('Undo'), findsNothing);
    await tester.pump(const Duration(seconds: 7));
    await leave(tester);
  });

  testWidgets('is dismissed by its named button', (tester) async {
    final handle = tester.ensureSemantics();
    final closed = <RefractionSnackbarCloseReason>[];
    await tester.pumpWidget(page(closed: closed, dismissLabel: 'Close'));
    await open(tester);

    final dismiss = find.bySemanticsLabel('Close');
    expect(tester.getSemantics(dismiss).flagsCollection.isButton, isTrue);
    await tester.tap(dismiss);
    await leave(tester);
    expect(closed, [RefractionSnackbarCloseReason.dismiss]);
    handle.dispose();
  });

  testWidgets('is announced as it appears', (tester) async {
    final handle = tester.ensureSemantics();
    final closed = <RefractionSnackbarCloseReason>[];
    await tester.pumpWidget(page(closed: closed, duration: Duration.zero));
    await open(tester);

    final bar = tester.getSemantics(
      find.ancestor(
        of: find.text('Item archived'),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Semantics && widget.properties.liveRegion == true,
        ),
      ),
    );
    expect(bar.flagsCollection.isLiveRegion, isTrue);
    handle.dispose();
  });

  testWidgets('stays until it is acted on when given no time', (tester) async {
    final closed = <RefractionSnackbarCloseReason>[];
    await tester.pumpWidget(page(closed: closed, duration: Duration.zero));
    await open(tester);

    await tester.pump(const Duration(minutes: 5));
    expect(find.text('Item archived'), findsOneWidget);
    expect(closed, isEmpty);
  });

  testWidgets('waits while a person points at it', (tester) async {
    // As on a computer, where a pointer shows what it is over.
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    final closed = <RefractionSnackbarCloseReason>[];
    await tester.pumpWidget(page(closed: closed));
    await open(tester);
    await tester.pump(const Duration(seconds: 4));

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('Item archived')));
    await tester.pump(const Duration(seconds: 30));
    expect(find.text('Item archived'), findsOneWidget);

    // The button under the pointer shows that it is.
    final colors = RefractionThemeData.minimalLight().colors;
    final dismiss = findLineIcon(RefractionIcons.snackbarClose);
    Color? ink() => IconTheme.of(tester.element(dismiss)).color;
    expect(ink(), colors.popoverForeground.withValues(alpha: 0.6));
    await mouse.moveTo(tester.getCenter(dismiss));
    // One frame tells the button, and it fades to its color.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(ink(), colors.foreground);

    // Moving away gives it the rest of its time, not all of it again.
    await mouse.moveTo(Offset.zero);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(closed, isEmpty);
    await tester.pump(const Duration(seconds: 1));
    await leave(tester);
    expect(closed, [RefractionSnackbarCloseReason.timeout]);
  });

  testWidgets('waits while the keyboard is inside it', (tester) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    final closed = <RefractionSnackbarCloseReason>[];
    var restored = 0;
    await tester.pumpWidget(
      page(closed: closed, actionLabel: 'Undo', onAction: () => restored++),
    );
    await open(tester);

    // The page's button, then the snackbar's action.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.pump(const Duration(seconds: 30));
    expect(find.text('Item archived'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await leave(tester);
    expect(restored, 1);
    expect(closed, [RefractionSnackbarCloseReason.action]);
  });

  testWidgets('is closed from code', (tester) async {
    // With nothing on screen there is nothing to close.
    RefractionSnackbar.close();

    final closed = <RefractionSnackbarCloseReason>[];
    await tester.pumpWidget(page(closed: closed, duration: Duration.zero));
    await open(tester);
    RefractionSnackbar.close();
    RefractionSnackbar.close();
    await leave(tester);
    expect(find.text('Item archived'), findsNothing);
    expect(closed, [RefractionSnackbarCloseReason.dismiss]);

    // Also before the frame that would have shown it.
    await tester.tap(find.text('Archive'));
    RefractionSnackbar.close();
    await leave(tester);
    await leave(tester);
    expect(find.text('Item archived'), findsNothing);
    expect(closed, hasLength(2));
  });

  testWidgets('gives its place to one shown in the same frame', (tester) async {
    final closed = <String>[];
    await tester.pumpWidget(page(closed: []));
    final context = tester.element(find.text('Archive'));
    for (final message in ['first', 'second', 'third']) {
      RefractionSnackbar.show(
        context: context,
        message: message,
        duration: Duration.zero,
      ).then((reason) => closed.add('$message ${reason.name}'));
    }
    await tester.pump();
    await tester.pump(move);

    expect(find.text('first'), findsNothing);
    expect(find.text('second'), findsNothing);
    expect(find.text('third'), findsOneWidget);
    expect(closed, ['first dismiss', 'second dismiss']);

    RefractionSnackbar.close();
    await leave(tester);
    expect(find.text('third'), findsNothing);
    expect(closed.last, 'third dismiss');
  });

  testWidgets('is dismissed with Escape while the keyboard is inside it', (
    tester,
  ) async {
    final closed = <RefractionSnackbarCloseReason>[];
    await tester.pumpWidget(page(closed: closed, duration: Duration.zero));
    await open(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await leave(tester);
    expect(closed, isEmpty);

    // The page's button, then the snackbar's cross.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await leave(tester);
    expect(closed, [RefractionSnackbarCloseReason.dismiss]);
  });

  testWidgets('takes its time and the size of its cross from its style', (
    tester,
  ) async {
    await tester.pumpWidget(
      page(
        closed: [],
        duration: Duration.zero,
        style: const RefractionSnackbarStyle(
          duration: Duration(seconds: 1),
          dismissSize: 20,
        ),
      ),
    );
    await open(tester);
    final fade = find.ancestor(
      of: find.text('Item archived'),
      matching: find.byType(FadeTransition),
    );
    expect(
      tester.widget<FadeTransition>(fade.first).opacity.value,
      lessThan(1),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(tester.widget<FadeTransition>(fade.first).opacity.value, 1);
    expect(
      tester.getSize(findLineIcon(RefractionIcons.snackbarClose)),
      const Size(20, 20),
    );
  });

  testWidgets('gives its place to the next one', (tester) async {
    final closed = <RefractionSnackbarCloseReason>[];
    await tester.pumpWidget(page(closed: closed));
    await open(tester);
    await open(tester);

    expect(find.text('Item archived'), findsOneWidget);
    expect(closed, [RefractionSnackbarCloseReason.dismiss]);

    await tester.pump(const Duration(seconds: 6));
    await leave(tester);
    expect(closed, [
      RefractionSnackbarCloseReason.dismiss,
      RefractionSnackbarCloseReason.timeout,
    ]);
  });

  testWidgets(
    'spans a narrow screen, and is as wide as its words on a wide one',
    (tester) async {
      final closed = <RefractionSnackbarCloseReason>[];
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(400, 800);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(page(closed: closed, duration: Duration.zero));
      await open(tester);

      final narrow = tester.getRect(_bar());
      expect(narrow.left, 16);
      expect(narrow.right, 400 - 16);
      expect(narrow.bottom, 800 - 16);

      tester.view.physicalSize = const Size(1200, 800);
      await leave(tester);
      final wide = tester.getRect(_bar());
      expect(wide.left, 16);
      expect(wide.width, lessThan(448));

      await tester.pumpWidget(
        page(closed: closed, duration: Duration.zero, message: 'word ' * 80),
      );
      await open(tester);
      expect(tester.getRect(_bar()).width, 448);
    },
  );

  for (final (name, docked) in [
    (
      'bottom nav',
      const RefractionBottomNav(
        tabs: [NavTab(label: 'Home', href: '/')],
      ),
    ),
    (
      'docked tab nav',
      RefractionAdaptiveTabNav(
        items: const [RefractionAdaptiveTabItem(value: 1, label: 'Home')],
        active: 1,
        onSelected: (_) {},
      ),
    ),
  ]) {
    testWidgets('stands above a $name, while there is one', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(400, 800);
      tester.view.padding = const FakeViewPadding(bottom: 34);
      tester.view.viewPadding = const FakeViewPadding(bottom: 34);
      addTearDown(tester.view.reset);
      Future<double> bottomWith(Widget? docked) async {
        await tester.pumpWidget(
          page(closed: [], duration: Duration.zero, docked: docked),
        );
        // What changed is known after the first frame, and moves the bar in
        // the second.
        await tester.pump();
        return tester.getRect(_bar()).bottom;
      }

      await tester.pumpWidget(
        page(closed: [], duration: Duration.zero, docked: docked),
      );
      await open(tester);
      final top = tester.getTopLeft(find.byWidget(docked)).dy;
      expect(top, lessThan(800 - 34));
      expect(tester.getRect(_bar()).bottom, top - 16);

      // Over the keyboard, which covers the docked bar.
      tester.view.padding = FakeViewPadding.zero;
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      expect(await bottomWith(docked), 800 - 300 - 16);
      tester.view.viewInsets = FakeViewPadding.zero;
      tester.view.padding = const FakeViewPadding(bottom: 34);

      expect(await bottomWith(null), 800 - 34 - 16);
      expect(await bottomWith(docked), top - 16);

      // A page over this one hides the docked bar.
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.push(
        MaterialPageRoute<void>(builder: (_) => const SizedBox.expand()),
      );
      await tester.pumpAndSettle();
      expect(tester.getRect(_bar()).bottom, 800 - 34 - 16);
      navigator.pop();
      await tester.pumpAndSettle();
      expect(tester.getRect(_bar()).bottom, top - 16);
    });
  }

  testWidgets('appears at once for a person who asked for less motion', (
    tester,
  ) async {
    final closed = <RefractionSnackbarCloseReason>[];
    await tester.pumpWidget(page(closed: closed, still: true));
    await tester.tap(find.text('Archive'));
    await tester.pump();
    await tester.pump();

    final fade = tester.widget<FadeTransition>(
      find
          .ancestor(
            of: find.text('Item archived'),
            matching: find.byType(FadeTransition),
          )
          .first,
    );
    expect(fade.opacity.value, 1);
    await tester.pump(const Duration(seconds: 7));
    await leave(tester);
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    final data = RefractionThemeData.light().copyWith(
      componentStyles: const [
        RefractionSnackbarStyle(
          background: themed,
          borderRadius: BorderRadius.zero,
          borderWidth: 0,
          actionColor: themed,
        ),
      ],
    );
    for (final (style, color) in [
      (null, themed),
      (const RefractionSnackbarStyle(background: own), own),
    ]) {
      await tester.pumpWidget(
        page(
          closed: [],
          duration: Duration.zero,
          actionLabel: 'Undo',
          onAction: () {},
          data: data,
          style: style,
        ),
      );
      await open(tester);
      await tester.pump();
      final box = tester.widget<Container>(_bar()).decoration! as BoxDecoration;
      expect(box.color, color);
      expect(box.borderRadius, BorderRadius.zero);
      expect(box.border, isNull);
      expect(
        DefaultTextStyle.of(tester.element(find.text('Undo'))).style.color,
        themed,
      );
    }
  });

  expectReadableInEveryTheme(
    'a snackbar',
    () => ShownOnce(
      show: (context) => RefractionSnackbar.show(
        context: context,
        message: 'Item archived',
        actionLabel: 'Undo',
        onAction: () {},
        duration: Duration.zero,
      ),
    ),
  );

  testWidgets('Tab comes to it, and dismissing it gives the focus back', (
    tester,
  ) async {
    final closed = <RefractionSnackbarCloseReason>[];
    await tester.pumpWidget(
      page(closed: closed, actionLabel: 'Undo', onAction: () {}),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final opener = FocusManager.instance.primaryFocus;
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.pump(move);
    bool onUndo() => Focus.of(tester.element(find.text('Undo'))).hasFocus;
    for (var i = 0; i < 4 && !onUndo(); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(onUndo(), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await leave(tester);
    expect(closed, [RefractionSnackbarCloseReason.dismiss]);
    expect(FocusManager.instance.primaryFocus, opener);
  });

  testWidgets('its action runs once, however often it is pressed', (
    tester,
  ) async {
    var runs = 0;
    await tester.pumpWidget(
      page(closed: [], actionLabel: 'Undo', onAction: () => runs++),
    );
    await open(tester);
    await tester.tap(find.text('Undo'));
    await tester.tap(find.text('Undo'), warnIfMissed: false);
    await leave(tester);
    expect(runs, 1);
    expect(find.text('Undo'), findsNothing);
  });

  testWidgets('a line of it is 20 high, and it is a status', (tester) async {
    await tester.pumpWidget(page(closed: []));
    await open(tester);
    expect(tester.getSize(find.text('Item archived')).height, 20);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.role == SemanticsRole.status,
      ),
      findsOneWidget,
    );
  });
}

/// The bar itself: the box with the border, around the message.
Finder _bar() => find
    .ancestor(
      of: find.textContaining(RegExp('archived|word')),
      matching: find.byType(Container),
    )
    .first;
