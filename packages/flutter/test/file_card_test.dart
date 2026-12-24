import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/clock_text.dart';
import 'package:refraction_ui/src/internal/file_info.dart';

Widget app(
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  bool still = false,
  double width = 384,
  double scale = 1,
}) => MaterialApp(
  home: RefractionTheme(
    data: RefractionThemeData.minimalLight(),
    child: MediaQuery(
      data: MediaQueryData(
        disableAnimations: still,
        textScaler: TextScaler.linear(scale),
      ),
      child: Directionality(
        textDirection: direction,
        child: Scaffold(
          body: SingleChildScrollView(
            child: Center(
              child: SizedBox(width: width, child: child),
            ),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  test('tells the kind by the type, then by the name', () {
    for (final (name, type, kind) in [
      ('a', 'application/pdf', RefractionFileKind.pdf),
      ('a', 'IMAGE/PNG; q=1', RefractionFileKind.image),
      ('a', 'video/mp4', RefractionFileKind.video),
      ('a', 'audio/ogg', RefractionFileKind.audio),
      ('a', 'text/csv', RefractionFileKind.spreadsheet),
      ('a.ts', 'text/plain', RefractionFileKind.code),
      ('a', 'text/plain', RefractionFileKind.text),
      ('a.ZIP', 'application/octet-stream', RefractionFileKind.archive),
      ('deck.key', null, RefractionFileKind.presentation),
      ('a.docx', 'application/unheard-of', RefractionFileKind.document),
      ('a', 'application/unheard-of', RefractionFileKind.other),
      ('.env', '', RefractionFileKind.other),
    ]) {
      expect(fileKind(name, type), kind, reason: '$name $type');
    }
  });

  test('writes sizes and times', () {
    expect(fileSizeText(0), '0 B');
    expect(fileSizeText(-1), '');
    expect(fileSizeText(1536), '1.5 KB');
    expect(fileSizeText(1048535), '1 MB');
    expect(fileSizeText(1023 * 1024), '1,023 KB');
    expect(fileSizeText(2000000, base: 1000), '2 MB');
    expect(clockText(const Duration(seconds: 65)), '1:05');
    expect(clockText(const Duration(hours: 1, seconds: 5)), '1:00:05');
    expect(clockText(const Duration(seconds: -5)), '0:00');
  });

  test('shortens a name in the middle', () {
    expect(truncateFileName('short.pdf', 12), 'short.pdf');
    expect(truncateFileName('abcdefghijklmnop.pdf', 12), 'abcd…nop.pdf');
    expect(truncateFileName('abcdefghijklmnop', 7), 'abc…nop');
    // No room for any of the name beside this extension.
    expect(truncateFileName('a.extensionlong', 6), 'a.e…ng');
    expect(
      truncateFileName('👩‍👩‍👧👩‍👩‍👧👩‍👩‍👧👩‍👩‍👧', 3),
      '👩‍👩‍👧…👩‍👩‍👧',
    );
    expect(truncateFileName('abcdef', 0), 'a…f');
  });

  testWidgets('shows the name, the kind and the facts', (tester) async {
    await tester.pumpWidget(
      app(
        const RefractionFileCard(
          name: 'clip.mp4',
          sizeBytes: 2516582,
          duration: Duration(minutes: 3, seconds: 5),
          dimensions: Size(1920, 1080),
        ),
      ),
    );
    expect(find.text('clip.mp4'), findsOneWidget);
    expect(find.text('Video · 2.4 MB · 3:05 · 1920 × 1080'), findsOneWidget);
    expect(find.byType(RefractionIconButton), findsNothing);
  });

  testWidgets('has an icon and a name for every kind', (tester) async {
    final icons = <IconData>{};
    for (final kind in RefractionFileKind.values) {
      await tester.pumpWidget(app(RefractionFileCard(name: 'a', kind: kind)));
      icons.add(tester.widget<Icon>(find.byType(Icon)).icon!);
      expect(
        find.text(const RefractionFileCardLabels().kinds[kind]!),
        findsOneWidget,
      );
    }
    expect(icons, hasLength(RefractionFileKind.values.length));
  });

  testWidgets('takes a kind, a size format and a thumbnail', (tester) async {
    await tester.pumpWidget(
      app(
        RefractionFileCard(
          name: 'notes',
          kind: RefractionFileKind.code,
          sizeBytes: 12,
          formatSize: (bytes) => '$bytes octets',
          thumbnail: const Text('thumb'),
        ),
      ),
    );
    expect(find.text('Code · 12 octets'), findsOneWidget);
    expect(find.text('thumb'), findsOneWidget);
  });

  testWidgets('keeps the full name for a screen reader and the tooltip', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    const name = 'a-very-long-name-of-a-report-about-engines.pdf';
    await tester.pumpWidget(app(const RefractionFileCard(name: name)));

    expect(find.text(name), findsNothing);
    expect(find.textContaining('…'), findsOneWidget);
    expect(find.byTooltip(name), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^$name\nPDF')), findsOneWidget);

    await tester.pumpWidget(
      app(const RefractionFileCard(name: name, maxNameLength: null)),
    );
    expect(find.text(name), findsOneWidget);
    handle.dispose();
  });

  testWidgets('opens apart from its buttons', (tester) async {
    final calls = <String>[];
    await tester.pumpWidget(
      app(
        RefractionFileCard(
          name: 'a.pdf',
          onOpen: () => calls.add('open'),
          onDownload: () => calls.add('download'),
          onCancel: () => calls.add('cancel'),
          onRetry: () => calls.add('retry'),
          actions: [
            RefractionIconButton(
              icon: const Icon(Icons.share),
              label: 'Share',
              onPressed: () => calls.add('share'),
            ),
          ],
        ),
      ),
    );

    await tester.tap(find.text('a.pdf'));
    await tester.tap(find.byTooltip('Download'));
    await tester.tap(find.byTooltip('Share'));
    expect(find.byTooltip('Cancel upload'), findsNothing);
    expect(find.byTooltip('Retry upload'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(calls, ['open', 'download', 'share', 'open']);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    BoxDecoration fill() =>
        tester
                .widget<Container>(
                  find
                      .ancestor(
                        of: find.text('a.pdf'),
                        matching: find.byType(Container),
                      )
                      .first,
                )
                .decoration!
            as BoxDecoration;
    await mouse.moveTo(tester.getCenter(find.text('a.pdf')));
    await tester.pump();
    expect(fill().color, isNotNull);
    await mouse.moveTo(Offset.zero);
    await tester.pump();
    expect(fill().color, isNull);
  });

  testWidgets('shows how far an upload is, and stops it', (tester) async {
    var cancelled = 0;
    Widget card(double? progress) => RefractionFileCard(
      name: 'a.pdf',
      status: RefractionFileCardStatus.uploading,
      progress: progress,
      onCancel: () => cancelled++,
      onDownload: () {},
    );
    LinearProgressIndicator bar() =>
        tester.widget(find.byType(LinearProgressIndicator));

    await tester.pumpWidget(app(card(0.452)));
    expect(find.text('Uploading · 45%'), findsOneWidget);
    expect(bar().value, 0.452);
    expect(bar().semanticsLabel, 'Uploading a.pdf');
    expect(find.byTooltip('Download'), findsNothing);
    await tester.tap(find.byTooltip('Cancel upload'));
    expect(cancelled, 1);

    await tester.pumpWidget(app(card(7)));
    expect(find.text('Uploading · 100%'), findsOneWidget);
    await tester.pumpWidget(app(card(null)));
    expect(find.text('Uploading'), findsOneWidget);
    expect(bar().value, isNull);
    await tester.pumpWidget(app(card(double.nan), still: true));
    await tester.pumpAndSettle();
    expect(bar().value, 1 / 3);
  });

  testWidgets('says why an upload failed and tries again', (tester) async {
    var retried = 0;
    Widget card(String? error) => RefractionFileCard(
      name: 'a.pdf',
      status: RefractionFileCardStatus.failed,
      error: error,
      onRetry: () => retried++,
    );

    await tester.pumpWidget(app(card('  ')));
    expect(find.textContaining('Upload failed'), findsOneWidget);
    await tester.pumpWidget(app(card('Too large')));
    expect(find.textContaining('Too large'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    await tester.tap(find.byTooltip('Retry upload'));
    expect(retried, 1);
  });

  testWidgets('fits large text in a narrow right-to-left space', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        RefractionFileCard(
          name: 'a-very-long-name-of-a-report-about-engines.pdf',
          sizeBytes: 123456789,
          status: RefractionFileCardStatus.failed,
          error: 'The connection was lost before the end',
          onRetry: () {},
        ),
        width: 240,
        scale: 3,
        direction: TextDirection.rtl,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getCenter(find.byTooltip('Retry upload')).dx,
      lessThan(120 + tester.getTopLeft(find.byType(RefractionFileCard)).dx),
    );
  });
}
