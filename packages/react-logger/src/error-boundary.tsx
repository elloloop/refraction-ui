import * as React from 'react'
import type { LogContext } from '@refraction-ui/logger'
import { TelemetryContext, type TelemetryContextValue } from './telemetry-provider.js'

export interface TelemetryErrorBoundaryProps {
  children: React.ReactNode
  /**
   * Fallback UI rendered after an error is caught. May be a node or a render
   * function receiving the captured error and a reset callback.
   */
  fallback?:
    | React.ReactNode
    | ((error: Error, reset: () => void) => React.ReactNode)
  /** Context added to the reported exception, after `source: 'render'`. */
  context?: LogContext
  /** Invoked after the error has been reported to the telemetry sink. */
  onError?: (error: Error, info: React.ErrorInfo) => void
}

interface TelemetryErrorBoundaryState {
  error: Error | null
}

/**
 * TelemetryErrorBoundary — a React error boundary that reports a caught render
 * error through the provider's telemetry as an exception (`source` `render`,
 * plus the `context` prop) before showing an optional fallback.
 *
 * ```tsx
 * <TelemetryErrorBoundary fallback={<p>Something broke.</p>}>
 *   <App />
 * </TelemetryErrorBoundary>
 * ```
 *
 * Must be used within <TelemetryProvider>.
 */
export class TelemetryErrorBoundary extends React.Component<
  TelemetryErrorBoundaryProps,
  TelemetryErrorBoundaryState
> {
  static contextType = TelemetryContext
  declare context: TelemetryContextValue | null

  state: TelemetryErrorBoundaryState = { error: null }

  static getDerivedStateFromError(error: Error): TelemetryErrorBoundaryState {
    return { error }
  }

  componentDidCatch(error: Error, info: React.ErrorInfo): void {
    // Reported as an exception: its type, scrubbed message and stack frames come
    // from the core's policy, like every other failure the app reports.
    this.context?.telemetry.exception(error, { source: 'render', ...this.props.context })
    this.props.onError?.(error, info)
  }

  reset = (): void => {
    this.setState({ error: null })
  }

  render(): React.ReactNode {
    const { error } = this.state
    if (error) {
      const { fallback } = this.props
      if (typeof fallback === 'function') {
        return fallback(error, this.reset)
      }
      return fallback ?? null
    }
    return this.props.children
  }
}
