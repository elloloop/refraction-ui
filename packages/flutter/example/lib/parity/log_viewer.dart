import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

DateTime _at(int second) => DateTime(2026, 1, 15, 9, 5, second);

final _logs = [
  RefractionLogEntry(
    level: RefractionLogLevel.debug,
    message: 'Reading the settings',
    timestamp: _at(0),
  ),
  RefractionLogEntry(
    level: RefractionLogLevel.info,
    message: 'Server started on port 8080',
    timestamp: _at(1),
  ),
  RefractionLogEntry(
    level: RefractionLogLevel.warning,
    message: 'The cache is nearly full',
    timestamp: _at(7),
    data: {'used': 92, 'limit': 100},
  ),
  RefractionLogEntry(
    level: RefractionLogLevel.error,
    message: 'Could not reach the database',
    timestamp: _at(12),
    data: {
      'attempt': 3,
      'hosts': ['primary', 'replica'],
    },
  ),
];

Widget _wide(Widget child) => SizedBox(width: double.infinity, child: child);

final Map<String, WidgetBuilder> examples = {
  'all': (_) => _wide(RefractionLogViewer(logs: _logs)),
  'plain': (_) => _wide(
    RefractionLogViewer(
      logs: _logs.sublist(0, 2),
      showFilters: false,
      showCopy: false,
    ),
  ),
  'long': (_) => _wide(
    RefractionLogViewer(
      logs: [
        RefractionLogEntry(
          level: RefractionLogLevel.error,
          message:
              'The request from Ada Lovelace for the report of the whole year could not be finished because the service that draws the charts did not answer in time',
          timestamp: _at(20),
        ),
        RefractionLogEntry(
          level: RefractionLogLevel.info,
          message:
              'https://example.com/a/very/long/address/without/any/space/at/all/that/has/to/break/somewhere',
          timestamp: _at(21),
          data: {
            'startedAt': DateTime(2026, 1, 15, 9, 0, 0),
            'note': 'two\nlines',
          },
        ),
      ],
    ),
  ),
  'many': (_) => _wide(
    RefractionLogViewer(
      logs: [
        for (var index = 0; index < 20; index++)
          RefractionLogEntry(
            level: RefractionLogLevel.info,
            message: 'Step ${index + 1} of 20',
            timestamp: _at(index),
          ),
      ],
    ),
  ),
  'tall-parent': (_) => SizedBox(
    width: double.infinity,
    height: 500,
    child: Align(
      alignment: Alignment.topLeft,
      child: RefractionLogViewer(logs: _logs),
    ),
  ),
  'height': (_) => _wide(RefractionLogViewer(logs: _logs, height: 200)),
  'empty': (_) => _wide(const RefractionLogViewer(logs: [])),
  'rtl': (_) => _wide(
    Directionality(
      textDirection: TextDirection.rtl,
      child: RefractionLogViewer(logs: _logs),
    ),
  ),
};
