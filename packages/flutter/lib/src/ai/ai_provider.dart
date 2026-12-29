/// Hands the AI manager to the widgets below. Mirrors `ai-provider.tsx` of
/// `@refraction-ui/react-ai`.
library;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'ai_manager.dart';
import 'types.dart';

/// What [RefractionAIProvider.of] gives. It tells its listeners when [isGenerating]
/// changes.
class RefractionAIContextValue extends ChangeNotifier {
  RefractionAIContextValue._(this._ai) : providers = _ai.providers;

  final RefractionAIAPI _ai;

  /// The names registered when the provider was made.
  final List<String> providers;

  // Counted, so that the first of two requests to finish does not say that none
  // is running.
  int _running = 0;
  bool _disposed = false;

  bool get isGenerating => _running > 0;

  Future<String> generateText(
    String prompt, [
    RefractionGenerateOptions? opts,
  ]) => _run(() => _ai.generateText(prompt, opts));

  Future<T> generateJSON<T>(String prompt, [RefractionGenerateOptions? opts]) =>
      _run(() => _ai.generateJSON<T>(prompt, opts));

  Future<T> _run<T>(Future<T> Function() call) async {
    _count(1);
    try {
      return await call();
    } finally {
      _count(-1);
    }
  }

  void _count(int change) {
    _running += change;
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

/// Puts AI in the tree.
///
/// [config] and [providers] are read once, when the widget is first built.
///
/// ```dart
/// RefractionAIProvider(providers: {'main': myProvider}, child: const App())
/// ...
/// final ai = RefractionAIProvider.of(context);
/// final text = await ai.generateText('Say hello');
/// ```
class RefractionAIProvider extends StatefulWidget {
  const RefractionAIProvider({
    super.key,
    this.config,
    this.providers,
    required this.child,
  });

  final RefractionAIConfig? config;

  /// Providers to register by name.
  final Map<String, RefractionAIProviderInterface>? providers;

  final Widget child;

  /// The AI above [context]. The widget rebuilds when `isGenerating` changes.
  /// Throws a [StateError] without an [RefractionAIProvider]. The web calls this `useAI`.
  static RefractionAIContextValue of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_AIScope>()?.notifier ??
      (throw StateError('useAI must be used within an <RefractionAIProvider>'));

  @override
  State<RefractionAIProvider> createState() => _AIProviderState();
}

class _AIProviderState extends State<RefractionAIProvider> {
  late final RefractionAIContextValue _value;

  @override
  void initState() {
    super.initState();
    final ai = createAI(widget.config);
    widget.providers?.forEach(ai.addProvider);
    _value = RefractionAIContextValue._(ai);
  }

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _AIScope(notifier: _value, child: widget.child);
}

class _AIScope extends InheritedNotifier<RefractionAIContextValue> {
  const _AIScope({required super.notifier, required super.child});
}
