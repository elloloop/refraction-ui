import catalog from './catalog.json'

/** Which drawing a tile shows until its component has a preview. */
export type SketchKind =
  | 'audio'
  | 'badge'
  | 'board'
  | 'button'
  | 'calendar'
  | 'call'
  | 'canvas'
  | 'card'
  | 'chart'
  | 'choice'
  | 'code'
  | 'dialog'
  | 'field'
  | 'gauge'
  | 'list'
  | 'media'
  | 'menu'
  | 'message'
  | 'nav'
  | 'note'
  | 'people'
  | 'picker'
  | 'shell'
  | 'steps'
  | 'table'
  | 'text'
  | 'toast'
  | 'tooltip'

export interface CatalogComponent {
  slug: string
  name: string
  about: string
  /** Other words people look for it by. */
  also: string[]
  /** `lead` opens its category in a large tile, `wide` takes two columns. */
  size?: 'lead' | 'wide'
  sketch: SketchKind
  /** Which chart colour of the theme lights its tile: that of its category. */
  tint: number
}

export interface CatalogCategory {
  id: string
  name: string
  /** The name where there is little room. */
  short: string
  about: string
  components: CatalogComponent[]
}

/** The chart colours, in an order in which neighbours are easy to tell apart. */
const tints = [1, 5, 3, 4, 2]

type Written = Omit<CatalogCategory, 'components'> & { components: Omit<CatalogComponent, 'tint'>[] }

export const categories: CatalogCategory[] = (catalog as Written[]).map((category, i) => ({
  ...category,
  components: category.components.map((component) => ({ ...component, tint: tints[i % tints.length] })),
}))

export const components = categories.flatMap((category) => category.components)

export const hrefOf = (component: CatalogComponent) => `/components/${component.slug}/`

/** A component with its category and the ones before and after it. */
export function placeOf(slug: string) {
  const index = components.findIndex((component) => component.slug === slug)
  if (index < 0) return undefined
  const component = components[index]
  return {
    component,
    category: categories.find((category) => category.components.includes(component))!,
    previous: components[index - 1],
    next: components[index + 1],
  }
}

export interface CatalogMatch {
  component: CatalogComponent
  category: CatalogCategory
  /** The word that matched when neither the name nor the description shows it. */
  because?: string
}

const plain = (text: string) =>
  text
    .toLowerCase()
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')

const small = new Set(['a', 'an', 'and', 'for', 'in', 'of', 'on', 'or', 'the', 'to', 'with'])

/** The words that say something: "pick a date" looks for "pick" and "date". */
export function searchTerms(query: string) {
  const words = plain(query).split(/[\s-]+/).filter(Boolean)
  const telling = words.filter((word) => !small.has(word))
  return telling.length ? telling : words
}

/** Best matches first: a name before another word for it, and that before a description. */
export function searchCatalog(query: string): CatalogMatch[] {
  const terms = searchTerms(query)
  if (!terms.length) return []
  const joined = terms.join('')

  const found: (CatalogMatch & { rank: number })[] = []
  for (const category of categories) {
    for (const component of category.components) {
      const name = plain(component.name)
      const words = name.split(/[\s-]+/)
      const about = plain(component.about)
      let rank = 0
      let because: string | undefined
      let hit = true

      for (const term of terms) {
        const also = component.also.find((word) => plain(word).split(/[\s-]+/).some((part) => part.startsWith(term)))
        if (name.startsWith(term)) rank += 0
        else if (words.some((word) => word.startsWith(term))) rank += 1
        else if (name.includes(term)) rank += 2
        else if (also) {
          rank += 3
          because = also
        } else if (about.split(/[^a-z0-9@/]+/).some((word) => word.startsWith(term))) rank += 4
        else if (plain(category.name).split(' ').some((word) => word.startsWith(term))) {
          rank += 5
          because = category.name
        } else hit = false
      }
      // "dropdownmenu" and "icon-button" find what is written with a space.
      if (!hit && words.join('').includes(joined)) hit = true
      if (hit) found.push({ component, category, because, rank })
    }
  }
  return found.sort((a, b) => a.rank - b.rank).map(({ rank: _rank, ...match }) => match)
}
