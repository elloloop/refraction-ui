import * as React from 'react'
import {
  createAppShell,
  resolveBreakpoint,
  appShellStyles,
  appShellMobileNavInsetStyles,
  appShellSidebarVariants,
  appShellMainStyles,
  appShellHeaderStyles,
  appShellSidebarToggleStyles,
  appShellContentInnerStyles,
  appShellContentScrollStyles,
  appShellContentStyles,
  appShellMobileNavStyles,
  appShellOverlayStyles,
  getMaxWidthClass,
  type AppShellConfig,
  type AppShellState,
  type AppShellAPI,
} from '@refraction-ui/app-shell'
import { cn, devWarn } from '@refraction-ui/shared'

// ---------------------------------------------------------------------------
// Context
// ---------------------------------------------------------------------------

interface AppShellContextValue {
  api: AppShellAPI
  state: AppShellState
}

const AppShellContext = React.createContext<AppShellContextValue | null>(null)

/** Whether the shell holds a sidebar, which the header's button needs, and how one tells of itself. */
const SidebarContext = React.createContext<{ present: boolean; add: () => () => void }>({
  present: false,
  add: () => () => {},
})

export function useAppShell(): AppShellContextValue {
  const ctx = React.useContext(AppShellContext)
  if (!ctx) {
    devWarn(
      'react-app-shell/use-app-shell-outside-provider',
      'useAppShell() was called outside of <AppShell>. Wrap the consuming component tree in <AppShell>.',
    )
    throw new Error('useAppShell must be used within <AppShell>')
  }
  return ctx
}

// ---------------------------------------------------------------------------
// AppShell (root provider)
// ---------------------------------------------------------------------------

export interface AppShellProps {
  config?: AppShellConfig
  children?: React.ReactNode
  className?: string
}

const AppShellRoot = React.forwardRef<HTMLDivElement, AppShellProps>(
  function AppShell({ config, children, className }, ref) {
  // Create the headless API once
  const idPrefix = `rfr-shell-${React.useId()}`
  const apiRef = React.useRef<AppShellAPI | null>(null)
  if (apiRef.current === null) {
    apiRef.current = createAppShell({ idPrefix, ...config })
  }
  const api = apiRef.current
  const shellRef = React.useRef<HTMLDivElement>(null)
  React.useImperativeHandle(ref, () => shellRef.current!)

  // Track state reactively via subscribe
  const [state, setState] = React.useState<AppShellState>(() => api.state)

  React.useEffect(() => {
    // Sync initial state
    setState(api.state)
    return api.subscribe((s) => setState(s))
  }, [api])

  // Listen to matchMedia for responsive breakpoints
  React.useEffect(() => {
    if (typeof window === 'undefined') return

    const { mobileBreakpoint, tabletBreakpoint } = api.config

    const mobileQuery = window.matchMedia(`(max-width: ${mobileBreakpoint - 1}px)`)
    const tabletQuery = window.matchMedia(
      `(min-width: ${mobileBreakpoint}px) and (max-width: ${tabletBreakpoint - 1}px)`,
    )

    function update() {
      const width = window.innerWidth
      const bp = resolveBreakpoint(width, mobileBreakpoint, tabletBreakpoint)
      api.setBreakpoint(bp)
    }

    // Set initial breakpoint
    update()

    mobileQuery.addEventListener('change', update)
    tabletQuery.addEventListener('change', update)

    return () => {
      mobileQuery.removeEventListener('change', update)
      tabletQuery.removeEventListener('change', update)
    }
  }, [api])

  const drawerOpen = state.isMobile && state.sidebarOpen

  // Escape closes the drawer, and the focus goes back to where it was opened.
  React.useEffect(() => {
    if (!drawerOpen) return
    const shell = shellRef.current!
    const opener = document.activeElement as HTMLElement | null

    function onKeyDown(event: KeyboardEvent) {
      if (event.key !== 'Escape' || event.defaultPrevented || event.isComposing) return
      // A dialog over the shell closes by itself.
      if (event.target !== document.body && !shell.contains(event.target as Node)) return
      api.closeSidebar()
    }
    document.addEventListener('keydown', onKeyDown)

    return () => {
      document.removeEventListener('keydown', onKeyDown)
      if (!api.state.isMobile || api.state.sidebarOpen) return
      // What has the focus in a closed drawer is hidden; the focus stays with anything else.
      const { id } = api.sidebarAriaProps
      const focused = document.activeElement
      if (focused !== document.body && !document.getElementById(id)?.contains(focused)) return
      // Safari does not focus a button that is clicked.
      const back =
        opener && opener !== document.body && opener.isConnected
          ? opener
          : shell.querySelector<HTMLElement>(`[aria-controls="${id}"]`)
      back?.focus()
    }
  }, [api, drawerOpen])

  const [sidebars, setSidebars] = React.useState(0)
  const addSidebar = React.useCallback(() => {
    setSidebars((count) => count + 1)
    return () => setSidebars((count) => count - 1)
  }, [])
  const hasSidebar = sidebars > 0
  const sidebarValue = React.useMemo(() => ({ present: hasSidebar, add: addSidebar }), [hasSidebar, addSidebar])

  const cssVars = api.getCSSVariables()

  const ctxValue = React.useMemo<AppShellContextValue>(
    () => ({ api, state }),
    [api, state],
  )

  return React.createElement(
    AppShellContext.Provider,
    { value: ctxValue },
    React.createElement(
      SidebarContext.Provider,
      { value: sidebarValue },
      React.createElement(
        'div',
        {
          ref: shellRef,
          className: cn(appShellStyles, state.isMobile && appShellMobileNavInsetStyles, className),
          style: cssVars as React.CSSProperties,
          'data-shell': '',
        },
        children,
      ),
    ),
  )
  },
)

// ---------------------------------------------------------------------------
// AppShell.Sidebar
// ---------------------------------------------------------------------------

export interface AppShellSidebarProps {
  children?: React.ReactNode
  className?: string
}

const Sidebar = React.forwardRef<HTMLElement, AppShellSidebarProps>(
  function Sidebar({ children, className }, ref) {
  const { api, state } = useAppShell()
  const { add } = React.useContext(SidebarContext)
  React.useEffect(() => add(), [add])

  return React.createElement(
    'aside',
    {
      ref,
      ...api.sidebarAriaProps,
      className: cn(
        appShellSidebarVariants({
          position: api.config.sidebarPosition,
          drawer: state.isMobile ? 'true' : 'false',
          open: !state.isMobile ? 'none' : state.sidebarOpen ? 'true' : 'false',
        }),
        className,
      ),
      'data-shell-sidebar': '',
      'data-collapsed': state.sidebarCollapsed ? '' : undefined,
      'data-open': state.sidebarOpen ? '' : undefined,
    },
    children,
  )
  },
)

// ---------------------------------------------------------------------------
// AppShell.Main
// ---------------------------------------------------------------------------

export interface AppShellMainProps {
  children?: React.ReactNode
  className?: string
}

const Main = React.forwardRef<HTMLDivElement, AppShellMainProps>(
  function Main({ children, className }, ref) {
  return React.createElement(
    'div',
    {
      ref,
      className: cn(appShellMainStyles, className),
    },
    children,
  )
  },
)

// ---------------------------------------------------------------------------
// AppShell.Header
// ---------------------------------------------------------------------------

export interface AppShellHeaderProps {
  children?: React.ReactNode
  className?: string
  /** Leaves out the button that opens the sidebar on a phone. Without an `AppShell.Sidebar` there is none. */
  hideToggle?: boolean
}

const Header = React.forwardRef<HTMLElement, AppShellHeaderProps>(
  function Header({ children, className, hideToggle = false }, ref) {
  const { api, state } = useAppShell()
  const { present: hasSidebar } = React.useContext(SidebarContext)

  const hamburger = state.isMobile && hasSidebar && !hideToggle
    ? React.createElement(
        'button',
        {
          type: 'button',
          'aria-label': 'Toggle sidebar',
          'aria-expanded': state.sidebarOpen,
          'aria-controls': api.sidebarAriaProps.id,
          onClick: () => api.toggleSidebar(),
          className: appShellSidebarToggleStyles,
        },
        React.createElement(
          'svg',
          {
            xmlns: 'http://www.w3.org/2000/svg',
            width: 20,
            height: 20,
            viewBox: '0 0 24 24',
            fill: 'none',
            stroke: 'currentColor',
            strokeWidth: 2,
            strokeLinecap: 'round',
            strokeLinejoin: 'round',
            'aria-hidden': 'true',
          },
          React.createElement('line', { x1: 3, y1: 6, x2: 21, y2: 6 }),
          React.createElement('line', { x1: 3, y1: 12, x2: 21, y2: 12 }),
          React.createElement('line', { x1: 3, y1: 18, x2: 21, y2: 18 }),
        ),
      )
    : null

  return React.createElement(
    'header',
    {
      ref,
      ...api.headerAriaProps,
      className: cn(appShellHeaderStyles, className),
    },
    hamburger,
    children,
  )
  },
)

// ---------------------------------------------------------------------------
// AppShell.Content
// ---------------------------------------------------------------------------

export interface AppShellContentProps {
  children?: React.ReactNode
  /** With a `maxWidth` it goes to the narrowed content, and not to the `<main>` around it, which scrolls. */
  className?: string
  /** Tailwind max-width class suffix, e.g. '6xl' -> max-w-6xl */
  maxWidth?: string
}

const Content = React.forwardRef<HTMLElement, AppShellContentProps>(
  function Content({ children, className, maxWidth }, ref) {
  const { api } = useAppShell()

  return React.createElement(
    'main',
    {
      ref,
      ...api.mainAriaProps,
      className: maxWidth ? appShellContentScrollStyles : cn(appShellContentStyles, className),
    },
    maxWidth
      ? React.createElement(
          'div',
          { className: cn(appShellContentInnerStyles, getMaxWidthClass(maxWidth), className) },
          children,
        )
      : children,
  )
  },
)

// ---------------------------------------------------------------------------
// AppShell.MobileNav
// ---------------------------------------------------------------------------

export interface AppShellMobileNavProps {
  children?: React.ReactNode
  className?: string
}

const MobileNav = React.forwardRef<HTMLElement, AppShellMobileNavProps>(
  function MobileNav({ children, className }, ref) {
  const { api, state } = useAppShell()
  const barRef = React.useRef<HTMLElement>(null)
  React.useImperativeHandle(ref, () => barRef.current!)

  // A navigation inside, such as a BottomNav, is the landmark; this is then only the place it stands in.
  const [holdsNav, setHoldsNav] = React.useState(false)
  React.useEffect(() => {
    setHoldsNav(barRef.current?.querySelector('nav, [role="navigation"]') != null)
  })

  if (!state.isMobile) return null
  if (api.config.mobileNavPosition === 'none') return null

  return React.createElement(
    'nav',
    {
      ref: barRef,
      ...(holdsNav ? { role: 'none' } : api.mobileNavAriaProps),
      className: cn(appShellMobileNavStyles, className),
      'data-shell-mobile-nav': '',
    },
    children,
  )
  },
)

// ---------------------------------------------------------------------------
// AppShell.Overlay
// ---------------------------------------------------------------------------

export interface AppShellOverlayProps {
  className?: string
}

const Overlay = React.forwardRef<HTMLDivElement, AppShellOverlayProps>(
  function Overlay({ className }, ref) {
  const { api, state } = useAppShell()

  if (!state.isMobile || !state.sidebarOpen) return null

  return React.createElement('div', {
    ref,
    ...api.overlayAriaProps,
    className: cn(appShellOverlayStyles, className),
    onClick: () => api.closeSidebar(),
    'data-shell-overlay': '',
  })
  },
)

// ---------------------------------------------------------------------------
// Compound export
// ---------------------------------------------------------------------------

export const AppShell = Object.assign(AppShellRoot, {
  Sidebar,
  Main,
  Header,
  Content,
  MobileNav,
  Overlay,
})

export type { AppShellConfig, AppShellState, AppShellAPI }
