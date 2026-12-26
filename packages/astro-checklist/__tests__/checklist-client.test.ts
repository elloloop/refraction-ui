// @vitest-environment jsdom
import { describe, it, expect, beforeEach } from 'vitest'
import { checklistBoxVariants, checklistItemVariants, checklistLabelVariants } from '@refraction-ui/checklist'
import { initChecklists, tickIcon } from '../src/checklist-client.js'

const item = (id: string, checked: boolean) => `
  <li role="presentation">
    <button type="button" role="checkbox" data-rfr-checklist-item="${id}" aria-checked="${checked}">
      <span data-rfr-checklist-box>${checked ? tickIcon : ''}</span>
      <span><span data-rfr-checklist-label>${id}</span></span>
    </button>
  </li>`

/** A checklist as the server sends it. */
const checklist = (items: string) =>
  `<div data-rfr-checklist><ul>${items}</ul><p data-rfr-checklist-progress>1/2 completed</p></div>`

const find = (selector: string) => document.querySelector<HTMLElement>(selector)!
const button = (id: string) => find(`[data-rfr-checklist-item="${id}"]`)

describe('initChecklists', () => {
  beforeEach(() => {
    document.body.innerHTML = checklist(item('agenda', true) + item('invite', false))
  })

  it('ticks an item and clears it again', () => {
    initChecklists()
    button('invite').click()
    expect(button('invite').getAttribute('aria-checked')).toBe('true')
    expect(button('invite').dataset.state).toBe('checked')
    expect(button('invite').className).toBe(checklistItemVariants({ checked: 'true' }))
    expect(button('invite').querySelector('[data-rfr-checklist-box]')!.className).toBe(checklistBoxVariants({ checked: 'true' }))
    expect(button('invite').querySelector('[data-rfr-checklist-label]')!.className).toBe(checklistLabelVariants({ checked: 'true' }))
    expect(button('invite').querySelectorAll('svg')).toHaveLength(1)

    button('invite').click()
    expect(button('invite').getAttribute('aria-checked')).toBe('false')
    expect(button('invite').querySelector('svg')).toBeNull()
    expect(button('agenda').getAttribute('aria-checked')).toBe('true')
  })

  it('counts what is done and tells of each change', () => {
    const heard: unknown[] = []
    document.body.addEventListener('rfr-checklist-change', (event) => heard.push((event as CustomEvent).detail))
    initChecklists()
    button('invite').click()
    expect(find('[data-rfr-checklist-progress]').textContent).toBe('2/2 completed')
    button('agenda').click()
    expect(find('[data-rfr-checklist-progress]').textContent).toBe('1/2 completed')
    expect(heard).toEqual([
      { id: 'invite', checked: true, completed: 2, total: 2 },
      { id: 'agenda', checked: false, completed: 1, total: 2 },
    ])
  })

  it('ticks once per press however often the page is started', () => {
    initChecklists()
    initChecklists()
    button('invite').click()
    expect(button('invite').getAttribute('aria-checked')).toBe('true')
  })
})
