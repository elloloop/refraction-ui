import * as React from 'react'
import { Input } from '@refraction-ui/react-input'
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
  selectIconClass,
  selectTriggerVariants,
  selectValueClass,
  type SelectTriggerProps,
} from '@refraction-ui/react-select'
import { SelectExamples } from './examples'
import { OpenList } from './open-list'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Inputs/Select' }
export default meta

export const Basic = { render: () => <SelectExamples section="basic" /> }
export const Sizes = { render: () => <SelectExamples section="sizes" /> }
export const States = { render: () => <SelectExamples section="states" /> }

const Chevron = ({ className }: { className: string }) => (
  <svg className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
    <path d="m6 9 6 6 6-6" />
  </svg>
)

const longText = 'A choice that is much longer than the room there is for it in this field'
const months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December']
const sizes = ['sm', 'default', 'lg'] as const

/** A closed Select; what stands in the field is the label of its one option. */
function Field({ text, placeholder, disabled, ...trigger }: { text?: string; placeholder?: string } & SelectTriggerProps) {
  return (
    <Select defaultValue={text ? 'chosen' : undefined} placeholder={placeholder} disabled={disabled}>
      <SelectTrigger {...trigger}>
        <SelectValue>{text}</SelectValue>
      </SelectTrigger>
      <SelectContent>
        <SelectItem value="chosen">{text ?? 'An option'}</SelectItem>
      </SelectContent>
    </Select>
  )
}

/** The look of the trigger while its list is open. */
const OpenTrigger = ({ children }: { children: React.ReactNode }) => (
  <button type="button" className={selectTriggerVariants()} data-state="open">
    <span className={selectValueClass}>{children}</span>
    <Chevron className={selectIconClass} />
  </button>
)

/** A real Select that opens itself: its list opens at the choice. */
function OpensItself() {
  const ref = React.useRef<HTMLButtonElement>(null)
  React.useEffect(() => ref.current?.click(), [])
  return (
    <Select defaultValue="September">
      <SelectTrigger ref={ref} aria-label="Month">
        <SelectValue />
      </SelectTrigger>
      <SelectContent className="max-h-48">
        {months.map((month) => (
          <SelectItem key={month} value={month} disabled={month === 'August'}>{month}</SelectItem>
        ))}
      </SelectContent>
    </Select>
  )
}

/** Every size beside an Input, every state, and the list open. */
export const Everything = {
  render: () => (
    <div className="space-y-8">
      <div className="w-60 pb-48">
        <OpensItself />
      </div>
      {sizes.map((size) => (
        <div key={size} className="grid grid-cols-4 gap-4">
          <Input size={size} aria-label="An input beside it" defaultValue="An input beside it" />
          <Field size={size} aria-label="Empty" placeholder="Choose a fruit…" />
          <Field size={size} aria-label="Chosen" text="Apple" />
          <Field size={size} aria-label="Long choice" text={longText} />
          <Field size={size} aria-label="Long placeholder" placeholder={longText} />
          <Field size={size} aria-label="Invalid" aria-invalid text="Apple" />
          <Field size={size} aria-label="Invalid and empty" aria-invalid placeholder="Required" />
          <Field size={size} aria-label="Disabled" disabled text="Apple" />
        </div>
      ))}
      <div className="grid grid-cols-4 items-start gap-4">
        <div className="space-y-1">
          <OpenTrigger>Editor</OpenTrigger>
          <OpenList label="Roles" options={['Viewer', 'Commenter', 'Editor', { label: 'Owner', disabled: true }]} chosen="Editor" highlighted="Commenter" />
        </div>
        <OpenList label="Chosen and highlighted" options={['Small', 'Medium', 'Large']} chosen="Medium" highlighted="Medium" />
        <OpenList label="Long rows" options={[longText, 'A short one']} chosen={longText} highlighted="A short one" />
        <OpenList label="Months" options={months} chosen="March" className="max-h-40" />
      </div>
    </div>
  ),
}

/** A brand's own select, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="flex w-[36rem] items-start gap-3"
      style={{
        '--rfr-select-radius': '0px',
        '--rfr-select-height': '3rem',
        '--rfr-select-padding-x': '1rem',
        '--rfr-select-font-size': '1rem',
        '--rfr-select-border': 'hsl(var(--foreground))',
        '--rfr-select-border-width': '2px',
        '--rfr-select-icon-fg': 'hsl(var(--foreground))',
        '--rfr-select-shadow': 'none',
        '--rfr-menu-radius': '0px',
        '--rfr-menu-border': 'hsl(var(--foreground))',
        '--rfr-menu-border-width': '2px',
        '--rfr-menu-padding-x': '0px',
        '--rfr-menu-padding-y': '0px',
        '--rfr-menu-shadow': 'none',
        '--rfr-menu-item-height': '2.75rem',
        '--rfr-menu-item-padding-x': '1rem',
        '--rfr-menu-item-font-size': '1rem',
        '--rfr-menu-item-bg-active': 'hsl(var(--primary))',
        '--rfr-menu-item-fg-active': 'hsl(var(--primary-foreground))',
      } as React.CSSProperties}
    >
      <div className="w-1/2">
        <Field aria-label="Role" text="Editor" />
      </div>
      <OpenList label="Roles" options={['Viewer', 'Commenter', 'Editor']} chosen="Editor" highlighted="Commenter" className="w-1/2!" />
    </div>
  ),
}
