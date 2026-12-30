import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui_media/refraction_ui_media.dart';

import 'on_picture.dart';

import 'line_icon_find.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(body: child),
      ),
    );
  }

  final List<RefractionVideoTileData> demoParticipants = [
    const RefractionVideoTileData(id: '1', name: 'Alice Smith'),
    const RefractionVideoTileData(id: '2', name: 'Bob Johnson'),
    const RefractionVideoTileData(id: '3', name: 'Charlie Brown'),
  ];

  testWidgets(
    'RefractionVideoGrid renders a GridView with all participants in grid mode',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          RefractionVideoGrid(
            participants: demoParticipants,
            layout: RefractionVideoGridLayout.grid,
          ),
        ),
      );

      expect(find.byType(GridView), findsOneWidget);
      expect(find.text('Alice Smith'), findsOneWidget);
      expect(find.text('Bob Johnson'), findsOneWidget);
      expect(find.text('Charlie Brown'), findsOneWidget);
    },
  );

  testWidgets(
    'RefractionVideoGrid renders a speaker layout with a spotlight and filmstrip',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          RefractionVideoGrid(
            participants: demoParticipants,
            layout: RefractionVideoGridLayout.speaker,
            spotlightId: '2',
          ),
        ),
      );

      // Spotlight participant is Bob Johnson, Charlie Brown and Alice Smith are in the filmstrip
      expect(find.text('Bob Johnson'), findsOneWidget);
      expect(find.text('Alice Smith'), findsOneWidget);
      expect(find.text('Charlie Brown'), findsOneWidget);
      expect(find.byType(ListView), findsOneWidget); // Filmstrip
    },
  );

  testWidgets('puts the app video in each tile and lets it extend a tile', (
    tester,
  ) async {
    final regions = <String, RefractionVideoGridRegion>{};
    await tester.pumpWidget(
      buildTestApp(
        RefractionVideoGrid(
          participants: demoParticipants,
          layout: RefractionVideoGridLayout.speaker,
          renderMedia: (context, p, region) {
            regions[p.id] = region;
            return p.id == '1' ? const Text('video') : null;
          },
          renderTile: (context, p, region, tile) =>
              tile.copyWith(menu: Text('menu ${p.id}')),
        ),
      ),
    );

    expect(find.text('video'), findsOneWidget);
    expect(find.text('menu 1'), findsOneWidget);
    expect(regions['1'], RefractionVideoGridRegion.spotlight);
    expect(regions['2'], RefractionVideoGridRegion.filmstrip);
  });

  testWidgets('still takes tileBuilder, the former name of renderTile', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        RefractionVideoGrid(
          participants: demoParticipants,
          // ignore: deprecated_member_use_from_same_package
          tileBuilder: (context, p, region, tile) => Text('own ${p.id}'),
        ),
      ),
    );
    expect(find.text('own 1'), findsOneWidget);
    expect(find.byType(RefractionVideoTile), findsNothing);
  });

  testWidgets('keeps the place of the large tile while nobody is there', (
    tester,
  ) async {
    final colors = RefractionThemeData.minimalLight().colors;
    Finder place() => find.descendant(
      of: find.byType(RefractionVideoGrid),
      matching: find.byType(DecoratedBox),
    );
    Color? fill() =>
        (tester.widget<DecoratedBox>(place()).decoration as BoxDecoration)
            .color;

    await tester.pumpWidget(
      buildTestApp(
        const SizedBox(
          width: 400,
          height: 300,
          child: RefractionVideoGrid(participants: []),
        ),
      ),
    );
    expect(tester.getSize(place()), const Size(400, 300));
    expect(fill(), colors.muted);

    await tester.pumpWidget(
      buildTestApp(
        SingleChildScrollView(
          child: RefractionVideoGrid(
            participants: const [],
            style: RefractionVideoGridStyle(
              tile: RefractionVideoTileStyle(background: colors.card),
            ),
          ),
        ),
      ),
    );
    expect(tester.getSize(place()), const Size(800, 450));
    expect(fill(), colors.card);
  });

  testWidgets('passes a raised hand and a shared screen to the tile', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionVideoGrid(
          layout: RefractionVideoGridLayout.grid,
          participants: [
            RefractionVideoTileData(
              id: '1',
              name: 'Ada',
              handRaised: true,
              screenShare: true,
            ),
          ],
          tileLabels: RefractionVideoTileLabels(screenShare: 'Sharing'),
        ),
      ),
    );

    expect(find.text('Ada (Sharing)'), findsOneWidget);
    expect(findLineIcon(RefractionIcons.tileHand), findsOneWidget);
  });

  testWidgets('adds columns as the call grows', (tester) async {
    for (final (count, columns) in [(5, 3), (10, 4), (17, 5), (26, 6)]) {
      await tester.pumpWidget(
        buildTestApp(
          RefractionVideoGrid(
            participants: [
              for (var i = 0; i < count; i++)
                RefractionVideoTileData(id: '$i', name: 'Ada $i'),
            ],
          ),
        ),
      );
      final grid = tester.widget<GridView>(find.byType(GridView));
      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, columns);
    }
  });

  Rect tile(WidgetTester tester, String name) => tester.getRect(
    find.ancestor(
      of: find.text(name),
      matching: find.byType(RefractionVideoTile),
    ),
  );

  testWidgets('stands a short last row in the middle, either way round', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        buildTestApp(
          Directionality(
            textDirection: direction,
            child: RefractionVideoGrid(participants: demoParticipants),
          ),
        ),
      );
      final first = tile(tester, 'Alice Smith');
      final second = tile(tester, 'Bob Johnson');
      final last = tile(tester, 'Charlie Brown');
      expect(first.left < second.left, direction == TextDirection.ltr);
      expect(last.center.dx, closeTo(400, 0.1));
      expect(last.size, first.size);
    }
  });

  testWidgets('is as high as its tiles where nothing sets a height', (
    tester,
  ) async {
    for (final layout in const [
      RefractionVideoGridLayout.grid,
      RefractionVideoGridLayout.speaker,
    ]) {
      await tester.pumpWidget(
        buildTestApp(
          SingleChildScrollView(
            child: RefractionVideoGrid(
              participants: demoParticipants,
              layout: layout,
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    }
    // The large tile keeps the shape of a video.
    expect(tile(tester, 'Alice Smith').size, const Size(800, 450));
  });

  expectReadableInEveryTheme(
    'a video grid',
    () => Column(
      children: [
        for (final layout in RefractionVideoGridLayout.values)
          SizedBox(
            height: 400,
            child: RefractionVideoGrid(
              participants: demoParticipants,
              layout: layout,
            ),
          ),
      ],
    ),
    size: const Size(900, 1200),
  );

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    final light = RefractionThemeData.minimalLight();
    final themed = light.copyWith(
      componentStyles: [
        const RefractionVideoTileStyle(badgeSize: 20),
        RefractionVideoGridStyle(
          gap: 20,
          filmstripWidth: 160,
          tile: RefractionVideoTileStyle(nameBackground: light.colors.primary),
        ),
      ],
    );
    Future<void> pump(
      RefractionThemeData data, [
      RefractionVideoGridStyle? style,
    ]) => tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: data,
          child: Scaffold(
            body: RefractionVideoGrid(
              participants: demoParticipants,
              layout: RefractionVideoGridLayout.speaker,
              style: style,
            ),
          ),
        ),
      ),
    );
    double gap() =>
        tile(tester, 'Charlie Brown').left - tile(tester, 'Bob Johnson').right;

    await pump(light);
    expect(gap(), light.spacingSm);
    expect(tile(tester, 'Bob Johnson').size, const Size(144, 81));

    await pump(themed);
    expect(gap(), 20);
    expect(tile(tester, 'Bob Johnson').size, const Size(160, 90));
    expect(fillAround(tester, find.text('Bob Johnson')), light.colors.primary);

    await pump(
      themed,
      RefractionVideoGridStyle(
        gap: 2,
        tile: RefractionVideoTileStyle(nameBackground: light.colors.muted),
      ),
    );
    expect(gap(), 2);
    expect(tile(tester, 'Bob Johnson').size, const Size(160, 90));
    expect(fillAround(tester, find.text('Bob Johnson')), light.colors.muted);
  });

  testWidgets('starts a tile at the edge, also under a system inset', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        MediaQuery(
          data: const MediaQueryData(padding: EdgeInsets.only(top: 40)),
          child: RefractionVideoGrid(
            participants: demoParticipants,
            layout: RefractionVideoGridLayout.grid,
          ),
        ),
      ),
    );
    expect(
      tester.getTopLeft(find.byType(RefractionVideoTile).first).dy,
      tester.getTopLeft(find.byType(GridView)).dy,
    );
  });

  testWidgets('takes two entries with one id as they move', (tester) async {
    const twice = RefractionVideoTileData(id: '1', name: 'Alice Smith');
    for (final layout in [
      RefractionVideoGridLayout.grid,
      RefractionVideoGridLayout.speaker,
    ]) {
      for (final people in [
        [...demoParticipants, twice],
        [...demoParticipants.reversed, twice],
      ]) {
        await tester.pumpWidget(
          buildTestApp(
            RefractionVideoGrid(participants: people, layout: layout),
          ),
        );
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('shows a scroll bar under a filmstrip', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        RefractionVideoGrid(
          participants: demoParticipants,
          layout: RefractionVideoGridLayout.speaker,
        ),
      ),
    );
    final scrollbar = tester.widget<RawScrollbar>(
      find.ancestor(
        of: find.byType(ListView),
        matching: find.byType(RawScrollbar),
      ),
    );
    expect(scrollbar.radius, Radius.circular(scrollbar.thickness! / 2));
  });
}
