import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.light(),
        child: Scaffold(body: child),
      ),
    );
  }

  testWidgets('RefractionFileUpload renders drop zone properly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(const RefractionFileUpload(files: [])),
    );

    expect(find.text('Drop files here or click to upload'), findsOneWidget);
    expect(find.text('Any file type is supported'), findsOneWidget);
    expect(find.byIcon(Icons.upload_file), findsOneWidget);
  });

  testWidgets('RefractionFileUpload renders single file entry', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionFileUpload(
          files: [
            RefractionFileEntry(
              id: '1',
              name: 'document.pdf',
              size: 1024,
              type: 'application/pdf',
            ),
          ],
        ),
      ),
    );

    expect(find.text('document.pdf'), findsOneWidget);
    expect(find.text('1.0 KB'), findsOneWidget);
    expect(find.byIcon(Icons.insert_drive_file), findsOneWidget);
  });

  testWidgets('RefractionFileUpload handles errors', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionFileUpload(
          files: [
            RefractionFileEntry(
              id: '1',
              name: 'video.mp4',
              size: 2048000,
              type: 'video/mp4',
              status: RefractionFileStatus.error,
              error: 'File too large',
            ),
          ],
        ),
      ),
    );

    expect(find.text('video.mp4'), findsOneWidget);
    expect(find.text('File too large'), findsOneWidget);
    expect(find.byIcon(Icons.error), findsOneWidget);
  });

  testWidgets('RefractionFileUpload executes onTapDropZone', (
    WidgetTester tester,
  ) async {
    bool tapped = false;

    await tester.pumpWidget(
      buildTestApp(
        RefractionFileUpload(
          files: const [],
          onTapDropZone: () {
            tapped = true;
          },
        ),
      ),
    );

    await tester.tap(find.text('Drop files here or click to upload'));
    await tester.pumpAndSettle();

    expect(tapped, isTrue);
  });

  testWidgets('RefractionFileUpload executes onRemoveFile', (
    WidgetTester tester,
  ) async {
    String? removedId;

    await tester.pumpWidget(
      buildTestApp(
        RefractionFileUpload(
          files: const [
            RefractionFileEntry(
              id: 'xyz-123',
              name: 'image.png',
              size: 512,
              type: 'image/png',
            ),
          ],
          onRemoveFile: (id) {
            removedId = id;
          },
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(removedId, 'xyz-123');
  });

  testWidgets('RefractionFileUpload is disabled properly', (
    WidgetTester tester,
  ) async {
    bool tapped = false;

    await tester.pumpWidget(
      buildTestApp(
        RefractionFileUpload(
          files: const [],
          disabled: true,
          onTapDropZone: () {
            tapped = true;
          },
        ),
      ),
    );

    await tester.tap(find.text('Drop files here or click to upload'));
    await tester.pumpAndSettle();

    expect(tapped, isFalse);
  });

  testWidgets('RefractionFileUpload shows progress correctly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionFileUpload(
          files: [
            RefractionFileEntry(
              id: '1',
              name: 'uploading.pdf',
              size: 1024,
              type: 'application/pdf',
              status: RefractionFileStatus.uploading,
              progress: 0.5,
            ),
          ],
        ),
      ),
    );

    expect(find.text('uploading.pdf'), findsOneWidget);
    // The fraction is 0.5, we check if FractionallySizedBox is found
    expect(find.byType(FractionallySizedBox), findsOneWidget);
  });

  const files = [
    RefractionFileEntry(id: 'a', name: 'Plan.pdf', size: 348160, type: ''),
    RefractionFileEntry(
      id: 'b',
      name: 'Kitchen, morning light.jpg',
      size: 2539520,
      type: '',
      status: RefractionFileStatus.uploading,
      progress: 0.62,
    ),
    RefractionFileEntry(
      id: 'c',
      name: 'Hallway.jpg',
      size: 1966080,
      type: '',
      status: RefractionFileStatus.complete,
    ),
    RefractionFileEntry(
      id: 'd',
      name: 'Survey of the north and east facades, second revision.pdf',
      size: 8908800,
      type: '',
      status: RefractionFileStatus.error,
      error: 'The connection was lost. Remove the file and choose it again.',
    ),
  ];

  expectReadableInEveryTheme(
    'a drop zone with a file in every state',
    () => SizedBox(
      width: 320,
      child: RefractionFileUpload(
        files: files,
        onTapDropZone: () {},
        onRemoveFile: (_) {},
      ),
    ),
    size: const Size(360, 640),
  );

  expectReadableInEveryTheme(
    'a failed file that can be tried again',
    () => SizedBox(
      width: 320,
      child: RefractionFileUpload(
        files: files,
        onFilesChange: (_) {},
        onRetryFile: (_) {},
      ),
    ),
    size: const Size(360, 640),
  );

  group('a list the app keeps', () {
    late List<RefractionFileEntry> shown;
    late List<String> calls;

    Widget app({bool retry = true}) {
      shown = files;
      calls = [];
      return buildTestApp(
        StatefulBuilder(
          builder: (context, setState) => RefractionFileUpload(
            files: shown,
            onFilesChange: (next) {
              calls.add('list of ${next.length}');
              setState(() => shown = next);
            },
            onRetryFile: retry ? (id) => calls.add('retry $id') : null,
          ),
        ),
      );
    }

    testWidgets('hears of a removal', (tester) async {
      await tester.pumpWidget(app());
      await tester.tap(find.byIcon(Icons.close).first);
      await tester.pumpAndSettle();
      expect(shown.map((file) => file.id), ['b', 'c', 'd']);
      expect(find.text('Plan.pdf'), findsNothing);
      expect(files, hasLength(4));
    });

    testWidgets('tries a failed file again, from the start', (tester) async {
      await tester.pumpWidget(app());
      await tester.tap(find.byIcon(Icons.refresh));
      await tester.pumpAndSettle();
      expect(calls, ['list of 4', 'retry d']);
      expect(shown.last.name, files.last.name);
      expect(shown.last.size, files.last.size);
      expect(shown.last.status, RefractionFileStatus.pending);
      expect(shown.last.progress, 0);
      expect(shown.last.error, isNull);
      expect(find.byIcon(Icons.refresh), findsNothing);
    });

    testWidgets('offers no retry when the app cannot', (tester) async {
      await tester.pumpWidget(app(retry: false));
      expect(find.byIcon(Icons.refresh), findsNothing);
      expect(find.byIcon(Icons.close), findsNWidgets(4));
    });

    testWidgets('a second press on retry does not remove the file', (
      tester,
    ) async {
      await tester.pumpWidget(app());
      Focus.of(tester.element(find.byIcon(Icons.refresh))).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(calls, ['list of 4', 'retry d']);
    });

    testWidgets('tells both callbacks of a removal', (tester) async {
      final heard = <String>[];
      await tester.pumpWidget(
        buildTestApp(
          RefractionFileUpload(
            files: files,
            onFilesChange: (next) => heard.add('list of ${next.length}'),
            onRemoveFile: heard.add,
          ),
        ),
      );
      await tester.tap(find.byIcon(Icons.close).first);
      expect(heard, ['list of 3', 'a']);
    });

    testWidgets('says the retry button and why a file failed', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(app());
      expect(
        tester.getSemantics(find.bySemanticsLabel(RegExp('^Retry Survey'))),
        isSemantics(isButton: true),
      );
      expect(
        tester.getSemantics(find.text(files.last.error!)),
        isSemantics(isLiveRegion: true),
      );
      handle.dispose();
    });
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const brand = Color(0xFF445566);
    final tokens = RefractionThemeData.minimalLight();

    Future<Color?> fillWith(
      RefractionThemeData data, [
      RefractionFileUploadStyle? style,
    ]) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: data,
            child: Scaffold(
              body: RefractionFileUpload(
                files: files.sublist(0, 1),
                style: style,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final item = tester.widget<Container>(
        find
            .ancestor(
              of: find.text('Plan.pdf'),
              matching: find.byType(Container),
            )
            .first,
      );
      return (item.decoration! as BoxDecoration).color;
    }

    final branded = tokens.copyWith(
      componentStyles: const [RefractionFileUploadStyle(itemBackground: brand)],
    );
    expect(await fillWith(tokens), tokens.colors.card);
    expect(await fillWith(branded), brand);
    expect(
      await fillWith(
        branded,
        const RefractionFileUploadStyle(itemBackground: own),
      ),
      own,
    );
  });

  testWidgets('the keyboard opens the picker and removes a file', (
    tester,
  ) async {
    var picks = 0;
    final removed = <String>[];
    await tester.pumpWidget(
      buildTestApp(
        RefractionFileUpload(
          files: files.sublist(0, 1),
          onTapDropZone: () => picks++,
          onRemoveFile: removed.add,
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(picks, 1);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(removed, ['a']);
  });

  testWidgets('says each file, its progress and its button', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      buildTestApp(RefractionFileUpload(files: files, onRemoveFile: (_) {})),
    );
    expect(find.bySemanticsLabel('Remove Plan.pdf'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Uploaded')), findsOneWidget);
    expect(
      tester.getSemantics(
        find.bySemanticsLabel(RegExp('Uploading Kitchen')).first,
      ),
      isSemantics(value: '62%'),
    );
    handle.dispose();
  });
}
