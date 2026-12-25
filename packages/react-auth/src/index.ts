export {
  AuthProvider,
  useAuth,
  type AuthProviderProps,
  type TestAuthProviderProps,
  type AuthContextValue,
} from './auth-provider.js'

export { AuthGuard, type AuthGuardProps } from './auth-guard.js'

export type {
  User,
  AuthState,
  AuthStatus,
  OAuthProvider,
  AuthConfig,
  AuthAdapter,
} from '@refraction-ui/auth'

export {
  hasRole,
  hasAnyRole,
  hasAllRoles,
  canAccessAdmin,
  canAccessReviewer,
  getDefaultPortal,
  getAssignableRoles,
  authGuardTokens,
} from '@refraction-ui/auth'
