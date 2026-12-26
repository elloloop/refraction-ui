import { JSDOM } from 'jsdom'
import { describe, expect, it } from 'vitest'
import { experimental_AstroContainer as AstroContainer } from 'astro/container'
import CommandInput from '../dist/astro-command-input/CommandInput.astro'
import InlineEditor from '../dist/astro-inline-editor/InlineEditor.astro'
import Input from '../dist/astro-input/Input.astro'
import PasswordInput from '../dist/astro-password-input/PasswordInput.astro'
import SearchBar from '../dist/astro-search-bar/SearchBar.astro'

/** The fields that are typed into, rendered from the meta's dist, as consumers get them. */
async function render(component: unknown, props: Record<string, unknown> = {}, slots: Record<string, string> = {}) {
  const container = await AstroContainer.create()
  const html = await container.renderToString(component as Parameters<AstroContainer['renderToString']>[0], { props, slots })
  const { body } = new JSDOM(html).window.document
  return {
    body,
    part: (selector: string) => {
      const found = body.querySelector(selector)
      if (!found) throw new Error(`No ${selector} in ${html}`)
      return found
    },
  }
}

describe('astro-input', () => {
  it('has an icon at its end, and the check of a valid value before it', async () => {
    const { body, part } = await render(Input, { validationState: 'valid' }, { trailingIcon: '<i id="calendar"></i>' })
    const input = part('input')
    expect([...input.parentElement!.children].map((child) => child.getAttribute('data-slot') ?? child.localName)).toEqual([
      'input',
      'input-valid-icon',
      'input-trailing-icon',
    ])
    expect(body.querySelector('[data-slot="input-trailing-icon"] #calendar')).not.toBeNull()
    // Room for both.
    expect(input.className).toContain('pr-[calc(var(--rfr-input-padding-x,0.75rem)+3rem)]')
  })

  it('is one element without an icon', async () => {
    const { body } = await render(Input)
    expect([...body.children].map((child) => child.localName)).toEqual(['input'])
  })
})

describe('astro-password-input', () => {
  it('has an icon before the text', async () => {
    const { part } = await render(PasswordInput, {}, { leadingIcon: '<i id="lock"></i>' })
    expect(part('[data-slot="input-leading-icon"] #lock')).toBeTruthy()
    expect((await render(PasswordInput)).body.querySelector('[data-slot="input-leading-icon"]')).toBeNull()
  })

  it('is not read by a spelling checker or changed by a keyboard', async () => {
    const field = (await render(PasswordInput)).part('input')
    expect(field.getAttribute('spellcheck')).toBe('false')
    expect(field.getAttribute('autocorrect')).toBe('off')
    expect(field.getAttribute('autocapitalize')).toBe('none')
  })

  it('turns the eye off with the field', async () => {
    expect((await render(PasswordInput, { disabled: true })).part('button').hasAttribute('disabled')).toBe(true)
    expect((await render(PasswordInput)).part('button').hasAttribute('disabled')).toBe(false)
  })
})

describe('astro-search-bar', () => {
  it('has the sizes of an input', async () => {
    const { part } = await render(SearchBar, { size: 'sm' })
    expect(part('[data-rfr-search-bar]').className).toContain('h-[var(--rfr-search-bar-height-sm,')
  })

  it('says its words in another language', async () => {
    const { part } = await render(SearchBar, { value: 'a', clearLabel: 'Leeren', loadingLabel: 'Wird geladen' })
    expect(part('[data-rfr-search-clear]').getAttribute('aria-label')).toBe('Leeren')
    expect(part('[data-rfr-search-spinner]').getAttribute('aria-label')).toBe('Wird geladen')
  })

  it('cannot be emptied while it can only be read', async () => {
    const { part } = await render(SearchBar, { value: 'a', readonly: true })
    expect(part('[data-rfr-search-bar]').hasAttribute('data-readonly')).toBe(true)
    expect(part('[data-rfr-search-clear]').hasAttribute('hidden')).toBe(true)
    const editable = await render(SearchBar, { value: 'a' })
    expect(editable.part('[data-rfr-search-clear]').hasAttribute('hidden')).toBe(false)
  })
})

describe('astro-inline-editor', () => {
  it('says what a press on an empty text does, or what it is told to', async () => {
    const { part } = await render(InlineEditor, { value: '' })
    expect(part('[data-rfr-inline-editor-display]').getAttribute('data-placeholder')).toBe('Click to edit...')
    expect(part('[data-rfr-inline-editor-view]').hasAttribute('aria-describedby')).toBe(false)

    const own = await render(InlineEditor, { value: '', placeholder: 'Add notes' })
    const text = own.part('[data-rfr-inline-editor-display]')
    expect(text.getAttribute('data-placeholder')).toBe('Add notes')
    expect(own.part('[data-rfr-inline-editor-view]').getAttribute('aria-describedby')).toBe(text.id)
  })

  it('speaks another language, and English where it is told nothing', async () => {
    const labels = { edit: 'Bearbeiten', bold: 'fett', save: 'Sichern' }
    const { part } = await render(InlineEditor, { value: 'Hallo', labels })
    expect(part('[data-rfr-inline-editor-view]').getAttribute('aria-label')).toBe('Bearbeiten')
    expect(part('[role="toolbar"] button').getAttribute('aria-label')).toBe('fett')
    expect(part('[role="toolbar"] button').getAttribute('title')).toBe('Fett')
    expect(part('[data-rfr-inline-editor-save]').textContent?.trim()).toBe('Sichern')
    expect(part('[data-rfr-inline-editor-cancel]').textContent?.trim()).toBe('Cancel')
  })
})

describe('astro-command-input', () => {
  it('tells a screen reader its placeholder, and that it takes several lines', async () => {
    const field = (await render(CommandInput, { placeholder: 'Write a comment' })).part('[role="textbox"]')
    expect(field.getAttribute('contenteditable')).toBe('plaintext-only')
    expect(field.getAttribute('aria-multiline')).toBe('true')
    expect(field.getAttribute('aria-placeholder')).toBe('Write a comment')
    expect(field.hasAttribute('aria-disabled')).toBe(false)
  })

  it('cannot be typed in while disabled', async () => {
    const field = (await render(CommandInput, { disabled: true })).part('[role="textbox"]')
    expect(field.getAttribute('aria-disabled')).toBe('true')
    expect(field.hasAttribute('contenteditable')).toBe(false)
  })
})
