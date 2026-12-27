import * as React from 'react'
import {
  questionFlowChoiceClass,
  questionFlowDescriptionClass,
  questionFlowErrorClass,
  questionFlowFieldClass,
  questionFlowHintClass,
  type Answer,
  type Answers,
  type Question,
  type QuestionFlowLabels,
  type QuestionOption,
} from '@refraction-ui/question-flow'
import { Button } from '@refraction-ui/react-button'
import { Checkbox } from '@refraction-ui/react-checkbox'
import { DatePicker } from '@refraction-ui/react-date-picker'
import { FileUpload } from '@refraction-ui/react-file-upload'
import { Input } from '@refraction-ui/react-input'
import { ShortcutBadge } from '@refraction-ui/react-keyboard-shortcut'
import { NativeSelect } from '@refraction-ui/react-native-select'
import { RadioGroup, RadioItem } from '@refraction-ui/react-radio'
import { RatingScale } from '@refraction-ui/react-rating-scale'
import { Textarea } from '@refraction-ui/react-textarea'
import { useOptions, type LoadOptions } from './use-options.js'
import type { Uploads } from './use-uploads.js'

export type { LoadOptions } from './use-options.js'
export type { UploadFile } from './use-uploads.js'

/** What ties a control to its title, its description and its error. */
export interface QuestionControlProps {
  id: string
  'aria-describedby'?: string
  'aria-invalid'?: true
  'aria-required'?: true
}

/** What `renderQuestion` and a custom type get. */
export interface QuestionContext {
  question: Question
  value: Answer | undefined
  answers: Answers
  setValue(value: Answer): void
  error?: string
  /** Spread on the control. */
  control: QuestionControlProps
  /** The id of the title, for `aria-labelledby`. */
  titleId: string
}

/** Whether a question's title labels one control, or names a group of them. */
export function isGroup(question: Question): boolean {
  if (question.type === 'multiple-choice' || question.type === 'yes-no' || question.type === 'rating') return true
  return question.type === 'single-choice' && question.settings?.display !== 'dropdown'
}

export interface QuestionFieldProps {
  context: QuestionContext
  labels: QuestionFlowLabels
  /** Whether letters and digits choose, so their keys are shown. */
  keys: boolean
  loadOptions?: LoadOptions
  known: Map<string, QuestionOption[]>
  uploads: Uploads
}

/** The key that chooses, shown where a pointer can hover. */
function Key({ show, name }: { show: boolean; name: string }) {
  if (!show) return null
  return (
    <span aria-hidden="true" className={`${questionFlowHintClass} ms-2 align-middle`}>
      <ShortcutBadge keys={[name]} platform={false} />
    </span>
  )
}

const letter = (at: number) => (at < 26 ? String.fromCharCode(65 + at) : '')

const pad = (n: number) => String(n).padStart(2, '0')
const toDay = (date: Date) => `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}`
function fromDay(value: unknown): Date | undefined {
  const parts = typeof value === 'string' ? /^(\d{4})-(\d{2})-(\d{2})$/.exec(value) : null
  return parts ? new Date(+parts[1], +parts[2] - 1, +parts[3]) : undefined
}

function NumberInput({ context }: { context: QuestionContext }) {
  const { question, value, setValue, control } = context
  const [text, setText] = React.useState(() => (value == null ? '' : String(value)))
  // An answer set from outside wins; `1.` while typing stays as typed.
  const shown = value == null || value === '' || Number(text) === value || text === value ? text : String(value)
  return (
    <Input
      {...control}
      inputMode="decimal"
      className={questionFlowFieldClass}
      placeholder={question.placeholder}
      value={value == null ? '' : shown}
      onChange={(event) => {
        const next = event.target.value
        setText(next)
        const number = /^\s*-?(\d+\.?\d*|\.\d+)\s*$/.test(next) ? Number(next) : undefined
        setValue(number ?? next)
      }}
    />
  )
}

function Choices({ context, labels, keys, loadOptions, known }: QuestionFieldProps) {
  const { question, value, answers, setValue, control, titleId } = context
  const many = question.type === 'multiple-choice'
  const dropdown = !many && question.settings?.display === 'dropdown'
  const { options, status, remote, query, setQuery, retry } = useOptions(question, answers, loadOptions, known)
  const chosen: string[] = Array.isArray(value) ? (value as string[]) : typeof value === 'string' && value !== '' ? [value] : []
  const all = [...(question.options ?? []), ...(known.get(question.id) ?? [])]
  const offered = (one: string) => all.some((option) => option.value === one)

  // "Other" is an answer that none of the options is.
  const written = question.allowOther ? chosen.find((one) => !offered(one)) : undefined
  const [otherOpen, setOtherOpen] = React.useState(false)
  const other = otherOpen || written !== undefined
  const OTHER = '\u0000other'

  // A chosen option that the search has left out stays in the list.
  const shown: QuestionOption[] = remote
    ? [...all.filter((o) => chosen.includes(o.value) && !options.some((p) => p.value === o.value)), ...options]
    : options

  const toggle = (one: string, on: boolean) => {
    const next = on ? [...chosen, one] : chosen.filter((c) => c !== one)
    setValue(next)
  }

  const words = (option: QuestionOption, at: number) => (
    <>
      {option.label}
      <Key show={keys} name={letter(at)} />
    </>
  )

  let list: React.ReactNode
  if (dropdown) {
    list = (
      <NativeSelect
        {...control}
        containerClassName="w-full"
        className={questionFlowFieldClass}
        value={written !== undefined || otherOpen ? OTHER : (chosen[0] ?? '')}
        onChange={(event) => {
          const next = event.target.value
          setOtherOpen(next === OTHER)
          setValue(next === OTHER ? '' : next)
        }}
      >
        <option value="">{question.placeholder ?? ''}</option>
        {shown.map((option) => (
          <option key={option.value} value={option.value}>
            {option.label}
          </option>
        ))}
        {question.allowOther && <option value={OTHER}>{labels.other}</option>}
      </NativeSelect>
    )
  } else if (many) {
    list = (
      <div role="group" aria-labelledby={titleId} aria-describedby={control['aria-describedby']} className="flex flex-col gap-1">
        {shown.map((option, at) => (
          <label key={option.value} className={questionFlowChoiceClass}>
            <Checkbox
              data-choice={at}
              checked={chosen.includes(option.value)}
              aria-invalid={control['aria-invalid']}
              onCheckedChange={(on) => toggle(option.value, on === true)}
            />
            <span className="min-w-0 break-words">
              {words(option, at)}
              {option.description && <span className={`${questionFlowDescriptionClass} block`}>{option.description}</span>}
            </span>
          </label>
        ))}
        {question.allowOther && (
          <label className={questionFlowChoiceClass}>
            <Checkbox
              data-choice={shown.length}
              checked={other}
              onCheckedChange={(on) => {
                setOtherOpen(on === true)
                if (on !== true && written !== undefined) toggle(written, false)
              }}
            />
            <span>
              {labels.other}
              <Key show={keys} name={letter(shown.length)} />
            </span>
          </label>
        )}
      </div>
    )
  } else {
    list = (
      <RadioGroup
        {...control}
        aria-labelledby={titleId}
        value={other ? OTHER : (chosen[0] ?? '')}
        onValueChange={(next) => {
          setOtherOpen(next === OTHER)
          setValue(next === OTHER ? (written ?? '') : next)
        }}
      >
        {shown.map((option, at) => (
          <span key={option.value} data-choice={at} className={questionFlowChoiceClass}>
            <RadioItem value={option.value} description={option.description} className="w-full">
              {words(option, at)}
            </RadioItem>
          </span>
        ))}
        {question.allowOther && (
          <span data-choice={shown.length} data-other="" className={questionFlowChoiceClass}>
            <RadioItem value={OTHER} className="w-full">
              {labels.other}
              <Key show={keys} name={letter(shown.length)} />
            </RadioItem>
          </span>
        )}
      </RadioGroup>
    )
  }

  return (
    <>
      {remote && (
        <Input
          type="search"
          aria-label={labels.search}
          placeholder={labels.search}
          className={questionFlowFieldClass}
          value={query}
          onChange={(event) => setQuery(event.target.value)}
        />
      )}
      {list}
      {other && (
        <Input
          aria-label={labels.other}
          placeholder={labels.otherPlaceholder}
          className={questionFlowFieldClass}
          value={written ?? ''}
          onChange={(event) => {
            const text = event.target.value
            setOtherOpen(true)
            const rest = chosen.filter(offered)
            setValue(many ? (text ? [...rest, text] : rest) : text)
          }}
        />
      )}
      {remote && (
        <div role="status" className={questionFlowDescriptionClass}>
          {status === 'loading' ? labels.loading : status === 'ready' && options.length === 0 ? labels.noOptions : ''}
        </div>
      )}
      {remote && status === 'error' && (
        <div className="flex flex-wrap items-center gap-3">
          <p role="alert" className={questionFlowErrorClass}>
            {labels.optionsFailed}
          </p>
          <Button type="button" variant="outline" size="sm" touchTarget onClick={retry}>
            {labels.retry}
          </Button>
        </div>
      )}
    </>
  )
}

/** The field of a built-in type: Refraction's own, tied to the title and the error. */
export function QuestionField(props: QuestionFieldProps): React.ReactElement | null {
  const { context, labels, keys, uploads } = props
  const { question, value, setValue, control, titleId } = context
  const text = typeof value === 'string' ? value : ''

  switch (question.type) {
    case 'short-text':
    case 'email':
      return (
        <Input
          {...control}
          type={question.type === 'email' ? 'email' : 'text'}
          autoComplete={question.type === 'email' ? 'email' : undefined}
          className={questionFlowFieldClass}
          placeholder={question.placeholder}
          value={text}
          onChange={(event) => setValue(event.target.value)}
        />
      )
    case 'long-text':
      return (
        <Textarea
          {...control}
          placeholder={question.placeholder}
          value={text}
          onChange={(event) => setValue(event.target.value)}
        />
      )
    case 'number':
      return <NumberInput context={context} />
    case 'single-choice':
    case 'multiple-choice':
      return <Choices {...props} />
    case 'yes-no':
      return (
        <RadioGroup
          {...control}
          aria-labelledby={titleId}
          value={value === true ? 'yes' : value === false ? 'no' : ''}
          onValueChange={(next) => setValue(next === 'yes')}
        >
          {(['yes', 'no'] as const).map((one) => (
            <span key={one} data-choice={one} className={questionFlowChoiceClass}>
              <RadioItem value={one} className="w-full">
                {labels[one]}
                <Key show={keys} name={labels[one].charAt(0).toUpperCase()} />
              </RadioItem>
            </span>
          ))}
        </RadioGroup>
      )
    case 'rating':
      return (
        <RatingScale
          {...control}
          aria-labelledby={titleId}
          count={typeof question.max === 'number' ? question.max : 5}
          value={typeof value === 'number' ? value : 0}
          onValueChange={setValue}
          minLabel={question.minLabel}
          maxLabel={question.maxLabel}
        />
      )
    case 'date':
      return (
        <DatePicker
          {...control}
          className={questionFlowFieldClass}
          value={fromDay(value)}
          minDate={fromDay(question.min)}
          maxDate={fromDay(question.max)}
          placeholder={question.placeholder}
          onChange={(date) => setValue(toDay(date))}
          onClear={() => setValue(null)}
          // Words that are no date stay an answer that does not pass.
          onInvalidChange={(reason) => reason && setValue('invalid')}
        />
      )
    case 'file': {
      const most = question.maxFiles ?? 1
      return (
        <div id={control.id} aria-describedby={control['aria-describedby']} role="group" aria-labelledby={titleId}>
          <FileUpload
            accept={question.accept}
            maxSize={question.maxSizeBytes}
            maxFiles={most}
            multiple={most > 1}
            files={uploads.files(question, value)}
            onFilesChange={(files) => uploads.change(question, value, files)}
            onRetry={(file) => uploads.retry(question, file)}
          />
        </div>
      )
    }
    default:
      return null
  }
}
