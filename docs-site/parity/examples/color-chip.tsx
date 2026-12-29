import { ColorChip } from '@refraction-ui/react-color-chip'
import type { Examples } from '../main'

const nothing = () => {}
const row = 'flex flex-wrap items-center gap-3'
const categories = [1, 2, 3, 4, 5, 6, 7, 8] as const
const names = ['Design', 'Research', 'Ada Lovelace', 'Grace Hopper', 'Billing', 'Mobile', 'Alan Turing', 'Search']

const examples: Examples = {
  categories: () => (
    <div className={row}>
      {categories.map((category) => (
        <ColorChip key={category} label={`Category ${category}`} dot={category} />
      ))}
    </div>
  ),
  names: () => (
    <div className={row}>
      {names.map((name) => (
        <ColorChip key={name} label={name} />
      ))}
    </div>
  ),
  hints: () => (
    <div className={row}>
      <ColorChip label="Design" hint="4 open" />
      <ColorChip label="Mixed" dot={2} wash={5} />
      <ColorChip label="Research" hint="Ada Lovelace" onEdit={nothing} />
    </div>
  ),
  editable: () => (
    <div className="flex flex-wrap items-center gap-3 pt-16">
      <ColorChip label="Design" dot={1} onEdit={nothing} />
      <ColorChip label="Billing" dot={4} onEdit={nothing} editLabel="Change the Billing colour" />
      <ColorChip label="Search" dot={6} onEdit={nothing} editTooltip="Rename or recolour" />
    </div>
  ),
  long: () => (
    <div className="flex w-60">
      <ColorChip label="Everything that Grace Hopper wants to see before the release" hint="12 open" onEdit={nothing} />
    </div>
  ),
  rtl: () => (
    <div dir="rtl" className={row}>
      <ColorChip label="Design" hint="4 open" />
      <ColorChip label="Billing" onEdit={nothing} />
    </div>
  ),
}
export default examples
