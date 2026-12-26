import type * as React from 'react'
import { Input } from '@refraction-ui/react-input'
import { MultiCombobox, type MultiComboboxOption } from '@refraction-ui/react-multi-combobox'
import { MultiComboboxExamples } from './examples'
import { OpenList } from './open-list'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Inputs/MultiCombobox' }
export default meta

export const Basic = { render: () => <MultiComboboxExamples section="basic" /> }
export const AsyncSearch = { render: () => <MultiComboboxExamples section="async" /> }
export const Creatable = { render: () => <MultiComboboxExamples section="creatable" /> }
export const Maximum = { render: () => <MultiComboboxExamples section="max" /> }
export const Controlled = { render: () => <MultiComboboxExamples section="controlled" /> }

const option = (label: string): MultiComboboxOption => ({ value: label, label })
const labels = ['Design', 'Research', 'Writing', 'Engineering', 'Support'].map(option)
const long = option('A label that is much longer than the room there is for it in this field')

/** Beside an Input, empty, chosen, over several lines, long, invalid, disabled, and the popup open. */
export const Everything = {
  render: () => (
    <div className="space-y-8">
      <div className="grid grid-cols-3 items-start gap-4">
        <Input aria-label="An input beside it" defaultValue="An input beside it" />
        <MultiCombobox aria-label="Empty" options={labels} placeholder="Add a label…" />
        <MultiCombobox aria-label="One" options={labels} defaultValue={labels.slice(0, 1)} />
        <MultiCombobox aria-label="Several lines" options={labels} defaultValue={labels} />
        <MultiCombobox aria-label="Long" options={labels} defaultValue={[long, labels[0]]} />
        <MultiCombobox aria-label="Long placeholder" options={labels} placeholder={long.label} />
        <MultiCombobox aria-label="Invalid" aria-invalid options={labels} placeholder="Pick at least one" />
        <MultiCombobox aria-label="Disabled" disabled options={labels} defaultValue={labels.slice(0, 2)} />
        <MultiCombobox aria-label="Disabled and empty" disabled options={labels} placeholder="Add a label…" />
      </div>
      <div className="grid grid-cols-3 items-start gap-4">
        <OpenList label="Labels" options={['Design', 'Research', { label: 'Writing', disabled: true }, 'Support']} chosen={['Design', 'Support']} highlighted="Support" />
        <OpenList label="People" avatars options={['Ada Lovelace', 'Alan Turing', 'Grace Hopper']} chosen={['Ada Lovelace']} highlighted="Alan Turing" />
        <OpenList label="Many" options={[long.label, ...labels.map(({ label }) => label)]} chosen={[long.label]} maxHeight="7rem" />
      </div>
    </div>
  ),
}

/** A brand's own multi-select combobox, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="grid w-[36rem] grid-cols-2 items-start gap-3"
      style={{
        '--rfr-multi-combobox-radius': '1.5rem',
        '--rfr-multi-combobox-height': '3rem',
        '--rfr-multi-combobox-padding-x': '1rem',
        '--rfr-multi-combobox-shadow': 'none',
        '--rfr-multi-combobox-chip-radius': '9999px',
        '--rfr-multi-combobox-chip-bg': 'hsl(var(--primary))',
        '--rfr-multi-combobox-chip-fg': 'hsl(var(--primary-foreground))',
        '--rfr-multi-combobox-icon-fg': 'hsl(var(--primary-foreground))',
        '--rfr-menu-radius': '1.5rem',
        '--rfr-menu-padding-x': '0.5rem',
        '--rfr-menu-padding-y': '0.5rem',
        '--rfr-menu-item-bg-active': 'hsl(var(--primary))',
        '--rfr-menu-item-fg-active': 'hsl(var(--primary-foreground))',
      } as React.CSSProperties}
    >
      <MultiCombobox aria-label="Labels" options={labels} defaultValue={labels.slice(0, 2)} />
      <OpenList label="Labels" options={['Design', 'Research', 'Writing']} chosen={['Design', 'Research']} highlighted="Writing" />
    </div>
  ),
}
