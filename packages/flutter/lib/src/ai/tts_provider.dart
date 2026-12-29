/// Hands the speech manager to the widgets below. Mirrors `tts-provider.tsx`
/// of `@refraction-ui/react-ai`.
library;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'tts_manager.dart';
import 'types.dart';

/// What [RefractionTTSProvider.of] gives. It tells its listeners when [isSpeaking]
/// changes.
class RefractionTTSContextValue extends ChangeNotifier {
  RefractionTTSContextValue._(this._tts) : providers = _tts.providers;

  final RefractionTTSAPI _tts;

  /// The names registered when the provider was made.
  final List<String> providers;

  bool _speaking = false;
  bool _disposed = false;

  // Tells the end of the latest speech from that of one it replaced.
  int _latest = 0;

  bool get isSpeaking => _speaking;

  void speak(String text, [RefractionTTSOptions? opts]) {
    final speech = ++_latest;
    _setSpeaking(true);
    try {
      _tts.speak(
        text,
        (opts ?? const RefractionTTSOptions()).withOnEnd(() {
          if (speech == _latest) _setSpeaking(false);
          opts?.onEnd?.call();
        }),
      );
    } catch (_) {
      _setSpeaking(false);
      rethrow;
    }
  }

  void stop() {
    _tts.stop();
    _setSpeaking(false);
  }

  void _setSpeaking(bool value) {
    if (_speaking == value) return;
    _speaking = value;
    // A call made while widgets build is announced after the frame.
    final scheduler = SchedulerBinding.instance;
    if (scheduler.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      scheduler.addPostFrameCallback((_) => _notify());
    } else {
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// Puts speech in the tree.
///
/// [config] and [providers] are read once, when the widget is first built.
///
/// ```dart
/// RefractionTTSProvider(providers: {'device': mySpeech}, child: const App())
/// ...
/// RefractionTTSProvider.of(context).speak(sanitizeForSpeech(answer));
/// ```
class RefractionTTSProvider extends StatefulWidget {
  const RefractionTTSProvider({
    super.key,
    this.config,
    this.providers,
    required this.child,
  });

  final RefractionTTSConfig? config;

  /// Providers to register by name.
  final Map<String, RefractionTTSProviderInterface>? providers;

  final Widget child;

  /// The speech above [context]. The widget rebuilds when `isSpeaking`
  /// changes. Throws a [StateError] without a [RefractionTTSProvider]. The web calls this
  /// `useTTS`.
  static RefractionTTSContextValue of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_TTSScope>()?.notifier ??
      (throw StateError(
        'useTTS must be used within a <RefractionTTSProvider>',
      ));

  @override
  State<RefractionTTSProvider> createState() => _TTSProviderState();
}

class _TTSProviderState extends State<RefractionTTSProvider> {
  late final RefractionTTSContextValue _value;

  @override
  void initState() {
    super.initState();
    final tts = createTTS(widget.config);
    widget.providers?.forEach(tts.addProvider);
    _value = RefractionTTSContextValue._(tts);
  }

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _TTSScope(notifier: _value, child: widget.child);
}

class _TTSScope extends InheritedNotifier<RefractionTTSContextValue> {
  const _TTSScope({required super.notifier, required super.child});
}
