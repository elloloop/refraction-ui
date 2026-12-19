import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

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
  }) {
    return MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: still),
        child: child!,
      ),
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(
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

  // Its time runs on the frames, so a test moves the clock by hand: far
  // enough for the bar to come in or to leave, and little beside its time.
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
    final dismiss = find.byIcon(Icons.close);
    expect(tester.widget<Icon>(dismiss).color, colors.mutedForeground);
    await mouse.moveTo(tester.getCenter(dismiss));
    // One frame tells the button, and the next draws it.
    await tester.pump();
    await tester.pump();
    expect(tester.widget<Icon>(dismiss).color, colors.foreground);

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
}

/// The bar itself: the box with the border, around the message.
Finder _bar() => find
    .ancestor(
      of: find.textContaining(RegExp('archived|word')),
      matching: find.byType(Container),
    )
    .first;
