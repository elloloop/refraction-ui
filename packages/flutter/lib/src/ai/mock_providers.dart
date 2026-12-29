/// Fakes for tests. Mirrors `mock-providers.ts`.
library;

import 'types.dart';

/// Canned answers, given in order. The last one repeats.
class RefractionMockAIResponses {
  const RefractionMockAIResponses({this.text, this.json});

  final List<String>? text;
  final List<Object?>? json;
}

/// An AI provider that returns canned answers and calls nothing.
///
/// An empty list gives an empty string or null.
RefractionAIProviderInterface createMockAIProvider([
  String name = 'mock',
  RefractionMockAIResponses? responses,
]) => _MockAIProvider(
  name,
  responses?.text ?? const ['Mock AI response'],
  responses?.json ??
      const [
        <String, Object?>{'mock': true},
      ],
);

class _MockAIProvider implements RefractionAIProviderInterface {
  _MockAIProvider(this.name, this._text, this._json);

  @override
  final String name;
  final List<String> _text;
  final List<Object?> _json;
  int _textIndex = 0;
  int _jsonIndex = 0;

  @override
  bool get supportsVision => false;

  @override
  Future<String> generateText(
    String prompt, [
    RefractionGenerateOptions? opts,
  ]) async {
    final index = _textIndex++;
    if (_text.isEmpty) return '';
    return _text[index.clamp(0, _text.length - 1)];
  }

  @override
  Future<T> generateJSON<T>(
    String prompt, [
    RefractionGenerateOptions? opts,
  ]) async {
    final index = _jsonIndex++;
    if (_json.isEmpty) return null as T;
    return _json[index.clamp(0, _json.length - 1)] as T;
  }
}

/// One call to a mock speech provider.
class RefractionSpeakCall {
  const RefractionSpeakCall(this.text, this.opts);

  final String text;
  final RefractionTTSOptions? opts;
}

/// A speech provider that records calls and makes no sound.
class RefractionMockTTSProvider implements RefractionTTSProviderInterface {
  RefractionMockTTSProvider(this.name);

  @override
  final String name;

  @override
  bool get isSupported => true;

  final List<RefractionSpeakCall> speakCalls = [];
  int stopCalls = 0;

  @override
  void speak(String text, [RefractionTTSOptions? opts]) {
    speakCalls.add(RefractionSpeakCall(text, opts));
  }

  @override
  void stop() {
    stopCalls++;
  }
}

/// Makes a [RefractionMockTTSProvider].
RefractionMockTTSProvider createMockTTSProvider([String name = 'mock-tts']) =>
    RefractionMockTTSProvider(name);
