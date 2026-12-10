import type { LogLevel, TelemetryEnv } from './types.js'

/**
 * Behavior derived from {@link TelemetryConfig.env}. The manager reads these
 * fields to decide level filtering, sampling and console output. Batching,
 * repeat suppression and page-exit delivery belong to a network sink, which
 * knows what a request costs.
 */
export interface TelemetryPreset {
  /** Records strictly below this level are dropped. */
  minLevel: LogLevel
  /** Default fraction of `debug`, `info` and `warn` records kept. */
  sampleRate: number
  /** Pretty, single-line console output (vs. structured JSON). */
  pretty: boolean
  /** Whether records go to the console by default. */
  console: boolean
}

/**
 * - development: pretty console output, level=debug, everything kept.
 * - production: level>=warn, everything kept, no console output.
 *
 * `error`, `fatal`, exceptions and events are never sampled in either.
 */
export const PRESETS: Record<TelemetryEnv, TelemetryPreset> = {
  development: {
    minLevel: 'debug',
    sampleRate: 1,
    pretty: true,
    console: true,
  },
  production: {
    minLevel: 'warn',
    sampleRate: 1,
    pretty: false,
    console: false,
  },
}

/** Resolve the preset for an env (defensive copy so callers can't mutate it). */
export function resolvePreset(env: TelemetryEnv): TelemetryPreset {
  return { ...PRESETS[env] }
}
