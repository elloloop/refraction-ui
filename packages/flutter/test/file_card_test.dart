import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/clock_text.dart';
import 'package:refraction_ui/src/internal/file_info.dart';

import 'theme_sweep.dart';

import 'line_icon_find.dart';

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
  testWidgets('a card with an address is a link, and a press does onOpen', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var opened = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RefractionFileCard(
            name: 'a.pdf',
            href: 'https://example.com/a.pdf',
            onOpen: () => opened++,
          ),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('a.pdf')),
      isSemantics(isLink: true),
    );
    await tester.tap(find.text('a.pdf'));
    expect(opened, 1);
    handle.dispose();
  });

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
    final icons = <RefractionIconShape>{};
    for (final kind in RefractionFileKind.values) {
      await tester.pumpWidget(app(RefractionFileCard(name: 'a', kind: kind)));
      icons.add(
        tester.widget<RefractionIcon>(find.byType(RefractionIcon)).shape,
      );
      expect(
        find.text(const RefractionFileCardLabels().kinds[kind]!),
        findsOneWidget,
      );
    }
    expect(icons, hasLength(RefractionFileKind.values.length));
  });

  testWidgets('takes a kind, a size format and an icon', (tester) async {
    await tester.pumpWidget(
      app(
        RefractionFileCard(
          name: 'notes',
          kind: RefractionFileKind.code,
          sizeBytes: 12,
          formatSize: (bytes) => '$bytes octets',
          icon: const Text('thumb'),
        ),
      ),
    );
    expect(find.text('Code · 12 octets'), findsOneWidget);
    expect(find.text('thumb'), findsOneWidget);
    await tester.pumpWidget(
      app(
        const RefractionFileCard(
          name: 'notes',
          // ignore: deprecated_member_use_from_same_package
          thumbnail: Text('earlier'),
        ),
      ),
    );
    expect(find.text('earlier'), findsOneWidget);
  });

  testWidgets('names a kind that its labels leave out', (tester) async {
    const labels = RefractionFileCardLabels(
      kinds: {RefractionFileKind.pdf: 'PDF-Datei'},
    );
    await tester.pumpWidget(
      app(
        const Column(
          children: [
            RefractionFileCard(name: 'a.pdf', labels: labels),
            RefractionFileCard(name: 'a.zip', labels: labels),
          ],
        ),
      ),
    );
    expect(find.text('PDF-Datei'), findsOneWidget);
    expect(find.text('Archive'), findsOneWidget);
  });

  testWidgets('has the measures of the card on the web', (tester) async {
    Widget card({RefractionFileCardStyle? style}) => app(
      RefractionFileCard(
        name: 'a.pdf',
        status: RefractionFileCardStatus.uploading,
        progress: 0.5,
        onCancel: () {},
        style: style,
      ),
    );
    await tester.pumpWidget(card());
    final box = tester.getRect(find.byType(RefractionFileCard));
    // The line around the card takes room, as on the web.
    expect(box.height, 82);
    // The button is drawn 32 wide, 8 inside the line.
    expect(
      tester.getCenter(findLineIcon(RefractionIcons.closeThin)).dx,
      box.right - 25,
    );
    expect(tester.widget<Text>(find.text('a.pdf')).style!.height, 1.375);
    expect(
      tester.widget<Text>(find.text('Uploading · 50%')).style!.height,
      1.5,
    );

    await tester.pumpWidget(
      card(style: const RefractionFileCardStyle(iconSize: 60)),
    );
    expect(tester.getSize(find.byType(RefractionFileCard)).height, 102);
    expect(
      tester.widget<RefractionIcon>(findLineIcon(RefractionIcons.filePdf)).size,
      30,
    );
  });

  testWidgets('its buttons say which file they belong to', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      app(RefractionFileCard(name: 'a.pdf', onDownload: () {})),
    );
    expect(
      tester.getSemantics(findLineIcon(RefractionIcons.download)),
      isSemantics(label: 'Download', hint: 'a.pdf', isButton: true),
    );
    handle.dispose();
  });

  testWidgets('a card that opens is one button, named by its file', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      app(RefractionFileCard(name: 'a.pdf', onOpen: () {}, onDownload: () {})),
    );
    expect(
      tester.getSemantics(find.text('a.pdf')),
      isSemantics(label: 'a.pdf', hint: 'PDF', isButton: true),
    );
    handle.dispose();
  });

  testWidgets('the hover fill stands in place of the fill of the card', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(RefractionFileCard(name: 'a.pdf', onOpen: () {})),
    );
    final fill = RefractionThemeData.minimalLight().colors.card;
    final filled = find.descendant(
      of: find.byType(RefractionFileCard),
      matching: find.byWidgetPredicate(
        (w) =>
            w is Container &&
            w.decoration is BoxDecoration &&
            (w.decoration! as BoxDecoration).color == fill,
      ),
    );
    expect(filled, findsOneWidget);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('a.pdf')));
    await tester.pumpAndSettle();
    expect(filled, findsNothing);
  });

  testWidgets('stays lit with the pointer on one of its buttons', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(RefractionFileCard(name: 'a.pdf', onOpen: () {}, onDownload: () {})),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.byTooltip('Download')));
    await tester.pumpAndSettle();
    final muted = RefractionThemeData.minimalLight().colors.muted;
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is AnimatedContainer &&
            (w.decoration as BoxDecoration?)?.color ==
                muted.withValues(alpha: 0.5),
      ),
      findsOneWidget,
    );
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
    await tester.pumpAndSettle();
    final muted = RefractionThemeData.minimalLight().colors.muted;
    expect(fill().color, muted.withValues(alpha: 0.5));
    await mouse.down(tester.getCenter(find.text('a.pdf')));
    await tester.pumpAndSettle();
    expect(fill().color, muted.withValues(alpha: 0.8));
    await mouse.up();
    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();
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

    // Glides to its new figure.
    await tester.pumpWidget(app(card(7)));
    expect(find.text('Uploading · 100%'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 100));
    expect(bar().value, inExclusiveRange(0.452, 1));
    await tester.pumpAndSettle();
    expect(bar().value, 1);

    // Without a figure it is a light across the track, and no share of it.
    final handle = tester.ensureSemantics();
    double light() => tester
        .widget<FadeTransition>(
          find.descendant(
            of: find.byType(RefractionFileCard),
            matching: find.byType(FadeTransition),
          ),
        )
        .opacity
        .value;
    await tester.pumpWidget(app(card(null)));
    expect(find.text('Uploading'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Uploading a.pdf')).role,
      SemanticsRole.loadingSpinner,
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(light(), lessThan(1));
    await tester.pumpWidget(app(card(double.nan), still: true));
    await tester.pumpAndSettle();
    expect(light(), 1);
    handle.dispose();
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
    expect(findLineIcon(RefractionIcons.fileAlert), findsOneWidget);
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

  testWidgets('shows all of a long reason', (tester) async {
    const error =
        'This file is larger than the 500 MB your plan allows. Remove it, or '
        'ask an owner for more room.';
    await tester.pumpWidget(
      app(
        const RefractionFileCard(
          name: 'a.zip',
          status: RefractionFileCardStatus.failed,
          error: error,
        ),
        width: 240,
      ),
    );
    final text = tester.widget<Text>(find.text(error));
    expect(text.maxLines, isNull);
    expect(text.overflow, isNull);
    // The sign stands level with the first line, not in the middle of all.
    final sign = tester.getCenter(findLineIcon(RefractionIcons.fileAlert)).dy;
    final lines = tester.getRect(find.text(error));
    expect(sign, lessThan(lines.top + 14));
    expect(lines.height, greaterThan(40));
  });

  testWidgets('the focus ring goes around the whole card', (tester) async {
    await tester.pumpWidget(
      app(RefractionFileCard(name: 'a.pdf', onOpen: () {}, onDownload: () {})),
    );
    Finder ring() => find.byWidgetPredicate(
      (w) =>
          w is DecoratedBox &&
          w.position == DecorationPosition.foreground &&
          (w.decoration as BoxDecoration).border?.top.color ==
              RefractionThemeData.minimalLight().colors.ring,
    );
    expect(ring(), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(
      tester.getRect(ring()),
      tester.getRect(find.byType(RefractionFileCard)),
    );
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const theme = RefractionFileCardStyle(
      background: Color(0xFF112233),
      nameStyle: TextStyle(fontSize: 20),
    );
    Future<(Color?, TextStyle?)> pump(
      List<RefractionComponentStyle<dynamic>> styles,
      RefractionFileCardStyle? style,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.minimalLight().copyWith(
              componentStyles: styles,
            ),
            child: Align(
              child: RefractionFileCard(name: 'a.pdf', style: style),
            ),
          ),
        ),
      );
      final box = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(RefractionFileCard),
              matching: find.byType(Container),
            )
            .first,
      );
      return (
        (box.decoration! as BoxDecoration).color,
        tester.widget<Text>(find.text('a.pdf')).style,
      );
    }

    final tokens = RefractionThemeData.minimalLight();
    final (plain, text) = await pump(const [], null);
    expect(plain, tokens.colors.card);
    expect(text!.fontSize, tokens.resolvedTypography.body.fontSize);
    final (themed, large) = await pump(const [theme], null);
    expect(themed, const Color(0xFF112233));
    expect(large!.fontSize, 20);
    final (own, green) = await pump(
      const [theme],
      const RefractionFileCardStyle(
        background: Color(0xFF445566),
        nameStyle: TextStyle(color: Color(0xFF00FF00)),
      ),
    );
    expect(own, const Color(0xFF445566));
    expect(green!.fontSize, 20);
    expect(green.color, const Color(0xFF00FF00));
    expect(theme.merge(null), same(theme));
  });

  expectReadableInEveryTheme(
    'a file card in every state',
    () => Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RefractionFileCard(
            name: 'report.pdf',
            sizeBytes: 2400000,
            onOpen: () {},
            onDownload: () {},
          ),
          RefractionFileCard(
            name: 'interviews.mp4',
            sizeBytes: 420000000,
            status: RefractionFileCardStatus.uploading,
            progress: 0.45,
            onCancel: () {},
          ),
          RefractionFileCard(
            name: 'whiteboard.heic',
            sizeBytes: 3100000,
            status: RefractionFileCardStatus.failed,
            error: 'Connection lost. Check your network and try again.',
            onRetry: () {},
          ),
        ],
      ),
    ),
  );
}
