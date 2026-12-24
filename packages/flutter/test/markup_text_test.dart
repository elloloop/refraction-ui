import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'widget_test_helper.dart';

void main() {
  RichText line(WidgetTester tester) =>
      tester.widget(find.byType(RichText).first);

  TextStyle? styleOf(WidgetTester tester, String text) {
    TextStyle? style;
    line(tester).text.visitChildren((span) {
      if (span is TextSpan && span.text == text) style = span.style;
      return true;
    });
    return style;
  }

  testWidgets('draws bold words, code and widgets in the line', (tester) async {
    await tester.pumpWidget(
      themed(
        const RefractionMarkupText(
          'Press {key}, choose **Privacy** and run `x`',
          inline: {'key': Icon(Icons.keyboard)},
          style: TextStyle(fontSize: 16),
          strongStyle: TextStyle(color: Colors.red),
        ),
      ),
    );
    expect(find.byIcon(Icons.keyboard), findsOneWidget);
    expect(styleOf(tester, 'Privacy')!.fontWeight, FontWeight.w600);
    expect(styleOf(tester, 'Privacy')!.color, Colors.red);
    expect(styleOf(tester, 'x')!.fontSize, 14);
    expect(styleOf(tester, 'x')!.fontFamily, isNotNull);
  });

  testWidgets('reports a token without a widget and draws nothing for it', (
    tester,
  ) async {
    final reports = <String?>[];
    final print = debugPrint;
    debugPrint = (message, {wrapWidth}) => reports.add(message);
    await tester.pumpWidget(themed(const RefractionMarkupText('a{b}c')));
    debugPrint = print;
    expect(reports.single, contains('"{b}" has no widget'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('follows a new text', (tester) async {
    await tester.pumpWidget(themed(const RefractionMarkupText('one')));
    await tester.pumpWidget(themed(const RefractionMarkupText('**two**')));
    expect(find.text('two', findRichText: true), findsOneWidget);
  });

  group('a link', () {
    Widget link(void Function(Uri)? open) => themed(
      RefractionMarkupText(
        'See **www.example.com** now',
        mode: RefractionMarkupMode.message,
        onLinkTap: open,
      ),
    );

    testWidgets('opens by a tap and by the keyboard', (tester) async {
      final opened = <String>[];
      await tester.pumpWidget(link((uri) => opened.add('$uri')));
      await tester.tap(find.text('www.example.com'));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(opened, ['https://www.example.com', 'https://www.example.com']);
    });

    testWidgets('is a link for a screen reader', (tester) async {
      await tester.pumpWidget(link((_) {}));
      expect(
        tester.getSemantics(find.text('www.example.com')),
        isSemantics(
          label: 'www.example.com',
          isLink: true,
          isButton: false,
          hasTapAction: true,
        ),
      );
    });

    testWidgets('is heavier under the pointer', (tester) async {
      await tester.pumpWidget(link((_) {}));
      await hover(tester, find.text('www.example.com'));
      final text = tester.widget<Text>(find.text('www.example.com'));
      expect(text.style!.decorationThickness, 2);
      expect(text.style!.fontWeight, FontWeight.w600);
    });

    testWidgets('is plain text when nothing opens it', (tester) async {
      await tester.pumpWidget(link(null));
      expect(
        find.text('See www.example.com now', findRichText: true),
        findsOneWidget,
      );
    });
  });

  group('a mention', () {
    const ada = RefractionMention(id: 'ada', start: 3, end: 7);

    Widget mention([ValueChanged<RefractionMention>? onTap]) => themed(
      RefractionMarkupText(
        'hi @ada',
        mode: RefractionMarkupMode.message,
        mentions: const [ada],
        onMentionTap: onTap,
      ),
    );

    testWidgets('is a button only when a press does something', (tester) async {
      final tapped = <RefractionMention>[];
      await tester.pumpWidget(mention(tapped.add));
      await hover(tester, find.text('@ada'));
      await tester.tap(find.text('@ada'));
      expect(tapped, [ada]);
      expect(
        tester.getSemantics(find.text('@ada')),
        isSemantics(label: '@ada', isButton: true),
      );

      await tester.pumpWidget(mention());
      expect(
        tester.getSemantics(find.text('@ada')),
        isSemantics(isButton: false, hasTapAction: false),
      );
    });
  });

  testWidgets(
    'large text makes a link or a widget as large as the words around it',
    (tester) async {
      Future<double> height(
        double scale,
        String text,
        RefractionMarkupMode mode,
        String drawn,
      ) async {
        await tester.pumpWidget(
          themed(
            MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: RefractionMarkupText(
                text,
                mode: mode,
                inline: const {'key': Text('Esc')},
                onLinkTap: (_) {},
              ),
            ),
          ),
        );
        return tester.getRect(find.text(drawn)).height;
      }

      for (final (text, mode, drawn) in [
        ('https://x.com', RefractionMarkupMode.message, 'https://x.com'),
        ('Press {key}', RefractionMarkupMode.markup, 'Esc'),
      ]) {
        final normal = await height(1, text, mode, drawn);
        expect(
          await height(2, text, mode, drawn),
          moreOrLessEquals(normal * 2, epsilon: 2),
          reason: text,
        );
      }
    },
  );
}
