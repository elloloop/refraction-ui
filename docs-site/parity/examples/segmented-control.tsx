import { Field } from '@refraction-ui/react-field'
import { SegmentedControl, SegmentedControlItem } from '@refraction-ui/react-segmented-control'
import { Mail, Plus } from '../icons'
import type { Examples } from '../main'

const column = 'flex w-80 max-w-full flex-col items-start gap-4'

const items = (names: string[]) =>
  names.map((name) => (
    <SegmentedControlItem key={name} value={name}>
      {name}
    </SegmentedControlItem>
  ))

const examples: Examples = {
  basic: () => (
    <div className={column}>
      <SegmentedControl aria-label="Period" defaultValue="Day">
        {items(['Day', 'Week', 'Month'])}
      </SegmentedControl>
    </div>
  ),
  none: () => (
    <div className={column}>
      <SegmentedControl aria-label="Period">{items(['Day', 'Week', 'Month'])}</SegmentedControl>
    </div>
  ),
  small: () => (
    <div className={column}>
      <SegmentedControl aria-label="View" size="sm" defaultValue="List">
        {items(['List', 'Grid'])}
      </SegmentedControl>
    </div>
  ),
  icons: () => (
    <div className={column}>
      <SegmentedControl aria-label="Kind" defaultValue="New">
        <SegmentedControlItem value="New">
          <Plus />
          New
        </SegmentedControlItem>
        <SegmentedControlItem value="Messages">
          <Mail />
          Messages
        </SegmentedControlItem>
      </SegmentedControl>
      <SegmentedControl aria-label="Short kind" size="sm" defaultValue="Add">
        <SegmentedControlItem value="Add" aria-label="Add">
          <Plus />
        </SegmentedControlItem>
        <SegmentedControlItem value="Post" aria-label="Post">
          <Mail />
        </SegmentedControlItem>
      </SegmentedControl>
    </div>
  ),
  disabled: () => (
    <div className={column}>
      <SegmentedControl aria-label="Layout" defaultValue="Table">
        <SegmentedControlItem value="Table">Table</SegmentedControlItem>
        <SegmentedControlItem value="Board" disabled>
          Board
        </SegmentedControlItem>
        <SegmentedControlItem value="Calendar">Calendar</SegmentedControlItem>
      </SegmentedControl>
    </div>
  ),
  many: () => (
    <div className={column}>
      <SegmentedControl aria-label="Month" defaultValue="January">
        {items(['January', 'February', 'March', 'April', 'May', 'June'])}
      </SegmentedControl>
    </div>
  ),
  field: () => (
    <div className="w-80 max-w-full">
      <Field label="Billing" hint="You can change it later.">
        <SegmentedControl defaultValue="Monthly">{items(['Monthly', 'Yearly'])}</SegmentedControl>
      </Field>
    </div>
  ),
  rtl: () => (
    <div dir="rtl" className={column}>
      <SegmentedControl aria-label="תקופה" defaultValue="יום">
        {items(['יום', 'שבוע', 'חודש'])}
      </SegmentedControl>
    </div>
  ),
}

export default examples
