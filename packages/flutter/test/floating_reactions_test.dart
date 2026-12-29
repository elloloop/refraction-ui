import 'package:flutter/semantics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'widget_test_helper.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(body: SizedBox(width: 500, height: 500, child: child)),
      ),
    );
  }

  testWidgets('RefractionFloatingReactions renders active reactions', (
    WidgetTester tester,
  ) async {
    final reactions = [
      const RefractionFloatingReaction(id: '1', emoji: '👋', lane: 0),
      const RefractionFloatingReaction(id: '2', emoji: '❤️', lane: 2),
    ];

    await tester.pumpWidget(
      buildTestApp(RefractionFloatingReactions(reactions: reactions, lanes: 5)),
    );

    // Emojis should be found on the screen
    expect(find.text('👋'), findsOneWidget);
    expect(find.text('❤️'), findsOneWidget);

    // Let the animations run forward
    await tester.pump(const Duration(seconds: 1));

    // The widgets should still be present but their positions/opacities have updated
    expect(find.text('👋'), findsOneWidget);
    expect(find.text('❤️'), findsOneWidget);
  });

  double opacity(WidgetTester tester) => tester
      .widget<FadeTransition>(
        find
            .ancestor(
              of: find.text('👋'),
              matching: find.byType(FadeTransition),
            )
            .first,
      )
      .opacity
      .value;

  Widget overlay({
    int lane = 0,
    double width = 500,
    bool still = false,
    RefractionFloatingReactionsStyle? style,
  }) => buildTestApp(
    MediaQuery(
      data: MediaQueryData(disableAnimations: still),
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: width,
          height: 400,
          child: RefractionFloatingReactions(
            reactions: [
              RefractionFloatingReaction(id: '1', emoji: '👋', lane: lane),
            ],
            style: style,
          ),
        ),
      ),
    ),
  );

  testWidgets('it stands in the middle of its lane, and none is cut', (
    tester,
  ) async {
    for (final (lane, middle) in [(0, 50.0), (2, 250.0), (4, 450.0)]) {
      await tester.pumpWidget(overlay(lane: lane));
      expect(tester.getCenter(find.text('👋')).dx, closeTo(middle, 0.5));
    }
    await tester.pumpWidget(overlay(width: 60));
    expect(tester.getCenter(find.text('👋')).dx, closeTo(16, 0.5));
  });

  testWidgets('it rises over most of the overlay, and fades at the end', (
    tester,
  ) async {
    await tester.pumpWidget(overlay());
    final start = tester.getBottomLeft(find.text('👋')).dy;
    expect(start, 384, reason: '16 above the edge');
    expect(opacity(tester), 1);
    await tester.pump(const Duration(milliseconds: 2400));
    expect(opacity(tester), closeTo(1, 0.01));
    await tester.pump(const Duration(milliseconds: 600));
    expect(opacity(tester), 0);
    expect(
      tester.getBottomLeft(find.text('👋')).dy,
      closeTo(start - 0.8 * 400, 0.5),
    );
  });

  testWidgets('for a reader who wants less motion it stays, and is seen', (
    tester,
  ) async {
    await tester.pumpWidget(overlay(still: true));
    final start = tester.getTopLeft(find.text('👋'));
    await tester.pump(const Duration(seconds: 2));
    expect(tester.getTopLeft(find.text('👋')), start);
    expect(opacity(tester), 1);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.getTopLeft(find.text('👋')), start);
    expect(opacity(tester), 0);
  });

  testWidgets('it fades as the web does, easing out', (tester) async {
    await tester.pumpWidget(overlay());
    await tester.pump(const Duration(milliseconds: 2700));
    expect(opacity(tester), closeTo(1 - Curves.easeOut.transform(0.5), 0.01));
  });

  testWidgets('a screen reader hears what arrives', (tester) async {
    await tester.pumpWidget(overlay());
    expect(
      tester.getSemantics(find.text('👋')),
      isSemantics(label: '👋', isLiveRegion: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Reactions')).role,
      SemanticsRole.status,
    );
    await tester.pumpWidget(
      buildTestApp(
        const RefractionFloatingReactions(
          reactions: [],
          semanticLabel: 'Réactions',
        ),
      ),
    );
    expect(find.bySemanticsLabel('Réactions'), findsOneWidget);
  });

  testWidgets('a reader who wants less motion hears what arrives as well', (
    tester,
  ) async {
    await tester.pumpWidget(overlay(still: true));
    expect(
      tester.getSemantics(find.text('👋')),
      isSemantics(label: '👋', isLiveRegion: true),
    );
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('a burst holds still in its lane, and is not read', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionReactionBurst(
          emoji: '👋',
          lane: 1,
          lanes: 4,
          style: RefractionFloatingReactionsStyle(size: 40, offset: 20),
        ),
      ),
    );
    final place = tester.getRect(find.text('👋'));
    expect(place.center.dx, closeTo(187.5, 0.5));
    expect(place.bottom, 480);
    await tester.pump(const Duration(seconds: 3));
    expect(tester.getRect(find.text('👋')), place);
    expect(
      find.descendant(
        of: find.byType(RefractionReactionBurst),
        matching: find.byType(FadeTransition),
      ),
      findsNothing,
    );
    expect(find.bySemanticsLabel('👋'), findsNothing);
  });

  testWidgets('a controller takes a reaction off when it has faded', (
    tester,
  ) async {
    final controller = RefractionFloatingReactionsController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      buildTestApp(
        ListenableBuilder(
          listenable: controller,
          builder: (context, _) =>
              RefractionFloatingReactions(reactions: controller.reactions),
        ),
      ),
    );
    controller.emit('👋', lane: 2);
    await tester.pump(const Duration(seconds: 1));
    controller
      ..emit('❤️')
      ..emit('🎉', id: 'party');
    await tester.pump();
    expect(controller.reactions.map((one) => one.lane), [2, 0, 0]);
    expect({for (final one in controller.reactions) one.id}, hasLength(3));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('👋'), findsNothing);
    expect(find.text('❤️'), findsOneWidget);

    controller.emit('🎉', id: 'party');
    expect(controller.reactions, hasLength(2), reason: 'it came twice');
    controller.clear();
    await tester.pump();
    expect(find.text('🎉'), findsNothing);
  });

  testWidgets('a controller that is thrown away leaves nothing running', (
    tester,
  ) async {
    // The test fails with a timer that is still pending.
    RefractionFloatingReactionsController()
      ..emit('👋')
      ..dispose();
  });

  testWidgets('its style beats the theme style, which beats the default', (
    tester,
  ) async {
    Future<double?> size(
      List<RefractionComponentStyle<dynamic>> styles, [
      RefractionFloatingReactionsStyle? style,
    ]) async {
      await tester.pumpWidget(
        themed(
          theme: RefractionThemeData.light().copyWith(componentStyles: styles),
          SizedBox(
            height: 300,
            child: RefractionFloatingReactions(
              reactions: const [
                RefractionFloatingReaction(id: '1', emoji: '👋'),
              ],
              style: style,
            ),
          ),
        ),
      );
      return tester.widget<Text>(find.text('👋')).style!.fontSize;
    }

    expect(await size([]), 32);
    const theme = RefractionFloatingReactionsStyle(size: 48);
    expect(await size([theme]), 48);
    expect(
      await size([theme], const RefractionFloatingReactionsStyle(size: 64)),
      64,
    );
  });
}
