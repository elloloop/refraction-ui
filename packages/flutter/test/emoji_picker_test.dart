import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

import 'line_icon_find.dart';

void main() {
  // The platform's own emoji, so that a test finds them as text, and no asset
  // is loaded.
  Widget buildApp({
    ValueChanged<EmojiEntry>? onSelect,
    ValueChanged<EmojiSticker>? onStickerSelect,
    List<EmojiStickerSet>? stickerSets,
    List<EmojiEntry> recentEmojis = const [],
    int maxRecent = 24,
    String search = '',
    EmojiRenderer renderer = defaultEmojiRenderer,
    EmojiStickerRenderer stickerRenderer = defaultEmojiStickerRenderer,
    RefractionEmojiPickerStyle? style,
    bool reduceMotion = false,
    TextDirection direction = TextDirection.ltr,
  }) => MaterialApp(
    home: Scaffold(
      body: MediaQuery(
        data: MediaQueryData(disableAnimations: reduceMotion),
        child: Directionality(
          textDirection: direction,
          child: RefractionTheme(
            data: RefractionThemeData.light(),
            child: RefractionEmojiPicker(
              onSelect: onSelect,
              onStickerSelect: onStickerSelect,
              stickerSets: stickerSets,
              recentEmojis: recentEmojis,
              maxRecent: maxRecent,
              search: search,
              emojiRenderer: renderer,
              stickerRenderer: stickerRenderer,
              style: style,
            ),
          ),
        ),
      ),
    ),
  );

  final smileys = EmojiData.data[EmojiCategory.smileys]!;
  final activities = EmojiData.data[EmojiCategory.activities]!;

  /// The cell of the emoji [name]; the open tab may show the same emoji.
  Finder cell(String name) => find.descendant(
    of: find.byType(CustomScrollView),
    matching: find.bySemanticsLabel(name),
  );

  /// A heading in the grid; the tooltip of a tab may say the same.
  Finder heading(String name) => find.descendant(
    of: find.byType(CustomScrollView),
    matching: find.text(name),
  );

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  /// Gives the keyboard's focus to the cell of the emoji [name].
  Future<void> focus(WidgetTester tester, String name) async {
    final inside = find.descendant(
      of: cell(name).first,
      matching: find.byType(AnimatedScale),
    );
    Focus.of(tester.element(inside)).requestFocus();
    await tester.pumpAndSettle();
  }

  testWidgets('it starts with the smileys, below their heading', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Search emojis...'), findsOneWidget);
    // On the tab and as the first emoji.
    expect(find.text('😀'), findsNWidgets(2));
    expect(heading('Smileys & Emotion'), findsOneWidget);
    expect(
      tester.getSize(find.byType(RefractionEmojiPicker)),
      const Size(320, 360),
    );
  });

  testWidgets('a search takes the place of the tabs', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.enterText(find.byType(TextField), 'pizza');
    await tester.pumpAndSettle();
    expect(find.text('🍕'), findsOneWidget);
    expect(find.text('😀'), findsNothing);
    expect(heading('Smileys & Emotion'), findsNothing);

    await tester.enterText(find.byType(TextField), ':pizza:');
    await tester.pumpAndSettle();
    expect(find.text('🍕'), findsOneWidget);

    // Nothing is asked for yet.
    await tester.enterText(find.byType(TextField), ' :');
    await tester.pumpAndSettle();
    expect(find.text('😀'), findsNWidgets(2));
  });

  testWidgets('it follows a new search of its owner', (tester) async {
    await tester.pumpWidget(buildApp(search: 'pizza'));
    expect(find.text('🍕'), findsOneWidget);
    await tester.pumpWidget(buildApp(search: 'fire engine'));
    await tester.pumpAndSettle();
    expect(find.text('fire engine'), findsOneWidget);
    expect(find.text('🚒'), findsOneWidget);
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();
    expect(find.text('😀'), findsNWidgets(2));
  });

  testWidgets('a tab opens its category', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.tap(find.text('🍎').first);
    await tester.pumpAndSettle();
    expect(heading('Food & Drink'), findsOneWidget);
  });

  testWidgets(
    'nothing moves as an emoji is picked, which is first on the next tab',
    (tester) async {
      final chosen = <String>[];
      await tester.pumpWidget(
        buildApp(
          onSelect: (entry) => chosen.add(entry.name),
          recentEmojis: activities.sublist(0, 3),
          maxRecent: 3,
        ),
      );
      await tester.pumpAndSettle();
      expect(heading('Recent'), findsOneWidget);
      final first = cell(activities.first.name);
      final before = tester.getTopLeft(cell(smileys.first.name));
      expect(tester.getTopLeft(first).dy, lessThan(before.dy));

      await tester.tap(cell(smileys.first.name));
      await tester.pumpAndSettle();
      expect(chosen, [smileys.first.name]);
      expect(tester.getTopLeft(cell(smileys.first.name)), before);
      expect(cell(activities[2].name), findsOneWidget);

      await tester.tap(find.text('🍎').first);
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(cell(smileys.first.name)).dx,
        lessThan(tester.getTopLeft(cell(activities.first.name)).dx),
      );
      expect(cell(activities[2].name), findsNothing, reason: 'three are kept');
    },
  );

  testWidgets('without one used last there is no heading for them', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    expect(heading('Recent'), findsNothing);
  });

  testWidgets('every emoji is drawn by the renderer', (tester) async {
    const sentinelKey = Key('custom-emoji');
    final sizes = <double>{};
    await tester.pumpWidget(
      buildApp(
        renderer: (context, entry, size) {
          sizes.add(size);
          return SizedBox(key: sentinelKey, width: size, height: size);
        },
      ),
    );
    expect(find.byKey(sentinelKey), findsWidgets);
    expect(sizes, {18, 22});
  });

  group('the sticker tab', () {
    // Looked for once a test has turned the semantics on.
    late final tab = find.bySemanticsLabel('Stickers');
    const star = EmojiSticker(id: 's1', label: 'Star', glyph: '🌟');
    const plain = EmojiSticker(id: 's2', label: 'Only a name');

    testWidgets('has the starter set where a sticker can be picked', (
      tester,
    ) async {
      Widget picker({
        ValueChanged<EmojiSticker>? onStickerSelect,
        List<EmojiStickerSet>? stickerSets,
      }) => buildApp(
        onStickerSelect: onStickerSelect,
        stickerSets: stickerSets,
        // No asset is loaded.
        stickerRenderer: (context, sticker, size) => Text('<${sticker.id}>'),
      );
      await tester.pumpWidget(picker());
      expect(tab, findsNothing);
      await tester.pumpWidget(picker(onStickerSelect: (_) {}));
      expect(find.text('⭐'), findsOneWidget);
      await tester.tap(tab);
      await tester.pumpAndSettle();
      expect(heading('Refraction'), findsOneWidget);
      expect(cell('Thumbs up'), findsOneWidget);
      expect(find.text('<thumbs-up>'), findsOneWidget);

      await tester.pumpWidget(
        picker(onStickerSelect: (_) {}, stickerSets: const []),
      );
      await tester.pumpAndSettle();
      expect(tab, findsNothing);
      expect(heading('Smileys & Emotion'), findsOneWidget);
    });

    testWidgets('shows the sets below their headings', (tester) async {
      final chosen = <String>[];
      await tester.pumpWidget(
        buildApp(
          onStickerSelect: (sticker) => chosen.add(sticker.id),
          stickerSets: const [
            EmojiStickerSet(
              id: 'a',
              label: 'Space',
              icon: '🚀',
              stickers: [star, plain],
            ),
            EmojiStickerSet(id: 'b', label: 'Later', stickers: []),
          ],
        ),
      );
      // The emoji of the first set.
      await tester.tap(find.text('🚀'));
      await tester.pumpAndSettle();
      expect(heading('Space'), findsOneWidget);
      expect(heading('Later'), findsOneWidget);
      expect(find.text('No stickers yet'), findsOneWidget);
      // Without a picture it is its name.
      expect(find.text('Only a name'), findsOneWidget);
      await tester.tap(find.text('🌟'));
      expect(chosen, ['s1']);
      // Four share the row.
      final size = tester.getSize(cell('Star'));
      expect(size.width, moreOrLessEquals((320 - 2 - 8 - 12) / 4));
      expect(size.height, size.width);

      // A search looks through the emoji, and ends on them.
      await tester.enterText(find.byType(TextField), 'pizza');
      await tester.pumpAndSettle();
      expect(find.text('🍕'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '');
      await tester.pumpAndSettle();
      expect(heading('Smileys & Emotion'), findsOneWidget);
    });

    testWidgets('takes the stickers of before as one set', (tester) async {
      await tester.pumpWidget(
        themed(
          const RefractionEmojiPicker(
            emojiRenderer: defaultEmojiRenderer,
            // ignore: deprecated_member_use_from_same_package
            stickers: [star],
          ),
        ),
      );
      await tester.tap(tab);
      await tester.pumpAndSettle();
      expect(find.text('🌟'), findsOneWidget);
    });
  });

  testWidgets('with less motion a category changes at once', (tester) async {
    await tester.pumpWidget(buildApp(reduceMotion: true));
    await tester.tap(find.text('🍎').first);
    await tester.pump();
    await tester.pump();
    expect(heading('Food & Drink'), findsOneWidget);
    expect(heading('Smileys & Emotion'), findsNothing);
  });

  testWidgets('the tabs are one stop, and the arrow keys open them', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildApp(
        onStickerSelect: (_) {},
        stickerSets: const [
          EmojiStickerSet(id: 'a', label: 'Space', stickers: []),
        ],
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pump();
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(heading('People & Body'), findsOneWidget);
    await press(tester, LogicalKeyboardKey.arrowLeft);
    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(find.text('No stickers yet'), findsOneWidget);
    await press(tester, LogicalKeyboardKey.home);
    expect(heading('Smileys & Emotion'), findsOneWidget);
    // The next stop is the first emoji.
    await press(tester, LogicalKeyboardKey.tab);
    expect(
      Focus.of(
        tester.element(
          find.descendant(
            of: cell(smileys.first.name),
            matching: find.byType(AnimatedScale),
          ),
        ),
      ).hasFocus,
      isTrue,
    );
  });

  testWidgets('in a right-to-left place the arrow keys follow', (tester) async {
    await tester.pumpWidget(buildApp(direction: TextDirection.rtl));
    await tester.tap(find.byType(TextField));
    await tester.pump();
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(heading('People & Body'), findsOneWidget);
  });

  testWidgets('a screen reader hears the tabs as tabs', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(buildApp());
    expect(find.bySemanticsLabel('Emoji picker'), findsOneWidget);
    expect(find.bySemanticsLabel('Emoji categories'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Food & Drink')),
      isSemantics(role: SemanticsRole.tab, isSelected: false),
    );
    semantics.dispose();
  });

  testWidgets('the arrow keys move in the grid, and Enter chooses', (
    tester,
  ) async {
    final chosen = <String>[];
    await tester.pumpWidget(
      buildApp(
        onSelect: (entry) => chosen.add(entry.name),
        recentEmojis: activities.sublist(0, 3),
      ),
    );
    Future<String> after(LogicalKeyboardKey key) async {
      await press(tester, key);
      await press(tester, LogicalKeyboardKey.enter);
      return chosen.last;
    }

    await focus(tester, activities.first.name);
    expect(await after(LogicalKeyboardKey.arrowRight), activities[1].name);
    // Past the heading, eight are side by side.
    expect(await after(LogicalKeyboardKey.arrowDown), smileys[1].name);
    expect(await after(LogicalKeyboardKey.arrowDown), smileys[9].name);
    expect(await after(LogicalKeyboardKey.end), smileys[15].name);
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(
      await after(LogicalKeyboardKey.arrowUp),
      activities[2].name,
      reason: 'the end of the short row',
    );

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await press(tester, LogicalKeyboardKey.end);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await press(tester, LogicalKeyboardKey.enter);
    expect(chosen.last, smileys.last.name);
  });

  testWidgets('a cell with the focus is in view, clear of the heading', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    // Its entrance is over.
    await tester.pumpAndSettle();
    final view = tester.getRect(find.byType(CustomScrollView));
    final heading = tester
        .getSize(
          find
              .descendant(
                of: find.byType(PinnedHeaderSliver),
                matching: find.byType(ColoredBox),
              )
              .first,
        )
        .height;
    await focus(tester, smileys.first.name);
    for (var row = 1; row < 14; row++) {
      await press(tester, LogicalKeyboardKey.arrowDown);
      final rect = tester.getRect(cell(smileys[row * 8].name).first);
      expect(
        rect.bottom,
        lessThanOrEqualTo(view.bottom + 0.01),
        reason: '$row',
      );
    }
    for (var row = 12; row >= 0; row--) {
      await press(tester, LogicalKeyboardKey.arrowUp);
      final rect = tester.getRect(cell(smileys[row * 8].name).first);
      expect(
        rect.top,
        greaterThanOrEqualTo(view.top + heading - 0.01),
        reason: '$row',
      );
    }
  });

  testWidgets('a search says when nothing matches, and can be cleared', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    final before = tester.getSize(find.byType(RefractionEmojiPicker));
    expect(find.bySemanticsLabel('Clear search'), findsNothing);
    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pumpAndSettle();
    expect(find.text('No emojis found'), findsOneWidget);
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
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(RefractionEmojiPicker)),
      const Size(640, 400),
    );
    // Seventeen share the row, each as wide as ever.
    final cells = [
      for (var i = 0; i < 18; i++) tester.getRect(cell(smileys[i].name)),
    ];
    expect(cells[16].top, cells.first.top);
    expect(cells[17].top, cells.first.bottom);
    expect(cells.first.size, const Size(36, 36));
    expect(cells[16].right, moreOrLessEquals(cells.first.left + 630));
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
          stickerSets: [
            EmojiStickerSet(
              id: 'a',
              label: 'Space',
              stickers: [EmojiSticker(id: 's', label: 'Star', glyph: '⭐')],
            ),
          ],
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
        tester.getSize(find.byType(RefractionEmojiPicker)).height,
        tester
                .widget<RefractionIcon>(
                  findLineIcon(RefractionIcons.pickerSearch),
                )
                .color ??
            IconTheme.of(
              tester.element(findLineIcon(RefractionIcons.pickerSearch)),
            ).color,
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
      const RefractionEmojiPickerStyle(height: 300),
    ]);
    expect(around.$1, themeColor);
    expect(around.$2, tokens.$2 - 60);
    expect(around.$3, themeColor);

    final mixed = await drawn(
      [
        const RefractionMenuStyle(background: themeColor),
        const RefractionEmojiPickerStyle(
          height: 300,
          search: RefractionInputStyle(iconColor: themeColor),
        ),
      ],
      const RefractionEmojiPickerStyle(
        menu: RefractionMenuStyle(background: own),
        height: 260,
      ),
    );
    expect(mixed.$1, own);
    expect(mixed.$2, tokens.$2 - 100);
    expect(mixed.$3, themeColor);
  });

  testWidgets('its style sets the sizes and the time, and its options win', (
    tester,
  ) async {
    const style = RefractionEmojiPickerStyle(
      width: 400,
      cellSize: 44,
      emojiSize: 30,
      duration: Duration(milliseconds: 40),
    );
    await tester.pumpWidget(buildApp(style: style));
    expect(tester.getSize(find.byType(RefractionEmojiPicker)).width, 400);
    expect(
      tester.getSize(cell(smileys.first.name)).width,
      moreOrLessEquals(44),
    );
    expect(tester.widget<Text>(find.text('😀').last).style!.fontSize, 30);
    expect(
      tester.widget<AnimatedScale>(find.byType(AnimatedScale).first).duration,
      const Duration(milliseconds: 40),
    );

    await tester.pumpWidget(
      themed(
        const RefractionEmojiPicker(
          width: 200,
          emojiSize: 20,
          emojiRenderer: defaultEmojiRenderer,
          style: style,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(RefractionEmojiPicker)).width, 200);
    expect(tester.widget<Text>(find.text('😀').last).style!.fontSize, 20);
  });

  testWidgets('a grid height of before still holds, also in a search', (
    tester,
  ) async {
    const style = RefractionEmojiPickerStyle(
      // ignore: deprecated_member_use_from_same_package
      gridHeight: 120,
    );
    await tester.pumpWidget(buildApp(style: style));
    expect(tester.getSize(find.byType(CustomScrollView)).height, 120);
    final before = tester.getSize(find.byType(RefractionEmojiPicker));
    await tester.enterText(find.byType(TextField), 'pizza');
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(RefractionEmojiPicker)), before);
  });

  testWidgets('the search field is emptied by Escape and its button', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'pizza');
    await tester.pumpAndSettle();
    await press(tester, LogicalKeyboardKey.escape);
    expect(heading('Smileys & Emotion'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '',
    );
  });

  testWidgets('it fades and grows in, and is a dialog', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(buildApp());
    Opacity fade() => tester.widget<Opacity>(
      find
          .descendant(
            of: find.byType(RefractionEmojiPicker),
            matching: find.byType(Opacity),
          )
          .first,
    );
    expect(fade().opacity, 0);
    await tester.pumpAndSettle();
    expect(fade().opacity, 1);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Emoji picker')).role,
      SemanticsRole.dialog,
    );
    semantics.dispose();
  });

  testWidgets('the objects tab shows a light bulb', (tester) async {
    await tester.pumpWidget(buildApp());
    expect(EmojiData.categoryIcons[EmojiCategory.objects], '💡');
  });

  testWidgets('fits a narrow place, right to left, with large text', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        direction: TextDirection.rtl,
        width: 320,
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: SingleChildScrollView(
            child: RefractionEmojiPicker(onSelect: (_) {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
