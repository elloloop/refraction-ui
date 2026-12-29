/// Hands one [Telemetry] to the widgets below.
library;

import 'package:flutter/widgets.dart';

import 'noop.dart';
import 'types.dart';

/// Puts [telemetry] in the tree; the app makes it with `createTelemetry`.
///
/// ```dart
/// TelemetryProvider(telemetry: telemetry, child: const App())
/// ```
class TelemetryProvider extends InheritedWidget {
  const TelemetryProvider({
    super.key,
    required this.telemetry,
    required super.child,
  });

  final Telemetry telemetry;

  static final Telemetry _none = createNoopTelemetry();

  /// The telemetry above [context]; one that records nothing without a
  /// provider, so an instrumented widget works on its own.
  static Telemetry of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<TelemetryProvider>()
          ?.telemetry ??
      _none;

  /// The logger above [context], with [scope] bound to its records.
  static Logger loggerOf(BuildContext context, [LogContext? scope]) {
    final telemetry = of(context);
    return scope == null ? telemetry : telemetry.child(scope);
  }

  @override
  bool updateShouldNotify(TelemetryProvider oldWidget) =>
      telemetry != oldWidget.telemetry;
}
