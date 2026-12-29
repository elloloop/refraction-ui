import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/src/internal/link_address.dart';
import 'package:refraction_ui/src/internal/press_look.dart';

import 'widget_test_helper.dart';

class _Browser implements LinkBrowser {
  final followed = <(String, bool)>[];
  var held = false;
  var keys = 0;

  @override
  void follow(Uri address, {required bool newTab}) =>
      followed.add(('$address', newTab));

  @override
  void holdClicks() => held = true;

  @override
  void pressedByKey() => keys++;
}

void main() {
  test('only the addresses of pages, mail and calls are followed', () {
    for (final href in [
      'https://example.com/a',
      'http://example.com',
      'mailto:a@example.com',
      'tel:+15550100',
      '/docs',
      '../up',
      '#part',
      '?page=2',
    ]) {
      expect(linkAddress(href), Uri.parse(href), reason: href);
    }
    for (final href in [
      null,
      '',
      'javascript:alert(1)',
      'JavaScript:alert(1)',
      'data:text/html,x',
      'vbscript:x',
      'file:///etc/hosts',
    ]) {
      expect(linkAddress(href), isNull, reason: '$href');
    }
  });

  final address = Uri.parse('https://example.com/a');
  Widget link({VoidCallback? onPressed, Uri? url}) => themed(
    PressLook(
      link: true,
      linkUrl: url,
      onPressed: onPressed,
      builder: (context, hovered, focused, held) => const Text('Docs'),
    ),
  );

  Future<void> key(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pump();
  }

  group('in a web page', () {
    late _Browser browser;
    setUp(() => debugLinkBrowser = browser = _Browser());
    tearDown(() => debugLinkBrowser = null);

    testWidgets('a press does the callback and nothing else', (tester) async {
      var presses = 0;
      await tester.pumpWidget(link(onPressed: () => presses++, url: address));
      await tester.tap(find.text('Docs'));
      expect(presses, 1);
      expect(browser.followed, isEmpty);
      // The browser's own following of the click is held back.
      expect(browser.held, isTrue);
    });

    testWidgets('without a callback a press follows the address', (
      tester,
    ) async {
      await tester.pumpWidget(link(url: address));
      await tester.tap(find.text('Docs'));
      expect(browser.followed, [('$address', false)]);
    });

    testWidgets('Ctrl and the middle button open a new tab', (tester) async {
      var presses = 0;
      await tester.pumpWidget(link(onPressed: () => presses++, url: address));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.tap(find.text('Docs'));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.tap(find.text('Docs'), buttons: kTertiaryButton);
      expect(presses, 0);
      expect(browser.followed, [('$address', true), ('$address', true)]);
    });

    testWidgets('a screen reader hears a link with its address', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(link(url: address));
      final node = tester.getSemantics(find.text('Docs'));
      expect(node, isSemantics(isLink: true, isButton: false, label: 'Docs'));
      expect(node.getSemanticsData().linkUrl, address);
      expect(node.getSemanticsData().identifier, linkIdentifier);
      handle.dispose();
    });

    testWidgets('one without an address is a button there', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(link(onPressed: () {}));
      expect(
        tester.getSemantics(find.text('Docs')),
        isSemantics(isButton: true, isLink: false),
      );
      handle.dispose();
    });

    testWidgets('a script is not followed, and the link is turned off', (
      tester,
    ) async {
      await tester.pumpWidget(link(url: Uri.parse('javascript:alert(1)')));
      await tester.tap(find.text('Docs'));
      expect(browser.followed, isEmpty);
    });

    testWidgets('Enter follows it and Space does not', (tester) async {
      await tester.pumpWidget(link(url: address));
      await key(tester, LogicalKeyboardKey.tab);
      await key(tester, LogicalKeyboardKey.space);
      expect(browser.followed, isEmpty);
      await key(tester, LogicalKeyboardKey.enter);
      expect(browser.followed, hasLength(1));
    });

    testWidgets('the page is told of a key, and not of a press', (
      tester,
    ) async {
      var presses = 0;
      await tester.pumpWidget(link(onPressed: () => presses++, url: address));
      await tester.tap(find.text('Docs'));
      expect(browser.keys, 0);
      await key(tester, LogicalKeyboardKey.tab);
      await key(tester, LogicalKeyboardKey.enter);
      expect(presses, 2);
      // So the click some browsers make of the key is not a second press.
      expect(browser.keys, 1);
    });
  });

  group('outside of a web page', () {
    testWidgets('a link with a callback does it, and is a link', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var presses = 0;
      await tester.pumpWidget(link(onPressed: () => presses++, url: address));
      await tester.tap(find.text('Docs'));
      expect(presses, 1);
      expect(
        tester.getSemantics(find.text('Docs')),
        isSemantics(isLink: true, isEnabled: true),
      );
      handle.dispose();
    });

    testWidgets('one with an address alone cannot open and is turned off', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(link(url: address));
      await tester.tap(find.text('Docs'));
      expect(tester.takeException(), isNull);
      expect(
        tester.getSemantics(find.text('Docs')),
        isSemantics(isLink: true, isEnabled: false),
      );
      handle.dispose();
    });
  });
}
