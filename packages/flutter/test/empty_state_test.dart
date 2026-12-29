import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

void main() {
  Widget page(Widget child, {RefractionThemeData? data}) => MaterialApp(
    home: RefractionTheme(
      data: data ?? RefractionThemeData.light(),
      child: Scaffold(body: Center(child: child)),
    ),
  );

  BoxDecoration? boxOf(WidgetTester tester) =>
      tester
              .widget<Container>(
                find
                    .descendant(
                      of: find.byType(RefractionEmptyState),
                      matching: find.byType(Container),
                    )
                    .first,
              )
              .decoration
          as BoxDecoration?;

  testWidgets('the icon is in the readable shade of its tone', (tester) async {
    final colors = RefractionThemeData.light().colors;
    for (final (tone, color) in [
      (RefractionEmptyStateTone.neutral, colors.mutedForeground),
      (RefractionEmptyStateTone.success, colors.successText),
      (RefractionEmptyStateTone.warning, colors.warningText),
      (RefractionEmptyStateTone.danger, colors.destructiveText),
    ]) {
      await tester.pumpWidget(
        page(
          RefractionEmptyState(
            icon: const Icon(Icons.inbox_outlined),
            tone: tone,
            title: const Text('Nothing here'),
          ),
        ),
      );
      final icon = tester.element(find.byIcon(Icons.inbox_outlined));
      expect(IconTheme.of(icon).color, color);
    }
  });

  testWidgets('only a bordered one has a surface', (tester) async {
    await tester.pumpWidget(
      page(const RefractionEmptyState(title: Text('Nothing here'))),
    );
    expect(boxOf(tester), isNull);
    await tester.pumpWidget(
      page(const RefractionConfirmationCard(title: Text('Check your email'))),
    );
    expect(boxOf(tester)!.border, isNotNull);
  });

  testWidgets('its actions are as wide as their words, and its text is no '
      'wider than can be read', (tester) async {
    await tester.pumpWidget(
      page(
        RefractionEmptyState(
          title: const Text('Nothing here'),
          description: Text('word ' * 60),
          actions: [
            RefractionButton(onPressed: () {}, child: const Text('Refresh')),
            RefractionButton(onPressed: () {}, child: const Text('Back')),
          ],
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(RefractionButton).first).width,
      lessThan(200),
    );
    expect(
      tester.getTopLeft(find.byType(RefractionButton).first).dy,
      tester.getTopLeft(find.byType(RefractionButton).last).dy,
    );
    expect(
      tester.getSize(find.text('word ' * 60)).width,
      lessThanOrEqualTo(416),
    );
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    final data = RefractionThemeData.light().copyWith(
      componentStyles: const [
        RefractionEmptyStateStyle(
          background: themed,
          borderRadius: BorderRadius.zero,
          iconColor: themed,
        ),
      ],
    );
    for (final (style, color) in [
      (null, themed),
      (const RefractionEmptyStateStyle(background: own), own),
    ]) {
      await tester.pumpWidget(
        page(
          RefractionConfirmationCard(
            icon: const Icon(Icons.mark_email_read_outlined),
            title: const Text('Check your email'),
            style: style,
          ),
          data: data,
        ),
      );
      expect(boxOf(tester)!.color, color);
      expect(boxOf(tester)!.borderRadius, BorderRadius.zero);
      final icon = tester.element(find.byIcon(Icons.mark_email_read_outlined));
      expect(IconTheme.of(icon).color, themed);
    }
  });

  testWidgets('its title is a heading of the level that fits the page, and its '
      'icon says nothing', (tester) async {
    final handle = tester.ensureSemantics();
    Future<void> show(Widget child) => tester.pumpWidget(page(child));
    await show(
      const RefractionEmptyState(
        icon: Icon(Icons.inbox_outlined, semanticLabel: 'Inbox'),
        title: Text('No messages yet'),
        description: Text('They show up here.'),
      ),
    );
    final title = tester.getSemantics(find.text('No messages yet'));
    expect(title, isSemantics(label: 'No messages yet', isHeader: true));
    expect(title.headingLevel, 3);
    expect(find.semantics.byLabel('They show up here.'), findsOne);
    expect(find.bySemanticsLabel(RegExp('Inbox')), findsNothing);
    await show(
      const RefractionEmptyState(
        title: Text('Page not found'),
        headingLevel: 1,
      ),
    );
    expect(tester.getSemantics(find.text('Page not found')).headingLevel, 1);
    await show(
      const RefractionConfirmationCard(
        title: Text('Check your email'),
        headingLevel: 2,
      ),
    );
    expect(tester.getSemantics(find.text('Check your email')).headingLevel, 2);
    handle.dispose();
  });

  testWidgets('a style corrects one tone and leaves the others', (
    tester,
  ) async {
    const lime = Color(0xFF335500);
    const own = Color(0xFF112233);
    final colors = RefractionThemeData.light().colors;
    final data = RefractionThemeData.light().copyWith(
      componentStyles: const [
        RefractionEmptyStateStyle(
          iconSize: 30,
          tones: {
            RefractionEmptyStateTone.success: RefractionEmptyStateStyle(
              iconColor: lime,
            ),
          },
        ),
      ],
    );
    for (final (tone, style, color) in [
      (RefractionEmptyStateTone.success, null, lime),
      (RefractionEmptyStateTone.warning, null, colors.warningText),
      // What this one is given wins over the theme's word for its tone.
      (
        RefractionEmptyStateTone.success,
        const RefractionEmptyStateStyle(iconColor: own),
        own,
      ),
    ]) {
      await tester.pumpWidget(
        page(
          RefractionEmptyState(
            icon: const Icon(Icons.check),
            tone: tone,
            title: const Text('All caught up'),
            style: style,
          ),
          data: data,
        ),
      );
      final icon = IconTheme.of(tester.element(find.byIcon(Icons.check)));
      expect(icon.color, color);
      expect(icon.size, 30);
    }
  });

  expectReadableInEveryTheme(
    'every tone',
    () => Column(
      children: [
        for (final tone in RefractionEmptyStateTone.values)
          for (final bordered in [false, true])
            RefractionEmptyState(
              icon: const Icon(Icons.inbox_outlined),
              tone: tone,
              bordered: bordered,
              title: const Text('No messages yet'),
              description: const Text('New conversations will show up here.'),
              actions: [
                RefractionButton(
                  onPressed: () {},
                  child: const Text('Write a message'),
                ),
              ],
            ),
      ],
    ),
    size: const Size(900, 2400),
  );

  testWidgets('a screen reader takes the buttons from the right in a '
      'right-to-left part of a page', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      page(
        Directionality(
          textDirection: TextDirection.rtl,
          child: RefractionEmptyState(
            title: const Text('No messages'),
            actions: [
              RefractionButton(onPressed: () {}, child: const Text('Write')),
              RefractionButton(onPressed: () {}, child: const Text('Refresh')),
            ],
          ),
        ),
      ),
    );
    final read = tester.semantics
        .simulatedAccessibilityTraversal()
        .map((node) => node.label)
        .toList();
    expect(read.indexOf('Write'), lessThan(read.indexOf('Refresh')));
    semantics.dispose();
  });

  testWidgets('fills the width there is, and shares a title between its lines', (
    tester,
  ) async {
    const title =
        'There are no results that match every one of the filters you have chosen';
    Widget at(Widget child) => MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(body: child),
      ),
    );
    await tester.pumpWidget(
      at(
        const Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 390,
            child: Align(
              alignment: Alignment.topLeft,
              child: RefractionEmptyState(title: Text(title)),
            ),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(RefractionEmptyState)).width, 390);
    final words = tester.renderObject<RenderParagraph>(find.text(title));
    expect(words.size.width, lessThan(342));
    // In a row it has no width to fill.
    await tester.pumpWidget(
      at(const Row(children: [RefractionEmptyState(title: Text('None'))])),
    );
    expect(tester.takeException(), isNull);
  });
}
