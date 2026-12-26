import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  // Use the native renderer in widget tests so assertions can find glyphs as
  // text (the default Twemoji renderer paints SVGs, exercised separately in
  // emoji_data_test.dart) and no async asset load is involved.
  Widget buildApp({
    ValueChanged<EmojiEntry>? onSelect,
    List<EmojiSticker> stickers = const [],
    EmojiRenderer renderer = defaultEmojiRenderer,
    bool reduceMotion = false,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(disableAnimations: reduceMotion),
          child: RefractionTheme(
            data: RefractionThemeData.light(),
            child: RefractionEmojiPicker(
              onSelect: onSelect,
              stickers: stickers,
              emojiRenderer: renderer,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('renders search + smileys grid by default', (tester) async {
    await tester.pumpWidget(buildApp());
    expect(find.byType(TextField), findsOneWidget);
    // Grinning face appears in the smileys tab AND as the first grid cell.
    expect(find.text('😀'), findsNWidgets(2));
  });

  testWidgets('filters emoji on search', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.enterText(find.byType(TextField), 'pizza');
    await tester.pumpAndSettle();
    expect(find.text('🍕'), findsOneWidget);
    // The smileys tab glyph remains, but the grid no longer shows it.
    expect(find.text('😀'), findsOneWidget);
  });

  testWidgets('switches category shows that category header', (tester) async {
    await tester.pumpWidget(buildApp());
    // Tap the Food & Drink tab (🍎).
    await tester.tap(find.text('🍎').first);
    await tester.pumpAndSettle();
    expect(find.text('Food & Drink'), findsOneWidget);
  });

  testWidgets('selecting an emoji fires onSelect and reveals recents', (
    tester,
  ) async {
    EmojiEntry? selected;
    await tester.pumpWidget(buildApp(onSelect: (e) => selected = e));
    // Tap the grinning face in the grid (last instance; first is the tab).
    await tester.tap(find.text('😀').last);
    await tester.pumpAndSettle();
    expect(selected, isNotNull);
    expect(selected!.name, 'grinning face');
    // A recents tab (🕘) now exists.
    expect(find.text('🕘'), findsOneWidget);
  });

  testWidgets('EmojiRenderer seam is used for every glyph', (tester) async {
    const sentinelKey = Key('custom-emoji');
    await tester.pumpWidget(
      buildApp(
        renderer: (context, entry, size) =>
            SizedBox(key: sentinelKey, width: size, height: size),
      ),
    );
    // The grid renders through the injected renderer, not native text.
    expect(find.byKey(sentinelKey), findsWidgets);
  });

  testWidgets('stickers tab appears only when stickers are supplied', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    expect(find.text('🎟️'), findsNothing);

    await tester.pumpWidget(
      buildApp(
        stickers: const [EmojiSticker(id: 's1', label: 'Star', glyph: '⭐')],
      ),
    );
    expect(find.text('🎟️'), findsOneWidget);
  });

  testWidgets('reduced motion still switches categories in one frame', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp(reduceMotion: true));
    await tester.tap(find.text('🍎').first);
    // A single pump (no long settle) reaches the new category — the switch is
    // an opacity-only cross-fade with a shortened duration.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Food & Drink'), findsOneWidget);
  });

  testWidgets('the arrow keys move in the grid, and Enter chooses', (
    tester,
  ) async {
    final chosen = <String>[];
    await tester.pumpWidget(buildApp(onSelect: (e) => chosen.add(e.name)));
    Future<void> press(LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }

    Focus.of(tester.element(find.text('😀').last)).requestFocus();
    await tester.pump();
    final smileys = EmojiData.data[EmojiCategory.smileys]!;
    await press(LogicalKeyboardKey.arrowRight);
    await press(LogicalKeyboardKey.enter);
    expect(chosen.last, smileys[1].name);
    await press(LogicalKeyboardKey.arrowDown);
    await press(LogicalKeyboardKey.enter);
    expect(chosen.last, smileys[9].name, reason: 'eight are side by side');

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await press(LogicalKeyboardKey.end);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await press(LogicalKeyboardKey.enter);
    expect(chosen.last, smileys.last.name);
    expect(
      tester
          .getRect(find.byType(GridView))
          .contains(tester.getCenter(find.text(smileys.last.emoji).last)),
      isTrue,
    );
  });

  testWidgets('a search says when nothing matches, and can be cleared', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    final before = tester.getSize(find.byType(RefractionEmojiPicker));
    expect(find.bySemanticsLabel('Clear search'), findsNothing);
    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pumpAndSettle();
    expect(find.text('No emoji match "zzzz"'), findsOneWidget);
    expect(tester.getSize(find.byType(RefractionEmojiPicker)), before);
    await tester.tap(find.bySemanticsLabel('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('😀'), findsNWidgets(2));
  });

  testWidgets('an emoji grows under the pointer, but not with less motion', (
    tester,
  ) async {
    double scale() => tester
        .widget<AnimatedScale>(
          find.ancestor(
            of: find.text('😀').last,
            matching: find.byType(AnimatedScale),
          ),
        )
        .scale;
    await tester.pumpWidget(buildApp());
    await hover(tester, find.text('😀').last);
    expect(scale(), greaterThan(1));
    await tester.pumpWidget(buildApp(reduceMotion: true));
    await tester.pump();
    expect(scale(), 1);
  });

  testWidgets('it is as wide as its parent when told so', (tester) async {
    await tester.pumpWidget(
      themed(
        const SizedBox(
          width: 640,
          height: 400,
          child: RefractionEmojiPicker(
            width: double.infinity,
            fillHeight: true,
            emojiRenderer: defaultEmojiRenderer,
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final delegate =
        tester.widget<GridView>(find.byType(GridView)).gridDelegate
            as SliverGridDelegateWithFixedCrossAxisCount;
    expect(delegate.crossAxisCount, greaterThan(8));
  });

  expectReadableInEveryTheme(
    'an emoji picker, open, searched and empty',
    () => const Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        RefractionEmojiPicker(emojiRenderer: defaultEmojiRenderer),
        RefractionEmojiPicker(
          emojiRenderer: defaultEmojiRenderer,
          search: 'heart',
        ),
        RefractionEmojiPicker(
          emojiRenderer: defaultEmojiRenderer,
          search: 'no such emoji',
          stickers: [EmojiSticker(id: 's', label: 'Star', glyph: '⭐')],
        ),
      ],
    ),
    size: const Size(1040, 900),
  );

  testWidgets('its style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const themeColor = Color(0xFF445566);
    Future<(Color?, double, Color?)> drawn(
      List<RefractionComponentStyle<dynamic>> styles, [
      RefractionEmojiPickerStyle? style,
    ]) async {
      await tester.pumpWidget(
        themed(
          theme: RefractionThemeData.light().copyWith(componentStyles: styles),
          RefractionEmojiPicker(
            key: UniqueKey(),
            emojiRenderer: defaultEmojiRenderer,
            style: style,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final surface = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(RefractionEmojiPicker),
              matching: find.byType(Container),
            )
            .first,
      );
      return (
        (surface.decoration! as BoxDecoration).color,
        tester.getSize(find.byType(GridView)).height,
        tester.widget<Icon>(find.byIcon(Icons.search)).color ??
            IconTheme.of(tester.element(find.byIcon(Icons.search))).color,
      );
    }

    final colors = RefractionThemeData.light().colors;
    final tokens = await drawn([]);
    expect(tokens.$1, colors.popover);
    expect(tokens.$3, colors.mutedForeground);

    // The styles of menus and fields reach it as well.
    final around = await drawn([
      const RefractionMenuStyle(background: themeColor),
      const RefractionInputStyle(iconColor: themeColor),
      const RefractionEmojiPickerStyle(gridHeight: 200),
    ]);
    expect(around.$1, themeColor);
    expect(around.$2, tokens.$2 - 56);
    expect(around.$3, themeColor);

    final mixed = await drawn(
      [
        const RefractionMenuStyle(background: themeColor),
        const RefractionEmojiPickerStyle(
          gridHeight: 200,
          search: RefractionInputStyle(iconColor: themeColor),
        ),
      ],
      const RefractionEmojiPickerStyle(
        menu: RefractionMenuStyle(background: own),
        gridHeight: 156,
      ),
    );
    expect(mixed.$1, own);
    expect(mixed.$2, tokens.$2 - 100);
    expect(mixed.$3, themeColor);
  });
}
