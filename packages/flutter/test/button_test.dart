import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/button_look.dart';
import 'package:refraction_ui/src/internal/button_parts.dart';
import 'package:refraction_ui/src/internal/link_address.dart';
import 'package:refraction_ui/src/theme/hsl_color.dart';

import 'theme_sweep.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, [
  RefractionThemeData? data,
]) => tester.pumpWidget(
  MaterialApp(
    home: RefractionTheme(
      data: data ?? RefractionThemeData.light(),
      child: Scaffold(body: Row(children: [child])),
    ),
  ),
);

/// The sizes that are not a square for one icon.
const _withWords = [
  RefractionButtonSize.xs,
  RefractionButtonSize.sm,
  RefractionButtonSize.defaultSize,
  RefractionButtonSize.lg,
];

BoxDecoration _box(WidgetTester tester) =>
    tester
            .widget<Container>(
              find.descendant(
                of: find.byType(RefractionButton).first,
                matching: find.byType(Container),
              ),
            )
            .decoration!
        as BoxDecoration;

void main() {
  expectReadableInEveryTheme(
    'every button variant and size',
    () => Wrap(
      children: [
        for (final variant in RefractionButtonVariant.values)
          for (final size in _withWords)
            RefractionButton(
              variant: variant,
              size: size,
              onPressed: () {},
              child: Text(variant.name),
            ),
      ],
    ),
  );

  test('every palette has readable roles', () {
    for (final MapEntry(key: name, value: data) in themeSweep.entries) {
      final c = data.colors;
      final pairs = {
        'foreground': (c.foreground, c.background),
        'muted text': (c.mutedForeground, c.background),
        'muted text on muted': (c.mutedForeground, c.muted),
        'primary': (c.primaryForeground, c.primary),
        'secondary': (c.secondaryForeground, c.secondary),
        'accent': (c.accentForeground, c.accent),
        'destructive': (c.destructiveForeground, c.destructive),
        'success': (c.successForeground, c.success),
        'warning': (c.warningForeground, c.warning),
        'info': (c.infoForeground, c.info),
        'pending': (c.pendingForeground, c.pending),
        'positive': (c.positiveForeground, c.positive),
        'caution': (c.cautionForeground, c.caution),
        'neutral': (c.neutralForeground, c.neutral),
        'tertiary': (c.tertiaryForeground, c.tertiary),
        'primary soft': (c.primarySoftForeground, c.primarySoft),
        'tertiary soft': (c.tertiarySoftForeground, c.tertiarySoft),
        'primary text': (c.primaryText, c.background),
        'destructive text': (c.destructiveText, c.background),
        'success text': (c.successText, c.background),
        'warning text': (c.warningText, c.background),
        'info text': (c.infoText, c.background),
        'pending text': (c.pendingText, c.background),
      };
      for (final MapEntry(key: role, value: (ink, fill)) in pairs.entries) {
        expect(
          ColorMath.contrast(ink, fill),
          greaterThanOrEqualTo(4.5),
          reason: '$name, $role',
        );
      }
    }
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    final data = RefractionThemeData.light().copyWith(
      componentStyles: const [
        RefractionButtonStyle(
          background: themed,
          borderRadius: BorderRadius.zero,
          height: 51,
        ),
      ],
    );
    await _pump(
      tester,
      RefractionButton(onPressed: () {}, child: const Text('Go')),
      data,
    );
    await tester.pumpAndSettle();
    expect(_box(tester).color, themed);
    expect(_box(tester).borderRadius, BorderRadius.zero);
    expect(tester.getSize(find.byType(RefractionButton)).height, 51);

    await _pump(
      tester,
      RefractionButton(
        onPressed: () {},
        style: const RefractionButtonStyle(background: own),
        child: const Text('Go'),
      ),
      data,
    );
    await tester.pumpAndSettle();
    expect(_box(tester).color, own);
    expect(_box(tester).borderRadius, BorderRadius.zero);
  });

  testWidgets('corrections for one variant leave the others alone', (
    tester,
  ) async {
    const ghost = Color(0xFF00AA00);
    final data = RefractionThemeData.light().copyWith(
      componentStyles: const [
        RefractionButtonStyle(
          variants: {
            RefractionButtonVariant.ghost: RefractionButtonStyle(
              background: ghost,
            ),
          },
        ),
      ],
    );
    for (final (variant, color) in [
      (RefractionButtonVariant.ghost, ghost),
      (RefractionButtonVariant.primary, data.colors.primary),
    ]) {
      await _pump(
        tester,
        RefractionButton(
          variant: variant,
          onPressed: () {},
          child: const Text('Go'),
        ),
        data,
      );
      await tester.pumpAndSettle();
      expect(_box(tester).color, color);
    }
  });

  testWidgets('its name is its own, not that of the text beside it', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      Row(
        children: [
          const Text('Item archived'),
          RefractionButton(onPressed: () {}, child: const Text('Undo')),
        ],
      ),
    );
    final undo = tester.getSemantics(find.text('Undo'));
    expect(undo.label, 'Undo');
    expect(undo.flagsCollection.isButton, isTrue);

    // And the focus is on the one that has the name.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(
      tester.getSemantics(find.text('Undo')),
      isSemantics(label: 'Undo', isButton: true, isFocused: true),
    );
    handle.dispose();
  });

  testWidgets('sizes follow the control heights of the theme', (tester) async {
    final data = RefractionThemeData.light();
    for (final (size, height) in [
      (RefractionButtonSize.xs, data.controlHeightSm - 4),
      (RefractionButtonSize.sm, data.controlHeightSm),
      (RefractionButtonSize.defaultSize, data.controlHeightMd),
      (RefractionButtonSize.lg, data.controlHeightLg),
    ]) {
      await _pump(
        tester,
        RefractionButton(size: size, onPressed: () {}, child: const Text('Go')),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(RefractionButton)).height, height);
    }
  });

  testWidgets('an icon size is a square', (tester) async {
    final data = RefractionThemeData.light();
    for (final (size, side) in [
      (RefractionButtonSize.iconXs, data.controlHeightSm - 4),
      (RefractionButtonSize.iconSm, data.controlHeightSm),
      (RefractionButtonSize.icon, data.controlHeightMd),
    ]) {
      await _pump(
        tester,
        RefractionButton(
          size: size,
          onPressed: () {},
          semanticLabel: 'Close',
          child: const Icon(Icons.close),
        ),
      );
      expect(
        tester.getSize(find.byType(RefractionButton)),
        Size.square(side),
        reason: size.name,
      );
      expect(tester.getSize(find.byType(Icon)), const Size.square(16));
    }
  });

  testWidgets('one with an outline has the fill of an input', (tester) async {
    final data = RefractionThemeData.dark();
    await _pump(
      tester,
      RefractionButton(
        variant: RefractionButtonVariant.outline,
        onPressed: () {},
        child: const Text('Cancel'),
      ),
      data,
    );
    expect(_box(tester).color, data.colors.background);
  });

  testWidgets('the focus ring stands off the edge and moves nothing', (
    tester,
  ) async {
    await _pump(
      tester,
      RefractionButton(onPressed: () {}, child: const Text('Go')),
    );
    final size = tester.getSize(find.byType(RefractionButton));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final ring = tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(RefractionButton),
            matching: find.byType(DecoratedBox),
          ),
        )
        .where((box) => box.position == DecorationPosition.foreground)
        .map((box) => (box.decoration as BoxDecoration).border)
        .whereType<Border>()
        .single
        .top;
    expect(ring.color, RefractionThemeData.light().colors.ring);
    expect(ring.width, 2);
    // Its inner edge is 2 off the button.
    expect(ring.strokeOutset - ring.width, 2);
    expect(tester.getSize(find.byType(RefractionButton)), size);
  });

  testWidgets('a finger may miss one that has a touch target', (tester) async {
    var presses = 0;
    Widget close({required bool touchTarget}) => SizedBox(
      width: 100,
      height: 100,
      child: Center(
        child: RefractionButton(
          size: RefractionButtonSize.iconXs,
          touchTarget: touchTarget,
          semanticLabel: 'Close',
          onPressed: () => presses++,
          child: const Icon(Icons.close),
        ),
      ),
    );
    for (final (touchTarget, expected) in [(false, 0), (true, 1)]) {
      await _pump(tester, close(touchTarget: touchTarget));
      final button = find.byType(RefractionButton);
      expect(tester.getSize(button), const Size.square(28));
      await tester.tapAt(tester.getCenter(button) + const Offset(0, 20));
      expect(presses, expected, reason: '$touchTarget');
    }
  });

  group('its shortcut', () {
    Future<void> altN(WidgetTester tester) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    }

    testWidgets('presses it, unless it is disabled or loading', (tester) async {
      var presses = 0;
      Widget add({bool enabled = true, bool isLoading = false}) =>
          RefractionButton(
            onPressed: enabled ? () => presses++ : null,
            isLoading: isLoading,
            shortcut: 'Alt+N',
            child: const Text('New'),
          );
      await _pump(tester, add());
      await altN(tester);
      expect(presses, 1);

      await _pump(tester, add(enabled: false));
      await altN(tester);
      await _pump(tester, add(isLoading: true));
      await altN(tester);
      expect(presses, 1);
    });

    testWidgets('is shown while Alt is held down', (tester) async {
      await _pump(
        tester,
        RefractionShortcutProvider(
          child: RefractionButton(
            onPressed: () {},
            shortcut: 'Alt+N',
            child: const Text('New document'),
          ),
        ),
      );
      final size = tester.getSize(find.byType(RefractionButton));
      expect(find.byType(RefractionShortcutBadge), findsNothing);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.pumpAndSettle();
      expect(find.byType(RefractionShortcutBadge), findsOneWidget);
      expect(tester.getSize(find.byType(RefractionButton)), size);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pumpAndSettle();
      expect(find.byType(RefractionShortcutBadge), findsNothing);
    });

    testWidgets('is said by a screen reader while it does something', (
      tester,
    ) async {
      Future<void> says(String hint, {bool enabled = true}) async {
        await _pump(
          tester,
          RefractionButton(
            onPressed: enabled ? () {} : null,
            shortcut: 'Alt+N',
            child: const Text('New'),
          ),
        );
        expect(
          tester.getSemantics(find.text('New')),
          isSemantics(label: 'New', hint: hint),
        );
      }

      await says('Alt N');
      await says('', enabled: false);
    });

    testWidgets('can be a common action, listed with its words', (
      tester,
    ) async {
      await _pump(
        tester,
        RefractionButton(
          onPressed: () {},
          action: RefractionShortcutAction.save,
          child: const Text('Save'),
        ),
      );
      expect(
        RefractionShortcutRegistry.instance.shortcuts.map(
          (shortcut) => shortcut.description,
        ),
        contains(RefractionShortcutAction.save.description),
      );
    });
  });
  group('while it is loading', () {
    final button = find.byType(RefractionButton);

    testWidgets('it keeps its size and its name', (tester) async {
      final handle = tester.ensureSemantics();
      Widget save({bool isLoading = false, String? loadingLabel}) =>
          RefractionButton(
            onPressed: () {},
            isLoading: isLoading,
            loadingLabel: loadingLabel,
            child: const Text('Save changes'),
          );
      await _pump(tester, save());
      final size = tester.getSize(button);

      await _pump(tester, save(isLoading: true));
      expect(tester.getSize(button), size);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(
        tester.getSemantics(button),
        isSemantics(
          label: 'Save changes',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );

      // Fewer words do not make it narrower, and are said in place of the usual.
      await _pump(tester, save(isLoading: true, loadingLabel: 'Saving…'));
      expect(tester.getSize(button), size);
      expect(find.text('Saving…'), findsOneWidget);
      expect(tester.getSemantics(button), isSemantics(label: 'Saving…'));
      handle.dispose();
    });

    testWidgets('an icon shows no words, but has them', (tester) async {
      final handle = tester.ensureSemantics();
      for (final size in RefractionButtonSize.values) {
        if (_withWords.contains(size)) continue;
        await _pump(
          tester,
          RefractionButton(
            onPressed: () {},
            size: size,
            semanticLabel: 'Send',
            isLoading: true,
            loadingLabel: 'Sending…',
            child: const Icon(Icons.send),
          ),
        );
        expect(find.text('Sending…'), findsNothing);
        expect(tester.getSemantics(button), isSemantics(label: 'Sending…'));
        expect(tester.takeException(), isNull);
      }
      handle.dispose();
    });

    testWidgets('it is as dim as a disabled one, as its style says', (
      tester,
    ) async {
      final fill = RefractionThemeData.light().colors.primary;
      for (final (style, opacity) in [
        (null, 0.5),
        (const RefractionButtonStyle(disabledOpacity: 0.8), 0.8),
      ]) {
        for (final isLoading in [true, false]) {
          await _pump(
            tester,
            RefractionButton(
              key: UniqueKey(),
              onPressed: isLoading ? () {} : null,
              isLoading: isLoading,
              style: style,
              child: const Text('Save'),
            ),
          );
          // The whole button fades, fill and words together.
          expect(_box(tester).color, fill);
          final faded = tester.widget<Opacity>(
            find
                .ancestor(
                  of: find.byType(ButtonBox),
                  matching: find.byType(Opacity),
                )
                .first,
          );
          expect(faded.opacity, opacity);
        }
      }
    });

    testWidgets('its style sets the spinner and the room beside it', (
      tester,
    ) async {
      await _pump(
        tester,
        RefractionButton(
          onPressed: () {},
          isLoading: true,
          loadingLabel: 'Saving…',
          style: const RefractionButtonStyle(iconSize: 20, gap: 11),
          child: const Text('Save'),
        ),
      );
      final spinner = tester.getRect(find.byType(CircularProgressIndicator));
      final ring = tester.getRect(
        find
            .ancestor(
              of: find.byType(CircularProgressIndicator),
              matching: find.byWidgetPredicate(
                (widget) => widget is SizedBox && widget.width == 20,
              ),
            )
            .first,
      );
      expect(ring.contains(spinner.center), isTrue);
      expect(tester.getRect(find.text('Saving…')).left - ring.right, 11);
    });

    testWidgets('it keeps the focus and answers no press', (tester) async {
      var presses = 0;
      Widget save({bool isLoading = false, bool pressable = true}) =>
          RefractionButton(
            onPressed: pressable ? () => presses++ : null,
            isLoading: isLoading,
            child: const Text('Save'),
          );
      FocusNode focus() => Focus.of(tester.element(find.text('Save')));

      await _pump(tester, save());
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(presses, 1);
      expect(focus().hasPrimaryFocus, isTrue);

      // Also where the app takes onPressed away for as long as it is busy.
      for (final pressable in [true, false]) {
        await _pump(tester, save(isLoading: true, pressable: pressable));
        await tester.pump();
        expect(focus().hasPrimaryFocus, isTrue, reason: '$pressable');
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.tap(button);
        expect(presses, 1, reason: '$pressable');
      }

      await _pump(tester, save());
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(presses, 2);
    });
  });

  testWidgets('it answers the Enter key of a browser', (tester) async {
    var presses = 0;
    await _pump(
      tester,
      RefractionButton(onPressed: () => presses++, child: const Text('Save')),
    );
    Actions.invoke(
      tester.element(find.text('Save')),
      const ButtonActivateIntent(),
    );
    expect(presses, 1);
  });

  testWidgets('a label of two lines is centred', (tester) async {
    await _pump(
      tester,
      SizedBox(
        width: 140,
        child: RefractionButton(
          onPressed: () {},
          child: const Text('Save all of the changes now'),
        ),
      ),
    );
    final words = tester.renderObject<RenderParagraph>(
      find.text('Save all of the changes now'),
    );
    expect(words.textAlign, TextAlign.center);
  });

  testWidgets('a link is underlined under the pointer, 4 below its baseline', (
    tester,
  ) async {
    await _pump(
      tester,
      RefractionButton(
        variant: RefractionButtonVariant.link,
        onPressed: () {},
        child: const Text('More'),
      ),
    );
    LinkUnderline line() =>
        tester.widget<LinkUnderline>(find.byType(LinkUnderline));
    expect(line().color, isNull);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text('More')));
    await tester.pumpAndSettle();
    expect(line().color, RefractionThemeData.light().colors.primaryText);
    expect(
      find.byType(LinkUnderline),
      paints..something((method, arguments) => method == #drawRect),
    );
  });

  testWidgets('Space presses it as it comes up, Enter as it goes down', (
    tester,
  ) async {
    var presses = 0;
    await _pump(
      tester,
      RefractionButton(onPressed: () => presses++, child: const Text('Save')),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
    expect(presses, 0);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
    expect(presses, 1);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
    expect(presses, 2);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
    expect(presses, 2);
  });

  testWidgets('a name given to it stands for the words in it', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      RefractionButton(
        onPressed: () {},
        semanticLabel: 'Close the window',
        child: const Text('Close'),
      ),
    );
    expect(
      tester.getSemantics(find.byType(RefractionButton)).label,
      'Close the window',
    );
    handle.dispose();
  });

  testWidgets('its words change colour as slowly as its box', (tester) async {
    await _pump(
      tester,
      RefractionButton(
        variant: RefractionButtonVariant.outline,
        onPressed: () {},
        child: const Text('Save'),
      ),
    );
    Color color() => tester
        .renderObject<RenderParagraph>(find.text('Save'))
        .text
        .style!
        .color!;
    final rest = color();
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text('Save')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));
    final early = color();
    await tester.pumpAndSettle();
    final hovered = RefractionThemeData.light().colors.accentForeground;
    expect(color(), hovered);
    expect(early, isNot(hovered));
    expect(rest, isNot(hovered));
  });

  testWidgets('its focus ring can lie inside its edge', (tester) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    await _pump(
      tester,
      RefractionButton(
        style: const RefractionButtonStyle(focusRingInside: true),
        onPressed: () {},
        child: const Text('Bold'),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final sides = tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(RefractionButton),
            matching: find.byType(DecoratedBox),
          ),
        )
        .map((box) => (box.decoration as BoxDecoration).border)
        .whereType<Border>()
        .map((border) => border.top)
        .where((side) => side.color == RefractionThemeData.light().colors.ring);
    expect(sides.single.strokeAlign, BorderSide.strokeAlignInside);
  });

  testWidgets('with an address it is a link to it, which Enter follows', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final browser = _Browser();
    debugLinkBrowser = browser;
    addTearDown(() => debugLinkBrowser = null);
    await _pump(
      tester,
      const RefractionButton(
        href: '/billing',
        onPressed: null,
        child: Text('Billing'),
      ),
    );
    final node = tester.getSemantics(find.text('Billing'));
    expect(node, isSemantics(label: 'Billing', isLink: true, isButton: false));
    expect(node.getSemanticsData().linkUrl, Uri.parse('/billing'));
    await tester.tap(find.text('Billing'));
    expect(browser.followed, ['/billing']);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(browser.followed, hasLength(1));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(browser.followed, ['/billing', '/billing']);
    handle.dispose();
  });

  testWidgets('the keys of its shortcut follow a link in the same tab', (
    tester,
  ) async {
    final browser = _Browser();
    debugLinkBrowser = browser;
    addTearDown(() => debugLinkBrowser = null);
    await _pump(
      tester,
      const RefractionButton(
        href: '/search',
        shortcut: 'Ctrl+K',
        onPressed: null,
        child: Text('Search'),
      ),
    );
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    expect(browser.followed, ['/search']);
    expect(browser.newTabs, 0);
  });

  testWidgets('a style can set how far the focus ring stands off', (
    tester,
  ) async {
    await _pump(
      tester,
      RefractionButton(
        onPressed: () {},
        style: const RefractionButtonStyle(ringGap: 0),
        child: const Text('Copy'),
      ),
    );
    expect(tester.widget<ButtonBox>(find.byType(ButtonBox)).ringGap, 0);
  });
}

class _Browser implements LinkBrowser {
  final followed = <String>[];
  var newTabs = 0;

  @override
  void follow(Uri address, {required bool newTab}) {
    followed.add('$address');
    if (newTab) newTabs++;
  }

  @override
  void holdClicks() {}

  @override
  void pressedByKey() {}
}
