import { checklistBoxVariants, checklistItemVariants, checklistLabelVariants } from '@refraction-ui/checklist'

const INITIALIZED = 'data-rfr-checklist-init'

/** What a ticked box holds. */
export const tickIcon =
  '<svg viewBox="0 0 12 12" fill="none" class="h-full w-full" aria-hidden="true"><path d="M10 3 4.5 8.5 2 6" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"></path></svg>'

const isChecked = (item: Element) => item.getAttribute('aria-checked') === 'true'

function draw(item: HTMLElement, checked: boolean): void {
  const look = { checked: checked ? 'true' : 'false' } as const
  item.setAttribute('aria-checked', look.checked)
  item.setAttribute('data-state', checked ? 'checked' : 'unchecked')
  item.className = checklistItemVariants(look)
  const label = item.querySelector('[data-rfr-checklist-label]')
  if (label) label.className = checklistLabelVariants(look)
  const box = item.querySelector('[data-rfr-checklist-box]')
  if (!box) return
  box.className = checklistBoxVariants(look)
  box.innerHTML = checked ? tickIcon : ''
}

/**
 * Makes every checklist on the page tick its items. Each change is told with an
 * `rfr-checklist-change` event, whose detail has the `id` of the item, whether
 * it is `checked`, and how many are `completed` of the `total`.
 */
export function initChecklists(): void {
  document.querySelectorAll<HTMLElement>('[data-rfr-checklist]').forEach((checklist) => {
    if (checklist.hasAttribute(INITIALIZED)) return
    checklist.setAttribute(INITIALIZED, '')

    checklist.addEventListener('click', (event) => {
      if (event.defaultPrevented) return
      const item = (event.target as Element).closest<HTMLElement>('[data-rfr-checklist-item]')
      if (!item) return
      const checked = !isChecked(item)
      draw(item, checked)

      const items = Array.from(checklist.querySelectorAll('[data-rfr-checklist-item]'))
      const completed = items.filter(isChecked).length
      const total = items.length
      const progress = checklist.querySelector('[data-rfr-checklist-progress]')
      if (progress) progress.textContent = `${completed}/${total} completed`
      checklist.dispatchEvent(
        new CustomEvent('rfr-checklist-change', {
          bubbles: true,
          detail: { id: item.getAttribute('data-rfr-checklist-item'), checked, completed, total },
        }),
      )
    })
  })
}
