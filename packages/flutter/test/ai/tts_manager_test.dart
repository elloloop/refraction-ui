import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'fakes.dart';

void main() {
  group('createTTS', () {
    test('picks named, routed, default, then first', () {
      final a = createMockTTSProvider('a');
      final b = createMockTTSProvider('b');
      final first = createTTS()
        ..addProvider('a', a)
        ..addProvider('b', b);
      first.speak('one');
      first.speak('two', const RefractionTTSOptions(provider: 'b'));
      expect(a.speakCalls.single.text, 'one');
      expect(a.speakCalls.single.opts, isNull);
      expect(b.speakCalls.single.text, 'two');

      final routed =
          createTTS(
              RefractionTTSConfig(
                defaultProvider: 'b',
                router: (request, context) => request.voice ?? '',
              ),
            )
            ..addProvider('a', a)
            ..addProvider('b', b);
      routed.speak('three', const RefractionTTSOptions(voice: 'a'));
      routed.speak('four');
      expect(a.speakCalls.last.text, 'three');
      expect(b.speakCalls.last.text, 'four');
    });

    test('says why it cannot speak', () {
      expect(
        () => createTTS().speak('x'),
        stateError(
          'No TTS providers configured. '
          'Call addProvider() to register at least one provider.',
        ),
      );
      final tts = createTTS(const RefractionTTSConfig(defaultProvider: 'gone'))
        ..addProvider('a', createMockTTSProvider('a'));
      expect(
        () => tts.speak('x', const RefractionTTSOptions(provider: 'z')),
        stateError('TTS provider "z" not found. Registered providers: [a]'),
      );
      expect(
        () => tts.speak('x'),
        stateError(
          'Default TTS provider "gone" not registered. '
          'Registered providers: [a]',
        ),
      );
    });

    test('stops every provider and replaces by name', () {
      final a = createMockTTSProvider('a');
      final b = createMockTTSProvider('b');
      final tts = createTTS()
        ..addProvider('a', createMockTTSProvider('old'))
        ..addProvider('b', b)
        ..addProvider('a', a);
      expect(tts.providers, ['a', 'b']);
      tts.stop();
      expect(a.stopCalls, 1);
      expect(b.stopCalls, 1);
    });
  });
}
