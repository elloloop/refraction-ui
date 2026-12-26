import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'opened.dart';
import 'theme_sweep.dart';

void main() {
  for (final side in RefractionSheetSide.values) {
    expectReadableInEveryTheme(
      'a sheet at the ${side.name}',
      () => Opened(
        (context) => RefractionSheet.show<void>(
          context: context,
          side: side,
          showDragHandle: true,
          title: const Text('Filters'),
          description: const Text('Show only what matters now.'),
          content: const Text('Nothing is hidden.'),
          actions: [
            RefractionButton(
              variant: RefractionButtonVariant.outline,
              onPressed: () {},
              child: const Text('Reset'),
            ),
            RefractionButton(onPressed: () {}, child: const Text('Apply')),
          ],
        ),
      ),
    );
  }

  Widget buildApp(Widget child) {
    return RefractionTheme(
      data: RefractionThemeData.light(),
      child: MaterialApp(
        home: Scaffold(body: Builder(builder: (context) => child)),
      ),
    );
  }

  for (final side in RefractionSheetSide.values) {
    group('RefractionSheet - $side', () {
      testWidgets('Opens successfully', (tester) async {
        await tester.pumpWidget(
          buildApp(
            Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () {
                    RefractionSheet.show(
                      context: context,
                      side: side,
                      content: const Text('Sheet Content'),
                    );
                  },
                  child: const Text('Open'),
                );
              },
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(find.text('Sheet Content'), findsOneWidget);
      });

      testWidgets('Renders title and description', (tester) async {
        await tester.pumpWidget(
          buildApp(
            Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () {
                    RefractionSheet.show(
                      context: context,
                      side: side,
                      title: const Text('Sheet Title'),
                      description: const Text('Sheet Description'),
                      content: const Text('Sheet Content'),
                    );
                  },
                  child: const Text('Open'),
                );
              },
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(find.text('Sheet Title'), findsOneWidget);
        expect(find.text('Sheet Description'), findsOneWidget);
      });

      testWidgets('Renders actions', (tester) async {
        await tester.pumpWidget(
          buildApp(
            Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () {
                    RefractionSheet.show(
                      context: context,
                      side: side,
                      content: const Text('Sheet Content'),
                      actions: [const Text('Action 1'), const Text('Action 2')],
                    );
                  },
                  child: const Text('Open'),
                );
              },
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(find.text('Action 1'), findsOneWidget);
        expect(find.text('Action 2'), findsOneWidget);
      });

      testWidgets('Renders drag handle if showDragHandle is true', (
        tester,
      ) async {
        await tester.pumpWidget(
          buildApp(
            Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () {
                    RefractionSheet.show(
                      context: context,
                      side: side,
                      content: const Text('Sheet Content'),
                      showDragHandle: true,
                    );
                  },
                  child: const Text('Open'),
                );
              },
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        // Drag handle is a Container with width 32
        final handleContainer = find.byWidgetPredicate(
          (w) => w is Container && w.constraints?.maxWidth == 32,
        );
        expect(handleContainer, findsOneWidget);
      });

      testWidgets('Dismisses on barrier tap if barrierDismissible is true', (
        tester,
      ) async {
        await tester.pumpWidget(
          buildApp(
            Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () {
                    RefractionSheet.show(
                      context: context,
                      side: side,
                      content: const Text('Sheet Content'),
                      barrierDismissible: true,
                    );
                  },
                  child: const Text('Open'),
                );
              },
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        expect(find.text('Sheet Content'), findsOneWidget);

        // Tap outside the sheet content (barrier)
        Offset tapOffset =
            (side == RefractionSheetSide.left ||
                side == RefractionSheetSide.top)
            ? const Offset(700, 500)
            : const Offset(10, 10);
        await tester.tapAt(tapOffset);
        await tester.pumpAndSettle();

        expect(find.text('Sheet Content'), findsNothing);
      });

      testWidgets(
        'Does not dismiss on barrier tap if barrierDismissible is false',
        (tester) async {
          await tester.pumpWidget(
            buildApp(
              Builder(
                builder: (context) {
                  return ElevatedButton(
                    onPressed: () {
                      RefractionSheet.show(
                        context: context,
                        side: side,
                        content: const Text('Sheet Content'),
                        barrierDismissible: false,
                      );
                    },
                    child: const Text('Open'),
                  );
                },
              ),
            ),
          );

          await tester.tap(find.text('Open'));
          await tester.pumpAndSettle();
          expect(find.text('Sheet Content'), findsOneWidget);

          // Tap outside the sheet content (barrier)
          Offset tapOffset =
              (side == RefractionSheetSide.left ||
                  side == RefractionSheetSide.top)
              ? const Offset(700, 500)
              : const Offset(10, 10);
          await tester.tapAt(tapOffset);
          await tester.pumpAndSettle();

          expect(find.text('Sheet Content'), findsOneWidget);
        },
      );

      testWidgets('Applies custom width and height', (tester) async {
        await tester.pumpWidget(
          buildApp(
            Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () {
                    RefractionSheet.show(
                      context: context,
                      side: side,
                      content: const Text('Sheet Content'),
                      width: 250,
                      height: 350,
                    );
                  },
                  child: const Text('Open'),
                );
              },
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        final container = tester.widget<Container>(
          find.descendant(
            of: find.byType(Material),
            matching: find.byType(Container).first,
          ),
        );

        expect(container.constraints?.maxWidth, 250);
        expect(container.constraints?.maxHeight, 350);
      });

      testWidgets('Dismisses on sufficient drag', (tester) async {
        await tester.pumpWidget(
          buildApp(
            Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () {
                    RefractionSheet.show(
                      context: context,
                      side: side,
                      content: const Text('Sheet Content'),
                      width: 400,
                      height: 400,
                    );
                  },
                  child: const Text('Open'),
                );
              },
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        final sheetCenter = tester.getCenter(find.text('Sheet Content'));
        Offset dragOffset;
        switch (side) {
          case RefractionSheetSide.left:
            dragOffset = const Offset(-250, 0); // Drag left
            break;
          case RefractionSheetSide.right:
            dragOffset = const Offset(250, 0); // Drag right
            break;
          case RefractionSheetSide.top:
            dragOffset = const Offset(0, -250); // Drag up
            break;
          case RefractionSheetSide.bottom:
            dragOffset = const Offset(0, 250); // Drag down
            break;
        }

        await tester.dragFrom(sheetCenter, dragOffset);
        await tester.pumpAndSettle();

        expect(find.text('Sheet Content'), findsNothing);
      });

      testWidgets('Snaps back on insufficient drag', (tester) async {
        await tester.pumpWidget(
          buildApp(
            Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () {
                    RefractionSheet.show(
                      context: context,
                      side: side,
                      content: const Text('Sheet Content'),
                      width: 400,
                      height: 400,
                    );
                  },
                  child: const Text('Open'),
                );
              },
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        final sheetCenter = tester.getCenter(find.text('Sheet Content'));
        Offset dragOffset;
        switch (side) {
          case RefractionSheetSide.left:
            dragOffset = const Offset(-50, 0); // Small drag left
            break;
          case RefractionSheetSide.right:
            dragOffset = const Offset(50, 0); // Small drag right
            break;
          case RefractionSheetSide.top:
            dragOffset = const Offset(0, -50); // Small drag up
            break;
          case RefractionSheetSide.bottom:
            dragOffset = const Offset(0, 50); // Small drag down
            break;
        }

        await tester.dragFrom(sheetCenter, dragOffset);
        await tester.pumpAndSettle();

        expect(find.text('Sheet Content'), findsOneWidget);
      });

      testWidgets('Dismisses on fast fling', (tester) async {
        await tester.pumpWidget(
          buildApp(
            Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () {
                    RefractionSheet.show(
                      context: context,
                      side: side,
                      content: const Text('Sheet Content'),
                      width: 400,
                      height: 400,
                    );
                  },
                  child: const Text('Open'),
                );
              },
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        final sheetCenter = tester.getCenter(find.text('Sheet Content'));
        Offset flingOffset;
        switch (side) {
          case RefractionSheetSide.left:
            flingOffset = const Offset(-50, 0);
            break;
          case RefractionSheetSide.right:
            flingOffset = const Offset(50, 0);
            break;
          case RefractionSheetSide.top:
            flingOffset = const Offset(0, -50);
            break;
          case RefractionSheetSide.bottom:
            flingOffset = const Offset(0, 50);
            break;
        }

        await tester.flingFrom(sheetCenter, flingOffset, 1000);
        await tester.pumpAndSettle();

        expect(find.text('Sheet Content'), findsNothing);
      });

      testWidgets('Respects background color from theme', (tester) async {
        await tester.pumpWidget(
          buildApp(
            Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () {
                    RefractionSheet.show(
                      context: context,
                      side: side,
                      content: const Text('Sheet Content'),
                    );
                  },
                  child: const Text('Open'),
                );
              },
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        final material = tester.widget<Material>(find.byType(Material).last);
        expect(material.color, RefractionThemeData.light().colors.popover);
      });

      testWidgets('Inner container matches background color and border', (
        tester,
      ) async {
        await tester.pumpWidget(
          buildApp(
            Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () {
                    RefractionSheet.show(
                      context: context,
                      side: side,
                      content: const Text('Sheet Content'),
                    );
                  },
                  child: const Text('Open'),
                );
              },
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        final container = tester.widget<Container>(
          find.descendant(
            of: find.byType(Material),
            matching: find.byType(Container).first,
          ),
        );

        final decoration = container.decoration as BoxDecoration;
        expect(decoration.color, RefractionThemeData.light().colors.popover);
        expect(decoration.border, isNotNull);
      });

      testWidgets('Content scroll view is present', (tester) async {
        await tester.pumpWidget(
          buildApp(
            Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () {
                    RefractionSheet.show(
                      context: context,
                      side: side,
                      content: const Text('Sheet Content'),
                    );
                  },
                  child: const Text('Open'),
                );
              },
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(find.byType(SingleChildScrollView), findsOneWidget);
      });
    });
  }

  Future<Container> panel(
    WidgetTester tester, {
    RefractionThemeData? data,
    RefractionSheetStyle? style,
    RefractionSheetSide side = RefractionSheetSide.bottom,
    double? width,
    bool still = false,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: still),
          child: RefractionTheme(
            data: data ?? RefractionThemeData.light(),
            child: app!,
          ),
        ),
        home: Scaffold(
          body: Opened(
            (context) => RefractionSheet.show<void>(
              context: context,
              side: side,
              style: style,
              width: width,
              title: const Text('Title'),
              content: const Text('Sheet Content'),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    if (!still) await tester.pumpAndSettle();
    return tester.widget<Container>(find.byType(Container).first);
  }

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    final light = RefractionThemeData.light();
    BoxDecoration box(Container panel) => panel.decoration! as BoxDecoration;

    var drawn = box(await panel(tester));
    expect(drawn.color, light.colors.popover);
    expect(
      drawn.borderRadius,
      BorderRadius.vertical(top: Radius.circular(light.radiusSheet)),
    );

    final data = light.copyWith(
      componentStyles: const [
        RefractionSheetStyle(background: themed, radius: 5, height: 111),
      ],
    );
    final container = await panel(tester, data: data);
    drawn = box(container);
    expect(drawn.color, themed);
    expect(
      drawn.borderRadius,
      const BorderRadius.vertical(top: Radius.circular(5)),
    );
    expect(container.constraints!.maxHeight, 111);

    drawn = box(
      await panel(
        tester,
        data: data,
        style: const RefractionSheetStyle(background: own),
      ),
    );
    expect(drawn.color, own);
    expect(
      drawn.borderRadius,
      const BorderRadius.vertical(top: Radius.circular(5)),
    );
  });

  testWidgets('on a narrow screen a strip of the page stays in view', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = await panel(tester, side: RefractionSheetSide.right);
    expect(container.constraints!.maxWidth, 360 * 0.85);
  });

  testWidgets('it stays clear of a notch and of the keyboard', (tester) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 40, bottom: 20);
    tester.view.viewInsets = const FakeViewPadding(bottom: 200);
    addTearDown(tester.view.reset);
    await panel(tester, side: RefractionSheetSide.right);
    expect(tester.getTopLeft(find.text('Title')).dy, greaterThan(40));
    await panel(tester);
    expect(tester.getBottomLeft(find.byType(Container).first).dy, 400);
  });

  testWidgets('it is there at once when the system asks for less motion', (
    tester,
  ) async {
    await panel(tester, still: true);
    expect(tester.hasRunningAnimations, isFalse);
    expect(find.text('Sheet Content'), findsOneWidget);
  });

  testWidgets('let go early, it glides back to its edge', (tester) async {
    await panel(tester, side: RefractionSheetSide.right, width: 400);
    final text = find.text('Sheet Content');
    final rest = tester.getTopLeft(text).dx;
    final drag = await tester.startGesture(tester.getCenter(text));
    await drag.moveBy(const Offset(30, 0));
    await drag.moveBy(const Offset(60, 0));
    await tester.pump();
    final pulled = tester.getTopLeft(text).dx;
    expect(pulled, greaterThan(rest + 50));
    // Held still, so that it is no fling.
    await tester.pump(const Duration(seconds: 1));
    await drag.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.getTopLeft(text).dx, inExclusiveRange(rest, pulled));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(text).dx, rest);
  });
}
