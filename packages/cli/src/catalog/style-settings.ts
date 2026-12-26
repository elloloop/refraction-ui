import { STYLE_STATES, sameStyleWord, settingsOwner } from './counterparts.js'
import { isDeprecated } from './deprecated.js'
import { count } from '../text.js'
import { enumValues, ONLY, type Difference, type Pair } from './sync.js'
import type { Catalog, Component, TypeShape } from './types.js'

const PREFIX = '--rfr-'
const STYLE_CLASS = /^Refraction\w+Style$/
/** A set of colours with a name each, such as those of code. */
const COLORS_CLASS = /^Refraction\w+Colors$/
const MAP = /^Map<(\w+), (.+)>\??$/

export const isStyleClass = (name: string) => STYLE_CLASS.test(name)

/** What a setting is about: one of these, for a piece of the component and a state of it. */
type Aspect = 'bg' | 'fg' | 'border' | 'border-width' | 'ring' | 'ring-width' | 'radius' | 'shadow' | 'text' | 'padding' | 'margin' | 'gap' | 'width' | 'height' | 'size' | 'opacity' | 'duration' | 'color'

const COLORS: Aspect[] = ['bg', 'fg', 'border', 'ring', 'color']
const NUMBERS: Aspect[] = ['border-width', 'ring-width', 'gap', 'width', 'height', 'size', 'opacity']
/** What a field sets whose name does not say it: `accent` is a colour, and `speed` is not. */
const aspectsOf = (type: string): Aspect[] => (/Colors?$/.test(type) ? COLORS : type === 'List<BoxShadow>' ? ['shadow', 'ring'] : type === 'double' ? NUMBERS : type === 'Duration' ? ['duration'] : [])

/** How a custom property ends, or how it goes on before its state: `--rfr-select-font-size-lg`. */
const PROPERTY_ASPECTS: [words: string, aspect: Aspect][] = [
  ['font size', 'text'],
  ['font weight', 'text'],
  ['font family', 'text'],
  ['line height', 'text'],
  ['letter spacing', 'text'],
  ['border width', 'border-width'],
  ['ring width', 'ring-width'],
  ['padding x', 'padding'],
  ['padding y', 'padding'],
  ['bg', 'bg'],
  ['fg', 'fg'],
  ['border', 'border'],
  ['ring', 'ring'],
  ['radius', 'radius'],
  ['shadow', 'shadow'],
  ['padding', 'padding'],
  ['margin', 'margin'],
  ['gap', 'gap'],
  ['opacity', 'opacity'],
  ['duration', 'duration'],
  ['width', 'width'],
  ['height', 'height'],
  ['size', 'size'],
  ['color', 'color'],
]

/** How a field of a style class is named: `focusRingColor`, `titlePadding`, `itemSpacing`. */
const FIELD_ASPECTS: [words: string, aspect: Aspect][] = [
  ['focus ring color', 'ring'],
  ['focus ring width', 'ring-width'],
  ['ring color', 'ring'],
  ['ring width', 'ring-width'],
  ['border color', 'border'],
  ['border width', 'border-width'],
  ['border radius', 'radius'],
  ['background color', 'bg'],
  ['background', 'bg'],
  ['foreground', 'fg'],
  ['vertical padding', 'padding'],
  ['horizontal padding', 'padding'],
  ['font weight', 'text'],
  ['radius', 'radius'],
  ['shadow', 'shadow'],
  ['padding', 'padding'],
  ['margin', 'margin'],
  ['gap', 'gap'],
  ['spacing', 'gap'],
  ['opacity', 'opacity'],
  ['duration', 'duration'],
  ['width', 'width'],
  ['height', 'height'],
  ['size', 'size'],
  ['diameter', 'size'],
  ['sizes', 'size'],
  ['colors', 'color'],
  ['color', 'color'],
]

interface Setting {
  words: string[]
  aspects: Aspect[]
  /** The name does not say what it sets, as in `gutter`. */
  unnamed?: boolean
}

interface Property extends Setting {
  name: string
}

interface Field extends Setting {
  name: string
  /** Several properties make one text style or one padding; anything else is one to one. */
  many: boolean
  /** The words of its own name, without those of its class. */
  piece?: string[]
  /** The style class that sets it, when it is a part with a style of its own: `closeButton`. */
  nested?: boolean
  /** The values it is set for, each in words, when it is a map with one setting for each. */
  of?: string[][]
  met: boolean
}

/** Every `--rfr-*` property without its field in the style class of the Flutter component, and the other way round. */
export function compareSettings(pairs: Pair[], web: Catalog, flutter: Catalog): Difference[] {
  const ids = pairs.flatMap((pair) => pair.ids)
  const names = [...new Set(web.components.flatMap(({ settings }) => settings ?? []))]
  const settings = names.map((name) => ({ name, ...settingsOwner(name.slice(PREFIX.length), ids) }))
  const types = new Map(flutter.components.flatMap((component) => component.types).map((type) => [type.name, type]))
  return pairs.flatMap((pair) => {
    if (!pair.web || !pair.flutter) return []
    const { id } = pair.web
    const properties = settings
      .filter(({ owner }) => pair.ids.includes(owner))
      .map(({ name, owner, rest }) => readProperty(name, [...withoutComponent(owner.split('-'), id), ...rest.split('-').filter(Boolean)]))
    return compareStyle(id, pair.flutter, properties, types)
  })
}

function compareStyle(id: string, component: Component, properties: Property[], types: Map<string, TypeShape>): Difference[] {
  const isFilled = (type: TypeShape | undefined): type is TypeShape => !!type && isStyleClass(type.name) && !!type.members?.length
  const own = component.types.filter(isFilled)
  // A context menu takes the style class of every menu, and the web has its properties under the name of those.
  const styles = component.parts.flatMap(({ props }) => props).filter(({ name }) => name === 'style')
  const classes = own.length ? own : [...new Set(styles.map(({ type }) => types.get(type.replace(/\?$/, ''))))].filter(isFilled)
  const expected = `Refraction${id.split('-').map((word) => word[0].toUpperCase() + word.slice(1)).join('')}Style`
  if (!classes.length) {
    return properties.length ? [{ component: id, option: expected, text: `is missing in Flutter: the web has ${count(properties.length, 'style setting')}, such as ${properties[0].name}` }] : []
  }
  if (!properties.length) return own.map(({ name }) => ({ component: id, option: name, text: `${ONLY.flutter}: the web has no ${PREFIX}${id}-* property` }))

  // A map from a number, such as the category of a chip, has it in the name of the property.
  const valuesOf = (type: string) => (type === 'int' ? [...'0123456789'].map((digit) => [digit]) : (enumValues(types.get(type)?.definition)?.map(camelWords) ?? []))
  const fields = classes.flatMap((type) => readFields(type, id, valuesOf))
  const inner = classes.flatMap((type) => innerFields(type, id, types, valuesOf))
  // `sizes: Map<RefractionButtonSize, RefractionButtonStyle>` sets every field again for each size.
  const variants = new Set(classes.flatMap(({ members }) => members!).flatMap(({ type }) => valuesOf(MAP.exec(type)?.[1] ?? '').flat()))
  const plain = ({ words }: Property) => words.filter((word) => !variants.has(word))
  const isVariant = ({ words }: Property) => words.some((word) => variants.has(word))

  const meet = (met: Field[]) => {
    // `iconBackground` says more than `iconColor`, which may be any colour of the icon.
    const [one] = met.filter(({ many }) => !many).sort((a, b) => a.aspects.length - b.aspects.length)
    for (const field of met) if (field.many || field === one) field.met = true
    return met.length > 0
  }
  const open = properties.filter((property) => {
    const isSame = (words: string[]) => (field: Field) => (covers(field, property) || areUnnamed(field, property)) && isFor(field, words)
    return !meet(fields.filter((field) => (field.many || !field.met) && isSame(property.words)(field))) && !meet(fields.filter(isSame(plain(property))))
  })
  // The nearest names go first, so a field is not taken by a property that has a better one.
  const near = open
    .flatMap((property) => fields.filter((field) => (covers(field, property) || (areUnnamed(field, property) && !!plain(property).length)) && isNear(plain(property), property.aspects, field)).map((field) => ({ property, field, apart: Math.abs(plain(property).length - field.words.length) })))
    // A name that says more goes first, but `placeholder` is what has any colour of it.
    .sort((a, b) => a.apart - b.apart || (a.field.aspects.length - b.field.aspects.length) * (a.property.unnamed ? -1 : 1))
  const settled = new Set<Property>()
  const single = new Set<Property>()
  const settle = (pairs: typeof near) => {
    for (const { property, field } of pairs) {
      // A text style is one of several things a property sets; anything else it sets once.
      if (!field.many && single.has(property)) continue
      if (!field.many) single.add(property)
      settled.add(property)
      field.met = true
    }
  }
  for (const pair of near) if (pair.field.many || !pair.field.met) settle([pair])
  // The same setting again for each size or colour.
  settle(near.filter(({ property }) => isVariant(property)))
  const left = open.filter(
    (property) =>
      !settled.has(property) &&
      !meet(fields.filter((field) => field.nested && isWithin(field.words, property.words.map(singular), true))) &&
      !inner.some((field) => covers(field, property) && isFor(field, property.words)),
  )
  return [
    ...left.map(({ name }) => ({ component: id, option: name, text: `${ONLY.web}: ${classes[0].name} has no such field` })),
    ...(own.length ? fields : []).filter(({ met, nested }) => !met && !nested).map(({ name }) => ({ component: id, option: name, text: `${ONLY.flutter}: the web has no such ${PREFIX}${id}-* property` })),
  ]
}

const covers = (field: Field, property: Property) => !field.nested && property.aspects.some((aspect) => field.aspects.includes(aspect))

const areUnnamed = (field: Field, property: Property) => !!field.unnamed && !!property.unnamed

function isFor(field: Field, words: string[]): boolean {
  return sameWords(words, field.words) || !!field.of?.some((value) => sameWords(words, [...field.words, ...value]) || sameWords(words, value))
}

function readProperty(name: string, all: string[]): Property {
  const { aspect, words } = split(all, PROPERTY_ASPECTS)
  // `--rfr-select-placeholder` names only the piece, and is its colour.
  if (!aspect) return { name, words, aspects: COLORS, unnamed: true }
  // The space between two things is a margin of one of them on the web.
  return { name, words, aspects: aspect === 'margin' ? ['margin', 'gap'] : aspect === 'color' ? COLORS : [aspect] }
}

function readFields({ name, members }: TypeShape, id: string, valuesOf: (type: string) => string[][]): Field[] {
  // A second class of the same component is about one piece of it: `RefractionEventCalendarEventStyle`.
  const own = withoutComponent(camelWords(name.slice('Refraction'.length, -'Style'.length)), id).map(singular).filter((word) => word !== 'grid')
  return members!.filter((member) => !isDeprecated(member)).flatMap((member): Field[] => {
    const type = member.type.replace(/\?$/, '')
    const field = { name: `${name}.${member.name}`, met: false }
    const names = camelWords(member.name)
    const [, key = '', value = type] = MAP.exec(type) ?? []
    if (value === name) return []
    if (isStyleClass(value)) {
      // `filterStyle: RefractionInputStyle` is every setting of the filter, and `closeButton: RefractionButtonStyle` of what closes.
      const what = camelWords(value.slice('Refraction'.length))
      const words = names.filter((word) => word !== 'style')
      const piece = words.filter((word) => !what.includes(word))
      return [{ ...field, words: (piece.length ? piece : words).map(singular), aspects: [], many: true, nested: true }]
    }
    if (COLORS_CLASS.test(value)) return [{ ...field, words: names.filter((word) => word !== 'colors').map(singular), aspects: [], many: true, nested: true }]
    if (key) {
      // `colors: Map<RefractionStatus, Color>` is one setting for each status: `--rfr-status-bg-success`.
      const { aspect, words } = split(names, FIELD_ASPECTS)
      return [{ ...field, words: [...own, ...words], aspects: aspect && aspect !== 'color' ? [aspect] : COLORS, many: true, of: valuesOf(key) }]
    }
    if (type === 'TextStyle') return [{ ...field, words: [...own, ...names.filter((word) => word !== 'text' && word !== 'style')], aspects: ['text', 'fg'], many: true }]
    const { aspect, words } = split(names, FIELD_ASPECTS)
    return [{ ...field, words: [...own, ...words], piece: words, unnamed: !aspect, aspects: aspect === 'color' ? COLORS : aspect ? [aspect] : aspectsOf(type), many: aspect === 'padding' }]
  })
}

/** The fields of the parts that have a style class of their own: `RefractionWizardStyle.steps` has every setting of the steps. */
function innerFields({ name, members }: TypeShape, id: string, types: Map<string, TypeShape>, valuesOf: (type: string) => string[][], outer: string[] = []): Field[] {
  return members!.flatMap((member) => {
    const inner = types.get(member.type.replace(/\?$/, ''))
    if (!inner?.members || !isStyleClass(inner.name) || inner.name === name || outer.includes(inner.name)) return []
    const own = inner.name.slice('Refraction'.length, -'Style'.length).split(/(?=[A-Z])/).join('-').toLowerCase()
    return [...readFields(inner, own, valuesOf), ...innerFields(inner, id, types, valuesOf, [...outer, name])]
  })
}

/** Takes the words for what is set out of the name, so the words for where it is set are left. */
function split(words: string[], table: [string, Aspect][]): { aspect?: Aspect; words: string[] } {
  // The last one says it: `ring-gap` is a gap. Of two that end together the table has the longer one first.
  let last: { aspect: Aspect; from: number; to: number } | undefined
  for (const [name, aspect] of table) {
    const wanted = name.split(' ')
    const from = words.findLastIndex((_, index) => wanted.every((word, offset) => words[index + offset] === word))
    if (from !== -1 && (!last || from + wanted.length > last.to)) last = { aspect, from, to: from + wanted.length }
  }
  return last ? { aspect: last.aspect, words: [...words.slice(0, last.from), ...words.slice(last.to)] } : { words }
}

/** `readOnly` is one word on the web. */
const camelWords = (name: string) => name.replace(/([rR])eadOnly/, '$1eadonly').split(/(?=[A-Z])/).map((word) => word.toLowerCase())
const withoutComponent = (words: string[], id: string) => words.filter((word) => !id.split('-').map(singular).includes(singular(word)))
const singular = (word: string) => word.replace(/(?<=s)es$|(?<=[^su])s$/, '')

/** The same words in any order: `bg-checked-hover` is `hoverCheckedBackground`. */
function sameWords(web: string[], flutter: string[]): boolean {
  return web.length === flutter.length && isWithin(web, flutter)
}

/** What a component itself is called when it is drawn as one piece: the line around it, and the track of a switch. */
const WHOLE: Partial<Record<Aspect, string>> = { border: 'line', bg: 'track' }

/**
 * The same state of the component, where one side does not say which piece: `day-bg-hover` is `hoverBackground`.
 * `dividerColor` may be any colour of the divider, so it is none of a property that does not name one.
 */
function isNear(web: string[], [aspect]: Aspect[], { words: flutter, piece = [], aspects }: Field): boolean {
  const states = (words: string[]) => words.filter((word) => STYLE_STATES.has(word))
  const pieces = (words: string[]) => words.filter((word) => !STYLE_STATES.has(word))
  const own = pieces(piece).filter((word) => WHOLE[aspect] !== word)
  if (aspects === COLORS && !pieces(web).length && own.length) return false
  return sameWords(states(web), states(flutter)) && (isWithin(pieces(web), pieces(flutter)) || isWithin(pieces(flutter), pieces(web), true))
}

/** Whether each word of `some` has a word of its own in `all`. */
function isWithin(some: string[], all: string[], flipped = false): boolean {
  const free = [...all]
  return some.every((word) => {
    const at = free.findIndex((other) => (flipped ? sameStyleWord(other, word) : sameStyleWord(word, other)))
    if (at === -1) return false
    free.splice(at, 1)
    return true
  })
}
