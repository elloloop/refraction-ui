import 'package:refraction_ui/src/internal/link_address.dart';
import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/punycode.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

/// A single clear pixel.
final _pixel = MemoryImage(
  base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB'
    '0C8AAAAASUVORK5CYII=',
  ),
);

final _broken = MemoryImage(base64Decode('AAAA'));

Widget app(
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  double width = 400,
  double scale = 1,
}) => MaterialApp(
  home: RefractionTheme(
    data: RefractionThemeData.minimalLight(),
    child: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(scale)),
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

const _page = RefractionLinkMetadata(
  url: 'https://www.Example.com/notes',
  siteName: ' Example Journal ',
  title: 'Notes',
  description: 'About the engine',
);

void main() {
  testWidgets('shows the site, its host, the title and the description', (
    tester,
  ) async {
    await tester.pumpWidget(app(const RefractionLinkPreview(metadata: _page)));

    expect(find.text('Example Journal'), findsOneWidget);
    expect(find.text('example.com'), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('About the engine'), findsOneWidget);
  });

  testWidgets('falls back to the host, keeping a port and spelling out '
      'other alphabets', (tester) async {
    Future<void> show(String url, {String? title, String? site}) =>
        tester.pumpWidget(
          app(
            RefractionLinkPreview(
              metadata: RefractionLinkMetadata(
                url: url,
                title: title,
                siteName: site,
              ),
            ),
          ),
        );

    await show('http://example.com:8080', title: '  ');
    expect(find.text('example.com:8080'), findsOneWidget);

    await show('https://bücher.example/x', title: 'Books');
    expect(find.text('xn--bcher-kva.example'), findsOneWidget);

    await show('https://example.com', site: 'Example');
    expect(find.text('Example'), findsOneWidget);
  });

  test('writes a host as browsers do', () {
    expect(asciiHost('münchen.de'), 'xn--mnchen-3ya.de');
    expect(asciiHost('παράδειγμα.δοκιμή'), 'xn--hxajbheg2az3al.xn--jxalpdlp');
    expect(asciiHost('例え.テスト'), 'xn--r8jz45g.xn--zckzah');
    expect(asciiHost('example.com'), 'example.com');
  });

  testWidgets('shows nothing for an address that is not a web page', (
    tester,
  ) async {
    for (final url in ['javascript:alert(1)', '/notes', 'https://', '::']) {
      await tester.pumpWidget(
        app(
          RefractionLinkPreview(
            metadata: RefractionLinkMetadata(url: url, title: 'Notes'),
          ),
        ),
      );
      expect(find.text('Notes'), findsNothing, reason: url);
    }
  });

  testWidgets('shows nothing for a host that no browser opens', (tester) async {
    for (final host in [
      '%ff',
      'a%80b.example',
      'bank.example%2F.evil.example',
      'bank.example%40evil.example',
      'bank.example%20.evil.example',
    ]) {
      await tester.pumpWidget(
        app(
          RefractionLinkPreview(
            metadata: RefractionLinkMetadata(
              url: 'https://$host/page',
              title: 'Title',
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull, reason: host);
      expect(find.byType(Text), findsNothing, reason: host);
    }
  });

  testWidgets('opens as a link, by touch, mouse and keyboard', (tester) async {
    final handle = tester.ensureSemantics();
    final opened = <Uri>[];
    await tester.pumpWidget(
      app(RefractionLinkPreview(metadata: _page, onOpen: opened.add)),
    );

    expect(
      tester.getSemantics(find.bySemanticsLabel('Notes, Example Journal')),
      isSemantics(isLink: true, hint: 'example.com, About the engine'),
    );
    await tester.tap(find.text('Notes'));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(opened, hasLength(2));
    expect(opened.first.path, '/notes');

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('Notes')));
    await tester.pump();
    expect(
      tester.widget<Text>(find.text('Notes')).style!.decoration,
      TextDecoration.underline,
    );
    handle.dispose();
  });

  testWidgets('a long site name does not push the host out', (tester) async {
    await tester.pumpWidget(
      app(
        RefractionLinkPreview(
          metadata: RefractionLinkMetadata(
            url: 'https://evil.example',
            siteName: 'bank.example ' * 20,
            title: 'Sign in',
          ),
        ),
      ),
    );
    final host = tester.getRect(find.text('evil.example'));
    final card = tester.getRect(find.byType(RefractionLinkPreview));
    expect(host.width, greaterThan(40));
    expect(host.right, lessThan(card.right));
  });

  testWidgets('its style sets a compact one apart, and the pointer', (
    tester,
  ) async {
    Future<BoxDecoration> show(RefractionLinkPreviewVariant variant) async {
      await tester.pumpWidget(
        app(
          RefractionLinkPreview(
            metadata: RefractionLinkMetadata(
              url: _page.url,
              title: _page.title,
              siteName: _page.siteName,
              siteIcon: _pixel,
            ),
            variant: variant,
            dismissIcon: const Icon(Icons.delete),
            onOpen: (_) {},
            onDismiss: () {},
            style: const RefractionLinkPreviewStyle(
              titleStyle: TextStyle(fontSize: 21),
              compactTitleStyle: TextStyle(fontSize: 9),
              padding: EdgeInsets.all(20),
              compactPadding: EdgeInsets.all(5),
              siteIconSize: 11,
              hoverShadow: [BoxShadow(blurRadius: 7)],
              duration: Duration.zero,
            ),
          ),
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(find.text('Notes')));
      await tester.pumpAndSettle();
      await mouse.removePointer();
      return tester
              .widget<AnimatedContainer>(find.byType(AnimatedContainer))
              .decoration!
          as BoxDecoration;
    }

    double title() => tester.widget<Text>(find.text('Notes')).style!.fontSize!;
    double start() =>
        tester.getTopLeft(find.byType(ClipRRect)).dx -
        tester.getTopLeft(find.byType(RefractionLinkPreview)).dx;

    final hovered = await show(RefractionLinkPreviewVariant.full);
    expect(hovered.boxShadow, const [BoxShadow(blurRadius: 7)]);
    expect((title(), start()), (21, 21));
    expect(tester.getSize(find.byType(ClipRRect)), const Size(11, 11));
    expect(find.byIcon(Icons.delete), findsOneWidget);
    await show(RefractionLinkPreviewVariant.compact);
    expect((title(), start()), (9, 6));
  });

  testWidgets('is removed without being opened', (tester) async {
    var opened = 0, removed = 0;
    await tester.pumpWidget(
      app(
        RefractionLinkPreview(
          metadata: _page,
          onOpen: (_) => opened++,
          onDismiss: () => removed++,
        ),
      ),
    );
    await tester.tap(find.byTooltip('Remove preview'));
    expect((opened, removed), (0, 1));
  });

  testWidgets('keeps the picture in shape, in both variants', (tester) async {
    Future<Size> picture({
      double? width,
      double? height,
      RefractionLinkPreviewVariant variant = RefractionLinkPreviewVariant.full,
      ImageProvider? image,
    }) async {
      await tester.pumpWidget(
        app(
          RefractionLinkPreview(
            variant: variant,
            metadata: RefractionLinkMetadata(
              url: 'https://example.com',
              image: image ?? _pixel,
              siteIcon: image ?? _pixel,
              imageWidth: width,
              imageHeight: height,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getSize(find.byType(AspectRatio));
    }

    expect((await picture()).aspectRatio, closeTo(1200 / 630, 0.01));
    expect((await picture(width: 900, height: 100)).aspectRatio, 4);
    expect((await picture(width: 100, height: 900)).aspectRatio, 1);
    expect(
      await picture(variant: RefractionLinkPreviewVariant.compact),
      const Size(64, 64),
    );
    expect((await picture(image: _broken)).height, greaterThan(100));
    expect(tester.takeException(), isNull);
  });

  testWidgets('fits large text in a narrow right-to-left space', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        RefractionLinkPreview(
          variant: RefractionLinkPreviewVariant.compact,
          metadata: RefractionLinkMetadata(
            url: 'https://example.com',
            siteName: 'A very long name of a journal of engines',
            title: 'A very long title about the engine and its notes',
            image: _pixel,
          ),
          onDismiss: () {},
        ),
        width: 240,
        scale: 3,
        direction: TextDirection.rtl,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getCenter(find.byType(AspectRatio)).dx,
      greaterThan(tester.getCenter(find.byTooltip('Remove preview')).dx),
    );
  });

  expectReadableInEveryTheme(
    'a link preview, large and small, with and without a picture',
    () => Padding(
      padding: const EdgeInsets.all(16),
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          for (final variant in RefractionLinkPreviewVariant.values)
            for (final image in [null, _broken])
              SizedBox(
                width: 400,
                child: RefractionLinkPreview(
                  variant: variant,
                  metadata: RefractionLinkMetadata(
                    url: _page.url,
                    siteName: _page.siteName,
                    title: _page.title,
                    description: _page.description,
                    image: image,
                    imageWidth: 400,
                    imageHeight: 100,
                  ),
                  onOpen: (_) {},
                  onDismiss: () {},
                ),
              ),
        ],
      ),
    ),
  );

  testWidgets('its own style wins over the one of the theme, field by field', (
    tester,
  ) async {
    const brand = Color(0xFF112233);
    const own = Color(0xFF445566);
    Future<void> show([RefractionLinkPreviewStyle? style]) => tester.pumpWidget(
      themed(
        RefractionLinkPreview(metadata: _page, style: style),
        theme: RefractionThemeData.light().copyWith(
          componentStyles: const [
            RefractionLinkPreviewStyle(
              background: brand,
              titleStyle: TextStyle(color: brand, fontSize: 21),
            ),
          ],
        ),
      ),
    );
    TextStyle title() => tester.widget<Text>(find.text('Notes')).style!;
    Color? fill() =>
        (tester
                    .widget<AnimatedContainer>(find.byType(AnimatedContainer))
                    .decoration!
                as BoxDecoration)
            .color;

    await show();
    expect(fill(), brand);
    expect(title().color, brand);
    expect(title().fontSize, 21);

    await show(
      const RefractionLinkPreviewStyle(titleStyle: TextStyle(color: own)),
    );
    expect(fill(), brand);
    expect(title().color, own);
    expect(title().fontSize, 21);
  });

  testWidgets('in a web page its link is written as a browser writes it, and '
      'says that it opens a new tab', (tester) async {
    final handle = tester.ensureSemantics();
    final browser = _Followed();
    debugLinkBrowser = browser;
    addTearDown(() => debugLinkBrowser = null);
    final opened = <Uri>[];
    await tester.pumpWidget(
      app(
        RefractionLinkPreview(
          onOpen: opened.add,
          metadata: const RefractionLinkMetadata(
            url: 'https://münchen.example/brief',
            title: 'Brief',
          ),
        ),
      ),
    );
    final node = tester.getSemantics(find.bySemanticsLabel(RegExp('^Brief')));
    expect(
      node.getSemanticsData().label,
      'Brief, xn--mnchen-3ya.example, opens in a new tab',
    );
    expect(
      node.getSemanticsData().linkUrl,
      Uri.parse('https://xn--mnchen-3ya.example/brief'),
    );
    await tester.tap(find.text('Brief'));
    expect(opened, hasLength(1));
    expect(browser.followed, isEmpty);
    handle.dispose();
  });

  testWidgets('takes the width up to its most, and a broken icon no room', (
    tester,
  ) async {
    Future<double> siteStart(ImageProvider? icon) async {
      await tester.pumpWidget(
        app(
          Align(
            child: RefractionLinkPreview(
              metadata: RefractionLinkMetadata(
                url: 'https://example.com',
                siteName: 'Journal',
                title: 'Notes',
                siteIcon: icon,
              ),
            ),
          ),
          width: 600,
        ),
      );
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();
      return tester.getTopLeft(find.text('Journal')).dx;
    }

    final without = await siteStart(null);
    expect(await siteStart(_broken), without);
    final card = find.descendant(
      of: find.byType(RefractionLinkPreview),
      matching: find.byType(AnimatedContainer),
    );
    expect(tester.getSize(card).width, 448);
  });
}

class _Followed implements LinkBrowser {
  final followed = <String>[];

  @override
  void follow(Uri address, {required bool newTab}) => followed.add('$address');

  @override
  void holdClicks() {}

  @override
  void pressedByKey() {}
}
