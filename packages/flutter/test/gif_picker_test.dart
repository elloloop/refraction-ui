import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

import 'line_icon_find.dart';

final _still = MemoryImage(
  base64Decode('R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7'),
);
final _moving = MemoryImage(
  base64Decode('R0lGODlhAQABAIAAAP///////yH5BAEAAAAALAAAAAABAAEAAAIBRAA7'),
);

List<RefractionGifItem> _gifs(int count) => [
  for (var i = 0; i < count; i++)
    RefractionGifItem(
      id: '$i',
      preview: _still,
      animated: _moving,
      width: 100,
      height: 100,
      alt: 'gif $i',
    ),
];

void main() {
  final searches = <String>[];
  setUp(searches.clear);

  Widget picker({
    List<RefractionGifItem>? results,
    RefractionGifStatus status = RefractionGifStatus.ready,
    RefractionGifTab? tab,
    List<RefractionGifTab> tabs = RefractionGifTab.values,
    ValueChanged<RefractionGifTab>? onTabChanged,
    ValueChanged<RefractionGifItem>? onSelected,
    VoidCallback? onRetry,
    VoidCallback? onLoadMore,
    bool hasMore = false,
    bool still = false,
    bool announces = true,
    Widget? emptyState,
    Widget? attribution,
    TextDirection direction = TextDirection.ltr,
  }) => themed(
    direction: direction,
    Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(disableAnimations: still, supportsAnnounce: announces),
        child: RefractionGifPicker(
          results: results ?? _gifs(9),
          status: status,
          tab: tab,
          tabs: tabs,
          onTabChanged: onTabChanged,
          onSelected: onSelected ?? (_) {},
          onSearch: (query, tab) => searches.add('$query/${tab.name}'),
          onRetry: onRetry,
          onLoadMore: onLoadMore,
          hasMore: hasMore,
          emptyState: emptyState,
          attribution: attribution,
        ),
      ),
    ),
  );

  List<String> said(WidgetTester tester) => [
    for (final a in tester.takeAnnouncements()) a.message,
  ];

  Finder gif(String name) => find.bySemanticsLabel(name);

  testWidgets('it searches when the reader stops typing', (tester) async {
    await tester.pumpWidget(picker());
    await tester.enterText(find.byType(TextField), 'c');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.enterText(find.byType(TextField), ' cat   dance ');
    await tester.pump(const Duration(milliseconds: 299));
    expect(searches, isEmpty);
    await tester.pump(const Duration(milliseconds: 1));
    expect(searches, ['cat dance/popular']);

    // The same words are not asked for again.
    await tester.enterText(find.byType(TextField), 'cat dance');
    await tester.pump(const Duration(seconds: 1));
    expect(searches, hasLength(1));

    // Enter does not wait.
    await tester.enterText(find.byType(TextField), 'dog');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    expect(searches.last, 'dog/popular');
    await tester.pump(const Duration(seconds: 1));
    expect(searches, hasLength(2));
  });

  testWidgets('another tab searches at once', (tester) async {
    final tabs = <RefractionGifTab>[];
    await tester.pumpWidget(picker(onTabChanged: tabs.add));
    await tester.tap(find.text('Recent'));
    await tester.pump();
    expect(searches, ['/recent']);
    await tester.tap(find.text('Recent'));
    await tester.pump();
    expect(tabs, [RefractionGifTab.recent]);

    // Its owner can hold the tab.
    await tester.pumpWidget(
      picker(tab: RefractionGifTab.popular, onTabChanged: tabs.add),
    );
    await tester.tap(find.text('Yours'));
    await tester.pump();
    expect(tabs.last, RefractionGifTab.yours);
    final control = tester.widget<RefractionSegmentedControl<RefractionGifTab>>(
      find.byType(RefractionSegmentedControl<RefractionGifTab>),
    );
    expect(control.value, RefractionGifTab.popular);
    // A screen reader hears tabs, as on the web, not a choice of radios.
    expect(control.tabs, isTrue);
  });

  testWidgets('one tab needs no tabs', (tester) async {
    await tester.pumpWidget(picker(tabs: [RefractionGifTab.recent]));
    expect(find.text('Recent'), findsNothing);
  });

  testWidgets('it starts with the tab it is told', (tester) async {
    Widget at(RefractionGifTab? initial, {RefractionGifTab? tab}) => themed(
      RefractionGifPicker(
        key: UniqueKey(),
        results: const [],
        onSelected: (_) {},
        initialTab: initial,
        tab: tab,
        tabs: const [RefractionGifTab.recent, RefractionGifTab.yours],
      ),
    );
    final recent = find.text('GIFs you send will appear here.');
    final yours = find.text('GIFs you add will appear here.');
    await tester.pumpWidget(at(null));
    expect(recent, findsOneWidget);
    await tester.pumpWidget(at(RefractionGifTab.yours));
    expect(yours, findsOneWidget);
    // One that is not there.
    await tester.pumpWidget(at(null, tab: RefractionGifTab.popular));
    expect(recent, findsOneWidget);
    // The tabs share the width of the picker.
    expect(
      tester.getSize(find.byType(RefractionSegmentedControl<RefractionGifTab>)),
      Size(tester.getSize(find.byType(RefractionInput)).width, 40),
    );
  });

  testWidgets('its style says how high the results are', (tester) async {
    Future<double> height({
      List<RefractionGifItem>? results,
      RefractionGifPickerStyle? style,
      double? old,
    }) async {
      await tester.pumpWidget(
        themed(
          RefractionGifPicker(
            results: results ?? _gifs(30),
            onSelected: (_) {},
            style: style,
            // ignore: deprecated_member_use_from_same_package
            maxResultsHeight: old,
          ),
        ),
      );
      return tester.getSize(find.bySemanticsLabel('GIF results')).height;
    }

    expect(await height(), 320);
    expect(await height(results: const []), 160);
    const style = RefractionGifPickerStyle(maxHeight: 240, minHeight: 100);
    expect(await height(style: style), 240);
    expect(await height(results: const [], style: style), 100);
    expect(await height(old: 200, style: style), 200);
  });

  testWidgets('a press chooses a GIF, each shown once', (tester) async {
    final chosen = <String>[];
    await tester.pumpWidget(
      picker(
        results: [..._gifs(2), ..._gifs(2)],
        onSelected: (item) => chosen.add(item.id),
      ),
    );
    expect(find.byType(Image), findsNWidgets(2));
    await tester.tap(gif('gif 1'));
    expect(chosen, ['1']);
    expect(
      tester.getSemantics(gif('gif 1')),
      isSemantics(isButton: true, isImage: true, label: 'gif 1'),
    );
    await hover(tester, gif('gif 0'));
  });

  testWidgets('a GIF says its name and its badge', (tester) async {
    await tester.pumpWidget(
      picker(
        results: [
          RefractionGifItem(
            id: 'a',
            preview: _still,
            width: 1,
            height: 1,
            alt: ' ',
            title: 'Cat',
            badge: 'In review',
          ),
          RefractionGifItem(id: 'b', preview: _still, width: 0, height: 0),
          RefractionGifItem(id: 'c', preview: _still, width: 900, height: 9),
        ],
      ),
    );
    expect(gif('Cat (In review)'), findsOneWidget);
    expect(find.text('In review'), findsOneWidget);
    expect(gif('GIF'), findsNWidgets(2));
    // One without a size is square, and a very wide one can still be pressed.
    final square = tester.getSize(gif('GIF').first);
    expect(square.width, square.height);
    expect(tester.getSize(gif('GIF').last).height, 44);
  });

  testWidgets('a reader who wants less motion sees a still picture', (
    tester,
  ) async {
    ImageProvider shown() =>
        tester.widget<Image>(find.byType(Image).first).image;
    await tester.pumpWidget(picker());
    expect(shown(), _moving);
    await tester.pumpWidget(picker(still: true));
    expect(shown(), _still);
  });

  testWidgets('no one sees it move where the app says so', (tester) async {
    for (final (still, picture) in [(true, _still), (false, _moving)]) {
      await tester.pumpWidget(
        themed(
          RefractionGifPicker(
            results: _gifs(1),
            onSelected: (_) {},
            reducedMotion: still,
          ),
        ),
      );
      expect(tester.widget<Image>(find.byType(Image)).image, picture);
    }
  });

  testWidgets('the title of a GIF is its tooltip', (tester) async {
    await tester.pumpWidget(
      picker(
        results: [
          RefractionGifItem(
            id: 'cat',
            preview: _still,
            width: 100,
            height: 100,
            alt: 'A cat that dances',
            title: 'Dancing cat',
          ),
        ],
      ),
    );
    expect(find.text('Dancing cat'), findsNothing);
    await hover(tester, gif('A cat that dances'));
    await tester.pumpAndSettle();
    expect(find.text('Dancing cat'), findsOneWidget);
  });

  testWidgets('a picture that is broken leaves an icon', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(
        picker(
          results: [
            RefractionGifItem(
              id: 'a',
              preview: MemoryImage(Uint8List.fromList([1, 2, 3])),
              width: 1,
              height: 1,
            ),
          ],
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();
    expect(findLineIcon(RefractionIcons.brokenPicture), findsOneWidget);
  });

  testWidgets('it shows what the loading does, and says it', (tester) async {
    await tester.pumpWidget(
      picker(results: [], status: RefractionGifStatus.loading, still: true),
    );
    expect(find.byType(RefractionSkeleton), findsNWidgets(6));
    final skeleton = tester.widget<RefractionSkeleton>(
      find.byType(RefractionSkeleton).first,
    );
    expect(
      skeleton.color,
      isNotNull,
      reason: 'a dark theme may give a card the muted colour',
    );

    var retried = 0;
    await tester.pumpWidget(
      picker(
        results: [],
        status: RefractionGifStatus.error,
        onRetry: () => retried++,
      ),
    );
    expect(find.text('GIFs could not be loaded.'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    expect(retried, 1);

    await tester.pumpWidget(picker(results: _gifs(1)));
    await tester.pumpWidget(
      picker(results: _gifs(2), status: RefractionGifStatus.loading),
    );
    expect(find.text('Loading more GIFs…'), findsOneWidget);
    await tester.pumpWidget(
      picker(results: _gifs(2), status: RefractionGifStatus.error),
    );
    expect(find.text('GIFs could not be loaded.'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    await tester.pumpWidget(
      picker(
        results: _gifs(2),
        status: RefractionGifStatus.error,
        onRetry: () => retried++,
      ),
    );
    await tester.tap(find.text('Try again'));
    expect(retried, 2);

    expect(said(tester), [
      'GIFs could not be loaded.',
      '1 GIF',
      '2 GIFs. Loading more GIFs…',
      '2 GIFs. GIFs could not be loaded.',
    ]);
  });

  testWidgets('the results are a live region where nothing can be announced', (
    tester,
  ) async {
    await tester.pumpWidget(picker(announces: false));
    expect(
      tester.getSemantics(find.bySemanticsLabel('GIF results')),
      isSemantics(isLiveRegion: true, value: '9 GIFs'),
    );
  });

  testWidgets('it says why there is nothing', (tester) async {
    await tester.pumpWidget(picker(results: []));
    expect(find.text('No GIFs to show right now.'), findsOneWidget);
    await tester.tap(find.text('Recent'));
    await tester.pump();
    expect(find.text('GIFs you send will appear here.'), findsOneWidget);
    await tester.tap(find.text('Yours'));
    await tester.pump();
    expect(find.text('GIFs you add will appear here.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpWidget(picker(results: const []));
    expect(find.text('No GIFs match “zzz”.'), findsOneWidget);
    await tester.pumpWidget(
      picker(results: [], emptyState: const Text('Nothing')),
    );
    expect(find.text('Nothing'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('it asks for more', (tester) async {
    var asked = 0;
    Widget more(RefractionGifStatus status) => picker(
      results: _gifs(3),
      status: status,
      hasMore: true,
      onLoadMore: () => asked++,
      attribution: const Text('Powered by GIFs'),
    );
    await tester.pumpWidget(more(RefractionGifStatus.ready));
    expect(find.text('Powered by GIFs'), findsOneWidget);
    await tester.tap(find.text('Load more'));
    expect(asked, 1);
    // Not twice.
    await tester.pumpWidget(more(RefractionGifStatus.loading));
    await tester.tap(find.text('Load more'), warnIfMissed: false);
    expect(asked, 1);
    // The words stand over the button.
    expect(
      tester.getBottomLeft(find.text('Loading more GIFs…')).dy,
      lessThanOrEqualTo(tester.getTopLeft(find.text('Load more')).dy),
    );
  });

  testWidgets('the arrow keys move in the grid, however long it is', (
    tester,
  ) async {
    final chosen = <String>[];
    await tester.pumpWidget(
      picker(
        results: _gifs(100),
        onSelected: (item) => chosen.add(item.id),
        hasMore: true,
        onLoadMore: () {},
      ),
    );
    Future<void> press(LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }

    Future<String> choose() async {
      await press(LogicalKeyboardKey.enter);
      return chosen.last;
    }

    Focus.of(
      tester.element(
        find.descendant(of: gif('gif 0'), matching: find.byType(Container)),
      ),
    ).requestFocus();
    await tester.pump();
    expect(await choose(), '0');
    for (var i = 0; i < 5; i++) {
      await press(LogicalKeyboardKey.arrowDown);
    }
    expect(await choose(), '15');
    await press(LogicalKeyboardKey.arrowRight);
    expect(await choose(), '16');

    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await press(LogicalKeyboardKey.end);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    expect(await choose(), '99');
    final panel = tester.getRect(find.byType(CustomScrollView));
    expect(panel.contains(tester.getCenter(gif('gif 99'))), isTrue);

    // Tab goes on to the button under the GIFs, and an arrow comes back.
    await press(LogicalKeyboardKey.tab);
    final before = chosen.length;
    await press(LogicalKeyboardKey.enter);
    expect(chosen, hasLength(before), reason: 'the focus is on the button');
    await press(LogicalKeyboardKey.arrowUp);
    expect(int.parse(await choose()), greaterThan(90));

    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await press(LogicalKeyboardKey.home);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    expect(await choose(), '0');
  });

  for (final direction in TextDirection.values) {
    testWidgets('each column is a stack without holes, ${direction.name}', (
      tester,
    ) async {
      await tester.pumpWidget(
        picker(
          direction: direction,
          results: [
            for (final (i, height) in [50.0, 100.0, 200.0, 100.0].indexed)
              RefractionGifItem(
                id: '$i',
                preview: _still,
                width: 100,
                height: height,
                alt: 'gif $i',
              ),
          ],
        ),
      );
      final places = [
        for (var i = 0; i < 4; i++) tester.getRect(gif('gif $i')),
      ];
      expect(places[1].height, closeTo(places[1].width, 0.01));
      expect(places[2].height, closeTo(places[2].width * 2, 0.01));
      // The fourth stands under the first, not under the highest of its row.
      expect(places[3].left, places[0].left);
      expect(places[3].top - places[0].bottom, closeTo(4, 0.01));
      expect(places[0].left < places[1].left, direction == TextDirection.ltr);
    });
  }

  expectReadableInEveryTheme('a GIF picker in each state', () {
    Widget state(
      RefractionGifStatus status, {
      List<RefractionGifItem> results = const [],
    }) => RefractionGifPicker(
      size: RefractionGifPickerSize.sm,
      status: status,
      results: results,
      onSelected: (_) {},
      onRetry: () {},
      onLoadMore: () {},
      hasMore: status == RefractionGifStatus.ready,
      attribution: const Text('Powered by GIFs'),
    );
    final some = [
      for (final gif in _gifs(4))
        RefractionGifItem(
          id: gif.id,
          preview: _still,
          width: 200,
          height: 100,
          badge: 'In review',
        ),
    ];
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        state(RefractionGifStatus.ready),
        state(RefractionGifStatus.ready, results: some),
        state(RefractionGifStatus.error),
        state(RefractionGifStatus.error, results: some),
        state(RefractionGifStatus.loading),
      ],
    );
  }, size: const Size(1040, 900));

  testWidgets('its style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const themeColor = Color(0xFF445566);
    Future<(Color?, int, Color?)> drawn(
      List<RefractionComponentStyle<dynamic>> styles, [
      RefractionGifPickerStyle? style,
    ]) async {
      await tester.pumpWidget(
        themed(
          theme: RefractionThemeData.light().copyWith(componentStyles: styles),
          RefractionGifPicker(
            key: UniqueKey(),
            results: _gifs(2),
            onSelected: (_) {},
            style: style,
          ),
        ),
      );
      final surface = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(RefractionGifPicker),
              matching: find.byType(Container),
            )
            .first,
      );
      return (
        (surface.decoration! as BoxDecoration).color,
        (tester.getRect(gif('gif 1')).left - tester.getRect(gif('gif 0')).right)
            .round(),
        IconTheme.of(
          tester.element(findLineIcon(RefractionIcons.pickerSearch)),
        ).color,
      );
    }

    final colors = RefractionThemeData.light().colors;
    expect(await drawn([]), (colors.popover, 4, colors.mutedForeground));

    // The styles of menus and fields reach it as well.
    const styles = <RefractionComponentStyle<dynamic>>[
      RefractionMenuStyle(background: themeColor),
      RefractionInputStyle(iconColor: themeColor),
      RefractionGifPickerStyle(itemGap: 10),
    ];
    expect(await drawn(styles), (themeColor, 10, themeColor));

    expect(
      await drawn(
        styles,
        const RefractionGifPickerStyle(
          menu: RefractionMenuStyle(background: own),
          search: RefractionInputStyle(iconColor: own),
        ),
      ),
      (own, 10, own),
    );
  });

  testWidgets('typing is followed by the message, and cleared by Escape', (
    tester,
  ) async {
    final asked = <String>[];
    await tester.pumpWidget(
      themed(
        RefractionGifPicker(
          results: const [],
          onSelected: (_) {},
          onSearch: (query, _) => asked.add(query),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Clear search'), findsNothing);
    await tester.enterText(find.byType(TextField), 'cat');
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.textContaining('cat”'), findsOneWidget);
    expect(find.bySemanticsLabel('Clear search'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.textContaining('cat'), findsNothing);
    expect(asked, ['cat', '']);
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
            child: RefractionGifPicker(results: const [], onSelected: (_) {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
