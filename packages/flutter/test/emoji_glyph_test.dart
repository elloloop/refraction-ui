import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'widget_test_helper.dart';

void main() {
  Widget glyph(
    String emoji, {
    bool animate = true,
    bool still = false,
    double? size,
  }) => themed(
    Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: still),
        child: RefractionEmojiGlyph(emoji, animate: animate, size: size),
      ),
    ),
  );

  testWidgets('it takes the best picture there is', (tester) async {
    Future<(int, int, int)> drawn(Widget widget) async {
      await tester.pumpWidget(widget);
      return (
        find.byType(LottieBuilder).evaluate().length,
        find.byType(SvgPicture).evaluate().length,
        find.byType(Text).evaluate().length,
      );
    }

    // Its still picture stands in until the file is read.
    expect(await drawn(glyph('🎉')), (1, 1, 0));
    expect(await drawn(glyph('🎉', animate: false)), (0, 1, 0));
    expect(await drawn(glyph('🎉', still: true)), (0, 1, 0));
    expect(await drawn(glyph('🇬🇧')), (0, 1, 0));
    // Asked for as text.
    expect(await drawn(glyph('❤\uFE0E')), (0, 0, 1));
    expect(await drawn(glyph('two words')), (0, 0, 1));
  });

  testWidgets('it is as large as the text, or as it is told', (tester) async {
    Size size() => tester.getSize(find.byType(RefractionEmojiGlyph));

    await tester.pumpWidget(
      themed(
        const DefaultTextStyle(
          style: TextStyle(fontSize: 22),
          child: RefractionEmojiGlyph('🇬🇧'),
        ),
      ),
    );
    expect(size(), const Size.square(22));
    await tester.pumpWidget(glyph('🇬🇧', size: 56));
    expect(size(), const Size.square(56));
    // An emoji of the platform stays in its box.
    await tester.pumpWidget(glyph('❤\uFE0E', size: 40));
    expect(size(), const Size.square(40));
    expect(tester.takeException(), isNull);
  });

  testWidgets('its foot is a little below the line of text', (tester) async {
    Future<double> foot([
      List<RefractionComponentStyle<dynamic>> styles = const [],
      RefractionEmojiGlyphStyle? own,
    ]) async {
      await tester.pumpWidget(
        themed(
          theme: RefractionThemeData.light().copyWith(componentStyles: styles),
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              const SizedBox(
                height: 40,
                child: Baseline(
                  baseline: 40,
                  baselineType: TextBaseline.alphabetic,
                  child: Text('x'),
                ),
              ),
              RefractionEmojiGlyph('🇬🇧', size: 40, style: own),
            ],
          ),
        ),
      );
      return tester.getRect(find.byType(RefractionEmojiGlyph)).bottom -
          tester.getRect(find.byType(Row)).top -
          40;
    }

    const themeStyle = RefractionEmojiGlyphStyle(offset: -0.25);
    expect(await foot(), 5);
    expect(await foot([themeStyle]), 10);
    expect(
      await foot([themeStyle], const RefractionEmojiGlyphStyle(offset: 0)),
      0,
    );
  });

  testWidgets('a screen reader hears what stands around it', (tester) async {
    await tester.pumpWidget(
      themed(
        Semantics(
          label: 'Fire',
          button: true,
          child: const RefractionEmojiGlyph('❤\uFE0E'),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.byType(RefractionEmojiGlyph)),
      isSemantics(label: 'Fire', isButton: true),
    );
  });

  testWidgets('it grows with the reader\'s text size', (tester) async {
    await tester.pumpWidget(
      themed(
        const MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(2)),
          child: Center(child: RefractionEmojiGlyph('🇬🇧', size: 20)),
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(RefractionEmojiGlyph)),
      const Size.square(40),
    );
  });
}
