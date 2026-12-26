import type * as React from 'react'
import { Checklist } from '@refraction-ui/react-checklist'
import { ChecklistExamples } from './examples'

const meta = { title: 'Data Display/Checklist' }
export default meta

export const Basic = { render: () => <ChecklistExamples section="basic" /> }
export const WithProgress = {
  render: () => <ChecklistExamples section="progress" />,
}
export const WithDescriptions = {
  render: () => <ChecklistExamples section="descriptions" />,
}

const items = [
  { id: 'brief', label: 'Write the brief', checked: true },
  { id: 'venue', label: 'Book the venue', description: 'Two rooms, with a screen in each.', checked: true },
  { id: 'invite', label: 'Send the invitations', description: 'To everyone who signed up last year and to this year\'s speakers.' },
  { id: 'long', label: 'Ask each speaker for a title, a short summary, a photo and whether they need anything special on the day' },
  { id: 'badges', label: 'Print the badges' },
]

/** Ticked and not, with and without a description, and a label over more lines. */
export const Everything = {
  render: () => (
    <div className="w-96">
      <Checklist defaultItems={items} showProgress />
    </div>
  ),
}

/** One item that waits for another, and a list that nobody can change. */
export const Disabled = {
  render: () => (
    <div className="grid w-96 gap-6">
      <Checklist defaultItems={items.map((item) => ({ ...item, disabled: item.id === 'badges' }))} aria-label="One off" />
      <Checklist defaultItems={items} aria-label="All off" disabled />
    </div>
  ),
}

/** A brand's own checklist, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="w-96"
      style={{
        '--rfr-checklist-gap': '0',
        '--rfr-checklist-item-radius': '0px',
        '--rfr-checklist-item-gap': '0.875rem',
        '--rfr-checklist-item-padding-y': '0.75rem',
        '--rfr-checklist-font-size': '1rem',
        '--rfr-checklist-font-weight': '400',
        '--rfr-checklist-box-size': '1.25rem',
        '--rfr-checklist-box-radius': 'var(--radius-pill, 9999px)',
        '--rfr-checklist-box-bg-checked': 'hsl(var(--success))',
        '--rfr-checklist-box-fg': 'hsl(var(--success-foreground))',
      } as React.CSSProperties}
    >
      <Checklist defaultItems={items.slice(0, 3)} showProgress />
    </div>
  ),
}
