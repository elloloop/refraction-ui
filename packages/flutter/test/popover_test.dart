import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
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
      content: const Padding(
        padding: EdgeInsets.all(16),
        child: Text('Only people with the link can open it.'),
      ),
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
        expect(panel.width, 250, reason: reason);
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
