import * as React from 'react'
import {
  questionFlowCheckClass,
  questionFlowChoiceClass,
  questionFlowChoiceListClass,
  questionFlowChoiceRadioClass,
  questionFlowDescriptionClass,
  questionFlowEmptySelectClass,
  questionFlowErrorClass,
  questionFlowFieldClass,
  questionFlowKeyClass,
  questionFlowRowClass,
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
import { cn } from '@refraction-ui/shared'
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
  /** One question at a time: choices are bordered rows. */
  rows: boolean
  loadOptions?: LoadOptions
  known: Map<string, QuestionOption[]>
  uploads: Uploads
}

/** The key that chooses, shown where a pointer can hover. */
function Key({ show, name }: { show: boolean; name: string }) {
  if (!show || !name) return null
  return (
    <span aria-hidden="true" className={questionFlowKeyClass}>
      <ShortcutBadge keys={[name]} platform={false} />
    </span>
  )
}

interface ChoiceWords {
  rows: boolean
  keys: boolean
  /** The key of this choice. */
  name: string
  chosen: boolean
  description?: string
  children: React.ReactNode
}

/** What a choice says: in a row, its key, its words and a tick. */
function Words({ rows, keys, name, chosen, description, children }: ChoiceWords) {
  const words = (
    <>
      {children}
      {description && <span className={`${questionFlowDescriptionClass} block`}>{description}</span>}
    </>
  )
  if (!rows) return <span className="min-w-0 break-words">{words}</span>
  return (
    <span className="flex w-full min-w-0 items-center gap-3">
      <Key show={keys} name={name} />
      <span className="min-w-0 flex-1 break-words">{words}</span>
      <svg
        aria-hidden="true"
        data-slot="check"
        className={cn(questionFlowCheckClass, !chosen && 'invisible')}
        viewBox="0 0 24 24"
        fill="none"
        stroke="currentColor"
        strokeWidth="3"
        strokeLinecap="round"
        strokeLinejoin="round"
      >
        <path d="M20 6 9 17l-5-5" />
      </svg>
    </span>
  )
}

/** The classes of the element around a radio, and of its label. */
const radioLook = (rows: boolean) =>
  rows
    ? { around: 'flex', label: questionFlowRowClass }
    : { around: questionFlowChoiceClass, label: questionFlowChoiceRadioClass }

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

function Choices({ context, labels, keys, rows, loadOptions, known }: QuestionFieldProps) {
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
    <Words rows={rows} keys={keys} name={letter(at)} chosen={!other && chosen.includes(option.value)} description={option.description}>
      {option.label}
    </Words>
  )
  const radio = radioLook(rows)
  const boxClass = rows ? questionFlowRowClass : questionFlowChoiceClass

  let list: React.ReactNode
  if (dropdown) {
    list = (
      <NativeSelect
        {...control}
        containerClassName="w-full"
        className={cn(questionFlowFieldClass, !other && chosen.length === 0 && questionFlowEmptySelectClass)}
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
      <div role="group" aria-labelledby={titleId} aria-describedby={control['aria-describedby']} className={questionFlowChoiceListClass}>
        {shown.map((option, at) => {
          const on = chosen.includes(option.value)
          return (
            <label key={option.value} className={boxClass} data-state={on ? 'checked' : 'unchecked'}>
              <Checkbox
                data-choice={at}
                checked={on}
                aria-invalid={control['aria-invalid']}
                onCheckedChange={(next) => toggle(option.value, next === true)}
              />
              <Words rows={rows} keys={keys} name={letter(at)} chosen={on} description={option.description}>
                {option.label}
              </Words>
            </label>
          )
        })}
        {question.allowOther && (
          <label className={boxClass} data-state={other ? 'checked' : 'unchecked'}>
            <Checkbox
              data-choice={shown.length}
              checked={other}
              onCheckedChange={(on) => {
                setOtherOpen(on === true)
                if (on !== true && written !== undefined) toggle(written, false)
              }}
            />
            <Words rows={rows} keys={keys} name={letter(shown.length)} chosen={other}>
              {labels.other}
            </Words>
          </label>
        )}
      </div>
    )
  } else {
    list = (
      <RadioGroup
        {...control}
        aria-labelledby={titleId}
        className={questionFlowChoiceListClass}
        value={other ? OTHER : (chosen[0] ?? '')}
        onValueChange={(next) => {
          setOtherOpen(next === OTHER)
          setValue(next === OTHER ? (written ?? '') : next)
        }}
      >
        {shown.map((option, at) => (
          <span key={option.value} data-choice={at} className={radio.around}>
            <RadioItem value={option.value} className={radio.label}>
              {words(option, at)}
            </RadioItem>
          </span>
        ))}
        {question.allowOther && (
          <span data-choice={shown.length} data-other="" className={radio.around}>
            <RadioItem value={OTHER} className={radio.label}>
              <Words rows={rows} keys={keys} name={letter(shown.length)} chosen={other}>
                {labels.other}
              </Words>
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
  const { context, labels, keys, rows, uploads } = props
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
    case 'yes-no': {
      const look = radioLook(rows)
      return (
        <RadioGroup
          {...control}
          aria-labelledby={titleId}
          className={questionFlowChoiceListClass}
          value={value === true ? 'yes' : value === false ? 'no' : ''}
          onValueChange={(next) => setValue(next === 'yes')}
        >
          {(['yes', 'no'] as const).map((one) => (
            <span key={one} data-choice={one} className={look.around}>
              <RadioItem value={one} className={look.label}>
                <Words rows={rows} keys={keys} name={labels[one].charAt(0).toUpperCase()} chosen={value === (one === 'yes')}>
                  {labels[one]}
                </Words>
              </RadioItem>
            </span>
          ))}
        </RadioGroup>
      )
    }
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
