import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _long =
    'A very long run of words that has to wrap, with one that cannot: '
    'https://example.com/a/very/long/address/that/has/no/place/to/break/at/all';

final _cases = <String, Widget>{
  'markdown': const RefractionMarkdownRenderer(
    content: '# Heading\n\n$_long\n\n- [x] done\n- `code`\n\n> quoted',
  ),
  'markup': const RefractionMarkupText('**bold** `code` $_long'),
  'highlight': const RefractionHighlightText(_long, query: 'long'),
  'animated': const RefractionAnimatedText(text: _long),
  'typewriter': const RefractionTypewriterText(text: _long),
  'sticky': const RefractionStickyNote(text: _long, author: 'Ada'),
  'editor': const RefractionRichEditor(
    initialValue: '## Title\n- **bold** $_long',
    showCount: true,
    maxLength: 2000,
  ),
  'slides': const SizedBox(
    height: 480,
    child: RefractionSlideViewer(
      slides: [
        SlideData(
          id: '1',
          type: SlideType.lesson,
          content: '<h1>Title</h1><p>$_long</p><ul><li>$_long</li></ul>',
        ),
      ],
    ),
  ),
  'protected': const RefractionContentProtection(
    watermarkText: 'Draft',
    child: Text(_long),
  ),
};

void main() {
  for (final entry in _cases.entries) {
    for (final direction in TextDirection.values) {
      testWidgets('${entry.key} fits a narrow ${direction.name} screen with '
          'large text and no motion', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: RefractionTheme(
              data: RefractionThemeData.minimalLight(),
              child: MediaQuery(
                data: const MediaQueryData(
                  size: Size(320, 640),
                  textScaler: TextScaler.linear(2),
                  disableAnimations: true,
                ),
                child: Directionality(
                  textDirection: direction,
                  child: Scaffold(
                    body: SingleChildScrollView(
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: SizedBox(width: 320, child: entry.value),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 20));
        expect(tester.takeException(), isNull);
      });
    }
  }
}
