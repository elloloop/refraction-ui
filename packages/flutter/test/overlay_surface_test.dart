import 'dart:ui' show SemanticsRole;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/overlay_surface.dart';

import 'widget_test_helper.dart';

void main() {
  Future<void> open(
    WidgetTester tester, {
    Widget? content,
    Size size = const Size(800, 600),
    EdgeInsets padding = EdgeInsets.zero,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.view.padding = FakeViewPadding(top: padding.top);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      themed(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => RefractionDialog.show<void>(
              context: context,
              title: const Text('Title'),
              content: content ?? const Text('Content'),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  bool hasFocus(WidgetTester tester, Finder within) {
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused == null) return false;
    var found = false;
    final target = tester.element(within);
    focused.visitAncestorElements((element) {
      found = element == target;
      return !found;
    });
    return found;
  }

  testWidgets('a screen reader hears of a dialog named by its title', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await open(tester);
    final dialog = find.byWidgetPredicate(
      (widget) =>
          widget is Semantics && widget.properties.role == SemanticsRole.dialog,
    );
    expect(dialog, findsOneWidget);
    final node = tester.getSemantics(dialog);
    expect(node.label, 'Title');
    expect(node.flagsCollection.namesRoute, isTrue);
    expect(node.flagsCollection.scopesRoute, isTrue);
    semantics.dispose();
  });

  testWidgets('the first thing in it gets the focus, which stays inside', (
    tester,
  ) async {
    await open(
      tester,
      content: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(key: Key('first')),
          TextField(key: Key('second')),
        ],
      ),
    );
    expect(hasFocus(tester, find.byKey(const Key('first'))), isTrue);
    for (var i = 0; i < 6; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(hasFocus(tester, find.byType(Dialog)), isTrue, reason: '$i');
    }
  });

  testWidgets('what asks for the focus gets it', (tester) async {
    await open(
      tester,
      content: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(key: Key('first')),
          TextField(key: Key('second'), autofocus: true),
        ],
      ),
    );
    expect(hasFocus(tester, find.byKey(const Key('second'))), isTrue);
  });

  testWidgets('it goes at once', (tester) async {
    await open(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    await tester.pump();
    expect(find.text('Title'), findsNothing);
  });

  testWidgets('it stays clear of what the device covers', (tester) async {
    await open(
      tester,
      size: const Size(390, 600),
      padding: const EdgeInsets.only(top: 60),
      content: const SizedBox(height: 2000),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getRect(find.text('Title')).top, greaterThan(60 + 16));
  });

  testWidgets('its edge is part of its width', (tester) async {
    await open(tester);
    final box = tester.getRect(
      find
          .descendant(of: find.byType(Dialog), matching: find.byType(Material))
          .first,
    );
    final title = tester.getRect(find.text('Title'));
    final data = RefractionThemeData.minimalLight();
    expect(box.width, 512);
    expect(title.left - box.left, data.cardPadding + data.borderWidth);
  });

  testWidgets('stacked actions are tabbed and read in the order given', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 800);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      themed(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => RefractionDialog.show<void>(
              context: context,
              title: const Text('Title'),
              actions: [
                TextButton(onPressed: () {}, child: const Text('Cancel')),
                TextButton(onPressed: () {}, child: const Text('Save')),
              ],
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    // The last one is drawn on top.
    expect(
      tester.getCenter(find.text('Save')).dy,
      lessThan(tester.getCenter(find.text('Cancel')).dy),
    );
    final read = tester.semantics
        .simulatedAccessibilityTraversal()
        .map((node) => node.label)
        .where((label) => label == 'Cancel' || label == 'Save');
    expect(read, ['Cancel', 'Save']);
    handle.dispose();
  });

  testWidgets('balanced lines say beforehand the size that they take', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        const Center(
          child: SizedBox(
            width: 200,
            child: Align(
              child: BalancedLines(
                child: Text(
                  'A title that is long enough to take two lines',
                  style: TextStyle(fontSize: 14),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final box = tester.renderObject<RenderBox>(find.byType(BalancedLines));
    expect(box.size.width, lessThan(200));
    expect(box.getDryLayout(const BoxConstraints(maxWidth: 200)), box.size);
  });

  testWidgets(
    'balanced lines stand where they are aligned in a stretched box',
    (tester) async {
      const words = 'A title that is long enough to take two lines';
      for (final (align, direction, left) in [
        (TextAlign.center, TextDirection.ltr, 0.5),
        (TextAlign.start, TextDirection.ltr, 0.0),
        (TextAlign.start, TextDirection.rtl, 1.0),
        (TextAlign.end, TextDirection.ltr, 1.0),
      ]) {
        await tester.pumpWidget(
          themed(
            Center(
              child: Directionality(
                textDirection: direction,
                child: SizedBox(
                  width: 200,
                  child: BalancedLines(
                    child: Text(
                      words,
                      textAlign: align,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        final box = tester.getRect(find.byType(BalancedLines));
        final text = tester.getRect(find.text(words));
        expect(box.width, 200);
        expect(text.width, lessThan(200));
        expect(
          text.left - box.left,
          moreOrLessEquals((box.width - text.width) * left),
          reason: '$align $direction',
        );
      }
    },
  );
}
