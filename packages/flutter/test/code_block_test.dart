import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

/// The colour of each piece of [code] that has one of its own, without those
/// of brackets.
Map<String, Color> colorsOf(WidgetTester tester, String code) {
  final found = <String, Color>{};
  tester.widget<Text>(find.text(code)).textSpan!.visitChildren((span) {
    if (span case TextSpan(
      :final text?,
      style: TextStyle(:final color?),
    ) when !RegExp(r'^[^\w"/]+$').hasMatch(text)) {
      found[text] = color;
    }
    return true;
  });
  return found;
}

void main() {
  final copied = <String>[];

  setUp(() {
    copied.clear();
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') {
            copied.add((call.arguments as Map)['text'] as String);
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  Future<void> show(
    WidgetTester tester,
    Widget child, {
    RefractionThemeData? data,
  }) => tester.pumpWidget(
    MaterialApp(
      home: RefractionTheme(
        data: data ?? RefractionThemeData.light(),
        child: Scaffold(body: child),
      ),
    ),
  );

  testWidgets('Copies the code, says so, and is ready again', (tester) async {
    await show(tester, const RefractionCodeBlock(code: 'let x = 1;'));
    await tester.tap(find.text('Copy'));
    await tester.pump();
    expect(copied, ['let x = 1;']);
    expect(find.text('Copied'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Copied'));
    await tester.pump(const Duration(milliseconds: 1500));
    expect(find.text('Copied'), findsOneWidget, reason: 'copied once more');
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Copy'), findsOneWidget);
  });

  testWidgets('Goes away while the button still says Copied', (tester) async {
    await show(tester, const RefractionCodeBlock(code: 'x'));
    await tester.tap(find.text('Copy'));
    await tester.pump();
    await show(tester, const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Has no header without a language and a copy button', (
    tester,
  ) async {
    await show(
      tester,
      const RefractionCodeBlock(code: 'x', showCopyButton: false),
    );
    expect(find.byType(RefractionButton), findsNothing);
    expect(find.byType(Text), findsOneWidget);
  });

  testWidgets('A header of its own stands in place of the language', (
    tester,
  ) async {
    await show(
      tester,
      const RefractionCodeBlock(
        code: 'return',
        language: 'js',
        header: Text('index.js'),
      ),
    );
    expect(find.text('index.js'), findsOneWidget);
    expect(find.text('js'), findsNothing);
    final look = DefaultTextStyle.of(tester.element(find.text('index.js')));
    expect(look.style.fontSize, 12);
    expect(look.style.fontWeight, isNot(FontWeight.w500));
    expect(colorsOf(tester, 'return'), {
      'return': RefractionThemeData.light().colors.primaryText,
    });
  });

  testWidgets('Colours the code of a language that it knows', (tester) async {
    final colors = RefractionThemeData.light().colors;
    const code = 'return greet("a", 1); // x';
    await show(tester, const RefractionCodeBlock(code: code, language: 'js'));
    expect(colorsOf(tester, code), {
      'return': colors.primaryText,
      'greet': colors.infoText,
      '"a"': colors.successText,
      '1': colors.pendingText,
      '// x': colors.mutedForeground,
    });

    await show(tester, const RefractionCodeBlock(code: code));
    expect(colorsOf(tester, code), isEmpty);
  });

  testWidgets('Code runs from left to right on every page', (tester) async {
    await tester.pumpWidget(
      themed(
        RefractionCodeBlock(code: 'word ' * 200, showCopyButton: false),
        direction: TextDirection.rtl,
        width: 300,
      ),
    );
    await tester.pump();
    final code = find.textContaining('word');
    expect(
      tester.renderObject<RenderParagraph>(find.byType(RichText)).textDirection,
      TextDirection.ltr,
    );
    expect(
      tester.getTopLeft(code).dx,
      greaterThan(0),
      reason: 'the start of the line shows',
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    expect(
      tester
          .widget<SingleChildScrollView>(find.byType(SingleChildScrollView))
          .controller!
          .offset,
      greaterThan(0),
    );
  });

  testWidgets('Arrow keys scroll a long line', (tester) async {
    await show(
      tester,
      RefractionCodeBlock(code: 'word ' * 200, showCopyButton: false),
    );
    await tester.pump();
    final scroll = tester.widget<SingleChildScrollView>(
      find.byType(SingleChildScrollView),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    expect(scroll.controller!.offset, greaterThan(0));
  });

  testWidgets(
    'Its style beats the style of the theme, which beats the tokens',
    (tester) async {
      const code = RefractionCodeBlock(code: 'x', showCopyButton: false);
      Color? fill() =>
          (tester.widget<Container>(find.byType(Container).first).decoration!
                  as BoxDecoration)
              .color;
      TextStyle text() => tester.widget<Text>(find.text('x')).style!;

      final tokens = RefractionThemeData.light();
      await show(tester, code);
      expect(fill(), tokens.colors.surfaceSubtle);
      expect(text().color, tokens.colors.foreground);

      const red = Color(0xFFAA0000);
      const blue = Color(0xFF0000AA);
      final themed = tokens.copyWith(
        componentStyles: const [
          RefractionCodeBlockStyle(
            background: red,
            codeStyle: TextStyle(color: red, fontSize: 18),
          ),
        ],
      );
      await show(tester, code, data: themed);
      expect(fill(), red);
      expect(text().color, red);

      await show(
        tester,
        const RefractionCodeBlock(
          code: 'x',
          showCopyButton: false,
          style: RefractionCodeBlockStyle(
            background: blue,
            codeStyle: TextStyle(color: blue),
          ),
        ),
        data: themed,
      );
      expect(fill(), blue);
      expect(text().color, blue);
      expect(text().fontSize, 18);
    },
  );

  testWidgets('The colours of its syntax merge with those of the theme', (
    tester,
  ) async {
    const red = Color(0xFFAA0000);
    const blue = Color(0xFF0000AA);
    const code = 'return "a" 1';
    await show(
      tester,
      const RefractionCodeBlock(
        code: code,
        language: 'js',
        style: RefractionCodeBlockStyle(
          syntaxColors: RefractionSyntaxColors(string: blue),
        ),
      ),
      data: RefractionThemeData.light().copyWith(
        componentStyles: const [
          RefractionCodeBlockStyle(
            syntaxColors: RefractionSyntaxColors(keyword: red, string: red),
          ),
        ],
      ),
    );
    expect(colorsOf(tester, code), {
      'return': red,
      '"a"': blue,
      '1': RefractionThemeData.light().colors.pendingText,
    });
  });

  expectReadableInEveryTheme(
    'A code block',
    () => const Column(
      children: [
        RefractionCodeBlock(
          language:
              'a-language-with-a-name-that-is-far-too-long-for-the-header',
          code: 'final greeting = "hello";',
        ),
        RefractionCodeBlock(
          language: 'dart',
          header: Text('greeting.dart'),
          code: 'class A { final n = f(1, "x"); } // a comment',
        ),
        RefractionCodeBlock(language: 'dart', showCopyButton: false, code: ''),
      ],
    ),
    size: const Size(360, 700),
  );

  for (final MapEntry(key: name, value: data) in themeSweep.entries) {
    testWidgets('"Copied" is readable under the pointer in $name', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await show(tester, const RefractionCodeBlock(code: 'x'), data: data);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text('Copy')));
      await tester.tap(find.text('Copy'));
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      expect(find.text('Copied'), findsOneWidget);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await tester.pump(const Duration(seconds: 3));
      handle.dispose();
    });
  }

  Future<void> pumpPlain(WidgetTester tester, Widget child) =>
      tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.minimalLight(),
            child: Scaffold(
              body: Align(alignment: Alignment.topLeft, child: child),
            ),
          ),
        ),
      );

  testWidgets('A final line break starts no line, and no code takes none', (
    tester,
  ) async {
    Future<double> heightOf(String code) async {
      await pumpPlain(
        tester,
        RefractionCodeBlock(code: code, showCopyButton: false),
      );
      return tester.getSize(find.byType(RefractionCodeBlock)).height;
    }

    final one = await heightOf('a');
    expect(await heightOf('a\n'), one);
    // Lines are whole pixels high, as in a browser.
    expect(await heightOf('a\nb') - one, 23);
    expect(one - await heightOf(''), 23);
  });

  testWidgets('Code marked up by the app is drawn, the code is copied', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await pumpPlain(
      tester,
      const RefractionCodeBlock(
        code: 'plain',
        highlighted: TextSpan(text: 'marked up'),
      ),
    );
    expect(find.textContaining('marked up'), findsOneWidget);
    await tester.tap(find.text('Copy'));
    await tester.pump(const Duration(seconds: 3));
    expect(copied, 'plain');
  });

  testWidgets('A refused clipboard is not said to be copied', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          throw PlatformException(code: 'copy_fail');
        }
        return null;
      },
    );
    await pumpPlain(tester, const RefractionCodeBlock(code: 'x'));
    await tester.tap(find.text('Copy'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
    expect(find.text('Copied'), findsNothing);
  });

  testWidgets('The ring of Copy stands on its edge', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: const Scaffold(body: RefractionCodeBlock(code: 'x')),
        ),
      ),
    );
    final copy = tester.widget<RefractionButton>(find.byType(RefractionButton));
    expect(copy.style!.ringGap, 0);
  });

  testWidgets('Tabs in marked-up code reach their stops', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: const Scaffold(
            body: RefractionCodeBlock(
              code: 'ab\tc',
              highlighted: TextSpan(
                children: [
                  TextSpan(text: 'ab'),
                  TextSpan(text: '\tc'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('ab  c'), findsOneWidget);
  });
}
