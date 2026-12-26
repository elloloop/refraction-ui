import type * as React from 'react'
import { Input } from '@refraction-ui/react-input'
import { NativeSelect, type NativeSelectProps } from '@refraction-ui/react-native-select'
import { NativeSelectExamples } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Inputs/NativeSelect' }
export default meta

export const Basic = { render: () => <NativeSelectExamples section="basic" /> }
export const Sizes = { render: () => <NativeSelectExamples section="sizes" /> }
export const States = { render: () => <NativeSelectExamples section="states" /> }

const longText = 'A choice that is much longer than the room there is for it in this field'
const sizes = ['sm', 'default', 'lg'] as const

const Field = ({ text, ...props }: { text: string } & NativeSelectProps) => (
  <NativeSelect containerClassName="w-full" {...props}>
    <option>{text}</option>
    <option>Another option</option>
  </NativeSelect>
)

/** Every size beside an Input, in every state. */
export const Everything = {
  render: () => (
    <div className="space-y-6">
      {sizes.map((size) => (
        <div key={size} className="grid grid-cols-3 gap-4">
          <Input size={size} aria-label="An input beside it" defaultValue="An input beside it" />
          <Field size={size} aria-label="Chosen" text="Open" />
          <Field size={size} aria-label="Long choice" text={longText} />
          <Field size={size} aria-label="Invalid" aria-invalid text="Pick one" />
          <Field size={size} aria-label="Disabled" disabled text="Closed" />
          <div className="flex items-center gap-2 text-sm text-foreground">
            In a sentence
            <Field size={size} aria-label="As wide as its options" containerClassName="" text="Open" />
          </div>
        </div>
      ))}
    </div>
  ),
}

/** A brand's own native select, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="flex w-[36rem] gap-3"
      style={{
        '--rfr-native-select-radius': '9999px',
        '--rfr-native-select-height': '3rem',
        '--rfr-native-select-padding-x': '1.25rem',
        '--rfr-native-select-bg': 'hsl(var(--primary))',
        '--rfr-native-select-fg': 'hsl(var(--primary-foreground))',
        '--rfr-native-select-icon-fg': 'hsl(var(--primary-foreground))',
        '--rfr-native-select-border': 'transparent',
        '--rfr-native-select-border-hover': 'hsl(var(--foreground))',
        '--rfr-native-select-shadow': 'none',
      } as React.CSSProperties}
    >
      <Field aria-label="Status" text="In progress" />
      <Field aria-label="Priority" text="High" />
    </div>
  ),
}
