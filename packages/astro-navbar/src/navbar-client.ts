import { navbarLinksCompactVariants, navbarLinksOpenClass } from '@refraction-ui/navbar'

interface OnPage {
  arrange: () => void
  pressed: (target: Node) => void
}

const navbars = new WeakMap<Element, OnPage>()

const eachNavbar = (act: (navbar: OnPage) => void) =>
  document.querySelectorAll('[data-rfr-navbar]').forEach((root) => {
    const navbar = navbars.get(root)
    if (navbar) act(navbar)
  })

let wide: MediaQueryList | undefined

/**
 * The window and the document outlive the navbars that a view transition
 * replaces, so they are listened to once, for whichever are on the page.
 */
function watchPage(): MediaQueryList {
  if (wide) return wide
  wide = window.matchMedia('(min-width: 768px)')
  wide.addEventListener('change', () => eachNavbar((navbar) => navbar.arrange()))
  document.addEventListener('pointerdown', (event) =>
    eachNavbar((navbar) => navbar.pressed(event.target as Node)),
  )
  return wide
}

export function initNavbars() {
  const wide = watchPage()
  document.querySelectorAll<HTMLElement>('[data-rfr-navbar]').forEach((root) => {
    const button = root.querySelector<HTMLElement>('[data-rfr-navbar-menu]')
    const links = button?.nextElementSibling
    if (!button || !links || root.hasAttribute('data-rfr-navbar-init')) return
    root.setAttribute('data-rfr-navbar-init', '')

    const isOpen = () => button.getAttribute('aria-expanded') === 'true'
    const setOpen = (open: boolean) => {
      button.setAttribute('aria-expanded', String(open))
      button.querySelectorAll('[data-rfr-navbar-icon]').forEach((icon) =>
        icon.toggleAttribute('hidden', (icon.getAttribute('data-rfr-navbar-icon') === 'open') !== open),
      )
      if (root.getAttribute('data-rfr-navbar') === 'compact') {
        links.className = navbarLinksCompactVariants({ open: open ? 'true' : 'false' })
      } else {
        for (const name of navbarLinksOpenClass.split(' ')) links.classList.toggle(name, open)
      }
    }

    // A phone draws the actions before the button, and the Tab key has to take
    // them in that order. A wide window has the links in the bar, and no menu.
    const actions = root.querySelector('[data-rfr-navbar-actions]')
    const arrange = () => {
      const phone = root.getAttribute('data-rfr-navbar') === 'compact' || !wide.matches
      if (!phone && isOpen()) setOpen(false)
      if (!actions) return
      if (phone) button.before(actions)
      else links.after(actions)
    }
    arrange()

    button.addEventListener('click', () => setOpen(!isOpen()))
    // A router stays on the page, so a chosen link has to close the menu.
    links.addEventListener('click', (event) => {
      if (isOpen() && (event.target as Element).closest('a')) setOpen(false)
    })
    button.parentElement!.addEventListener('keydown', (event) => {
      if (event.key !== 'Escape' || !isOpen()) return
      event.preventDefault()
      setOpen(false)
      button.focus()
    })
    navbars.set(root, {
      arrange,
      pressed: (target) => {
        if (isOpen() && !button.parentElement!.contains(target)) setOpen(false)
      },
    })
  })
}
