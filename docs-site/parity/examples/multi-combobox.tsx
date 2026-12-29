import { MultiCombobox, type MultiComboboxProps } from '@refraction-ui/react-multi-combobox'
import type { Examples } from '../main'

const people = [
  { value: 'ada', label: 'Ada Lovelace' },
  { value: 'grace', label: 'Grace Hopper' },
  { value: 'katherine', label: 'Katherine Johnson' },
  { value: 'margaret', label: 'Margaret Hamilton' },
  { value: 'annie', label: 'Annie Easley', disabled: true },
  { value: 'radia', label: 'Radia Perlman' },
  { value: 'long', label: 'Augusta Ada King, Countess of Lovelace and author of the first programme' },
]

const [ada, grace, katherine, margaret] = people
const long = people[6]

const People = ({ label, ...props }: { label: string } & Partial<MultiComboboxProps>) => (
  <MultiCombobox options={people} aria-label={label} placeholder="Add people" {...props} />
)

const column = 'flex w-80 flex-col gap-4'

const examples: Examples = {
  states: () => (
    <div className={column}>
      <People label="Reviewers" />
      <People label="Authors" defaultValue={[ada, grace]} />
      <People label="Invalid" aria-invalid />
      <People label="Disabled" defaultValue={[ada]} disabled />
    </div>
  ),
  wrapped: () => (
    <div className={column}>
      <People label="Team" defaultValue={[ada, grace, katherine, margaret]} />
      <People label="Long" defaultValue={[long]} />
    </div>
  ),
  full: () => (
    <div className={column}>
      <People label="Pair" defaultValue={[ada, grace]} max={2} />
    </div>
  ),
  loading: () => (
    <div className={column}>
      <People label="Searching" options={[]} loading />
    </div>
  ),
  create: () => (
    <div className={column}>
      <People label="Guests" onCreate={(query) => ({ value: query, label: query })} />
    </div>
  ),
  rtl: () => (
    <div dir="rtl" className={column}>
      <People label="Authors" defaultValue={[ada, grace]} />
    </div>
  ),
}
export default examples
