import * as React from 'react'
import type { Answers, Question, QuestionOption } from '@refraction-ui/question-flow'

export type LoadOptions = (
  key: string,
  context: { query: string; answers: Answers; signal: AbortSignal },
) => Promise<QuestionOption[]>

export interface OptionsState {
  /** What to offer now. */
  options: QuestionOption[]
  status: 'ready' | 'loading' | 'error'
  /** Whether the app loads them. */
  remote: boolean
  query: string
  setQuery(query: string): void
  retry(): void
}

/** The options of a question: its own, or the app's, asked for again as the search changes. */
export function useOptions(
  question: Question,
  answers: Answers,
  load: LoadOptions | undefined,
  known: Map<string, QuestionOption[]>,
): OptionsState {
  const key = question.optionsKey
  const remote = key !== undefined && load !== undefined
  const [query, setQuery] = React.useState('')
  const [attempt, setAttempt] = React.useState(0)
  const [result, setResult] = React.useState<{ status: OptionsState['status']; options: QuestionOption[] }>({
    status: 'loading',
    options: [],
  })
  const latest = React.useRef({ load, answers })
  latest.current = { load, answers }
  // Its own answer changes as a person chooses; only the others change the choices.
  const others = JSON.stringify(Object.entries(answers).filter(([id]) => id !== question.id))

  React.useEffect(() => {
    if (!remote) return
    const controller = new AbortController()
    setResult((was) => ({ ...was, status: 'loading' }))
    const timer = setTimeout(
      () => {
        Promise.resolve()
          .then(() => latest.current.load!(key, { query, answers: latest.current.answers, signal: controller.signal }))
          .then(
            (options) => {
              if (controller.signal.aborted) return
              const all = new Map((known.get(question.id) ?? []).map((option) => [option.value, option]))
              for (const option of options) all.set(option.value, option)
              known.set(question.id, [...all.values()])
              setResult({ status: 'ready', options })
            },
            () => {
              if (!controller.signal.aborted) setResult({ status: 'error', options: [] })
            },
          )
      },
      query ? 250 : 0,
    )
    return () => {
      clearTimeout(timer)
      controller.abort()
    }
  }, [remote, key, query, attempt, others, known, question.id])

  return {
    ...(remote ? result : { status: 'ready' as const, options: question.options ?? [] }),
    remote,
    query,
    setQuery,
    retry: () => setAttempt((n) => n + 1),
  }
}
