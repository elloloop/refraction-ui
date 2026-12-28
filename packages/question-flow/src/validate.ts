import { END, answersOnPath, isEmptyAnswer, possibleTargets, questionPath } from './engine.js'
import { DEFAULT_QUESTION_FLOW_LABELS, fillLabel, type QuestionFlowLabels } from './labels.js'
import { CONDITION_OPERATORS, type Answer, type Answers, type Question, type QuestionFlowDefinition } from './types.js'

/** The longest `pattern` a definition may carry. */
export const MAX_PATTERN_LENGTH = 200

// No part can match what the next one matches, so a long wrong address is refused as fast as a short one.
const EMAIL = /^[^\s@]+@[^\s@.]+(?:\.[^\s@.]+)+$/

export type AnswerProblemCode = Extract<
  keyof QuestionFlowLabels,
  | 'required' | 'invalid' | 'email' | 'number' | 'date' | 'min' | 'max' | 'minChoices' | 'maxChoices'
  | 'minDate' | 'maxDate' | 'minLength' | 'maxLength' | 'pattern' | 'option' | 'maxFiles'
>

export interface AnswerProblem {
  code: AnswerProblemCode
  message: string
}

function isDate(value: string): boolean {
  const parts = /^(\d{4})-(\d{2})-(\d{2})$/.exec(value)
  if (!parts) return false
  const date = new Date(Date.UTC(+parts[1], +parts[2] - 1, +parts[3]))
  return date.getUTCMonth() === +parts[2] - 1 && date.getUTCDate() === +parts[3]
}

/** What is wrong with the answer to one question, or nothing. */
export function validateAnswer(
  question: Question,
  value: Answer | undefined,
  labels: QuestionFlowLabels = DEFAULT_QUESTION_FLOW_LABELS,
): AnswerProblem | undefined {
  const problem = (code: AnswerProblemCode, limit?: string | number): AnswerProblem => ({
    code,
    message: code === 'pattern' && question.patternMessage ? question.patternMessage : fillLabel(labels[code], { limit: limit ?? '' }),
  })
  const { type, min, max } = question
  if (type === 'statement') return undefined
  if (value === undefined || isEmptyAnswer(value)) return question.required ? problem('required') : undefined

  const known = (choice: Answer) =>
    typeof choice === 'string' &&
    (question.allowOther || question.optionsKey !== undefined || !!question.options?.some((option) => option.value === choice))

  switch (type) {
    case 'short-text':
    case 'long-text':
    case 'email': {
      if (typeof value !== 'string') return problem('invalid')
      const length = Array.from(value).length
      if (question.minLength !== undefined && length < question.minLength) return problem('minLength', question.minLength)
      if (question.maxLength !== undefined && length > question.maxLength) return problem('maxLength', question.maxLength)
      if (type === 'email' && !EMAIL.test(value)) return problem('email')
      if (question.pattern && question.pattern.length <= MAX_PATTERN_LENGTH && !new RegExp(`^(?:${question.pattern})$`).test(value)) {
        return problem('pattern')
      }
      return undefined
    }
    case 'number':
    case 'rating': {
      if (typeof value !== 'number' || !Number.isFinite(value)) return problem('number')
      const least = type === 'rating' ? 1 : min
      const most = type === 'rating' ? (typeof max === 'number' ? max : 5) : max
      if (typeof least === 'number' && value < least) return problem('min', least)
      if (typeof most === 'number' && value > most) return problem('max', most)
      return undefined
    }
    case 'date': {
      if (typeof value !== 'string' || !isDate(value)) return problem('date')
      if (typeof min === 'string' && value < min) return problem('minDate', min)
      if (typeof max === 'string' && value > max) return problem('maxDate', max)
      return undefined
    }
    case 'single-choice':
      return known(value) ? undefined : problem('option')
    case 'multiple-choice': {
      if (!Array.isArray(value) || !value.every(known)) return problem('option')
      if (typeof min === 'number' && value.length < min) return problem('minChoices', min)
      if (typeof max === 'number' && value.length > max) return problem('maxChoices', max)
      return undefined
    }
    case 'yes-no':
      return typeof value === 'boolean' ? undefined : problem('invalid')
    case 'file': {
      if (!Array.isArray(value)) return problem('invalid')
      const most = question.maxFiles ?? 1
      return value.length > most ? problem('maxFiles', most) : undefined
    }
    default:
      return undefined
  }
}

/**
 * Checks a response again, as a server does: the problems by question, and the answers that apply.
 * The options of a question with `optionsKey` are not known here, so the backend checks that value
 * itself. A `pattern` runs as written: let only people you trust write definitions.
 */
export function validateResponse(
  definition: QuestionFlowDefinition,
  answers: Answers,
  labels: QuestionFlowLabels = DEFAULT_QUESTION_FLOW_LABELS,
): { valid: boolean; problems: Record<string, AnswerProblem>; answers: Record<string, Answer> } {
  const problems: Record<string, AnswerProblem> = {}
  for (const question of questionPath(definition, answers)) {
    const problem = validateAnswer(question, answers[question.id], labels)
    if (problem) problems[question.id] = problem
  }
  return { valid: Object.keys(problems).length === 0, problems, answers: answersOnPath(definition, answers) }
}

export interface DefinitionProblem {
  /** Where, such as `questions[2].next[0].to`. */
  path: string
  message: string
}

type Loose = Record<string, unknown>
const isObject = (value: unknown): value is Loose => typeof value === 'object' && value !== null && !Array.isArray(value)
const isWords = (value: unknown): value is string => typeof value === 'string' && value !== ''

/** An id is a key of the answers, so it may not be a name every object already has. */
const ID = /^[A-Za-z][A-Za-z0-9_-]*$/
const TAKEN = [
  'constructor', 'hasOwnProperty', 'isPrototypeOf', 'propertyIsEnumerable', 'toLocaleString', 'toString', 'valueOf',
]

/** Every problem with a definition read from JSON. An empty list means it can be used. */
export function validateDefinition(json: unknown): DefinitionProblem[] {
  const problems: DefinitionProblem[] = []
  const add = (path: string, message: string) => problems.push({ path, message })
  if (!isObject(json)) return [{ path: '', message: 'The definition is not an object.' }]
  if (json.version !== 1) add('version', 'The version must be 1.')
  if (!isWords(json.id)) add('id', 'An id is needed.')
  if (json.revision !== undefined && typeof json.revision !== 'string') add('revision', 'The revision must be text.')
  if (json.welcome !== undefined && !(isObject(json.welcome) && isWords(json.welcome.title))) {
    add('welcome.title', 'A title is needed.')
  }
  const questions = Array.isArray(json.questions) ? json.questions : []
  if (questions.length === 0) add('questions', 'At least one question is needed.')
  const ids = new Set(questions.map((question) => (isObject(question) ? question.id : undefined)).filter(isWords))

  const list = (value: unknown, path: string): unknown[] => {
    if (value === undefined) return []
    if (Array.isArray(value)) return value
    add(path, 'This must be a list.')
    return []
  }

  const condition = (value: unknown, path: string): void => {
    if (value === undefined) return
    if (!isObject(value)) return void add(path, 'A condition is an object.')
    for (const key of ['all', 'any'] as const) {
      if (key in value) return list(value[key], `${path}.${key}`).forEach((part, i) => condition(part, `${path}.${key}[${i}]`))
    }
    if ('not' in value) return condition(value.not, `${path}.not`)
    if (!isWords(value.question) || !ids.has(value.question)) add(`${path}.question`, 'Unknown question.')
    if (!(CONDITION_OPERATORS as readonly unknown[]).includes(value.is)) add(`${path}.is`, 'Unknown comparison.')
    else if (value.is !== 'answered' && value.is !== 'not-answered' && value.value === undefined) {
      add(`${path}.value`, 'A value to compare with is needed.')
    }
  }

  const seen = new Set<string>()
  questions.forEach((question, i) => {
    const at = `questions[${i}]`
    if (!isObject(question)) return void add(at, 'A question is an object.')
    if (!isWords(question.id)) add(`${at}.id`, 'An id is needed.')
    else if (!ID.test(question.id)) add(`${at}.id`, 'An id is a letter, then letters, digits, `_` or `-`.')
    else if (question.id === END || TAKEN.includes(question.id)) add(`${at}.id`, `The id \`${question.id}\` is taken.`)
    else if (seen.has(question.id)) add(`${at}.id`, 'Another question has this id.')
    else seen.add(question.id)
    if (!isWords(question.type)) add(`${at}.type`, 'A type is needed.')
    if (!isWords(question.title)) add(`${at}.title`, 'A title is needed.')

    if (question.type === 'single-choice' || question.type === 'multiple-choice') {
      const options = list(question.options, `${at}.options`)
      if (options.length === 0 && !isWords(question.optionsKey)) add(`${at}.options`, 'Options or an optionsKey are needed.')
      const values = new Set<unknown>()
      options.forEach((option, j) => {
        if (!isObject(option) || !isWords(option.value) || !isWords(option.label)) {
          return void add(`${at}.options[${j}]`, 'An option has a value and a label.')
        }
        if (values.has(option.value)) add(`${at}.options[${j}].value`, 'Another option has this value.')
        values.add(option.value)
      })
    }

    if (question.pattern !== undefined) {
      const { pattern } = question
      if (typeof pattern !== 'string') add(`${at}.pattern`, 'The pattern must be text.')
      else if (pattern.length > MAX_PATTERN_LENGTH) add(`${at}.pattern`, 'The pattern is longer than 200 characters.')
      else {
        try {
          new RegExp(pattern)
        } catch {
          add(`${at}.pattern`, 'The pattern is not a regular expression.')
        }
      }
    }

    for (const key of ['min', 'max'] as const) {
      const limit = question[key]
      if (limit === undefined) continue
      if (question.type === 'date') {
        if (typeof limit !== 'string' || !isDate(limit)) add(`${at}.${key}`, 'This is a date, as YYYY-MM-DD.')
      } else if (question.type === 'rating' && key === 'max') {
        if (!(Number.isInteger(limit) && (limit as number) >= 2 && (limit as number) <= 10)) {
          add(`${at}.max`, 'A rating goes up to a whole number from 2 to 10.')
        }
      } else if (question.type === 'number' || question.type === 'rating' || question.type === 'multiple-choice') {
        if (!Number.isFinite(limit)) add(`${at}.${key}`, 'This is a number.')
      }
    }

    condition(question.showWhen, `${at}.showWhen`)
    list(question.next, `${at}.next`).forEach((rule, j) => {
      if (!isObject(rule)) return void add(`${at}.next[${j}]`, 'A rule is an object.')
      condition(rule.when, `${at}.next[${j}].when`)
      if (rule.to !== END && !(isWords(rule.to) && ids.has(rule.to))) add(`${at}.next[${j}].to`, 'Unknown target.')
    })
  })

  const endings = new Set<string>()
  list(json.endings, 'endings').forEach((ending, i) => {
    const at = `endings[${i}]`
    if (!isObject(ending)) return void add(at, 'An ending is an object.')
    if (!isWords(ending.id)) add(`${at}.id`, 'An id is needed.')
    else if (endings.has(ending.id)) add(`${at}.id`, 'Another ending has this id.')
    else endings.add(ending.id)
    if (!isWords(ending.title)) add(`${at}.title`, 'A title is needed.')
    condition(ending.when, `${at}.when`)
  })

  // Loops are looked for only where the rest can be read.
  if (problems.length === 0) {
    const definition = json as unknown as QuestionFlowDefinition
    const state = new Map<number, 'open' | 'done'>()
    const visit = (index: number): void => {
      state.set(index, 'open')
      for (const target of possibleTargets(definition, index)) {
        const next = definition.questions.findIndex(({ id }) => id === target)
        if (next === -1) continue
        if (state.get(next) === 'open') add(`questions[${index}].next`, 'This leads into a loop that cannot end.')
        else if (!state.has(next)) visit(next)
      }
      state.set(index, 'done')
    }
    definition.questions.forEach((_, index) => state.has(index) || visit(index))
  }
  return problems
}
