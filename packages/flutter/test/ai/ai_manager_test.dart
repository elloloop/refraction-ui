import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'fakes.dart';

void main() {
  group('createAI', () {
    test('keeps the order of adding, also when a name is replaced', () async {
      final ai = createAI()
        ..addProvider('a', FakeAI('a'))
        ..addProvider('b', FakeAI('b'))
        ..addProvider('a', FakeAI('a2'));
      expect(ai.providers, ['a', 'b']);
      expect(await ai.generateText('p'), 'a2');
      ai.providers.clear();
      expect(ai.providers, ['a', 'b']);
      ai
        ..removeProvider('a')
        ..removeProvider('missing');
      expect(ai.providers, ['b']);
    });

    test('takes the named provider and passes the options on', () async {
      final b = FakeAI('b');
      final ai = createAI()
        ..addProvider('a', FakeAI('a'))
        ..addProvider('b', b);
      const opts = RefractionGenerateOptions(provider: 'b', extra: {'k': 1});
      expect(await ai.generateJSON<String>('p', opts), 'b');
      expect(b.prompts, ['p']);
      expect(b.options.single, same(opts));
    });

    test('takes the router choice, else the default', () async {
      RefractionRouterContext? seen;
      final ai =
          createAI(
              RefractionAIConfig(
                defaultProvider: 'b',
                router: (request, context) {
                  seen = context;
                  return request.intent ?? 'unknown';
                },
              ),
            )
            ..addProvider('a', FakeAI('a'))
            ..addProvider('b', FakeAI('b'));
      expect(
        await ai.generateText(
          'p',
          const RefractionGenerateOptions(intent: 'a'),
        ),
        'a',
      );
      expect(await ai.generateText('p'), 'b');
      expect(seen!.providers, ['a', 'b']);
      expect(seen!.defaultProvider, 'b');
    });

    test('tells the router the first name when there is no default', () async {
      final seen = <String>[];
      final ai = createAI(
        RefractionAIConfig(
          router: (request, context) {
            seen.add(context.defaultProvider);
            return '';
          },
        ),
      );
      await expectLater(
        ai.generateText('p'),
        stateError(
          'No AI providers configured. '
          'Call addProvider() to register at least one provider.',
        ),
      );
      ai.addProvider('a', FakeAI('a'));
      expect(await ai.generateText('p'), 'a');
      expect(seen, ['', 'a']);
    });

    test('names what is registered when a provider is missing', () async {
      final ai = createAI(const RefractionAIConfig(defaultProvider: 'gone'))
        ..addProvider('a', FakeAI('a'));
      await expectLater(
        ai.generateText('p', const RefractionGenerateOptions(provider: 'x')),
        stateError('AI provider "x" not found. Registered providers: [a]'),
      );
      await expectLater(
        ai.generateJSON<String>('p'),
        stateError(
          'Default AI provider "gone" not registered. '
          'Registered providers: [a]',
        ),
      );
    });

    test('tries the fallbacks in turn and skips what it cannot use', () async {
      final a = FakeAI('a', error: Exception('a'));
      final ai =
          createAI(const RefractionAIConfig(fallback: ['gone', 'a', 'b', 'c']))
            ..addProvider('a', a)
            ..addProvider('b', FakeAI('b', error: Exception('b')))
            ..addProvider('c', FakeAI('c'));
      expect(await ai.generateText('p'), 'c');
      expect(await ai.generateJSON<String>('p'), 'c');
      expect(a.prompts, hasLength(2));
    });

    test('gives the last error when all fail', () async {
      final last = Exception('b');
      final ai = createAI(const RefractionAIConfig(fallback: ['b']))
        ..addProvider('a', FakeAI('a', error: Exception('a')))
        ..addProvider('b', FakeAI('b', error: last));
      await expectLater(ai.generateText('p'), throwsA(same(last)));
    });

    test('gives the error itself without a fallback', () async {
      final error = Exception('a');
      final ai = createAI()..addProvider('a', FakeAI('a', error: error));
      await expectLater(ai.generateText('p'), throwsA(same(error)));
    });
  });
}
