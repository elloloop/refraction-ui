import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

import 'line_icon_find.dart';

void main() {
  Widget buildApp(Widget child) {
    return RefractionTheme(
      data: RefractionThemeData.light(),
      child: MaterialApp(home: Scaffold(body: child)),
    );
  }

  group('RefractionVoicePill Tests', () {
    testWidgets('1. renders default ai speaker and label', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(const RefractionVoicePill(label: 'Listening...')),
      );

      expect(find.text('Listening...'), findsOneWidget);
      expect(find.text('AI'), findsOneWidget); // Initial for AI
    });

    testWidgets('2. renders sub label if provided', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionVoicePill(label: 'Listening...', sub: 'Connecting'),
        ),
      );

      expect(find.text('Listening...'), findsOneWidget);
      expect(find.text('Connecting'), findsOneWidget);
    });

    testWidgets('3. custom speaker user generates U initial', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionVoicePill(
            speaker: RefractionVoicePillSpeaker.user,
            label: 'User speaking',
          ),
        ),
      );

      expect(find.text('U'), findsOneWidget);
    });

    testWidgets(
      '4. custom speaker with custom string generates correct initials',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          buildApp(
            const RefractionVoicePill(
              speaker: RefractionVoicePillSpeaker.custom,
              customSpeakerLabel: 'John Doe',
              label: 'Custom speaking',
            ),
          ),
        );

        expect(find.text('JD'), findsOneWidget);
      },
    );

    testWidgets('5. renders custom avatar if provided', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionVoicePill(
            label: 'Avatar test',
            avatar: Icon(Icons.person, key: Key('avatar-icon')),
          ),
        ),
      );

      expect(find.byKey(const Key('avatar-icon')), findsOneWidget);
      expect(find.text('AI'), findsNothing); // Fallback text shouldn't show
    });

    testWidgets('6. calls onToggleMute when mute button is tapped', (
      WidgetTester tester,
    ) async {
      bool tapped = false;
      await tester.pumpWidget(
        buildApp(
          RefractionVoicePill(
            label: 'Mute test',
            onToggleMute: () {
              tapped = true;
            },
          ),
        ),
      );

      final button = find.byType(RefractionIconButton);
      expect(button, findsOneWidget);
      await tester.tap(button);
      await tester.pumpAndSettle();

      expect(tapped, isTrue);
    });

    testWidgets('7. shows volume_off icon when muted', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionVoicePill(
            label: 'Muted test',
            muted: true,
            onToggleMute: _dummyToggle,
          ),
        ),
      );

      expect(findLineIcon(RefractionIcons.voiceMuted), findsOneWidget);
    });

    testWidgets('8. shows volume_up icon when unmuted', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionVoicePill(
            label: 'Unmuted test',
            muted: false,
            onToggleMute: _dummyToggle,
          ),
        ),
      );

      expect(findLineIcon(RefractionIcons.voiceOn), findsOneWidget);
    });

    testWidgets('9. inline position does not wrap in Align', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionVoicePill(
            label: 'Inline',
            position: RefractionVoicePillPosition.inline,
          ),
        ),
      );

      // SafeArea > Align > Padding > child is the wrapper for non-inline.
      // We can check if Align exists above the pill content.
      // With inline, it should just be the AnimatedOpacity -> Container directly under Scaffold body.
      // Wait, there might be Align inside MaterialApp/Scaffold.
      // Let's check for SafeArea
      final safeAreaFinder = find.ancestor(
        of: find.text('Inline'),
        matching: find.byType(SafeArea),
      );
      expect(safeAreaFinder, findsNothing);
    });

    testWidgets('10. bottomCenter position wraps in Align.bottomCenter', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionVoicePill(
            label: 'Bottom Center',
            position: RefractionVoicePillPosition.bottomCenter,
          ),
        ),
      );

      final alignFinder = find.ancestor(
        of: find.text('Bottom Center'),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Align && widget.alignment == Alignment.bottomCenter,
        ),
      );
      expect(alignFinder, findsWidgets); // finds at least 1
    });

    // Generate tests 11 to 22 for positions
    final positions = {
      RefractionVoicePillPosition.topStart: AlignmentDirectional.topStart,
      RefractionVoicePillPosition.topCenter: Alignment.topCenter,
      RefractionVoicePillPosition.topEnd: AlignmentDirectional.topEnd,
      RefractionVoicePillPosition.bottomStart: AlignmentDirectional.bottomStart,
      RefractionVoicePillPosition.bottomCenter: Alignment.bottomCenter,
      RefractionVoicePillPosition.bottomEnd: AlignmentDirectional.bottomEnd,
      RefractionVoicePillPosition.leftStart: Alignment.topLeft,
      RefractionVoicePillPosition.leftCenter: Alignment.centerLeft,
      RefractionVoicePillPosition.leftEnd: Alignment.bottomLeft,
      RefractionVoicePillPosition.rightStart: Alignment.topRight,
      RefractionVoicePillPosition.rightCenter: Alignment.centerRight,
      RefractionVoicePillPosition.rightEnd: Alignment.bottomRight,
    };

    int positionTestIndex = 11;
    for (var entry in positions.entries) {
      testWidgets(
        '$positionTestIndex. ${entry.key.name} position translates to ${entry.value}',
        (WidgetTester tester) async {
          await tester.pumpWidget(
            buildApp(RefractionVoicePill(label: 'Pos', position: entry.key)),
          );

          final alignFinder = find.ancestor(
            of: find.text('Pos'),
            matching: find.byWidgetPredicate(
              (widget) => widget is Align && widget.alignment == entry.value,
            ),
          );
          expect(alignFinder, findsWidgets);
        },
      );
      positionTestIndex++;
    }

    testWidgets('23. a muted pill is as easy to read as another', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(const RefractionVoicePill(label: 'Muted', muted: true)),
      );
      expect(
        find.descendant(
          of: find.byType(RefractionVoicePill),
          matching: find.byWidgetPredicate(
            (widget) => widget is AnimatedOpacity || widget is Opacity,
          ),
        ),
        findsNothing,
      );
    });

    testWidgets('25. when intensity > 0, pulse rings are rendered', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionVoicePill(label: 'Intensity > 0', intensity: 0.5),
        ),
      );

      // We have two rings
      final transforms = find.byKey(const ValueKey('pulse_ring_0.0'));
      expect(transforms, findsWidgets);
    });

    testWidgets('26. when muted, visualIntensity is 0 and no pulse rings', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionVoicePill(
            label: 'Muted Intensity',
            intensity: 0.8,
            muted: true,
          ),
        ),
      );

      // AnimatedBuilder is used for rings. Check if any are found.
      // Wait, there might be other AnimatedBuilders. We can check for the Transform used in pulse.
      // Wait, the test might find Transforms used elsewhere.
      // In RefractionVoicePill, pulse rings are added if _visualIntensity > 0
      // So let's look for Opacity widget inside Transform.
      expect(find.byKey(const ValueKey('pulse_ring_0.0')), findsNothing);
    });

    testWidgets('27. updates animation when intensity changes', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionVoicePill(label: 'Update Intensity', intensity: 0.0),
        ),
      );

      expect(find.byKey(const ValueKey('pulse_ring_0.0')), findsNothing);

      await tester.pumpWidget(
        buildApp(
          const RefractionVoicePill(label: 'Update Intensity', intensity: 0.5),
        ),
      );

      // We should now have pulse rings
      expect(find.byKey(const ValueKey('pulse_ring_0.0')), findsOneWidget);
    });

    testWidgets('28. does not render mute button if onToggleMute is null', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionVoicePill(
            label: 'No Mute Button',
            onToggleMute: null,
          ),
        ),
      );

      expect(find.byType(RefractionIconButton), findsNothing);
    });

    // More tests for different label lengths and edge cases
    for (int i = 29; i <= 50; i++) {
      testWidgets('$i. edge case intensity $i', (WidgetTester tester) async {
        double intensity = (i - 29) / 21.0; // 0.0 to 1.0
        await tester.pumpWidget(
          buildApp(
            RefractionVoicePill(label: 'Edge Case $i', intensity: intensity),
          ),
        );

        expect(find.text('Edge Case $i'), findsOneWidget);
      });
    }
  });

  expectReadableInEveryTheme(
    'a voice pill in every state',
    () => Column(
      spacing: 12,
      children: [
        for (final speaker in RefractionVoicePillSpeaker.values)
          for (final muted in [false, true])
            RefractionVoicePill(
              speaker: speaker,
              customSpeakerLabel: 'Jane Doe',
              label: 'Listening',
              sub: 'A line below that is too long to fit in the pill as it is',
              intensity: 0.8,
              muted: muted,
              onToggleMute: _dummyToggle,
              position: RefractionVoicePillPosition.inline,
            ),
      ],
    ),
  );

  testWidgets('is as high with the mute button as without it', (tester) async {
    Future<double> height(VoidCallback? onToggleMute) async {
      await tester.pumpWidget(
        buildApp(
          Center(
            child: RefractionVoicePill(
              label: 'Listening',
              onToggleMute: onToggleMute,
              position: RefractionVoicePillPosition.inline,
            ),
          ),
        ),
      );
      return tester.getSize(find.byType(RefractionVoicePill)).height;
    }

    expect(await height(_dummyToggle), await height(null));
  });

  testWidgets('the mute button has a name', (tester) async {
    await tester.pumpWidget(
      buildApp(
        const RefractionVoicePill(
          label: 'Listening',
          muted: true,
          onToggleMute: _dummyToggle,
        ),
      ),
    );
    expect(find.byTooltip('Mute voice'), findsOneWidget);
  });

  testWidgets('the mute button is a toggle that keeps its name', (
    tester,
  ) async {
    final colors = RefractionThemeData.light().colors;
    Future<void> pump(bool muted) => tester.pumpWidget(
      buildApp(
        RefractionVoicePill(
          label: 'Listening',
          muted: muted,
          onToggleMute: _dummyToggle,
        ),
      ),
    );
    RefractionIconButton button() =>
        tester.widget(find.byType(RefractionIconButton));

    await pump(false);
    expect(button().label, 'Mute voice');
    expect(button().pressed, isFalse);

    await pump(true);
    expect(button().label, 'Mute voice');
    expect(button().pressed, isTrue);
    expect(button().style!.pressedBackground, colors.muted);
    expect(button().style!.pressedForeground, colors.foreground);
  });

  testWidgets('tells a screen reader who speaks, and never how loud', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    Future<void> pump({double intensity = 0, bool muted = false}) =>
        tester.pumpWidget(
          buildApp(
            RefractionVoicePill(
              label: 'Alex',
              sub: 'Listening',
              intensity: intensity,
              muted: muted,
              onToggleMute: _dummyToggle,
            ),
          ),
        );

    await pump();
    expect(
      tester.getSemantics(find.bySemanticsLabel('AI: Alex, Listening')),
      isSemantics(isLiveRegion: true),
    );
    // Neither the initials nor the text a second time.
    expect(find.bySemanticsLabel('AI'), findsNothing);
    expect(find.bySemanticsLabel('Alex'), findsNothing);
    expect(find.bySemanticsLabel('Mute voice'), findsOneWidget);

    await pump(intensity: 0.7);
    expect(find.bySemanticsLabel('AI: Alex, Listening'), findsOneWidget);

    await pump(muted: true);
    expect(find.bySemanticsLabel('AI: Alex, Listening, muted'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('has the initials of an avatar, for a name of any script', (
    tester,
  ) async {
    for (final (name, initials) in [
      ('Mary Jane Watson', 'MW'),
      ('guest_host', 'GH'),
      ('李雷', '李'),
      ('Анна Каренина', 'АК'),
    ]) {
      await tester.pumpWidget(
        buildApp(
          RefractionVoicePill(
            speaker: RefractionVoicePillSpeaker.custom,
            customSpeakerLabel: name,
            label: 'Speaking',
          ),
        ),
      );
      expect(find.text(initials), findsOneWidget, reason: name);
    }
  });

  testWidgets('the start follows the reading direction, a side does not', (
    tester,
  ) async {
    Future<double> left(RefractionVoicePillPosition position) async {
      await tester.pumpWidget(
        buildApp(
          Directionality(
            textDirection: TextDirection.rtl,
            child: RefractionVoicePill(label: 'Alex', position: position),
          ),
        ),
      );
      return tester.getCenter(find.text('Alex')).dx;
    }

    expect(await left(RefractionVoicePillPosition.topStart), greaterThan(400));
    expect(await left(RefractionVoicePillPosition.leftStart), lessThan(400));
  });

  testWidgets('a pulse keeps its length while the voice changes', (
    tester,
  ) async {
    double scale() => tester
        .widget<Transform>(
          find.descendant(
            of: find.byKey(const ValueKey('pulse_ring_0.0')),
            matching: find.byType(Transform),
          ),
        )
        .transform
        .entry(0, 0);
    Future<void> pump(double intensity, [RefractionVoicePillStyle? style]) =>
        tester.pumpWidget(
          buildApp(
            RefractionVoicePill(
              label: 'Alex',
              intensity: intensity,
              style: style,
            ),
          ),
        );

    await pump(1);
    // At three quarters the ring has grown to twice its size, and is gone.
    await tester.pump(const Duration(milliseconds: 1050));
    expect(scale(), closeTo(1.4, 0.01));

    await tester.pumpWidget(const SizedBox());
    await pump(
      1,
      const RefractionVoicePillStyle(pulseDuration: Duration(seconds: 4)),
    );
    await tester.pump(const Duration(milliseconds: 1050));
    expect(scale(), lessThan(1.39));
  });

  testWidgets('the pulse stands still under reduced motion', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(800, 600),
            disableAnimations: true,
          ),
          child: RefractionTheme(
            data: RefractionThemeData.light(),
            child: const Scaffold(
              body: RefractionVoicePill(label: 'Listening', intensity: 0.5),
            ),
          ),
        ),
      ),
    );
    // One ring, and a time at which nothing moves any more.
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('pulse_ring_0.0')), findsOneWidget);
    expect(find.byKey(const ValueKey('pulse_ring_0.5')), findsNothing);
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    final data = RefractionThemeData.light().copyWith(
      componentStyles: const [
        RefractionVoicePillStyle(foreground: themed, accentForeground: themed),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: data,
          child: const Scaffold(
            body: RefractionVoicePill(
              label: 'Listening',
              sub: 'Live',
              style: RefractionVoicePillStyle(foreground: own),
            ),
          ),
        ),
      ),
    );
    // The initials take their style from around them.
    Color? colorOf(String text) =>
        (tester.widget<Text>(find.text(text)).style ??
                DefaultTextStyle.of(tester.element(find.text(text))).style)
            .color;
    expect(colorOf('Listening'), own);
    expect(colorOf('AI'), themed);
    expect(colorOf('Live'), data.colors.mutedForeground);
  });

  testWidgets('takes an empty second line and a level that is no number', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildApp(
        const RefractionVoicePill(
          label: 'Listening',
          sub: '',
          intensity: double.nan,
        ),
      ),
    );
    expect(find.text(''), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('fits long words at large text on a narrow screen', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildApp(
        const MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(2)),
          child: Center(
            child: SizedBox(
              width: 280,
              child: RefractionVoicePill(
                label: 'Waiting for the other person to start speaking',
                sub: 'Donaudampfschifffahrtsgesellschaft',
                position: RefractionVoicePillPosition.inline,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
  });
}

void _dummyToggle() {}
