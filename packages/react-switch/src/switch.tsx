import * as React from 'react'
import {
  createSwitch,
  switchVariants,
  switchThumbVariants,
} from '@refraction-ui/switch'
import { cn } from '@refraction-ui/shared'

export interface SwitchProps extends Omit<React.ButtonHTMLAttributes<HTMLButtonElement>, 'onChange'> {
  checked?: boolean
  onCheckedChange?: (checked: boolean) => void
  disabled?: boolean
  size?: 'sm' | 'default' | 'lg'
}

/**
 * Switch component -- a toggle switch with accessible keyboard and ARIA support.
 *
 * Uses the headless @refraction-ui/switch core for state, ARIA, and keyboard handling.
 */
export const Switch = React.forwardRef<HTMLButtonElement, SwitchProps>(
  function Switch({ checked = false, onCheckedChange, disabled = false, size = 'default', className, onClick, onKeyDown, ...props }, ref) {
    const api = createSwitch({ checked, disabled })

    const toggle = () => {
      if (api.isInteractive) onCheckedChange?.(!checked)
    }

    // A handler of the consumer runs first; preventDefault() in it keeps the switch as it is.
    const handleClick = (e: React.MouseEvent<HTMLButtonElement>) => {
      onClick?.(e)
      if (!e.defaultPrevented) toggle()
    }

    const handleKeyDown = (e: React.KeyboardEvent<HTMLButtonElement>) => {
      onKeyDown?.(e)
      if (e.key !== ' ' || e.defaultPrevented) return
      e.preventDefault()
      // A key held down repeats; the switch turns once.
      if (!e.repeat) toggle()
    }

    return (
      <button
        ref={ref}
        type="button"
        className={cn(switchVariants({ checked: checked ? 'true' : 'false', size }), className)}
        onClick={handleClick}
        onKeyDown={handleKeyDown}
        disabled={disabled}
        {...api.ariaProps}
        {...api.dataAttributes}
        {...props}
      >
        <span
          className={cn(switchThumbVariants({ checked: checked ? 'true' : 'false', size }))}
        />
      </button>
    )
  },
)
