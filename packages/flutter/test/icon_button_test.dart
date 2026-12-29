import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/theme/hsl_color.dart';

import 'theme_sweep.dart';

/// The paint of the tooltip that shows.
BoxDecoration tooltipBox(WidgetTester tester) => tester
    .widgetList<DecoratedBox>(
      find.ancestor(
        of: find.byType(RichText),
        matching: find.byType(DecoratedBox),
      ),
    )
    .map((box) => box.decoration as BoxDecoration)
    .lastWhere((box) => box.color != null);

void main() {
  /// What a screen reader gets for the whole control.
  final button = find.descendant(
    of: find.byType(RefractionIconButton),
    matching: find.byType(MergeSemantics),
  );

  final colors = RefractionThemeData.minimalLight().colors;

  Widget app(
    Widget child, {
    TextDirection direction = TextDirection.ltr,
    RefractionThemeData? data,
  }) => MaterialApp(
    home: RefractionTheme(
      data: data ?? RefractionThemeData.minimalLight(),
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

  /// The colour of the focus ring, which lies over the square.
  Color? ring(WidgetTester tester) {
    final lines = tester
        .widgetList<DecoratedBox>(
          find.descendant(of: button, matching: find.byType(DecoratedBox)),
        )
        .where((box) => box.position == DecorationPosition.foreground);
    final border = (lines.first.decoration as BoxDecoration).border;
    return (border as Border?)?.top.color;
  }

  Color ink(WidgetTester tester) =>
      IconTheme.of(tester.element(find.byType(Icon))).color!;

  expectReadableInEveryTheme(
    'every icon button',
    () => Wrap(
      children: [
        for (final variant in RefractionButtonVariant.values)
          for (final size in RefractionIconButtonSize.values)
            RefractionIconButton(
              icon: const Text('A'),
              label: variant.name,
              variant: variant,
              size: size,
              onPressed: () {},
            ),
        RefractionIconButton(
          icon: const Text('A'),
          label: 'on',
          pressed: true,
          onPressed: () {},
        ),
      ],
    ),
  );

  testWidgets('every icon stands out from its fill, under the pointer too', (
    tester,
  ) async {
    for (final MapEntry(key: name, value: data) in themeSweep.entries) {
      for (final (variant, pressed) in [
        for (final variant in RefractionButtonVariant.values) (variant, null),
        (RefractionButtonVariant.ghost, true),
      ]) {
        await tester.pumpWidget(
          app(
            data: data,
            RefractionIconButton(
              icon: const Icon(Icons.add),
              label: 'Add',
              variant: variant,
              pressed: pressed,
              showTooltip: false,
              onPressed: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        void check(String state) => expect(
          ColorMath.contrast(
            ink(tester),
            Color.alphaBlend(square(tester).color!, data.colors.background),
          ),
          greaterThanOrEqualTo(3),
          reason: '$name, ${variant.name}, $state',
        );
        check('at rest');
        final mouse = await hover(tester, find.byType(RefractionIconButton));
        check('under the pointer');
        await mouse.removePointer();
      }
    }
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    const every = Color(0xFF778899);
    final tokens = RefractionThemeData.minimalLight().copyWith(
      controlHeightMd: 40,
    );
    final everyButton = tokens.copyWith(
      componentStyles: const [RefractionButtonStyle(background: every)],
    );
    final iconButtons = tokens.copyWith(
      componentStyles: const [
        RefractionButtonStyle(
          background: every,
          borderRadius: BorderRadius.zero,
        ),
        RefractionIconButtonStyle(
          button: RefractionButtonStyle(background: themed),
          sizes: {
            RefractionIconButtonSize.md: RefractionIconButtonStyle(
              dimension: 48,
              iconSize: 24,
            ),
          },
        ),
      ],
    );
    for (final (data, style, fill, side, glyph) in [
      (tokens, null, colors.primary, 40.0, 16.0),
      (everyButton, null, every, 40.0, 16.0),
      (iconButtons, null, themed, 48.0, 24.0),
      (
        iconButtons,
        const RefractionIconButtonStyle(
          button: RefractionButtonStyle(background: own),
          iconSize: 20,
        ),
        own,
        48.0,
        // A size's correction wins over what holds for every size.
        20.0,
      ),
    ]) {
      await tester.pumpWidget(
        app(
          data: data,
          RefractionIconButton(
            icon: const Icon(Icons.add),
            label: 'Add',
            variant: RefractionButtonVariant.primary,
            style: style,
            onPressed: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(square(tester).color, fill);
      expect(tester.getSize(find.byType(Container)), Size.square(side));
      expect(tester.getSize(find.byType(Icon)), Size.square(glyph));
    }
    expect(square(tester).borderRadius, BorderRadius.zero);
  });

  testWidgets('what the button itself is given wins over its style', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        RefractionIconButton(
          icon: const Icon(Icons.add),
          label: 'Add',
          iconSize: 18,
          style: const RefractionIconButtonStyle(iconSize: 30),
          onPressed: () {},
        ),
      ),
    );
    expect(tester.getSize(find.byType(Icon)), const Size(18, 18));
  });

  testWidgets('a toggle that is on has colours of its own', (tester) async {
    const fill = Color(0xFF112233);
    const icon = Color(0xFFEEDDCC);
    const edge = Color(0xFF445566);
    await tester.pumpWidget(
      app(
        RefractionIconButton(
          icon: const Icon(Icons.format_bold),
          label: 'Bold',
          pressed: true,
          style: const RefractionIconButtonStyle(
            pressedBackground: fill,
            pressedForeground: icon,
            pressedBorderColor: edge,
          ),
          onPressed: () {},
        ),
      ),
    );
    expect(square(tester).color, fill);
    expect((square(tester).border! as Border).top.color, edge);
    expect(ink(tester), icon);
    // It is on already, so the pointer changes nothing.
    await hover(tester, find.byType(RefractionIconButton));
    expect(square(tester).color, fill);
  });

  testWidgets('a fill fades in without a flash of grey', (tester) async {
    await tester.pumpWidget(
      app(
        RefractionIconButton(
          icon: const Icon(Icons.search),
          label: 'Search',
          onPressed: () {},
        ),
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.byType(RefractionIconButton)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final halfway = square(tester).color!;
    expect(halfway.a, inExclusiveRange(0, 1));
    expect(halfway.withValues(alpha: 1), colors.accent);
    await tester.pumpAndSettle();
  });

  testWidgets('a shadow lies around a fill one can see through, not under it', (
    tester,
  ) async {
    const boundary = Key('boundary');
    await tester.pumpWidget(
      app(
        RepaintBoundary(
          key: boundary,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: RefractionIconButton(
              icon: const Icon(Icons.search),
              label: 'Search',
              minTapTarget: 0,
              style: const RefractionIconButtonStyle(
                button: RefractionButtonStyle(
                  shadow: [
                    BoxShadow(color: Color(0xFFFF0000), offset: Offset(0, 10)),
                  ],
                ),
              ),
              onPressed: () {},
            ),
          ),
        ),
      ),
    );
    final image = await tester.runAsync(
      () => tester
          .renderObject<RenderRepaintBoundary>(find.byKey(boundary))
          .toImage(),
    );
    final bytes = (await tester.runAsync(image!.toByteData))!;
    int alphaAt(int x, int y) => bytes.getUint8((y * image.width + x) * 4 + 3);
    final middle = image.width ~/ 2;
    // Low in the button, where the shadow would show, and just below it.
    expect(alphaAt(middle, image.height - 20 - 4), 0);
    expect(alphaAt(middle, image.height - 20 + 4), 255);
    image.dispose();
  });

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
    // It takes the room it is drawn with.
    expect(tester.getSize(whole), const Size(28, 28));
    expect(tester.getSize(find.byType(Container)), const Size(28, 28));
    expect(tester.getSize(find.byType(Icon)), const Size(14, 14));
    await tester.tapAt(tester.getTopLeft(whole) - const Offset(6, 6));
    expect(presses, 1);
    await tester.tapAt(tester.getTopLeft(whole) - const Offset(10, 10));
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
      const Size(40, 40),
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
      await tester.pumpAndSettle();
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

  testWidgets('the tooltip looks like every other one', (tester) async {
    const brand = Color(0xFF112233);
    await tester.pumpWidget(
      app(
        RefractionTheme(
          data: RefractionThemeData.minimalLight().copyWith(
            componentStyles: const [
              RefractionTooltipStyle(
                background: brand,
                maxWidth: 100,
                textStyle: TextStyle(fontSize: 17),
              ),
            ],
          ),
          child: RefractionIconButton(
            icon: const Icon(Icons.search),
            label: 'Search in this project',
            onPressed: () {},
          ),
        ),
      ),
    );
    await hover(tester, find.byType(RefractionIconButton));
    expect(tooltipBox(tester).color, brand);
    final text = find.text('Search in this project');
    expect(tester.getSize(text).width, lessThanOrEqualTo(100));
    expect(DefaultTextStyle.of(tester.element(text)).style.fontSize, 17);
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
    expect(ring(tester), colors.ring);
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

  testWidgets('Escape hides the tooltip and reaches what is around it', (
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
    expect(find.text('Search'), findsNothing);
    expect(escapes, 1);
  });

  group('its shortcut hint', () {
    Widget search({
      String? shortcutHint = 'Mod+K',
      RefractionIconButtonStyle? style,
      VoidCallback? onPressed,
    }) => app(
      RefractionIconButton(
        icon: const Icon(Icons.search),
        label: 'Search',
        shortcutHint: shortcutHint,
        style: style,
        onPressed: onPressed ?? () {},
      ),
    );

    testWidgets('stands after the label in the tooltip', (tester) async {
      await tester.pumpWidget(search());
      expect(find.text('Ctrl'), findsNothing);
      await hover(tester, find.byType(RefractionIconButton));
      final label = tester.getRect(find.textContaining('Search'));
      final key = tester.getRect(find.text('Ctrl'));
      expect(find.text('K'), findsOneWidget);
      expect(key.left, greaterThan(label.left));
      expect(key.center.dy, moreOrLessEquals(label.center.dy, epsilon: 2));
    });

    testWidgets('has the colours of the tooltip, or of its style', (
      tester,
    ) async {
      const brand = Color(0xFF112233);
      for (final (style, ink) in [
        (null, colors.primaryForeground),
        (
          const RefractionIconButtonStyle(
            shortcut: RefractionKeyboardShortcutStyle(foreground: brand),
          ),
          brand,
        ),
      ]) {
        await tester.pumpWidget(search(style: style));
        final mouse = await hover(tester, find.byType(RefractionIconButton));
        expect(tester.widget<Text>(find.text('K')).style!.color, ink);
        await mouse.removePointer();
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('is said after the name, and does not press the button', (
      tester,
    ) async {
      var presses = 0;
      await tester.pumpWidget(
        search(shortcutHint: 'K', onPressed: () => presses++),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      expect(presses, 0);
      await tester.pumpWidget(search());
      expect(
        tester.getSemantics(button),
        isSemantics(label: 'Search', hint: 'Ctrl K'),
      );
      await tester.pumpWidget(search(shortcutHint: null));
      expect(tester.getSemantics(button), isSemantics(hint: ''));
    });
  });

  testWidgets('a small one is at least 24 high in a dense theme', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        data: RefractionThemeData.minimalLight().copyWith(controlHeightSm: 26),
        RefractionIconButton(
          icon: const Icon(Icons.search),
          label: 'Search',
          size: RefractionIconButtonSize.xs,
          onPressed: () {},
        ),
      ),
    );
    expect(tester.getSize(find.byType(Container)), const Size.square(24));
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
    // The whole button fades as one: edge, fill and icon.
    expect((square(tester).border! as Border).top.color, colors.input);
    expect(
      tester
          .widget<Opacity>(
            find.descendant(of: button, matching: find.byType(Opacity)).first,
          )
          .opacity,
      0.5,
    );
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
    (RefractionButtonVariant.outline, colors.background, colors.accent),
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

  testWidgets('a disabled button can keep the keyboard\'s focus', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      app(
        const RefractionIconButton(
          icon: Icon(Icons.zoom_out),
          label: 'Zoom out',
          onPressed: null,
          focusableWhenDisabled: true,
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(button),
      isSemantics(
        label: 'Zoom out',
        hasEnabledState: true,
        isEnabled: false,
        isFocused: true,
      ),
    );
    handle.dispose();
  });
}
