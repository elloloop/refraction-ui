/// Routes speech to registered providers. Mirrors `tts-manager.ts`.
library;

import 'resolve.dart';
import 'types.dart';

/// Makes a speech manager.
///
/// It picks `opts.provider`, else the router's choice, else the default, else
/// the first provider added. There is no fallback.
RefractionTTSAPI createTTS([RefractionTTSConfig? config]) =>
    _TTSManager(config ?? const RefractionTTSConfig());

class _TTSManager implements RefractionTTSAPI {
  _TTSManager(RefractionTTSConfig config)
    : _default = config.defaultProvider,
      _router = config.router;

  final String? _default;
  final RefractionRouterFn<RefractionTTSOptions>? _router;
  final Map<String, RefractionTTSProviderInterface> _providers = {};

  @override
  List<String> get providers => _providers.keys.toList();

  @override
  void speak(String text, [RefractionTTSOptions? opts]) {
    resolveProvider(
      kind: 'TTS',
      providers: _providers,
      requested: opts?.provider,
      defaultProvider: _default,
      router: _router,
      request: opts ?? const RefractionTTSOptions(),
    ).speak(text, opts);
  }

  /// Stops every provider.
  @override
  void stop() {
    for (final provider in _providers.values) {
      provider.stop();
    }
  }

  @override
  void addProvider(String name, RefractionTTSProviderInterface provider) {
    _providers[name] = provider;
  }
}
