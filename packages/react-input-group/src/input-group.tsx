import * as React from 'react'
import {
  createInputGroup,
  inputGroupVariants,
  inputGroupAddonVariants,
  inputGroupTextVariants,
  inputGroupButtonVariants,
  type InputGroupOrientation,
} from '@refraction-ui/input-group'
import { cn } from '@refraction-ui/shared'

export interface InputGroupProps extends React.HTMLAttributes<HTMLDivElement> {
  orientation?: InputGroupOrientation
}

/**
 * InputGroup — one frame around inputs, addons, and buttons. It draws the outline, the
 * corners and the focus ring; an input inside gives up its own.
 */
export const InputGroup = React.forwardRef<HTMLDivElement, InputGroupProps>(
  function InputGroup({ orientation = 'horizontal', className, children, ...props }, ref) {
    const ownId = `rfr-input-group-${React.useId()}`
    const api = createInputGroup({
      orientation,
      id: props.id ?? ownId,
      'aria-label': props['aria-label'],
      'aria-labelledby': props['aria-labelledby'],
    })

    return (
      <div
        ref={ref}
        className={cn(inputGroupVariants({ orientation }), className)}
        {...api.ariaProps}
        {...api.dataAttributes}
        {...props}
      >
        {children}
      </div>
    )
  },
)

export interface InputGroupAddonProps extends React.HTMLAttributes<HTMLDivElement> {
  orientation?: InputGroupOrientation
}

/**
 * InputGroupAddon — decorative text or icon addon (e.g., "$", "@", icons).
 */
export const InputGroupAddon = React.forwardRef<HTMLDivElement, InputGroupAddonProps>(
  function InputGroupAddon({ orientation = 'horizontal', className, children, ...props }, ref) {
    return (
      <div
        ref={ref}
        data-slot="input-group-addon"
        className={cn(inputGroupAddonVariants({ orientation }), className)}
        {...props}
      >
        {children}
      </div>
    )
  },
)

export interface InputGroupTextProps extends React.HTMLAttributes<HTMLSpanElement> {}

/**
 * InputGroupText — inline text label within an input group.
 */
export const InputGroupText = React.forwardRef<HTMLSpanElement, InputGroupTextProps>(
  function InputGroupText({ className, children, ...props }, ref) {
    return (
      <span
        ref={ref}
        data-slot="input-group-text"
        className={cn(inputGroupTextVariants(), className)}
        {...props}
      >
        {children}
      </span>
    )
  },
)

export interface InputGroupButtonProps extends React.ButtonHTMLAttributes<HTMLButtonElement> {
  orientation?: InputGroupOrientation
}

/**
 * InputGroupButton — a button styled to sit flush inside an input group.
 */
export const InputGroupButton = React.forwardRef<HTMLButtonElement, InputGroupButtonProps>(
  function InputGroupButton({ orientation = 'horizontal', className, children, ...props }, ref) {
    return (
      <button
        ref={ref}
        type={props.type ?? 'button'}
        data-slot="input-group-button"
        className={cn(inputGroupButtonVariants({ orientation }), className)}
        {...props}
      >
        {children}
      </button>
    )
  },
)
