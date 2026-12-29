import { RadioGroup, RadioItem } from '@refraction-ui/react-radio'
import type { Examples } from '../main'

// A circle with no words drawn: its name is read, not seen, and the row shows it.
const Rows = ({ names, ...group }: { names: string[] } & Omit<React.ComponentProps<typeof RadioGroup>, 'children'>) => (
  <RadioGroup {...group}>
    {names.map((name) => (
      <div key={name} className="flex items-start gap-1" style={{ fontSize: 14, lineHeight: '20px' }}>
        <RadioItem value={name}>
          <span className="sr-only">{name}</span>
        </RadioItem>
        <span aria-hidden="true">{name}</span>
      </div>
    ))}
  </RadioGroup>
)

const examples: Examples = {
  states: () => <Rows names={['Ada', 'Grace', 'Alan']} defaultValue="Ada" aria-label="Owner" />,
  disabled: () => <Rows names={['Off', 'On']} defaultValue="On" disabled aria-label="Power" />,
  invalid: () => <Rows names={['Yes', 'No']} aria-invalid aria-label="Answer" />,
  rtl: () => (
    <div dir="rtl" className="w-80">
      <Rows names={['עדה', 'גרייס']} defaultValue="עדה" aria-label="בעלים" />
    </div>
  ),
}
export default examples
