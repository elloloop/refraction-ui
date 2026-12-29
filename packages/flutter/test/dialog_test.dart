import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'opened.dart';
import 'theme_sweep.dart';

Future<void> _pump(
  WidgetTester tester,
  void Function(BuildContext context) open, {
  RefractionThemeData? data,
  bool still = false,
  Size size = const Size(800, 600),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      key: UniqueKey(),
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: still),
        child: RefractionTheme(
          data: data ?? RefractionThemeData.light(),
          child: app!,
        ),
      ),
      home: Scaffold(body: Opened(open)),
    ),
  );
  await tester.pump();
  if (!still) await tester.pumpAndSettle();
}

final _surface = find.descendant(
  of: find.byType(Dialog),
  matching: find.byWidgetPredicate(
    (widget) => widget is Material && widget.color != Colors.transparent,
  ),
);

Material _box(WidgetTester tester) => tester.widget<Material>(_surface.first);

Color _scrim(WidgetTester tester) => tester
    .widgetList<ModalBarrier>(find.byType(ModalBarrier))
    .map((barrier) => barrier.color)
    .nonNulls
    .last;

void main() {
  expectReadableInEveryTheme(
    'a dialog with its actions',
    () => Opened(
      (context) => RefractionDialog.show<void>(
        context: context,
        title: const Text('Delete the project?'),
        content: const Text('Its files and its history go with it.'),
        actions: [
          RefractionButton(
            variant: RefractionButtonVariant.outline,
            onPressed: () {},
            child: const Text('Cancel'),
          ),
          RefractionButton(
            variant: RefractionButtonVariant.destructive,
            onPressed: () {},
            child: const Text('Delete'),
          ),
        ],
      ),
    ),
  );

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    void open(BuildContext context, [RefractionDialogStyle? style]) =>
        RefractionDialog.show<void>(
          context: context,
          style: style,
          title: const Text('Title'),
          content: const Text('Content'),
        );

    await _pump(tester, open);
    final light = RefractionThemeData.light();
    expect(_box(tester).color, light.colors.popover);
    expect(
      _box(tester).shape,
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(light.radiusLg),
        side: BorderSide(color: light.colors.border),
      ),
    );

    final data = light.copyWith(
      componentStyles: const [
        RefractionDialogStyle(
          background: themed,
          borderRadius: BorderRadius.zero,
          borderWidth: 0,
          scrimColor: themed,
          titleStyle: TextStyle(fontSize: 31),
        ),
      ],
    );
    await _pump(tester, open, data: data);
    expect(_box(tester).color, themed);
    expect(_box(tester).shape, const RoundedRectangleBorder());
    expect(_scrim(tester), themed);

    await _pump(
      tester,
      (context) => open(
        context,
        const RefractionDialogStyle(
          background: own,
          titleStyle: TextStyle(color: own),
        ),
      ),
      data: data,
    );
    expect(_box(tester).color, own);
    expect(_box(tester).shape, const RoundedRectangleBorder());
    final title = tester.widget<RichText>(
      find.descendant(of: find.text('Title'), matching: find.byType(RichText)),
    );
    expect(title.text.style!.color, own);
    expect(title.text.style!.fontSize, 31);
  });

  testWidgets('the page behind it is dimmed in light and in dark', (
    tester,
  ) async {
    for (final MapEntry(key: name, value: data) in themeSweep.entries) {
      await _pump(
        tester,
        (context) => RefractionDialog.show<void>(
          context: context,
          title: const Text('Title'),
          content: const Text('Content'),
        ),
        data: data,
      );
      final scrim = _scrim(tester);
      expect(scrim.computeLuminance(), lessThan(0.1), reason: name);
      expect(scrim.a, inInclusiveRange(0.35, 0.8), reason: name);
    }
  });

  testWidgets('long text keeps a readable width and clear of the edges', (
    tester,
  ) async {
    void open(BuildContext context) => RefractionDialog.show<void>(
      context: context,
      title: const Text('Title'),
      content: Text('A long line of words. ' * 10),
    );
    await _pump(tester, open);
    expect(tester.getSize(_surface.first).width, 512);
    await _pump(tester, open, size: const Size(320, 600));
    expect(tester.getSize(_surface.first).width, 320 - 32);
    expect(tester.takeException(), isNull);
  });

  testWidgets('its buttons hug their text, and stack in a narrow window', (
    tester,
  ) async {
    void open(BuildContext context, String action) =>
        RefractionDialog.show<void>(
          context: context,
          title: const Text('Delete the project?'),
          content: const Text('Its files and its history go with it.'),
          actions: [
            for (final label in ['Cancel', action])
              RefractionButton(onPressed: () {}, child: Text(label)),
          ],
        );
    Rect button(String label) =>
        tester.getRect(find.widgetWithText(RefractionButton, label));

    await _pump(tester, (context) => open(context, 'Delete'));
    expect(button('Cancel').top, button('Delete').top);
    expect(button('Cancel').right, lessThan(button('Delete').left));
    for (final label in ['Cancel', 'Delete']) {
      expect(
        button(label).width,
        lessThan(tester.getSize(find.text(label)).width + 48),
      );
    }

    const long = 'Delete all the files and leave';
    await _pump(
      tester,
      (context) => open(context, long),
      size: const Size(360, 640),
    );
    // The main one is first, and both are as wide as the dialog.
    expect(button(long).bottom, lessThan(button('Cancel').top));
    // The window less the room around, the room inside and the two edges.
    expect(button(long).width, 360 - 32 - 48 - 2);
    expect(button('Cancel').width, button(long).width);
  });

  testWidgets('it says more under its title, and holds the content apart', (
    tester,
  ) async {
    void open(BuildContext context, {bool described = true}) =>
        RefractionDialog.show<void>(
          context: context,
          title: const Text('Edit profile'),
          description: described ? const Text('Everyone sees this.') : null,
          content: const Text('Name'),
          closeLabel: 'Done',
          style: const RefractionDialogStyle(foreground: Color(0xFF112233)),
        );
    TextStyle style(String text) => tester
        .widget<RichText>(
          find.descendant(of: find.text(text), matching: find.byType(RichText)),
        )
        .text
        .style!;
    double space(String above, String below) =>
        tester.getTopLeft(find.text(below)).dy -
        tester.getBottomLeft(find.text(above)).dy;

    await _pump(tester, open);
    final muted = RefractionThemeData.light().colors.mutedForeground;
    expect(style('Edit profile').fontSize, 18);
    expect(space('Edit profile', 'Everyone sees this.'), 6);
    expect(style('Everyone sees this.').color, muted);
    expect(space('Everyone sees this.', 'Name'), 20);
    expect(style('Name').color, const Color(0xFF112233));
    expect(find.text('Done'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Edit profile')).dx,
      tester.getTopLeft(find.text('Name')).dx,
    );

    await _pump(tester, open, size: const Size(360, 640));
    expect(tester.getCenter(find.text('Edit profile')).dx, 180);
    expect(tester.getCenter(find.text('Everyone sees this.')).dx, 180);

    // A text without a description is one.
    await _pump(
      tester,
      (context) => open(context, described: false),
      size: const Size(360, 640),
    );
    expect(
      tester
          .widget<DefaultTextStyle>(
            find
                .ancestor(
                  of: find.text('Name'),
                  matching: find.byType(DefaultTextStyle),
                )
                .first,
          )
          .textAlign,
      TextAlign.center,
    );
    expect(space('Edit profile', 'Name'), 6);
    expect(style('Name').color, muted);
  });

  testWidgets('its content scrolls when it is told to', (tester) async {
    await _pump(
      tester,
      (context) => RefractionDialog.show<void>(
        context: context,
        title: const Text('Terms'),
        content: const SizedBox(height: 2000, child: Text('First line')),
        scrollable: true,
      ),
    );
    expect(tester.takeException(), isNull);
    final line = tester.getTopLeft(find.text('First line')).dy;
    await tester.dragFrom(const Offset(400, 300), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('First line')).dy, lessThan(line - 200));
    expect(find.text('Close').hitTestable(), findsOneWidget);
  });

  testWidgets('a press beside it and Escape are ways out of their own', (
    tester,
  ) async {
    for (final (outside, escape) in [
      (true, null),
      (false, null),
      (true, false),
      (false, true),
    ]) {
      void open(BuildContext context) => RefractionDialog.show<void>(
        context: context,
        title: const Text('Title'),
        content: const Text('Content'),
        barrierDismissible: outside,
        closeOnEscape: escape,
      );
      Matcher shown(bool closes) => closes ? findsNothing : findsOneWidget;
      await _pump(tester, open);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.text('Title'), shown(outside), reason: '$outside $escape');

      await _pump(tester, open);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(
        find.text('Title'),
        shown(escape ?? true),
        reason: '$outside $escape',
      );
    }
  });

  testWidgets('its style sets how long it takes to appear', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, app) =>
            RefractionTheme(data: RefractionThemeData.light(), child: app!),
        home: Scaffold(
          body: Opened(
            (context) => RefractionDialog.show<void>(
              context: context,
              title: const Text('Title'),
              style: const RefractionDialogStyle(
                duration: Duration(seconds: 2),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Title'), findsOneWidget);
  });

  testWidgets('it is there at once when the system asks for less motion', (
    tester,
  ) async {
    void open(BuildContext context) => RefractionDialog.show<void>(
      context: context,
      title: const Text('Title'),
      content: const Text('Content'),
    );
    await _pump(tester, open, still: true);
    expect(tester.hasRunningAnimations, isFalse);
    expect(find.text('Title'), findsOneWidget);
  });

  testWidgets('the action given by default closes it', (tester) async {
    await _pump(
      tester,
      (context) => RefractionDialog.show<void>(
        context: context,
        title: const Text('Title'),
        content: const Text('Content'),
      ),
    );
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Title'), findsNothing);
  });

  testWidgets('a screen reader has its description beside its content', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      (context) => RefractionDialog.show<void>(
        context: context,
        title: const Text('Edit profile'),
        description: const Text('Everyone sees this.'),
        content: const RefractionInput(placeholder: 'Name'),
      ),
    );
    expect(find.semantics.byLabel('Everyone sees this.'), findsOne);
    handle.dispose();
  });

  testWidgets('a form under a title stands apart from it, as any content', (
    tester,
  ) async {
    void open(BuildContext context) => RefractionDialog.show<void>(
      context: context,
      title: const Text('Edit profile'),
      content: const SizedBox(key: Key('form'), height: 40),
    );
    await _pump(tester, open);
    expect(
      tester.getTopLeft(find.byKey(const Key('form'))).dy -
          tester.getBottomLeft(find.text('Edit profile')).dy,
      20,
    );
    await _pump(tester, open, size: const Size(360, 640));
    expect(tester.getCenter(find.text('Edit profile')).dx, 180);
  });

  testWidgets('content taller than the window scrolls by itself', (
    tester,
  ) async {
    await _pump(
      tester,
      (context) => RefractionDialog.show<void>(
        context: context,
        title: const Text('Terms'),
        content: const SizedBox(height: 2000, child: Text('First line')),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Close').hitTestable(), findsOneWidget);
  });
}
