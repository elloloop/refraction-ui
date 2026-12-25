import * as React from 'react'
import {
  createColorChip,
  colorChipEditLabelIncludesLabel,
  colorChipVariants,
  colorChipWashClasses,
  colorChipDotClasses,
  colorChipDotClass,
  colorChipLabelClass,
  colorChipSeparatorClass,
  colorChipHintClass,
  colorChipEditIconClass,
  colorChipSrOnlyClass,
  type ColorChipCategory,
} from '@refraction-ui/color-chip'
import {
  iconButtonHitAreaClass,
  iconButtonTooltipClass,
  iconButtonTooltipTriggerClass,
  ICON_BUTTON_DEFAULT_MIN_TAP_TARGET_PX,
  ICON_BUTTON_TOOLTIP_DELAY_MS,
} from '@refraction-ui/icon-button'
import { Tooltip, TooltipTrigger, TooltipContent } from '@refraction-ui/react-tooltip'
import { cn, devWarn } from '@refraction-ui/shared'

export interface ColorChipProps
  extends Omit<
    React.HTMLAttributes<HTMLElement>,
    // Content comes from `label` / `hint`; the edit button's name from `editLabel`.
    'children' | 'aria-label'
  > {
  /** Visible text. Always shown, so the chip never relies on colour alone. */
  label: string
  /** Dot colour (category 1–8). Defaults to `colorFor(label)`. */
  dot?: ColorChipCategory
  /** Wash colour (category 1–8); the text follows it. Defaults to `dot`. */
  wash?: ColorChipCategory
  /** Secondary text after the label, e.g. "from the calendar". */
  hint?: string
  /** Makes the whole chip one edit button; called when it is activated. */
  onEdit?: () => void
  /** Accessible name of the edit button. Defaults to `Edit <label>`. */
  editLabel?: string
  /** Tooltip on hover / keyboard focus. Defaults to `editLabel`; `''` turns it off. */
  editTooltip?: string
}

/** Hit area for the edit button, shared with IconButton (WCAG 2.5.5). */
const HIT_AREA_STYLE: React.CSSProperties = {
  minWidth: ICON_BUTTON_DEFAULT_MIN_TAP_TARGET_PX,
  minHeight: ICON_BUTTON_DEFAULT_MIN_TAP_TARGET_PX,
}

/** Pencil glyph marking the chip as editable (a non-colour cue). */
function EditGlyph() {
  return (
    <svg
      aria-hidden="true"
      focusable="false"
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth={2}
      strokeLinecap="round"
      strokeLinejoin="round"
      className={colorChipEditIconClass}
      data-color-chip-edit-icon=""
    >
      <path d="M12 20h9" />
      <path d="M16.5 3.5a2.12 2.12 0 0 1 3 3L7 19l-4 1 1-4Z" />
    </svg>
  )
}

function joinIds(...ids: (string | undefined)[]): string | undefined {
  const joined = ids.filter(Boolean).join(' ')
  return joined.length > 0 ? joined : undefined
}

/**
 * ColorChip — a label with a categorical colour (a dot on a pale wash) and an
 * optional hint. Read-only chips are a plain, non-interactive `<span>`. With
 * `onEdit` the whole chip becomes one `<button>` named by `editLabel`, with a
 * tooltip (`editTooltip`) on hover and keyboard focus, a pencil glyph, a
 * visible focus ring and a 44 px hit area.
 */
export const ColorChip = React.forwardRef<HTMLElement, ColorChipProps>(function ColorChip(
  {
    label,
    dot,
    wash,
    hint,
    onEdit,
    editLabel,
    editTooltip,
    className,
    onClick,
    onKeyDown,
    'aria-describedby': describedByProp,
    ...props
  },
  ref,
) {
  const editable = onEdit !== undefined
  const hintId = React.useId()
  const tooltipDescriptionId = React.useId()

  const api = createColorChip({
    label,
    dot,
    wash,
    hint,
    editable,
    editLabel,
    editTooltip,
    hintId,
    tooltipDescriptionId,
  })

  if (label.trim().length === 0) {
    devWarn(
      'react-color-chip/missing-label',
      'ColorChip needs a non-empty `label`: the text is what tells chips apart without relying on colour.',
    )
  }
  if (api.editLabel !== undefined && !colorChipEditLabelIncludesLabel(api.editLabel, label)) {
    devWarn(
      'react-color-chip/label-not-in-name',
      'ColorChip `editLabel` should contain the visible `label` (WCAG 2.5.3) so voice-control users can say what they see.',
      { label, editLabel: api.editLabel },
    )
  }

  const rootClassName = cn(
    colorChipVariants({ editable: editable ? 'true' : 'false' }),
    colorChipWashClasses[api.wash],
    className,
  )

  const content = (
    <>
      <span aria-hidden="true" className={cn(colorChipDotClass, colorChipDotClasses[api.dot])} />
      <span className={colorChipLabelClass}>
        <span>{label}</span>
        {api.hint !== undefined && (
          <>
            <span aria-hidden="true" className={colorChipSeparatorClass}>
              ·
            </span>
            <span id={hintId} className={colorChipHintClass}>
              {api.hint}
            </span>
          </>
        )}
      </span>
    </>
  )

  if (!editable) {
    return (
      <span
        ref={ref as React.Ref<HTMLSpanElement>}
        className={rootClassName}
        aria-describedby={describedByProp}
        {...api.dataAttributes}
        {...props}
        onClick={onClick}
        onKeyDown={onKeyDown}
      >
        {content}
      </span>
    )
  }

  const handleClick = (event: React.MouseEvent<HTMLElement>) => {
    onClick?.(event)
    onEdit()
  }

  return (
    <Tooltip delayDuration={ICON_BUTTON_TOOLTIP_DELAY_MS}>
      <TooltipTrigger aria-describedby={undefined} className={iconButtonTooltipTriggerClass}>
        <button
          ref={ref as React.Ref<HTMLButtonElement>}
          type="button"
          className={rootClassName}
          {...api.dataAttributes}
          {...props}
          {...api.ariaProps}
          aria-describedby={joinIds(describedByProp, api.ariaProps['aria-describedby'])}
          onClick={handleClick}
          onKeyDown={onKeyDown}
        >
          <span
            aria-hidden="true"
            data-color-chip-hit-area=""
            className={iconButtonHitAreaClass}
            style={HIT_AREA_STYLE}
          />
          {content}
          <EditGlyph />
          {api.describeTooltip && (
            <span id={tooltipDescriptionId} className={colorChipSrOnlyClass}>
              {api.tooltip}
            </span>
          )}
        </button>
      </TooltipTrigger>
      {api.tooltip !== undefined && (
        <TooltipContent
          // Screen readers get the name from aria-label and any extra tooltip
          // text from the sr-only description, so the floating copy is hidden.
          aria-hidden="true"
          className={iconButtonTooltipClass}
        >
          {api.tooltip}
        </TooltipContent>
      )}
    </Tooltip>
  )
})
