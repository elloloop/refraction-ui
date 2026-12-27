import type { Severity } from '../check/rules.js'
import { CliError } from '../io.js'
import { count } from '../text.js'
import { contrast, flattenLayers, hex, over } from './color.js'
import type { Destination, Facts, Navigation, Seen, TextOnPage } from './facts.js'

/** What a rule saw. `like` is the same for faults that one change is likely to mend. */
interface Fault extends Seen {
  measured: number
  message: string
  like?: string
}

interface Rule {
  severity: Severity
  /** What is wrong, in the words the report uses. */
  about: string
  /** The one for `refraction guide` that says how to arrange it instead. */
  guide: string
  find: (facts: Facts) => Fault[]
}

/** Every rule, the worst first. An error is something a person cannot read or use; a warning is a poor arrangement. */
export const RULES = {
  'sideways-scroll': { severity: 'error', guide: 'small-screens', about: 'The page is wider than the window.', find: findSideways },
  'text-overflow': { severity: 'error', guide: 'small-screens', about: 'Text is wider than what it is in.', find: findOverflow },
  'low-contrast': { severity: 'error', guide: 'hierarchy-and-spacing', about: 'Text is hard to read on its background.', find: findLowContrast },
  'unnamed-control': { severity: 'error', guide: 'actions', about: 'A control has no name for a screen reader to say.', find: findNameless },
  'small-target': { severity: 'error', guide: 'small-screens', about: 'A control is too small to hit, and too close to the next.', find: findSmallTargets },
  'table-header': { severity: 'error', guide: 'showing-data', about: 'A table does not say what its columns are.', find: findBareTables },
  'one-h1': { severity: 'warning', guide: 'hierarchy-and-spacing', about: 'A page has exactly one h1, its title.', find: findTitles },
  'heading-order': { severity: 'warning', guide: 'hierarchy-and-spacing', about: 'A heading level is skipped.', find: findSkippedLevels },
  'main-landmark': { severity: 'warning', guide: 'app-frame', about: 'A page has exactly one main landmark, around its content.', find: findMains },
  'main-actions': { severity: 'warning', guide: 'actions', about: 'Several buttons in one place are filled with the main colour.', find: findMainActions },
  'navigation-size': { severity: 'warning', guide: 'product-structure', about: 'The navigation has too many destinations to take in at once.', find: findLongNavigation },
  'navigation-current': { severity: 'warning', guide: 'navigation', about: 'The navigation does not say where you are.', find: findLostNavigation },
  'nested-cards': { severity: 'warning', guide: 'hierarchy-and-spacing', about: 'A card is inside another card.', find: findNestedCards },
  'stacked-dialogs': { severity: 'warning', guide: 'page-tab-dialog', about: 'A dialog is open over another dialog.', find: findStackedDialogs },
  'uneven-row': { severity: 'warning', guide: 'hierarchy-and-spacing', about: 'Controls beside each other have different heights.', find: findUnevenRows },
  'long-lines': { severity: 'warning', guide: 'hierarchy-and-spacing', about: 'Lines of text are too long to follow.', find: findLongLines },
  'small-text': { severity: 'warning', guide: 'hierarchy-and-spacing', about: 'Text to read is too small.', find: findSmallText },
  'touch-target': { severity: 'warning', guide: 'small-screens', about: 'A control is too small for a finger.', find: findSmallTouchTargets },
} as const satisfies Record<string, Rule>

export type RuleName = keyof typeof RULES

export interface Finding extends Seen {
  rule: RuleName
  severity: Severity
  measured: number
  message: string
  guide: string
  /** How many others have the same fault and are not listed. */
  alike: number
}

export function ruleNamed(name: string): RuleName {
  if (Object.hasOwn(RULES, name)) return name as RuleName
  throw new CliError(`There is no rule called ${name}.`, `The rules are ${Object.keys(RULES).join(', ')}.`)
}

/** Everything that is wrong, in the order of the rules and then of the page. Faults that are alike are one finding, unless `each` is set. */
export function judge(facts: Facts, { only, each = false }: { only?: RuleName[]; each?: boolean } = {}): Finding[] {
  const names = (Object.keys(RULES) as RuleName[]).filter((name) => !only || only.includes(name))
  return names.flatMap((rule) => {
    const { severity, guide, find } = RULES[rule]
    const alike = new Map<string, Finding>()
    return find(facts).flatMap(({ like, ...fault }): Finding[] => {
      const first = like === undefined || each ? undefined : alike.get(like)
      if (first) {
        first.alike++
        return []
      }
      const finding = { rule, severity, guide, ...fault, alike: 0 }
      if (like !== undefined) alike.set(like, finding)
      return [finding]
    })
  })
}

const NAMES_LISTED = 3

function listed(names: string[]): string {
  const more = names.length - NAMES_LISTED
  return `${names.slice(0, NAMES_LISTED).join(', ')}${more > 0 ? ` and ${more} more` : ''}`
}

const kindOf = ({ element }: Seen) => element.split(' ')[0]
const at = ({ x, y }: Seen['box']) => `@${x},${y}`

function findSideways({ sideways }: Facts): Fault[] {
  return sideways.map(({ element, box, width, content, widest }) => ({
    element,
    box,
    measured: content - width,
    message: `Its content is ${content} px wide and it has ${width} px.${widest ? ` ${widest.element} ${at(widest.box)} reaches furthest.` : ''}`,
  }))
}

function findOverflow({ texts }: Facts): Fault[] {
  return texts.flatMap(({ element, box, overflow }): Fault[] => {
    if (!overflow) return []
    const { by, of, cut } = overflow
    return [{ element, box, measured: by, message: cut ? `${by} px of it are cut off by ${of}.` : `It reaches ${by} px out of ${of}.`, like: `${kindOf({ element, box })} ${cut}` }]
  })
}

/** WCAG 2 AA, 1.4.3. */
const CONTRAST = 4.5
const LARGE_TEXT_CONTRAST = 3
const LARGE_TEXT_PX = 24
const LARGE_BOLD_TEXT_PX = 18.66
const BOLD = 700
/** A colour is rounded to 8 bits before it is measured, which can move the ratio this much. */
const ROUNDING = 0.005

function findLowContrast({ texts }: Facts): Fault[] {
  return texts.flatMap(({ element, box, size, weight, paint }): Fault[] => {
    if (!paint) return []
    const background = flattenLayers(paint.behind)
    const color = over(paint.color, background)
    const ratio = contrast(color, background)
    const needed = isLarge({ size, weight }) ? LARGE_TEXT_CONTRAST : CONTRAST
    if (ratio >= needed - ROUNDING) return []
    // Rounded down, so that a ratio that falls short never reads as one that does not.
    const measured = Math.floor(ratio * 100) / 100
    const colors = `${hex(color)} on ${hex(background)}`
    return [{ element, box, measured, message: `${colors} is ${measured}:1, and ${size} px text needs ${needed}:1.`, like: `${colors} ${needed}` }]
  })
}

function isLarge({ size, weight }: Pick<TextOnPage, 'size' | 'weight'>): boolean {
  return size >= LARGE_TEXT_PX || (size >= LARGE_BOLD_TEXT_PX && weight >= BOLD)
}

function findNameless({ nameless }: Facts): Fault[] {
  return nameless.map((seen) => ({ ...seen, measured: 0, message: 'It has no text and no label.', like: kindOf(seen) }))
}

/** WCAG 2.2 AA, 2.5.8. */
const TARGET_PX = 24
/** WCAG 2.2 AAA, 2.5.5, and what phones ask of their own apps. */
const TOUCH_TARGET_PX = 44

type Target = Facts['targets'][number]
type Area = Target['area']

const smallerSide = ({ width, height }: Area) => Math.min(width, height)
const holds = (outer: Area, inner: Area) => outer.x <= inner.x && outer.y <= inner.y && outer.x + outer.width >= inner.x + inner.width && outer.y + outer.height >= inner.y + inner.height

/** From the middle of one area to the nearest point of another. */
function distance(from: Area, to: Area): number {
  const [x, y] = [from.x + from.width / 2, from.y + from.height / 2]
  return Math.hypot(Math.max(to.x - x, 0, x - (to.x + to.width)), Math.max(to.y - y, 0, y - (to.y + to.height)))
}

/** WCAG lets a small target pass when a circle of 24 px around it meets no other, nor another small one's circle. */
function isCrowded(target: Target, others: Target[]): boolean {
  return others.some((other) => {
    if (other === target || holds(other.area, target.area) || holds(target.area, other.area)) return false
    if (distance(target.area, other.area) < TARGET_PX / 2) return true
    const middle = { x: other.area.x + other.area.width / 2, y: other.area.y + other.area.height / 2, width: 0, height: 0 }
    return smallerSide(other.area) < TARGET_PX && distance(target.area, middle) < TARGET_PX
  })
}

function isHardToHit(target: Target, targets: Target[]): boolean {
  return !target.inSentence && smallerSide(target.area) < TARGET_PX && isCrowded(target, targets)
}

function findSmallTargets({ targets }: Facts): Fault[] {
  return targets.filter((target) => isHardToHit(target, targets)).map((target) => tooSmall(target, TARGET_PX))
}

function findSmallTouchTargets({ touch, targets }: Facts): Fault[] {
  if (!touch) return []
  // What the rule above reports already needs no second mention.
  const small = targets.filter((target) => !target.inSentence && smallerSide(target.area) < TOUCH_TARGET_PX && !isHardToHit(target, targets))
  return small.map((target) => tooSmall(target, TOUCH_TARGET_PX))
}

function tooSmall({ element, box, area }: Target, needed: number): Fault {
  return { element, box, measured: smallerSide(area), message: `It answers to ${area.width}x${area.height} px and needs ${needed}x${needed}.`, like: kindOf({ element, box }) }
}

function findBareTables({ tables }: Facts): Fault[] {
  return tables
    // One row or one column needs no words to tell it from the next.
    .filter(({ rows, columns, headers }) => rows > 1 && columns > 1 && headers === 0)
    .map(({ element, box, rows, columns }) => ({ element, box, measured: 0, message: `It has ${count(rows, 'row')} and ${count(columns, 'column')} and no header cell.` }))
}

function findTitles({ page, headings }: Facts): Fault[] {
  const titles = headings.filter(({ level, place }) => level === 1 && place !== 'dialog')
  if (titles.length === 1) return []
  if (!titles.length) return [{ ...page, measured: 0, message: 'It has no h1.' }]
  const { element, box } = titles[1]
  return [{ element, box, measured: titles.length, message: `The page has ${titles.length}: ${listed(titles.map((title) => title.element))}.` }]
}

function findSkippedLevels({ headings }: Facts): Fault[] {
  // Whether there is an h1 is another rule's business.
  let before = 1
  return headings.flatMap(({ element, box, level, place }): Fault[] => {
    if (place !== 'content') return []
    const last = before
    before = level
    if (level <= last + 1) return []
    return [{ element, box, measured: level, message: `Level ${level} comes after level ${last}. Make it an h${last + 1}, and give it its size with a class.`, like: `${last} ${level}` }]
  })
}

function findMains({ page, mains }: Facts): Fault[] {
  if (mains.length === 1) return []
  if (!mains.length) return [{ ...page, measured: 0, message: 'It has no main landmark.' }]
  return [{ ...mains[1], measured: mains.length, message: `The page has ${mains.length}, the first one ${at(mains[0].box)}.` }]
}

function findMainActions({ mainActions }: Facts): Fault[] {
  const regions = Map.groupBy(mainActions, ({ region }) => region)
  return [...regions.values()].flatMap((actions): Fault[] => {
    if (actions.length < 2) return []
    const { element, box, regionName } = actions[1]
    const names = actions.map((action) => action.element)
    return [{ element, box, measured: actions.length, message: `${regionName} has ${actions.length}: ${listed(names)}. Keep one, and give the others a variant.`, like: names.join() }]
  })
}

/** As many as people can hold in mind, and as the guides allow a product to have areas. */
const DESTINATIONS = 7

/** `#` alone stands for an address that is still to come, and `#/orders` is one. */
const isPartOfPage = (href: string | undefined) => /#[^/]/.test(href ?? '')

/** Links to the parts of the page itself are its table of contents. */
function isOfPage({ destinations }: Navigation): boolean {
  return destinations.length > 0 && destinations.every(({ href }) => isPartOfPage(href))
}

function findLongNavigation({ navigations }: Facts): Fault[] {
  return navigations.flatMap((navigation): Fault[] => {
    const { element, box, destinations } = navigation
    const top = [...new Set(destinations.filter(({ grouped }) => !grouped).map(({ name, href }) => (href && !href.endsWith('#') ? href : name)))]
    if (isOfPage(navigation) || top.length <= DESTINATIONS) return []
    return [{ element, box, measured: top.length, message: `It has ${top.length} on its first level, and ${DESTINATIONS} is the most. Group them, or move the rare ones out.` }]
  })
}

function findLostNavigation({ url, navigations }: Facts): Fault[] {
  return navigations.flatMap((navigation): Fault[] => {
    const { element, box, destinations, marksCurrent, ofApp } = navigation
    if (marksCurrent || destinations.length < 2 || isOfPage(navigation)) return []
    const here = destinations.find(({ href }) => leadsHere(href, url))
    // The links at the top of a site need not have an entry for every page. An app's own navigation does.
    if (!here && !ofApp) return []
    const message = here ? `"${here.name}" leads here and is not marked.` : `None of its ${destinations.length} destinations is marked.`
    return [{ element, box, measured: 0, message: `${message} Give the one a person is in aria-current="page".` }]
  })
}

/** An order at `/orders/42` is in the area at `/orders`, but not every page is in the one at `/`. */
function leadsHere(href: Destination['href'], url: string): boolean {
  if (!href || isPartOfPage(href) || href.endsWith('#') || !URL.canParse(href)) return false
  const [target, here] = [addressOf(href), addressOf(url)]
  return target === here || (!target.endsWith('/') && here.startsWith(`${target}/`))
}

/** Without what does not choose a page: the query, and a slash at the end. */
function addressOf(address: string): string {
  const { origin, pathname, hash } = new URL(address)
  const path = hash.startsWith('#/') ? `${pathname}${hash.split('?')[0]}` : pathname
  return origin + (path === '/' ? path : path.replace(/\/$/, ''))
}

function findNestedCards({ cards }: Facts): Fault[] {
  const depth = (index: number): number => (index < 0 ? 0 : 1 + depth(cards[index].inside))
  return cards.flatMap(({ element, box, inside }): Fault[] => {
    if (inside < 0) return []
    return [{ element, box, measured: depth(inside), message: `It is inside ${cards[inside].element} ${at(cards[inside].box)}. Set it apart with space or a Separator.`, like: String(inside) }]
  })
}

function findStackedDialogs({ dialogs, dimmed }: Facts): Fault[] {
  const top = dialogs.at(-1)
  if (!top || dialogs.length < 2 || dimmed < 2) return []
  return [{ ...top, measured: dialogs.length, message: `${dialogs.length} are open: ${listed(dialogs.map(({ element }) => element))}.` }]
}

/** Two heights that differ by less come from rounding. */
const HEIGHT_PX = 2

function findUnevenRows({ rows }: Facts): Fault[] {
  return rows.flatMap((row): Fault[] => {
    const [lowest, ...others] = row.toSorted((a, b) => a.box.height - b.box.height)
    const highest = others.at(-1)
    if (!highest || highest.box.height - lowest.box.height < HEIGHT_PX) return []
    const heights = `${lowest.box.height} px`
    return [{ ...lowest, measured: highest.box.height - lowest.box.height, message: `It is ${heights} high, beside ${highest.element} with ${highest.box.height} px.`, like: `${kindOf(lowest)} ${heights} ${highest.box.height}` }]
  })
}

const LINE_CHARACTERS = 80
/** The library's own reading width holds up to about 85, and which letters a line has moves it a little more. */
const TOO_MANY_CHARACTERS = 90

function findLongLines({ paragraphs }: Facts): Fault[] {
  return paragraphs
    .filter(({ longestLine }) => longestLine > TOO_MANY_CHARACTERS)
    .map(({ element, box, longestLine }) => ({ element, box, measured: longestLine, message: `A line holds ${longestLine} characters, and about ${LINE_CHARACTERS} is the most.`, like: `${box.x} ${box.width}` }))
}

const TEXT_PX = 12
/** Shorter than this it is a label or a mark, not something to read. */
const READING_CHARACTERS = 20

function findSmallText({ texts }: Facts): Fault[] {
  return texts
    .filter(({ size, characters }) => size < TEXT_PX && characters >= READING_CHARACTERS)
    .map(({ element, box, size }) => ({ element, box, measured: size, message: `It is ${size} px, and ${TEXT_PX} px is the least.`, like: String(size) }))
}
