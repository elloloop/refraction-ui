import * as React from 'react'
import {
  createIconButton,
  isIconButtonLabelValid,
  iconButtonVariants,
  iconButtonHitAreaClass,
  iconButtonIconVariants,
  iconButtonTooltipTriggerClass,
  iconButtonTooltipClass,
  iconButtonTooltipRowClass,
  iconButtonShortcutClass,
  ICON_BUTTON_TOOLTIP_DELAY_MS,
  type IconButtonSize,
} from '@refraction-ui/icon-button'
import { Button, type ButtonVariant } from '@refraction-ui/react-button'
import { ShortcutBadge, useAriaKeyShortcuts } from '@refraction-ui/react-keyboard-shortcut'
import { Tooltip, TooltipTrigger, TooltipContent } from '@refraction-ui/react-tooltip'
import { cn, devWarn } from '@refraction-ui/shared'

export type { IconButtonSize, ButtonVariant as IconButtonVariant }

export interface IconButtonProps
  extends Omit<
    React.ButtonHTMLAttributes<HTMLButtonElement>,
    // The icon is the only content, and `label` owns the accessible name and
    // the toggle state is driven by `pressed`.
    'children' | 'aria-label' | 'aria-pressed'
  > {
  /** The glyph. Rendered `aria-hidden`; the name comes from `label`. */
  icon: React.ReactNode
  /** Required accessible name; also the tooltip text. */
  label: string
  /** Show `label` as a tooltip on hover and keyboard focus. */
  showTooltip?: boolean
  /**
   * Keys that do the same, such as `Mod+K`, shown after the label in the
   * tooltip and told to a screen reader. `Mod` is ⌘ on a Mac and Ctrl elsewhere.
   * The app listens for them, with `useShortcut` for example.
   */
  shortcutHint?: string
  /** Button variant. */
  variant?: ButtonVariant
  /** Visual size (maps onto Button's square icon sizes). */
  size?: IconButtonSize
  /** Glyph size in CSS pixels. Defaults per `size`. */
  iconSize?: number
  /** Minimum hit area in CSS pixels; extends past the visual box without moving layout. */
  minTapTarget?: number
  /** Toggle state → `aria-pressed`. Omit for a plain (non-toggle) button. */
  pressed?: boolean
}

/**
 * IconButton — an icon-only button that cannot ship without a name.
 *
 * `label` is the accessible name and the tooltip text (shown on hover and on
 * keyboard focus, dismissible with Escape). The tooltip is `aria-hidden` and
 * not wired as a description, so screen readers hear the name once. An
 * invisible absolutely positioned box extends the hit area to `minTapTarget`
 * (44 px by default) without changing the visual size or the layout. Passing
 * `pressed` turns it into a toggle (`aria-pressed`). Built on `Button`, so it
 * shares Button's variants, focus ring and disabled behaviour.
 */
export const IconButton = React.forwardRef<HTMLButtonElement, IconButtonProps>(
  function IconButton(
    {
      icon,
      label,
      showTooltip = true,
      shortcutHint,
      variant,
      size = 'default',
      iconSize,
      minTapTarget,
      pressed,
      disabled = false,
      className,
      ...props
    },
    ref,
  ) {
    if (!isIconButtonLabelValid(label)) {
      devWarn(
        'react-icon-button/missing-label',
        'IconButton needs a non-empty `label`: it is the only accessible name an icon-only button has.',
      )
    }

    const api = createIconButton({
      label,
      variant,
      size,
      iconSize,
      minTapTarget,
      pressed,
      disabled,
      showTooltip,
      shortcutHint,
    })

    const keyShortcuts = useAriaKeyShortcuts(api.shortcutKeys)

    const [open, setOpen] = React.useState(false)
    // A button disabled under the pointer does not say when the pointer leaves.
    if (open && !api.tooltipEnabled) setOpen(false)

    // The trigger wrapper is always rendered (display: contents) so toggling
    // `disabled`/`showTooltip` never remounts the button and drops focus.
    return (
      <Tooltip
        open={open && api.tooltipEnabled}
        onOpenChange={setOpen}
        delayDuration={ICON_BUTTON_TOOLTIP_DELAY_MS}
      >
        <TooltipTrigger aria-describedby={undefined} className={iconButtonTooltipTriggerClass}>
          <Button
            ref={ref}
            variant={api.variant}
            size={api.buttonSize}
            disabled={disabled}
            className={cn(iconButtonVariants({ size, pressedGhost: api.pressedGhost }), className)}
            {...api.ariaProps}
            aria-keyshortcuts={keyShortcuts}
            {...api.dataAttributes}
            {...props}
          >
            <span
              aria-hidden="true"
              data-icon-button-hit-area=""
              className={iconButtonHitAreaClass}
              style={api.hitAreaStyle}
            />
            <span
              aria-hidden="true"
              className={iconButtonIconVariants({ size })}
              // Without `iconSize` the class sets the size, so a brand can change it.
              style={iconSize === undefined ? undefined : api.iconStyle}
            >
              {icon}
            </span>
          </Button>
        </TooltipTrigger>
        <TooltipContent
          // The label is already the accessible name; exposing it again as a
          // tooltip/description would make screen readers say it twice.
          aria-hidden="true"
          className={iconButtonTooltipClass}
        >
          {api.shortcutKeys.length > 0 ? (
            <span className={iconButtonTooltipRowClass}>
              {label}
              <ShortcutBadge keys={api.shortcutKeys} className={iconButtonShortcutClass} />
            </span>
          ) : (
            label
          )}
        </TooltipContent>
      </Tooltip>
    )
  },
)
