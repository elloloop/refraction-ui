/** Any value that can be stored as JSON. */
export type JsonValue = string | number | boolean | null | JsonValue[] | { [key: string]: JsonValue }

/** The answer to one question: text, a number, yes or no, choices, a date as `YYYY-MM-DD`, or stored uploads. */
export type Answer = JsonValue

export type Answers = Readonly<Record<string, Answer>>

export const QUESTION_TYPES = [
  'short-text',
  'long-text',
  'email',
  'number',
  'single-choice',
  'multiple-choice',
  'yes-no',
  'rating',
  'date',
  'file',
  'statement',
] as const

export type BuiltInQuestionType = (typeof QUESTION_TYPES)[number]
/** A built-in type, or the name of one that the app draws itself. */
export type QuestionType = BuiltInQuestionType | (string & {})

export const CONDITION_OPERATORS = ['equals', 'not-equals', 'includes', 'greater', 'less', 'answered', 'not-answered'] as const

export type ConditionOperator = (typeof CONDITION_OPERATORS)[number]

export type Condition =
  | { question: string; is: ConditionOperator; value?: Answer }
  | { all: Condition[] }
  | { any: Condition[] }
  | { not: Condition }

export interface QuestionOption {
  value: string
  label: string
  description?: string
}

export interface Question {
  id: string
  type: QuestionType
  title: string
  description?: string
  required?: boolean
  showWhen?: Condition
  /** Where to go from here: the first rule that holds. `to` is a question id, or `end`. */
  next?: { when?: Condition; to: string }[]
  defaultValue?: Answer
  /** The words on the button that continues from this question. */
  buttonLabel?: string
  /** Asks the app to check the answer on Continue. */
  checkKey?: string
  /** Asks the app for the options. */
  optionsKey?: string
  /** Anything a custom type needs. */
  settings?: Record<string, unknown>
  options?: QuestionOption[]
  allowOther?: boolean
  /** The least number, rating, date (`YYYY-MM-DD`) or count of choices. */
  min?: number | string
  max?: number | string
  minLength?: number
  maxLength?: number
  /** A regular expression the whole answer matches, 200 characters at most. */
  pattern?: string
  patternMessage?: string
  placeholder?: string
  minLabel?: string
  maxLabel?: string
  accept?: string
  maxSizeBytes?: number
  maxFiles?: number
}

export interface Ending {
  id: string
  title: string
  description?: string
  when?: Condition
}

export interface QuestionFlowDefinition {
  version: 1
  id: string
  /** Stored with every answer, so it can be matched to the questions as asked. */
  revision?: string
  welcome?: { title: string; description?: string; buttonLabel?: string }
  questions: Question[]
  /** The first whose `when` holds; else the first without one. */
  endings?: Ending[]
}

export interface StoredAnswer {
  questionId: string
  type: QuestionType
  value: Answer
}

/** What `onSubmit` and `saveProgress` get: plain JSON that can be stored as it is. */
export interface QuestionFlowResponse {
  definitionId: string
  definitionRevision?: string
  /** The same for every draft and every retry of one response. */
  responseId: string
  answers: StoredAnswer[]
  /** The ending reached; on a submitted response. */
  endingId?: string
  /** The question a person is at; on a draft. */
  currentId?: string
}
