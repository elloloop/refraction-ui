import { authShellCardVariants, authShellVariants } from './app-shell.styles.js'

// ---------------------------------------------------------------------------
// Types
// ---------------------------------------------------------------------------

export interface AuthShellConfig {
  /** Card max-width preset (default 'sm') */
  maxWidth?: 'xs' | 'sm' | 'md'
  /** Card position (default 'center') */
  position?: 'center' | 'left'
  /** Show decorative background pattern (default true) */
  showBackground?: boolean
}

export interface AuthShellAPI {
  /** Resolved config with all defaults */
  config: Required<AuthShellConfig>
  /** Tailwind classes for the outer container */
  containerClasses: string
  /** Tailwind classes for the card */
  cardClasses: string
  /** ARIA attributes for the auth region */
  ariaProps: Record<string, string>
}

// ---------------------------------------------------------------------------
// Defaults
// ---------------------------------------------------------------------------

const DEFAULTS: Required<AuthShellConfig> = {
  maxWidth: 'sm',
  position: 'center',
  showBackground: true,
}

// ---------------------------------------------------------------------------
// Factory
// ---------------------------------------------------------------------------

export function createAuthShell(config?: AuthShellConfig): AuthShellAPI {
  const resolved: Required<AuthShellConfig> = {
    ...DEFAULTS,
    ...(config ? Object.fromEntries(Object.entries(config).filter(([_, v]) => v !== undefined)) : {})
  } as Required<AuthShellConfig>

  return {
    config: resolved,
    containerClasses: authShellVariants({
      position: resolved.position,
      background: resolved.showBackground ? 'true' : 'false',
    }),
    cardClasses: authShellCardVariants({ maxWidth: resolved.maxWidth }),
    ariaProps: {
      role: 'main',
      'aria-label': 'Authentication',
    },
  }
}
