import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

/// What the picker offers and finds, against the web picker it matches.
void main() {
  group('the same emoji as the web picker', () {
    test('every emoji of the web dataset, in its order', () {
      final source = File(
        '../emoji-picker/src/emoji-dataset.generated.ts',
      ).readAsStringSync();
      final web = [
        for (final match in RegExp(
          r'^  \["([^"]+)",',
          multiLine: true,
        ).allMatches(source))
          match.group(1)!,
      ];
      expect(EmojiData.all.map((e) => e.emoji), web);
    });

    test('search ranks and stops as the web search does', () {
      // An exact shortcode, then an alias that names the same emoji.
      expect(EmojiData.search('fire').first.emoji, '🔥');
      expect(EmojiData.search('a').length, 50);
      expect(EmojiData.search('a', limit: 3).length, 3);
      expect(EmojiData.search('salute').first.emoji, '🫡');
      expect(EmojiData.search('zzzz'), isEmpty);
    });
  });

  group('the starter stickers', () {
    test('the starter stickers are those of the web picker', () {
      final source = File('../emoji-picker/src/stickers.ts').readAsStringSync();
      final pack = source.substring(source.indexOf('stickers: ['));
      List<String> values(String field) => [
        for (final match in RegExp("$field: '([^']+)'").allMatches(pack))
          match.group(1)!,
      ];
      final stickers = refractionStarterStickers();
      expect(stickers.map((s) => s.id), values('id'));
      expect(stickers.map((s) => s.label), values('label'));
      for (final s in stickers) {
        expect(s.builder, isNotNull);
      }
      final set = refractionStarterStickerSet();
      expect(
        (set.id, set.label, set.icon),
        ('refraction-starter', 'Refraction', '⭐'),
      );
      expect(set.stickers.map((s) => s.id), stickers.map((s) => s.id));
    });

    testWidgets('the sticker that moves holds still with less motion', (
      tester,
    ) async {
      for (final still in [false, true]) {
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: MediaQuery(
              data: MediaQueryData(disableAnimations: still),
              child: Builder(
                key: ValueKey(still),
                builder: (context) =>
                    refractionStarterStickers().first.builder!(context, 48),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 500));
        final scale = tester.widget<ScaleTransition>(
          find.byType(ScaleTransition),
        );
        expect(scale.scale.value, still ? 1 : closeTo(1.08, 0.001));
      }
      await tester.pumpWidget(const SizedBox());
    });
  });
}
