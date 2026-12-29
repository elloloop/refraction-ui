import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'opened.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart';

const _content = SizedBox(height: 120, child: Text('Filter by status'));

void main() {
  final content = find.text('Filter by status');

  /// The surface, which is the box that the content fills.
  Finder surface() =>
      find.ancestor(of: content, matching: find.byType(Material)).first;

  Widget at(
    Alignment alignment, {
    RefractionThemeData? theme,
    RefractionPopoverStyle? style,
    TextDirection direction = TextDirection.ltr,
    Widget trigger = const Text('Filters'),
  }) => themed(
    Align(
      alignment: alignment,
      child: RefractionPopover(
        trigger: trigger,
        content: _content,
        style: style,
      ),
    ),
    theme: theme,
    direction: direction,
  );

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.text('Filters'));
    await tester.pumpAndSettle();
  }

  expectReadableInEveryTheme(
    'an open popover',
    () => RefractionPopover(
      trigger: Opened(
        (context) => context
            .findAncestorWidgetOfExactType<OverlayPortal>()!
            .controller
            .show(),
      ),
      content: const Text('Only people with the link can open it.'),
    ),
  );

  testWidgets('a tap opens it, a tap elsewhere closes it', (tester) async {
    await tester.pumpWidget(at(Alignment.center));
    await open(tester);
    expect(content, findsOneWidget);
    await tester.tap(content);
    await tester.pumpAndSettle();
    expect(content, findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(content, findsNothing);
  });

  testWidgets('a button works as its trigger, for a tap and for the keyboard', (
    tester,
  ) async {
    var presses = 0;
    await tester.pumpWidget(
      at(
        Alignment.center,
        trigger: RefractionButton(
          onPressed: () => presses++,
          child: const Text('Filters'),
        ),
      ),
    );
    await open(tester);
    expect(content, findsOneWidget);
    expect(presses, 1);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(content, findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(content, findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(content, findsNothing);
  });

  testWidgets('a screen reader hears whether it is open, and opens it', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var presses = 0;
    for (final (trigger, expected) in [
      (const Text('Filters'), 0),
      (
        RefractionButton(
          onPressed: () => presses++,
          child: const Text('Filters'),
        ),
        1,
      ),
    ]) {
      Matcher spoken({required bool expanded}) => isSemantics(
        label: 'Filters',
        isButton: true,
        hasExpandedState: true,
        isExpanded: expanded,
        hasTapAction: true,
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(at(Alignment.center, trigger: trigger));
      SemanticsNode node() => tester.getSemantics(find.text('Filters'));
      Future<void> tap() async {
        node().owner!.performAction(node().id, SemanticsAction.tap);
        await tester.pumpAndSettle();
      }

      expect(node(), spoken(expanded: false));
      await tap();
      expect(content, findsOneWidget);
      expect(presses, expected);
      expect(node(), spoken(expanded: true));
      await tap();
      expect(content, findsNothing);
      expect(node(), spoken(expanded: false));
    }
    handle.dispose();
  });

  testWidgets('a controller opens and closes it, and hears of the reader', (
    tester,
  ) async {
    final controller = RefractionPopoverController();
    addTearDown(controller.dispose);
    final heard = <bool>[];
    controller.addListener(() => heard.add(controller.isOpen));
    Widget page(RefractionPopoverController? controller) => themed(
      RefractionPopover(
        controller: controller,
        trigger: const Text('Filters'),
        content: _content,
      ),
    );

    controller.open();
    await tester.pumpWidget(page(controller));
    await tester.pumpAndSettle();
    expect(content, findsOneWidget);
    controller.close();
    await tester.pumpAndSettle();
    expect(content, findsNothing);
    controller.toggle();
    await tester.pumpAndSettle();
    expect(content, findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(controller.isOpen, isFalse);
    await open(tester);
    expect(heard, [true, false, true, false, true]);

    // Another one takes its place, and what goes away is not open.
    final other = RefractionPopoverController();
    addTearDown(other.dispose);
    await tester.pumpWidget(page(other));
    await tester.pumpAndSettle();
    expect(content, findsNothing);
    expect(controller.isOpen, isFalse);
    other.open();
    await tester.pumpAndSettle();
    expect(content, findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    expect(other.isOpen, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('it opens below the trigger and never leaves the window', (
    tester,
  ) async {
    const window = Rect.fromLTWH(0, 0, 800, 600);
    for (final direction in TextDirection.values) {
      for (final alignment in [
        Alignment.topLeft,
        Alignment.topRight,
        Alignment.center,
        Alignment.bottomLeft,
        Alignment.bottomRight,
      ]) {
        await tester.pumpWidget(at(alignment, direction: direction));
        await open(tester);
        final trigger = tester.getRect(find.text('Filters'));
        final panel = tester.getRect(surface());
        final reason = '$alignment, $direction';
        expect(window.expandToInclude(panel), window, reason: reason);
        expect(panel.width, 288, reason: reason);
        if (alignment.y == 1) {
          expect(panel.bottom, trigger.top - 8, reason: reason);
        } else {
          expect(panel.top, trigger.bottom + 8, reason: reason);
        }
        await tester.tapAt(const Offset(400, 100));
        await tester.pumpAndSettle();
      }
    }
  });

  testWidgets('it opens on the side it is told to, in line with an edge', (
    tester,
  ) async {
    Future<(Rect, Rect)> opened(
      RefractionPlacement placement,
      RefractionPlacementAlign align, {
      TextDirection direction = TextDirection.ltr,
    }) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        themed(
          RefractionPopover(
            placement: placement,
            align: align,
            sideOffset: 20,
            style: const RefractionPopoverStyle(width: 200),
            trigger: const Text('Filters'),
            content: _content,
          ),
          direction: direction,
        ),
      );
      await open(tester);
      return (tester.getRect(find.text('Filters')), tester.getRect(surface()));
    }

    const align = RefractionPlacementAlign.values;
    var (trigger, panel) = await opened(RefractionPlacement.top, align[1]);
    expect(panel.bottom, trigger.top - 20);
    expect(panel.center.dx, closeTo(trigger.center.dx, 0.01));
    (trigger, panel) = await opened(RefractionPlacement.right, align[0]);
    expect(panel.topLeft, trigger.topRight + const Offset(20, 0));
    (trigger, panel) = await opened(RefractionPlacement.left, align[2]);
    expect(panel.bottomRight, trigger.bottomLeft - const Offset(20, 0));
    (trigger, panel) = await opened(RefractionPlacement.bottom, align[0]);
    expect(panel.topLeft, trigger.bottomLeft + const Offset(0, 20));
    (trigger, panel) = await opened(
      RefractionPlacement.bottom,
      align[0],
      direction: TextDirection.rtl,
    );
    expect(panel.topRight, trigger.bottomRight + const Offset(0, 20));
  });

  testWidgets('the focus goes into it, and back to the trigger', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final heard = <bool>[];
    Widget page({bool focusOnOpen = true, bool returnFocus = true}) => themed(
      RefractionPopover(
        focusOnOpen: focusOnOpen,
        returnFocus: returnFocus,
        onOpenChanged: heard.add,
        semanticLabel: 'Share',
        trigger: RefractionButton(
          onPressed: () {},
          child: const Text('Filters'),
        ),
        content: Builder(
          builder: (context) => RefractionButton(
            onPressed: () => RefractionPopover.close(context),
            child: const Text('Done'),
          ),
        ),
      ),
    );
    bool isOn(String text) =>
        Focus.of(tester.element(find.text(text))).hasFocus;

    await tester.pumpWidget(page());
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(isOn('Done'), isTrue);
    expect(find.bySemanticsLabel('Share'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Done'), findsNothing);
    expect(isOn('Filters'), isTrue);
    expect(heard, [true, false]);

    await tester.pumpWidget(page(focusOnOpen: false));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(isOn('Filters'), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await tester.pumpWidget(page(returnFocus: false));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(isOn('Filters'), isFalse);
    handle.dispose();
  });

  testWidgets('a press outside closes it and still reaches the page', (
    tester,
  ) async {
    var presses = 0;
    await tester.pumpWidget(
      themed(
        Column(
          children: [
            RefractionButton(
              onPressed: () => presses++,
              child: const Text('Save'),
            ),
            const RefractionPopover(
              trigger: Text('Filters'),
              content: _content,
            ),
          ],
        ),
      ),
    );
    await open(tester);
    await tester.tap(find.text('Save'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(presses, 1);
    expect(content, findsNothing);

    // A finger that drags is scrolling, not pressing.
    await open(tester);
    await tester.dragFrom(const Offset(5, 500), const Offset(0, -100));
    await tester.pumpAndSettle();
    expect(content, findsOneWidget);
  });

  testWidgets('it is a dialog, with its edge around the padding', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(at(Alignment.center));
    await open(tester);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.role == SemanticsRole.dialog,
      ),
      findsOneWidget,
    );
    // A pixel of edge and sixteen of room on both sides.
    expect(tester.getSize(surface()).height, 120 + 2 * 17);
    expect(tester.getRect(content).left - tester.getRect(surface()).left, 17);
    handle.dispose();
  });

  testWidgets('open, its trigger still answers the pointer and is named', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(
        RefractionPopover(
          trigger: RefractionButton(
            variant: RefractionButtonVariant.ghost,
            onPressed: () {},
            child: const Text('Filters'),
          ),
          semanticLabel: 'Commands',
          content: _content,
        ),
      ),
    );
    await open(tester);
    await hover(tester, find.text('Filters'));
    // Nothing lies over the trigger, so its button still has the pointer.
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.click,
    );
    expect(find.bySemanticsLabel('Commands'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('higher than the room beside its trigger, it scrolls', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        const RefractionPopover(
          trigger: Text('Filters'),
          content: SizedBox(height: 900, child: Text('Filter by status')),
        ),
      ),
    );
    await open(tester);
    final trigger = tester.getRect(find.text('Filters'));
    final panel = tester.getRect(surface());
    expect(panel.overlaps(trigger), isFalse);
    expect(panel.bottom, lessThanOrEqualTo(600 - 8));
    final before = tester.getTopLeft(content).dy;
    await tester.drag(surface(), const Offset(0, -100));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(content).dy, lessThan(before));
  });

  testWidgets('without closing at a press outside, the page stays in use', (
    tester,
  ) async {
    var presses = 0;
    await tester.pumpWidget(
      themed(
        Column(
          children: [
            RefractionButton(
              onPressed: () => presses++,
              child: const Text('Save'),
            ),
            const RefractionPopover(
              closeOnPressOutside: false,
              trigger: Text('Filters'),
              content: _content,
            ),
          ],
        ),
      ),
    );
    await open(tester);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(presses, 1);
    expect(content, findsOneWidget);
    await open(tester);
    expect(content, findsNothing);
  });

  testWidgets('on a phone it can be a sheet, above the keyboard', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(bottom: 34);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      themed(
        const RefractionPopover(
          sheetOnPhone: true,
          trigger: Text('Filters'),
          content: _content,
        ),
      ),
    );
    await open(tester);
    // Its content stands clear of the home bar.
    expect(
      tester.getRect(surface()),
      // The upper edge takes a pixel of its own.
      const Rect.fromLTRB(0, 800 - 1 - 16 - 120 - 34, 390, 800),
    );
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    expect(tester.getRect(surface()).bottom, 500);
    // Wide again, it opens beside its trigger.
    tester.view.physicalSize = const Size(1000, 800);
    await tester.pumpAndSettle();
    expect(tester.getSize(surface()).width, 288);
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const fromTheme = Color(0xFF445566);
    final plain = RefractionThemeData.minimalLight();
    final data = plain.copyWith(
      componentStyles: const [
        RefractionPopoverStyle(background: fromTheme, width: 301),
      ],
    );
    Future<Material> panel(
      RefractionThemeData theme,
      RefractionPopoverStyle? style,
    ) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(at(Alignment.center, theme: theme, style: style));
      await open(tester);
      return tester.widget(surface());
    }

    expect((await panel(plain, null)).color, plain.colors.popover);
    expect((await panel(data, null)).color, fromTheme);
    expect(tester.getSize(surface()).width, 301);
    final last = await panel(
      data,
      const RefractionPopoverStyle(background: own),
    );
    expect(last.color, own);
    expect(tester.getSize(surface()).width, 301);
  });

  testWidgets('it can go away with its page while it is open', (tester) async {
    await tester.pumpWidget(at(Alignment.center));
    await open(tester);
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });
}
