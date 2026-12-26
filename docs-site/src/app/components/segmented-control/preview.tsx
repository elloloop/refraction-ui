import { SegmentedControl, SegmentedControlItem } from '@refraction-ui/react-segmented-control'
import { GridIcon, ListIcon } from './icons'

/** What the components page shows for Segmented Control. */
export default function Preview() {
  return (
    <div className="flex flex-col items-center gap-4">
      <SegmentedControl aria-label="Range" defaultValue="week">
        <SegmentedControlItem value="day">Day</SegmentedControlItem>
        <SegmentedControlItem value="week">Week</SegmentedControlItem>
        <SegmentedControlItem value="month">Month</SegmentedControlItem>
      </SegmentedControl>
      <SegmentedControl aria-label="Layout" defaultValue="grid" size="sm">
        <SegmentedControlItem value="list"><ListIcon />List</SegmentedControlItem>
        <SegmentedControlItem value="grid"><GridIcon />Grid</SegmentedControlItem>
      </SegmentedControl>
    </div>
  )
}
