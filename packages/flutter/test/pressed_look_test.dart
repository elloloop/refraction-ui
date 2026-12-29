import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

import 'line_icon_find.dart';

/// A widget that is pressed, and what it shows only while it is held down.
typedef _Case = ({
  Widget child,
  Finder target,
  Color Function(RefractionColors colors) held,
});

const _brand = Color(0xFF123456);

void main() {
  Color fill(RefractionColors colors, [Color? hover]) =>
      Color.lerp(hover ?? colors.muted, colors.foreground, 0.06)!;

  Widget jump([RefractionJumpToLatestStyle? style]) {
    final scroll = ScrollController();
    final latest = RefractionJumpToLatestController(
      scrollController: scroll,
      count: 40,
    );
    addTearDown(scroll.dispose);
    addTearDown(latest.dispose);
    return SizedBox(
      height: 300,
      child: Stack(
        children: [
          ListView(
            controller: scroll,
            children: const [SizedBox(height: 2000)],
          ),
          RefractionJumpToLatest(controller: latest, style: style),
        ],
      ),
    );
  }

  Widget radios([RefractionRadioGroupStyle? style]) => RefractionRadioGroup(
    items: const [
      RefractionRadioItem(value: 1, label: 'Yearly'),
      RefractionRadioItem(value: 2, label: 'Monthly'),
    ],
    groupValue: 1,
    onChanged: (_) {},
    style: style,
  );

  Widget checklist([RefractionChecklistStyle? style]) => RefractionChecklist(
    items: const [
      RefractionChecklistItemData(id: 'a', label: 'Print the label'),
      RefractionChecklistItemData(id: 'b', label: 'Pack the box'),
    ],
    style: style,
  );

  _Case railOf(
    RefractionRailTone tone,
    Color Function(RefractionColors colors) held,
  ) {
    final rail = RefractionCollapsibleRailController();
    addTearDown(rail.dispose);
    return (
      child: SizedBox(
        width: 900,
        height: 200,
        child: RefractionCollapsibleRail(
          controller: rail,
          tone: tone,
          railBuilder: (context) => const SizedBox.expand(),
          child: const SizedBox.expand(),
        ),
      ),
      target: findLineIcon(RefractionIcons.railBack),
      held: held,
    );
  }

  final cases = <String, _Case Function()>{
    'the title of a pane header': () => (
      child: RefractionPaneHeader(
        title: const Text('Ana Ruiz'),
        subtitle: const Text('Online'),
        onTitlePressed: () {},
      ),
      target: find.text('Ana Ruiz'),
      held: fill,
    ),
    'a thread summary': () => (
      child: RefractionThreadSummary(
        label: '3 replies',
        detail: 'Last reply 5 minutes ago',
        onPressed: () {},
      ),
      target: find.text('3 replies'),
      held: fill,
    ),
    'a pinned message': () => (
      child: RefractionPinnedBar(
        items: const [
          RefractionPinnedItem(id: 'a', author: 'Ada', snippet: 'First'),
        ],
        onOpen: (_) {},
      ),
      target: find.textContaining('First', findRichText: true),
      held: (colors) => fill(colors, colors.accent),
    ),
    'a row of an action list': () => (
      child: RefractionActionListItem(
        title: const Text('Invoice 12'),
        description: const Text('Due on Friday'),
        onPressed: () {},
      ),
      target: find.text('Invoice 12'),
      held: fill,
    ),
    'a jump to the newest message': () => (
      child: jump(),
      target: find.text('Jump to latest'),
      held: (colors) => Color.lerp(colors.primary, colors.foreground, 0.2)!,
    ),
    'the toggle of a rail': () => railOf(RefractionRailTone.normal, fill),
    'the toggle of a tertiary rail': () => railOf(
      RefractionRailTone.tertiary,
      (colors) => Color.lerp(colors.primary, colors.primaryForeground, 0.12)!,
    ),
    'a chip that can be edited': () => (
      child: RefractionColorChip(label: 'Design', onEdit: () {}),
      target: find.text('Design'),
      held: (colors) => RefractionCategoryColors.of(
        find.text('Design').evaluate().first,
        RefractionCategoryColors.categoryFor('Design'),
      ).foreground,
    ),
    'a drop zone': () => (
      child: RefractionFileUpload(files: const [], onTapDropZone: () {}),
      target: find.text('Drop files here or click to upload'),
      held: (colors) => colors.muted,
    ),
    'an empty checkbox': () => (
      child: RefractionCheckbox(value: false, onChanged: (_) {}),
      target: find.byType(RefractionCheckbox),
      held: (colors) => colors.accent,
    ),
    'an empty radio button': () => (
      child: RefractionRadio(value: 1, groupValue: 2, onChanged: (_) {}),
      target: find.byType(RefractionRadio<int>),
      held: (colors) => colors.accent,
    ),
    'an option of a radio group': () => (
      child: radios(),
      target: find.text('Monthly'),
      held: (colors) => colors.accent,
    ),
    'an item of a checklist': () => (
      child: checklist(),
      target: find.text('Pack the box'),
      held: (colors) => colors.muted,
    ),
  };

  Widget app(RefractionThemeData data, Widget child) => MaterialApp(
    home: MediaQuery(
      data: const MediaQueryData(size: Size(900, 700), disableAnimations: true),
      child: RefractionTheme(
        data: data,
        child: Scaffold(
          backgroundColor: data.colors.background,
          body: Align(alignment: Alignment.topLeft, child: child),
        ),
      ),
    ),
  );

  /// Every fill and outline on the screen.
  List<Color?> painted(WidgetTester tester) => [
    for (final box in tester.widgetList<ColoredBox>(find.byType(ColoredBox)))
      box.color,
    for (final box in tester.widgetList<DecoratedBox>(
      find.byType(DecoratedBox),
    ))
      if (box.decoration case BoxDecoration(:final color, :final border)) ...[
        color,
        if (border case Border(:final top)) top.color,
      ],
  ];

  int count(WidgetTester tester, Color color) =>
      painted(tester).where((other) => other == color).length;

  Future<TestGesture> hold(WidgetTester tester, Finder target) async {
    final finger = await tester.press(target);
    await tester.pump(kPressTimeout);
    // Shorter than the long press that shows a tooltip and ends the press.
    await tester.pump(const Duration(milliseconds: 200));
    return finger;
  }

  for (final MapEntry(key: name, value: make) in cases.entries) {
    testWidgets('$name shows that it is held down', (tester) async {
      final data = RefractionThemeData.refractionLight();
      final (:child, :target, :held) = make();
      await tester.pumpWidget(app(data, child));
      await tester.pumpAndSettle();
      final color = held(data.colors);
      final atRest = count(tester, color);

      final finger = await hold(tester, target);
      expect(count(tester, color), atRest + 1);

      await finger.cancel();
      await tester.pumpAndSettle();
      expect(count(tester, color), atRest);
    });

    testWidgets('$name is readable while held down, in every theme', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final (:child, :target, held: _) = make();
      for (final MapEntry(key: theme, value: data) in themeSweep.entries) {
        await tester.pumpWidget(app(data, child));
        await tester.pump(const Duration(milliseconds: 600));
        final finger = await hold(tester, target);
        final result = await textContrastGuideline.evaluate(tester);
        expect(result.passed, isTrue, reason: '$theme: ${result.reason}');
        await finger.cancel();
        await tester.pump(const Duration(milliseconds: 600));
      }
      handle.dispose();
    });
  }

  testWidgets('a node of a graph shows that it is held down', (tester) async {
    await tester.pumpWidget(
      app(
        RefractionThemeData.refractionLight(),
        SizedBox(
          width: 400,
          height: 300,
          child: RefractionGraphView(
            nodes: const [GraphNode(id: 'a', x: 100, y: 80, label: 'Arrays')],
            edges: const [],
            onNodeClick: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final before = painted(tester);
    final finger = await hold(tester, find.text('Arrays'));
    expect(painted(tester), isNot(before));
    await finger.cancel();
    await tester.pumpAndSettle();
    expect(painted(tester), before);
  });

  testWidgets('an empty box shows a press in every theme, a ticked one keeps '
      'its fill', (tester) async {
    for (final MapEntry(key: theme, value: data) in themeSweep.entries) {
      for (final ticked in [false, true]) {
        final box = RefractionCheckbox(value: ticked, onChanged: (_) {});
        await tester.pumpWidget(app(data, box));
        await tester.pumpAndSettle();
        final before = painted(tester);
        final finger = await hold(tester, find.byType(RefractionCheckbox));
        expect(
          painted(tester),
          ticked ? before : isNot(before),
          reason: '$theme, ticked: $ticked',
        );
        await finger.cancel();
        await tester.pumpAndSettle();
      }
    }
  });

  testWidgets('a style sets the fill of a press', (tester) async {
    final styled = <Widget Function(), Finder>{
      () => RefractionPaneHeader(
        title: const Text('Title'),
        onTitlePressed: () {},
        style: const RefractionPaneHeaderStyle(titlePressedBackground: _brand),
      ): find.text(
        'Title',
      ),
      () => RefractionThreadSummary(
        label: '3 replies',
        onPressed: () {},
        style: const RefractionThreadSummaryStyle(pressedBackground: _brand),
      ): find.text(
        '3 replies',
      ),
      () => RefractionPinnedBar(
        items: const [
          RefractionPinnedItem(id: 'a', author: 'Ada', snippet: 'First'),
        ],
        onOpen: (_) {},
        style: const RefractionPinnedBarStyle(pressedBackground: _brand),
      ): find.textContaining(
        'First',
        findRichText: true,
      ),
      () => RefractionActionListItem(
        title: const Text('Row'),
        onPressed: () {},
        style: const RefractionActionListStyle(pressedBackground: _brand),
      ): find.text(
        'Row',
      ),
      () => RefractionFileUpload(
        files: const [],
        onTapDropZone: () {},
        style: const RefractionFileUploadStyle(pressedBackground: _brand),
      ): find.text(
        'Drop files here or click to upload',
      ),
      () => jump(const RefractionJumpToLatestStyle(pressedBackground: _brand)):
          find.text('Jump to latest'),
      () => RefractionCheckbox(
        value: false,
        onChanged: (_) {},
        style: const RefractionCheckboxStyle(pressedBackground: _brand),
      ): find.byType(
        RefractionCheckbox,
      ),
      () => radios(
        const RefractionRadioGroupStyle(
          radio: RefractionRadioStyle(pressedBackground: _brand),
        ),
      ): find.text(
        'Monthly',
      ),
      () => checklist(const RefractionChecklistStyle(hoverBackground: _brand)):
          find.text('Pack the box'),
    };
    for (final MapEntry(key: make, value: target) in styled.entries) {
      final child = make();
      await tester.pumpWidget(app(RefractionThemeData.minimalLight(), child));
      await tester.pumpAndSettle();
      final finger = await hold(tester, target);
      expect(painted(tester), contains(_brand), reason: '$child');
      await finger.cancel();
      await tester.pumpAndSettle();
    }
  });
}
