import { createFocusTrap, getFocusableElements, keepInVisibleArea, lockScroll } from '@refraction-ui/shared'

interface PanelOptions {
  /** Where the focus goes when it opens, in place of the first control in the panel. */
  initialFocus?: (content: HTMLElement) => HTMLElement
  /** Runs once for each panel, with what closes it. */
  onPanel?: (content: HTMLElement, close: () => void) => void
}

export const initDialogs = () => initPanels('dialog')

/** Brings the panels over the page to life whose hooks call them `name`: the dialogs, and the sheets. */
export function initPanels(name: string, { initialFocus, onPanel }: PanelOptions = {}) {
  const ROOT = `[data-rfr-${name}]`
  document.querySelectorAll<HTMLElement>(ROOT).forEach((root) => {
    if (root.hasAttribute(`data-rfr-${name}-init`)) return
    root.setAttribute(`data-rfr-${name}-init`, '')

    // A dialog may hold another one: each looks after its own parts.
    const parts = (part: string) =>
      Array.from(root.querySelectorAll<HTMLElement>(`[data-rfr-${name}-${part}]`)).filter((el) => el.closest(ROOT) === root)
    const triggers = parts('trigger')
    const [overlay] = parts('overlay')
    const [content] = parts('content')
    if (!content) return

    const isModal = content.getAttribute('aria-modal') !== 'false'
    const focusFirst = initialFocus && (() => initialFocus(content))
    const trap = isModal ? createFocusTrap({ container: content, initialFocus: focusFirst }) : undefined
    // Beside the trigger, a transform or a blur of what is around it would keep
    // the shade from covering the window. So the open parts stand in <body>.
    const moved = (overlay?.contains(content) ? [overlay] : [overlay, content])
      .filter((el) => el !== undefined)
      .map((el) => ({ el, home: el.parentElement! }))
    const close = () => setOpen(false)
    let isOpen = false
    let focusBefore: Element | null = null
    let release = () => {}

    function show() {
      isOpen = true
      focusBefore = document.activeElement
      for (const { el } of moved) document.body.append(el)
      for (const el of [overlay, content]) el?.removeAttribute('hidden')
      const unlock = isModal ? lockScroll() : undefined
      // An on-screen keyboard would cover the lower part of a panel in the middle of the window.
      const letGo = keepInVisibleArea(content)
      release = () => {
        letGo()
        unlock?.()
      }
      // The next page of a view transition gets its focus and its body back.
      document.addEventListener('astro:before-swap', close)
      if (trap) trap.activate()
      else (focusFirst?.() ?? (getFocusableElements(content)[0] as HTMLElement | undefined) ?? content).focus()
    }

    function hide() {
      isOpen = false
      document.removeEventListener('astro:before-swap', close)
      for (const el of [overlay, content]) el?.setAttribute('hidden', '')
      for (const { el, home } of moved) home.append(el)
      release()
      trap?.deactivate()
      if (!trap && focusBefore instanceof HTMLElement) focusBefore.focus()
    }

    function setOpen(open: boolean) {
      if (open === isOpen) return
      if (open) show()
      else hide()
      for (const el of [root, overlay, content]) el?.setAttribute('data-state', open ? 'open' : 'closed')
      for (const trigger of triggers) trigger.setAttribute('aria-expanded', String(open))
      root.dispatchEvent(new CustomEvent(`rfr-${name}-change`, { detail: { open }, bubbles: true }))
    }

    for (const trigger of triggers)
      trigger.addEventListener('click', () => {
        // The focus comes back to here, and Safari gives a pressed button none.
        trigger.focus()
        setOpen(!isOpen)
      })
    for (const button of parts('close')) button.addEventListener('click', close)
    overlay?.addEventListener('click', (event) => {
      if (event.target === overlay && root.dataset.closeOnPressOutside !== 'false') close()
    })
    content.addEventListener('keydown', (event) => {
      // One press closes one thing: not also the dialog around a menu or another dialog.
      if (event.key !== 'Escape' || event.defaultPrevented) return
      event.stopPropagation()
      if (root.dataset.closeOnEscape === 'false') return
      event.preventDefault()
      close()
    })
    onPanel?.(content, close)

    if (root.dataset.state === 'open') show()
  })
}
