'use client'

import * as React from 'react'
import {
  QuestionFlow,
  toAnswers,
  validateResponse,
  type QuestionFlowDefinition,
  type QuestionFlowResponse,
} from '@refraction-ui/react-question-flow'
import { APPLICATION, SURVEY } from './definitions'

const CITIES = ['Amsterdam', 'Bengaluru', 'Cairo', 'Lima', 'Nairobi', 'Oslo', 'Porto', 'Seoul']

const wait = (ms: number, signal?: AbortSignal) =>
  new Promise<void>((resolve, reject) => {
    const timer = setTimeout(resolve, ms)
    signal?.addEventListener('abort', () => {
      clearTimeout(timer)
      reject(new Error('aborted'))
    })
  })

/** A backend that lives in this page: what a real one stores, answers and refuses. */
function createMockBackend() {
  let draft: QuestionFlowResponse | undefined
  let tries = 0
  return {
    async load(signal: AbortSignal) {
      await wait(500, signal)
      return { definition: APPLICATION, draft }
    },
    async save(next: QuestionFlowResponse) {
      await wait(200)
      draft = next
    },
    async submit(result: QuestionFlowResponse) {
      await wait(700)
      // The first send fails, so Try again can be seen. It comes with the same responseId.
      if (++tries % 2 === 1) throw new Error('offline')
      const checked = validateResponse(APPLICATION, toAnswers(result.answers))
      if (!checked.valid) throw new Error('refused')
      draft = undefined
    },
  }
}

function Frame({ children }: { children: React.ReactNode }) {
  return (
    <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 text-card-foreground sm:p-8">
      {children}
    </div>
  )
}

function Backend() {
  const [backend] = React.useState(createMockBackend)
  const [loaded, setLoaded] = React.useState<{ definition: QuestionFlowDefinition; draft?: QuestionFlowResponse }>()
  const [visit, setVisit] = React.useState(0)

  React.useEffect(() => {
    const controller = new AbortController()
    setLoaded(undefined)
    backend.load(controller.signal).then(setLoaded, () => {})
    return () => controller.abort()
  }, [backend, visit])

  return (
    <div className="space-y-3">
      <Frame>
        <QuestionFlow
          key={visit}
          definition={loaded?.definition}
          defaultAnswers={loaded?.draft && toAnswers(loaded.draft.answers)}
          defaultCurrentId={loaded?.draft?.currentId}
          responseId={loaded?.draft?.responseId}
          loading={!loaded}
          loadOptions={async (_, { query, signal }) => {
            await wait(300, signal)
            return CITIES.filter((city) => city.toLowerCase().includes(query.toLowerCase()))
              .slice(0, 5)
              .map((city) => ({ value: city.toLowerCase(), label: city }))
          }}
          checkAnswer={async (_, value, { signal }) => {
            await wait(400, signal)
            return value === 'admin' ? 'That handle is taken.' : null
          }}
          uploadFile={async (file, { onProgress, signal }) => {
            for (let percent = 20; percent <= 100; percent += 20) {
              await wait(150, signal)
              onProgress(percent)
            }
            return { url: `/uploads/${encodeURIComponent(file.name)}`, name: file.name, size: file.size }
          }}
          saveProgress={backend.save}
          onSubmit={backend.submit}
        />
      </Frame>
      <button type="button" className="text-sm underline underline-offset-4" onClick={() => setVisit((n) => n + 1)}>
        Leave and come back
      </button>
    </div>
  )
}

interface Props {
  section: 'one-at-a-time' | 'page' | 'backend'
}

export function QuestionFlowExamples({ section }: Props) {
  if (section === 'backend') return <Backend />
  return (
    <Frame>
      <QuestionFlow definition={SURVEY} mode={section} />
    </Frame>
  )
}
