import type * as React from 'react'
import {
  SplitButton,
  SplitButtonAction,
  SplitButtonMenu,
  SplitButtonTrigger,
  type SplitButtonProps,
  type SplitButtonVariant,
} from '@refraction-ui/react-split-button'
import { DropdownMenuItem, DropdownMenuSeparator } from '@refraction-ui/react-dropdown-menu'
import { SplitButtonExamples } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Inputs/SplitButton' }
export default meta

export const Basic = { render: () => <SplitButtonExamples section="basic" /> }
export const Variants = { render: () => <SplitButtonExamples section="variants" /> }
export const Sizes = { render: () => <SplitButtonExamples section="sizes" /> }
export const IconAction = { render: () => <SplitButtonExamples section="icon" /> }
export const TapTarget = { render: () => <SplitButtonExamples section="tap-target" /> }
export const Disabled = { render: () => <SplitButtonExamples section="disabled" /> }

const variants: SplitButtonVariant[] = [
  'default',
  'secondary',
  'outline',
  'ghost',
  'soft',
  'tertiary',
  'destructive',
  'link',
]

const PlayIcon = () => (
  <svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true" className="h-4 w-4">
    <path d="M8 5.6v12.8a1 1 0 0 0 1.53.85l10.2-6.4a1 1 0 0 0 0-1.7L9.53 4.75A1 1 0 0 0 8 5.6Z" />
  </svg>
)

function Sample({
  children = 'Save',
  actionDisabled,
  caretDisabled,
  loading,
  ...props
}: SplitButtonProps & { actionDisabled?: boolean; caretDisabled?: boolean; loading?: boolean }) {
  return (
    <SplitButton aria-label="Save" {...props}>
      <SplitButtonAction disabled={actionDisabled} loading={loading}>
        {children}
      </SplitButtonAction>
      <SplitButtonTrigger label="More save options" disabled={caretDisabled} />
      <SplitButtonMenu>
        <DropdownMenuItem>Save as draft</DropdownMenuItem>
        <DropdownMenuItem>Save a copy</DropdownMenuItem>
        <DropdownMenuSeparator />
        <DropdownMenuItem>Save as template</DropdownMenuItem>
      </SplitButtonMenu>
    </SplitButton>
  )
}

/** Every variant in every size and state, and an open menu. */
export const Everything = {
  render: () => (
    <div className="space-y-4">
      <div className="pb-32 ps-24">
        <Sample variant="outline" defaultOpen>
          Menu open
        </Sample>
      </div>
      {variants.map((variant) => (
        <div key={variant} className="flex flex-wrap items-center gap-4">
          <span className="w-24 text-sm text-muted-foreground">{variant}</span>
          <Sample variant={variant} size="xs" />
          <Sample variant={variant} size="sm" />
          <Sample variant={variant} />
          <Sample variant={variant} size="lg" />
          <SplitButton variant={variant} size="icon" aria-label="Run">
            <SplitButtonAction aria-label="Run">
              <PlayIcon />
            </SplitButtonAction>
            <SplitButtonTrigger label="More ways to run" />
          </SplitButton>
          <Sample variant={variant} loading />
          <Sample variant={variant} disabled />
          <Sample variant={variant} caretDisabled />
        </div>
      ))}
    </div>
  ),
}

/** Round ends, a clear gap for a divider and a wider caret, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="flex flex-wrap items-center gap-4"
      style={
        {
          '--rfr-split-button-radius': '9999px',
          '--rfr-split-button-ring': 'hsl(var(--foreground))',
          '--rfr-split-button-divider-bg': 'hsl(var(--background))',
          '--rfr-split-button-divider-width': '2px',
          '--rfr-split-button-caret-width': '3.25rem',
          '--rfr-split-button-caret-size': '1.25rem',
          '--rfr-split-button-caret-bg-open': 'transparent',
          '--rfr-button-height': '3rem',
          '--rfr-button-padding-x': '1.5rem',
          '--rfr-button-bg': 'hsl(var(--foreground))',
          '--rfr-button-bg-hover': 'hsl(var(--foreground) / 0.85)',
          '--rfr-button-fg': 'hsl(var(--background))',
        } as React.CSSProperties
      }
    >
      <Sample>Publish</Sample>
      <Sample variant="secondary">Save draft</Sample>
      <Sample variant="outline">Export</Sample>
    </div>
  ),
}
