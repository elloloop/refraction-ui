import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

void main() {
  test('the mock AI gives its answers in order and repeats the last', () async {
    final mock = createMockAIProvider(
      'm',
      const RefractionMockAIResponses(text: ['one', 'two'], json: [1, 2]),
    );
    expect(mock.name, 'm');
    expect(mock.supportsVision, isFalse);
    expect(await mock.generateText('p'), 'one');
    expect(await mock.generateText('p'), 'two');
    expect(await mock.generateText('p'), 'two');
    expect(await mock.generateJSON<int>('p'), 1);
    expect(await mock.generateJSON<int>('p'), 2);
    expect(await mock.generateJSON<int>('p'), 2);
  });

  test('the mock AI has defaults', () async {
    final mock = createMockAIProvider();
    expect(mock.name, 'mock');
    expect(await mock.generateText('p'), 'Mock AI response');
    expect(await mock.generateJSON<Map<String, Object?>>('p'), {'mock': true});
  });

  test('empty answer lists give nothing', () async {
    final mock = createMockAIProvider(
      'm',
      const RefractionMockAIResponses(text: [], json: []),
    );
    expect(await mock.generateText('p'), '');
    expect(await mock.generateJSON<Object?>('p'), isNull);
  });

  test('the mock speech provider has defaults', () {
    final mock = createMockTTSProvider();
    expect(mock.name, 'mock-tts');
    expect(mock.isSupported, isTrue);
    expect(mock.speakCalls, isEmpty);
    expect(mock.stopCalls, 0);
  });
}
