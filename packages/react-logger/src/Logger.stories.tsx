import { useEffect, useRef, useState } from 'react'
import { createTelemetry, type Telemetry } from './index.js'

// @refraction-ui/react-logger is a headless provider/hook package — no standalone UI.
export default { title: 'Utilities/Logger' }

export const Overview = {
  render: () => (
    <div className="max-w-md rounded-lg border border-border bg-card p-6 text-sm">
      <h3 className="mb-2 text-base font-semibold">@refraction-ui/react-logger</h3>
      <p className="text-muted-foreground">Headless structured logger — useLogger hook + provider. No standalone UI.</p>
    </div>
  ),
}

/** A fixed clock, so the story shows the same request every time. */
const START = Date.UTC(2026, 0, 15, 12, 0, 0)
const TRACE_ID = '4bf92f3577b34da6a3ce929d0e0e4736'

/** The `n`th call's span id: 16 hex digits. */
const spanIdOf = (n: number): string => n.toString(16).padStart(16, '0')

function CallSpansDemo() {
  const telemetry = useRef<Telemetry | null>(null)
  const calls = useRef(0)
  const [body, setBody] = useState('')
  const [spansOn, setSpansOn] = useState(false)

  useEffect(() => {
    // The real telemetry with the collector sink and `spans`; its deliver shows
    // each request body here instead of sending it to a receiver.
    const created = createTelemetry({
      app: 'notes',
      env: 'production',
      endpoint: 'https://collector.example/collect',
      release: '1.4.2',
      environment: 'prod',
      console: false,
      spans: { serviceName: 'notes-web' },
      context: () => ({ screen: 'notes', client: 'web' }),
      now: () => START,
      collector: {
        deliver: async (_url, sent) => {
          const { traces, measurements } = JSON.parse(sent) as Record<string, unknown>
          setBody(JSON.stringify({ traces, measurements }, null, 2))
          return { taken: true }
        },
      },
    })
    telemetry.current = created
    setSpansOn(created.spansOn())
    report(false)
    created.measure('app_start', 1234)
    void created.flush()
    return () => {
      telemetry.current = null
      created.stop()
    }
  }, [])

  function report(failed: boolean): void {
    const n = (calls.current += 1)
    const startTime = START + n * 1000 + 0.25
    telemetry.current?.reportCall({
      traceId: TRACE_ID,
      spanId: spanIdOf(n),
      name: '/notes.v1.NoteService/GetNote',
      startTime,
      endTime: startTime + 87.5,
      failed,
      attributes: { code: failed ? 'unavailable' : 'ok', request_id: `req-${n}` },
    })
  }

  function send(action: () => void): void {
    action()
    void telemetry.current?.flush()
  }

  const button = 'rounded-md border border-border bg-background px-3 py-1.5 text-sm font-medium hover:bg-muted'

  return (
    <div className="max-w-3xl space-y-4 rounded-lg border border-border bg-card p-6 text-sm">
      <div>
        <h3 className="mb-1 text-base font-semibold">Call spans and timings</h3>
        <p className="text-muted-foreground">
          <code>createTelemetry</code> with <code>spans: {'{ serviceName }'}</code>: each reported call leaves as an
          OTLP client span, each measurement beside the reports. <code>spansOn()</code> is{' '}
          <strong data-testid="spans-on">{String(spansOn)}</strong>.
        </p>
      </div>
      <div className="flex flex-wrap gap-2">
        <button type="button" className={button} onClick={() => send(() => report(false))}>
          Report an ok call
        </button>
        <button type="button" className={button} onClick={() => send(() => report(true))}>
          Report a failed call
        </button>
        <button type="button" className={button} onClick={() => send(() => telemetry.current?.measure('screen_open', 42))}>
          Measure screen_open
        </button>
      </div>
      <div>
        <p className="mb-1 font-medium">The last request&apos;s traces and measurements (its meta and reports left out)</p>
        <pre data-testid="request-body" className="overflow-auto rounded-md bg-muted p-3 font-mono text-xs leading-relaxed">
          {body}
        </pre>
      </div>
    </div>
  )
}

/** Numbers that look random and are the same each time, so the story's ids are too. */
function steady(): () => number {
  let state = 7
  return () => {
    state = (state * 48_271) % 2_147_483_647
    return state / 2_147_483_647
  }
}

function WorkDemo() {
  const telemetry = useRef<Telemetry | null>(null)
  const clock = useRef(START)
  const [body, setBody] = useState('')
  const [outcome, setOutcome] = useState('')

  useEffect(() => {
    // The real telemetry; its deliver shows each request body here instead of sending it.
    const created = createTelemetry({
      app: 'notes',
      env: 'production',
      minLevel: 'info',
      endpoint: 'https://collector.example/collect',
      release: '1.4.2',
      environment: 'prod',
      console: false,
      spans: { serviceName: 'notes-web' },
      context: () => ({ screen: 'notes' }),
      now: () => clock.current,
      random: steady(),
      collector: {
        deliver: async (_url, sent) => {
          const { logs, traces } = JSON.parse(sent) as Record<string, unknown>
          setBody(JSON.stringify({ logs, traces }, null, 2))
          return { taken: true }
        },
      },
    })
    telemetry.current = created
    void exportNote('saved')
    return () => {
      telemetry.current = null
      created.stop()
    }
  }, [])

  async function exportNote(how: 'saved' | 'slow' | 'failed'): Promise<void> {
    const current = telemetry.current
    if (current === null) return
    try {
      const file = await current.work('notes_export', async (work) => {
        clock.current += how === 'slow' ? 4_000 : 320
        if (how === 'failed') throw new Error('disk full')
        if (how === 'slow') work.log.warn('notes_export_slow', { reason: 'large_file' })
        else work.log.info('notes_export_saved', { note_id: 'n-7' })
        return 'note.pdf'
      })
      setOutcome(`returned ${file}`)
    } catch (error) {
      setOutcome(`threw ${String(error)}`)
    }
    await current.flush()
  }

  const button = 'rounded-md border border-border bg-background px-3 py-1.5 text-sm font-medium hover:bg-muted'

  return (
    <div className="max-w-3xl space-y-4 rounded-lg border border-border bg-card p-6 text-sm">
      <div>
        <h3 className="mb-1 text-base font-semibold">Work</h3>
        <p className="text-muted-foreground">
          <code>telemetry.work(name, run)</code> sends one trace of the work, and its log lines carry the
          trace&apos;s id. The app got: <strong data-testid="work-outcome">{outcome}</strong>.
        </p>
      </div>
      <div className="flex flex-wrap gap-2">
        <button type="button" className={button} onClick={() => void exportNote('saved')}>
          Export a note
        </button>
        <button type="button" className={button} onClick={() => void exportNote('slow')}>
          Export slowly
        </button>
        <button type="button" className={button} onClick={() => void exportNote('failed')}>
          Fail an export
        </button>
      </div>
      <div>
        <p className="mb-1 font-medium">The last request&apos;s logs and traces (its meta left out)</p>
        <pre data-testid="work-body" className="overflow-auto rounded-md bg-muted p-3 font-mono text-xs leading-relaxed">
          {body}
        </pre>
      </div>
    </div>
  )
}

export const WorkTraces = {
  name: 'Work',
  render: () => <WorkDemo />,
}

export const CallSpans = {
  name: 'Call spans and timings',
  render: () => <CallSpansDemo />,
}
