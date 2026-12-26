import * as React from 'react'
import { InlineEditor } from '@refraction-ui/react-inline-editor'
import { InlineEditorExamples } from './examples'

const meta = { title: 'Chat & AI/InlineEditor' }
export default meta

const summary = 'The new dashboard loads quickly.\nFilters keep their state when you come back.'
const unbroken = 'https://example.com/reports/a-very-long-address-that-has-no-place-to-break-0123456789012345678901234567890123456789'

/** An editor that is being used when the page opens. */
function Editing({ value }: { value: string }) {
  const ref = React.useRef<HTMLDivElement>(null)
  React.useEffect(() => {
    if (!ref.current?.querySelector('textarea')) ref.current?.click()
  }, [])
  return <InlineEditor ref={ref} value={value} />
}

/** Both states, with much, little and no text, and with little room. */
export const Everything = {
  render: () => (
    <div className="space-y-6">
      <div className="grid grid-cols-3 items-start gap-4">
        <InlineEditor value={summary} />
        <InlineEditor value={unbroken} />
        <InlineEditor value="" />
        <InlineEditor value="" placeholder="Add notes" />
      </div>
      <div className="grid grid-cols-[2fr_1fr] items-start gap-4">
        <Editing value={summary} />
        <Editing value={unbroken} />
      </div>
    </div>
  ),
}

/** A brand's own editor, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="w-[36rem] space-y-4"
      style={{
        '--rfr-inline-editor-bg': 'hsl(var(--muted))',
        '--rfr-inline-editor-bg-hover': 'hsl(var(--accent))',
        '--rfr-inline-editor-border': 'transparent',
        '--rfr-inline-editor-border-hover': 'hsl(var(--foreground))',
        '--rfr-inline-editor-placeholder': 'hsl(var(--foreground))',
        '--rfr-inline-editor-divider-bg': 'hsl(var(--background))',
        '--rfr-inline-editor-border-width': '2px',
        '--rfr-inline-editor-radius': '1.25rem',
        '--rfr-inline-editor-padding-x': '1.25rem',
        '--rfr-inline-editor-padding-y': '1rem',
        '--rfr-inline-editor-font-size': '1rem',
        '--rfr-inline-editor-preview-bg': 'hsl(var(--muted))',
        '--rfr-inline-editor-action-radius': '9999px',
        '--rfr-inline-editor-shadow': 'none',
        '--rfr-button-radius': '9999px',
      } as React.CSSProperties}
    >
      <InlineEditor value="Tell us about your project" />
      <InlineEditor value="" placeholder="Tell us about yourself" />
      <Editing value="Tell us about your project" />
    </div>
  ),
}

export const Default = { render: () => <InlineEditorExamples section="basic" /> }
