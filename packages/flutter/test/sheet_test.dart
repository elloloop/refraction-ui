import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'opened.dart';
import 'theme_sweep.dart';

void main() {
  final bar = find.byWidgetPredicate(
    (widget) => widget is Container && widget.constraints?.maxWidth == 32,
  );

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

  testWidgets('without the overlay the page behind is pressed', (tester) async {
    var presses = 0;
    await tester.pumpWidget(
      buildApp(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => RefractionSheet.show<void>(
                  context: context,
                  withOverlay: false,
                  content: const Text('Sheet Content'),
                ),
                child: const Text('Open'),
              ),
            ),
            ElevatedButton(
              onPressed: () => presses++,
              child: const Text('Behind'),
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Behind'));
    await tester.pumpAndSettle();

    expect(presses, 1);
    expect(find.text('Sheet Content'), findsOneWidget);
  });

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

        final handle = tester.getCenter(bar);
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

        await tester.dragFrom(handle, dragOffset);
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

        final handle = tester.getCenter(bar);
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

        await tester.dragFrom(handle, dragOffset);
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

        final handle = tester.getCenter(bar);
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

        await tester.flingFrom(handle, flingOffset, 1000);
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

  Future<void> open(
    WidgetTester tester, {
    required RefractionSheetSide side,
    required Widget content,
    bool showDragHandle = false,
    bool? closeOnEscape,
    RefractionSheetStyle? style,
    Size size = const Size(800, 600),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        builder: (context, app) =>
            RefractionTheme(data: RefractionThemeData.light(), child: app!),
        home: Scaffold(
          body: Opened(
            (context) => RefractionSheet.show<void>(
              context: context,
              side: side,
              showDragHandle: showDragHandle,
              closeOnEscape: closeOnEscape,
              style: style,
              title: const Text('Title'),
              content: content,
              actions: [
                RefractionButton(onPressed: () {}, child: const Text('Cancel')),
                RefractionButton(onPressed: () {}, child: const Text('Save')),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  final sheet = find.byType(Container).first;

  testWidgets('from the top or the bottom it is as high as what is in it', (
    tester,
  ) async {
    for (final side in [RefractionSheetSide.top, RefractionSheetSide.bottom]) {
      double space(Finder above, Finder below) =>
          tester.getTopLeft(below).dy - tester.getBottomLeft(above).dy;
      const content = SizedBox(key: Key('content'), height: 100);
      await open(tester, side: side, content: content);
      expect(space(find.text('Title'), find.byKey(const Key('content'))), 20);
      expect(
        space(
          find.byKey(const Key('content')),
          find.widgetWithText(RefractionButton, 'Save'),
        ),
        20,
      );
      expect(tester.getSize(sheet).height, inInclusiveRange(200, 260));

      // The page stays in view, and so do the buttons.
      await open(tester, side: side, content: const SizedBox(height: 2000));
      expect(tester.getSize(sheet).height, 600 - 64);
      expect(find.text('Save').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('its handle is on the free edge', (tester) async {
    for (final side in RefractionSheetSide.values) {
      await open(
        tester,
        side: side,
        content: const Text('Content'),
        showDragHandle: true,
      );
      final (panel, handle) = (tester.getRect(sheet), tester.getRect(bar));
      if (side == RefractionSheetSide.top) {
        expect(panel.bottom - handle.bottom, inInclusiveRange(12, 13));
        expect(
          handle.top -
              tester
                  .getBottomLeft(find.widgetWithText(RefractionButton, 'Save'))
                  .dy,
          16,
        );
      } else {
        expect(handle.top - panel.top, inInclusiveRange(12, 13));
        expect(tester.getTopLeft(find.text('Title')).dy - handle.bottom, 16);
      }
    }
  });

  testWidgets('Escape closes it, unless it is told not to', (tester) async {
    for (final closes in [null, false]) {
      await open(
        tester,
        side: RefractionSheetSide.right,
        content: const Text('Content'),
        closeOnEscape: closes,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(
        find.text('Title'),
        closes == null ? findsNothing : findsOneWidget,
      );
    }
  });

  testWidgets('its style sets corners of the side and the room in it', (
    tester,
  ) async {
    const style = RefractionSheetStyle(
      radius: 9,
      radiusSide: 3,
      gap: 40,
      footerGap: 30,
    );
    for (final (side, corner) in [
      (RefractionSheetSide.right, 3.0),
      (RefractionSheetSide.bottom, 9.0),
    ]) {
      await open(
        tester,
        side: side,
        content: const Text('Content'),
        style: style,
      );
      final box = tester.widget<Container>(sheet).decoration! as BoxDecoration;
      expect(
        (box.borderRadius! as BorderRadius).topLeft,
        Radius.circular(corner),
      );
      expect(
        tester.getTopLeft(find.text('Content')).dy -
            tester.getBottomLeft(find.text('Title')).dy,
        40,
      );
      expect(
        tester.getTopLeft(find.widgetWithText(RefractionButton, 'Save')).dx -
            tester
                .getTopRight(find.widgetWithText(RefractionButton, 'Cancel'))
                .dx,
        30,
      );
    }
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
    await open(
      tester,
      side: RefractionSheetSide.right,
      content: const Text('Content'),
      showDragHandle: true,
    );
    final text = find.text('Content');
    final rest = tester.getTopLeft(text).dx;
    final drag = await tester.startGesture(tester.getCenter(bar));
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

  testWidgets('only the handle drags it', (tester) async {
    for (final handle in [false, true]) {
      await open(
        tester,
        side: RefractionSheetSide.right,
        content: const Text('Content'),
        showDragHandle: handle,
      );
      await tester.drag(find.text('Content'), const Offset(300, 0));
      await tester.drag(find.text('Title'), const Offset(300, 0));
      await tester.pumpAndSettle();
      expect(find.text('Content'), findsOneWidget);
    }
  });

  testWidgets('the actions follow the content, at a side too', (tester) async {
    await open(
      tester,
      side: RefractionSheetSide.right,
      content: const SizedBox(key: Key('content'), height: 100),
    );
    expect(
      tester.getTopLeft(find.widgetWithText(RefractionButton, 'Save')).dy -
          tester.getBottomLeft(find.byKey(const Key('content'))).dy,
      20,
    );
  });

  testWidgets('only its free edge has a line', (tester) async {
    for (final side in RefractionSheetSide.values) {
      await open(tester, side: side, content: const Text('Content'));
      final box = tester.widget<Container>(sheet).decoration! as BoxDecoration;
      final border = box.border! as Border;
      expect(
        [
          border.left,
          border.right,
          border.top,
          border.bottom,
        ].where((line) => line != BorderSide.none),
        hasLength(1),
      );
    }
  });

  testWidgets('its content is the text of a page', (tester) async {
    await open(
      tester,
      side: RefractionSheetSide.right,
      content: const Text('Content'),
    );
    final style = tester
        .renderObject<RenderParagraph>(find.text('Content'))
        .text
        .style!;
    expect(style.fontSize, 16);
    expect(style.fontSize! * style.height!, moreOrLessEquals(24));
  });

  testWidgets('the lines of a long title are about as long as each other', (
    tester,
  ) async {
    const title = 'Edit the profile of the team that looks after the harbour';
    tester.view.physicalSize = const Size(390, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, app) =>
            RefractionTheme(data: RefractionThemeData.light(), child: app!),
        home: Scaffold(
          body: Opened(
            (context) => RefractionSheet.show<void>(
              context: context,
              title: const Text(title),
              content: const Text('Content'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final paragraph = tester.renderObject<RenderParagraph>(find.text(title));
    final lines = <double, double>{};
    for (final box in paragraph.getBoxesForSelection(
      const TextSelection(baseOffset: 0, extentOffset: title.length),
    )) {
      lines[box.top] = math.max(lines[box.top] ?? 0, box.right);
    }
    expect(lines.length, greaterThan(1));
    expect(
      lines.values.reduce(math.min),
      greaterThan(lines.values.reduce(math.max) * 0.6),
    );
  });

  testWidgets('it slides in for 300 milliseconds', (tester) async {
    await open(
      tester,
      side: RefractionSheetSide.right,
      content: const Text('Content'),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(Opened));
    unawaited(
      RefractionSheet.show<void>(context: context, content: const Text('More')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 290));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pump(const Duration(milliseconds: 11));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('narrow, Tab goes through the actions in the order given', (
    tester,
  ) async {
    await open(
      tester,
      side: RefractionSheetSide.right,
      content: const Text('Content'),
      size: const Size(400, 700),
    );
    bool focused(String label) =>
        Focus.of(tester.element(find.text(label))).hasFocus;
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(focused('Cancel'), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(focused('Save'), isTrue);
  });

  testWidgets('the body scrolls to within 4 of the room around it', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 800);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.light(),
          child: Builder(
            builder: (context) => TextButton(
              onPressed: () => RefractionSheet.show<void>(
                context: context,
                side: RefractionSheetSide.bottom,
                title: const Text('Terms'),
                content: const SizedBox(height: 2000),
                actions: [
                  TextButton(onPressed: () {}, child: const Text('Accept')),
                ],
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    final body = tester.getRect(find.byType(SingleChildScrollView));
    final accept = tester.getRect(find.widgetWithText(TextButton, 'Accept'));
    expect(accept.top - body.bottom, 16);
  });
}
