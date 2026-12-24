import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui_media/refraction_ui_media.dart';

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
          tileBuilder: (context, p, region, tile) =>
              tile.copyWith(menu: Text('menu ${p.id}')),
        ),
      ),
    );

    expect(find.text('video'), findsOneWidget);
    expect(find.text('menu 1'), findsOneWidget);
    expect(regions['1'], RefractionVideoGridRegion.spotlight);
    expect(regions['2'], RefractionVideoGridRegion.filmstrip);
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
    expect(find.byIcon(Icons.back_hand_outlined), findsOneWidget);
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
}
