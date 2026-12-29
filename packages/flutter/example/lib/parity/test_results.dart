import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _mixed = [
  TestResultData(
    id: '1',
    name: 'adds two numbers',
    status: TestStatus.pass,
    durationMs: 3,
  ),
  TestResultData(
    id: '2',
    name: 'rounds half up',
    status: TestStatus.fail,
    durationMs: 12,
    expected: '3',
    actual: '2',
    message: 'Expected 3 but got 2',
  ),
  TestResultData(
    id: '3',
    name: 'handles an empty list',
    status: TestStatus.skip,
  ),
  TestResultData(
    id: '4',
    name: 'sorts by name',
    status: TestStatus.pass,
    durationMs: 1520,
  ),
];

Widget _wide(Widget child) => SizedBox(width: double.infinity, child: child);

final Map<String, WidgetBuilder> examples = {
  'mixed': (_) => _wide(const RefractionTestResults(results: _mixed)),
  'passed': (_) =>
      _wide(RefractionTestResults(results: [_mixed[0], _mixed[3]])),
  'no-summary': (_) => _wide(
    RefractionTestResults(results: _mixed.sublist(0, 2), showSummary: false),
  ),
  'long': (_) => _wide(
    const RefractionTestResults(
      results: [
        TestResultData(
          id: 'a',
          name:
              'keeps the order of the people it was given when two of them have the same name and the same day of joining',
          status: TestStatus.fail,
          durationMs: 0,
          expected:
              '["Ada Lovelace", "Grace Hopper", "Alan Turing", "Katherine Johnson", "Barbara Liskov"]',
          actual: '["Grace Hopper", "Ada Lovelace"]\n["Alan Turing"]',
          message:
              'The two lists differ from their first place on, and the second one is three people short of the first.',
        ),
        TestResultData(
          id: 'b',
          name:
              'aVeryLongNameWithoutAnyBreakAtAllThatCannotBeWrappedAnywhereInTheRow',
          status: TestStatus.pass,
          durationMs: 90000,
        ),
      ],
    ),
  ),
  'empty': (_) => _wide(const RefractionTestResults(results: [])),
  'rtl': (_) => _wide(
    const Directionality(
      textDirection: TextDirection.rtl,
      child: RefractionTestResults(results: _mixed),
    ),
  ),
};
