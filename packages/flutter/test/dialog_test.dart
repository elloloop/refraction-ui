import 'package:flutter/material.dart';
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
      expect(scrim.a, inInclusiveRange(0.4, 0.8), reason: name);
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

  testWidgets('its buttons hug their text, and stack where there is no room', (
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
    expect(button('Cancel').bottom, lessThan(button(long).top));
    expect(button('Cancel').right, button(long).right);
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
}
