import type { Span, Telemetry, Work } from './types.js'

/** Shared no-op span — emits nothing, allocates nothing per call. */
const NOOP_SPAN: Span = {
  end(): void {
    /* no-op */
  },
}

/** What work gets when nothing is sent: no trace, and a log that writes nothing. */
const NOOP_WORK: Work = {
  traceId: undefined,
  log: {
    info(): void {
      /* no-op */
    },
    warn(): void {
      /* no-op */
    },
    error(): void {
      /* no-op */
    },
  },
  fail(): void {
    /* no-op */
  },
}

/**
 * Returned by {@link createTelemetry} when `enabled: false`. Every method is
 * an empty stub (`work` only runs what it is given), so a bundler can dead-code-eliminate call sites and no
 * engine is constructed. Zero emissions.
 */
export function createNoopTelemetry(): Telemetry {
  const noop: Telemetry = {
    debug(): void {
      /* no-op */
    },
    info(): void {
      /* no-op */
    },
    warn(): void {
      /* no-op */
    },
    error(): void {
      /* no-op */
    },
    fatal(): void {
      /* no-op */
    },
    exception(): void {
      /* no-op */
    },
    event(): void {
      /* no-op */
    },
    child(): Telemetry {
      return noop
    },
    startSpan(): Span {
      return NOOP_SPAN
    },
    async flush(): Promise<void> {
      /* no-op */
    },
    get sinks(): string[] {
      return []
    },
    addSink(): void {
      /* no-op */
    },
    removeSink(): void {
      /* no-op */
    },
    stop(): void {
      /* no-op */
    },
    reportCall(): void {
      /* no-op */
    },
    async work<T>(_name: string, run: (work: Work) => T | PromiseLike<T>): Promise<T> {
      return run(NOOP_WORK)
    },
    reportWork(): void {
      /* no-op */
    },
    measure(): void {
      /* no-op */
    },
    spansOn(): boolean {
      return false
    },
  }
  return noop
}
