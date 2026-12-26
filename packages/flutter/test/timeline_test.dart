import 'package:flutter/material.dart';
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
    expect(find.bySemanticsLabel('Timeline'), findsOneWidget);
    expect(
      tester.getSemantics(find.text('Packed')),
      isSemantics(isSelected: true),
    );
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
}
