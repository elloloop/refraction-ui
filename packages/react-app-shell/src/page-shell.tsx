import * as React from 'react'
import {
  createPageShell,
  pageShellNavVariants,
  pageShellSectionStyles,
  pageShellFooterStyles,
  pageShellFooterGridVariants,
  type PageShellConfig,
  type SectionConfig,
  type PageShellAPI,
} from '@refraction-ui/app-shell'
import { cn, devWarn } from '@refraction-ui/shared'

// ---------------------------------------------------------------------------
// Context
// ---------------------------------------------------------------------------

interface PageShellContextValue {
  api: PageShellAPI
}

const PageShellContext = React.createContext<PageShellContextValue | null>(null)

function usePageShell(): PageShellContextValue {
  const ctx = React.useContext(PageShellContext)
  if (!ctx) {
    devWarn(
      'react-app-shell/page-shell-compound-outside-provider',
      'A PageShell compound component was rendered outside of <PageShell>. Wrap it in <PageShell>.',
    )
    throw new Error('PageShell compound components must be used within <PageShell>')
  }
  return ctx
}

// ---------------------------------------------------------------------------
// PageShell (root)
// ---------------------------------------------------------------------------

export interface PageShellProps {
  config?: PageShellConfig
  children?: React.ReactNode
  className?: string
}

const PageShellRoot = function PageShell({ config, children, className }: PageShellProps) {
  const { maxWidth, navHeight, navTransparent, navSticky, footerColumns } = config ?? {}
  // By value: the object is often written anew at each render.
  const api = React.useMemo(
    () => createPageShell({ maxWidth, navHeight, navTransparent, navSticky, footerColumns }),
    [maxWidth, navHeight, navTransparent, navSticky, footerColumns],
  )

  const cssVars = api.getCSSVariables()

  const ctxValue = React.useMemo<PageShellContextValue>(
    () => ({ api }),
    [api],
  )

  return React.createElement(
    PageShellContext.Provider,
    { value: ctxValue },
    React.createElement(
      'div',
      {
        className: cn('flex min-h-screen flex-col', className),
        style: cssVars as React.CSSProperties,
        'data-page-shell': '',
      },
      children,
    ),
  )
}

// ---------------------------------------------------------------------------
// PageShell.Nav
// ---------------------------------------------------------------------------

export interface PageShellNavProps {
  children?: React.ReactNode
  className?: string
}

function Nav({ children, className }: PageShellNavProps) {
  const { api } = usePageShell()

  return React.createElement(
    'nav',
    {
      ...api.navAriaProps,
      className: cn(
        pageShellNavVariants({
          sticky: api.config.navSticky ? 'true' : 'false',
          transparent: api.config.navTransparent ? 'true' : 'false',
        }),
        className,
      ),
    },
    children,
  )
}

// ---------------------------------------------------------------------------
// PageShell.Section
// ---------------------------------------------------------------------------

export interface PageShellSectionProps extends SectionConfig {
  children?: React.ReactNode
  className?: string
}

function Section({
  children,
  className,
  fullWidth,
  maxWidth,
  padding,
  background,
}: PageShellSectionProps) {
  const { api } = usePageShell()

  const sectionClasses = api.getSectionClasses({ fullWidth, maxWidth, padding, background })

  return React.createElement(
    'section',
    {
      className: cn(pageShellSectionStyles, sectionClasses, className),
    },
    children,
  )
}

// ---------------------------------------------------------------------------
// PageShell.Footer
// ---------------------------------------------------------------------------

export interface PageShellFooterProps {
  children?: React.ReactNode
  className?: string
  columns?: number
}

function Footer({ children, className, columns }: PageShellFooterProps) {
  const { api } = usePageShell()
  const cols = columns ?? api.config.footerColumns

  return React.createElement(
    'footer',
    {
      ...api.footerAriaProps,
      className: cn(pageShellFooterStyles, className),
    },
    React.createElement(
      'div',
      {
        className: pageShellFooterGridVariants({ columns: cols > 1 ? 'many' : 'one' }),
        style: { '--page-footer-grid': `repeat(${cols}, minmax(0, 1fr))` } as React.CSSProperties,
      },
      children,
    ),
  )
}

// ---------------------------------------------------------------------------
// Compound export
// ---------------------------------------------------------------------------

export const PageShell = Object.assign(PageShellRoot, {
  Nav,
  Section,
  Footer,
})

export type { PageShellConfig, SectionConfig, PageShellAPI }
