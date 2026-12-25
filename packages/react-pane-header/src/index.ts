export {
  PaneHeader,
  paneHeaderHeightStyle,
  type PaneHeaderProps,
  type PaneHeaderHeadingLevel,
  type PaneHeaderHeight,
} from './pane-header.js'

// Re-exported so consumers can share one height across side-by-side panes.
export {
  paneHeaderTokens,
  PANE_HEADER_HEIGHT_VAR,
  PANE_HEADER_DEFAULT_HEIGHT,
  paneHeaderTitleBlockVariants,
} from '@refraction-ui/pane-header'
