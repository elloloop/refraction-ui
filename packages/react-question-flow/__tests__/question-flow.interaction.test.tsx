// @vitest-environment jsdom
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { QuestionFlow, type QuestionFlowDefinition, type QuestionFlowProps, type QuestionFlowResponse } from '../src/index.js'

;(globalThis as { IS_REACT_ACT_ENVIRONMENT?: boolean }).IS_REACT_ACT_ENVIRONMENT = true

let container: HTMLDivElement
let root: Root

beforeEach(() => {
  container = document.body.appendChild(document.createElement('div'))
  root = createRoot(container)
})

afterEach(() => {
  act(() => root.unmount())
  container.remove()
  vi.useRealTimers()
})

const definition: QuestionFlowDefinition = {
  version: 1,
  id: 'survey',
  welcome: { title: 'Hello' },
  questions: [
    { id: 'name', type: 'short-text', title: 'Your name?', required: true, checkKey: 'name' },
    {
      id: 'role',
      type: 'single-choice',
      title: 'Your role, {{name|friend}}?',
      required: true,
      options: [
        { value: 'dev', label: 'Developer' },
        { value: 'design', label: 'Designer' },
      ],
    },
    { id: 'news', type: 'yes-no', title: 'News?', showWhen: { question: 'role', is: 'equals', value: 'dev' } },
    { id: 'score', type: 'rating', title: 'Score?' },
    { id: 'notes', type: 'long-text', title: 'Notes?' },
  ],
  endings: [{ id: 'end', title: 'Thanks, {{name}}' }],
}

const show = (props: Partial<QuestionFlowProps> = {}) =>
  act(async () => root.render(<QuestionFlow definition={definition} {...props} />))

const $ = <T extends Element = HTMLElement>(selector: string) => container.querySelector<T>(selector)!
const title = () => $('[data-slot=title]').textContent
const button = (name: string) => [...container.querySelectorAll('button')].find((b) => b.textContent === name)!
const press = (name: string) => act(async () => button(name).click())
const key = (name: string, init: KeyboardEventInit = {}, target?: Element) =>
  act(async () => {
    const at = target ?? (container.contains(document.activeElement) ? document.activeElement! : $('[data-slot=question-flow]'))
    at.dispatchEvent(new KeyboardEvent('keydown', { key: name, bubbles: true, cancelable: true, ...init }))
  })
const type = (text: string, selector = 'input') =>
  act(async () => {
    const field = $<HTMLInputElement>(selector)
    const proto = field instanceof HTMLTextAreaElement ? HTMLTextAreaElement.prototype : HTMLInputElement.prototype
    Object.getOwnPropertyDescriptor(proto, 'value')!.set!.call(field, text)
    field.dispatchEvent(new Event('input', { bubbles: true }))
  })

describe('one question at a time', () => {
  it('is answered from start to end with the keyboard', async () => {
    const onSubmit = vi.fn()
    await show({ onSubmit, responseId: 'r1' })
    await press('Start')
    expect(document.activeElement).toBe($('input'))

    await key('Enter')
    expect($('[role=alert]').textContent).toBe('Answer this question to continue.')
    expect($('input').getAttribute('aria-describedby')).toBe($('[role=alert]').id)
    expect(document.activeElement).toBe($('input'))

    await type('Sam')
    // A letter typed in a field is a letter.
    await key('a')
    await key('Enter')
    expect(title()).toBe('Your role, Sam?')
    expect($('fieldset legend h2')).toBeTruthy()

    await key('a')
    expect(title()).toBe('News?Optional')
    await key('y')
    expect(title()).toBe('Score?Optional')
    await key('ArrowUp', { altKey: true })
    expect(title()).toBe('News?Optional')
    await key('ArrowDown', { altKey: true })
    await key('4')
    expect(title()).toBe('Notes?Optional')

    await type('Hello', 'textarea')
    await key('Enter')
    await key('Enter', { shiftKey: true })
    expect(onSubmit).not.toHaveBeenCalled()
    await key('Enter', { ctrlKey: true })
    expect(onSubmit.mock.calls[0][0]).toEqual({
      definitionId: 'survey',
      responseId: 'r1',
      endingId: 'end',
      answers: [
        { questionId: 'name', type: 'short-text', value: 'Sam' },
        { questionId: 'role', type: 'single-choice', value: 'dev' },
        { questionId: 'news', type: 'yes-no', value: true },
        { questionId: 'score', type: 'rating', value: 4 },
        { questionId: 'notes', type: 'long-text', value: 'Hello' },
      ],
    })
    expect(title()).toBe('Thanks, Sam')
    expect(document.activeElement).toBe($('h2'))
  })

  it('continues on a press of a choice, and not on the arrow keys', async () => {
    await show({ defaultCurrentId: 'role', defaultAnswers: { name: 'Sam' } })
    const radios = () => [...container.querySelectorAll<HTMLElement>('[role=radio]')]
    await act(async () => radios()[0].focus())
    await key('ArrowDown')
    expect(radios()[1].getAttribute('aria-checked')).toBe('true')
    expect(title()).toBe('Your role, Sam?')
    await act(async () => radios()[1].click())
    expect(title()).toBe('Score?Optional')
  })

  it('takes no keys with shortcuts off, nor from outside', async () => {
    await show({ defaultCurrentId: 'role', shortcuts: false })
    await key('a')
    expect(title()).toBe('Your role, friend?')
    expect($('kbd')).toBeNull()
    await show({ defaultCurrentId: 'role' })
    await key('a', {}, document.body)
    await key('a', { metaKey: true })
    await key('a', { isComposing: true })
    expect($('[aria-checked=true]')).toBeNull()
  })

  it('keeps the answers when sending fails, and sends the same id again', async () => {
    const sent: string[] = []
    let fail: (reason: Error) => void = () => {}
    const onSubmit = vi.fn((result: { responseId: string }) => {
      sent.push(result.responseId)
      return new Promise<void>((resolve, reject) => {
        fail = reject
        if (sent.length > 1) resolve()
      })
    })
    await show({ onSubmit, defaultCurrentId: 'notes', defaultAnswers: { name: 'Sam', role: 'design' } })
    await press('Submit')
    expect($('[data-slot=actions] [type=submit]').getAttribute('aria-busy')).toBe('true')
    await act(async () => $<HTMLButtonElement>('[type=submit]').click())
    expect(onSubmit).toHaveBeenCalledTimes(1)
    await act(async () => fail(new Error('offline')))
    expect($('[role=alert]').textContent).toContain('still here')
    await press('Try again')
    expect(sent[1]).toBe(sent[0])
    expect(sent[0]).toMatch(/^[0-9a-f]{32}$/)
    expect(title()).toBe('Thanks, Sam')
  })

  it('asks the app to check an answer', async () => {
    const checkAnswer = vi.fn(async (_: string, value: unknown) => (value === 'Sam' ? 'That name is taken.' : null))
    await show({ checkAnswer, defaultCurrentId: 'name' })
    await type('Sam')
    await press('Continue')
    expect($('[role=alert]').textContent).toBe('That name is taken.')
    await type('Ana')
    await press('Continue')
    expect(title()).toBe('Your role, Ana?')
  })

  it('saves the latest draft, waits for it before sending, and only warns when it fails', async () => {
    vi.useFakeTimers()
    const order: string[] = []
    let finish: () => void = () => {}
    const saveProgress = vi.fn(
      () =>
        new Promise<void>((_, reject) => {
          order.push('save')
          finish = () => {
            order.push('saved')
            reject(new Error('no'))
          }
        }),
    )
    const onSubmit = vi.fn(() => {
      order.push('submit')
      throw new Error('again')
    })
    await show({ saveProgress, onSubmit, defaultCurrentId: 'notes', defaultAnswers: { name: 'Sam', role: 'design' } })
    await type('One', 'textarea')
    await type('Two', 'textarea')
    await act(() => vi.advanceTimersByTimeAsync(600))
    expect(saveProgress).toHaveBeenCalledTimes(1)
    expect(saveProgress.mock.calls[0]).toMatchObject([{ currentId: 'notes' }, {}])
    await press('Submit')
    expect(order).toEqual(['save'])
    await act(async () => finish())
    expect(order).toEqual(['save', 'saved', 'submit'])
    expect(container.textContent).toContain('Your progress is not saved yet.')
  })
})

describe('the connections', () => {
  it('loads options, drops stale results, and offers to try again', async () => {
    vi.useFakeTimers()
    const calls: { query: string; signal: AbortSignal; done(options: unknown): void; fail(): void }[] = []
    const loadOptions = vi.fn(
      (_: string, { query, signal }: { query: string; signal: AbortSignal }) =>
        new Promise<never>((resolve, reject) =>
          calls.push({ query, signal, done: resolve as never, fail: () => reject(new Error('x')) }),
        ),
    )
    await show({
      loadOptions,
      defaultCurrentId: 'city',
      definition: { version: 1, id: 'd', questions: [{ id: 'city', type: 'single-choice', title: 'City?', optionsKey: 'cities' }] },
    })
    await act(() => vi.advanceTimersByTimeAsync(1))
    expect(container.textContent).toContain('Loading the choices')
    await type('pa', 'input[type=search]')
    await act(() => vi.advanceTimersByTimeAsync(300))
    expect(calls[0].signal.aborted).toBe(true)
    await act(async () => calls[1].done([{ value: 'par', label: 'Paris' }]))
    await act(async () => calls[0].done([{ value: 'old', label: 'Old' }]))
    expect(container.textContent).toContain('Paris')
    expect(container.textContent).not.toContain('Old')
    await type('zz', 'input[type=search]')
    await act(() => vi.advanceTimersByTimeAsync(300))
    await act(async () => calls[2].fail())
    expect(container.textContent).toContain('could not be loaded')
    await press('Try again')
    await act(() => vi.advanceTimersByTimeAsync(300))
    await act(async () => calls[3].done([]))
    expect(container.textContent).toContain('Nothing found.')
  })

  it('stores what the upload returned, and can try a failed one again', async () => {
    let tries = 0
    const uploadFile = vi.fn(async (file: File) => {
      if (++tries === 1) throw new Error('x')
      return { url: '/f/1', name: file.name }
    })
    const onSubmit = vi.fn()
    await show({
      uploadFile,
      onSubmit,
      defaultCurrentId: 'cv',
      definition: { version: 1, id: 'd', questions: [{ id: 'cv', type: 'file', title: 'CV?', required: true }] },
    })
    const input = $<HTMLInputElement>('input[type=file]')
    Object.defineProperty(input, 'files', { value: [new File(['x'], 'cv.pdf')], configurable: true })
    await act(async () => void input.dispatchEvent(new Event('change', { bubbles: true })))
    await press('Submit')
    expect($('[data-slot=error]').textContent).toBe('The upload failed.')
    await act(async () => $<HTMLButtonElement>('[aria-label*="cv.pdf"]').click())
    await press('Submit')
    expect(onSubmit.mock.calls[0][0].answers).toEqual([
      { questionId: 'cv', type: 'file', value: [{ url: '/f/1', name: 'cv.pdf' }] },
    ])
  })
})

describe('when something goes wrong part way', () => {
  it('goes on with the new answer while a dropped check is still under way', async () => {
    const answered: Array<(message: string | null) => void> = []
    const checkAnswer = vi.fn(() => new Promise<string | null>((done) => answered.push(done)))
    await show({ checkAnswer, defaultCurrentId: 'name' })
    await type('Sam')
    await press('Continue')
    await type('Ada')
    await press('Continue')
    expect(checkAnswer).toHaveBeenCalledTimes(2)
    // The dropped check says something at last: nothing happens.
    await act(async () => answered[0]('That name is taken.'))
    expect(container.querySelector('[role=alert]')).toBeNull()
    await press('Continue')
    expect(checkAnswer).toHaveBeenCalledTimes(2)
    await act(async () => answered[1](null))
    expect(title()).toContain('Your role, Ada?')
  })

  it('saves the draft again after a failed submit', async () => {
    vi.useFakeTimers()
    const saveProgress = vi.fn(async (_draft: QuestionFlowResponse) => {})
    const onSubmit = vi.fn(async () => {
      throw new Error('offline')
    })
    await show({ saveProgress, onSubmit, defaultCurrentId: 'notes', defaultAnswers: { name: 'Sam', role: 'design' } })
    await type('Last words', 'textarea')
    await press('Submit')
    await act(() => vi.advanceTimersByTimeAsync(700))
    expect(saveProgress).toHaveBeenCalledTimes(1)
    expect(saveProgress.mock.calls[0][0]).toMatchObject({ currentId: 'notes' })
    expect(saveProgress.mock.calls[0][0].answers).toContainEqual({ questionId: 'notes', type: 'long-text', value: 'Last words' })
  })

  it('does not keep a file that there is nowhere to send', async () => {
    const warn = vi.spyOn(console, 'warn').mockImplementation(() => {})
    const onAnswersChange = vi.fn()
    const onSubmit = vi.fn()
    await show({
      onAnswersChange,
      onSubmit,
      defaultCurrentId: 'cv',
      definition: { version: 1, id: 'd', questions: [{ id: 'cv', type: 'file', title: 'CV?' }] },
    })
    const input = $<HTMLInputElement>('input[type=file]')
    Object.defineProperty(input, 'files', { value: [new File(['x'], 'cv.pdf')], configurable: true })
    await act(async () => void input.dispatchEvent(new Event('change', { bubbles: true })))
    expect(container.textContent).toContain('The upload failed.')
    expect(onAnswersChange.mock.calls.every(([answers]) => answers.cv.length === 0)).toBe(true)
    expect(warn.mock.calls[0][0]).toContain('uploadFile')
    await press('Submit')
    expect(onSubmit).not.toHaveBeenCalled()
    warn.mockRestore()
  })
})

describe('how a question looks', () => {
  it('one at a time has a large title and rows with the key first and a tick when chosen', async () => {
    await show({ defaultCurrentId: 'role', autoAdvance: false })
    expect($('[data-slot=title]').className).toContain('sm:text-[length:var(--rfr-question-flow-title-font-size,var(--font-size-2xl')
    const row = () => $('[data-question=role] label')
    expect(row().textContent).toBe('ADeveloper')
    expect(row().className).toContain('min-h-11')
    expect(row().querySelector('[data-slot=check]')!.getAttribute('class')).toContain('invisible')
    await act(async () => $('[role=radio]').click())
    expect(row().dataset.state).toBe('checked')
    expect(row().querySelector('[data-slot=check]')!.getAttribute('class')).not.toContain('invisible')
  })

  it('on a page keeps plain radios and boxes, of one size and spacing', async () => {
    await show({
      mode: 'page',
      definition: {
        version: 1,
        id: 'd',
        questions: (['single-choice', 'multiple-choice'] as const).map((type) => ({
          id: type,
          type,
          title: type,
          options: [{ value: 'a', label: 'A thing' }],
        })),
      },
    })
    expect(container.querySelector('[data-slot=check]')).toBeNull()
    expect($('[data-slot=title]').className).not.toContain('sm:text-')
    const [one, many] = [$('[role=radio]').closest('label')!, $('[role=checkbox]').closest('label')!]
    for (const label of [one, many]) {
      expect(label.className).toContain('gap-3')
      expect(label.className).toContain('text-[length:var(--rfr-question-flow-choice-font-size')
    }
    expect(one.className).toContain('[--rfr-radio-font-size:var(--rfr-question-flow-choice-font-size')
    for (const group of [$('[role=radiogroup]'), $('[role=group]')]) expect(group.className).toContain('gap-2')
  })
})

describe('the page', () => {
  it('asks all that apply, with one submit that names every error', async () => {
    const onSubmit = vi.fn()
    await show({ mode: 'page', onSubmit })
    expect(container.querySelectorAll('[data-question]')).toHaveLength(4)
    await press('Submit')
    expect(container.querySelectorAll('[data-slot=error]')).toHaveLength(2)
    expect(document.activeElement).toBe($('input'))
    await type('Sam')
    await act(async () => $('[role=radio]').click())
    expect(container.querySelectorAll('[data-question]')).toHaveLength(5)
    await press('Submit')
    expect(onSubmit).toHaveBeenCalledTimes(1)
  })

  it('draws a custom type and a custom question', async () => {
    await show({
      mode: 'page',
      definition: { version: 1, id: 'd', questions: [{ id: 'c', type: 'colour', title: 'Colour?' }] },
      questionTypes: { colour: ({ control, setValue }) => <button id={control.id} type="button" onClick={() => setValue('red')}>Red</button> },
      renderQuestion: (context, field) => (
        <>
          {field}
          <span>{String(context.value ?? 'none')}</span>
        </>
      ),
    })
    await press('Red')
    expect(container.textContent).toContain('red')
  })
})

describe('full screen', () => {
  const slot = (name: string) => $(`[data-slot=${name}]`)

  it('keeps the progress and the buttons outside what scrolls', async () => {
    const onClose = vi.fn()
    const onSubmit = vi.fn()
    await show({ fullScreen: true, logo: <b>Brand</b>, onClose, onSubmit, slots: { footer: () => <button>Help</button> } })
    expect(slot('logo').textContent).toBe('Brand')
    expect(slot('scroll').textContent).toBe('Hello')
    await press('Start')
    expect(slot('top').querySelector('[role=progressbar]')).not.toBeNull()
    expect(slot('scroll').contains(document.activeElement)).toBe(true)
    expect(slot('bottom').textContent).toContain('Continue')
    // A button of the app's own must not send the form.
    expect(button('Help').closest('form')).toBeNull()
    await type('Sam')
    await key('Enter')
    expect(title()).toContain('Your role, Sam?')
    await act(async () => $('[aria-label=Close]').click())
    expect(onClose).toHaveBeenCalledTimes(1)
    await show({ fullScreen: true, onSubmit, answers: { name: 'Sam', role: 'design' }, currentId: 'notes' })
    await press('Submit')
    expect(slot('scroll').textContent).toBe('Thanks, Sam')
  })

  it('has no top without a logo, a close button or progress, and shows the other states', async () => {
    await show({ fullScreen: true })
    expect(slot('top')).toBeNull()
    await show({ fullScreen: true, loading: true })
    expect(slot('question-flow').getAttribute('aria-busy')).toBe('true')
    expect(slot('scroll').textContent).toBe('Loading the questions')
    await show({ fullScreen: true, loadError: true, onRetryLoad: () => {} })
    expect(slot('scroll').textContent).toContain('Try again')
  })

  it('takes the height that an on-screen keyboard leaves', async () => {
    const viewport = Object.assign(new EventTarget(), { offsetTop: 0, height: 800, scale: 1 })
    vi.stubGlobal('visualViewport', viewport)
    const scrollIntoView = vi.fn()
    Element.prototype.scrollIntoView = scrollIntoView
    try {
      await show({ fullScreen: true, defaultCurrentId: 'name' })
      const flow = slot('question-flow')
      const height = () => flow.style.getPropertyValue('--question-flow-height')
      expect(height()).toBe('800px')
      viewport.height = 450
      viewport.offsetTop = 30
      viewport.dispatchEvent(new Event('resize'))
      expect(height()).toBe('450px')
      expect(flow.style.getPropertyValue('--question-flow-top')).toBe('30px')
      expect(scrollIntoView).not.toHaveBeenCalled()
      $('input').focus()
      viewport.dispatchEvent(new Event('resize'))
      expect(scrollIntoView).toHaveBeenCalledTimes(1)
      // Zooming in is not a keyboard.
      viewport.scale = 2
      viewport.height = 225
      viewport.dispatchEvent(new Event('resize'))
      expect(height()).toBe('450px')
      await show({ fullScreen: false, defaultCurrentId: 'name' })
      expect(height()).toBe('')
    } finally {
      vi.unstubAllGlobals()
      delete (Element.prototype as Partial<Element>).scrollIntoView
    }
  })
})
