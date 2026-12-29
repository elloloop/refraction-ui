import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

void main() {
  Widget buildTestWidget({
    required FocusNode targetNode,
    String? label,
    VoidCallback? onSkip,
    RefractionThemeData? themeData,
  }) {
    return MaterialApp(
      home: RefractionTheme(
        data: themeData ?? RefractionThemeData.light(),
        child: Scaffold(
          body: Column(
            children: [
              RefractionSkipToContent(
                targetNode: targetNode,
                label: label ?? 'Skip to main content',
                onSkip: onSkip,
              ),
              const SizedBox(height: 50),
              const TextField(key: Key('field1')),
              const SizedBox(height: 50),
              Focus(
                focusNode: targetNode,
                child: const Text('Main Content', key: Key('main_content')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  testWidgets('renders zero size initially and no overlay child', (
    WidgetTester tester,
  ) async {
    final targetNode = FocusNode();
    await tester.pumpWidget(buildTestWidget(targetNode: targetNode));

    final sizedBoxFinder = find
        .descendant(
          of: find.byType(RefractionSkipToContent),
          matching: find.byType(SizedBox),
        )
        .first;

    final sizedBox = tester.widget<SizedBox>(sizedBoxFinder);
    expect(sizedBox.width, 0);
    expect(sizedBox.height, 0);

    // Overlay content shouldn't be rendered
    expect(find.text('Skip to main content'), findsNothing);
  });

  testWidgets('shows button when focused', (WidgetTester tester) async {
    final targetNode = FocusNode();
    await tester.pumpWidget(buildTestWidget(targetNode: targetNode));

    expect(find.text('Skip to main content'), findsNothing);

    final focusFinder = find.descendant(
      of: find.byType(RefractionSkipToContent),
      // The link's own, among the ones that shortcuts bring along.
      matching: find.byWidgetPredicate(
        (widget) => widget is Focus && widget.focusNode != null,
      ),
    );
    final FocusNode skipNode = tester.widget<Focus>(focusFinder).focusNode!;

    skipNode.requestFocus();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Skip to main content'), findsOneWidget);
  });

  testWidgets(
    'calls onSkip and focuses targetNode when activated via keyboard',
    (WidgetTester tester) async {
      final targetNode = FocusNode();
      bool onSkipCalled = false;

      await tester.pumpWidget(
        buildTestWidget(
          targetNode: targetNode,
          onSkip: () {
            onSkipCalled = true;
          },
        ),
      );

      final focusFinder = find.descendant(
        of: find.byType(RefractionSkipToContent),
        // The link's own, among the ones that shortcuts bring along.
        matching: find.byWidgetPredicate(
          (widget) => widget is Focus && widget.focusNode != null,
        ),
      );
      final FocusNode skipNode = tester.widget<Focus>(focusFinder).focusNode!;

      skipNode.requestFocus();
      await tester.pumpAndSettle();

      expect(skipNode.hasFocus, isTrue);
      expect(targetNode.hasFocus, isFalse);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(onSkipCalled, isTrue);
      expect(targetNode.hasFocus, isTrue);
    },
  );

  testWidgets('calls onSkip and focuses targetNode when tapped', (
    WidgetTester tester,
  ) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;

    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        onSkip: () {
          onSkipCalled = true;
        },
      ),
    );

    final focusFinder = find.descendant(
      of: find.byType(RefractionSkipToContent),
      // The link's own, among the ones that shortcuts bring along.
      matching: find.byWidgetPredicate(
        (widget) => widget is Focus && widget.focusNode != null,
      ),
    );
    final FocusNode skipNode = tester.widget<Focus>(focusFinder).focusNode!;
    skipNode.requestFocus();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip to main content'));
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });

  testWidgets('uses custom label', (WidgetTester tester) async {
    final targetNode = FocusNode();
    await tester.pumpWidget(
      buildTestWidget(targetNode: targetNode, label: 'Jump to main'),
    );

    final focusFinder = find.descendant(
      of: find.byType(RefractionSkipToContent),
      // The link's own, among the ones that shortcuts bring along.
      matching: find.byWidgetPredicate(
        (widget) => widget is Focus && widget.focusNode != null,
      ),
    );
    final FocusNode skipNode = tester.widget<Focus>(focusFinder).focusNode!;
    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Jump to main'), findsOneWidget);
    expect(find.text('Skip to main content'), findsNothing);
  });

  testWidgets('applies theming correctly', (WidgetTester tester) async {
    final targetNode = FocusNode();
    final themeData = RefractionThemeData.light();
    await tester.pumpWidget(
      buildTestWidget(targetNode: targetNode, themeData: themeData),
    );

    final focusFinder = find.descendant(
      of: find.byType(RefractionSkipToContent),
      // The link's own, among the ones that shortcuts bring along.
      matching: find.byWidgetPredicate(
        (widget) => widget is Focus && widget.focusNode != null,
      ),
    );
    final FocusNode skipNode = tester.widget<Focus>(focusFinder).focusNode!;
    skipNode.requestFocus();
    await tester.pumpAndSettle();

    final container = tester.widget<Container>(
      find
          .ancestor(
            of: find.text('Skip to main content'),
            matching: find.byType(Container),
          )
          .first,
    );

    final decoration = container.decoration as BoxDecoration;
    expect(decoration.color, themeData.colors.popover);

    final border = decoration.border as Border;
    expect(border.top.color, themeData.colors.border);
    expect(
      decoration.borderRadius,
      BorderRadius.circular(themeData.borderRadius),
    );
  });

  testWidgets('has correct semantics', (WidgetTester tester) async {
    final targetNode = FocusNode();
    await tester.pumpWidget(buildTestWidget(targetNode: targetNode));

    final focusFinder = find.descendant(
      of: find.byType(RefractionSkipToContent),
      // The link's own, among the ones that shortcuts bring along.
      matching: find.byWidgetPredicate(
        (widget) => widget is Focus && widget.focusNode != null,
      ),
    );
    final FocusNode skipNode = tester.widget<Focus>(focusFinder).focusNode!;
    skipNode.requestFocus();
    await tester.pumpAndSettle();

    final handle = tester.ensureSemantics();
    await tester.pump();
    expect(
      tester.getSemantics(find.bySemanticsLabel('Skip to main content')),
      isSemantics(isLink: true, isFocused: true),
    );
    handle.dispose();
  });

  testWidgets('hides button when focus is lost', (WidgetTester tester) async {
    final targetNode = FocusNode();
    await tester.pumpWidget(buildTestWidget(targetNode: targetNode));

    final focusFinder = find.descendant(
      of: find.byType(RefractionSkipToContent),
      // The link's own, among the ones that shortcuts bring along.
      matching: find.byWidgetPredicate(
        (widget) => widget is Focus && widget.focusNode != null,
      ),
    );
    final FocusNode skipNode = tester.widget<Focus>(focusFinder).focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();
    expect(find.text('Skip to main content'), findsOneWidget);

    targetNode.requestFocus();
    await tester.pumpAndSettle();
    expect(find.text('Skip to main content'), findsNothing);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });
  testWidgets('stress test iteration 1', (WidgetTester tester) async {
    final targetNode = FocusNode();
    bool onSkipCalled = false;
    await tester.pumpWidget(
      buildTestWidget(
        targetNode: targetNode,
        label: 'Skip iteration 1',
        onSkip: () => onSkipCalled = true,
      ),
    );

    final skipNode = tester
        .widget<Focus>(
          find.descendant(
            of: find.byType(RefractionSkipToContent),
            // The link's own, among the ones that shortcuts bring along.
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.focusNode != null,
            ),
          ),
        )
        .focusNode!;

    skipNode.requestFocus();
    await tester.pumpAndSettle();

    expect(find.text('Skip iteration 1'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(onSkipCalled, isTrue);
    expect(targetNode.hasFocus, isTrue);
  });

  /// The link with its edge, where it is drawn now.
  Rect edge(WidgetTester tester) => tester.getRect(
    find
        .ancestor(
          of: find.text('Skip to main content'),
          matching: find.byType(Container),
        )
        .first,
  );

  /// [child] in a theme that has [themed] as its own style.
  Widget styled(Widget child, [RefractionComponentStyle<dynamic>? themed]) =>
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight().copyWith(
            componentStyles: [?themed],
          ),
          child: Scaffold(
            body: Align(alignment: Alignment.topLeft, child: child),
          ),
        ),
      );

  BoxDecoration box(WidgetTester tester) =>
      tester
              .widget<Container>(
                find
                    .ancestor(
                      of: find.text('Skip to main content'),
                      matching: find.byType(Container),
                    )
                    .first,
              )
              .decoration!
          as BoxDecoration;

  testWidgets('it is readable in every theme', (tester) async {
    final target = FocusNode();
    addTearDown(target.dispose);
    final semantics = tester.ensureSemantics();
    for (final MapEntry(key: name, value: data) in themeSweep.entries) {
      await tester.pumpWidget(
        KeyedSubtree(
          key: ValueKey(name),
          child: buildTestWidget(targetNode: target, themeData: data),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(find.text('Skip to main content'), findsOneWidget, reason: name);
      final result = await textContrastGuideline.evaluate(tester);
      expect(result.passed, isTrue, reason: '$name: ${result.reason}');
    }
    semantics.dispose();
  });

  testWidgets('its style goes before the theme, and the theme before tokens', (
    tester,
  ) async {
    const red = Color(0xFFB00020);
    const blue = Color(0xFF0040C0);
    final target = FocusNode();
    addTearDown(target.dispose);

    Future<BoxDecoration> shown({
      RefractionSkipToContentStyle? style,
      RefractionSkipToContentStyle? themed,
    }) async {
      await tester.pumpWidget(
        KeyedSubtree(
          key: UniqueKey(),
          child: styled(
            RefractionSkipToContent(targetNode: target, style: style),
            themed,
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      return box(tester);
    }

    const themed = RefractionSkipToContentStyle(
      background: red,
      borderColor: red,
    );
    expect((await shown()).color, RefractionColors.minimalLight.popover);
    expect((await shown(themed: themed)).color, red);
    final own = await shown(
      style: const RefractionSkipToContentStyle(background: blue),
      themed: themed,
    );
    expect(own.color, blue);
    expect(own.border!.top.color, red);
  });

  testWidgets('a long label stays on the screen', (tester) async {
    tester.view.physicalSize = const Size(240, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final target = FocusNode();
    addTearDown(target.dispose);
    const label = 'Skip the navigation and go to the main content';
    await tester.pumpWidget(buildTestWidget(targetNode: target, label: label));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(tester.getRect(find.text(label)).right, lessThan(240 - 16));
  });

  testWidgets('it does not slide for a person who wants less motion', (
    tester,
  ) async {
    final target = FocusNode();
    addTearDown(target.dispose);
    await tester.pumpWidget(
      styled(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: RefractionSkipToContent(targetNode: target),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(edge(tester).top, 16);
  });

  testWidgets('it is as high as a field, and its label in the middle', (
    tester,
  ) async {
    final target = FocusNode();
    addTearDown(target.dispose);
    final theme = RefractionThemeData.minimalLight();
    await tester.pumpWidget(
      styled(RefractionSkipToContent(targetNode: target)),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final link = edge(tester);
    final label = tester.getRect(find.text('Skip to main content'));
    expect(link.topLeft, const Offset(16, 16));
    expect(link.height, theme.controlHeightMd);
    expect(label.center.dy, closeTo(link.center.dy, .5));
    expect(label.left - link.left, 16 + 1);
  });

  testWidgets('a style sets its height, its place and its time, and it waits '
      'above the screen however far it stands from the edge', (tester) async {
    final target = FocusNode();
    addTearDown(target.dispose);
    await tester.pumpWidget(
      styled(
        RefractionSkipToContent(targetNode: target),
        const RefractionSkipToContentStyle(
          height: 50,
          offset: 60,
          duration: Duration(milliseconds: 1000),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(edge(tester).bottom, lessThanOrEqualTo(0));
    await tester.pump(const Duration(milliseconds: 500));
    expect(edge(tester).top, lessThan(60));
    await tester.pump(const Duration(milliseconds: 500));
    expect(edge(tester).top, 60);
    expect(edge(tester).height, 50);
  });

  test('the old name of the offset still sets it', () {
    // ignore: deprecated_member_use_from_same_package
    const old = RefractionSkipToContentStyle(inset: 8);
    expect(old.offset, 8);
    expect(const RefractionSkipToContentStyle().merge(old).offset, 8);
  });

  testWidgets('a screen reader has the link while nobody sees it', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final target = FocusNode();
    addTearDown(target.dispose);
    await tester.pumpWidget(buildTestWidget(targetNode: target));
    final link = find.bySemanticsLabel('Skip to main content');
    expect(link, findsOneWidget);
    expect(tester.getSemantics(link), isSemantics(isLink: true));
    tester.semantics.tap(find.semantics.byLabel('Skip to main content'));
    await tester.pump();
    expect(target.hasFocus, isTrue);
    semantics.dispose();
  });

  testWidgets('Enter follows it and Space does not, as a link', (tester) async {
    final target = FocusNode();
    addTearDown(target.dispose);
    var followed = 0;
    await tester.pumpWidget(
      buildTestWidget(targetNode: target, onSkip: () => followed++),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(followed, 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(followed, 1);
  });

  testWidgets('right to left and with large text, it stays on the screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 400);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final target = FocusNode();
    addTearDown(target.dispose);
    const label = 'انتقل إلى المحتوى الرئيسي';
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: RefractionTheme(
          data: RefractionThemeData.light(),
          child: Scaffold(
            body: Column(
              children: [
                RefractionSkipToContent(targetNode: target, label: label),
                Focus(focusNode: target, child: const Text('Main Content')),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final box = tester.getRect(find.text(label));
    expect(box.left, greaterThanOrEqualTo(0));
    expect(box.right, lessThanOrEqualTo(320));
  });
}
