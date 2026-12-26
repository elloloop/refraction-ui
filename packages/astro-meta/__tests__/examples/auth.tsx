import type { ComponentProps } from 'react'
import { AuthGuard, AuthProvider } from '@refraction-ui/react-auth'
import { astroOnly, type Pair } from '../to-astro'

const AstroAuthGuard = astroOnly('AuthGuard')
const neverKnows = { onAuthStateChange: () => () => {} } as unknown as ComponentProps<typeof AuthProvider>['adapter']
const checking = <p>Checking who you are</p>

/** Astro sends all three states to the page and shows the first, as React does before it knows the visitor. */
export default {
  react: (
    <AuthProvider adapter={neverKnows}>
      <AuthGuard fallback={checking}>Your orders</AuthGuard>
    </AuthProvider>
  ),
  astro: (
    <AstroAuthGuard fallback={checking} roles={['admin']} redirectTo="/sign-in">
      Your orders
    </AstroAuthGuard>
  ),
  unwrap: '[data-rfr-auth-guard], [data-rfr-auth-state="loading"]',
} satisfies Pair
