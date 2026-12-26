import type * as React from 'react'
import { SortableList } from '@refraction-ui/react-sortable-list'
import { SortableListExamples } from './examples'

const meta = { title: 'Data Display/SortableList' }
export default meta

export const Basic = { render: () => <SortableListExamples section="basic" /> }
export const CustomRow = {
  render: () => <SortableListExamples section="custom-row" />,
}
export const KeyboardNote = {
  render: () => <SortableListExamples section="keyboard-note" />,
}
export const Disabled = { render: () => <SortableListExamples section="disabled" /> }

const long = 'A row whose text goes on for longer than the list is wide, and so has to run over two lines of it'

/** The list, a disabled one and one in a narrow column. */
export const Everything = {
  render: () => (
    <div className="grid items-start gap-6 md:grid-cols-2">
      <SortableList items={['First', 'Second', 'Third', long]} getKey={(item) => item} renderItem={(item) => item} />
      <SortableList items={['Cannot be moved', 'Nor can this']} getKey={(item) => item} renderItem={(item) => item} disabled />
      <div className="w-40">
        <SortableList items={['Narrow', 'And a longer one']} getKey={(item) => item} renderItem={(item) => item} />
      </div>
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="max-w-sm"
      style={{
        '--rfr-sortable-list-gap': '0.625rem',
        '--rfr-sortable-list-bg': 'hsl(var(--primary-soft))',
        '--rfr-sortable-list-fg': 'hsl(var(--primary-soft-foreground))',
        '--rfr-sortable-list-border-width': '0px',
        '--rfr-sortable-list-radius': '1.25rem',
        '--rfr-sortable-list-height': '3.5rem',
        '--rfr-sortable-list-padding-x': '1.25rem',
        '--rfr-sortable-list-font-size': '1rem',
        '--rfr-sortable-list-grip-fg': 'hsl(var(--primary))',
        '--rfr-sortable-list-grip-bg-hover': 'hsl(var(--background))',
      } as React.CSSProperties}
    >
      <SortableList items={['Welcome', 'Your team', 'Finish']} getKey={(item) => item} renderItem={(item) => item} />
    </div>
  ),
}
