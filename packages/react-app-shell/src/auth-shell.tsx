import * as React from 'react'
import {
  createAuthShell,
  type AuthShellConfig,
  type AuthShellAPI,
} from '@refraction-ui/app-shell'
import { cn, devWarn } from '@refraction-ui/shared'

// ---------------------------------------------------------------------------
// Context
// ---------------------------------------------------------------------------

interface AuthShellContextValue {
  api: AuthShellAPI
}

const AuthShellContext = React.createContext<AuthShellContextValue | null>(null)

function useAuthShell(): AuthShellContextValue {
  const ctx = React.useContext(AuthShellContext)
  if (!ctx) {
    devWarn(
      'react-app-shell/auth-shell-compound-outside-provider',
      'An AuthShell compound component was rendered outside of <AuthShell>. Wrap it in <AuthShell>.',
    )
    throw new Error('AuthShell compound components must be used within <AuthShell>')
  }
  return ctx
}

// ---------------------------------------------------------------------------
// AuthShell (root)
// ---------------------------------------------------------------------------

/** A screen reader calls it "Authentication" unless one of the two names it. */
export interface AuthShellProps
  extends Pick<React.AriaAttributes, 'aria-label' | 'aria-labelledby'> {
  config?: AuthShellConfig
  children?: React.ReactNode
  className?: string
}

const AuthShellRoot = function AuthShell({
  config,
  children,
  className,
  'aria-label': ariaLabel,
  'aria-labelledby': ariaLabelledBy,
}: AuthShellProps) {
  const { maxWidth, position, showBackground } = config ?? {}
  // By value: the object is often written anew at each render.
  const api = React.useMemo(
    () => createAuthShell({ maxWidth, position, showBackground }),
    [maxWidth, position, showBackground],
  )

  const ctxValue = React.useMemo<AuthShellContextValue>(
    () => ({ api }),
    [api],
  )

  return React.createElement(
    AuthShellContext.Provider,
    { value: ctxValue },
    React.createElement(
      'div',
      {
        ...api.ariaProps,
        ...(ariaLabel && { 'aria-label': ariaLabel }),
        'aria-labelledby': ariaLabelledBy,
        className: cn(api.containerClasses, className),
        'data-auth-shell': '',
      },
      children,
    ),
  )
}

// ---------------------------------------------------------------------------
// AuthShell.Card
// ---------------------------------------------------------------------------

export interface AuthShellCardProps {
  children?: React.ReactNode
  className?: string
}

function AuthShellCard({ children, className }: AuthShellCardProps) {
  const { api } = useAuthShell()

  return React.createElement(
    'div',
    {
      className: cn(api.cardClasses, className),
      'data-auth-card': '',
    },
    children,
  )
}

// ---------------------------------------------------------------------------
// Compound export
// ---------------------------------------------------------------------------

export const AuthShell = Object.assign(AuthShellRoot, {
  Card: AuthShellCard,
})

export type { AuthShellConfig, AuthShellAPI }
