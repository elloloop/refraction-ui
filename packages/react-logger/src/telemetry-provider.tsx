import * as React from 'react'
import { devWarn } from '@refraction-ui/shared'
import {
  createTelemetry,
  createNoopTelemetry,
  type TelemetryConfig,
  type Telemetry,
  type Logger,
  type LogContext,
} from '@refraction-ui/logger'

/**
 * Shared no-op telemetry used when a hook is called outside a
 * <TelemetryProvider>. Lazily created once and reused so the reference is
 * stable across renders. The hooks degrade gracefully (no-op) instead of
 * throwing, so components instrumented with useLogger/useSpan/useTelemetry
 * render fine without a provider (e.g. in tests, or standalone usage).
 */
let noopTelemetry: Telemetry | null = null
function getNoopTelemetry(): Telemetry {
  return (noopTelemetry ??= createNoopTelemetry())
}

export interface TelemetryContextValue {
  /** The root telemetry instance (a logger bound to the empty root context). */
  telemetry: Telemetry
}

export const TelemetryContext = React.createContext<TelemetryContextValue | null>(null)

/** A provider for a telemetry instance the app made itself (it may start before React). */
export interface TelemetryInstanceProviderProps {
  /** The instance every hook and error boundary below uses. */
  telemetry: Telemetry
  children: React.ReactNode
}

/** A provider that makes its own instance from a config, once. */
export interface TelemetryConfigProviderProps extends TelemetryConfig {
  telemetry?: undefined
  children: React.ReactNode
}

export type TelemetryProviderProps = TelemetryInstanceProviderProps | TelemetryConfigProviderProps

/**
 * TelemetryProvider — wraps your app with telemetry context: either an
 * instance the app made itself, or one it makes from a config, once.
 *
 * ```tsx
 * // An instance made at module scope, before React renders:
 * <TelemetryProvider telemetry={telemetry}><App /></TelemetryProvider>
 *
 * // Or a config:
 * <TelemetryProvider app="interview-service" env="production"><App /></TelemetryProvider>
 * ```
 */
export function TelemetryProvider(props: TelemetryProviderProps) {
  const created = React.useRef<Telemetry | null>(null)
  let telemetry: Telemetry
  if (props.telemetry !== undefined) {
    telemetry = props.telemetry
  } else {
    if (!created.current) {
      const { children: _children, telemetry: _none, ...config } = props
      created.current = createTelemetry(config)
    }
    telemetry = created.current
  }

  const value = React.useMemo<TelemetryContextValue>(() => ({ telemetry }), [telemetry])

  return React.createElement(TelemetryContext.Provider, { value }, props.children)
}

/**
 * useTelemetry — access the root telemetry instance.
 *
 * If called outside a <TelemetryProvider> it does NOT throw: it returns a
 * shared no-op telemetry (a dev-only warn-once hint is emitted so the missing
 * provider is discoverable). This lets components instrumented with
 * useLogger/useSpan/useTelemetry render safely without a provider.
 */
export function useTelemetry(): Telemetry {
  const ctx = React.useContext(TelemetryContext)
  if (!ctx) {
    devWarn(
      'react-logger/use-telemetry-outside-provider',
      'useTelemetry() (or useLogger()/useSpan(), which depend on it) was called outside a <TelemetryProvider>. Telemetry is a no-op here; wrap your app (or the consuming subtree) in <TelemetryProvider> to enable it.',
    )
    return getNoopTelemetry()
  }
  return ctx.telemetry
}

/**
 * useLogger — derive a scoped child logger with bound context (e.g.
 * `{ sessionId, interviewId, turnId }`). The logger is memoized so it stays
 * stable across renders for the same scope. With no scope, the root telemetry
 * logger is returned.
 *
 * Must be used within <TelemetryProvider>.
 */
export function useLogger(scope?: LogContext): Logger {
  const telemetry = useTelemetry()
  const scopeKey = scope ? JSON.stringify(scope) : ''
  return React.useMemo<Logger>(
    () => (scope ? telemetry.child(scope) : telemetry),
    [telemetry, scope, scopeKey],
  )
}
