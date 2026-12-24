import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

void main() {
  /// What a screen reader gets for the whole control.
  final button = find.descendant(
    of: find.byType(RefractionIconButton),
    matching: find.byType(MergeSemantics),
  );

  final colors = RefractionThemeData.minimalLight().colors;

  Widget app(Widget child, {TextDirection direction = TextDirection.ltr}) =>
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: Directionality(
            textDirection: direction,
            child: Scaffold(body: Center(child: child)),
          ),
        ),
      );

  Future<TestGesture> hover(WidgetTester tester, Finder finder) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(finder));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    return mouse;
  }

  BoxDecoration square(WidgetTester tester) =>
      tester
              .widget<Container>(
                find.descendant(of: button, matching: find.byType(Container)),
              )
              .decoration!
          as BoxDecoration;

  testWidgets('says its name once and is pressed by tap, Enter and Space', (
    tester,
  ) async {
    var presses = 0;
    await tester.pumpWidget(
      app(
        RefractionIconButton(
          icon: const Icon(Icons.search, semanticLabel: 'magnifier'),
          label: 'Search',
          onPressed: () => presses++,
        ),
      ),
    );
    expect(
      tester.getSemantics(button),
      isSemantics(
        label: 'Search',
        isButton: true,
        isEnabled: true,
        hasToggledState: false,
        hasTapAction: true,
      ),
    );
    await tester.tap(find.byType(RefractionIconButton));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(presses, 3);
  });

  testWidgets('a small one still has 44 pixels to hit', (tester) async {
    var presses = 0;
    await tester.pumpWidget(
      app(
        RefractionIconButton(
          icon: const Icon(Icons.search),
          label: 'Search',
          size: RefractionIconButtonSize.xs,
          onPressed: () => presses++,
        ),
      ),
    );
    final whole = find.byType(RefractionIconButton);
    expect(tester.getSize(whole), const Size(44, 44));
    expect(tester.getSize(find.byType(Container)), const Size(28, 28));
    expect(tester.getSize(find.byType(Icon)), const Size(14, 14));
    await tester.tapAt(tester.getTopLeft(whole) + const Offset(2, 2));
    expect(presses, 1);
  });

  testWidgets('takes another icon size and target', (tester) async {
    await tester.pumpWidget(
      app(
        RefractionIconButton(
          icon: const Icon(Icons.search),
          label: 'Search',
          iconSize: 20,
          minTapTarget: 0,
          onPressed: () {},
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(RefractionIconButton)),
      const Size(36, 36),
    );
    expect(tester.getSize(find.byType(Icon)), const Size(20, 20));
  });

  testWidgets('a toggle says whether it is on, and shows it with an outline', (
    tester,
  ) async {
    for (final on in [true, false]) {
      await tester.pumpWidget(
        app(
          RefractionIconButton(
            icon: const Icon(Icons.format_bold),
            label: 'Bold',
            pressed: on,
            onPressed: () {},
          ),
        ),
      );
      expect(
        tester.getSemantics(button),
        isSemantics(label: 'Bold', hasToggledState: true, isToggled: on),
      );
      expect(square(tester).color, on ? colors.accent : Colors.transparent);
      expect(square(tester).border, on ? isNotNull : isNull);
    }
  });

  testWidgets('the tooltip shows under a mouse', (tester) async {
    await tester.pumpWidget(
      app(
        RefractionIconButton(
          icon: const Icon(Icons.search),
          label: 'Search',
          onPressed: () {},
        ),
      ),
    );
    final mouse = await hover(tester, find.byType(RefractionIconButton));
    expect(find.text('Search'), findsOneWidget);
    expect(square(tester).color, colors.accent);
    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text('Search'), findsNothing);
  });

  testWidgets('the tooltip shows with the focus, and Escape hides it', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        RefractionIconButton(
          icon: const Icon(Icons.search),
          label: 'Search',
          onPressed: () {},
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(find.text('Search'), findsOneWidget);
    expect((square(tester).border! as Border).top.color, colors.ring);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Search'), findsNothing);
  });

  testWidgets('the tooltip goes when the focus leaves', (tester) async {
    await tester.pumpWidget(
      app(
        Row(
          children: [
            for (final label in ['Undo', 'Redo'])
              RefractionIconButton(
                icon: const Icon(Icons.undo),
                label: label,
                onPressed: () {},
              ),
          ],
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(find.text('Undo'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(find.text('Undo'), findsNothing);
    expect(find.text('Redo'), findsOneWidget);
  });

  testWidgets('Escape hides the tooltip, then reaches what is around it', (
    tester,
  ) async {
    var escapes = 0;
    await tester.pumpWidget(
      app(
        CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.escape): () => escapes++,
          },
          child: RefractionIconButton(
            icon: const Icon(Icons.search),
            label: 'Search',
            onPressed: () {},
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(escapes, 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(escapes, 1);
  });

  testWidgets('no tooltip when disabled or turned off', (tester) async {
    for (final button in [
      const RefractionIconButton(
        icon: Icon(Icons.undo),
        label: 'Undo',
        onPressed: null,
      ),
      RefractionIconButton(
        icon: const Icon(Icons.undo),
        label: 'Undo',
        showTooltip: false,
        onPressed: () {},
      ),
    ]) {
      await tester.pumpWidget(app(button));
      final mouse = await hover(tester, find.byType(RefractionIconButton));
      expect(find.text('Undo'), findsNothing);
      await mouse.removePointer();
    }
  });

  testWidgets('a disabled one says so and does not take the focus', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const RefractionIconButton(
          icon: Icon(Icons.undo),
          label: 'Undo',
          variant: RefractionButtonVariant.outline,
          onPressed: null,
        ),
      ),
    );
    expect(
      tester.getSemantics(button),
      isSemantics(
        label: 'Undo',
        isButton: true,
        hasEnabledState: true,
        isEnabled: false,
        hasTapAction: false,
      ),
    );
    expect(
      (square(tester).border! as Border).top.color,
      colors.input.withValues(alpha: colors.input.a * 0.5),
    );
    expect(square(tester).color!.a, 0);
  });

  for (final (variant, rest, lit) in [
    (
      RefractionButtonVariant.primary,
      colors.primary,
      colors.primary.withValues(alpha: 0.9),
    ),
    (
      RefractionButtonVariant.destructive,
      colors.destructive,
      colors.destructive.withValues(alpha: 0.9),
    ),
    (
      RefractionButtonVariant.secondary,
      colors.secondary,
      colors.secondary.withValues(alpha: 0.8),
    ),
    (RefractionButtonVariant.outline, Colors.transparent, colors.accent),
    (RefractionButtonVariant.link, Colors.transparent, Colors.transparent),
  ]) {
    testWidgets('${variant.name} has the colours of its button', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          RefractionIconButton(
            icon: const Icon(Icons.add),
            label: 'Add',
            variant: variant,
            onPressed: () {},
          ),
        ),
      );
      expect(square(tester).color, rest);
      await hover(tester, find.byType(RefractionIconButton));
      expect(square(tester).color, lit);
    });
  }

  test('refuses a button without a name', () {
    expect(
      () => RefractionIconButton(
        icon: const Icon(Icons.undo),
        label: ''.trim(),
        onPressed: () {},
      ),
      throwsAssertionError,
    );
  });
}
