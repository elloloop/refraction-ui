/// A headless AI and speech layer. A port of `@refraction-ui/ai` and
/// `@refraction-ui/react-ai`.
///
/// Your app passes in the providers that do the work. The library holds no
/// keys or addresses and draws nothing.
///
/// ```dart
/// final ai = createAI();
/// ai.addProvider('main', myProvider);
/// final text = await ai.generateText('Say hello');
/// ```
library;

export 'ai_manager.dart' show createAI;
export 'ai_provider.dart' show RefractionAIProvider, RefractionAIContextValue;
export 'mock_providers.dart';
export 'sanitizer.dart' show sanitizeForSpeech;
export 'tts_manager.dart' show createTTS;
export 'tts_provider.dart'
    show RefractionTTSProvider, RefractionTTSContextValue;
export 'types.dart';
