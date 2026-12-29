/// Behavior presets — a 1:1 port of `@refraction-ui/logger` `presets.ts`.
library;

import 'types.dart';

/// Behavior derived from [TelemetryConfig.env].
class TelemetryPreset {
  /// Creates a [TelemetryPreset].
  const TelemetryPreset({
    required this.minLevel,
    required this.sampleRate,
    required this.pretty,
    required this.console,
  });

  /// Records strictly below this level are dropped.
  final LogLevel minLevel;

  /// Default sample rate when config omits `sampleRate`.
  final double sampleRate;

  /// Pretty, single-line console output (vs. structured JSON).
  final bool pretty;

  /// Print records to the console.
  final bool console;

  /// Defensive copy so callers can't mutate a shared preset.
  TelemetryPreset copy() => TelemetryPreset(
    minLevel: minLevel,
    sampleRate: sampleRate,
    pretty: pretty,
    console: console,
  );
}

/// - development: level=debug, pretty console.
/// - production: level>=warn, no console.
///
/// The screaming-case name is intentional — it mirrors `PRESETS` in
/// `@refraction-ui/logger` for 1:1 API parity.
// ignore: constant_identifier_names
const Map<TelemetryEnv, TelemetryPreset> PRESETS =
    <TelemetryEnv, TelemetryPreset>{
      TelemetryEnv.development: TelemetryPreset(
        minLevel: LogLevel.debug,
        sampleRate: 1,
        pretty: true,
        console: true,
      ),
      TelemetryEnv.production: TelemetryPreset(
        minLevel: LogLevel.warn,
        sampleRate: 1,
        pretty: false,
        console: false,
      ),
    };

/// Resolve the preset for an env (defensive copy so callers can't mutate it).
TelemetryPreset resolvePreset(TelemetryEnv env) => PRESETS[env]!.copy();
