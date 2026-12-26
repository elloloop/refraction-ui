import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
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
          for (final size in RefractionButtonSize.values)
            if (size != RefractionButtonSize.icon)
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
      await _pump(
        tester,
        RefractionButton(
          onPressed: () {},
          size: RefractionButtonSize.icon,
          semanticLabel: 'Send',
          isLoading: true,
          loadingLabel: 'Sending…',
          child: const Icon(Icons.send),
        ),
      );
      expect(find.text('Sending…'), findsNothing);
      expect(tester.getSemantics(button), isSemantics(label: 'Sending…'));
      expect(tester.takeException(), isNull);
      handle.dispose();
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
}
