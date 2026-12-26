/**
 * @refraction-ui/carousel — headless "carousel" store.
 *
 * Honest note: despite the name, this store is that of an expand/collapse
 * panel set (an accordion in disguise), which is what the types `single` and
 * `multiple` of a carousel are. The state machine is therefore shared with
 * `@refraction-ui/accordion` rather than duplicated. The pages that slide from
 * side to side, its type `slides`, are in `slides.ts`.
 */
import {
  createAccordion,
  isItemOpen,
  type AccordionAPI,
  type AccordionConfig,
  type AccordionState,
  type AccordionType,
  type AccordionValue,
} from '@refraction-ui/accordion'

/** Expansion mode of the panels: one item open at a time, or any number. */
export type CarouselType = AccordionType

/** Open item id (`single`) or ids (`multiple`). */
export type CarouselValue = AccordionValue

/** Options for {@link createCarousel}. Mirrors {@link AccordionConfig}. */
export interface CarouselConfig extends AccordionConfig {}

/** Snapshot of the store. Returned by `getState()`; treat as immutable. */
export interface CarouselState extends AccordionState {}

/** The framework-agnostic store. React/Astro adapters wrap this. */
export type CarouselAPI = AccordionAPI

/**
 * createCarousel — headless expand/collapse panel store. This is the
 * accordion state machine under the carousel name; see the package note.
 */
export function createCarousel(config: CarouselConfig = {}): CarouselAPI {
  return createAccordion(config)
}

/** Pure open-state check shared by every adapter. */
export { isItemOpen }
