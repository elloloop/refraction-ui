import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(body: child),
      ),
    );
  }

  testWidgets(
    'RefractionCallControls renders buttons with appropriate semantics and callbacks',
    (WidgetTester tester) async {
      bool micTapped = false;
      bool leaveTapped = false;

      await tester.pumpWidget(
        buildTestApp(
          RefractionCallControls(
            children: [
              RefractionCallControlButton(
                label: 'Mute Microphone',
                icon: const Icon(Icons.mic),
                tone: RefractionCallControlTone.active,
                pressed: true,
                onPressed: () {
                  micTapped = true;
                },
              ),
              RefractionCallControlButton(
                label: 'Leave Call',
                icon: const Icon(Icons.call_end),
                tone: RefractionCallControlTone.destructive,
                onPressed: () {
                  leaveTapped = true;
                },
              ),
            ],
          ),
        ),
      );

      // Verify icons are present
      expect(find.byIcon(Icons.mic), findsOneWidget);
      expect(find.byIcon(Icons.call_end), findsOneWidget);

      // Tap Mic button
      await tester.tap(find.byIcon(Icons.mic));
      expect(micTapped, isTrue);

      // Tap Leave button
      await tester.tap(find.byIcon(Icons.call_end));
      expect(leaveTapped, isTrue);
    },
  );

  BoxDecoration boxOf(WidgetTester tester, Finder of) =>
      tester
              .widget<Container>(
                find.descendant(of: of, matching: find.byType(Container)).first,
              )
              .decoration!
          as BoxDecoration;

  expectReadableInEveryTheme(
    'every call control',
    () => Column(
      children: [
        for (final size in RefractionCallControlsSize.values)
          RefractionCallControls(
            size: size,
            children: [
              for (final tone in RefractionCallControlTone.values) ...[
                RefractionCallControlButton(
                  size: size,
                  tone: tone,
                  label: tone.name,
                  icon: const Icon(Icons.mic),
                  onPressed: () {},
                ),
                RefractionCallControlButton(
                  size: size,
                  tone: tone,
                  label: tone.name,
                  onPressed: () {},
                ),
              ],
            ],
          ),
      ],
    ),
  );

  testWidgets('is one button with its label and state, for the keyboard too', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var presses = 0;
    await tester.pumpWidget(
      buildTestApp(
        RefractionCallControlButton(
          label: 'Mute',
          icon: const Icon(Icons.mic),
          pressed: true,
          onPressed: () => presses++,
        ),
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Mute')),
      isSemantics(
        isButton: true,
        isSelected: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        label: 'Mute',
      ),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(presses, 2);
    handle.dispose();
  });

  testWidgets('shows its label without an icon', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        RefractionCallControlButton(label: 'Leave', onPressed: () {}),
      ),
    );
    expect(find.text('Leave'), findsOneWidget);
  });

  testWidgets('wraps where the buttons do not fit', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        SizedBox(
          width: 180,
          child: RefractionCallControls(
            children: [
              for (var i = 0; i < 6; i++)
                RefractionCallControlButton(
                  label: 'Control $i',
                  icon: const Icon(Icons.mic),
                  onPressed: null,
                ),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(RefractionCallControls)).height, 122);
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    final light = RefractionThemeData.minimalLight();
    final themed = light.copyWith(
      componentStyles: [
        RefractionCallControlsStyle(
          background: light.colors.secondary,
          borderRadius: BorderRadius.zero,
        ),
        RefractionCallControlButtonStyle(
          size: 50,
          borderRadius: BorderRadius.zero,
          tones: {
            RefractionCallControlTone.active: RefractionCallControlButtonStyle(
              background: light.colors.success,
            ),
          },
        ),
      ],
    );
    Future<void> pump(
      RefractionThemeData data, {
      RefractionCallControlsStyle? bar,
      RefractionCallControlButtonStyle? button,
    }) => tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: RefractionTheme(
            data: data,
            child: Center(
              child: RefractionCallControls(
                style: bar,
                children: [
                  RefractionCallControlButton(
                    label: 'Mute',
                    tone: RefractionCallControlTone.active,
                    icon: const Icon(Icons.mic),
                    style: button,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    final bar = find.byType(RefractionCallControls);
    final button = find.byType(RefractionCallControlButton);

    await pump(light);
    expect(boxOf(tester, bar).color, light.colors.card);
    expect(boxOf(tester, button).color, light.colors.primary);
    expect(tester.getSize(button), const Size(44, 44));

    await pump(themed);
    await tester.pumpAndSettle();
    expect(boxOf(tester, bar).color, light.colors.secondary);
    expect(boxOf(tester, button).color, light.colors.success);
    expect(tester.getSize(button), const Size(50, 50));

    await pump(
      themed,
      bar: RefractionCallControlsStyle(background: light.colors.muted),
      button: RefractionCallControlButtonStyle(
        background: light.colors.info,
        size: 60,
      ),
    );
    await tester.pumpAndSettle();
    expect(boxOf(tester, bar).color, light.colors.muted);
    expect(boxOf(tester, bar).borderRadius, BorderRadius.zero);
    expect(boxOf(tester, button).color, light.colors.info);
    expect(boxOf(tester, button).borderRadius, BorderRadius.zero);
    expect(tester.getSize(button), const Size(60, 60));
  });
}
