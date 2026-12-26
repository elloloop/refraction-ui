import * as React from 'react'
import { Button, type ButtonProps } from '@refraction-ui/react-button'
import {
  createSocialAuthButton,
  socialAuthButtonVariants,
  socialAuthControlClass,
  socialAuthRowVariants,
  lastUsedBadgeVariants,
  type SocialProvider,
} from '@refraction-ui/social-auth-button'
import { cn } from '@refraction-ui/shared'
import { BrandMark } from './brand-icons.js'

export type { SocialProvider }

export interface SocialAuthButtonProps
  extends Omit<ButtonProps, 'variant' | 'children'> {
  /** Identity provider this button authenticates against. */
  provider: SocialProvider
  /** Marks this as the provider the user signed in with last. */
  lastUsed?: boolean
  /** Shows a spinner in place of the mark; a press does nothing meanwhile. */
  loading?: boolean
  /** The words beside that spinner, and its name meanwhile. Defaults to the label. */
  loadingLabel?: string
}

/**
 * A branded social sign-in button built on the outline Button. Renders the
 * provider's brand icon and a "Continue with …" label, with optional loading
 * and "Last used" affordances. Labels, the `data-provider` hook, and the marks'
 * paths and colours come from the headless @refraction-ui/social-auth-button
 * core.
 */
export const SocialAuthButton = React.forwardRef<
  HTMLButtonElement,
  SocialAuthButtonProps
>(function SocialAuthButton({ provider, lastUsed, loading, loadingLabel, disabled, size, className, ...props }, ref) {
  const { label, dataAttributes } = createSocialAuthButton({ provider })
  const small = size === 'xs' || size === 'sm' ? 'true' : 'false'

  return (
    <div className={socialAuthButtonVariants()}>
      <Button
        ref={ref}
        variant="outline"
        size={size}
        loading={loading}
        loadingLabel={loadingLabel ?? label}
        disabled={disabled}
        className={cn(socialAuthControlClass, className)}
        {...dataAttributes}
        {...props}
      >
        {!loading && (
          <>
            <BrandMark provider={provider} />
            {label}
          </>
        )}
      </Button>
      {lastUsed && <span className={lastUsedBadgeVariants({ small })}>Last used</span>}
    </div>
  )
})

export interface SocialAuthRowProps
  extends React.HTMLAttributes<HTMLDivElement> {
  children?: React.ReactNode
}

/**
 * Responsive grid wrapper for SocialAuthButtons: two columns where two buttons
 * fit beside each other in it, and else one.
 */
export const SocialAuthRow = React.forwardRef<HTMLDivElement, SocialAuthRowProps>(
  function SocialAuthRow({ className, children, ...props }, ref) {
    return (
      <div
        ref={ref}
        className={cn(socialAuthRowVariants(), className)}
        {...props}
      >
        {children}
      </div>
    )
  },
)
