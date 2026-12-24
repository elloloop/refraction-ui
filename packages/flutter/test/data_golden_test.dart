import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:refraction_ui/refraction_ui.dart';

import '../example/lib/use_cases/event_calendar_use_cases.dart';
import '../example/lib/use_cases/funnel_chart_use_cases.dart';
import '../example/lib/use_cases/hierarchy_canvas_use_cases.dart';
import '../example/lib/use_cases/series_line_chart_use_cases.dart';
import '../example/lib/use_cases/table_use_cases.dart';
import '../example/lib/use_cases/virtual_list_use_cases.dart';
import 'golden_test_helper.dart';

void main() {
  group('Data Goldens', () {
    /// Each scenario on the theme's own background.
    Widget onBackground(WidgetBuilder builder) => Builder(
      builder: (context) => ColoredBox(
        color: context.refractionColors.background,
        child: Builder(builder: builder),
      ),
    );

    GoldenBuilder views() => GoldenBuilder.column()
      ..addScenario('Funnel', onBackground(defaultFunnelChart))
      ..addScenario('Lines', onBackground(defaultSeriesLineChart))
      ..addScenario('Gap', onBackground(areaSeriesLineChart))
      ..addScenario('Table', onBackground(defaultTable))
      ..addScenario('Compact table', onBackground(compactTable))
      ..addScenario('Hierarchy', onBackground(defaultHierarchyCanvas))
      ..addScenario('Sideways', onBackground(sidewaysHierarchyCanvas))
      ..addScenario('Rows', onBackground(defaultVirtualList))
      ..addScenario('History', onBackground(historyVirtualList));

    GoldenBuilder calendars() => GoldenBuilder.column()
      ..addScenario('Week', onBackground(defaultEventCalendar))
      ..addScenario('Month', onBackground(monthEventCalendar));

    for (final (name, material, refraction) in [
      ('light', ThemeData.light(), RefractionThemeData.light()),
      ('dark', ThemeData.dark(), RefractionThemeData.dark()),
    ]) {
      for (final (file, scenarios, size) in [
        ('data_use_cases', views, const Size(480, 2500)),
        ('event_calendar_use_cases', calendars, const Size(680, 1150)),
      ]) {
        testGoldens('${file}_$name', tags: ['golden'], (tester) async {
          await loadAppFonts();
          await tester.pumpWidgetBuilder(
            scenarios().build(),
            wrapper: (child) => buildThemedChild(child, material, refraction),
            surfaceSize: size,
          );
          await screenMatchesGolden(tester, '${file}_$name');
        });
      }
    }
  });
}
