import { getNextTabIndex } from '@refraction-ui/tabs'

const TABS = '[data-rfr-tabs]'
const INITIALIZED = 'data-rfr-tabs-init'

/**
 * Makes every group of tabs on the page work. A group sends a `change` event,
 * whose `detail.value` is the tab that was chosen.
 */
export function initTabs(): void {
  document.querySelectorAll<HTMLElement>(TABS).forEach((root) => {
    if (root.hasAttribute(INITIALIZED)) return
    root.setAttribute(INITIALIZED, '')

    // Not those of other tabs inside a panel.
    const own = <T extends HTMLElement>(selector: string) =>
      Array.from(root.querySelectorAll<T>(selector)).filter((part) => part.closest(TABS) === root)
    const tabs = () => own<HTMLButtonElement>('[data-rfr-tab-value]')
    const enabled = () => tabs().filter((tab) => !tab.disabled)

    // The Tab key stops at one tab: the chosen one, or the first if none is.
    const setStop = () => {
      const stop = enabled().find((tab) => tab.getAttribute('aria-selected') === 'true') ?? enabled()[0]
      tabs().forEach((tab) => (tab.tabIndex = tab === stop ? 0 : -1))
    }
    setStop()

    const select = (value: string) => {
      if (root.getAttribute('data-rfr-tabs-value') === value) return
      root.setAttribute('data-rfr-tabs-value', value)
      for (const tab of tabs()) {
        const selected = tab.getAttribute('data-rfr-tab-value') === value
        tab.setAttribute('aria-selected', String(selected))
        tab.setAttribute('data-state', selected ? 'active' : 'inactive')
      }
      setStop()
      for (const panel of own('[data-rfr-tab-panel]')) {
        const selected = panel.getAttribute('data-rfr-tab-panel') === value
        panel.setAttribute('data-state', selected ? 'active' : 'inactive')
        panel.hidden = !selected
      }
      root.dispatchEvent(new CustomEvent('change', { detail: { value } }))
    }

    const tabOf = (event: Event) => {
      const tab = (event.target as HTMLElement).closest<HTMLButtonElement>('[data-rfr-tab-value]')
      return tab?.closest(TABS) === root ? tab : null
    }

    root.addEventListener('click', (event) => {
      const tab = tabOf(event)
      if (tab && !tab.disabled && !event.defaultPrevented) select(tab.getAttribute('data-rfr-tab-value') ?? '')
    })

    root.addEventListener('keydown', (event) => {
      const tab = tabOf(event)
      const all = enabled()
      const current = tab ? all.indexOf(tab) : -1
      if (current === -1 || event.defaultPrevented) return
      const orientation = root.getAttribute('data-orientation') === 'vertical' ? 'vertical' : 'horizontal'
      const next = getNextTabIndex(current, event.key, all.length, orientation)
      if (next === null) return
      event.preventDefault()
      all[next].focus()
      all[next].click()
    })
  })
}
