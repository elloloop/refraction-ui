import { Checklist } from '@refraction-ui/react-checklist'
import type { Examples } from '../main'

const examples: Examples = {
  states: () => (
    <div className="w-80 max-w-full">
      <Checklist
        aria-label="Setup"
        defaultItems={[
          { id: '1', label: 'Create a project', checked: true },
          { id: '2', label: 'Invite your team', description: 'They get a letter with a link.' },
          { id: '3', label: 'Choose a theme' },
        ]}
      />
    </div>
  ),
  progress: () => (
    <div className="w-80 max-w-full">
      <Checklist
        aria-label="Report"
        showProgress
        defaultItems={[
          { id: '1', label: 'Outline', checked: true },
          { id: '2', label: 'Draft' },
          { id: '3', label: 'Review', checked: true, description: 'Two readers.' },
        ]}
      />
    </div>
  ),
  disabled: () => (
    <div className="w-80 max-w-full">
      <Checklist
        aria-label="Forms"
        showProgress
        defaultItems={[
          { id: '1', label: 'Sign the form', disabled: true },
          { id: '2', label: 'Send the form', checked: true, disabled: true, description: 'Sent on 3 March.' },
          { id: '3', label: 'File a copy' },
        ]}
      />
    </div>
  ),
  long: () => (
    <div className="w-80 max-w-full">
      <Checklist
        aria-label="Long"
        defaultItems={[
          {
            id: '1',
            label: 'A label that is much longer than the room there is for it in one line of this list',
            description: 'And a description that also runs on over more than one line, to show how the two sit under each other.',
          },
          {
            id: '2',
            label: 'A finished task with a label so long that the line through it goes over two lines',
            checked: true,
          },
        ]}
      />
    </div>
  ),
  empty: () => (
    <div className="w-80 max-w-full">
      <Checklist aria-label="Nothing" showProgress defaultItems={[]} />
    </div>
  ),
  rtl: () => (
    <div dir="rtl" className="w-80 max-w-full">
      <Checklist
        aria-label="רשימה"
        showProgress
        defaultItems={[
          { id: '1', label: 'ליצור פרויקט', checked: true },
          { id: '2', label: 'להזמין את הצוות', description: 'הם יקבלו מכתב.' },
        ]}
      />
    </div>
  ),
}
export default examples
