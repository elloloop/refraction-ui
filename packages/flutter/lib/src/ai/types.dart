/// The types of the AI layer. Mirrors `types.ts` of `@refraction-ui/ai`.
library;

/// A text and JSON generator. Adapter packages or your app implement it.
///
/// The library holds no keys or addresses. The provider you pass in does the
/// call.
abstract interface class RefractionAIProviderInterface {
  String get name;

  bool get supportsVision;

  Future<String> generateText(String prompt, [RefractionGenerateOptions? opts]);

  Future<T> generateJSON<T>(String prompt, [RefractionGenerateOptions? opts]);
}

/// Options passed to generate calls.
class RefractionGenerateOptions {
  const RefractionGenerateOptions({
    this.provider,
    this.model,
    this.intent,
    this.image,
    this.maxTokens,
    this.temperature,
    this.extra = const <String, Object?>{},
  });

  /// The name of the provider to use.
  final String? provider;
  final String? model;
  final String? intent;
  final Object? image;
  final int? maxTokens;
  final double? temperature;

  /// Any other option your provider reads.
  final Map<String, Object?> extra;
}

/// A speech engine. Your app or an adapter package implements it.
abstract interface class RefractionTTSProviderInterface {
  String get name;

  bool get isSupported;

  void speak(String text, [RefractionTTSOptions? opts]);

  void stop();
}

/// Options passed to speech calls.
class RefractionTTSOptions {
  const RefractionTTSOptions({
    this.provider,
    this.voice,
    this.language,
    this.speed,
    this.onEnd,
    this.extra = const <String, Object?>{},
  });

  /// The name of the provider to use.
  final String? provider;
  final String? voice;
  final String? language;
  final double? speed;

  /// Called by the provider when the speech ends.
  final void Function()? onEnd;

  /// Any other option your provider reads.
  final Map<String, Object?> extra;

  /// The same options with another [onEnd].
  RefractionTTSOptions withOnEnd(void Function() onEnd) => RefractionTTSOptions(
    provider: provider,
    voice: voice,
    language: language,
    speed: speed,
    onEnd: onEnd,
    extra: extra,
  );
}

/// What a router is told besides the request.
class RefractionRouterContext {
  const RefractionRouterContext({
    required this.providers,
    required this.defaultProvider,
  });

  /// Registered names, in the order they were added.
  final List<String> providers;

  /// The configured default, else the first name, else an empty string.
  /// The web calls it `default`, which Dart does not allow as a name.
  final String defaultProvider;
}

/// Picks a provider name for a request.
typedef RefractionRouterFn<T> =
    String Function(T request, RefractionRouterContext context);

/// Config for `createAI`.
class RefractionAIConfig {
  const RefractionAIConfig({this.defaultProvider, this.fallback, this.router});

  /// The web calls it `default`.
  final String? defaultProvider;

  /// Names tried in order when the chosen provider fails.
  final List<String>? fallback;
  final RefractionRouterFn<RefractionGenerateOptions>? router;
}

/// Config for `createTTS`.
class RefractionTTSConfig {
  const RefractionTTSConfig({this.defaultProvider, this.router});

  /// The web calls it `default`.
  final String? defaultProvider;
  final RefractionRouterFn<RefractionTTSOptions>? router;
}

/// What `createAI` returns.
abstract interface class RefractionAIAPI {
  List<String> get providers;

  Future<String> generateText(String prompt, [RefractionGenerateOptions? opts]);

  Future<T> generateJSON<T>(String prompt, [RefractionGenerateOptions? opts]);

  void addProvider(String name, RefractionAIProviderInterface provider);

  void removeProvider(String name);
}

/// What `createTTS` returns.
abstract interface class RefractionTTSAPI {
  List<String> get providers;

  void speak(String text, [RefractionTTSOptions? opts]);

  void stop();

  void addProvider(String name, RefractionTTSProviderInterface provider);
}
