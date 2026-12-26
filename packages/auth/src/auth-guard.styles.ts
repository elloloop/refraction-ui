import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property the guard's own two messages read. Content of your own in their slots reads none. */
export const authGuardTokens: TokenContract = {
  name: 'auth-guard',
  tokens: {
    'padding-x': { variable: '--rfr-auth-guard-padding-x', fallback: '2rem', description: 'Room left and right' },
    'padding-y': { variable: '--rfr-auth-guard-padding-y', fallback: '2rem', description: 'Room above and below' },
    fg: { variable: '--rfr-auth-guard-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text, and the spinner while it checks' },
    'font-size': { variable: '--rfr-auth-guard-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size' },
    'icon-size': { variable: '--rfr-auth-guard-icon-size', fallback: '1.5rem', description: 'Size of the spinner' },
  },
}

/** Holds what the guard shows in place of the content: that it checks, or that it refuses. */
export const authGuardMessageClass =
  'flex items-center justify-center px-[var(--rfr-auth-guard-padding-x,2rem)] py-[var(--rfr-auth-guard-padding-y,2rem)] text-center text-[length:var(--rfr-auth-guard-font-size,var(--font-size-sm,0.875rem))] text-[color:var(--rfr-auth-guard-fg,hsl(var(--muted-foreground)))]'

export const authGuardSpinnerClass =
  'size-[var(--rfr-auth-guard-icon-size,1.5rem)] animate-spin rounded-full border-2 border-solid border-current border-t-transparent motion-reduce:animate-none'
