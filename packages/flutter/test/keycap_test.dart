import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'choice_helper.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  final colors = RefractionThemeData.minimalLight().colors;

  Widget app(Widget child, {bool still = false}) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: still),
      child: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Center(child: child),
      ),
    ),
  );

  group('a legend', () {
    const apple = RefractionKeyPlatform.apple;
    const other = RefractionKeyPlatform.other;
    const glyph = RefractionKeyLegendShow.glyph;
    const word = RefractionKeyLegendShow.word;
    const both = RefractionKeyLegendShow.both;

    for (final (key, platform, show, printed, spoken) in [
      ('Mod', apple, glyph, '⌘', 'Command'),
      ('Mod', other, glyph, 'Ctrl', 'Ctrl'),
      ('option', apple, both, '⌥ Option', 'Option'),
      ('Option', other, both, 'Alt', 'Alt'),
      ('Cmd', other, word, 'Windows', 'Windows'),
      ('Return', apple, glyph, '↵', 'Return'),
      ('Return', other, glyph, '↵', 'Enter'),
      ('Esc', other, both, 'Escape', 'Escape'),
      ('Backspace', apple, word, 'Delete', 'Delete'),
      (' ', other, glyph, 'Space', 'Space'),
      ('ArrowUp', other, glyph, '↑', 'Up Arrow'),
      ('k', apple, both, 'K', 'K'),
      (' Caps Lock ', other, glyph, 'Caps Lock', 'Caps Lock'),
    ]) {
      testWidgets('"$key" on ${platform.name} as ${show.name}', (tester) async {
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(
          app(RefractionKeyLegend(key, platform: platform, show: show)),
        );
        expect(find.text(printed), findsOneWidget);
        expect(find.bySemanticsLabel(spoken), findsOneWidget);
        semantics.dispose();
      });
    }

    testWidgets('names the side and keeps the name under an icon', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        app(
          const RefractionKeyLegend(
            'Shift',
            side: RefractionKeySide.right,
            icon: Icon(Icons.arrow_upward),
          ),
        ),
      );
      expect(find.text('Right'), findsOneWidget);
      expect(find.text('Shift'), findsNothing);
      expect(find.bySemanticsLabel('Right Shift'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets(
      'is for the platform that the app runs on',
      (tester) async {
        await tester.pumpWidget(app(const RefractionKeyLegend('Mod')));
        expect(
          find.text(
            defaultTargetPlatform == TargetPlatform.macOS ? '⌘' : 'Ctrl',
          ),
          findsOneWidget,
        );
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.macOS,
        TargetPlatform.windows,
      }),
    );
  });

  group('a key', () {
    BoxDecoration decoration(WidgetTester tester) =>
        tester
                .widget<AnimatedContainer>(find.byType(AnimatedContainer))
                .decoration!
            as BoxDecoration;

    testWidgets('is as large as asked, and wider for a long legend', (
      tester,
    ) async {
      for (final (size, side) in [
        (RefractionKeycapSize.sm, 20.0),
        (RefractionKeycapSize.md, 24.0),
        (RefractionKeycapSize.lg, 32.0),
      ]) {
        await tester.pumpWidget(
          app(
            RefractionKeycap(size: size, legend: const SizedBox.shrink()),
            still: true,
          ),
        );
        expect(tester.getSize(find.byType(RefractionKeycap)), Size(side, side));
      }
      await tester.pumpWidget(
        app(
          const RefractionKeycap(minWidth: 120, legend: SizedBox.shrink()),
          still: true,
        ),
      );
      expect(tester.getSize(find.byType(RefractionKeycap)).width, 120);
    });

    testWidgets('goes flat and down when pressed', (tester) async {
      const legend = RefractionKeyLegend('A');
      await tester.pumpWidget(app(const RefractionKeycap(legend: legend)));
      final up = tester.getCenter(find.text('A')).dy;
      expect((decoration(tester).border! as Border).bottom.width, 2);

      await tester.pumpWidget(
        app(const RefractionKeycap(legend: legend, pressed: true)),
      );
      await tester.pumpAndSettle();
      expect((decoration(tester).border! as Border).bottom.width, 1);
      expect(decoration(tester).color, colors.muted);
      expect(decoration(tester).boxShadow, isEmpty);
      expect(tester.getCenter(find.text('A')).dy, greaterThan(up));
    });

    testWidgets('has a ring when highlighted', (tester) async {
      await tester.pumpWidget(
        app(
          const RefractionKeycap(
            legend: RefractionKeyLegend('A'),
            highlighted: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final ring = find.descendant(
        of: find.byType(RefractionKeycap),
        matching: find.byType(CustomPaint),
      );
      final key = Offset.zero & tester.getSize(ring.first);
      // Two lines round the key, their corners further out than its own 6.
      expect(
        ring,
        paints
          ..drrect(
            outer: RRect.fromRectAndRadius(
              key.inflate(4),
              const Radius.circular(10),
            ),
            color: colors.primary.withValues(alpha: 0.2),
          )
          ..drrect(
            outer: RRect.fromRectAndRadius(
              key.inflate(1),
              const Radius.circular(7),
            ),
            color: colors.primary,
          ),
      );
      expect((decoration(tester).border! as Border).top.color, colors.primary);
    });

    testWidgets('looks held down also while it is highlighted', (tester) async {
      await tester.pumpWidget(
        app(
          const RefractionKeycap(
            legend: RefractionKeyLegend('A'),
            highlighted: true,
            pressed: true,
          ),
          still: true,
        ),
      );
      expect(decoration(tester).color, colors.muted);
      expect(
        DefaultTextStyle.of(tester.element(find.text('A'))).style.color,
        colors.foreground,
      );
      expect(
        find.descendant(
          of: find.byType(RefractionKeycap),
          matching: find.byType(CustomPaint),
        ),
        paints..drrect(),
      );
      expect((decoration(tester).border! as Border).top.color, colors.primary);
    });

    testWidgets('takes as long as its style says, and no time without motion', (
      tester,
    ) async {
      Duration duration() => tester
          .widget<AnimatedContainer>(find.byType(AnimatedContainer))
          .duration;
      Future<void> show({Duration? own, bool still = false}) =>
          tester.pumpWidget(
            app(
              RefractionKeycap(
                legend: const RefractionKeyLegend('A'),
                style: RefractionKeycapStyle(duration: own),
              ),
              still: still,
            ),
          );
      await show();
      expect(duration(), const Duration(milliseconds: 100));
      await show(own: const Duration(milliseconds: 300));
      expect(duration(), const Duration(milliseconds: 300));
      await show(own: const Duration(milliseconds: 300), still: true);
      expect(duration(), Duration.zero);
    });

    testWidgets('keeps the side and the key a quarter of the text apart', (
      tester,
    ) async {
      for (final (size, gap) in [
        (RefractionKeycapSize.sm, 3.0),
        (RefractionKeycapSize.md, 3.5),
        (RefractionKeycapSize.lg, 4.0),
      ]) {
        await tester.pumpWidget(
          app(
            RefractionKeycap(
              size: size,
              legend: const RefractionKeyLegend(
                'Shift',
                side: RefractionKeySide.left,
                show: RefractionKeyLegendShow.word,
              ),
            ),
            still: true,
          ),
        );
        expect(
          tester.getTopLeft(find.text('Shift')).dx -
              tester.getTopRight(find.text('Left')).dx,
          closeTo(gap, 0.01),
        );
      }
    });

    testWidgets('can be read as something else', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        app(
          const RefractionKeycap(
            legend: RefractionKeyLegend('A'),
            semanticLabel: 'The key to press next',
          ),
        ),
      );
      expect(find.bySemanticsLabel('The key to press next'), findsOneWidget);
      expect(find.bySemanticsLabel('A'), findsNothing);
      semantics.dispose();
    });
  });

  expectReadableInEveryTheme(
    'a keycap',
    () => Column(
      children: [
        for (final size in RefractionKeycapSize.values)
          Row(
            spacing: 8,
            children: [
              RefractionKeycap(
                size: size,
                legend: const RefractionKeyLegend('A'),
              ),
              RefractionKeycap(
                size: size,
                legend: const RefractionKeyLegend(
                  'Shift',
                  side: RefractionKeySide.left,
                  show: RefractionKeyLegendShow.word,
                ),
              ),
              RefractionKeycap(
                size: size,
                pressed: true,
                legend: const RefractionKeyLegend('B'),
              ),
              RefractionKeycap(
                size: size,
                highlighted: true,
                legend: const RefractionKeyLegend('C'),
              ),
            ],
          ),
      ],
    ),
  );

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const brand = Color(0xFF445566);
    final data = RefractionThemeData.light().copyWith(
      componentStyles: const [
        RefractionKeycapStyle(
          background: brand,
          sideColor: brand,
          sizes: {RefractionKeycapSize.lg: RefractionKeycapStyle(height: 44)},
        ),
      ],
    );
    Future<(Color?, Color?, double)> show(
      RefractionThemeData theme, [
      RefractionKeycapStyle? style,
      RefractionKeycapSize size = RefractionKeycapSize.lg,
    ]) async {
      await tester.pumpWidget(
        themed(
          RefractionKeycap(
            size: size,
            legend: const RefractionKeyLegend(
              'Shift',
              side: RefractionKeySide.left,
            ),
            style: style,
          ),
          theme: theme,
        ),
      );
      await tester.pumpAndSettle();
      return (
        look(drawnBox(tester)).color,
        tester.widget<Text>(find.text('Left')).style?.color,
        tester.getSize(find.byType(AnimatedContainer)).height,
      );
    }

    expect(await show(data), (brand, brand, 44));
    expect(await show(data, null, RefractionKeycapSize.sm), (brand, brand, 20));
    // What the key says about its legend counts for the legend too.
    expect(
      await show(
        data,
        const RefractionKeycapStyle(background: own, sideColor: own),
      ),
      (own, own, 44),
    );
    final plain = RefractionThemeData.light();
    expect(await show(plain), (
      plain.colors.card,
      plain.colors.mutedForeground,
      32,
    ));
  });
}
