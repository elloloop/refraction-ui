export {
  SegmentedControl,
  SegmentedControlItem,
  type SegmentedControlProps,
  type SegmentedControlItemProps,
  type SegmentedControlSize,
} from './segmented-control.js'

// Re-export headless core for convenience
export {
  createSegmentedControl,
  getNextSegmentIndex,
  segmentedControlVariants,
  segmentedControlItemVariants,
  segmentedControlTokens,
  type SegmentedControlValue,
} from '@refraction-ui/segmented-control'
