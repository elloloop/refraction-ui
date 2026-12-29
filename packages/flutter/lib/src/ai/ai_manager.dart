/// Routes requests to registered providers. Mirrors `ai-manager.ts`.
library;

import 'resolve.dart';
import 'types.dart';

/// Makes an AI manager.
///
/// It picks `opts.provider`, else the router's choice, else the default, else
/// the first provider added. When a call fails it tries the fallback names in
/// turn. If all fail you get the last error.
///
/// ```dart
/// final ai = createAI(const RefractionAIConfig(fallback: ['backup']));
/// ai.addProvider('main', myProvider);
/// ai.addProvider('backup', myOtherProvider);
/// final text = await ai.generateText('Say hello');
/// ```
RefractionAIAPI createAI([RefractionAIConfig? config]) =>
    _AIManager(config ?? const RefractionAIConfig());

class _AIManager implements RefractionAIAPI {
  _AIManager(RefractionAIConfig config)
    : _default = config.defaultProvider,
      _fallback = config.fallback ?? const <String>[],
      _router = config.router;

  final String? _default;
  final List<String> _fallback;
  final RefractionRouterFn<RefractionGenerateOptions>? _router;

  // Keeps the order of adding. Replacing a name keeps its place.
  final Map<String, RefractionAIProviderInterface> _providers = {};

  RefractionAIProviderInterface _resolve(RefractionGenerateOptions? opts) =>
      resolveProvider(
        kind: 'AI',
        providers: _providers,
        requested: opts?.provider,
        defaultProvider: _default,
        router: _router,
        request: opts ?? const RefractionGenerateOptions(),
      );

  Future<T> _withFallback<T>(
    RefractionAIProviderInterface primary,
    Future<T> Function(RefractionAIProviderInterface provider) call,
  ) async {
    try {
      return await call(primary);
    } catch (error, stack) {
      var lastError = error;
      var lastStack = stack;
      for (final name in _fallback) {
        final fallback = _providers[name];
        if (fallback == null || identical(fallback, primary)) continue;
        try {
          return await call(fallback);
        } catch (failure, failureStack) {
          lastError = failure;
          lastStack = failureStack;
        }
      }
      Error.throwWithStackTrace(lastError, lastStack);
    }
  }

  @override
  List<String> get providers => _providers.keys.toList();

  @override
  Future<String> generateText(
    String prompt, [
    RefractionGenerateOptions? opts,
  ]) async =>
      _withFallback(_resolve(opts), (p) => p.generateText(prompt, opts));

  @override
  Future<T> generateJSON<T>(
    String prompt, [
    RefractionGenerateOptions? opts,
  ]) async =>
      _withFallback(_resolve(opts), (p) => p.generateJSON<T>(prompt, opts));

  @override
  void addProvider(String name, RefractionAIProviderInterface provider) {
    _providers[name] = provider;
  }

  @override
  void removeProvider(String name) {
    _providers.remove(name);
  }
}
