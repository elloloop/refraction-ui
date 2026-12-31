import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

import 'line_icon_find.dart';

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
    expect(findLineIcon(RefractionIcons.upload), findsOneWidget);
    // No limits, and nothing said of them.
    expect(find.byType(Text), findsOneWidget);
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
    expect(findLineIcon(RefractionIcons.uploadFile), findsOneWidget);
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
    expect(findLineIcon(RefractionIcons.uploadError), findsOneWidget);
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

    await tester.tap(findLineIcon(RefractionIcons.removeThin));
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
    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, 0.5);
    expect(find.text('50%'), findsOneWidget);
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

  testWidgets('names what it takes', (tester) async {
    Future<List<String>> shown(String? accept, int? maxSize) async {
      await tester.pumpWidget(
        buildTestApp(
          RefractionFileUpload(
            files: const [],
            accept: accept,
            maxSize: maxSize,
          ),
        ),
      );
      return [
        for (final text in tester.widgetList<Text>(find.byType(Text)))
          text.data!,
      ].sublist(1);
    }

    expect(await shown('image/*, .pdf,application/pdf', 10 * 1024 * 1024), [
      'Accepted: Images, PDF',
      'Max size: 10.0 MB',
    ]);
    expect(await shown('application/x-custom,.tar.gz,VIDEO/*', null), [
      'Accepted: application/x-custom, .tar.gz, Videos',
    ]);
    expect(await shown(' , ', 0), isEmpty);
  });

  testWidgets('says words of the app', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      buildTestApp(
        RefractionFileUpload(
          accept: '.pdf',
          maxSize: 1024,
          labels: RefractionFileUploadLabels(
            title: 'Dateien hier ablegen',
            accepted: (types) => 'Erlaubt: $types',
            maxSize: (size) => 'Bis $size',
            uploaded: 'Fertig',
            failed: 'Fehlgeschlagen',
            uploading: (name) => '$name wird geladen',
            retry: (name) => '$name noch einmal',
            remove: (name) => '$name entfernen',
          ),
          files: [
            files[1],
            files[2],
            const RefractionFileEntry(
              id: 'e',
              name: 'e.pdf',
              size: 1,
              type: '',
              status: RefractionFileStatus.error,
            ),
          ],
          onRemoveFile: (_) {},
          onRetryFile: (_) {},
        ),
      ),
    );
    for (final text in [
      'Dateien hier ablegen',
      'Erlaubt: PDF',
      'Bis 1.0 KB',
      'Fehlgeschlagen',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    for (final label in ['Fertig', 'jpg wird geladen', 'e.pdf noch einmal']) {
      expect(find.bySemanticsLabel(RegExp(label)), findsWidgets, reason: label);
    }
    expect(find.bySemanticsLabel('e.pdf entfernen'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('says why a file failed that gives no reason', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionFileUpload(
          files: [
            RefractionFileEntry(
              id: 'e',
              name: 'e.pdf',
              size: 1,
              type: '',
              status: RefractionFileStatus.error,
            ),
          ],
        ),
      ),
    );
    expect(find.text('Upload failed'), findsOneWidget);
  });

  testWidgets('has a tooltip where its text does not say what to do', (
    tester,
  ) async {
    Future<Iterable<String?>> tooltips(Widget? child, [String? message]) async {
      await tester.pumpWidget(
        buildTestApp(
          RefractionFileUpload(
            files: const [],
            onTapDropZone: () {},
            dropZoneChild: child,
            tooltipMessage: message,
          ),
        ),
      );
      return tester
          .widgetList<Tooltip>(find.bySubtype<Tooltip>())
          .map((tooltip) => tooltip.message);
    }

    expect(await tooltips(null), isEmpty);
    expect(await tooltips(null, 'Up to five'), ['Up to five']);
    expect(await tooltips(const Text('Portrait')), [
      'Drop files here or click to upload',
    ]);
    expect(await tooltips(const Text('Portrait'), ''), isEmpty);
  });

  for (final direction in TextDirection.values) {
    testWidgets('has the measures of the web, $direction', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          Directionality(
            textDirection: direction,
            child: RefractionFileUpload(
              files: [files[0], files[3]],
              onFilesChange: (_) {},
              onRetryFile: (_) {},
            ),
          ),
        ),
      );
      Rect row(String name) => tester.getRect(
        find
            .ancestor(of: find.text(name), matching: find.byType(Container))
            .first,
      );
      double fromEdge(Rect row, Offset button) => direction == TextDirection.ltr
          ? row.right - button.dx
          : button.dx - row.left;

      final plain = row('Plan.pdf');
      // 10 above and below, a line of 19.25 and one of 18, and the outline.
      expect(plain.height, moreOrLessEquals(59.25, epsilon: 1));
      expect(
        fromEdge(
          plain,
          tester.getCenter(findLineIcon(RefractionIcons.removeThin).first),
        ),
        // The outline, 8 of room, and half of the button's 28.
        1 + 8 + 14,
      );
      expect(
        tester.getSize(findLineIcon(RefractionIcons.removeThin).first).width,
        16,
      );
    });
  }

  testWidgets('reads the rest of its style', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        RefractionFileUpload(
          files: files.sublist(0, 1),
          disabled: true,
          onRemoveFile: (_) {},
          style: const RefractionFileUploadStyle(
            iconSize: 28,
            itemGap: 40,
            disabledOpacity: 0.3,
            buttonStyle: RefractionIconButtonStyle(
              button: RefractionButtonStyle(foreground: Color(0xFF112233)),
            ),
          ),
        ),
      ),
    );
    expect(tester.getSize(drawnLineIcon(RefractionIcons.upload)).width, 28);
    expect(tester.widget<Opacity>(find.byType(Opacity).first).opacity, 0.3);
    final tile = tester.getRect(
      find
          .ancestor(
            of: findLineIcon(RefractionIcons.uploadFile),
            matching: find.byType(Container),
          )
          .first,
    );
    expect(tester.getRect(find.text('Plan.pdf')).left - tile.right, 40);
    expect(
      IconTheme.of(
        tester.element(findLineIcon(RefractionIcons.removeThin)),
      ).color,
      const Color(0xFF112233),
    );
  });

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
            onTapDropZone: () {},
          ),
        ),
      );
    }

    testWidgets('hears of a removal', (tester) async {
      await tester.pumpWidget(app());
      await tester.tap(findLineIcon(RefractionIcons.removeThin).first);
      await tester.pumpAndSettle();
      expect(shown.map((file) => file.id), ['b', 'c', 'd']);
      expect(find.text('Plan.pdf'), findsNothing);
      expect(files, hasLength(4));
    });

    testWidgets('tries a failed file again, from the start', (tester) async {
      await tester.pumpWidget(app());
      await tester.tap(findLineIcon(RefractionIcons.uploadRetry));
      await tester.pumpAndSettle();
      expect(calls, ['list of 4', 'retry d']);
      expect(shown.last.name, files.last.name);
      expect(shown.last.size, files.last.size);
      expect(shown.last.status, RefractionFileStatus.pending);
      expect(shown.last.progress, 0);
      expect(shown.last.error, isNull);
      expect(findLineIcon(RefractionIcons.uploadRetry), findsNothing);
    });

    testWidgets('offers no retry when the app cannot', (tester) async {
      await tester.pumpWidget(app(retry: false));
      expect(findLineIcon(RefractionIcons.uploadRetry), findsNothing);
      expect(findLineIcon(RefractionIcons.removeThin), findsNWidgets(4));
    });

    testWidgets('a second press on retry does not remove the file', (
      tester,
    ) async {
      await tester.pumpWidget(app());
      Focus.of(
        tester.element(findLineIcon(RefractionIcons.uploadRetry)),
      ).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(calls, ['list of 4', 'retry d']);
    });

    testWidgets('the keyboard goes on from the next file after a removal', (
      tester,
    ) async {
      await tester.pumpWidget(app());
      Future<void> removeByKey(int index) async {
        Focus.of(
          tester.element(findLineIcon(RefractionIcons.removeThin).at(index)),
        ).requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
      }

      String? focused() => FocusManager.instance.primaryFocus?.debugLabel;

      await removeByKey(0);
      expect(focused(), 'Kitchen, morning light.jpg');
      // Tab goes on to the button of that file.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(shown.map((file) => file.id), ['c', 'd']);
      // The last one: back to the file before it, then to the drop zone.
      await removeByKey(1);
      expect(focused(), 'Hallway.jpg');
      await removeByKey(0);
      expect(focused(), 'RefractionFileUpload');
      expect(shown, isEmpty);
    });

    testWidgets('the keyboard stays with a file that is tried again', (
      tester,
    ) async {
      await tester.pumpWidget(app());
      Focus.of(
        tester.element(findLineIcon(RefractionIcons.uploadRetry)),
      ).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus?.debugLabel, files.last.name);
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
      await tester.tap(findLineIcon(RefractionIcons.removeThin).first);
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

  testWidgets('a screen reader has the files as a list, and what it takes', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      buildTestApp(
        RefractionFileUpload(
          files: files,
          accept: '.pdf',
          onTapDropZone: () {},
        ),
      ),
    );
    Finder role(SemanticsRole role) => find.byWidgetPredicate(
      (w) => w is Semantics && w.properties.role == role,
    );
    expect(role(SemanticsRole.list), findsOneWidget);
    expect(role(SemanticsRole.listItem), findsNWidgets(files.length));
    expect(
      tester.getSemantics(
        find.bySemanticsLabel('Drop files here or click to upload'),
      ),
      isSemantics(hint: 'Accepted: PDF', isButton: true),
    );
    // Figures of one width, so that they do not move as they change.
    expect(tester.widget<Text>(find.text('62%')).style!.fontFeatures, const [
      FontFeature.tabularFigures(),
    ]);
    expect(tester.takeException(), isNull);
    handle.dispose();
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

  testWidgets('upload bar progress animation follows theme motionDuration', (
    tester,
  ) async {
    const base = Duration(milliseconds: 250);
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.light().copyWith(motionDuration: base),
          child: Scaffold(body: RefractionFileUpload(files: files)),
        ),
      ),
    );
    final anim = tester.widget<TweenAnimationBuilder<double>>(
      find.byWidgetPredicate(
        (w) => w is TweenAnimationBuilder<double> && w.duration == base * 2,
      ),
    );
    expect(anim.duration, const Duration(milliseconds: 500));
  });
}
