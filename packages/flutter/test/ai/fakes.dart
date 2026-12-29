import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

/// Answers with its name, fails with [error], or waits for [gate].
class FakeAI implements RefractionAIProviderInterface {
  FakeAI(this.name, {this.error, this.gate});

  @override
  final String name;
  final Object? error;
  final Completer<void>? gate;
  final List<String> prompts = [];
  final List<RefractionGenerateOptions?> options = [];

  @override
  bool get supportsVision => true;

  Future<void> _call(String prompt, RefractionGenerateOptions? opts) async {
    prompts.add(prompt);
    options.add(opts);
    await gate?.future;
    final failure = error;
    if (failure != null) throw failure;
  }

  @override
  Future<String> generateText(
    String prompt, [
    RefractionGenerateOptions? opts,
  ]) async {
    await _call(prompt, opts);
    return name;
  }

  @override
  Future<T> generateJSON<T>(
    String prompt, [
    RefractionGenerateOptions? opts,
  ]) async {
    await _call(prompt, opts);
    return name as T;
  }
}

/// A speech engine that always fails.
class BrokenTTS implements RefractionTTSProviderInterface {
  @override
  String get name => 'broken';

  @override
  bool get isSupported => false;

  @override
  void speak(String text, [RefractionTTSOptions? opts]) =>
      throw StateError('no voice');

  @override
  void stop() {}
}

Matcher stateError(String message) =>
    throwsA(isA<StateError>().having((e) => e.message, 'message', message));
