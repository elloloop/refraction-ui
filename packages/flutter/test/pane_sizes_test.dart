import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/pane_sizes.dart';

/// The same cases with the same numbers as those of the web's layout.
void main() {
  PaneSizes sizesOf(
    List<RefractionResizablePaneOptions> panes, {
    List<double>? defaultSizes,
    List<double>? minSizes,
    List<bool> collapsed = const [],
    double room = 1000,
  }) => PaneSizes.initial(
    paneRules(
      panes.length,
      panes: panes,
      defaultSizes: defaultSizes,
      minSizes: minSizes,
    ),
    collapsed,
  ).inRoom(room);

  const plain = RefractionResizablePaneOptions();
  const collapsible = RefractionResizablePaneOptions(collapsible: true);

  group('panels in px', () {
    /// A list of 280 and at least 200 beside whatever is left.
    PaneSizes list({double room = 1000}) => sizesOf(const [
      RefractionResizablePaneOptions(
        defaultSize: .px(280),
        minSize: .px(200),
        maxSize: .percent(50),
      ),
      RefractionResizablePaneOptions(minSize: .px(300)),
    ], room: room);

    test('keep their px, and the others share the rest', () {
      final sizes = sizesOf(const [
        RefractionResizablePaneOptions(defaultSize: .px(280)),
        RefractionResizablePaneOptions(defaultSize: .percent(30)),
        plain,
      ]);
      expect(sizes.sizes, [280, 30, 70]);
      expect(sizes.place(), [280, 216, 504]);
      expect(sizes.inRoom(1280).place(), [280, 300, 700]);
    });

    test('are dragged to a number of px, between limits in px and percent', () {
      expect(list().moved(0, 6).sizes, [340, 100]);
      expect(list().moved(0, -20).sizes, [200, 100]);
      expect(list().moved(0, 60).sizes, [500, 100]);
    });

    test('say in percent where the line stands', () {
      expect(list().percentAt(0), 28);
      final next = list().stepped(0, 5);
      expect(next.sizes, [330, 100]);
      expect(next.percentAt(0), 33);
      expect(list().movedToLimit(0, end: false).percentAt(0), 20);
      expect(list().movedToLimit(0, end: true).percentAt(0), 50);
    });

    test('give way where the room gets too narrow for them', () {
      expect(list(room: 560).place(), [260, 300]);
      expect(list(room: 500).place(), [200, 300]);
      // Not even the smallest sizes fit.
      expect(list(room: 250).place(), [100, 150]);
      expect(list(room: 0).place(), [0, 0]);
    });

    test('leave no gap where every panel is in px', () {
      final sizes = sizesOf(const [
        RefractionResizablePaneOptions(defaultSize: .px(100)),
        RefractionResizablePaneOptions(defaultSize: .px(200)),
      ]);
      expect(sizes.place(), [100, 900]);
    });

    test('hold a limit in px in a layout of percentages', () {
      final sizes = sizesOf(
        const [RefractionResizablePaneOptions(minSize: .px(240)), plain],
        defaultSizes: [30, 70],
        minSizes: [20, 20],
      );
      expect(sizes.movedToLimit(0, end: false).sizes, [24, 76]);
      expect(sizes.inRoom(600).place(), [240, 360]);
    });
  });

  group('panels in percent', () {
    test('are equal, or share what the others leave', () {
      expect(sizesOf([plain, plain]).sizes, [50, 50]);
      expect(
        sizesOf(const [
          RefractionResizablePaneOptions(defaultSize: .percent(20)),
          plain,
          plain,
        ]).sizes,
        [20, 40, 40],
      );
      // Two sizes say nothing about three panels.
      expect(
        paneRules(4, defaultSizes: [30, 70]).map((rule) => rule.size.value),
        [25, 25, 25, 25],
      );
    });

    test('fill the room when they do not add up to 100', () {
      final sizes = sizesOf([plain, plain], defaultSizes: [30, 30]);
      expect(sizes.place(), [500, 500]);
    });
  });

  group('panels that collapse', () {
    PaneSizes sidebar({List<bool> collapsed = const []}) => sizesOf(
      [collapsible, plain],
      defaultSizes: [30, 70],
      minSizes: [20, 20],
      collapsed: collapsed,
    );

    test('close below half of their smallest size, and open again in the same '
        'drag', () {
      final before = sidebar();
      expect(before.moved(0, -18).sizes, [20, 80]);
      final closed = before.moved(0, -21);
      expect(closed.sizes, [0, 100]);
      expect(closed.collapsed, [true, false]);
      expect(before.moved(0, -5).sizes, [25, 75]);
      // With the size from before the drag, not the last one in it.
      expect(closed.toggledAt(0).sizes, [30, 70]);
    });

    test('close and open with the size they had', () {
      final closed = sidebar().toggledAt(0);
      expect(closed.sizes, [0, 100]);
      expect(closed.place(), [0, 1000]);
      expect(closed.toggledAt(0).sizes, [30, 70]);
      expect(closed.toggledAt(0).collapsed, [false, false]);
    });

    test('open with a step away from them', () {
      expect(sidebar(collapsed: [true]).sizes, [0, 100]);
      expect(sidebar(collapsed: [true]).stepped(0, 5).sizes, [30, 70]);
      final last = sizesOf(
        [plain, collapsible],
        defaultSizes: [70, 30],
        collapsed: [false, true],
      );
      expect(last.stepped(0, -5).sizes, [70, 30]);
    });

    test('stay as they are where nothing collapses', () {
      final sizes = sizesOf([plain, plain]);
      expect(sizes.collapsibleAt(0), isNull);
      expect(sizes.toggledAt(0).sizes, [50, 50]);
      expect(sizes.withCollapsed([true, true]).collapsed, [false, false]);
    });

    test('can leave a strip of px', () {
      final before = sizesOf(const [
        RefractionResizablePaneOptions(
          defaultSize: .px(280),
          minSize: .px(200),
          collapsible: true,
          collapsedSize: .px(48),
        ),
        plain,
      ]);
      expect(before.moved(0, -15).collapsed, [false, false]);
      final closed = before.moved(0, -16);
      expect(closed.collapsed, [true, false]);
      expect(closed.place(), [48, 952]);
      expect(closed.percentAt(0), closeTo(4.8, 0.001));
      expect(closed.withCollapsed([false, false]).sizes, [280, 100]);
    });

    test('give their room to the panel beside them, and get it back', () {
      final sizes = sizesOf(
        [collapsible, plain, collapsible],
        defaultSizes: [25, 50, 25],
      );
      final closed = sizes.withCollapsed([true, false, true]);
      expect(closed.sizes, [0, 100, 0]);
      expect(closed.withCollapsed([]).sizes, [25, 50, 25]);
    });

    test('leave the room empty when all are closed', () {
      final sizes = sizesOf(
        [collapsible, collapsible],
        collapsed: [true, true],
      );
      expect(sizes.place(), [0, 0]);
      expect(sizes.stepped(0, 5).place(), [1000, 0]);
    });
  });

  group('a panel that returns', () {
    test('has its share again, and the others keep their ratio', () {
      final before = sizesOf([plain, plain, plain], defaultSizes: [20, 20, 60]);
      final without = PaneSizes.carriedOver(
        paneRules(2),
        kept: [before.keptAt(1), before.keptAt(2)],
        coming: [false, false],
        room: 1000,
      );
      expect(without.sizes, [25, 75]);
      final again = PaneSizes.carriedOver(
        paneRules(3),
        kept: [before.keptAt(0), without.keptAt(0), without.keptAt(1)],
        coming: [true, false, false],
        room: 1000,
      );
      expect(again.sizes, [20, 20, 60]);
    });

    test('is still closed, and in px where it was', () {
      const rail = RefractionResizablePaneOptions(
        defaultSize: .px(280),
        collapsible: true,
      );
      final before = sizesOf([rail, plain]).moved(0, 5).toggledAt(0);
      final again = PaneSizes.carriedOver(
        before.panes,
        kept: [before.keptAt(0), before.keptAt(1)],
        coming: [true, false],
        room: 1000,
      );
      expect(again.sizes, [0, 100]);
      expect(again.toggledAt(0).sizes, [330, 100]);
    });

    test('starts with its own size when it was never there', () {
      final sizes = PaneSizes.carriedOver(
        paneRules(2, defaultSizes: [30, 70]),
        kept: [
          null,
          sizesOf([plain]).keptAt(0),
        ],
        coming: [true, false],
      );
      expect(sizes.sizes, [30, 70]);
    });
  });

  test('sizes are equal when they say the same', () {
    // ignore: prefer_const_constructors
    expect(RefractionPaneSize.px(48), const RefractionPaneSize.px(48));
    expect(
      const RefractionPaneSize.px(48),
      isNot(const RefractionPaneSize.percent(48)),
    );
    expect('${const RefractionPaneSize.px(48)}', '48.0px');
  });
}
