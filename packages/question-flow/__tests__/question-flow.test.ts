import { describe, expect, it, vi } from 'vitest'
import {
  DEFAULT_QUESTION_FLOW_LABELS,
  answerLabel,
  buildDraft,
  buildResult,
  createDraftSaver,
  createResponseId,
  endingFor,
  nextQuestionId,
  previousQuestionId,
  questionFlowTokens,
  questionPath,
  questionProgress,
  recallAnswers,
  toAnswers,
  validateAnswer,
  validateDefinition,
  validateResponse,
  type Answers,
  type QuestionFlowDefinition,
} from '../src/index.js'
import fixture from './fixtures/question-flow.json'

const definitions = fixture.definitions as unknown as Record<string, QuestionFlowDefinition>
const signup = definitions.signup

describe('the shared fixture', () => {
  it('has definitions that are sound', () => {
    for (const definition of Object.values(definitions)) expect(validateDefinition(definition)).toEqual([])
  })

  it.each(fixture.cases)('$name', (one) => {
    const definition = definitions[one.definition]
    const answers = one.answers as Answers
    expect(questionPath(definition, answers).map(({ id }) => id)).toEqual(one.path)
    const checked = validateResponse(definition, answers)
    expect(Object.fromEntries(Object.entries(checked.problems).map(([id, { code }]) => [id, code]))).toEqual(one.problems)
    expect(checked.valid).toBe(Object.keys(one.problems).length === 0)
    if (one.kept) expect(checked.answers).toEqual(one.kept)
    expect(endingFor(definition, answers)?.id).toBe(one.ending)
    for (const [id, current, total] of one.progress ?? []) {
      expect(questionProgress(definition, answers, id as string)).toEqual({ current, total })
    }
  })

  it.each(fixture.invalid)('refuses $name', (one) => {
    expect(validateDefinition(one.definition).map(({ path }) => path)).toEqual(one.errors)
  })
})

describe('the engine', () => {
  const answers = { name: 'Sam', role: 'other', languages: ['go'], news: false }

  it('steps forward and back along the path', () => {
    expect(nextQuestionId(signup, answers, 'role')).toBe('goal')
    expect(previousQuestionId(signup, answers, 'goal')).toBe('role')
    expect(previousQuestionId(signup, answers, 'name')).toBeUndefined()
    expect(nextQuestionId(signup, answers, 'news')).toBe('end')
  })

  it('never shows less done after a step forward', () => {
    let last = 0
    for (const { id } of questionPath(signup, answers)) {
      const { current, total } = questionProgress(signup, answers, id)
      expect((current - 1) / total).toBeGreaterThanOrEqual(last)
      last = (current - 1) / total
    }
  })

  it('leaves answers off the path out of the result and keeps them in the draft', () => {
    const result = buildResult(signup, answers, 'r1')
    expect(result).toEqual({
      definitionId: 'signup',
      definitionRevision: '3',
      responseId: 'r1',
      endingId: 'quiet',
      answers: [
        { questionId: 'name', type: 'short-text', value: 'Sam' },
        { questionId: 'role', type: 'single-choice', value: 'other' },
        { questionId: 'news', type: 'yes-no', value: false },
      ],
    })
    const draft = buildDraft(signup, answers, 'r1', 'news')
    expect(draft.currentId).toBe('news')
    expect(toAnswers(draft.answers)).toEqual(answers)
  })

  it('puts answers into words as plain text', () => {
    const text = 'Hi {{name|friend}}, a {{role}} who writes {{ languages | nothing }}{{gone}}'
    expect(recallAnswers(text, signup, {})).toBe('Hi friend, a  who writes nothing')
    expect(recallAnswers(text, signup, { name: '<b>', role: 'developer', languages: ['go', 'rust'] })).toBe(
      'Hi <b>, a Developer who writes Go, Rust',
    )
    const file = signup.questions[0]
    expect(answerLabel(file, [{ name: 'a.pdf' }, 'x'])).toBe('a.pdf, x')
    expect(answerLabel(file, [{ url: 'u' }])).toBe('File 1')
  })

  it('counts characters, not code units', () => {
    expect(validateAnswer({ id: 'a', type: 'short-text', title: 'A', maxLength: 1 }, '😀')).toBeUndefined()
  })

  it('takes a translated message and the limit', () => {
    const labels = { ...DEFAULT_QUESTION_FLOW_LABELS, min: 'Mindestens {limit}' }
    expect(validateAnswer({ id: 'a', type: 'number', title: 'A', min: 3 }, 1, labels)?.message).toBe('Mindestens 3')
  })

  it('makes a new response id each time', () => {
    expect(createResponseId()).toMatch(/^[0-9a-f]{32}$/)
    expect(createResponseId()).not.toBe(createResponseId())
  })

  it('names every token with its component', () => {
    for (const { variable } of Object.values(questionFlowTokens.tokens)) expect(variable).toMatch(/^--rfr-question-flow-/)
  })
})

describe('the draft saver', () => {
  it('sends only the latest, one at a time, and waits for the one under way', async () => {
    vi.useFakeTimers()
    const sent: number[] = []
    let finish: () => void = () => {}
    const results: boolean[] = []
    const saver = createDraftSaver<number>(
      (draft) => {
        sent.push(draft)
        return new Promise<void>((resolve) => (finish = resolve))
      },
      (ok) => results.push(ok),
      100,
    )
    saver.push(1)
    saver.push(2)
    await vi.advanceTimersByTimeAsync(100)
    saver.push(3)
    await vi.advanceTimersByTimeAsync(100)
    expect(sent).toEqual([2])
    finish()
    await vi.advanceTimersByTimeAsync(0)
    expect(sent).toEqual([2, 3])
    saver.push(4)
    let stopped = false
    const stop = saver.stop().then(() => (stopped = true))
    await vi.advanceTimersByTimeAsync(500)
    expect(stopped).toBe(false)
    finish()
    await stop
    expect(sent).toEqual([2, 3])
    expect(results).toEqual([true, true])
    vi.useRealTimers()
  })
})

describe('text made to be slow', () => {
  const email = { id: 'mail', type: 'email', title: 'Mail' } as const
  const flow = { id: 'slow', questions: [email] }

  it('takes real addresses and refuses broken ones', () => {
    for (const good of ['a@b.co', 'first.last+tag@mail.example.co.uk']) expect(validateAnswer(email, good)).toBeUndefined()
    for (const bad of ['a@b', 'a@b.', 'a@.co', 'a@b..co', 'a b@c.co', 'a@b@c.co']) expect(validateAnswer(email, bad)).toBeDefined()
  })

  it('answers at once', () => {
    const start = performance.now()
    expect(validateAnswer(email, `!@!.${'!.'.repeat(100_000)}`)).toBeDefined()
    const text = `{{{{z${' '.repeat(200_000)}`
    expect(recallAnswers(text, flow, {})).toBe(text)
    expect(performance.now() - start).toBeLessThan(1000)
  })

  it('still reads a name with spaces around it', () => {
    expect(recallAnswers('To {{ mail }}{{ gone | nobody }}', flow, { mail: 'a@b.co' })).toBe('To a@b.conobody')
  })
})
