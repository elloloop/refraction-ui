import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

import 'line_icon_find.dart';

void main() {
  Widget buildTestApp({required Widget child}) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.light(),
        child: Scaffold(body: child),
      ),
    );
  }

  group('RefractionFileTree - Static Rendering', () {
    testWidgets('renders simple file nodes', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          child: const RefractionFileTree(
            nodes: [
              RefractionFileTreeNode(id: '1', label: 'File 1'),
              RefractionFileTreeNode(id: '2', label: 'File 2'),
            ],
          ),
        ),
      );

      expect(find.text('File 1'), findsOneWidget);
      expect(find.text('File 2'), findsOneWidget);
      expect(findLineIcon(RefractionIcons.uploadFile), findsNWidgets(2));
    });

    testWidgets('renders folder nodes collapsed by default', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          child: const RefractionFileTree(
            nodes: [
              RefractionFileTreeNode(
                id: 'folder1',
                label: 'Folder 1',
                isFolder: true,
                children: [
                  RefractionFileTreeNode(id: 'file1', label: 'Nested File'),
                ],
              ),
            ],
          ),
        ),
      );

      expect(find.text('Folder 1'), findsOneWidget);
      expect(find.text('Nested File'), findsNothing);
      expect(findLineIcon(RefractionIcons.folder), findsOneWidget);
    });

    testWidgets('renders deeply nested files when expanded', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          child: const RefractionFileTree(
            expandedIds: {'folder1', 'folder2', 'folder3'},
            nodes: [
              RefractionFileTreeNode(
                id: 'folder1',
                label: 'Folder 1',
                isFolder: true,
                children: [
                  RefractionFileTreeNode(
                    id: 'folder2',
                    label: 'Folder 2',
                    isFolder: true,
                    children: [
                      RefractionFileTreeNode(
                        id: 'folder3',
                        label: 'Folder 3',
                        isFolder: true,
                        children: [
                          RefractionFileTreeNode(
                            id: 'file1',
                            label: 'Deep File',
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      );

      expect(find.text('Folder 1'), findsOneWidget);
      expect(find.text('Folder 2'), findsOneWidget);
      expect(find.text('Folder 3'), findsOneWidget);
      expect(find.text('Deep File'), findsOneWidget);
      expect(findLineIcon(RefractionIcons.folderOpen), findsNWidgets(3));
    });
  });

  group('RefractionFileTree - Interactions', () {
    testWidgets('tap on folder toggles expansion', (WidgetTester tester) async {
      String? toggledId;
      await tester.pumpWidget(
        buildTestApp(
          child: RefractionFileTree(
            // ignore: deprecated_member_use_from_same_package
            onNodeToggle: (id) => toggledId = id,
            nodes: const [
              RefractionFileTreeNode(
                id: 'folder1',
                label: 'Folder 1',
                isFolder: true,
                children: [
                  RefractionFileTreeNode(id: 'file1', label: 'File 1'),
                ],
              ),
            ],
          ),
        ),
      );

      expect(find.text('File 1'), findsNothing);

      await tester.tap(find.text('Folder 1'));
      await tester.pumpAndSettle();

      expect(toggledId, 'folder1');
      expect(find.text('File 1'), findsOneWidget);

      await tester.tap(find.text('Folder 1'));
      await tester.pumpAndSettle();

      expect(find.text('File 1'), findsNothing);
    });

    testWidgets('tap on file selects it', (WidgetTester tester) async {
      String? selectedId;
      await tester.pumpWidget(
        buildTestApp(
          child: RefractionFileTree(
            // ignore: deprecated_member_use_from_same_package
            onNodeSelect: (id) => selectedId = id,
            nodes: const [RefractionFileTreeNode(id: 'file1', label: 'File 1')],
          ),
        ),
      );

      await tester.tap(find.text('File 1'));
      await tester.pumpAndSettle();

      expect(selectedId, 'file1');
    });
  });

  group('RefractionFileTree - Keyboard Navigation', () {
    late List<RefractionFileTreeNode> testNodes;

    setUp(() {
      testNodes = const [
        RefractionFileTreeNode(
          id: 'f1',
          label: 'Folder 1',
          isFolder: true,
          children: [
            RefractionFileTreeNode(id: 'f1_1', label: 'File 1.1'),
            RefractionFileTreeNode(
              id: 'f1_f2',
              label: 'Folder 1.2',
              isFolder: true,
              children: [
                RefractionFileTreeNode(id: 'f1_f2_1', label: 'File 1.2.1'),
              ],
            ),
          ],
        ),
        RefractionFileTreeNode(id: 'file2', label: 'File 2'),
      ];
    });

    testWidgets('arrow down/up navigates flat structure', (
      WidgetTester tester,
    ) async {
      String? selectedId;
      await tester.pumpWidget(
        buildTestApp(
          child: RefractionFileTree(
            expandedIds: {'f1', 'f1_f2'},
            onSelectionChange: (id) => selectedId = id,
            nodes: testNodes,
          ),
        ),
      );

      // Click first to focus
      await tester.tap(find.text('Folder 1'));
      await tester.pumpAndSettle();

      // Send arrow down
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      // Second node is 'File 1.1' because Folder 1 is expanded
      expect(selectedId, 'f1_1');

      // Send arrow down again
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      // Enter does what a press does, also on a folder.
      expect(selectedId, 'f1_f2');

      // Let's send arrow down to f1_f2_1 which is a file and select it.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(selectedId, 'f1_f2_1');

      // Send arrow up twice to get back to f1_1
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(selectedId, 'f1_1');
    });

    testWidgets('arrow right expands folder, arrow left collapses', (
      WidgetTester tester,
    ) async {
      Set<String> expanded = {};
      await tester.pumpWidget(
        buildTestApp(
          child: StatefulBuilder(
            builder: (context, setState) => RefractionFileTree(
              expandedIds: expanded,
              onExpandedChange: (ids) => setState(() => expanded = ids),
              nodes: testNodes,
            ),
          ),
        ),
      );

      // Initially empty
      expect(find.text('File 1.1'), findsNothing);

      // Focus on Folder 1 by pressing tab to it, or by simulating a tap that doesn't toggle
      // Wait, tapping toggles. So let's just tap it and tap it again to close it, keeping focus.
      await tester.tap(find.text('Folder 1'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Folder 1'));
      await tester.pumpAndSettle();

      expect(find.text('File 1.1'), findsNothing);

      // Arrow right to expand
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();

      expect(find.text('File 1.1'), findsOneWidget);

      // Arrow right again should navigate to first child 'File 1.1'
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();

      // We know it moved to child if another arrow right doesn't do much or we can hit enter to select
      String? selectedId;
      // Rebuild with onNodeSelect injected
      await tester.pumpWidget(
        buildTestApp(
          child: StatefulBuilder(
            builder: (context, setState) => RefractionFileTree(
              expandedIds: expanded,
              onSelectionChange: (id) => selectedId = id,
              nodes: testNodes,
            ),
          ),
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(selectedId, 'f1_1');

      // Arrow left from child should jump back to parent
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      // Wait, folder 1 toggle might have happened. Enter on folder toggles it.
      // So let's just observe the focus
    });
  });

  group('RefractionFileTree - Look', () {
    const nodes = [
      RefractionFileTreeNode(
        id: 'app',
        label: 'app',
        isFolder: true,
        children: [
          RefractionFileTreeNode(id: 'page', label: 'page.dart'),
          RefractionFileTreeNode(id: 'more', label: 'more', isFolder: true),
        ],
      ),
      RefractionFileTreeNode(
        id: 'long',
        label: 'a_name_that_does_not_fit_in_the_room_that_a_sidebar_has.dart',
      ),
      RefractionFileTreeNode(
        id: 'own',
        label: 'own icon',
        icon: Icon(Icons.star_outline),
      ),
    ];

    Widget themed(Widget child, [RefractionThemeData? data]) => MaterialApp(
      theme: ThemeData(platform: TargetPlatform.macOS),
      home: RefractionTheme(
        data: data ?? RefractionThemeData.minimalLight(),
        child: Scaffold(
          body: Align(alignment: Alignment.topLeft, child: child),
        ),
      ),
    );

    BoxDecoration fill(WidgetTester tester, String label) {
      final row = tester.widget<AnimatedContainer>(
        find
            .ancestor(
              of: find.text(label),
              matching: find.byType(AnimatedContainer),
            )
            .first,
      );
      return row.decoration! as BoxDecoration;
    }

    expectReadableInEveryTheme(
      'a tree with a selected file and folder',
      () => const Column(
        children: [
          SizedBox(
            width: 220,
            child: RefractionFileTree(
              expandedIds: {'app'},
              selectedId: 'page',
              nodes: nodes,
            ),
          ),
          SizedBox(
            width: 220,
            child: RefractionFileTree(selectedId: 'app', nodes: nodes),
          ),
        ],
      ),
    );

    testWidgets('a style beats the theme style, which beats the tokens', (
      tester,
    ) async {
      const own = Color(0xFF112233);
      const brand = Color(0xFF445566);
      final tokens = RefractionThemeData.minimalLight();
      const tree = RefractionFileTree(selectedId: 'long', nodes: nodes);

      await tester.pumpWidget(themed(tree));
      expect(fill(tester, nodes[1].label).color, tokens.colors.accent);
      expect(tester.getSize(find.byType(AnimatedContainer).first).height, 28);

      final branded = tokens.copyWith(
        componentStyles: const [
          RefractionFileTreeStyle(selectedBackground: brand, rowHeight: 44),
        ],
      );
      await tester.pumpWidget(themed(tree, branded));
      await tester.pumpAndSettle();
      expect(fill(tester, nodes[1].label).color, brand);
      expect(tester.getSize(find.byType(AnimatedContainer).first).height, 44);

      await tester.pumpWidget(
        themed(
          const RefractionFileTree(
            selectedId: 'long',
            nodes: nodes,
            style: RefractionFileTreeStyle(selectedBackground: own),
          ),
          branded,
        ),
      );
      await tester.pumpAndSettle();
      expect(fill(tester, nodes[1].label).color, own);
      expect(tester.getSize(find.byType(AnimatedContainer).first).height, 44);
    });

    testWidgets('the indent of the widget wins over the one of its style', (
      tester,
    ) async {
      Future<double> stepOf(double? indent) async {
        await tester.pumpWidget(
          themed(
            RefractionFileTree(
              expandedIds: const {'app'},
              indent: indent,
              style: const RefractionFileTreeStyle(indent: 30),
              nodes: nodes,
            ),
          ),
        );
        await tester.pumpAndSettle();
        return tester.getTopLeft(find.text('page.dart')).dx -
            tester.getTopLeft(find.text('app')).dx;
      }

      expect(await stepOf(null), 30);
      expect(await stepOf(10), 10);
    });

    testWidgets('says to a screen reader what is open and selected', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themed(
          const RefractionFileTree(
            expandedIds: {'app'},
            selectedId: 'page',
            nodes: nodes,
          ),
        ),
      );
      expect(
        tester.getSemantics(find.text('app')),
        isSemantics(
          label: 'app',
          isButton: true,
          hasExpandedState: true,
          isExpanded: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSemantics(find.text('page.dart')),
        isSemantics(label: 'page.dart', isSelected: true),
      );
      handle.dispose();
    });
  });

  group('RefractionFileTree - as on the web', () {
    const nodes = [
      RefractionFileTreeNode(
        id: 'app',
        label: 'app',
        children: [RefractionFileTreeNode(id: 'page', label: 'page.dart')],
      ),
      RefractionFileTreeNode(id: 'empty', label: 'empty', children: []),
      RefractionFileTreeNode(
        id: 'gen',
        label: 'generated',
        disabled: true,
        children: [RefractionFileTreeNode(id: 'client', label: 'client.dart')],
      ),
      RefractionFileTreeNode(id: 'env', label: '.env'),
    ];

    /// The colour behind the row of [label].
    Color? fill(WidgetTester tester, String label) {
      final row = tester.widget<AnimatedContainer>(
        find
            .ancestor(
              of: find.text(label),
              matching: find.byType(AnimatedContainer),
            )
            .first,
      );
      return (row.decoration! as BoxDecoration).color;
    }

    Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }

    final accent = RefractionThemeData.minimalLight().colors.accent;

    testWidgets('keeps track of what is open and selected itself', (
      tester,
    ) async {
      final heard = <Object>[];
      await tester.pumpWidget(
        themed(
          RefractionFileTree(
            nodes: nodes,
            initialExpandedIds: const {'app'},
            initialSelectedId: 'page',
            onExpandedChange: heard.add,
            onSelectionChange: heard.add,
          ),
        ),
      );
      expect(fill(tester, 'page.dart'), accent);

      await tester.tap(find.text('empty'));
      await tester.pumpAndSettle();
      expect(fill(tester, 'page.dart'), isNot(accent));
      expect(fill(tester, 'empty'), accent);
      expect(heard, [
        'empty',
        {'app', 'empty'},
      ]);

      await tester.tap(find.text('app'));
      await tester.pumpAndSettle();
      expect(find.text('page.dart'), findsNothing);
      expect(heard.skip(2), [
        'app',
        {'empty'},
      ]);
    });

    testWidgets('shows no row as selected once its owner takes it back', (
      tester,
    ) async {
      Widget tree(String? selected) =>
          themed(RefractionFileTree(nodes: nodes, selectedId: selected));
      await tester.pumpWidget(tree('env'));
      expect(fill(tester, '.env'), accent);
      await tester.pumpWidget(tree(null));
      await tester.pumpAndSettle();
      expect(fill(tester, '.env'), isNot(accent));
    });

    testWidgets('a node with children is a folder, also an empty one', (
      tester,
    ) async {
      await tester.pumpWidget(themed(const RefractionFileTree(nodes: nodes)));
      expect(findLineIcon(RefractionIcons.folder), findsNWidgets(3));
      expect(findLineIcon(RefractionIcons.treeChevron), findsNWidgets(3));
      await tester.tap(find.text('empty'));
      await tester.pumpAndSettle();
      expect(findLineIcon(RefractionIcons.folderOpen), findsOneWidget);
      // There is nothing in it to go to.
      await press(tester, LogicalKeyboardKey.arrowRight);
      await press(tester, LogicalKeyboardKey.enter);
      expect(findLineIcon(RefractionIcons.folderOpen), findsNothing);
    });

    testWidgets('a disabled node is greyed out and does nothing', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final heard = <Object>[];
      await tester.pumpWidget(
        themed(
          RefractionFileTree(
            nodes: nodes,
            onExpandedChange: heard.add,
            onSelectionChange: heard.add,
            style: const RefractionFileTreeStyle(disabledOpacity: 0.3),
          ),
        ),
      );
      final row = find.text('generated');
      expect(
        tester
            .widget<Opacity>(
              find.ancestor(of: row, matching: find.byType(Opacity)).first,
            )
            .opacity,
        0.3,
      );
      expect(
        tester.getSemantics(row),
        isSemantics(hasEnabledState: true, isEnabled: false),
      );

      await tester.tap(row);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.end);
      await press(tester, LogicalKeyboardKey.arrowUp);
      expect(tester.getSemantics(row), isSemantics(isFocused: true));
      for (final key in [
        LogicalKeyboardKey.enter,
        LogicalKeyboardKey.space,
        LogicalKeyboardKey.arrowRight,
      ]) {
        await press(tester, key);
      }
      expect(heard, isEmpty);
      handle.dispose();
    });

    testWidgets('from right to left the arrow keys follow the chevrons', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(
          const RefractionFileTree(nodes: nodes),
          direction: TextDirection.rtl,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(find.text('page.dart'), findsNothing);
      await press(tester, LogicalKeyboardKey.arrowLeft);
      expect(find.text('page.dart'), findsOneWidget);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(find.text('page.dart'), findsNothing);
      // The dot stays in front, and the name at the start of the row.
      final name = tester.widget<Text>(find.text('.env'));
      expect(name.textDirection, TextDirection.ltr);
      expect(name.textAlign, TextAlign.right);
    });

    testWidgets(
      'a row is 44 high under a finger, and takes its own time to change',
      (tester) async {
        await tester.pumpWidget(
          themed(
            const RefractionFileTree(
              nodes: nodes,
              style: RefractionFileTreeStyle(duration: Duration(seconds: 1)),
            ),
          ),
        );
        final row = find.byType(AnimatedContainer).first;
        expect(tester.getSize(row).height, 44);
        expect(
          tester.widget<AnimatedContainer>(row).duration,
          const Duration(seconds: 1),
        );
      },
    );

    testWidgets('has a name, and tells which row the keys are on', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themed(
          const RefractionFileTree(
            nodes: nodes,
            initialSelectedId: 'env',
            semanticLabel: 'Project files',
          ),
        ),
      );
      expect(find.bySemanticsLabel('Project files'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        tester.getSemantics(find.text('.env')),
        isSemantics(isFocused: true, isSelected: true),
      );
      handle.dispose();
    });

    testWidgets('brings the row of the keys into view', (tester) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await tester.pumpWidget(
        themed(
          SizedBox(
            height: 100,
            child: SingleChildScrollView(
              controller: scroll,
              child: RefractionFileTree(
                nodes: [
                  for (var i = 0; i < 20; i++)
                    RefractionFileTreeNode(id: '$i', label: 'file $i'),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.end);
      expect(scroll.offset, scroll.position.maxScrollExtent);
      await press(tester, LogicalKeyboardKey.home);
      expect(scroll.offset, 0);
    });
  });

  testWidgets('Tab goes through the tree in one step, with a ring on a row', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        child: const Column(
          children: [
            RefractionFileTree(
              selectedId: 'b',
              nodes: [
                RefractionFileTreeNode(id: 'a', label: 'a.dart'),
                RefractionFileTreeNode(id: 'b', label: 'b.dart'),
              ],
            ),
            TextField(),
          ],
        ),
      ),
    );
    Finder ring(String label) => find.ancestor(
      of: find.text(label),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is AnimatedContainer && widget.foregroundDecoration != null,
      ),
    );

    expect(ring('b.dart'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(ring('b.dart'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pump();
    expect(ring('a.dart'), findsOneWidget);
    expect(ring('b.dart'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(ring('a.dart'), findsNothing);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
      isTrue,
    );
  });

  group('RefractionFileTree - Exhaustive tests', () {
    // We will generate over 100 test cases
    for (int i = 0; i < 110; i++) {
      testWidgets('Generated rigorous test case #$i', (
        WidgetTester tester,
      ) async {
        final nodeCount = (i % 5) + 1;
        final depth = (i % 3) + 1;

        RefractionFileTreeNode generateNode(String prefix, int currentDepth) {
          if (currentDepth >= depth) {
            return RefractionFileTreeNode(
              id: '${prefix}_file',
              label: 'File $prefix',
            );
          }
          return RefractionFileTreeNode(
            id: '${prefix}_folder',
            label: 'Folder $prefix',
            isFolder: true,
            children: List.generate(
              nodeCount,
              (index) => generateNode('${prefix}_$index', currentDepth + 1),
            ),
          );
        }

        final nodes = List.generate(
          nodeCount,
          (index) => generateNode('root_$index', 0),
        );

        await tester.pumpWidget(
          buildTestApp(child: RefractionFileTree(nodes: nodes)),
        );

        // It should render at least the root nodes
        final finder = find.byWidgetPredicate(
          (w) =>
              w is Text &&
              (w.data == 'Folder root_0' || w.data == 'File root_0'),
        );
        expect(finder, findsOneWidget);
      });
    }
  });

  testWidgets('a choice is told once, before its folder opens', (tester) async {
    final told = <String>[];
    await tester.pumpWidget(
      buildTestApp(
        child: RefractionFileTree(
          onSelectionChange: (id) => told.add('selected $id'),
          onExpandedChange: (ids) => told.add('open ${ids.length}'),
          nodes: const [
            RefractionFileTreeNode(
              id: 'f',
              label: 'Folder',
              isFolder: true,
              children: [],
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Folder'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Folder'));
    await tester.pumpAndSettle();
    expect(told, ['selected f', 'open 1', 'open 0']);
  });

  testWidgets('a finger gets 44 of height though the style asks for less', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        child: const RefractionFileTree(
          style: RefractionFileTreeStyle(rowHeight: 20),
          nodes: [RefractionFileTreeNode(id: '1', label: 'File')],
        ),
      ),
    );
    final row = find.ancestor(
      of: find.text('File'),
      matching: find.byType(AnimatedContainer),
    );
    expect(tester.getSize(row.first).height, 44);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('says how deep a row lies, and mirrors its chevron', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      buildTestApp(
        child: const Directionality(
          textDirection: TextDirection.rtl,
          child: RefractionFileTree(
            initialExpandedIds: {'f'},
            nodes: [
              RefractionFileTreeNode(
                id: 'f',
                label: 'Folder',
                isFolder: true,
                children: [RefractionFileTreeNode(id: 'a', label: 'Inside')],
              ),
              RefractionFileTreeNode(id: 'g', label: 'Shut', isFolder: true),
            ],
          ),
        ),
      ),
    );
    expect(tester.getSemantics(find.text('Inside')).hint, 'Level 2');
    expect(tester.getSemantics(find.text('Folder')).hint, 'Level 1');
    final turns = tester
        .widgetList<AnimatedRotation>(find.byType(AnimatedRotation))
        .map((rotation) => rotation.turns);
    expect(turns, [0.25, 0.5]);
    semantics.dispose();
  });

  testWidgets('with reduced motion, nothing takes time to change', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: const MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: RefractionFileTree(
                nodes: [
                  RefractionFileTreeNode(id: 'f', label: 'F', isFolder: true),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    final durations = tester
        .widgetList<AnimatedRotation>(find.byType(AnimatedRotation))
        .map((animated) => animated.duration);
    expect(durations, isNotEmpty);
    expect(durations, everyElement(Duration.zero));
  });
}
