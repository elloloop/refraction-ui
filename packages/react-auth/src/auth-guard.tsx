import * as React from 'react'
import { useAuth } from './auth-provider.js'
import { hasAnyRole } from '@refraction-ui/auth'

export interface AuthGuardProps {
  children: React.ReactNode
  /** Custom loading UI */
  fallback?: React.ReactNode
  /**
   * Where the browser goes when nobody is signed in; it takes the place of this
   * page in the history. An app with a router of its own leaves it out and
   * navigates from `fallback`.
   */
  redirectTo?: string
  /** Roles required (if any) */
  roles?: string[]
  /** UI to show when user lacks required roles */
  unauthorized?: React.ReactNode
}

/**
 * AuthGuard — wraps content that requires authentication.
 * Shows loading fallback while auth state resolves.
 * Optionally restricts by role.
 */
export function AuthGuard({
  children,
  fallback,
  redirectTo,
  roles,
  unauthorized,
}: AuthGuardProps) {
  const { isLoading, isAuthenticated, user } = useAuth()

  React.useEffect(() => {
    if (isLoading || isAuthenticated || !redirectTo) return
    // The page it points to may be guarded too: loading itself again would never end.
    if (new URL(redirectTo, window.location.href).href === window.location.href) return
    window.location.replace(redirectTo)
  }, [isLoading, isAuthenticated, redirectTo])

  if (isLoading) {
    return React.createElement(React.Fragment, null, fallback ?? null)
  }

  if (!isAuthenticated) {
    return React.createElement(React.Fragment, null, fallback ?? null)
  }

  if (roles && roles.length > 0 && !hasAnyRole(user, roles)) {
    return React.createElement(React.Fragment, null, unauthorized ?? null)
  }

  return React.createElement(React.Fragment, null, children)
}
