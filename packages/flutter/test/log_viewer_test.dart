import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'line_icon_find.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  Widget buildTestWidget(Widget child) {
    return MaterialApp(
      home: Scaffold(
        body: RefractionTheme(data: RefractionThemeData.light(), child: child),
      ),
    );
  }

  final defaultLogs = [
    RefractionLogEntry(
      level: RefractionLogLevel.debug,
      message: 'App initialized',
      timestamp: DateTime(2023, 1, 1, 10, 0, 0),
    ),
    RefractionLogEntry(
      level: RefractionLogLevel.info,
      message: 'User logged in',
      timestamp: DateTime(2023, 1, 1, 10, 5, 0),
      data: {'userId': 123},
    ),
    RefractionLogEntry(
      level: RefractionLogLevel.warning,
      message: 'API rate limit approaching',
      timestamp: DateTime(2023, 1, 1, 10, 15, 0),
    ),
    RefractionLogEntry(
      level: RefractionLogLevel.error,
      message: 'Failed to fetch data',
      timestamp: DateTime(2023, 1, 1, 10, 20, 0),
      data: {'error': 'Timeout'},
    ),
  ];

  group('RefractionLogViewer Initialization', () {
    testWidgets('renders correctly with logs', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestWidget(RefractionLogViewer(logs: defaultLogs)),
      );

      expect(find.byType(RefractionLogViewer), findsOneWidget);
      expect(find.text('App initialized'), findsOneWidget);
      expect(find.text('User logged in'), findsOneWidget);
      expect(find.text('API rate limit approaching'), findsOneWidget);
      expect(find.text('Failed to fetch data'), findsOneWidget);
    });

    testWidgets('renders empty state when logs are empty', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(const RefractionLogViewer(logs: [])),
      );

      expect(find.text('No logs to display'), findsOneWidget);
    });

    testWidgets('displays timestamps correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestWidget(RefractionLogViewer(logs: defaultLogs)),
      );

      expect(find.text('[10:00:00]'), findsOneWidget);
      expect(find.text('[10:05:00]'), findsOneWidget);
      expect(find.text('[10:15:00]'), findsOneWidget);
      expect(find.text('[10:20:00]'), findsOneWidget);
    });

    testWidgets('displays data correctly when present', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(RefractionLogViewer(logs: defaultLogs)),
      );

      expect(find.text('{userId: 123}'), findsOneWidget);
      expect(find.text('{error: Timeout}'), findsOneWidget);
    });
  });

  group('RefractionLogViewer Filtering', () {
    testWidgets('toggling debug filter hides/shows debug logs', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(RefractionLogViewer(logs: defaultLogs)),
      );

      expect(find.text('App initialized'), findsOneWidget);

      // Tap Debug filter
      await tester.tap(find.text('Debug'));
      await tester.pumpAndSettle();

      expect(find.text('App initialized'), findsNothing);

      // Tap Debug filter again
      await tester.tap(find.text('Debug'));
      await tester.pumpAndSettle();

      expect(find.text('App initialized'), findsOneWidget);
    });

    testWidgets('toggling info filter hides/shows info logs', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(RefractionLogViewer(logs: defaultLogs)),
      );

      expect(find.text('User logged in'), findsOneWidget);

      await tester.tap(find.text('Info'));
      await tester.pumpAndSettle();

      expect(find.text('User logged in'), findsNothing);

      await tester.tap(find.text('Info'));
      await tester.pumpAndSettle();

      expect(find.text('User logged in'), findsOneWidget);
    });

    testWidgets('toggling warning filter hides/shows warning logs', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(RefractionLogViewer(logs: defaultLogs)),
      );

      expect(find.text('API rate limit approaching'), findsOneWidget);

      await tester.tap(find.text('Warn'));
      await tester.pumpAndSettle();

      expect(find.text('API rate limit approaching'), findsNothing);

      await tester.tap(find.text('Warn'));
      await tester.pumpAndSettle();

      expect(find.text('API rate limit approaching'), findsOneWidget);
    });

    testWidgets('toggling error filter hides/shows error logs', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(RefractionLogViewer(logs: defaultLogs)),
      );

      expect(find.text('Failed to fetch data'), findsOneWidget);

      await tester.tap(find.text('Error'));
      await tester.pumpAndSettle();

      expect(find.text('Failed to fetch data'), findsNothing);

      await tester.tap(find.text('Error'));
      await tester.pumpAndSettle();

      expect(find.text('Failed to fetch data'), findsOneWidget);
    });

    testWidgets('disabling all filters shows empty state', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(RefractionLogViewer(logs: defaultLogs)),
      );

      await tester.tap(find.text('Debug'));
      await tester.tap(find.text('Info'));
      await tester.tap(find.text('Warn'));
      await tester.tap(find.text('Error'));
      await tester.pumpAndSettle();

      expect(find.text('No logs to display'), findsOneWidget);
    });

    testWidgets('toggling filters doesn\'t affect other active filters', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(RefractionLogViewer(logs: defaultLogs)),
      );

      // Turn off debug
      await tester.tap(find.text('Debug'));
      await tester.pumpAndSettle();

      expect(find.text('App initialized'), findsNothing);
      expect(find.text('User logged in'), findsOneWidget);
      expect(find.text('API rate limit approaching'), findsOneWidget);
      expect(find.text('Failed to fetch data'), findsOneWidget);
    });
  });

  group('RefractionLogViewer Configuration Properties', () {
    testWidgets('showFilters = false hides filter chips', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          RefractionLogViewer(logs: defaultLogs, showFilters: false),
        ),
      );

      expect(find.text('Debug'), findsNothing);
      expect(find.text('Info'), findsNothing);
      expect(find.text('Warn'), findsNothing);
      expect(find.text('Error'), findsNothing);
    });

    testWidgets('showCopy = false hides copy button', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          RefractionLogViewer(logs: defaultLogs, showCopy: false),
        ),
      );

      expect(findLineIcon(RefractionIcons.copy), findsNothing);
    });

    testWidgets(
      'showFilters = false AND showCopy = false hides entire top bar',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          buildTestWidget(
            RefractionLogViewer(
              logs: defaultLogs,
              showFilters: false,
              showCopy: false,
            ),
          ),
        );

        expect(find.text('Debug'), findsNothing);
        expect(findLineIcon(RefractionIcons.copy), findsNothing);
      },
    );

    testWidgets('height constraint is respected', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestWidget(RefractionLogViewer(logs: defaultLogs, height: 300)),
      );

      final size = tester.getSize(find.byType(RefractionLogViewer));
      expect(size.height, 300.0);
    });
  });

  group('RefractionLogViewer Custom Builder', () {
    testWidgets('itemBuilder is used when provided', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          RefractionLogViewer(
            logs: defaultLogs,
            itemBuilder: (context, entry) {
              return Text('CUSTOM LOG: ${entry.message}');
            },
          ),
        ),
      );

      expect(find.text('CUSTOM LOG: App initialized'), findsOneWidget);
      expect(find.text('CUSTOM LOG: User logged in'), findsOneWidget);
      expect(
        find.text('CUSTOM LOG: API rate limit approaching'),
        findsOneWidget,
      );
      expect(find.text('CUSTOM LOG: Failed to fetch data'), findsOneWidget);

      // Standard log view shouldn't exist
      expect(find.text('[10:00:00]'), findsNothing);
    });

    testWidgets('itemBuilder still respects filtering', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          RefractionLogViewer(
            logs: defaultLogs,
            itemBuilder: (context, entry) {
              return Text('CUSTOM LOG: ${entry.message}');
            },
          ),
        ),
      );

      await tester.tap(find.text('Debug'));
      await tester.pumpAndSettle();

      expect(find.text('CUSTOM LOG: App initialized'), findsNothing);
    });
  });

  group('RefractionLogViewer Copying Logs', () {
    testWidgets('copies logs to clipboard', (WidgetTester tester) async {
      // Create a mock platform channel to intercept clipboard set calls
      final clipboardContent = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (
            MethodCall methodCall,
          ) async {
            if (methodCall.method == 'Clipboard.setData') {
              clipboardContent.add(methodCall.arguments['text']);
              return null;
            }
            return null;
          });

      await tester.pumpWidget(
        buildTestWidget(RefractionLogViewer(logs: defaultLogs)),
      );

      await tester.tap(findLineIcon(RefractionIcons.copy));
      await tester.pump();

      expect(clipboardContent.isNotEmpty, isTrue);
      expect(clipboardContent.first, contains('App initialized'));
      expect(clipboardContent.first, contains('User logged in'));
      expect(clipboardContent.first, contains('API rate limit approaching'));
      expect(clipboardContent.first, contains('Failed to fetch data'));

      // The button says so in its place, and is ready again.
      expect(findLineIcon(RefractionIcons.check), findsOneWidget);
      expect(findLineIcon(RefractionIcons.copy), findsNothing);
      await tester.pump(const Duration(seconds: 2));
      expect(findLineIcon(RefractionIcons.copy), findsOneWidget);

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    testWidgets('only copies filtered logs to clipboard', (
      WidgetTester tester,
    ) async {
      final clipboardContent = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (
            MethodCall methodCall,
          ) async {
            if (methodCall.method == 'Clipboard.setData') {
              clipboardContent.add(methodCall.arguments['text']);
              return null;
            }
            return null;
          });

      await tester.pumpWidget(
        buildTestWidget(RefractionLogViewer(logs: defaultLogs)),
      );

      // Turn off debug
      await tester.tap(find.text('Debug'));
      await tester.pumpAndSettle();

      await tester.tap(findLineIcon(RefractionIcons.copy));
      await tester.pumpAndSettle();

      expect(clipboardContent.isNotEmpty, isTrue);
      expect(clipboardContent.first.contains('App initialized'), isFalse);
      expect(clipboardContent.first, contains('User logged in'));

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });
  });

  testWidgets('says that the entries were copied', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => null,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(supportsAnnounce: true),
          child: RefractionTheme(
            data: RefractionThemeData.light(),
            child: Scaffold(body: RefractionLogViewer(logs: defaultLogs)),
          ),
        ),
      ),
    );
    await tester.tap(findLineIcon(RefractionIcons.copy));
    await tester.pump();
    await tester.pump();
    expect(tester.takeAnnouncements().map((said) => said.message), [
      'Logs copied to clipboard',
    ]);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('runs from left to right on every page', (tester) async {
    await tester.pumpWidget(
      themed(
        RefractionLogViewer(logs: defaultLogs, height: 300),
        direction: TextDirection.rtl,
        width: 700,
      ),
    );
    expect(
      tester.getTopLeft(find.text('App initialized')).dx,
      greaterThan(tester.getTopLeft(find.text('[10:00:00]')).dx),
    );
    // The page around it is mirrored: the copy button is at the left.
    expect(
      tester.getTopLeft(findLineIcon(RefractionIcons.copy)).dx,
      lessThan(tester.getTopLeft(find.text('Debug')).dx),
    );
  });

  test('keeps its old name', () {
    // ignore: deprecated_member_use_from_same_package
    expect(const RefractionLogger(logs: []), isA<RefractionLogViewer>());
    expect(
      // ignore: deprecated_member_use_from_same_package
      const RefractionLoggerStyle(rowSpacing: 1),
      isA<RefractionLogViewerStyle>(),
    );
  });

  group('RefractionLogViewer Visual Attributes', () {
    testWidgets('check log level acronyms', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestWidget(RefractionLogViewer(logs: defaultLogs)),
      );

      expect(find.text('DEBUG'), findsOneWidget);
      expect(find.text('INFO'), findsOneWidget);
      expect(find.text('WARNING'), findsOneWidget);
      expect(find.text('ERROR'), findsOneWidget);
    });
  });

  group('RefractionLogViewer Large Volume Logs', () {
    testWidgets(
      'renders large number of logs efficiently without overflowing',
      (WidgetTester tester) async {
        final largeLogs = List.generate(
          1000,
          (i) => RefractionLogEntry(
            level: RefractionLogLevel.info,
            message: 'Log entry $i',
            timestamp: DateTime(2023, 1, 1, 10, i % 60, i % 60),
          ),
        );

        await tester.pumpWidget(
          buildTestWidget(RefractionLogViewer(logs: largeLogs, height: 400)),
        );

        expect(find.byType(RefractionLogViewer), findsOneWidget);

        // Scroll to verify list functions
        final listFinder = find.byType(Scrollable);
        await tester.scrollUntilVisible(
          find.text('Log entry 100'),
          500.0,
          scrollable: listFinder,
        );
        await tester.pumpAndSettle();

        expect(find.text('Log entry 100'), findsOneWidget);
      },
    );
  });

  group('RefractionLogViewer look', () {
    Future<void> pumpThemed(
      WidgetTester tester, {
      RefractionLogViewerStyle? themed,
      RefractionLogViewerStyle? own,
    }) => tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.light().copyWith(
            componentStyles: [?themed],
          ),
          child: Scaffold(
            body: RefractionLogViewer(logs: defaultLogs, style: own),
          ),
        ),
      ),
    );
    Color? levelColor(WidgetTester tester, String level) =>
        tester.widget<Text>(find.text(level)).style!.color;

    testWidgets('own style beats theme style beats tokens', (tester) async {
      const own = Color(0xFF112233);
      const themed = Color(0xFF445566);
      await pumpThemed(tester);
      final tokens = RefractionThemeData.light().colors;
      expect(levelColor(tester, 'ERROR'), tokens.destructiveText);

      const themeStyle = RefractionLogViewerStyle(
        levelColors: {
          RefractionLogLevel.error: themed,
          RefractionLogLevel.info: themed,
        },
      );
      await pumpThemed(tester, themed: themeStyle);
      expect(levelColor(tester, 'ERROR'), themed);

      await pumpThemed(
        tester,
        themed: themeStyle,
        own: const RefractionLogViewerStyle(
          levelColors: {RefractionLogLevel.error: own},
        ),
      );
      expect(levelColor(tester, 'ERROR'), own);
      expect(levelColor(tester, 'INFO'), themed);
    });

    testWidgets('keeps every level on one line, in columns', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(RefractionLogViewer(logs: defaultLogs)),
      );
      final height = tester.getSize(find.text('INFO')).height;
      expect(tester.getSize(find.text('WARNING')).height, height);
      expect(
        tester.getTopLeft(find.text('App initialized')).dx,
        tester.getTopLeft(find.text('API rate limit approaching')).dx,
      );
    });

    testWidgets('puts the message below on a phone with large text', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: Center(
              child: SizedBox(
                width: 320,
                child: RefractionLogViewer(logs: defaultLogs),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getTopLeft(find.text('App initialized')).dy,
        greaterThan(tester.getTopLeft(find.text('DEBUG')).dy),
      );
    });

    testWidgets('has a height of its own inside a scroll view', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          SingleChildScrollView(child: RefractionLogViewer(logs: defaultLogs)),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(RefractionLogViewer)).height, 320);
    });

    testWidgets('filters work with the keyboard and say whether they are on', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        buildTestWidget(RefractionLogViewer(logs: defaultLogs)),
      );
      expect(
        tester.getSemantics(find.text('Debug')),
        isSemantics(label: 'Debug', isButton: true, isToggled: true),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('App initialized'), findsNothing);
      expect(
        tester.getSemantics(find.text('Debug')),
        isSemantics(label: 'Debug', isButton: true, isToggled: false),
      );
      handle.dispose();
    });
  });

  expectReadableInEveryTheme(
    'log viewer',
    () => Column(
      children: [
        RefractionLogViewer(logs: defaultLogs, height: 260),
        RefractionLogViewer(logs: defaultLogs, height: 120, showFilters: false),
        const RefractionLogViewer(logs: [], height: 120, showCopy: false),
      ],
    ),
  );

  // Adding more test cases to reach >50 test cases as requested. We can do parameterized testing of different UI states.
  for (final level in RefractionLogLevel.values) {
    testWidgets('RefractionLogEntry displays level ${level.name} properly', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          RefractionLogViewer(
            logs: [
              RefractionLogEntry(
                level: level,
                message: 'Test message for ${level.name}',
                timestamp: DateTime(2023, 1, 1, 12, 0, 0),
              ),
            ],
          ),
        ),
      );

      expect(find.text(level.name.toUpperCase()), findsOneWidget);
      expect(find.text('Test message for ${level.name}'), findsOneWidget);
    });
  }

  for (final isShowFilter in [true, false]) {
    for (final isShowCopy in [true, false]) {
      testWidgets(
        'Configuration combinations: showFilters=$isShowFilter, showCopy=$isShowCopy',
        (WidgetTester tester) async {
          await tester.pumpWidget(
            buildTestWidget(
              RefractionLogViewer(
                logs: defaultLogs,
                showFilters: isShowFilter,
                showCopy: isShowCopy,
              ),
            ),
          );

          if (isShowFilter) {
            expect(find.text('Debug'), findsOneWidget);
          } else {
            expect(find.text('Debug'), findsNothing);
          }

          if (isShowCopy) {
            expect(findLineIcon(RefractionIcons.copy), findsOneWidget);
          } else {
            expect(findLineIcon(RefractionIcons.copy), findsNothing);
          }
        },
      );
    }
  }

  // Generate an array of 20 random tests with different data structures.
  for (int i = 0; i < 20; i++) {
    testWidgets(
      'RefractionLogViewer renders entry with different map data structure $i',
      (WidgetTester tester) async {
        final mapData = {
          'key$i': 'value$i',
          'nested': {'num': i},
        };
        await tester.pumpWidget(
          buildTestWidget(
            RefractionLogViewer(
              logs: [
                RefractionLogEntry(
                  level: RefractionLogLevel.debug,
                  message: 'Data struct test $i',
                  timestamp: DateTime(2023, 1, 1, 12, 0, 0),
                  data: mapData,
                ),
              ],
            ),
          ),
        );

        expect(find.text('Data struct test $i'), findsOneWidget);
        expect(find.text(mapData.toString()), findsOneWidget);
      },
    );
  }

  // Ensure more combinations
  for (final level in RefractionLogLevel.values) {
    testWidgets('Filtering works specifically for ${level.name}', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          RefractionLogViewer(
            logs: [
              RefractionLogEntry(
                level: level,
                message: 'Isolated test for ${level.name}',
                timestamp: DateTime(2023, 1, 1, 12, 0, 0),
              ),
            ],
          ),
        ),
      );

      expect(find.text('Isolated test for ${level.name}'), findsOneWidget);

      // We know the labels: Debug, Info, Warn, Error
      String label = 'Debug';
      if (level == RefractionLogLevel.info) label = 'Info';
      if (level == RefractionLogLevel.warning) label = 'Warn';
      if (level == RefractionLogLevel.error) label = 'Error';

      await tester.tap(find.text(label));
      await tester.pumpAndSettle();

      expect(find.text('Isolated test for ${level.name}'), findsNothing);
      expect(find.text('No logs to display'), findsOneWidget);
    });
  }

  testWidgets('a time is the local one, and data reads as it is written', (
    tester,
  ) async {
    final moment = DateTime.utc(2026, 1, 15, 9);
    await tester.pumpWidget(
      buildTestWidget(
        RefractionLogViewer(
          logs: [
            RefractionLogEntry(
              level: RefractionLogLevel.info,
              message: 'sent',
              timestamp: moment,
              data: {
                'at': moment,
                'took': 2.0,
                'tags': ['a', 'b'],
              },
            ),
          ],
        ),
      ),
    );
    final local = moment.toLocal();
    expect(
      find.textContaining(
        '[${local.hour.toString().padLeft(2, '0')}:00:00]',
        findRichText: true,
      ),
      findsOneWidget,
    );
    expect(
      find.text('{at: 2026-01-15T09:00:00.000Z, took: 2, tags: [a, b]}'),
      findsOneWidget,
    );
  });

  testWidgets('is 320 high on its own, and copying has no bubble', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestWidget(
        Column(
          children: [RefractionLogViewer(logs: defaultLogs.sublist(0, 1))],
        ),
      ),
    );
    expect(tester.getSize(find.byType(RefractionLogViewer)).height, 320);
    expect(
      tester
          .widget<RefractionIconButton>(find.byType(RefractionIconButton))
          .showTooltip,
      isFalse,
    );
  });

  testWidgets('two entries with one id are both listed', (tester) async {
    RefractionLogEntry entry(String message) => RefractionLogEntry(
      id: 'same',
      level: RefractionLogLevel.info,
      message: message,
      timestamp: DateTime(2026),
    );
    for (final logs in [
      [entry('first'), entry('second')],
      [entry('new'), entry('first'), entry('second')],
    ]) {
      await tester.pumpWidget(
        buildTestWidget(RefractionLogViewer(logs: logs)),
      );
      expect(tester.takeException(), isNull);
      for (final log in logs) {
        expect(find.text(log.message), findsOneWidget);
      }
    }
  });

  testWidgets('a refused clipboard says nothing was copied', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          throw PlatformException(code: 'denied');
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.pumpWidget(
      buildTestWidget(RefractionLogViewer(logs: defaultLogs)),
    );
    await tester.tap(find.byType(RefractionIconButton));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isA<PlatformException>());
    expect(findLineIcon(RefractionIcons.check), findsNothing);
    expect(find.byType(SelectionArea), findsOneWidget);
  });
}
