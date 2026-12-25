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
  final finder = find.byType(RefractionSegmentedControl<String>);

  Widget control({
    List<String> labels = const ['Day', 'Week', 'Month'],
    String? value = 'Week',
    ValueChanged<String>? onValueChange,
    RefractionSegmentedControlSize size = RefractionSegmentedControlSize.md,
    RefractionSegmentedControlStyle? style,
  }) => RefractionSegmentedControl<String>(
    value: value,
    onValueChange: onValueChange,
    size: size,
    style: style,
    items: [
      for (final label in labels)
        RefractionSegmentedControlItem(value: label, label: label),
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
      themed(control(onValueChange: chosen.add), direction: TextDirection.rtl),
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

  testWidgets('the longest labels give way in a narrow place', (tester) async {
    const labels = ['All', 'Assigned to me', 'Waiting for a review'];
    await tester.pumpWidget(
      themed(control(labels: labels, value: 'All'), width: 260),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(finder).width, lessThanOrEqualTo(260));
    final short = segment(tester, 'All').width;
    expect(
      segment(tester, 'Assigned to me').width,
      segment(tester, 'Waiting for a review').width,
    );
    // The short one keeps all it needs.
    await tester.pumpWidget(
      themed(
        FittedBox(
          child: control(labels: labels, value: 'All'),
        ),
      ),
    );
    expect(segment(tester, 'All').width, short);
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
