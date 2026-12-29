// @vitest-environment jsdom
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { FeedbackDialog, FeedbackButton, type FeedbackDialogProps } from '../src/FeedbackDialog.js'
import { feedbackDialogOverlayStyles } from '../src/index.js'

;(globalThis as Record<string, unknown>).IS_REACT_ACT_ENVIRONMENT = true

let host: HTMLElement
let root: Root

beforeEach(() => {
  host = document.body.appendChild(document.createElement('div'))
  root = createRoot(host)
})

afterEach(() => {
  act(() => root.unmount())
  host.remove()
})

const render = (props: FeedbackDialogProps) =>
  act(() => root.render(<FeedbackDialog {...props}><FeedbackButton /></FeedbackDialog>))

const dialog = () => host.querySelector<HTMLElement>('[role="dialog"]')
const button = (text: string) =>
  [...host.querySelectorAll('button')].find((each) => each.textContent === text) as HTMLButtonElement

const press = (element: Element, init: KeyboardEventInit) =>
  act(() => {
    element.dispatchEvent(new KeyboardEvent('keydown', { bubbles: true, ...init }))
  })

async function send(comment: string, submit = 'Submit') {
  const field = host.querySelector('textarea')!
  act(() => {
    Object.getOwnPropertyDescriptor(HTMLTextAreaElement.prototype, 'value')!.set!.call(field, comment)
    field.dispatchEvent(new Event('input', { bubbles: true }))
  })
  await act(async () => button(submit).click())
}

describe('FeedbackDialog in a page', () => {
  it('leaves on Escape, and keeps what was written', () => {
    const onOpenChange = vi.fn()
    render({ defaultOpen: true, onOpenChange })
    const field = host.querySelector('textarea')!
    press(field, { key: 'a' })
    press(field, { key: 'Escape', isComposing: true })
    expect(dialog()).not.toBeNull()
    press(field, { key: 'Escape' })
    expect(dialog()).toBeNull()
    expect(onOpenChange).toHaveBeenCalledExactlyOnceWith(false)
  })

  it('leaves without a keyboard, and keeps what was written', () => {
    const onSubmit = vi.fn()
    render({ onSubmit })
    act(() => button('Feedback').click())
    const write = host.querySelector('textarea')!
    act(() => {
      Object.getOwnPropertyDescriptor(HTMLTextAreaElement.prototype, 'value')!.set!.call(write, 'Search is')
      write.dispatchEvent(new Event('input', { bubbles: true }))
    })
    act(() => button('Cancel').click())
    expect(dialog()).toBeNull()
    expect(document.activeElement).toBe(button('Feedback'))
    act(() => button('Feedback').click())
    expect(host.querySelector('textarea')!.value).toBe('Search is')
    expect(onSubmit).not.toHaveBeenCalled()
  })

  it('leaves on a press beside it, and keeps what was written', async () => {
    render({ onSubmit: () => Promise.reject(new Error('offline')) })
    act(() => button('Feedback').click())
    await send('Search is slow')
    const shade = () => dialog()!.previousElementSibling as HTMLElement
    expect(shade().className).toBe(feedbackDialogOverlayStyles)
    expect(shade().getAttribute('aria-hidden')).toBe('true')
    act(() => shade().click())
    expect(dialog()).toBeNull()
    act(() => button('Feedback').click())
    expect(host.querySelector('textarea')!.value).toBe('Search is slow')
  })

  it('holds the page still while it is there', async () => {
    render({ onSubmit: () => undefined })
    act(() => button('Feedback').click())
    expect(document.documentElement.style.overflow || document.body.style.overflow).toBe('hidden')
    const panel = dialog()
    await send('Search is slow')
    // One panel in both views, so the focus and the page stay held.
    expect(dialog()).toBe(panel)
    act(() => (dialog()!.previousElementSibling as HTMLElement).click())
    expect(dialog()).toBeNull()
    expect(document.documentElement.style.overflow || document.body.style.overflow).toBe('')
  })

  it('leaves the page as it is where it stands in it', () => {
    render({ defaultOpen: true, withOverlay: false })
    expect(host.querySelector('[aria-hidden="true"]:not(input)')).toBeNull()
    expect(document.documentElement.style.overflow || document.body.style.overflow).toBe('')
    expect(dialog()).not.toBeNull()
  })

  it('says more under its title where there is more to say', () => {
    render({ defaultOpen: true, labels: { description: 'What works, and what gets in the way?' } })
    const description = document.getElementById(dialog()!.getAttribute('aria-describedby')!)!
    expect(description.textContent).toBe('What works, and what gets in the way?')
    act(() => root.render(<FeedbackDialog open key="plain" />))
    expect(dialog()!.hasAttribute('aria-describedby')).toBe(false)
  })

  it('thanks the reader under the name of the dialog, then starts afresh', async () => {
    const onSubmit = vi.fn()
    render({ defaultOpen: true, onSubmit })
    await send('Search is slow')
    expect(onSubmit).toHaveBeenCalledWith({ comment: 'Search is slow', type: 'general' })

    const thanks = host.querySelector('[data-testid="success-message"]')!
    expect(thanks.closest('[role="status"]')).not.toBeNull()
    expect(dialog()!.getAttribute('aria-labelledby')).toBe(thanks.id)

    act(() => button('Close').click())
    expect(dialog()).toBeNull()
    act(() => button('Feedback').click())
    expect(host.querySelector('textarea')!.value).toBe('')
  })

  it('sends what was written without the room around it', async () => {
    const onSubmit = vi.fn()
    render({ defaultOpen: true, onSubmit })
    await send('  Search is slow \n')
    expect(onSubmit).toHaveBeenCalledWith({ comment: 'Search is slow', type: 'general' })
  })

  it('leaves on Escape once the feedback is sent', async () => {
    render({ defaultOpen: true })
    await send('Thanks')
    press(button('Close'), { key: 'Escape' })
    expect(dialog()).toBeNull()
  })

  it('names only elements that exist', () => {
    render({ defaultOpen: true })
    expect(document.getElementById(dialog()!.getAttribute('aria-labelledby')!)!.textContent).toBe('Send Feedback')
    expect(dialog()!.hasAttribute('aria-describedby')).toBe(false)
  })
})

describe('when the feedback cannot be sent', () => {
  const alert = () => host.querySelector('[role="alert"]')

  it('says so, and keeps what was written until it is sent', async () => {
    const onSubmit = vi.fn().mockRejectedValueOnce(new Error('offline'))
    render({ defaultOpen: true, onSubmit })
    expect(alert()).toBeNull()
    await send('Search is slow')
    expect(alert()!.textContent).toBe('Your feedback could not be sent. Please try again.')
    expect(host.querySelector('textarea')!.value).toBe('Search is slow')

    await act(async () => button('Submit').click())
    expect(onSubmit).toHaveBeenLastCalledWith({ comment: 'Search is slow', type: 'general' })
    expect(alert()).toBeNull()
    expect(host.querySelector('[data-testid="success-message"]')).not.toBeNull()
  })

  it('says so when `onSubmit` throws, and no longer once the reader has left', async () => {
    render({ defaultOpen: true, onSubmit: () => { throw new Error('offline') } })
    await send('Search is slow')
    expect(alert()).not.toBeNull()
    act(() => button('Cancel').click())
    act(() => button('Feedback').click())
    expect(alert()).toBeNull()
    expect(host.querySelector('textarea')!.value).toBe('Search is slow')
  })
})

describe('the words of FeedbackDialog', () => {
  it('are those of the caller, and English where one is left out', async () => {
    let settle = () => {}
    const onSubmit = vi.fn(() => new Promise<void>((resolve) => { settle = resolve }))
    onSubmit.mockRejectedValueOnce(new Error('offline'))
    render({
      defaultOpen: true,
      onSubmit,
      labels: {
        title: 'Écrivez-nous',
        comment: 'Votre avis',
        commentPlaceholder: 'Votre avis…',
        email: 'E-mail',
        cancel: 'Annuler',
        submit: 'Envoyer',
        submitting: 'Envoi…',
        error: 'Votre avis n’est pas parti.',
        success: 'Merci !',
        close: 'Fermer',
      },
    })
    const name = () => host.ownerDocument.getElementById(dialog()!.getAttribute('aria-labelledby')!)!.textContent
    expect(name()).toBe('Écrivez-nous')
    const field = host.querySelector('textarea')!
    expect([field.getAttribute('aria-label'), field.placeholder]).toEqual(['Votre avis', 'Votre avis…'])
    const email = host.querySelector<HTMLInputElement>('input[type="email"]')!
    expect([email.getAttribute('aria-label'), email.placeholder]).toEqual(['E-mail', 'Email (optional)'])
    expect(button('Annuler')).toBeDefined()

    await send('Search is slow', 'Envoyer')
    expect(host.querySelector('[role="alert"]')!.textContent).toBe('Votre avis n’est pas parti.')
    await act(async () => button('Envoyer').click())
    expect(button('Envoi…').disabled).toBe(true)
    await act(async () => settle())
    expect(name()).toBe('Merci !')
    expect(button('Fermer')).toBeDefined()
  })
})

describe('the focus of FeedbackDialog', () => {
  const tab = (shiftKey = false) => press(document.activeElement!, { key: 'Tab', shiftKey, cancelable: true })

  it('goes to the comment, stays inside and comes back to the button', () => {
    render({})
    const trigger = button('Feedback')
    act(() => trigger.click())
    const field = host.querySelector('textarea')!
    expect(document.activeElement).toBe(field)
    // Submit is disabled until something is written, so Cancel is last.
    tab(true)
    expect(document.activeElement).toBe(button('Cancel'))
    tab()
    expect(document.activeElement).toBe(field)
    act(() => trigger.focus())
    expect(document.activeElement).toBe(field)
    press(field, { key: 'Escape' })
    expect(document.activeElement).toBe(trigger)
  })

  it('moves along to the thanks and back to the button', async () => {
    render({ defaultOpen: true })
    expect(document.activeElement).toBe(host.querySelector('textarea'))
    await send('Search is slow')
    expect(document.activeElement).toBe(button('Close'))
    act(() => button('Close').click())
    expect(document.activeElement).toBe(button('Feedback'))
  })

  it('stays while the feedback is sent, and when that fails', async () => {
    let fail = () => {}
    render({ defaultOpen: true, onSubmit: () => new Promise((_, reject) => { fail = () => reject(new Error('offline')) }) })
    await send('Search is slow')
    expect(document.activeElement).toBe(dialog())
    await act(async () => fail())
    expect(document.activeElement).toBe(button('Submit'))
  })
})

describe('FeedbackButton', () => {
  it('is named by the text of the caller', () => {
    act(() => root.render(<FeedbackButton>Tell us</FeedbackButton>))
    expect(button('Tell us').hasAttribute('aria-label')).toBe(false)
    act(() => root.render(<FeedbackButton aria-label="Write to the team">Tell us</FeedbackButton>))
    expect(button('Tell us').getAttribute('aria-label')).toBe('Write to the team')
    act(() => root.render(<FeedbackButton />))
    expect(button('Feedback').getAttribute('aria-label')).toBe('Send feedback')
  })

  it('keeps its own look next to a class of the consumer', () => {
    act(() => root.render(<FeedbackButton className="my-trigger" />))
    expect(button('Feedback').className).toContain('var(--rfr-button-bg,')
    expect(button('Feedback').className).toContain('my-trigger')
  })
})
