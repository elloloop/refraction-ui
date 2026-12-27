import 'package:example/layouts/workspace.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(1280, 900),
    RefractionThemeData? theme,
    WorkspaceLayoutState state = WorkspaceLayoutState.ready,
    bool viewer = false,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RefractionTheme(
        data: theme ?? RefractionThemeData.light(),
        child: MaterialApp(
          home: WorkspaceLayout(state: state, viewer: viewer),
        ),
      ),
    );
    await tester.pump();
  }

  Finder button(String label) => find.byWidgetPredicate(
    (widget) => widget is RefractionIconButton && widget.label == label,
  );
  bool enabled(WidgetTester tester, String label) =>
      tester.widget<RefractionIconButton>(button(label)).onPressed != null;
  Finder field(String label) => find.descendant(
    of: find.byWidgetPredicate(
      (widget) => widget is RefractionField && widget.label == label,
    ),
    matching: find.byType(EditableText),
  );
  String written(WidgetTester tester, String label) =>
      tester.widget<EditableText>(field(label)).controller.text;

  /// A step where it is drawn, not in the list at the side.
  Finder onCanvas(String name) => find.descendant(
    of: find.byType(RefractionInfiniteCanvas),
    matching: find.text(name),
  );

  final themes = {
    'light': RefractionThemeData.light(),
    'dark': RefractionThemeData.dark(),
  };
  for (final MapEntry(key: name, value: theme) in themes.entries) {
    for (final size in const [
      Size(390, 844),
      Size(800, 900),
      Size(1280, 900),
    ]) {
      for (final state in WorkspaceLayoutState.values) {
        testWidgets('${state.name} fits ${size.width} px in $name', (
          tester,
        ) async {
          await pump(tester, size: size, theme: theme, state: state);
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  testWidgets('shares the diagram with somebody', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();
    expect(find.text('Share “Returns process”'), findsOneWidget);

    await tester.enterText(field('Email'), 'sam');
    await tester.tap(find.text('Invite'));
    await tester.pumpAndSettle();
    expect(
      find.text('Write a full email address, like sam@example.com.'),
      findsOneWidget,
    );

    await tester.enterText(field('Email'), 'sam@example.com');
    await tester.tap(find.text('Invite'));
    await tester.pumpAndSettle();
    expect(find.text('sam@example.com'), findsOneWidget);
    expect(written(tester, 'Email'), '');
  });

  testWidgets('shows what is selected, and the diagram when nothing is', (
    tester,
  ) async {
    await pump(tester);
    expect(field('What it shows'), findsOneWidget);

    await tester.tap(onCanvas('Offer store credit'));
    await tester.pumpAndSettle();
    expect(written(tester, 'Name'), 'Offer store credit');

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(field('What it shows'), findsOneWidget);
  });

  testWidgets('saves each change by itself, and undoes it', (tester) async {
    await pump(tester);
    expect(find.text('Saved'), findsOneWidget);
    expect(enabled(tester, 'Undo'), isFalse);

    await tester.tap(onCanvas('Offer store credit'));
    await tester.pumpAndSettle();
    await tester.enterText(field('Name'), 'Offer a');
    await tester.enterText(field('Name'), 'Offer a voucher');
    await tester.pump();
    expect(onCanvas('Offer a voucher'), findsOneWidget);
    expect(find.text('Saving…'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Saved'), findsOneWidget);

    await tester.tap(button('Undo'));
    await tester.pump();
    expect(written(tester, 'Name'), 'Offer store credit');
    expect(enabled(tester, 'Undo'), isFalse);
  });

  testWidgets('deletes at once and can put it back', (tester) async {
    await pump(tester);
    await tester.tap(onCanvas('Offer store credit'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Delete'));
    await tester.tap(find.text('Delete'));
    await tester.pump();
    // Settling would wait until the message has gone.
    await tester.pump(const Duration(milliseconds: 500));
    expect(onCanvas('Offer store credit'), findsNothing);
    expect(find.text('“Offer store credit” deleted'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(onCanvas('Offer store credit'), findsOneWidget);
  });

  testWidgets('leaves single keys alone while somebody types', (tester) async {
    await pump(tester);
    bool adding() =>
        tester.widget<RefractionIconButton>(button('Add a step')).pressed!;

    await tester.tap(onCanvas('Offer store credit'));
    await tester.pumpAndSettle();
    await tester.showKeyboard(field('Name'));
    await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
    await tester.pump();
    expect(adding(), isFalse);

    await tester.tap(onCanvas('Store credit added'));
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await tester.tap(button('Add a step'));
    await tester.pump();
    expect(adding(), isTrue);
  });

  testWidgets('drags a step, as one change', (tester) async {
    await pump(tester);
    final before = tester.getCenter(onCanvas('Offer store credit'));
    await tester.drag(onCanvas('Offer store credit'), const Offset(80, 40));
    await tester.pumpAndSettle();
    final after = tester.getCenter(onCanvas('Offer store credit'));
    expect(after.dx, greaterThan(before.dx));

    await tester.tap(button('Undo'));
    await tester.pumpAndSettle();
    expect(tester.getCenter(onCanvas('Offer store credit')), before);
    expect(enabled(tester, 'Undo'), isFalse);
  });

  testWidgets('hides a panel and gives its room to the canvas', (tester) async {
    await pump(tester);
    double width() =>
        tester.getSize(find.byType(RefractionInfiniteCanvas)).width;
    final before = width();
    await tester.tap(button('Hide steps'));
    await tester.pumpAndSettle();
    expect(width(), greaterThan(before));
    expect(button('Show steps'), findsOneWidget);
  });

  testWidgets('starts an empty diagram with one press', (tester) async {
    await pump(tester, state: WorkspaceLayoutState.empty);
    await tester.tap(find.text('Add the first step'));
    await tester.pumpAndSettle();
    expect(onCanvas('Untitled step'), findsOneWidget);
    expect(
      tester.widget<EditableText>(field('Name')).focusNode.hasFocus,
      isTrue,
    );
  });

  testWidgets('opens after a failure when it is tried again', (tester) async {
    await pump(tester, state: WorkspaceLayoutState.error);
    expect(find.text('This diagram did not open'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(find.byType(RefractionSkeleton), findsWidgets);
    await tester.pump(const Duration(seconds: 1));
    expect(onCanvas('Offer store credit'), findsOneWidget);
  });

  testWidgets('shows a viewer what is there, and how to ask for more', (
    tester,
  ) async {
    await pump(tester, viewer: true);
    expect(find.text('View only'), findsOneWidget);
    expect(find.text('Share'), findsNothing);
    expect(button('Undo'), findsNothing);

    await tester.tap(onCanvas('Offer store credit'));
    await tester.pumpAndSettle();
    expect(find.text('Done by'), findsOneWidget);
    expect(find.text('Delete'), findsNothing);

    await tester.tap(find.text('Ask to edit'));
    await tester.pump();
    expect(find.text('Asked to edit'), findsOneWidget);
  });

  testWidgets('lets a phone look and comment, and says so', (tester) async {
    await pump(tester, size: const Size(390, 844));
    expect(find.text('View and comment'), findsOneWidget);
    expect(button('Add a step'), findsNothing);
    expect(button('Zoom in'), findsOneWidget);

    await tester.tap(onCanvas('Item as described?'));
    await tester.pumpAndSettle();
    expect(find.text('Warehouse'), findsOneWidget);
    await tester.enterText(
      find.byType(EditableText).last,
      'Two photos, please.',
    );
    await tester.ensureVisible(find.text('Send'));
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    expect(find.text('Two photos, please.'), findsOneWidget);
  });
}
