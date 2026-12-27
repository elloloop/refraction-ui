import { components, hrefOf as hrefOfComponent, searchTerms } from '../components/catalog'
import order from './families.json'
import { written } from './guides.generated'

/** What a screen can show, in the order it is offered. */
export type ScreenState = 'ready' | 'loading' | 'empty' | 'error' | 'read-only'

/** The fields of a `guide.md`. */
export interface Guide {
  id: string
  title: string
  /** A layout is about one kind of screen and has its code. A rule is about arranging a product. */
  kind: 'layout' | 'rule'
  summary: string
  synonyms: string[]
  components: string[]
  related: string[]
  /** Only a layout has a screen to show. */
  states?: ScreenState[]
}

/** How much room a layout takes in the gallery, and what it shows there. */
export type TileSize = 'plain' | 'phone' | 'wide' | 'lead'

export interface Layout extends Guide {
  states: ScreenState[]
  size: TileSize
}

export interface Family {
  id: string
  name: string
  about: string
  /** Which chart colour of the theme lights its tiles. */
  tint: number
  layouts: Layout[]
}

const byId = new Map(written.map((guide) => [guide.id, guide]))

export const guideOf = (id: string) => byId.get(id)

// scripts/guide-map.mjs has made sure that each of these has its guide.
export const families: Family[] = order.families.map((family) => ({
  ...family,
  layouts: family.layouts.map(
    ({ id, size = 'plain' }: { id: string; size?: string }) => ({ ...byId.get(id)!, size }) as Layout,
  ),
}))

export const layouts = families.flatMap((family) => family.layouts)

export const rules: Guide[] = order.rules.map((id) => byId.get(id)!)

/** Every guide in reading order: the layouts by family, then the rules. */
export const guides: Guide[] = [...layouts, ...rules]

export const hrefOf = ({ id }: Pick<Guide, 'id'>) => `/layouts/${id}/`

/** The screen alone, in the state it is asked for. */
export const screenHrefOf = ({ id }: Pick<Guide, 'id'>, state: ScreenState = 'ready') =>
  `/layouts/${id}/view/${state === 'ready' ? '' : `?state=${state}`}`

/** A guide with its family, and the ones before and after it. */
export function placeOf(id: string) {
  const index = guides.findIndex((guide) => guide.id === id)
  if (index < 0) return undefined
  return {
    guide: guides[index],
    family: families.find((family) => family.layouts.some((layout) => layout.id === id)),
    previous: guides[index - 1] as Guide | undefined,
    next: guides[index + 1] as Guide | undefined,
  }
}

/** The pages that are not called what their component is. */
const pageOf: Record<string, string> = { sidebar: 'sidebar-component' }

const bySlug = new Map(components.map((component) => [component.slug, component]))

/** What a guide calls a component, as `date-picker` or `DatePicker`, and its page if it has one. */
export function componentLink(name: string) {
  const id = name.replace(/([a-z0-9])([A-Z])/g, '$1-$2').toLowerCase()
  const component = bySlug.get(pageOf[id] ?? id)
  return component && { name: component.name, href: hrefOfComponent(component) }
}

/** Best matches first: a title before another word for it, and that before the summary. */
export function searchGuides(query: string): Guide[] {
  const terms = searchTerms(query)
  if (!terms.length) return []
  const wordsOf = (text: string) => text.toLowerCase().split(/[^a-z0-9]+/)
  return guides
    .flatMap((guide) => {
      const places = [wordsOf(guide.title), guide.synonyms.flatMap(wordsOf), wordsOf(guide.summary)]
      const ranks = terms.map((term) => places.findIndex((words) => words.some((word) => word.startsWith(term))))
      return ranks.includes(-1) ? [] : [{ guide, rank: ranks.reduce((sum, rank) => sum + rank, 0) }]
    })
    .sort((a, b) => a.rank - b.rank)
    .map(({ guide }) => guide)
}
