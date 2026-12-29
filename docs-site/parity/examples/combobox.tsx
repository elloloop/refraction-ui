import {
  Combobox,
  ComboboxContent,
  ComboboxField,
  ComboboxTrigger,
  type ComboboxTriggerProps,
} from '@refraction-ui/react-combobox'
import type { Examples } from '../main'

const cities = [
  { value: 'amsterdam', label: 'Amsterdam' },
  { value: 'barcelona', label: 'Barcelona' },
  { value: 'copenhagen', label: 'Copenhagen' },
  { value: 'dublin', label: 'Dublin' },
  { value: 'edinburgh', label: 'Edinburgh' },
  { value: 'florence', label: 'Florence' },
  { value: 'geneva', label: 'Geneva', disabled: true },
  { value: 'helsinki', label: 'Helsinki' },
  { value: 'lisbon', label: 'Lisbon' },
  { value: 'prague', label: 'Prague' },
  { value: 'stockholm', label: 'Stockholm' },
  { value: 'long', label: 'Llanfair on the northern shore of the long winding river' },
]

const City = ({ label, chosen, disabled, ...trigger }: { label: string; chosen?: string } & ComboboxTriggerProps) => (
  <Combobox options={cities} defaultValue={chosen} disabled={disabled}>
    <ComboboxTrigger aria-label={label} placeholder="Choose a city" {...trigger} />
    <ComboboxContent />
  </Combobox>
)

const Typed = ({ label, chosen, disabled, invalid }: { label: string; chosen?: string; disabled?: boolean; invalid?: boolean }) => (
  <Combobox options={cities} defaultValue={chosen} disabled={disabled}>
    <ComboboxField aria-label={label} placeholder="Search cities…" aria-invalid={invalid || undefined} />
    <ComboboxContent />
  </Combobox>
)

const column = 'flex w-60 flex-col gap-4'

const examples: Examples = {
  states: () => (
    <div className={column}>
      <City label="City" />
      <City label="Home" chosen="dublin" />
      <City label="Long" chosen="long" />
      <City label="Invalid" aria-invalid />
      <City label="Disabled" chosen="dublin" disabled />
    </div>
  ),
  sizes: () => (
    <div className={column}>
      <City label="Small" size="sm" chosen="lisbon" />
      <City label="Default" chosen="lisbon" />
      <City label="Large" size="lg" chosen="lisbon" />
    </div>
  ),
  field: () => (
    <div className={column}>
      <Typed label="Destination" />
      <Typed label="Origin" chosen="prague" />
      <Typed label="Wrong" invalid />
      <Typed label="Closed" chosen="prague" disabled />
    </div>
  ),
  rtl: () => (
    <div dir="rtl" className={column}>
      <City label="City" />
      <City label="Home" chosen="dublin" />
      <Typed label="Origin" chosen="prague" />
    </div>
  ),
}
export default examples
