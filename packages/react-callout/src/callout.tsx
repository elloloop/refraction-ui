import * as React from 'react'
import {
  createCallout,
  createCalloutIcon,
  createCalloutContent,
  createCalloutTitle,
  createCalloutDescription,
  createCalloutAction,
  calloutVariants,
  calloutIconVariants,
  calloutIconPaths,
  calloutStatusIconVariants,
  calloutContentVariants,
  calloutTitleVariants,
  calloutDescriptionVariants,
  calloutActionVariants,
  type CalloutTitleLevel,
} from '@refraction-ui/callout'
import { cn } from '@refraction-ui/shared'
import { Slot } from '@refraction-ui/react-slot'

export interface CalloutProps extends React.HTMLAttributes<HTMLDivElement> {
  variant?: 'default' | 'destructive' | 'success' | 'warning' | 'info'
  /**
   * Drawn in place of the icon of the variant; a `CalloutIcon` inside the
   * callout takes its place too. `false` leaves the icon out: then say the
   * status in words, because color alone does not tell it to everyone.
   */
  icon?: React.ReactNode
  /** Merge the callout's classes/props onto the single child element instead
   * of rendering a `<div>` (Radix-style `asChild`). Expects exactly one React
   * element child. */
  asChild?: boolean
}

/** The icon in front of the text, or null for a callout that has none. */
function statusIcon(
  variant: NonNullable<CalloutProps['variant']>,
  own: React.ReactNode,
): React.ReactElement | null {
  const path = calloutIconPaths[variant]
  if (own === undefined ? !path : !own) return null
  return (
    <span className={calloutStatusIconVariants()} aria-hidden="true" {...createCalloutIcon().dataAttributes}>
      {own ?? (
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
          <path d={path} />
        </svg>
      )}
    </span>
  )
}

/** `child` with `icon` before its content, unless that content is ready-made HTML or a function. */
function withIcon(child: React.ReactNode, icon: React.ReactElement | null): React.ReactNode {
  if (!icon || !React.isValidElement<React.HTMLAttributes<HTMLElement>>(child)) return child
  const { children, dangerouslySetInnerHTML } = child.props
  if (dangerouslySetInnerHTML || typeof children === 'function') return child
  return React.cloneElement(child, undefined, icon, children)
}

export const Callout = React.forwardRef<HTMLDivElement, CalloutProps>(
  function Callout({ className, variant = 'default', icon: ownIcon, asChild = false, children, ...props }, ref) {
    const api = createCallout({
      destructive: variant === 'destructive',
      labelled: Boolean(props['aria-label'] || props['aria-labelledby']),
    })
    const classes = cn(calloutVariants({ variant }), className)
    const icon = statusIcon(variant, ownIcon)

    if (asChild) {
      return (
        <Slot
          ref={ref as React.Ref<HTMLElement>}
          className={classes}
          {...api.ariaProps}
          {...api.dataAttributes}
          {...props}
        >
          {withIcon(children, icon)}
        </Slot>
      )
    }

    return withIcon(
      <div
        ref={ref}
        className={classes}
        {...api.ariaProps}
        {...api.dataAttributes}
        {...props}
      >
        {children}
      </div>,
      icon,
    )
  },
)

export const CalloutIcon = React.forwardRef<HTMLDivElement, React.HTMLAttributes<HTMLDivElement>>(
  function CalloutIcon({ className, ...props }, ref) {
    const api = createCalloutIcon()
    return (
      <div
        ref={ref}
        className={cn(calloutIconVariants(), className)}
        {...api.dataAttributes}
        {...props}
      />
    )
  },
)

export const CalloutContent = React.forwardRef<HTMLDivElement, React.HTMLAttributes<HTMLDivElement>>(
  function CalloutContent({ className, ...props }, ref) {
    const api = createCalloutContent()
    return (
      <div
        ref={ref}
        className={cn(calloutContentVariants(), className)}
        {...api.dataAttributes}
        {...props}
      />
    )
  },
)

export type { CalloutTitleLevel }

export interface CalloutTitleProps extends React.HTMLAttributes<HTMLHeadingElement> {
  /** Heading element. Defaults to `h5`; pick the level that fits the page outline. */
  as?: CalloutTitleLevel
}

export const CalloutTitle = React.forwardRef<HTMLHeadingElement, CalloutTitleProps>(
  function CalloutTitle({ className, as: Heading = 'h5', ...props }, ref) {
    const api = createCalloutTitle()
    return (
      <Heading
        ref={ref}
        className={cn(calloutTitleVariants(), className)}
        {...api.dataAttributes}
        {...props}
      />
    )
  },
)

export const CalloutDescription = React.forwardRef<HTMLDivElement, React.HTMLAttributes<HTMLDivElement>>(
  function CalloutDescription({ className, ...props }, ref) {
    const api = createCalloutDescription()
    return (
      <div
        ref={ref}
        className={cn(calloutDescriptionVariants(), className)}
        {...api.dataAttributes}
        {...props}
      />
    )
  },
)

/** What can be done about it: a button or a link, after the `CalloutContent`. */
export const CalloutAction = React.forwardRef<HTMLDivElement, React.HTMLAttributes<HTMLDivElement>>(
  function CalloutAction({ className, ...props }, ref) {
    const api = createCalloutAction()
    return (
      <div
        ref={ref}
        className={cn(calloutActionVariants(), className)}
        {...api.dataAttributes}
        {...props}
      />
    )
  },
)
