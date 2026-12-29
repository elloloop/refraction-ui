import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/theme/hsl_color.dart';

import 'choice_helper.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  testWidgets('the pointer on the label of its field changes its look', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        RefractionField(
          label: 'Weekly summary',
          layout: RefractionFieldLayout.inline,
          child: RefractionSwitch(value: true, onChanged: (_) {}),
        ),
      ),
    );
    BoxDecoration shown() =>
        tester
                .widget<AnimatedContainer>(
                  find.descendant(
                    of: find.byType(RefractionSwitch),
                    matching: find.byType(AnimatedContainer),
                  ),
                )
                .decoration!
            as BoxDecoration;
    final rest = shown();
    await hover(tester, find.text('Weekly summary'));
    await tester.pumpAndSettle();
    expect(shown(), isNot(rest));
  });

  /// The thumb, where it lies in the switch.
  Rect thumb(WidgetTester tester) => tester
      .getRect(
        find.descendant(
          of: find.byType(AnimatedAlign),
          matching: find.byType(DecoratedBox),
        ),
      )
      .shift(-tester.getTopLeft(find.byType(RefractionSwitch)));

  expectReadableInEveryTheme(
    'a switch beside its label',
    () => Column(
      children: [
        for (final value in [false, true])
          RefractionField(
            label: 'Weekly summary',
            hint: 'Every Monday morning.',
            layout: RefractionFieldLayout.inline,
            child: RefractionSwitch(value: value, onChanged: (_) {}),
          ),
      ],
    ),
  );

  testWidgets('its state is seen in every theme', (tester) async {
    for (final MapEntry(key: name, value: data) in themeSweep.entries) {
      final page = data.colors.background;
      for (final value in [false, true]) {
        await tester.pumpWidget(
          themed(
            RefractionSwitch(value: value, onChanged: (_) {}),
            theme: data,
          ),
        );
        await tester.pumpAndSettle();
        final track = Color.alphaBlend(look(drawnBox(tester)).color!, page);
        final knob =
            tester
                    .widget<DecoratedBox>(
                      find.descendant(
                        of: find.byType(AnimatedAlign),
                        matching: find.byType(DecoratedBox),
                      ),
                    )
                    .decoration
                as BoxDecoration;
        expect(
          ColorMath.contrast(knob.color!, track),
          greaterThanOrEqualTo(3),
          reason: '$name, thumb, $value',
        );
        if (!value) {
          expect(
            ColorMath.contrast(track, page),
            greaterThanOrEqualTo(3),
            reason: '$name, track',
          );
        }
      }
    }
  });

  testWidgets('the thumb goes to the end the text runs to', (tester) async {
    for (final (direction, value, left) in [
      (TextDirection.ltr, false, 2.0),
      (TextDirection.ltr, true, 18.0),
      (TextDirection.rtl, false, 18.0),
      (TextDirection.rtl, true, 2.0),
    ]) {
      await tester.pumpWidget(
        themed(
          RefractionSwitch(value: value, onChanged: (_) {}),
          direction: direction,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        thumb(tester),
        Rect.fromLTWH(left, 2, 16, 16),
        reason: '$direction, $value',
      );
    }
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const brand = Color(0xFF445566);
    final data = RefractionThemeData.light().copyWith(
      componentStyles: const [
        RefractionSwitchStyle(
          checkedTrackColor: brand,
          borderRadius: BorderRadius.zero,
          width: 52,
          height: 32,
          gap: 4,
        ),
      ],
    );
    Future<void> pump({RefractionSwitchStyle? style}) async {
      await tester.pumpWidget(
        themed(
          RefractionSwitch(value: true, onChanged: (_) {}, style: style),
          theme: data,
        ),
      );
      await tester.pumpAndSettle();
    }

    await pump();
    expect(look(drawnBox(tester)).color, brand);
    expect(look(drawnBox(tester)).borderRadius, BorderRadius.zero);
    // The thumb follows the track.
    expect(thumb(tester), const Rect.fromLTWH(24, 4, 24, 24));

    await pump(style: const RefractionSwitchStyle(checkedTrackColor: own));
    expect(look(drawnBox(tester)).color, own);
    expect(look(drawnBox(tester)).borderRadius, BorderRadius.zero);

    await tester.pumpWidget(
      themed(RefractionSwitch(value: true, onChanged: (_) {})),
    );
    expect(
      look(drawnBox(tester)).color,
      RefractionThemeData.minimalLight().colors.primary,
    );
  });

  testWidgets('its focus ring moves nothing', (tester) async {
    await tester.pumpWidget(
      themed(RefractionSwitch(value: false, onChanged: (_) {})),
    );
    final before = tester.getRect(find.byType(RefractionSwitch));
    await press(tester, LogicalKeyboardKey.tab);
    expect(ring(drawnBox(tester))!.strokeInset, -2);
    expect(tester.getRect(find.byType(RefractionSwitch)), before);
  });

  testWidgets('comes in three sizes, which a style corrects', (tester) async {
    Future<Size> sizeOf(
      RefractionSwitchSize size, {
      RefractionSwitchStyle? style,
      RefractionSwitchStyle? brand,
    }) async {
      await tester.pumpWidget(
        themed(
          RefractionSwitch(
            value: true,
            size: size,
            style: style,
            onChanged: (_) {},
          ),
          theme: RefractionThemeData.light().copyWith(
            componentStyles: [?brand],
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getSize(find.byType(RefractionSwitch));
    }

    expect(await sizeOf(RefractionSwitchSize.sm), const Size(28, 16));
    // The thumb stands two pixels from the edge in every size.
    expect(thumb(tester), const Rect.fromLTWH(14, 2, 12, 12));
    expect(await sizeOf(RefractionSwitchSize.defaultSize), const Size(36, 20));
    expect(await sizeOf(RefractionSwitchSize.lg), const Size(44, 24));
    expect(thumb(tester), const Rect.fromLTWH(22, 2, 20, 20));

    const brand = RefractionSwitchStyle(
      width: 40,
      sizes: {RefractionSwitchSize.sm: RefractionSwitchStyle(width: 30)},
    );
    expect(
      await sizeOf(RefractionSwitchSize.sm, brand: brand),
      const Size(30, 16),
    );
    expect(
      await sizeOf(RefractionSwitchSize.lg, brand: brand),
      const Size(40, 24),
    );
    // What the switch itself is given beats every correction of the theme.
    expect(
      await sizeOf(
        RefractionSwitchSize.sm,
        style: const RefractionSwitchStyle(width: 50),
        brand: brand,
      ),
      const Size(50, 16),
    );
  });

  testWidgets('a style sets the time a change takes and how dim it gets', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        const RefractionSwitch(
          value: true,
          disabled: true,
          style: RefractionSwitchStyle(
            duration: Duration(milliseconds: 10),
            disabledOpacity: 0.3,
          ),
        ),
      ),
    );
    const time = Duration(milliseconds: 10);
    expect(drawnBox(tester).duration, time);
    expect(
      tester.widget<AnimatedAlign>(find.byType(AnimatedAlign)).duration,
      time,
    );
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0.3);
  });

  testWidgets('the focus ring is seen around one that is on in every theme', (
    tester,
  ) async {
    for (final MapEntry(key: name, value: data) in themeSweep.entries) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        themed(RefractionSwitch(value: true, onChanged: (_) {}), theme: data),
      );
      await press(tester, LogicalKeyboardKey.tab);
      final line = ring(drawnBox(tester))!;
      // In many themes it has the color of the track. The page between the two
      // tells them apart.
      expect(line.strokeInset, lessThanOrEqualTo(-2), reason: name);
      expect(line.width, greaterThanOrEqualTo(2), reason: name);
    }
  });

  testWidgets('a Space held down turns it once', (tester) async {
    var turns = 0;
    await tester.pumpWidget(
      themed(RefractionSwitch(value: false, onChanged: (_) => turns++)),
    );
    await press(tester, LogicalKeyboardKey.tab);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.space);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.space);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(turns, 1);
  });
}
