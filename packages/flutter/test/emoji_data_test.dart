import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

void main() {
  group('dataset completeness', () {
    test('ships the full modern emoji set (>= 1800 entries)', () {
      expect(EmojiData.getAllEmojis().length, greaterThanOrEqualTo(1800));
    });

    test('every entry has a glyph, a name, and at least one shortcode', () {
      for (final e in EmojiData.getAllEmojis()) {
        expect(e.emoji, isNotEmpty, reason: e.name);
        expect(e.name, isNotEmpty);
        expect(e.shortcodes, isNotEmpty, reason: e.name);
        expect(e.shortcode, isNotEmpty);
      }
    });

    test('grouped data covers every category and sums to the flat set', () {
      var total = 0;
      for (final category in EmojiCategory.values) {
        final group = EmojiData.data[category]!;
        expect(group, isNotEmpty, reason: '$category');
        total += group.length;
      }
      expect(total, EmojiData.getAllEmojis().length);
    });
  });

  group('single source of truth', () {
    test('composer shortcodes resolve from the same dataset', () {
      final codes = refractionDefaultShortcodes();
      // Canonical aliases from the dataset.
      expect(codes['grinning'], '😀');
      expect(codes['joy'], '😂');
      expect(codes['fire'], '🔥');
      expect(codes['pizza'], '🍕');
    });

    test('ranked search finds by name/keyword/shortcode', () {
      final pizza = EmojiData.search('pizza');
      expect(pizza.any((e) => e.emoji == '🍕'), isTrue);
      // Exact shortcode ranks first.
      final joy = EmojiData.search('joy');
      expect(joy.first.emoji, '😂');
      expect(EmojiData.search('   '), isEmpty);
      expect(EmojiData.search(':joy:'), joy);
      expect(EmojiData.search(':jo'), EmojiData.search('jo'));
    });
  });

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
      // An alias, where the emoji's own words also match.
      expect(EmojiData.search('joy').first.emoji, '😂');
      expect(EmojiData.search('zzzz'), isEmpty);
    });
  });

  group('twemoji seam', () {
    test('codepoint slug matches twemoji naming rules', () {
      expect(twemojiCodepoint('😀'), '1f600');
      expect(twemojiCodepoint('👍'), '1f44d');
      // VS-16 stripped when no ZWJ present.
      expect(twemojiCodepoint('❤️'), '2764');
      // ZWJ sequence keeps its selectors joined.
      expect(twemojiCodepoint('👨‍👩‍👧'), '1f468-200d-1f469-200d-1f467');
    });

    test('bundled Twemoji covers virtually the whole dataset', () {
      // Only the emoji of Unicode 15.1 and 16.0 have no bundled picture yet;
      // the platform draws those.
      final without = EmojiData.getAllEmojis().where((e) => !hasTwemoji(e));
      expect(without.length, lessThanOrEqualTo(37), reason: '$without');
    });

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

  group('EmojiRenderer seam', () {
    testWidgets('default (native) renderer paints the glyph as text', (
      tester,
    ) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Builder(
            builder: (context) => defaultEmojiRenderer(
              context,
              const EmojiEntry(
                emoji: '🎉',
                name: 'party popper',
                category: EmojiCategory.activities,
                shortcodes: ['tada'],
              ),
              24,
            ),
          ),
        ),
      );
      expect(find.text('🎉'), findsOneWidget);
    });
  });
}
