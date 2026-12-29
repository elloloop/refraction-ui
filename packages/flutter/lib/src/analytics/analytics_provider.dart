/// Hands one [Analytics] to the widgets below.
library;

import 'package:flutter/widgets.dart';

import 'noop.dart';
import 'types.dart';

/// Puts [analytics] in the tree; the app makes it with `createAnalytics`.
///
/// ```dart
/// AnalyticsProvider(analytics: analytics, child: const App())
/// ...
/// AnalyticsProvider.of(context).track('Signup Clicked');
/// ```
class AnalyticsProvider extends InheritedWidget {
  const AnalyticsProvider({
    super.key,
    required this.analytics,
    required super.child,
  });

  final Analytics analytics;

  static final Analytics _none = createNoopAnalytics();

  /// The analytics above [context], with [scope] merged into every event's
  /// context; one that records nothing without a provider, so an instrumented
  /// widget works on its own.
  static Analytics of(BuildContext context, {Map<String, Object?>? scope}) {
    final analytics =
        context
            .dependOnInheritedWidgetOfExactType<AnalyticsProvider>()
            ?.analytics ??
        _none;
    return scope == null ? analytics : analytics.withContext(scope);
  }

  @override
  bool updateShouldNotify(AnalyticsProvider oldWidget) =>
      analytics != oldWidget.analytics;
}
