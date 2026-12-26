// Types
export type {
  BaseProps,
  AccessibilityProps,
  ThemeProps,
  CompositionProps,
  DataAttributes,
} from './types.js'

export type {
  Size,
  Variant,
  Orientation,
  Side,
  Align,
  DataState,
} from './variants.js'

export type {
  TokenContract,
  TokenDefinition,
} from './tokens.js'

export type {
  KeyboardKey,
  KeyboardHandlerMap,
} from './keyboard.js'

export type {
  MachineConfig,
  Machine,
} from './state-machine.js'

export type {
  FocusTrapConfig,
  FocusTrap,
} from './focus-trap.js'

export type {
  LiveRegionConfig,
  LiveRegion,
} from './live-region.js'

export type {
  EngineAdapter,
} from './engine-adapter.js'

export type {
  SkipLinkProps,
} from './skip-link.js'

export type {
  Placement,
  PlacementInput,
} from './placement.js'

export type { ListPlacement, OpenListOptions } from './list.js'

export type { ChoiceMoveOptions } from './choice.js'

export type { CodeToken, CodeTokenKind } from './highlight-code.js'

export type {
  DevFeedbackRecord,
  DevFeedbackSink,
} from './dev-feedback.js'

export type {
  LibraryFramework,
  LibraryOriginErrorInput,
  LibraryOriginEnvelope,
  LibraryOriginIdentity,
} from './library-origin-error.js'

// Functions
export { mergeAriaProps, generateId, resetIdCounter } from './aria.js'
export { Keys, createKeyboardHandler } from './keyboard.js'
export { createMachine } from './state-machine.js'
export { cn } from './cn.js'
export { formatBytes } from './format-bytes.js'
export { cva } from './cva.js'
export { FOCUSABLE_SELECTOR, getFocusableElements, createFocusTrap } from './focus-trap.js'
export { createLiveRegion } from './live-region.js'
export { prefersReducedMotion, getAnimationDuration } from './motion.js'
export { createSkipLink } from './skip-link.js'
export { touchTextClass } from './touch-text.js'
export { directionOf, placeBeside, type Direction } from './placement.js'
export { computeListPlacement, openList } from './list.js'
export { nextChoice } from './choice.js'
export {
  devWarn,
  devError,
  setDevFeedbackSink,
  resetDevFeedback,
} from './dev-feedback.js'
export {
  libraryOriginError,
  libraryOriginEnvelope,
  stackFingerprint,
  isLibraryOriginError,
  captureLibraryOriginError,
} from './library-origin-error.js'
export { REDACTED, isSecretParameter, scrubUrl, scrubPath, scrubText } from './scrub.js'

export { isWithinPath } from './path.js'

export { returnMenuFocus } from './menu-focus.js'

export { lockScroll } from './scroll-lock.js'

export { keepInVisibleArea } from './visible-area.js'

export { highlightCode, codeTokenClass } from './highlight-code.js'

export { copyText } from './copy-text.js'

export { headingTag, type HeadingTag } from './heading.js'

export { getInitials } from './initials.js'

export { formatClockTime } from './clock-time.js'

export { axisTextWidth, fittingLabels } from './axis-labels.js'

export { areaFade, type AreaFadeStop } from './area-fade.js'
