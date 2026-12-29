import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/calendar_month.dart';

import '../widget_test_helper.dart';

final _june = DateTime(2024, 6);

Widget _month({
  ValueChanged<DateTime>? onDayPressed,
  Set<int> disabled = const {},
  int? selected,
  TextDirection direction = TextDirection.ltr,
  String? previousMonthLabel,
}) => themed(
  CalendarMonth(
    month: _june,
    onMonthChanged: (_) {},
    onDayPressed: onDayPressed,
    showOutsideDays: false,
    previousMonthLabel: previousMonthLabel,
    stateOf: (date) => RefractionCalendarDayState(
      isSelected: date.day == selected && date.month == _june.month,
      isToday: false,
      isOutsideMonth: date.month != _june.month,
      isDisabled: disabled.contains(date.day),
      isRangeStart: false,
      isRangeEnd: false,
      isRangeMiddle: false,
    ),
  ),
  direction: direction,
  width: 300,
);

/// The day that has the focus.
String _focused() {
  String? name;
  void visit(Element element) {
    if (element.widget case Text(:final data?)) name ??= data;
    element.visitChildren(visit);
  }

  visit(primaryFocus!.context! as Element);
  return name!;
}

void main() {
  testWidgets('a screen reader hears full weekdays and the arrow names', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _month(onDayPressed: (_) {}, previousMonthLabel: 'Earlier'),
    );
    expect(find.text('Mo'), findsOneWidget);
    expect(find.bySemanticsLabel('Monday'), findsOneWidget);
    expect(find.bySemanticsLabel('Earlier'), findsOneWidget);
    expect(find.bySemanticsLabel('Next month'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('where no day can be chosen they are not buttons', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_month(selected: 12));
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('June 12, 2024'))),
      matchesSemantics(label: 'Wednesday, June 12, 2024'),
    );
    handle.dispose();
  });

  for (final (name, pressed) in <(String, ValueChanged<DateTime>?)>[
    ('a calendar to choose from', (_) {}),
    ('one only to look at', null),
  ]) {
    testWidgets('a disabled day of $name shows the not-allowed cursor', (
      tester,
    ) async {
      await tester.pumpWidget(
        _month(onDayPressed: pressed, disabled: const {12}),
      );
      await hover(tester, find.text('12'));
      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.forbidden,
      );
    });
  }

  testWidgets('Tab comes back to the day that had the focus last', (
    tester,
  ) async {
    await tester.pumpWidget(_month(onDayPressed: (_) {}, selected: 12));
    // The two arrows, then the days.
    for (var i = 0; i < 3; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(_focused(), '12');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    primaryFocus!.unfocus();
    await tester.pump();
    // Built again with the focus elsewhere.
    await tester.pumpWidget(_month(onDayPressed: (_) {}, selected: 20));
    await tester.tap(find.text('June 2024'));
    for (var i = 0; i < 3; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(_focused(), '13');
  });

  testWidgets('right to left, the arrow keys follow the columns', (
    tester,
  ) async {
    await tester.pumpWidget(
      _month(onDayPressed: (_) {}, selected: 12, direction: TextDirection.rtl),
    );
    for (var i = 0; i < 3; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(_focused(), '13');
  });
}
