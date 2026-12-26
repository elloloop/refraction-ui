import { generateId } from '@refraction-ui/shared'

// ---------------------------------------------------------------------------
// Types
// ---------------------------------------------------------------------------

export type BreakpointName = 'mobile' | 'tablet' | 'desktop'

export interface AppShellConfig {
  /** Sidebar width when expanded (default '16rem') */
  sidebarWidth?: string
  /** Sidebar width when collapsed to icon-only (default '4rem') */
  sidebarCollapsedWidth?: string
  /** Width of the second sidebar, at the other side of the page (default '16rem') */
  rightSidebarWidth?: string
  /** Header height (default '3.5rem') */
  headerHeight?: string
  /** Breakpoint below which layout is mobile (default 768) */
  mobileBreakpoint?: number
  /** Breakpoint below which layout is tablet (default 1024) */
  tabletBreakpoint?: number
  /** Sidebar position (default 'left') */
  sidebarPosition?: 'left' | 'right'
  /** Whether sidebar can be collapsed on desktop (default true) */
  sidebarCollapsible?: boolean
  /** Whether sidebar starts collapsed on desktop (default false) */
  sidebarDefaultCollapsed?: boolean
  /** Whether the sidebar is icon-only between the two breakpoints, where it can still be expanded (default false) */
  sidebarCollapsedOnTablet?: boolean
  /** Mobile nav position (default 'bottom') */
  mobileNavPosition?: 'bottom' | 'none'
  /** Prefix for generated ids; an adapter passes a stable one for hydration. */
  idPrefix?: string
  /**
   * Told what the shell is about to change. Return `false` if somebody else
   * keeps that part of the state: it stays as it is until `sync` brings the new
   * value.
   */
  onChange?: (part: AppShellPart, value: boolean) => boolean | void
}

/** The parts of the state that an app can keep by itself. */
export type AppShellPart = 'sidebarOpen' | 'sidebarCollapsed' | 'rightSidebarOpen'

/** The settings of a shell, with a value for each. */
export type ResolvedAppShellConfig = Required<Omit<AppShellConfig, 'idPrefix' | 'onChange'>>

export interface AppShellState {
  /** On mobile: drawer open/closed */
  sidebarOpen: boolean
  /** On desktop: full/icon-only */
  sidebarCollapsed: boolean
  /** On mobile: the drawer of the second sidebar open/closed */
  rightSidebarOpen: boolean
  /** Current responsive breakpoint */
  breakpoint: BreakpointName
  /** Convenience: breakpoint === 'mobile' */
  isMobile: boolean
  /** Convenience: breakpoint === 'tablet' */
  isTablet: boolean
  /** Convenience: breakpoint === 'desktop' */
  isDesktop: boolean
}

export type AppShellSubscriber = (state: AppShellState) => void

export interface AppShellAPI {
  /** Current state (snapshot — will not mutate) */
  state: AppShellState
  /** Resolved config with all defaults applied */
  config: ResolvedAppShellConfig

  /** Mobile: open/close drawer. Desktop: collapse/expand sidebar. */
  toggleSidebar(): void
  /** Open sidebar (mobile drawer) */
  openSidebar(): void
  /** Close sidebar (mobile drawer) */
  closeSidebar(): void
  /** Collapse sidebar to icon-only (desktop) */
  collapseSidebar(): void
  /** Expand sidebar from icon-only (desktop) */
  expandSidebar(): void
  /** Open or close the drawer of the second sidebar, which stays where it is beside the page */
  toggleRightSidebar(): void
  /** Open the second sidebar (mobile drawer) */
  openRightSidebar(): void
  /** Close the second sidebar (mobile drawer) */
  closeRightSidebar(): void
  /** Close both sidebars (mobile drawers) */
  closeSidebars(): void
  /** Take over what an app that keeps the state has decided, without asking `onChange` */
  sync(parts: Partial<Record<AppShellPart, boolean>>): void
  /** Update the current breakpoint */
  setBreakpoint(bp: BreakpointName): void

  /** CSS custom property map for layout dimensions */
  getCSSVariables(): Record<string, string>

  /** ARIA attributes for sidebar region */
  sidebarAriaProps: Record<string, string>
  /** ARIA attributes for the second sidebar */
  rightSidebarAriaProps: Record<string, string>
  /** ARIA attributes for main region */
  mainAriaProps: Record<string, string>
  /** ARIA attributes for header region */
  headerAriaProps: Record<string, string>
  /** ARIA attributes for footer region */
  footerAriaProps: Record<string, string>
  /** ARIA attributes for mobile bottom nav */
  mobileNavAriaProps: Record<string, string>
  /** ARIA attributes for mobile sidebar overlay/backdrop */
  overlayAriaProps: Record<string, string>

  /** Subscribe to state changes. Returns unsubscribe function. */
  subscribe(fn: AppShellSubscriber): () => void
}

// ---------------------------------------------------------------------------
// Defaults
// ---------------------------------------------------------------------------

const DEFAULTS: ResolvedAppShellConfig = {
  sidebarWidth: '16rem',
  sidebarCollapsedWidth: '4rem',
  rightSidebarWidth: '16rem',
  headerHeight: '3.5rem',
  mobileBreakpoint: 768,
  tabletBreakpoint: 1024,
  sidebarPosition: 'left',
  sidebarCollapsible: true,
  sidebarDefaultCollapsed: false,
  sidebarCollapsedOnTablet: false,
  mobileNavPosition: 'bottom',
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

function resolveBreakpoint(
  width: number,
  mobileBp: number,
  tabletBp: number,
): BreakpointName {
  if (width < mobileBp) return 'mobile'
  if (width < tabletBp) return 'tablet'
  return 'desktop'
}

function makeState(parts: Record<AppShellPart, boolean>, breakpoint: BreakpointName): AppShellState {
  return {
    ...parts,
    breakpoint,
    isMobile: breakpoint === 'mobile',
    isTablet: breakpoint === 'tablet',
    isDesktop: breakpoint === 'desktop',
  }
}

// ---------------------------------------------------------------------------
// Factory
// ---------------------------------------------------------------------------

export function createAppShell(config?: AppShellConfig): AppShellAPI {
  const { idPrefix, onChange, ...settings } = config ?? {}
  const resolved = {
    ...DEFAULTS,
    ...Object.fromEntries(Object.entries(settings).filter(([, value]) => value !== undefined)),
  } as ResolvedAppShellConfig

  // Internal mutable state
  const parts: Record<AppShellPart, boolean> = {
    sidebarOpen: false,
    sidebarCollapsed: resolved.sidebarDefaultCollapsed,
    rightSidebarOpen: false,
  }
  // A tablet that collapses the sidebar by itself has a state of its own, so
  // that another width gets back what it had.
  let tabletCollapsed = true
  let breakpoint: BreakpointName = 'desktop' // SSR default

  const subscribers = new Set<AppShellSubscriber>()

  const sidebarId = idPrefix ? `${idPrefix}-sidebar` : generateId('rfr-shell-sidebar')
  const rightSidebarId = idPrefix ? `${idPrefix}-right-sidebar` : generateId('rfr-shell-right-sidebar')

  function tabletDecides(): boolean {
    return resolved.sidebarCollapsedOnTablet && breakpoint === 'tablet'
  }

  function getState(): AppShellState {
    return makeState(
      { ...parts, sidebarCollapsed: tabletDecides() ? tabletCollapsed : parts.sidebarCollapsed },
      breakpoint,
    )
  }

  function notify(): void {
    const s = getState()
    for (const fn of subscribers) {
      fn(s)
    }
  }

  function change(part: AppShellPart, value: boolean): void {
    if (parts[part] === value || onChange?.(part, value) === false) return
    parts[part] = value
  }

  function changeCollapsed(collapsed: boolean): void {
    if (tabletDecides()) tabletCollapsed = collapsed
    else change('sidebarCollapsed', collapsed)
  }

  function toggleSidebar(): void {
    if (breakpoint === 'mobile') {
      change('sidebarOpen', !parts.sidebarOpen)
    } else if (resolved.sidebarCollapsible) {
      changeCollapsed(!getState().sidebarCollapsed)
    }
    notify()
  }

  function openSidebar(): void {
    change('sidebarOpen', true)
    notify()
  }

  function closeSidebar(): void {
    change('sidebarOpen', false)
    notify()
  }

  function collapseSidebar(): void {
    changeCollapsed(true)
    notify()
  }

  function expandSidebar(): void {
    changeCollapsed(false)
    notify()
  }

  function toggleRightSidebar(): void {
    change('rightSidebarOpen', !parts.rightSidebarOpen)
    notify()
  }

  function openRightSidebar(): void {
    change('rightSidebarOpen', true)
    notify()
  }

  function closeRightSidebar(): void {
    change('rightSidebarOpen', false)
    notify()
  }

  function closeSidebars(): void {
    change('sidebarOpen', false)
    change('rightSidebarOpen', false)
    notify()
  }

  function sync(next: Partial<Record<AppShellPart, boolean>>): void {
    let changed = false
    for (const [part, value] of Object.entries(next) as [AppShellPart, boolean | undefined][]) {
      if (value === undefined || parts[part] === value) continue
      parts[part] = value
      changed = true
    }
    if (changed) notify()
  }

  function setBreakpoint(bp: BreakpointName): void {
    if (bp === breakpoint) return
    breakpoint = bp
    if (bp === 'tablet') tabletCollapsed = true
    // A drawer that has become a column is not open when it is a drawer again.
    if (bp === 'mobile') notify()
    else closeSidebars()
  }

  function getCSSVariables(): Record<string, string> {
    const currentWidth = getState().sidebarCollapsed
      ? resolved.sidebarCollapsedWidth
      : resolved.sidebarWidth
    return {
      '--shell-sidebar-width': currentWidth,
      '--shell-sidebar-full-width': resolved.sidebarWidth,
      '--shell-sidebar-collapsed-width': resolved.sidebarCollapsedWidth,
      '--shell-right-sidebar-width': resolved.rightSidebarWidth,
      '--shell-header-height': resolved.headerHeight,
    }
  }

  function subscribe(fn: AppShellSubscriber): () => void {
    subscribers.add(fn)
    return () => {
      subscribers.delete(fn)
    }
  }

  return {
    get state() {
      return getState()
    },
    config: resolved,

    toggleSidebar,
    openSidebar,
    closeSidebar,
    collapseSidebar,
    expandSidebar,
    toggleRightSidebar,
    openRightSidebar,
    closeRightSidebar,
    closeSidebars,
    sync,
    setBreakpoint,

    getCSSVariables,

    sidebarAriaProps: {
      role: 'navigation',
      'aria-label': 'Sidebar',
      id: sidebarId,
    },
    rightSidebarAriaProps: {
      'aria-label': 'Secondary',
      id: rightSidebarId,
    },
    mainAriaProps: {
      role: 'main',
    },
    headerAriaProps: {
      role: 'banner',
    },
    footerAriaProps: {
      role: 'contentinfo',
    },
    mobileNavAriaProps: {
      role: 'navigation',
      'aria-label': 'Mobile navigation',
    },
    overlayAriaProps: {
      'aria-hidden': 'true',
    },

    subscribe,
  }
}

export { resolveBreakpoint }
