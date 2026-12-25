import { SegmentedControl, SegmentedControlItem } from '@refraction-ui/react-segmented-control'

/** With none chosen, Tab stops at the first item that can be. */
export const noneChosen = (
  <SegmentedControl aria-label="Delivery">
    <SegmentedControlItem value="today" disabled>
      Today
    </SegmentedControlItem>
    <SegmentedControlItem value="tomorrow">Tomorrow</SegmentedControlItem>
    <SegmentedControlItem value="later">Later</SegmentedControlItem>
  </SegmentedControl>
)
