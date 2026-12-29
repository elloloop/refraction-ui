import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'choice_helper.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  testWidgets('as tabs it is a tab bar with one tab selected', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(
        RefractionSegmentedControl<int>(
          tabs: true,
          value: 2,
          onChanged: (_) {},
          items: const [
            RefractionSegmentedControlItem(value: 1, label: 'Trending'),
            RefractionSegmentedControlItem(value: 2, label: 'Favourites'),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final tab = tester.getSemantics(find.bySemanticsLabel('Favourites'));
    expect(tab.role, SemanticsRole.tab);
    expect(tab.flagsCollection.isSelected.toBoolOrNull(), isTrue);
    semantics.dispose();
  });

  testWidgets('as tabs with no segments it is no empty tab bar', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(const RefractionSegmentedControl<int>(tabs: true, items: [])),
    );
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  final finder = find.byType(RefractionSegmentedControl<String>);

  Widget control({
    List<String> labels = const ['Day', 'Week', 'Month'],
    String? value = 'Week',
    ValueChanged<String>? onChanged,
    Set<String> disabled = const {},
    String? semanticLabel,
    RefractionSegmentedControlSize size = RefractionSegmentedControlSize.md,
    RefractionSegmentedControlStyle? style,
  }) => RefractionSegmentedControl<String>(
    value: value,
    onChanged: onChanged,
    size: size,
    semanticLabel: semanticLabel,
    style: style,
    items: [
      for (final label in labels)
        RefractionSegmentedControlItem(
          value: label,
          label: label,
          disabled: disabled.contains(label),
        ),
    ],
  );

  /// Where the segment of [label] lies in the control.
  Rect segment(WidgetTester tester, String label) => tester
      .getRect(
        find
            .ancestor(
              of: find.text(label),
              matching: find.byType(AnimatedContainer),
            )
            .first,
      )
      .shift(-tester.getTopLeft(finder));

  expectReadableInEveryTheme(
    'every segmented control size',
    () => Column(
      children: [
        for (final size in RefractionSegmentedControlSize.values)
          control(size: size),
      ],
    ),
  );

  testWidgets('the selected segment is lighter than its track in every theme', (
    tester,
  ) async {
    for (final MapEntry(key: name, value: data) in themeSweep.entries) {
      await tester.pumpWidget(themed(control(), theme: data));
      await tester.pumpAndSettle();
      expect(
        look(drawnBox(tester, find.text('Week'))).color!.computeLuminance(),
        greaterThan(data.colors.muted.computeLuminance()),
        reason: name,
      );
    }
  });

  testWidgets('is a group of radios, each with its name once', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(themed(control()));
    expect(tester.getSemantics(finder).role, SemanticsRole.radioGroup);
    for (final (label, checked) in [('Day', false), ('Week', true)]) {
      expect(
        tester.getSemantics(find.bySemanticsLabel(label)),
        isSemantics(
          label: label,
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: checked,
          hasTapAction: true,
          isFocusable: true,
        ),
      );
    }
    handle.dispose();
  });

  testWidgets('Tab stops at it once, at the selected segment', (tester) async {
    await tester.pumpWidget(themed(control()));
    await press(tester, LogicalKeyboardKey.tab);
    expect(ring(drawnBox(tester, find.text('Week'))), isNotNull);
    expect(ring(drawnBox(tester, find.text('Day'))), isNull);
    // There is nothing after it, so Tab comes around to the same one.
    await press(tester, LogicalKeyboardKey.tab);
    expect(ring(drawnBox(tester, find.text('Week'))), isNotNull);
  });

  testWidgets('an arrow goes the way it points, also right to left', (
    tester,
  ) async {
    final chosen = <String>[];
    await tester.pumpWidget(
      themed(control(onChanged: chosen.add), direction: TextDirection.rtl),
    );
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(chosen, ['Day']);
  });

  testWidgets('a press shows no focus ring, and the arrow keys go on from '
      'it', (tester) async {
    await tester.pumpWidget(themed(control(value: null)));
    await tester.tap(find.text('Week'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(ring(drawnBox(tester, find.text('Week'))), isNull);
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(ring(drawnBox(tester, find.text('Month'))), isNotNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a segment takes its outline beside its padding, as on the web', (
    tester,
  ) async {
    await tester.pumpWidget(themed(control()));
    final data = RefractionThemeData.minimalLight();
    final words = tester.getSize(find.text('Week')).width;
    expect(
      segment(tester, 'Week').width,
      words + 2 * data.spacingMd + 2 * data.borderWidth,
    );
  });

  testWidgets('selecting moves nothing', (tester) async {
    await tester.pumpWidget(themed(control(value: 'Day')));
    final before = [
      for (final label in ['Day', 'Week', 'Month']) segment(tester, label),
    ];
    await tester.pumpWidget(themed(control(value: 'Month')));
    await tester.pumpAndSettle();
    expect([
      for (final label in ['Day', 'Week', 'Month']) segment(tester, label),
    ], before);
  });

  testWidgets('the segments share the room of a wide place', (tester) async {
    await tester.pumpWidget(themed(control()));
    final natural = tester.getSize(finder).width;
    final day = segment(tester, 'Day').width;
    await tester.pumpWidget(
      themed(SizedBox(width: natural + 90, child: control())),
    );
    await tester.pumpAndSettle();
    expect(segment(tester, 'Day').width, day + 30);
    expect(segment(tester, 'Month').right, natural + 90 - 4);
  });

  testWidgets('a narrow place scrolls to the segment that has the focus', (
    tester,
  ) async {
    const labels = ['All', 'Assigned to me', 'Waiting on me'];
    await tester.pumpWidget(themed(control(labels: labels, value: 'All')));
    final natural = [for (final label in labels) segment(tester, label).width];
    await tester.pumpWidget(
      themed(control(labels: labels, value: 'All'), width: 260),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(finder).width, 260);
    // No label is cut short.
    expect([for (final label in labels) segment(tester, label).width], natural);
    expect(segment(tester, labels.last).right, greaterThan(260));
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.end);
    await tester.pumpAndSettle();
    expect(segment(tester, labels.last).right, lessThanOrEqualTo(260));
  });

  testWidgets('shares anew when its place grows', (tester) async {
    await tester.pumpWidget(themed(control()));
    final natural = tester.getSize(finder).width;
    for (final more in [0, 30, 90]) {
      await tester.pumpWidget(
        themed(SizedBox(width: natural + more, child: control())),
      );
      await tester.pumpAndSettle();
      expect(segment(tester, 'Month').right, natural + more - 4);
    }
  });

  testWidgets('has room between the segments', (tester) async {
    await tester.pumpWidget(themed(control()));
    expect(segment(tester, 'Week').left - segment(tester, 'Day').right, 4);
    await tester.pumpWidget(themed(control(), direction: TextDirection.rtl));
    expect(segment(tester, 'Day').left - segment(tester, 'Week').right, 4);
    await tester.pumpWidget(
      themed(
        control(
          style: RefractionSegmentedControlStyle(
            segmentGap: 10,
            segmentBorderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(segment(tester, 'Week').left - segment(tester, 'Day').right, 10);
    expect(
      look(drawnBox(tester, find.text('Week'))).borderRadius,
      BorderRadius.circular(3),
    );
  });

  testWidgets('a disabled segment is faded, and the keys pass it', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final chosen = <String>[];
    double opacity(String label) => tester
        .widget<Opacity>(
          find.ancestor(of: find.text(label), matching: find.byType(Opacity)),
        )
        .opacity;
    await tester.pumpWidget(
      themed(control(value: 'Day', disabled: {'Week'}, onChanged: chosen.add)),
    );
    expect((opacity('Day'), opacity('Week')), (1, 0.5));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Week')),
      isSemantics(hasEnabledState: true, isEnabled: false, hasTapAction: false),
    );
    await tester.tap(find.text('Week'));
    expect(chosen, isEmpty);
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(chosen, ['Month']);

    await tester.pumpWidget(
      themed(
        control(
          disabled: {'Week'},
          style: const RefractionSegmentedControlStyle(disabledOpacity: 0.3),
        ),
      ),
    );
    expect(opacity('Week'), 0.3);
    handle.dispose();
  });

  testWidgets('nothing is selected before a choice', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(themed(control(value: null)));
    Matcher checked(bool checked) =>
        isSemantics(hasCheckedState: true, isChecked: checked);
    for (final label in ['Day', 'Week', 'Month']) {
      expect(tester.getSemantics(find.bySemanticsLabel(label)), checked(false));
    }
    // The keys still find a way in.
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.space);
    expect(tester.getSemantics(find.bySemanticsLabel('Day')), checked(true));
    handle.dispose();
  });

  testWidgets('has a name, or that of its field', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(themed(control(semanticLabel: 'Range')));
    expect(tester.getSemantics(finder).label, 'Range');
    await tester.pumpWidget(
      themed(RefractionField(label: 'Period', child: control())),
    );
    expect(
      tester.getSemantics(finder),
      isSemantics(label: 'Period', role: SemanticsRole.radioGroup),
    );
    handle.dispose();
  });

  testWidgets('a style sets how long a change takes', (tester) async {
    Duration time() => tester
        .widget<AnimatedContainer>(
          find.ancestor(
            of: find.text('Day'),
            matching: find.byType(AnimatedContainer),
          ),
        )
        .duration;
    await tester.pumpWidget(themed(control()));
    expect(time(), RefractionThemeData.minimalLight().motionDuration);
    const slow = Duration(seconds: 1);
    await tester.pumpWidget(
      themed(
        control(style: const RefractionSegmentedControlStyle(duration: slow)),
      ),
    );
    expect(time(), slow);
  });

  testWidgets('a style can correct one size', (tester) async {
    final data = RefractionThemeData.minimalLight().copyWith(
      componentStyles: const [
        RefractionSegmentedControlStyle(
          sizes: {
            RefractionSegmentedControlSize.sm: RefractionSegmentedControlStyle(
              segmentHeight: 28,
            ),
          },
        ),
      ],
    );
    for (final (size, height) in [
      (RefractionSegmentedControlSize.sm, 36.0),
      (RefractionSegmentedControlSize.md, 40.0),
    ]) {
      await tester.pumpWidget(
        themed(
          RefractionSegmentedControl<String>(
            size: size,
            items: const [
              RefractionSegmentedControlItem(value: 'day', label: 'Day'),
            ],
          ),
          theme: data,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(finder).height, height);
    }
  });

  testWidgets('can be measured, as a dialog does', (tester) async {
    await tester.pumpWidget(themed(IntrinsicWidth(child: control())));
    expect(tester.takeException(), isNull);
    expect(tester.getSize(finder).height, 40);
  });

  testWidgets('has room for an icon and for text that is scaled up', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(3)),
            child: const RefractionSegmentedControl<int>(
              value: 1,
              items: [
                RefractionSegmentedControlItem(
                  value: 1,
                  label: 'List',
                  icon: Icon(Icons.list),
                ),
                RefractionSegmentedControlItem(value: 2, label: 'Grid'),
              ],
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(Icon)), const Size(16, 16));
    expect(tester.getSize(find.text('Grid')).height, greaterThan(60));
  });

  testWidgets('a segment can be its icon alone, and still has a name', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(
        const RefractionSegmentedControl<int>(
          value: 1,
          items: [
            RefractionSegmentedControlItem(
              value: 1,
              label: 'List',
              icon: Icon(Icons.list),
              showLabel: false,
            ),
            RefractionSegmentedControlItem(value: 2, label: 'Grid'),
          ],
        ),
      ),
    );
    expect(find.text('List'), findsNothing);
    expect(find.bySemanticsLabel('List'), findsOneWidget);
    // The icon is in the middle of its segment.
    expect(
      tester.getCenter(find.byIcon(Icons.list)),
      tester.getCenter(find.byType(AnimatedContainer).first),
    );
    handle.dispose();
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const brand = Color(0xFF445566);
    final data = RefractionThemeData.light().copyWith(
      componentStyles: [
        RefractionSegmentedControlStyle(
          selectedBackground: brand,
          borderRadius: BorderRadius.circular(20),
          segmentHeight: 50,
        ),
      ],
    );
    BoxDecoration selected() => look(drawnBox(tester, find.text('Week')));

    await tester.pumpWidget(themed(control(), theme: data));
    expect(selected().color, brand);
    // The corners of a segment follow those of the track.
    expect(selected().borderRadius, BorderRadius.circular(16));
    expect(tester.getSize(finder).height, 58);

    await tester.pumpWidget(
      themed(
        control(
          style: const RefractionSegmentedControlStyle(selectedBackground: own),
        ),
        theme: data,
      ),
    );
    expect(selected().color, own);
    expect(selected().borderRadius, BorderRadius.circular(16));

    await tester.pumpWidget(themed(control()));
    expect(
      selected().color,
      RefractionThemeData.minimalLight().colors.background,
    );
  });
}
