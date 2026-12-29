import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui_media/refraction_ui_media.dart';

import 'on_picture.dart';

import 'line_icon_find.dart';

const names = [
  'Ada Lovelace',
  'Alan Turing',
  'Grace Hopper',
  'Edsger Dijkstra',
  'Barbara Liskov',
  'Donald Knuth',
];

List<RefractionVideoStageParticipant> people(
  int count, {
  int? sharing,
  int? speaking,
}) => [
  for (var i = 0; i < count; i++)
    RefractionVideoStageParticipant(
      id: '$i',
      name: names[i],
      local: i == 0,
      speaking: i == speaking,
      screenShare: i == sharing,
    ),
];

/// Where each tile was last placed.
final regions = <String, RefractionVideoStageRegion>{};

Widget app(
  Widget stage, {
  Size size = const Size(760, 500),
  TextDirection direction = TextDirection.ltr,
  bool stillness = false,
  double textScale = 1,
}) => MaterialApp(
  home: RefractionTheme(
    data: RefractionThemeData.minimalLight(),
    child: MediaQuery(
      data: MediaQueryData(
        disableAnimations: stillness,
        textScaler: TextScaler.linear(textScale),
      ),
      child: Directionality(
        textDirection: direction,
        child: Scaffold(
          body: Center(
            child: SizedBox.fromSize(size: size, child: stage),
          ),
        ),
      ),
    ),
  ),
);

Widget? media(
  BuildContext context,
  RefractionVideoStageParticipant p,
  RefractionVideoStageRegion region,
) {
  regions[p.id] = region;
  return null;
}

RefractionVideoStage stage(
  List<RefractionVideoStageParticipant> participants, {
  RefractionVideoStageController? controller,
  RefractionVideoStageLayout layout = RefractionVideoStageLayout.auto,
  bool follow = false,
}) => RefractionVideoStage(
  participants: participants,
  controller: controller,
  layout: layout,
  autoSpotlightSpeaker: follow,
  renderMedia: media,
);

Rect tile(WidgetTester tester, String name) => tester.getRect(
  find.ancestor(
    of: find.text(name),
    matching: find.byType(RefractionVideoTile),
  ),
);

Future<void> press(WidgetTester tester, String label) async {
  await tester.tap(find.byTooltip(label));
  await tester.pumpAndSettle();
}

Future<void> escape(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.escape);
  await tester.pumpAndSettle();
}

void main() {
  setUp(regions.clear);

  testWidgets('fills the stage with up to four tiles', (tester) async {
    await tester.pumpWidget(app(stage(people(1))));
    expect(tile(tester, names[0]).size, const Size(760, 500));

    await tester.pumpWidget(app(stage(people(2))));
    expect(tile(tester, names[1]).size, const Size(376, 500));

    await tester.pumpWidget(app(stage(people(2)), size: const Size(400, 500)));
    expect(tile(tester, names[1]).size, const Size(400, 246));

    await tester.pumpWidget(app(stage(people(3))));
    expect(tile(tester, names[2]).size, const Size(376, 246));
    expect(find.byTooltip('More participants'), findsNothing);
  });

  testWidgets('pages a large grid across, and scrolls it a page at a time', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app(stage(people(6))));

    expect(tile(tester, names[0]).width, 376);
    expect(find.text(names[4]), findsNothing);
    expect(find.bySemanticsLabel('Scroll participants'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Previous participants')),
      isSemantics(hasEnabledState: true, isEnabled: false),
    );

    await press(tester, 'More participants');
    expect(find.text(names[4]), findsOneWidget);
    await press(tester, 'Previous participants');
    expect(find.text(names[0]), findsOneWidget);
    handle.dispose();
  });

  testWidgets('moves the thumb along its track, mirrored right-to-left', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(app(const SizedBox()));
      await tester.pumpWidget(app(stage(people(6)), direction: direction));
      final line = tester.getRect(
        find
            .ancestor(
              of: find.byType(FractionallySizedBox),
              matching: find.byType(ColoredBox),
            )
            .first,
      );
      final box = tester.getRect(
        find
            .descendant(
              of: find.byType(FractionallySizedBox),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect(box.width, lessThan(line.width));
      if (direction == TextDirection.ltr) {
        expect(box.left, line.left);
      } else {
        expect(box.right, line.right);
      }
    }
  });

  testWidgets('pages down a portrait stage, without motion when asked', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(stage(people(6)), size: const Size(400, 500), stillness: true),
    );
    expect(tile(tester, names[0]).height, 246);

    await tester.tap(find.byTooltip('More participants'));
    await tester.pump();
    expect(find.text(names[4]), findsOneWidget);
  });

  testWidgets('pages one row where two would be too short', (tester) async {
    await tester.pumpWidget(app(stage(people(5)), size: const Size(760, 300)));
    expect(tile(tester, names[0]).height, greaterThan(200));
  });

  testWidgets('comes to rest on a tile after a drag', (tester) async {
    await tester.pumpWidget(app(stage(people(6))));
    final start = tile(tester, names[2]).left;

    await tester.fling(find.byType(GridView), const Offset(-200, 0), 600);
    await tester.pumpAndSettle();

    expect(tile(tester, names[2]).left, closeTo(start - 376 - 8, 1));

    // Past the end it springs back.
    await tester.fling(find.byType(GridView), const Offset(-900, 0), 4000);
    await tester.pumpAndSettle();
    expect(tile(tester, names[5]).right, closeTo(start + 760 - 376 - 8, 9));
  });

  testWidgets('springs back from past the end where the platform bounces', (
    tester,
  ) async {
    await tester.pumpWidget(app(stage(people(6))));
    final start = tile(tester, names[0]).left;

    await tester.drag(find.byType(GridView), const Offset(200, 0));
    await tester.pumpAndSettle();

    expect(tile(tester, names[0]).left, closeTo(start, 1));
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('pins from the tile options, with the others at the side', (
    tester,
  ) async {
    final controller = RefractionVideoStageController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(app(stage(people(3), controller: controller)));

    await press(tester, 'Options for Alan Turing');
    await press(tester, 'Spotlight Alan Turing');

    expect(controller.pinnedId, '1');
    expect(regions['1'], RefractionVideoStageRegion.stage);
    expect(regions['2'], RefractionVideoStageRegion.rail);
    expect(tile(tester, names[1]).width, 760 - 192 - 8);
    expect(tile(tester, names[2]).size, const Size(192, 108));

    await press(tester, 'Options for Alan Turing');
    await press(tester, 'Unpin Alan Turing');
    expect(controller.pinnedId, isNull);
    expect(regions['1'], RefractionVideoStageRegion.grid);
  });

  testWidgets('keeps the rail below a narrow stage and scrolls it', (
    tester,
  ) async {
    final controller = RefractionVideoStageController(pinnedId: '0');
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      app(stage(people(6), controller: controller), size: const Size(360, 500)),
    );

    expect(tile(tester, names[1]).top, greaterThan(tile(tester, names[0]).top));
    expect(tile(tester, names[1]).height, 80);
    await press(tester, 'More participants');
    expect(find.text(names[5]), findsOneWidget);
  });

  testWidgets('scrolls a tall rail beside the stage', (tester) async {
    final controller = RefractionVideoStageController(pinnedId: '0');
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      app(stage(people(6), controller: controller), size: const Size(760, 400)),
    );

    expect(tile(tester, names[1]).left, greaterThan(500));
    await press(tester, 'More participants');
    expect(find.text(names[5]), findsOneWidget);
  });

  testWidgets('keeps a grid as a grid, with nothing to pin', (tester) async {
    await tester.pumpWidget(
      app(
        stage(people(3, sharing: 2), layout: RefractionVideoStageLayout.grid),
      ),
    );

    expect(regions.values, everyElement(RefractionVideoStageRegion.grid));
    await press(tester, 'Options for Ada Lovelace');
    expect(find.byTooltip('Spotlight Ada Lovelace'), findsNothing);
    await press(tester, 'Maximize Ada Lovelace');
    expect(regions['0'], RefractionVideoStageRegion.zoom);
    // Only the covered tile still has its button.
    expect(find.byTooltip('Options for Ada Lovelace'), findsOneWidget);
  });

  testWidgets('always has one on the stage in the spotlight layout', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(stage(people(3), layout: RefractionVideoStageLayout.spotlight)),
    );
    expect(regions['1'], RefractionVideoStageRegion.stage);
  });

  testWidgets('follows the speaker when asked', (tester) async {
    await tester.pumpWidget(app(stage(people(3), follow: true)));
    expect(regions['2'], RefractionVideoStageRegion.grid);

    await tester.pumpWidget(app(stage(people(3, speaking: 2), follow: true)));
    expect(regions['2'], RefractionVideoStageRegion.stage);

    // The stage holds the last speaker through a silence.
    await tester.pumpWidget(app(stage(people(3), follow: true)));
    expect(regions['2'], RefractionVideoStageRegion.stage);
  });

  testWidgets('pins a screen share that starts, and forgets who left', (
    tester,
  ) async {
    final controller = RefractionVideoStageController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(app(stage(people(3), controller: controller)));
    await tester.pumpWidget(
      app(stage(people(3, sharing: 2), controller: controller)),
    );
    await tester.pumpAndSettle();
    expect(controller.pinnedId, '2');
    expect(find.text('Grace Hopper (Presenting)'), findsOneWidget);

    controller.zoomedId = '2';
    await tester.pumpAndSettle();
    await tester.pumpWidget(app(stage(people(2), controller: controller)));
    await tester.pumpAndSettle();
    expect(controller.pinnedId, isNull);
    expect(controller.zoomedId, isNull);
  });

  testWidgets('does not pin a share that was live on arrival', (tester) async {
    final controller = RefractionVideoStageController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      app(stage(people(3, sharing: 2), controller: controller)),
    );
    await tester.pumpAndSettle();

    expect(controller.pinnedId, isNull);
    expect(regions['2'], RefractionVideoStageRegion.stage);
  });

  testWidgets('takes a new controller and drops options of who left', (
    tester,
  ) async {
    await tester.pumpWidget(app(stage(people(3))));
    await press(tester, 'Options for Grace Hopper');

    final controller = RefractionVideoStageController(pinnedId: '1');
    addTearDown(controller.dispose);
    await tester.pumpWidget(app(stage(people(2), controller: controller)));
    await tester.pumpAndSettle();

    expect(regions['1'], RefractionVideoStageRegion.stage);
    expect(find.byTooltip('Spotlight Grace Hopper'), findsNothing);
  });

  testWidgets('Escape closes the options, then leaves the maximized tile', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final controller = RefractionVideoStageController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(app(stage(people(3), controller: controller)));

    await press(tester, 'Options for Alan Turing');
    await press(tester, 'Maximize Alan Turing');
    expect(controller.zoomedId, '1');
    expect(find.semantics.byLabel(RegExp('Grace Hopper')), findsNothing);
    // The way out has the focus, and the covered tiles cannot take it.
    expect(
      tester.getSemantics(find.text('Minimize')),
      isSemantics(isButton: true, isFocused: true),
    );

    // The maximized tile is painted over the covered one.
    await tester.tap(find.byTooltip('Options for Alan Turing').last);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Spotlight Alan Turing'), findsOneWidget);
    expect(find.byTooltip('Maximize Alan Turing'), findsNothing);
    await escape(tester);
    expect(find.byTooltip('Spotlight Alan Turing'), findsNothing);
    expect(controller.zoomedId, '1');

    // The button that has the focus shows its tooltip, which closes first.
    await escape(tester);
    await escape(tester);
    expect(controller.zoomedId, isNull);
    expect(
      FocusManager.instance.primaryFocus!.context!
          .findAncestorWidgetOfExactType<RefractionIconButton>()!
          .label,
      'Options for Alan Turing',
    );

    // Nothing left to close: the key goes on to the app.
    await escape(tester);
    handle.dispose();
  });

  testWidgets('minimizes with the button', (tester) async {
    final controller = RefractionVideoStageController(zoomedId: '1');
    addTearDown(controller.dispose);
    await tester.pumpWidget(app(stage(people(3), controller: controller)));

    await tester.tap(find.text('Minimize'));
    await tester.pumpAndSettle();
    expect(controller.zoomedId, isNull);
  });

  testWidgets('works by keyboard', (tester) async {
    await tester.pumpWidget(app(stage(people(2))));
    Future<void> key(LogicalKeyboardKey k) async {
      await tester.sendKeyEvent(k);
      await tester.pumpAndSettle();
    }

    await key(LogicalKeyboardKey.tab);
    await key(LogicalKeyboardKey.enter);
    await key(LogicalKeyboardKey.tab);
    await key(LogicalKeyboardKey.enter);

    expect(regions['0'], RefractionVideoStageRegion.stage);
  });

  testWidgets('closes the options on a press outside them', (tester) async {
    await tester.pumpWidget(app(stage(people(2))));
    await press(tester, 'Options for Ada Lovelace');

    await tester.tapAt(tester.getCenter(find.byType(RefractionVideoStage)));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Spotlight Ada Lovelace'), findsNothing);
  });

  testWidgets('takes actions and tiles from the app, and other words', (
    tester,
  ) async {
    var muted = 0;
    await tester.pumpWidget(
      app(
        RefractionVideoStage(
          participants: people(1),
          labels: RefractionVideoStageLabels(
            tileOptions: (name) => 'More about $name',
          ),
          renderTileActions: (context, p, region, close) => [
            RefractionIconButton(
              icon: const Icon(Icons.mic_off),
              label: 'Mute ${p.name}',
              onPressed: () {
                muted++;
                close();
              },
            ),
          ],
          renderTile: (context, p, region, tile) =>
              tile.copyWith(reaction: const Text('wave')),
        ),
      ),
    );

    expect(find.text('wave'), findsOneWidget);
    await press(tester, 'More about Ada Lovelace');
    await press(tester, 'Mute Ada Lovelace');
    expect(muted, 1);
    expect(find.byTooltip('Mute Ada Lovelace'), findsNothing);
  });

  testWidgets('still takes the first names of its builders', (tester) async {
    final old = RefractionVideoStage(
      participants: people(1),
      // ignore: deprecated_member_use_from_same_package
      actionsBuilder: (context, p, region, close) => [const Text('act')],
      // ignore: deprecated_member_use_from_same_package
      tileBuilder: (context, p, region, tile) =>
          tile.copyWith(reaction: const Text('wave')),
    );
    // ignore: deprecated_member_use_from_same_package
    expect(old.actionsBuilder, same(old.renderTileActions));
    // ignore: deprecated_member_use_from_same_package
    expect(old.tileBuilder, same(old.renderTile));

    await tester.pumpWidget(app(old));
    expect(find.text('wave'), findsOneWidget);
    await press(tester, 'Options for Ada Lovelace');
    expect(find.text('act'), findsOneWidget);
  });

  testWidgets('fills the options button while its options are open', (
    tester,
  ) async {
    final colors = RefractionThemeData.minimalLight().colors;
    await tester.pumpWidget(app(stage(people(2))));
    final dots = find.descendant(
      of: find.byTooltip('Options for Ada Lovelace'),
      matching: findLineIcon(RefractionIcons.moreTile),
    );
    expect(fillAround(tester, dots), isNot(colors.accent));

    await press(tester, 'Options for Ada Lovelace');
    // The dots are a cross now.
    final cross = find.descendant(
      of: find.byTooltip('Options for Ada Lovelace'),
      matching: findLineIcon(RefractionIcons.close),
    );
    expect(fillAround(tester, cross), colors.accent);
  });

  testWidgets('a page ends at the start of a tile', (tester) async {
    await tester.pumpWidget(app(stage(people(6))));
    final start = tile(tester, names[0]).left;

    await press(tester, 'More participants');
    // The last tile is the third across, so the last page ends with it.
    expect(tile(tester, names[5]).right, closeTo(start + 760, 1));

    await tester.pumpWidget(app(const SizedBox()));
    final controller = RefractionVideoStageController(pinnedId: '0');
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      app(stage(people(6), controller: controller), size: const Size(760, 300)),
    );
    final top = tile(tester, names[1]).top;
    await press(tester, 'More participants');
    expect(tile(tester, names[3]).top, closeTo(top, 1));
  });

  testWidgets('mirrors right-to-left and fits large text when small', (
    tester,
  ) async {
    final controller = RefractionVideoStageController(pinnedId: '0');
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      app(
        stage(people(4), controller: controller),
        direction: TextDirection.rtl,
        textScale: 2,
      ),
    );
    expect(tile(tester, names[1]).left, lessThan(tile(tester, names[0]).left));

    await press(tester, 'Options for Alan Turing');
    // The actions open towards the start, which is on the right here.
    expect(
      tester.getCenter(find.byTooltip('Spotlight Alan Turing')).dx,
      greaterThan(
        tester.getCenter(find.byTooltip('Options for Alan Turing')).dx,
      ),
    );
    await tester.pumpWidget(
      app(
        stage(people(4), controller: controller),
        direction: TextDirection.rtl,
        size: const Size(240, 320),
        textScale: 3,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  expectReadableOnAnyPicture(
    'what lies on a maximized tile',
    () => stage(
      people(3),
      controller: RefractionVideoStageController(zoomedId: '1'),
    ),
    () => [
      find.text('Minimize'),
      findLineIcon(RefractionIcons.minimize),
      findLineIcon(RefractionIcons.moreTile).last,
    ],
  );

  expectReadableInEveryTheme(
    'a stage as a grid, with a rail and maximized',
    () => Column(
      children: [
        for (final controller in [
          RefractionVideoStageController(),
          RefractionVideoStageController(pinnedId: '1'),
          RefractionVideoStageController(zoomedId: '1'),
        ])
          SizedBox(
            height: 380,
            child: stage(people(6), controller: controller),
          ),
      ],
    ),
    size: const Size(900, 1140),
  );

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    final light = RefractionThemeData.minimalLight();
    final themed = light.copyWith(
      componentStyles: [
        RefractionVideoStageStyle(
          gap: 20,
          railWidth: 160,
          minimizeButton: const RefractionButtonStyle(height: 50),
          tile: RefractionVideoTileStyle(nameBackground: light.colors.primary),
        ),
      ],
    );
    Future<void> pump(
      RefractionThemeData data, {
      RefractionVideoStageStyle? style,
      String? zoomed,
    }) async {
      final controller = RefractionVideoStageController(
        pinnedId: '0',
        zoomedId: zoomed,
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: data,
            child: Scaffold(
              body: RefractionVideoStage(
                participants: people(2),
                controller: controller,
                style: style,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    double gap() => tile(tester, names[1]).left - tile(tester, names[0]).right;
    double minimize() => tester.getSize(find.byType(RefractionButton)).height;

    await pump(light);
    expect(gap(), 8);
    expect(tile(tester, names[1]).width, 192);
    await pump(light, zoomed: '0');
    expect(minimize(), 36);

    await pump(themed);
    expect(gap(), 20);
    expect(tile(tester, names[1]).width, 160);
    expect(fillAround(tester, find.text(names[1])), light.colors.primary);
    await pump(themed, zoomed: '0');
    expect(minimize(), 50);

    const own = RefractionVideoStageStyle(
      gap: 2,
      minimizeButton: RefractionButtonStyle(height: 60),
    );
    await pump(themed, style: own);
    expect(gap(), 2);
    expect(tile(tester, names[1]).width, 160);
    await pump(themed, style: own, zoomed: '0');
    expect(minimize(), 60);
  });

  testWidgets('keeps a tile as it is when the layout changes', (tester) async {
    final controller = RefractionVideoStageController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(app(stage(people(3), controller: controller)));
    final before = tester.element(
      find
          .ancestor(
            of: find.text(names[1]),
            matching: find.byType(RefractionVideoTile),
          )
          .first,
    );
    await tester.pumpWidget(
      app(
        stage(
          people(3),
          controller: controller,
          layout: RefractionVideoStageLayout.spotlight,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final after = tester.element(
      find
          .ancestor(
            of: find.text(names[1]),
            matching: find.byType(RefractionVideoTile),
          )
          .first,
    );
    expect(after, same(before));
  });

  testWidgets('tells the app when the viewer pins and unpins', (tester) async {
    final pins = <String?>[];
    await tester.pumpWidget(
      app(
        RefractionVideoStage(
          participants: people(3),
          onPinnedIdChange: pins.add,
          renderMedia: media,
        ),
      ),
    );
    await tester.tap(findLineIcon(RefractionIcons.moreTile).at(1));
    await tester.pumpAndSettle();
    await tester.tap(findLineIcon(RefractionIcons.videoPin));
    await tester.pumpAndSettle();
    expect(pins, ['1']);
  });

  testWidgets('leaves the maximized view on Escape with nothing focused', (
    tester,
  ) async {
    final controller = RefractionVideoStageController(zoomedId: '0');
    addTearDown(controller.dispose);
    await tester.pumpWidget(app(stage(people(2), controller: controller)));
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(controller.zoomedId, isNull);
  });
}
