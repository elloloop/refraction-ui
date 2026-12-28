import { DEFAULT_QUESTION_FLOW_LABELS, fillLabel, type QuestionFlowLabels } from './labels.js'
import type {
  Answer,
  Answers,
  Condition,
  Ending,
  Question,
  QuestionFlowDefinition,
  QuestionFlowResponse,
  QuestionOption,
  StoredAnswer,
} from './types.js'

/** The target of a `next` rule that ends the flow. */
export const END = 'end'

/** Whether there is no answer. `false` and `0` are answers. */
export function isEmptyAnswer(value: Answer | undefined): boolean {
  if (value === undefined || value === null) return true
  if (typeof value === 'string') return value.trim() === ''
  return Array.isArray(value) && value.length === 0
}

const same = (a: Answer, b: Answer): boolean => JSON.stringify(a) === JSON.stringify(b)

/** Numbers compare as numbers, dates (`YYYY-MM-DD`) as text. */
function compare(a: Answer, b: Answer): number | undefined {
  if (typeof a === 'number' && typeof b === 'number') return a - b
  if (typeof a === 'string' && typeof b === 'string') return a < b ? -1 : a > b ? 1 : 0
  return undefined
}

export function evaluateCondition(condition: Condition, answers: Answers): boolean {
  if ('all' in condition) return condition.all.every((part) => evaluateCondition(part, answers))
  if ('any' in condition) return condition.any.some((part) => evaluateCondition(part, answers))
  if ('not' in condition) return !evaluateCondition(condition.not, answers)
  const answer = answers[condition.question]
  const answered = !isEmptyAnswer(answer)
  if (condition.is === 'answered') return answered
  if (condition.is === 'not-answered') return !answered
  const value = condition.value ?? null
  if (condition.is === 'not-equals') return !answered || !same(answer, value)
  if (!answered) return false
  switch (condition.is) {
    case 'equals':
      return same(answer, value)
    case 'includes':
      if (Array.isArray(answer)) return answer.some((part) => same(part, value))
      return typeof answer === 'string' && typeof value === 'string' && answer.includes(value)
    case 'greater':
      return (compare(answer, value) ?? 0) > 0
    case 'less':
      return (compare(answer, value) ?? 0) < 0
  }
}

/** Where the flow goes after this question: a question id, or `end`. */
function targetAfter(definition: QuestionFlowDefinition, index: number, answers: Answers): string {
  const rule = definition.questions[index].next?.find(({ when }) => !when || evaluateCondition(when, answers))
  return rule?.to ?? definition.questions[index + 1]?.id ?? END
}

/**
 * The questions that apply, in order, as the answers so far decide. A condition
 * sees only the answers on the path before it, so an answer that was left
 * behind decides nothing.
 */
export function questionPath(definition: QuestionFlowDefinition, answers: Answers): Question[] {
  const path: Question[] = []
  const seen: Record<string, Answer> = {}
  const visited = new Set<number>()
  let index = 0
  while (index >= 0 && index < definition.questions.length && !visited.has(index)) {
    visited.add(index)
    const question = definition.questions[index]
    let target: string
    if (question.showWhen && !evaluateCondition(question.showWhen, seen)) {
      target = definition.questions[index + 1]?.id ?? END
    } else {
      path.push(question)
      if (answers[question.id] !== undefined) seen[question.id] = answers[question.id]
      target = targetAfter(definition, index, seen)
    }
    index = definition.questions.findIndex(({ id }) => id === target)
  }
  return path
}

/** The answers of the questions that apply; the others are left out. */
export function answersOnPath(definition: QuestionFlowDefinition, answers: Answers): Record<string, Answer> {
  return Object.fromEntries(
    questionPath(definition, answers)
      .filter(({ id, type }) => type !== 'statement' && !isEmptyAnswer(answers[id]))
      .map(({ id }) => [id, answers[id]]),
  )
}

/** The question after this one, or `end`. */
export function nextQuestionId(definition: QuestionFlowDefinition, answers: Answers, currentId: string): string {
  const path = questionPath(definition, answers)
  const at = path.findIndex(({ id }) => id === currentId)
  return path[at + 1]?.id ?? END
}

/** The question before this one, if any. */
export function previousQuestionId(definition: QuestionFlowDefinition, answers: Answers, currentId: string): string | undefined {
  const path = questionPath(definition, answers)
  return path[path.findIndex(({ id }) => id === currentId) - 1]?.id
}

function questionsOf(condition: Condition): string[] {
  if ('all' in condition) return condition.all.flatMap(questionsOf)
  if ('any' in condition) return condition.any.flatMap(questionsOf)
  if ('not' in condition) return questionsOf(condition.not)
  return [condition.question]
}

/** The ids a question can lead to, whatever the answers. */
export function possibleTargets(definition: QuestionFlowDefinition, index: number): string[] {
  const rules = definition.questions[index].next ?? []
  const targets = rules.map(({ to }) => to)
  if (!rules.some(({ when }) => !when)) targets.push(definition.questions[index + 1]?.id ?? END)
  return targets
}

/**
 * How far along a person is: the number of the question they are at, and of
 * the longest way that remains. The part done never shrinks on a step forward.
 */
export function questionProgress(
  definition: QuestionFlowDefinition,
  answers: Answers,
  currentId: string,
): { current: number; total: number } {
  const path = questionPath(definition, answers)
  const at = Math.max(0, path.findIndex(({ id }) => id === currentId))
  const decided = path.slice(0, at)
  const known = new Set(decided.map(({ id }) => id))
  const seen = Object.fromEntries(decided.map(({ id }) => [id, answers[id]]).filter(([, value]) => value !== undefined))
  const lengths = new Map<number, number>()

  // The most questions from here to the end.
  const longest = (index: number): number => {
    const question = definition.questions[index]
    if (!question) return 0
    const stored = lengths.get(index)
    if (stored !== undefined) return stored
    lengths.set(index, 0)
    const { showWhen } = question
    const hidden = !!showWhen && questionsOf(showWhen).every((id) => known.has(id)) && !evaluateCondition(showWhen, seen)
    const targets = hidden ? [definition.questions[index + 1]?.id ?? END] : possibleTargets(definition, index)
    const rest = Math.max(0, ...targets.map((target) => longest(definition.questions.findIndex(({ id }) => id === target))))
    const length = rest + (hidden ? 0 : 1)
    lengths.set(index, length)
    return length
  }

  const index = definition.questions.findIndex(({ id }) => id === path[at]?.id)
  return { current: at + 1, total: at + longest(index) }
}

/** The ending that the answers lead to. */
export function endingFor(definition: QuestionFlowDefinition, answers: Answers): Ending | undefined {
  const path = answersOnPath(definition, answers)
  const endings = definition.endings ?? []
  return endings.find(({ when }) => when && evaluateCondition(when, path)) ?? endings.find(({ when }) => !when)
}

/** The words for an answer: the labels of choices, names of files. */
export function answerLabel(
  question: Question,
  value: Answer | undefined,
  options: readonly QuestionOption[] = [],
  labels: QuestionFlowLabels = DEFAULT_QUESTION_FLOW_LABELS,
): string {
  if (value === undefined || isEmptyAnswer(value)) return ''
  if (typeof value === 'boolean') return value ? labels.yes : labels.no
  const all = [...(question.options ?? []), ...options]
  const word = (part: Answer, index: number): string => {
    if (part !== null && typeof part === 'object') {
      const name = Array.isArray(part) ? undefined : part.name
      return typeof name === 'string' ? name : fillLabel(labels.file, { current: index + 1 })
    }
    return all.find((option) => option.value === part)?.label ?? String(part)
  }
  return (Array.isArray(value) ? value : [value]).map(word).join(', ')
}

/**
 * A title or description with `{{questionId}}` and `{{questionId|fallback}}`
 * replaced by the words of the answer. The result is plain text.
 */
export function recallAnswers(
  text: string,
  definition: QuestionFlowDefinition,
  answers: Answers,
  options: Readonly<Record<string, readonly QuestionOption[]>> = {},
  labels: QuestionFlowLabels = DEFAULT_QUESTION_FLOW_LABELS,
): string {
  return text.replace(/\{\{([^{}|]+)(?:\|([^{}]*))?\}\}/g, (_, name: string, fallback = '') => {
    const id = name.trim()
    const question = definition.questions.find((one) => one.id === id)
    const words = question ? answerLabel(question, answers[id], options[id], labels) : ''
    return words || fallback.trim()
  })
}

function stored(definition: QuestionFlowDefinition, answers: Answers, questions: readonly Question[]): StoredAnswer[] {
  return questions
    .filter(({ id, type }) => type !== 'statement' && !isEmptyAnswer(answers[id]))
    .map(({ id, type }) => ({ questionId: id, type, value: answers[id] }))
}

function response(definition: QuestionFlowDefinition, responseId: string, answers: StoredAnswer[]): QuestionFlowResponse {
  return {
    definitionId: definition.id,
    ...(definition.revision === undefined ? {} : { definitionRevision: definition.revision }),
    responseId,
    answers,
  }
}

/** The response to submit: only the answers on the path. */
export function buildResult(definition: QuestionFlowDefinition, answers: Answers, responseId: string): QuestionFlowResponse {
  const ending = endingFor(definition, answers)
  return {
    ...response(definition, responseId, stored(definition, answers, questionPath(definition, answers))),
    ...(ending ? { endingId: ending.id } : {}),
  }
}

/** The draft to save: every answer, also those off the path, and where the person is. */
export function buildDraft(
  definition: QuestionFlowDefinition,
  answers: Answers,
  responseId: string,
  currentId?: string,
): QuestionFlowResponse {
  return {
    ...response(definition, responseId, stored(definition, answers, definition.questions)),
    ...(currentId === undefined ? {} : { currentId }),
  }
}

/** Stored answers as the map that `defaultAnswers` takes. */
export function toAnswers(list: readonly StoredAnswer[]): Record<string, Answer> {
  return Object.fromEntries(list.map(({ questionId, value }) => [questionId, value]))
}

/** An id for a response the app gives none. */
export function createResponseId(): string {
  const bytes = new Uint8Array(16)
  if (globalThis.crypto?.getRandomValues) globalThis.crypto.getRandomValues(bytes)
  else bytes.forEach((_, i) => (bytes[i] = Math.floor(Math.random() * 256)))
  return Array.from(bytes, (byte) => byte.toString(16).padStart(2, '0')).join('')
}
