import * as React from 'react'
import {
  DEFAULT_QUESTION_FLOW_LABELS,
  END,
  buildDraft,
  buildResult,
  createDraftSaver,
  createResponseId,
  endingFor,
  fillLabel,
  isEmptyAnswer,
  questionFlowActionsClass,
  questionFlowBarClass,
  questionFlowBottomClass,
  questionFlowBottomInnerClass,
  questionFlowCenteredClass,
  questionFlowClass,
  questionFlowDescriptionClass,
  questionFlowErrorClass,
  questionFlowFooterClass,
  questionFlowFullScreenClass,
  questionFlowHintClass,
  questionFlowMiddleClass,
  questionFlowScrollClass,
  questionFlowStepClass,
  questionFlowStepTitleClass,
  questionFlowTitleClass,
  questionFlowTopClass,
  questionPath,
  questionProgress,
  recallAnswers,
  validateAnswer,
  type Answer,
  type Answers,
  type DraftSaver,
  type Ending,
  type Question,
  type QuestionFlowDefinition,
  type QuestionFlowLabels,
  type QuestionFlowResponse,
  type QuestionOption,
} from '@refraction-ui/question-flow'
import { Button } from '@refraction-ui/react-button'
import { ShortcutBadge } from '@refraction-ui/react-keyboard-shortcut'
import { ProgressBar } from '@refraction-ui/react-progress-display'
import { cn, devWarn } from '@refraction-ui/shared'
import { QuestionField, isGroup, type QuestionContext } from './question-field.js'
import type { LoadOptions } from './use-options.js'
import { useUploads, type UploadFile } from './use-uploads.js'

export interface QuestionFlowClassNames {
  welcome?: string
  header?: string
  question?: string
  footer?: string
  ending?: string
}

export interface QuestionFlowSlots {
  welcome?: (context: { start(): void }) => React.ReactNode
  /** Above the question, in place of the progress. */
  header?: (context: { current: number; total: number; question: Question }) => React.ReactNode
  /** Under the buttons. */
  footer?: (context: { question?: Question; answers: Answers }) => React.ReactNode
  ending?: (context: { ending?: Ending; result: QuestionFlowResponse }) => React.ReactNode
  loading?: React.ReactNode
  loadError?: (context: { retry?(): void }) => React.ReactNode
}

export interface QuestionFlowProps
  extends Omit<React.HTMLAttributes<HTMLDivElement>, 'onSubmit' | 'defaultValue' | 'children'> {
  /** The questions, as JSON. It may arrive late. */
  definition?: QuestionFlowDefinition
  loading?: boolean
  /** Set when the definition could not be loaded. */
  loadError?: boolean
  onRetryLoad?: () => void
  answers?: Answers
  defaultAnswers?: Answers
  onAnswersChange?: (answers: Answers) => void
  currentId?: string
  defaultCurrentId?: string
  onCurrentIdChange?: (id: string) => void
  /** The id of this response. Made once per flow when not given. */
  responseId?: string
  mode?: 'one-at-a-time' | 'page'
  /**
   * Fills the screen: the progress stays at the top, the question is in the middle and scrolls when
   * it is long, and the buttons stay in reach, above an on-screen keyboard too. Give it a page of
   * its own, as it covers what else is there.
   */
  fullScreen?: boolean
  /** In full screen, at the start of the top. */
  logo?: React.ReactNode
  /** In full screen, shows a close button that calls this. */
  onClose?: () => void
  labels?: Partial<QuestionFlowLabels>
  progress?: 'bar' | 'count' | 'none'
  motion?: 'slide' | 'fade' | 'none'
  align?: 'start' | 'center'
  /** Continue by itself when one choice, yes or no, or a rating is chosen. */
  autoAdvance?: boolean
  /** Letters, digits and Alt with the arrows, and the hints for them. */
  shortcuts?: boolean
  renderQuestion?: (context: QuestionContext, field: React.ReactNode) => React.ReactNode
  questionTypes?: Record<string, (context: QuestionContext) => React.ReactNode>
  slots?: QuestionFlowSlots
  classNames?: QuestionFlowClassNames
  loadOptions?: LoadOptions
  /** Null, or what is wrong with the answer. */
  checkAnswer?: (key: string, value: Answer, context: { answers: Answers; signal: AbortSignal }) => Promise<string | null>
  saveProgress?: (draft: QuestionFlowResponse, context: { signal: AbortSignal }) => Promise<unknown>
  uploadFile?: UploadFile
  onSubmit?: (result: QuestionFlowResponse, context: { signal: AbortSignal }) => unknown
}

const TYPING = 'textarea, select, [contenteditable=""], [contenteditable="true"], input:not([type=checkbox]):not([type=radio]):not([type=button]):not([type=submit])'
const CONTROL = '[role=radio][aria-checked=true], input:not([type=hidden]), textarea, select, [role=radio], [role=checkbox], button'

const reducedMotion = () =>
  typeof window !== 'undefined' && !!window.matchMedia?.('(prefers-reduced-motion: reduce)').matches

/** A form that asks one question at a time, or all of them on a page, from a definition. */
export const QuestionFlow = React.forwardRef<HTMLDivElement, QuestionFlowProps>(function QuestionFlow(
  {
    definition,
    loading = false,
    loadError = false,
    onRetryLoad,
    answers: givenAnswers,
    defaultAnswers,
    onAnswersChange,
    currentId: givenId,
    defaultCurrentId,
    onCurrentIdChange,
    responseId,
    mode = 'one-at-a-time',
    fullScreen = false,
    logo,
    onClose,
    labels: givenLabels,
    progress = 'bar',
    motion = 'slide',
    align = 'start',
    autoAdvance = true,
    shortcuts = true,
    renderQuestion,
    questionTypes,
    slots = {},
    classNames = {},
    loadOptions,
    checkAnswer,
    saveProgress,
    uploadFile,
    onSubmit,
    className,
    onKeyDown,
    onClick,
    ...props
  },
  ref,
) {
  const labels = { ...DEFAULT_QUESTION_FLOW_LABELS, ...givenLabels }
  const onePage = mode === 'page'
  const uid = React.useId()
  const [ownAnswers, setOwnAnswers] = React.useState<Answers>(defaultAnswers ?? {})
  const [ownId, setOwnId] = React.useState(defaultCurrentId)
  const [started, setStarted] = React.useState(defaultCurrentId !== undefined)
  const [errors, setErrors] = React.useState<Record<string, string>>({})
  const [checking, setChecking] = React.useState(false)
  const [sending, setSending] = React.useState(false)
  const [sendFailed, setSendFailed] = React.useState(false)
  const [saveFailed, setSaveFailed] = React.useState(false)
  const [done, setDone] = React.useState<QuestionFlowResponse>()
  /** Which field is to get the focus, counted so that the same one can twice. */
  const [focus, setFocus] = React.useState<{ id: string; n: number }>()

  const [ownResponseId] = React.useState(createResponseId)
  const known = React.useRef(new Map<string, QuestionOption[]>()).current

  const given = givenAnswers ?? ownAnswers
  const defaults = Object.fromEntries(
    (definition?.questions ?? []).filter((q) => q.defaultValue !== undefined).map((q) => [q.id, q.defaultValue!]),
  )
  const answers: Answers = { ...defaults, ...given }
  // What the latest event left, for what runs before the next render.
  const answersRef = React.useRef(answers)
  answersRef.current = answers

  const path = definition ? questionPath(definition, answers) : []
  const wantedId = givenId ?? ownId
  const current = path.find(({ id }) => id === wantedId) ?? path[0]
  const currentId = current?.id

  const latest = React.useRef({ saveProgress, currentId, responseId: responseId ?? ownResponseId })
  latest.current = { saveProgress, currentId, responseId: responseId ?? ownResponseId }

  const sendingRef = React.useRef(false)
  const doneRef = React.useRef(false)
  const saverRef = React.useRef<DraftSaver<QuestionFlowResponse>>(undefined)
  saverRef.current ??= createDraftSaver<QuestionFlowResponse>(
    async (draft, signal) => latest.current.saveProgress?.(draft, { signal }),
    (saved) => setSaveFailed(!saved),
  )
  const saver = saverRef.current
  React.useEffect(() => () => saver.flush(), [saver])

  const save = (next: Answers, at: string | undefined) => {
    if (!definition || !latest.current.saveProgress || sendingRef.current || doneRef.current) return
    saver.push(buildDraft(definition, next, latest.current.responseId, at))
  }

  const checkRef = React.useRef<AbortController>(undefined)
  /** The Continue under way, so that a second press waits for it. */
  const busyRef = React.useRef<object>(undefined)
  const stopCheck = () => {
    // A check that is dropped no longer holds Continue back, however long it takes.
    if (checkRef.current) busyRef.current = undefined
    checkRef.current?.abort()
    checkRef.current = undefined
    setChecking(false)
  }
  React.useEffect(() => () => checkRef.current?.abort(), [])

  const setAnswer = (questionId: string, value: Answer) => {
    const next = { ...answersRef.current, [questionId]: value }
    answersRef.current = next
    stopCheck()
    setSendFailed(false)
    setOwnAnswers(next)
    onAnswersChange?.(next)
    setErrors((was) => {
      if (!(questionId in was)) return was
      const { [questionId]: _, ...rest } = was
      return rest
    })
    save(next, latest.current.currentId)
  }

  const uploads = useUploads(uploadFile, setAnswer, (at) => fillLabel(labels.file, { current: at + 1 }), labels.uploadFailed)

  // ── Steps ────────────────────────────────────────────────────
  const direction = React.useRef(1)
  const goTo = (id: string, way = 1) => {
    direction.current = way
    stopCheck()
    setSendFailed(false)
    setStarted(true)
    setOwnId(id)
    onCurrentIdChange?.(id)
    setFocus((was) => ({ id, n: (was?.n ?? 0) + 1 }))
    save(answersRef.current, id)
  }

  const rootRef = React.useRef<HTMLDivElement | null>(null)
  const setRoot = (node: HTMLDivElement | null) => {
    rootRef.current = node
    if (typeof ref === 'function') ref(node)
    else if (ref) ref.current = node
  }

  const stepOf = (id: string) =>
    Array.from(rootRef.current?.querySelectorAll<HTMLElement>('[data-question]') ?? []).find(
      (node) => node.dataset.question === id,
    )

  React.useEffect(() => {
    if (!focus) return
    const step = stepOf(focus.id)
    const field = step?.querySelector('[data-slot=field]')
    const control = field?.querySelector<HTMLElement>(CONTROL)
    ;(control ?? step?.querySelector<HTMLElement>('[data-slot=title]'))?.focus()
    if (step && motion !== 'none' && !onePage && !reducedMotion()) {
      const from = motion === 'slide' ? { opacity: 0, transform: `translateY(${direction.current * 12}px)` } : { opacity: 0 }
      step.animate?.([from, { opacity: 1, transform: 'none' }], { duration: 200, easing: 'ease-out' })
    }
    // Only a new step or a new error moves the focus.
  }, [focus])

  // A keyboard on the screen covers the page in some browsers, so the flow takes what is left.
  React.useEffect(() => {
    const viewport = window.visualViewport
    const node = rootRef.current
    if (!fullScreen || !viewport || !node) return
    const fit = () => {
      // Zoomed in, the person moves over the flow, which keeps its size.
      if (viewport.scale > 1.01) return
      node.style.setProperty('--question-flow-top', `${viewport.offsetTop}px`)
      node.style.setProperty('--question-flow-height', `${viewport.height}px`)
    }
    const resized = () => {
      fit()
      const active = document.activeElement
      if (viewport.scale <= 1.01 && active?.closest('[data-slot=field]') && node.contains(active)) {
        active.scrollIntoView?.({ block: 'nearest' })
      }
    }
    fit()
    viewport.addEventListener('resize', resized)
    viewport.addEventListener('scroll', fit)
    return () => {
      viewport.removeEventListener('resize', resized)
      viewport.removeEventListener('scroll', fit)
      node.style.removeProperty('--question-flow-top')
      node.style.removeProperty('--question-flow-height')
    }
  }, [fullScreen])

  const endingRef = React.useRef<HTMLHeadingElement>(null)
  React.useEffect(() => {
    if (done) endingRef.current?.focus()
  }, [done])

  const fail = (id: string, message: string) => {
    setErrors((was) => ({ ...was, [id]: message }))
    setFocus((was) => ({ id, n: (was?.n ?? 0) + 1 }))
  }

  /** Whether this answer passes, here and with the app. False also when the person moved on meanwhile. */
  const passes = async (question: Question): Promise<boolean> => {
    if (uploads.busy(question.id)) return fail(question.id, labels.uploading), false
    if (uploads.failed(question.id)) return fail(question.id, labels.uploadFailed), false
    const value = answersRef.current[question.id]
    const problem = validateAnswer(question, value, labels)
    if (problem) return fail(question.id, problem.message), false
    if (!question.checkKey || !checkAnswer || value === undefined || isEmptyAnswer(value)) return true
    const controller = new AbortController()
    checkRef.current = controller
    setChecking(true)
    let message: string | null
    try {
      message = await checkAnswer(question.checkKey, value, { answers: answersRef.current, signal: controller.signal })
    } catch {
      message = labels.checkFailed
    }
    if (controller.signal.aborted) return false
    checkRef.current = undefined
    setChecking(false)
    if (message) return fail(question.id, message), false
    return true
  }

  const submit = async () => {
    if (!definition || sendingRef.current) return
    sendingRef.current = true
    setSending(true)
    setSendFailed(false)
    const result = buildResult(definition, answersRef.current, latest.current.responseId)
    try {
      await saver.stop()
      await onSubmit?.(result, { signal: new AbortController().signal })
      doneRef.current = true
      setDone(result)
    } catch {
      setSendFailed(true)
      // The draft that waited was dropped for the submit, so it is saved again.
      sendingRef.current = false
      save(answersRef.current, latest.current.currentId)
    } finally {
      sendingRef.current = false
      setSending(false)
    }
  }

  /** Continue: check what is on screen, then go on or send. */
  const advance = async () => {
    if (!definition || !current || busyRef.current || sendingRef.current) return
    const turn = {}
    busyRef.current = turn
    try {
      const now = questionPath(definition, answersRef.current)
      const at = now.findIndex(({ id }) => id === current.id)
      if (!onePage) {
        if (!(await passes(current))) return
        if (at < now.length - 1) return goTo(now[at + 1].id)
      }
      // Everything on the path again, as a resumed draft may hold what no longer passes.
      const wrong = now.filter((q) => validateAnswer(q, answersRef.current[q.id], labels) || uploads.busy(q.id))
      if (onePage && wrong.length > 0) {
        setErrors(
          Object.fromEntries(
            wrong.map((q) => [q.id, validateAnswer(q, answersRef.current[q.id], labels)?.message ?? labels.uploading]),
          ),
        )
        setFocus((was) => ({ id: wrong[0].id, n: (was?.n ?? 0) + 1 }))
        return
      }
      if (onePage) {
        for (const question of now) if (!(await passes(question))) return
      } else if (wrong.length > 0) {
        goTo(wrong[0].id, -1)
        return void (await passes(wrong[0]))
      }
      await submit()
    } finally {
      if (busyRef.current === turn) busyRef.current = undefined
    }
  }

  const back = () => {
    const at = path.findIndex(({ id }) => id === currentId)
    if (at > 0) goTo(path[at - 1].id, -1)
  }

  const [choice, setChoice] = React.useState(0)
  React.useEffect(() => {
    if (choice) void advance()
    // A choice asks to continue once; the answer is on screen by now.
  }, [choice])

  const autoType = (question: Question) =>
    question.type === 'yes-no' ||
    question.type === 'rating' ||
    (question.type === 'single-choice' && question.settings?.display !== 'dropdown')

  const handleClick = (event: React.MouseEvent<HTMLDivElement>) => {
    onClick?.(event)
    if (onePage || !autoAdvance || !current || !autoType(current)) return
    // Arrow keys choose without a click, so they never continue.
    const radio = (event.target as Element).closest('[role=radio]')
    if (!radio || radio.closest('[data-other]')) return
    if (path[path.length - 1]?.id === current.id) return
    setChoice((n) => n + 1)
  }

  const handleKeyDown = (event: React.KeyboardEvent<HTMLDivElement>) => {
    onKeyDown?.(event)
    const target = event.target as HTMLElement
    // A popover drawn outside the flow sends its keys here too.
    if (event.defaultPrevented || event.nativeEvent.isComposing || !rootRef.current?.contains(target)) return
    if (target.closest('[role=dialog], [role=listbox], [role=grid]') && rootRef.current.contains(target.closest('[role=dialog], [role=listbox], [role=grid]'))) return
    const { key, altKey, ctrlKey, metaKey, shiftKey } = event
    if (altKey) {
      if (ctrlKey || metaKey || shiftKey || !shortcuts || onePage || done || target.matches('textarea')) return
      if (key === 'ArrowUp') back()
      else if (key === 'ArrowDown') void advance()
      else return
      return event.preventDefault()
    }
    if (done) return
    if (key === 'Enter') {
      if (shiftKey || event.repeat) return
      if (target.matches('textarea')) {
        if (!(ctrlKey || metaKey)) return
      } else if (ctrlKey || metaKey) return
      else if (target.matches('[role=radio]')) {
        // Enter on the chosen one continues; on another it chooses, as a button does.
        if (target.getAttribute('aria-checked') !== 'true') return
      } else if (target.matches('a, button:not([role=checkbox])')) return
      event.preventDefault()
      if (!started && definition?.welcome && !onePage && path[0]) return goTo(path[0].id)
      return void advance()
    }
    if (ctrlKey || metaKey || !shortcuts || onePage || !current || target.matches(TYPING)) return
    const step = stepOf(current.id)
    let pick: string | undefined
    if (current.type === 'yes-no') {
      if (key.toLowerCase() === labels.yes.charAt(0).toLowerCase()) pick = '[data-choice=yes] [role=radio]'
      else if (key.toLowerCase() === labels.no.charAt(0).toLowerCase()) pick = '[data-choice=no] [role=radio]'
    } else if (current.type === 'rating') {
      if (/^\d$/.test(key)) pick = `[data-slot=field] [role=radio]:nth-of-type(n)`
    } else if ((current.type === 'single-choice' || current.type === 'multiple-choice') && /^[a-z]$/i.test(key)) {
      const at = key.toLowerCase().charCodeAt(0) - 97
      pick = `[data-choice="${at}"] [role=radio], [role=checkbox][data-choice="${at}"]`
    }
    if (!pick) return
    const node =
      current.type === 'rating'
        ? step?.querySelectorAll<HTMLElement>('[data-slot=field] [role=radio]')[(key === '0' ? 10 : Number(key)) - 1]
        : step?.querySelector<HTMLElement>(pick)
    if (!node) return
    event.preventDefault()
    node.focus()
    // A click chooses, and continues where one choice is the whole answer.
    node.click()
  }

  // ── What is drawn ────────────────────────────────────────────
  const rootProps = {
    ...props,
    ref: setRoot,
    'data-slot': 'question-flow',
    'data-mode': mode,
    'data-full-screen': fullScreen || undefined,
    className: cn(fullScreen ? questionFlowFullScreenClass : questionFlowClass, align === 'center' && questionFlowCenteredClass, className),
    onKeyDown: handleKeyDown,
    onClick: handleClick,
    ...(!loadError && (loading || !definition) && { 'aria-busy': true }),
  }

  /** Puts the parts of a screen in their places: under each other, or over the whole screen. */
  const layout = (parts: {
    header?: React.ReactNode
    content?: React.ReactNode
    actions?: React.ReactNode
    footer?: React.ReactNode
    /** Changes with what is asked, so that each question begins at its top. */
    step?: string
    onSubmit?: (event: React.FormEvent) => void
  }) => {
    const form = (className: string, children: React.ReactNode) =>
      parts.onSubmit ? (
        <form noValidate className={className} onSubmit={parts.onSubmit}>
          {children}
        </form>
      ) : (
        <div className={className}>{children}</div>
      )
    if (!fullScreen) {
      const body = (
        <>
          {parts.content}
          {parts.actions}
        </>
      )
      return (
        <div {...rootProps}>
          {parts.header}
          {parts.onSubmit ? form('flex min-w-0 flex-col gap-[var(--rfr-question-flow-gap,1.5rem)]', body) : body}
          {parts.footer}
        </div>
      )
    }
    return (
      <div {...rootProps}>
        {(logo || onClose || parts.header) && (
          <div data-slot="top" className={questionFlowTopClass}>
            {(logo || onClose) && (
              <div className={questionFlowBarClass}>
                <div data-slot="logo" className="min-w-0">
                  {logo}
                </div>
                {onClose && (
                  <Button type="button" variant="ghost" size="icon" touchTarget aria-label={labels.close} onClick={onClose}>
                    <svg aria-hidden="true" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round">
                      <path d="M6 6l12 12M18 6L6 18" />
                    </svg>
                  </Button>
                )}
              </div>
            )}
            {parts.header}
          </div>
        )}
        {form(
          'flex min-h-0 flex-1 flex-col',
          <>
            <div key={parts.step} data-slot="scroll" className={questionFlowScrollClass}>
              <div className={questionFlowMiddleClass}>{parts.content}</div>
            </div>
            {parts.actions && (
              <div data-slot="bottom" className={questionFlowBottomClass}>
                <div className={questionFlowBottomInnerClass}>{parts.actions}</div>
              </div>
            )}
          </>,
        )}
        {parts.footer && (
          <div className={questionFlowFooterClass}>
            <div className={questionFlowBottomInnerClass}>{parts.footer}</div>
          </div>
        )}
      </div>
    )
  }

  if (loadError) {
    return layout({
      content: slots.loadError ? (
        slots.loadError({ retry: onRetryLoad })
      ) : (
        <div className={questionFlowActionsClass}>
          <p role="alert" className={questionFlowErrorClass}>
            {labels.flowFailed}
          </p>
          {onRetryLoad && (
            <Button type="button" variant="outline" touchTarget onClick={onRetryLoad}>
              {labels.retry}
            </Button>
          )}
        </div>
      ),
    })
  }
  if (loading || !definition) {
    return layout({
      content: slots.loading ?? (
        <p role="status" className={questionFlowDescriptionClass}>
          {labels.loadingFlow}
        </p>
      ),
    })
  }

  const recall = (text: string) =>
    recallAnswers(text, definition, answers, Object.fromEntries(known), labels)

  // One question at a time, the title is what the screen is about.
  const titleClass = onePage ? questionFlowTitleClass : cn(questionFlowTitleClass, questionFlowStepTitleClass)

  if (done) {
    const ending = endingFor(definition, answers)
    return layout({
      content: slots.ending ? (
        slots.ending({ ending, result: done })
      ) : (
        <div data-slot="ending" className={cn(questionFlowStepClass, classNames.ending)}>
          <h2 ref={endingRef} tabIndex={-1} role="status" data-slot="title" className={titleClass}>
            {ending ? recall(ending.title) : labels.done}
          </h2>
          {ending?.description && <p className={questionFlowDescriptionClass}>{recall(ending.description)}</p>}
        </div>
      ),
    })
  }

  const welcome = definition.welcome && (
    <div data-slot="welcome" className={cn(questionFlowStepClass, classNames.welcome)}>
      <h2 className={titleClass}>{definition.welcome.title}</h2>
      {definition.welcome.description && <p className={questionFlowDescriptionClass}>{definition.welcome.description}</p>}
    </div>
  )

  if (!onePage && definition.welcome && !started && wantedId === undefined) {
    const start = () => path[0] && goTo(path[0].id)
    if (slots.welcome) return layout({ content: slots.welcome({ start }) })
    return layout({
      content: welcome,
      actions: (
        <div data-slot="actions" className={cn(questionFlowActionsClass, classNames.footer)}>
          <Button type="button" touchTarget onClick={start}>
            {definition.welcome.buttonLabel ?? labels.start}
          </Button>
        </div>
      ),
    })
  }
  if (!current) return layout({})

  const renderStep = (question: Question, Title: 'h2' | 'h3') => {
    const fieldId = `${uid}${question.id}`
    const titleId = `${fieldId}-title`
    const descriptionId = question.description ? `${fieldId}-description` : undefined
    const error = errors[question.id]
    const errorId = error ? `${fieldId}-error` : undefined
    const context: QuestionContext = {
      question,
      value: answers[question.id],
      answers,
      setValue: (value) => setAnswer(question.id, value),
      error,
      titleId,
      control: {
        id: fieldId,
        'aria-describedby': [descriptionId, errorId].filter(Boolean).join(' ') || undefined,
        'aria-invalid': error ? true : undefined,
        'aria-required': question.required ? true : undefined,
      },
    }
    const custom = questionTypes?.[question.type]
    let field: React.ReactNode = custom ? (
      custom(context)
    ) : question.type === 'statement' ? null : (
      <QuestionField
        key={question.id}
        context={context}
        labels={labels}
        keys={shortcuts && !onePage}
        rows={!onePage}
        loadOptions={loadOptions}
        known={known}
        uploads={uploads}
      />
    )
    if (renderQuestion) field = renderQuestion(context, field)
    else if (field === null && question.type !== 'statement' && !custom) {
      devWarn('react-question-flow/type', `No renderer for the question type "${question.type}". Pass questionTypes.`)
    }

    const group = isGroup(question)
    const words = recall(question.title)
    const heading = (
      <Title id={titleId} tabIndex={-1} data-slot="title" className={titleClass}>
        {group || custom || question.type === 'statement' || question.type === 'file' ? words : <label htmlFor={fieldId}>{words}</label>}
        {!question.required && question.type !== 'statement' && (
          <span className={`${questionFlowDescriptionClass} ms-2 font-normal`}>{labels.optional}</span>
        )}
      </Title>
    )
    const body = (
      <>
        {question.description && (
          <p id={descriptionId} className={questionFlowDescriptionClass}>
            {recall(question.description)}
          </p>
        )}
        <div data-slot="field" className="flex min-w-0 flex-col gap-2 text-start">
          {field}
        </div>
        {error && (
          <p id={errorId} role="alert" data-slot="error" className={questionFlowErrorClass}>
            {error}
          </p>
        )}
      </>
    )
    const shared = {
      'data-question': question.id,
      className: cn(questionFlowStepClass, classNames.question),
    }
    return group ? (
      <fieldset key={question.id} {...shared}>
        <legend className="mb-3 w-full p-0">{heading}</legend>
        {body}
      </fieldset>
    ) : (
      <div key={question.id} {...shared}>
        {heading}
        {body}
      </div>
    )
  }

  const position = questionProgress(definition, answers, current.id)
  const where = fillLabel(labels.progress, position)
  const last = onePage || path[path.length - 1]?.id === current.id
  const busy = checking || sending

  return layout({
    header: !onePage && (
      <div data-slot="header" className={cn('flex flex-col gap-2', classNames.header)}>
        {slots.header ? (
          slots.header({ ...position, question: current })
        ) : progress === 'bar' ? (
          <ProgressBar value={position.current - 1} max={position.total} size="sm" aria-label={where} />
        ) : progress === 'count' ? (
          <p aria-hidden="true" className={questionFlowDescriptionClass}>
            {where}
          </p>
        ) : null}
        <div aria-live="polite" className="sr-only">
          {where}
        </div>
      </div>
    ),
    content: onePage ? (
      <>
        {welcome}
        {path.map((question) => renderStep(question, 'h3'))}
      </>
    ) : (
      renderStep(current, 'h2')
    ),
    actions: (
      <>
        {sendFailed && (
          <p role="alert" className={questionFlowErrorClass}>
            {labels.submitFailed}
          </p>
        )}
        <div data-slot="actions" className={cn(questionFlowActionsClass, classNames.footer)}>
          {!onePage && path[0]?.id !== current.id && (
            <Button type="button" variant="outline" touchTarget disabled={sending} onClick={back}>
              {labels.back}
            </Button>
          )}
          <Button type="submit" touchTarget loading={busy} loadingLabel={sending ? labels.submitting : undefined}>
            {sendFailed ? labels.retry : last ? labels.submit : ((!onePage && current.buttonLabel) || labels.continue)}
          </Button>
          {shortcuts && !onePage && current.type !== 'long-text' && (
            <span aria-hidden="true" className={`${questionFlowHintClass} items-center gap-2 ${questionFlowDescriptionClass}`}>
              <ShortcutBadge keys={['Enter']} platform={false} />
            </span>
          )}
          {shortcuts && !onePage && current.type === 'long-text' && (
            <span aria-hidden="true" className={`${questionFlowHintClass} items-center gap-2`}>
              <ShortcutBadge keys={['Mod', 'Enter']} />
            </span>
          )}
        </div>
        {saveFailed && (
          <p role="status" className={questionFlowDescriptionClass}>
            {labels.saveFailed}
          </p>
        )}
      </>
    ),
    footer: slots.footer?.({ question: onePage ? undefined : current, answers }),
    step: onePage ? undefined : current.id,
    onSubmit: (event) => {
      event.preventDefault()
      void advance()
    },
  })
})
