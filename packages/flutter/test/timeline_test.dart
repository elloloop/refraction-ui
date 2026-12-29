import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'choice_helper.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  group('RefractionTimeline Tests', () {
    final List<RefractionTimelineItemData> testItems = const [
      RefractionTimelineItemData(
        id: '1',
        title: 'Event One',
        time: '10:00 AM',
        description: 'First event description',
        status: RefractionTimelineItemStatus.done,
      ),
      RefractionTimelineItemData(
        id: '2',
        title: 'Event Two',
        time: '11:00 AM',
        status: RefractionTimelineItemStatus.current,
      ),
      RefractionTimelineItemData(
        id: '3',
        title: 'Event Three',
        status: RefractionTimelineItemStatus.upcoming,
      ),
    ];

    testWidgets('Renders items vertically with all texts', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: Scaffold(
              body: RefractionTimeline(
                items: testItems,
                orientation: RefractionTimelineOrientation.vertical,
              ),
            ),
          ),
        ),
      );

      // Verify all titles are rendered
      expect(find.text('Event One'), findsOneWidget);
      expect(find.text('Event Two'), findsOneWidget);
      expect(find.text('Event Three'), findsOneWidget);

      // Verify time strings
      expect(find.text('10:00 AM'), findsOneWidget);
      expect(find.text('11:00 AM'), findsOneWidget);

      // Verify description
      expect(find.text('First event description'), findsOneWidget);
    });

    testWidgets('Renders items horizontally', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: Scaffold(
              body: RefractionTimeline(
                items: testItems,
                orientation: RefractionTimelineOrientation.horizontal,
              ),
            ),
          ),
        ),
      );

      // Verify titles are rendered in horizontal mode
      expect(find.text('Event One'), findsOneWidget);
      expect(find.text('Event Two'), findsOneWidget);
      expect(find.text('Event Three'), findsOneWidget);
    });

    testWidgets('Uses custom renderItem when provided', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: Scaffold(
              body: RefractionTimeline(
                items: testItems,
                renderItem: (context, item, index, isLast) {
                  return Text('Custom ${item.title}');
                },
              ),
            ),
          ),
        ),
      );

      expect(find.text('Custom Event One'), findsOneWidget);
      expect(find.text('Custom Event Two'), findsOneWidget);
      expect(find.text('Custom Event Three'), findsOneWidget);
      expect(
        find.text('Event One'),
        findsNothing,
      ); // Overridden by custom builder
    });
  });

  const events = [
    RefractionTimelineItemData(
      id: 'a',
      time: '09:00',
      title: 'Ordered',
      description: 'We have your order.',
      status: RefractionTimelineItemStatus.done,
    ),
    RefractionTimelineItemData(
      id: 'b',
      time: '11:30',
      title: 'Packed',
      status: RefractionTimelineItemStatus.current,
    ),
    RefractionTimelineItemData(
      id: 'c',
      title: 'Delivered',
      status: RefractionTimelineItemStatus.upcoming,
    ),
    RefractionTimelineItemData(id: 'd', title: 'Reviewed'),
  ];

  expectReadableInEveryTheme(
    'a timeline',
    () => const Column(
      children: [
        RefractionTimeline(items: events),
        RefractionTimeline(
          items: events,
          orientation: RefractionTimelineOrientation.horizontal,
        ),
      ],
    ),
  );

  testWidgets('the line is colored as far as the events are done', (
    tester,
  ) async {
    final colors = RefractionThemeData.minimalLight().colors;
    for (final orientation in RefractionTimelineOrientation.values) {
      await tester.pumpWidget(
        themed(
          RefractionTimeline(items: events, orientation: orientation),
          width: 700,
        ),
      );
      final lines = [
        for (final box in drawnBoxes(tester))
          if (look(box) case BoxDecoration(
            shape: BoxShape.rectangle,
            :final color,
          ))
            color,
      ];
      // Side by side, each event draws its half of the line.
      expect(
        lines,
        orientation == RefractionTimelineOrientation.vertical
            ? [colors.primary, colors.border, colors.border]
            : [
                colors.primary,
                colors.primary,
                colors.border,
                colors.border,
                colors.border,
                colors.border,
              ],
      );
    }
  });

  testWidgets('the current event stands out, also to a screen reader', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(const RefractionTimeline(items: events), width: 400),
    );
    expect(drawnBoxes(tester).where((box) => ring(box) != null), hasLength(1));
    expect(find.bySemanticsLabel('Timeline'), findsNothing);
    expect(
      tester.getSemantics(find.text('Packed')).parent,
      isSemantics(isSelected: true),
    );
    semantics.dispose();
  });

  testWidgets('side by side, events share the width, or scroll', (
    tester,
  ) async {
    Widget timeline(double width, {RefractionTimelineStyle? style}) => themed(
      RefractionTimeline(
        items: events,
        orientation: RefractionTimelineOrientation.horizontal,
        style: style,
      ),
      width: width,
    );
    double step() =>
        tester.getCenter(find.text('Packed')).dx -
        tester.getCenter(find.text('Ordered')).dx;

    await tester.pumpWidget(timeline(700));
    expect(step(), 175);
    await tester.pumpWidget(timeline(300));
    expect(step(), 120);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(
      timeline(300, style: const RefractionTimelineStyle(itemWidth: 160)),
    );
    expect(step(), 160);
  });

  testWidgets('draws some events your way and the others as usual', (
    tester,
  ) async {
    for (final orientation in RefractionTimelineOrientation.values) {
      await tester.pumpWidget(
        themed(
          RefractionTimeline(
            items: events,
            orientation: orientation,
            renderItem: (context, item, index, isLast) => index == 1
                ? const Text('Mine')
                : RefractionTimelineItem(
                    item: item,
                    previous: index == 0 ? null : events[index - 1],
                    isLast: isLast,
                    orientation: orientation,
                  ),
          ),
          width: 700,
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Mine'), findsOneWidget);
      expect(find.text('Packed'), findsNothing);
      expect(find.text('Delivered'), findsOneWidget);
    }
  });

  testWidgets('tells a screen reader your name for the list', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(
        const RefractionTimeline(items: events, semanticLabel: 'Your order'),
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Your order')).role,
      SemanticsRole.list,
    );
    expect(find.bySemanticsLabel('Timeline'), findsNothing);
    semantics.dispose();
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const brand = Color(0xFF445566);
    final data = RefractionThemeData.light().copyWith(
      componentStyles: const [
        RefractionTimelineStyle(
          titleColor: brand,
          markerSize: 16,
          statuses: {
            RefractionTimelineItemStatus.done: RefractionTimelineStyle(
              markerBackground: brand,
            ),
          },
        ),
      ],
    );
    Color? ink() => tester.widget<Text>(find.text('Ordered')).style?.color;
    Finder marker() => find.byType(AnimatedContainer).first;

    await tester.pumpWidget(
      themed(const RefractionTimeline(items: events), theme: data),
    );
    expect(ink(), brand);
    expect(tester.getSize(marker()), const Size(16, 16));
    expect(look(tester.widget(marker())).color, brand);

    await tester.pumpWidget(
      themed(
        const RefractionTimeline(
          items: events,
          style: RefractionTimelineStyle(
            titleColor: own,
            markerBackground: own,
          ),
        ),
        theme: data,
      ),
    );
    await tester.pumpAndSettle();
    expect(ink(), own);
    expect(tester.getSize(marker()), const Size(16, 16));
    expect(look(tester.widget(marker())).color, own);

    final plain = RefractionThemeData.light();
    await tester.pumpWidget(
      themed(const RefractionTimeline(items: events), theme: plain),
    );
    await tester.pumpAndSettle();
    expect(ink(), plain.colors.foreground);
    expect(look(tester.widget(marker())).color, plain.colors.primary);
  });

  test('gap is the old name of markerGap', () {
    // ignore: deprecated_member_use_from_same_package
    const old = RefractionTimelineStyle(gap: 20);
    expect(old.markerGap, 20);
    expect(const RefractionTimelineStyle().merge(old).markerGap, 20);
  });

  testWidgets('the list has no name of its own, and lines are 20 high', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.light(),
          child: const Scaffold(
            body: RefractionTimeline(
              items: [
                RefractionTimelineItemData(
                  id: '1',
                  title: 'Shipped',
                  time: '10:00',
                ),
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Timeline'), findsNothing);
    expect(find.bySemanticsLabel('Shipped'), findsOneWidget);
    expect(find.bySemanticsLabel('10:00'), findsOneWidget);
    expect(tester.getSize(find.text('Shipped')).height, 20);
    expect(tester.getSize(find.text('10:00')).height, 20);
    semantics.dispose();
  });

  testWidgets('the keyboard scrolls events that do not fit side by side', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.light(),
          child: Scaffold(
            body: SizedBox(
              width: 200,
              child: RefractionTimeline(
                orientation: RefractionTimelineOrientation.horizontal,
                items: [
                  for (var i = 0; i < 6; i++)
                    RefractionTimelineItemData(id: '$i', title: 'Event $i'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable).last)
        .position;
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(position.pixels, greaterThan(0));
  });

  testWidgets('the words can be selected', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: const Scaffold(
            body: RefractionTimeline(
              items: [RefractionTimelineItemData(id: '1', title: 'A')],
            ),
          ),
        ),
      ),
    );
    expect(find.byType(SelectionArea), findsOneWidget);
  });

  testWidgets('events that share an id are both drawn, side by side or not', (
    tester,
  ) async {
    for (final orientation in RefractionTimelineOrientation.values) {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.minimalLight(),
            child: Scaffold(
              body: RefractionTimeline(
                orientation: orientation,
                items: const [
                  RefractionTimelineItemData(id: 'a', title: 'First'),
                  RefractionTimelineItemData(id: 'a', title: 'Second'),
                ],
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('First'), findsOneWidget);
      expect(find.text('Second'), findsOneWidget);
    }
  });

  testWidgets('a long word at large text stays in a narrow room', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: const MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(2)),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Scaffold(
                body: SizedBox(
                  width: 320,
                  child: RefractionTimeline(
                    items: [
                      RefractionTimelineItemData(
                        id: 'a',
                        title: 'Pneumonoultramicroscopicsilicovolcanoconiosis',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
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
              body: RefractionTimeline(
                items: [RefractionTimelineItemData(id: 'a', title: 'A')],
              ),
            ),
          ),
        ),
      ),
    );
    final durations = tester
        .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
        .map((animated) => animated.duration);
    expect(durations, isNotEmpty);
    expect(durations, everyElement(Duration.zero));
  });
}
