import {
  CALLBACK,
  FLUTTER_ENUMS,
  GROUPS_OPTIONS,
  HEADING_LEVEL,
  HELD_BY_A_CONTROLLER,
  PIECES_OF_A_CALL,
  SHOWN_BY_A_CALL,
  comparable,
  componentId,
  isAttribute,
  isContent,
  isHeadingElement,
  isSameWord,
  needsNoCounterpart,
  oppositeNames,
  optionNames,
  partName,
  partNeedsNoCounterpart,
  pieceNames,
  valueNames,
  type Side,
} from './counterparts.js'
import { isDeprecated } from './deprecated.js'
import { compareSettings, isStyleClass } from './style-settings.js'
import { count } from '../text.js'
import type { Catalog, Component, Part, Prop } from './types.js'

/** One thing that is on one side only, or that is not the same on both. */
export interface Difference {
  /** The component's id on the web, or in Flutter when only that has it. */
  component: string
  /**
   * What differs, the way the list of accepted differences names it: `Select.gap` for an option,
   * `Select.size=xs` for one of its values, `Select.size default` for its default, `SelectItem`
   * for a part, `--rfr-select-gap` or `RefractionSelectStyle.gap` for a style setting. Absent
   * when it is the component itself.
   */
  option?: string
  /** What there is to say about it: "is only on the web". */
  text: string
}

/** A difference that stays, and why. */
export interface AcceptedDifference {
  component: string
  /** As in `Difference`, and several when one reason holds for all. Absent for the component itself. */
  option?: string | string[]
  /** One sentence. */
  reason: string
}

export const ONLY: Record<Side, string> = { web: 'is only on the web', flutter: 'is only in Flutter' }

/** Everything in which the web and the Flutter package differ, by component. */
export function compareFrameworks(web: Catalog, flutter: Catalog): Difference[] {
  const pairs = pairComponents(web.components, flutter.components)
  const definitions = { web: definitionsOf(web.components), flutter: definitionsOf(flutter.components) }
  const differences = pairs.flatMap(({ web: left, flutter: right }) => {
    if (left && right) return compareComponents(left, right, definitions)
    return left ? { component: left.id, text: ONLY.web } : { component: right!.id, text: ONLY.flutter }
  })
  return [...differences, ...compareSettings(pairs, web, flutter)].sort((a, b) => a.component.localeCompare(b.component))
}

/** What the differences call a component, by any id that either side has for it. */
export function reportedAs(id: string, web: Catalog, flutter: Catalog): string | undefined {
  const pair = pairComponents(web.components, flutter.components).find(({ ids }) => ids.includes(id))
  return (pair?.web ?? pair?.flutter)?.id
}

/** A component on both sides, or the one side that has it. */
export interface Pair {
  web?: Component
  flutter?: Component
  /** Every id that either side has for it. */
  ids: string[]
}

/**
 * Components with the same id. What has a file of its own on one side may be a part of another
 * component on the other, as the radio group is, and then it is compared as that part.
 */
function pairComponents(web: Component[], flutter: Component[]): Pair[] {
  const pairs: Pair[] = web.map((component) => {
    const other = flutter.find(({ id }) => id === componentId(component.id))
    return { web: component, flutter: other, ids: [component.id, ...(other ? [other.id] : [])] }
  })
  const taken = new Set(pairs.map((pair) => pair.flutter))
  pairs.push(...flutter.filter((component) => !taken.has(component)).map((component) => ({ flutter: component, ids: [component.id] })))

  const wholes = pairs.filter((pair) => pair.web && pair.flutter)
  return pairs.filter((pair) => {
    if (pair.web && pair.flutter) return true
    const [side, other] = pair.web ? (['web', 'flutter'] as const) : (['flutter', 'web'] as const)
    const lone = pair[side]!
    const whole = wholes.find((candidate) => candidate[other]!.parts.some((part) => plainName(classOf(part)) === plainName(classOf(lone.parts[0]))))
    if (!whole) return true
    whole[side] = { ...whole[side]!, parts: [...whole[side]!.parts, ...lone.parts], types: [...whole[side]!.types, ...lone.types] }
    whole.ids.push(lone.id)
    return false
  })
}

/** `RefractionButton.icon` is one way to make a `RefractionButton`. */
const classOf = ({ name }: { name: string }) => name.split('.')[0]

/** The part that stands for a component in code. */
export const mainPart = ({ parts }: Component) => classOf(parts[0])

/** A part, or the shape of what an option takes, with what can be set on it. */
interface Shape {
  /** As a difference names it: `SelectItem` or `RefractionSelectItem`. */
  name: string
  kind: 'part' | 'type'
  /** What the name says beyond the component's own: `item`, and nothing for the main part. */
  piece: string
  element?: string
  options: Option[]
}

interface Option {
  prop: Prop
  owner: Shape
  /** Whether the other side has it too. */
  met: boolean
}

const plainName = (name: string) => name.replace(/^Refraction/, '').toLowerCase()
/** A static method that shows nothing, such as `RefractionTheme.of`, is a function, and functions are not compared. */
const isShown = ({ returns }: Part) => returns === undefined || /^(void$|Future\b)/.test(returns)

/** What a person can write and set. The ways to make one widget are one shape: `RefractionButton`, `RefractionButton.icon`. */
function shapesOf({ parts, types }: Component, side: Side): Shape[] {
  const main = plainName(classOf(parts[0]))
  // One of the `Steps` is a `Step`, and its title is a `StepTitle`.
  const one = main.replace(/s$/, '')
  const pieceOf = (plain: string) => {
    if (plain === main) return ''
    if (plain === one) return 'item'
    const whole = [main, one].find((name) => plain.startsWith(name))
    return whole ? plain.slice(whole.length) : plain
  }
  const toShape = (name: string, kind: Shape['kind'], props: Prop[], element?: string): Shape => {
    const shape: Shape = { name, kind, piece: pieceOf(plainName(name)), element, options: [] }
    const current = props.filter((prop, index) => !isDeprecated(prop) && props.findIndex((other) => other.name === prop.name) === index)
    shape.options = current.map((prop) => ({ prop, owner: shape, met: false }))
    return shape
  }
  const shown = Map.groupBy(parts.filter((part) => isShown(part) && !isDeprecated(part) && !partNeedsNoCounterpart(side, classOf(part))), classOf)
  return [
    ...[...shown].map(([name, made]) => toShape(name, 'part', made.flatMap(({ props }) => props), made[0].element)),
    ...types.filter((type) => type.members && !isStyleClass(type.name)).map((type) => toShape(type.name, 'type', type.members!)),
  ]
}

function compareComponents(web: Component, flutter: Component, all: Record<Side, Definitions>): Difference[] {
  const left = shapesOf(web, 'web')
  const right = shapesOf(flutter, 'flutter')
  // Two components may each have a type of one name, and a component means its own.
  const definitions = { web: new Map([...all.web, ...definitionsOf([web])]), flutter: new Map([...all.flutter, ...definitionsOf([flutter])]) }
  const differences: Difference[] = []
  const report = (option: string, text: string) => differences.push({ component: web.id, option, text })
  const meet = (option: Option, found: Option) => {
    const other = namesOf(option, found) ?? found
    found.met = true
    option.met = other.met = true
    for (const { of, text } of compareValues(option.prop, other.prop, definitions)) report(`${option.owner.name}.${option.prop.name}${of}`, text)
  }

  // `size` takes a name on the web. Where it is a number in Flutter, `sizeName` beside it takes the name.
  const namesOf = ({ prop }: Option, { prop: other, owner }: Option) =>
    webValues(prop.type, definitions.web) && ANY.flutter.test(other.type.replace(/\?$/, '')) ? owner.options.find(({ prop: { name } }) => name === `${other.name}Name`) : undefined

  // An option is first looked for where it belongs. Two options that are one, and take a shape each, make those one too.
  const pairs = pairShapes(left, right)
  const paired = new Set<Shape>(pairs.flat())
  for (const [from, to] of pairs) {
    for (const option of from.options) {
      const other = findOption(option, to.options.filter(({ met }) => !met))
      if (!other) continue
      meet(option, other)
      const [mine, theirs] = [shapeIn(option.prop.type, left), shapeIn(other.prop.type, right)]
      if (!mine || !theirs || paired.has(mine) || paired.has(theirs)) continue
      paired.add(mine).add(theirs)
      pairs.push([mine, theirs])
    }
  }

  // One object with all the words on one side is an option for each of them on the other.
  for (const shapes of [left, right]) {
    for (const option of shapes.flatMap(({ options }) => options)) {
      const group = !option.met && GROUPS_OPTIONS.test(option.prop.name) ? shapeIn(option.prop.type, shapes) : undefined
      if (!group || paired.has(group)) continue
      paired.add(group)
      option.met = true
    }
  }

  // A part that is written inside another on one side may be a named option on the other, or one of a list.
  const optionsOf = (shapes: Shape[]) => shapes.flatMap(({ options }) => options)
  for (const [part, type] of pairs) {
    if (part.kind !== 'part' || type.kind !== 'type') continue
    for (const option of optionsOf(right)) if (option.owner !== type && shapeIn(option.prop.type, right) === type) option.met = true
  }
  const isCalled = flutter.parts.some(({ returns }) => returns !== undefined && isShown({ returns } as Part))
  const lone = (shapes: Shape[]) => shapes.filter((shape) => shape.kind === 'part' && !paired.has(shape))
  const isSlot = (shape: Shape, others: Shape[]) => {
    const slots = optionsOf(others).filter(({ prop }) => pieceNames(shape.piece).includes(prop.name.toLowerCase()))
    slots.forEach((slot) => (slot.met = true))
    return slots.length > 0
  }
  const pieces = lone(left)
  const absent = new Set([
    ...pieces.filter((shape) => !(isCalled && PIECES_OF_A_CALL.test(shape.piece)) && !isSlot(shape, right)),
    ...lone(right).filter((shape) => !isSlot(shape, left)),
  ])

  // And an option that is left may be anywhere in the component. What is set on such a part is often set once, for the whole.
  const isCompared = (shape: Shape) => !absent.has(shape) && (shape.kind === 'part' || paired.has(shape))
  for (const option of optionsOf(left)) {
    if (option.met || !isCompared(option.owner)) continue
    const other = findOption(option, optionsOf(right).filter(({ met }) => !met || pieces.includes(option.owner)))
    if (other?.met) option.met = true
    else if (other) meet(option, other)
  }

  const isHabit = ({ prop: { name }, owner }: Option) => {
    const others = optionsOf(right).map(({ prop }) => prop)
    if (needsNoCounterpart('web', name)) return true
    if (name === 'disabled') return others.some((other) => CALLBACK.test(other.name) && other.type.endsWith('?'))
    if (HELD_BY_A_CONTROLLER.test(name) && others.some((other) => other.name === 'controller')) return true
    // `<TabsTrigger value="a">` says which one it is, and a list in Flutter says it by its order.
    if (name === 'value' && pieces.includes(owner)) return true
    return isCalled && SHOWN_BY_A_CALL.test(name)
  }
  const isInherited = ({ prop: { name }, owner }: Option) => {
    if (needsNoCounterpart('flutter', name) || left.some(({ element }) => isAttribute(element, name))) return true
    const part = pairs.find(([, other]) => other === owner)?.[0]
    return !!part && (!!part.element || part.options.some(({ prop }) => prop.name === 'children')) && isContent(part.element, name)
  }
  for (const [shapes, side, needsNone] of [[left, 'web', isHabit], [right, 'flutter', isInherited]] as const) {
    for (const shape of shapes) {
      if (absent.has(shape)) report(shape.name, ONLY[side])
      if (!isCompared(shape)) continue
      for (const option of shape.options) if (!option.met && !needsNone(option)) report(`${shape.name}.${option.prop.name}`, ONLY[side])
    }
  }
  return differences
}

/** Shapes with the same name, then with the same piece. */
function pairShapes(left: Shape[], right: Shape[]): [Shape, Shape][] {
  const pairs: [Shape, Shape][] = []
  const free = new Set(right)
  const matches: ((a: Shape, b: Shape) => boolean)[] = [
    (a, b) => plainName(partName('web', a.name)) === plainName(b.name),
    (a, b) => plainName(a.name) === plainName(b.name),
    (a, b) => a.piece !== '' && a.piece === b.piece,
  ]
  for (const isMatch of matches) {
    for (const a of left) {
      if (pairs.some(([taken]) => taken === a)) continue
      const b = [...free].find((candidate) => isMatch(a, candidate))
      if (!b) continue
      pairs.push([a, b])
      free.delete(b)
    }
  }
  return pairs
}

function findOption({ prop, owner }: Option, candidates: Option[]): Option | undefined {
  for (const name of [...optionNames(prop.name), ...oppositeNames(prop.name)]) {
    const other = candidates.find((candidate) => candidate.prop.name === name)
    if (other) return other
  }
  return candidates.find((candidate) => isSameWord({ owner: owner.name, option: prop.name }, { owner: candidate.owner.name, option: candidate.prop.name }))
}

/** The one shape a type is about: `SelectItem` in `List<RefractionSelectItem<T>>`. */
function shapeIn(type: string, shapes: Shape[]): Shape | undefined {
  const names = new Set(type.match(/\w+/g))
  const named = shapes.filter((shape) => shape.kind === 'type' && names.has(shape.name))
  return named.length === 1 ? named[0] : undefined
}

/** What each alias and each enum stands for, by its name. */
type Definitions = Map<string, string>

function definitionsOf(components: Component[]): Definitions {
  return new Map(components.flatMap(({ types }) => types).flatMap(({ name, definition }) => (definition === undefined ? [] : [[name, definition] as const])))
}

const TEXT = /^(["'])(.*)\1$/

/** The values an option of the web takes, when it takes a list of names. */
function webValues(type: string, definitions: Definitions): string[] | undefined {
  const values = type
    .split('|')
    .map((member) => member.trim())
    .filter(Boolean)
    .map((member) => {
      const text = TEXT.exec(member)
      if (text) return [text[2]]
      const alias = definitions.get(member)
      return alias && alias !== type ? webValues(alias, definitions) : undefined
    })
  return values.length && values.every((some) => some !== undefined) ? values.flat() : undefined
}

function flutterValues(type: string, definitions: Definitions): string[] | undefined {
  return FLUTTER_ENUMS[type] ?? enumValues(definitions.get(type))
}

/** `enum { sm, lg }` is how the catalogue writes an enum. */
export function enumValues(definition: string | undefined): string[] | undefined {
  return /^enum \{(.*)\}$/.exec(definition ?? '')?.[1].split(',').map((value) => value.trim())
}

/** Types that take any value of their kind, where the other side may have a list of names. */
const ANY = { web: /^(string|number)$/, flutter: /^(String|double|int|num)$/ }

/** Where two options that are one differ in what they take, and in what they are when nothing is given. */
function compareValues(web: Prop, flutter: Prop, definitions: Record<Side, Definitions>): { of: string; text: string }[] {
  const type = flutter.type.replace(/\?$/, '')
  const left = webValues(web.type, definitions.web)
  const right = flutterValues(type, definitions.flutter)
  const mine = webDefault(web)
  const given = flutterDefault(flutter.default)
  const theirs = typeof given === 'boolean' && oppositeNames(web.name).includes(flutter.name) ? !given : given
  if (flutter.name === HEADING_LEVEL && left?.every(isHeadingElement)) return []
  if (left && ANY.flutter.test(type)) return [{ of: ' values', text: `are ${left.join(', ')} on the web, and any ${type} in Flutter` }]
  if (right && ANY.web.test(web.type)) return [{ of: ' values', text: `are ${right.join(', ')} in Flutter, and any ${web.type} on the web` }]
  if (!left || !right) return compareDefaults(mine, theirs)

  const names = new Map<string, string>()
  const free = new Set(right)
  for (const namesOf of [(value: string) => [comparable(value)], valueNames]) {
    for (const value of left) {
      const other = names.has(value) ? undefined : [...free].find((candidate) => namesOf(value).includes(comparable(candidate)))
      if (other === undefined) continue
      names.set(value, other)
      free.delete(other)
    }
  }
  // What the web calls `default` may be one of the other values, which Flutter takes without being asked. And the other way round.
  if (left.includes('default') && !names.has('default') && typeof theirs === 'string') names.set('default', theirs)
  const only = (values: string[], side: Side) => values.map((value) => ({ of: `=${value}`, text: ONLY[side] }))
  return [
    ...only(left.filter((value) => !names.has(value)), 'web'),
    ...only([...free].filter((value) => comparable(value) !== 'default'), 'flutter'),
    ...compareDefaults(typeof mine === 'string' ? (names.get(mine) ?? mine) : mine, theirs),
  ]
}

type Value = string | number | boolean

function compareDefaults(web: Value | undefined, flutter: Value | undefined): { of: string; text: string }[] {
  // Two kinds of value are two ways to say it, and nobody can tell from here whether they mean the same.
  if (typeof web !== typeof flutter || web === undefined || flutter === undefined) return []
  if (typeof web === 'string' ? comparable(web) === comparable(String(flutter)) || web === 'default' : web === flutter) return []
  return [{ of: ' default', text: `is ${JSON.stringify(web)} on the web and ${JSON.stringify(flutter)} in Flutter` }]
}

/** The size of a `rem` in pixels, unless a page says otherwise. */
const REM = 16

/** A default as the docs write it. What is not one plain value, such as "the current date", says nothing to compare. */
function webDefault({ name, default: text }: Prop): Value | undefined {
  const value = plainValue(text)
  if (typeof value === 'number') return name.endsWith('Seconds') ? value * 1000 : value
  const length = typeof value === 'string' ? /^(\d+(?:\.\d+)?)(px|rem)$/.exec(value) : null
  return length ? Number(length[1]) * (length[2] === 'rem' ? REM : 1) : value
}

function flutterDefault(text: string | undefined): Value | undefined {
  const duration = /^(?:const )?Duration\((milliseconds|seconds): (\d+)\)$/.exec(text ?? '')
  if (duration) return Number(duration[2]) * (duration[1] === 'seconds' ? 1000 : 1)
  // The value of an enum is written with its type in front.
  return /^[A-Z]\w*\.([a-z]\w*)$/.exec(text ?? '')?.[1] ?? plainValue(text)
}

function plainValue(text: string | undefined): Value | undefined {
  const plain = text?.trim() ?? ''
  if (plain === 'true' || plain === 'false') return plain === 'true'
  if (/^-?\d+(\.\d+)?$/.test(plain)) return Number(plain)
  return TEXT.exec(plain)?.[2]
}

type Named = Pick<Difference, 'component' | 'option'>

export interface Settled {
  /** Differences that nobody has accepted. */
  open: Difference[]
  /** What the list accepts, and the two sides do not differ in. */
  stale: Named[]
}

/** Takes the accepted differences out, and finds the entries that no longer say anything true. */
export function settle(differences: Difference[], accepted: AcceptedDifference[]): Settled {
  const key = ({ component, option = '' }: Named) => `${component} ${option}`
  const entries = accepted.flatMap(({ component, option }): Named[] => (option === undefined ? [{ component }] : [option].flat().map((one) => ({ component, option: one }))))
  const found = new Set(differences.map(key))
  const listed = new Set(entries.map(key))
  return { open: differences.filter((difference) => !listed.has(key(difference))), stale: entries.filter((entry) => !found.has(key(entry))) }
}

/** The settled differences in words, component by component. */
export function describe({ open, stale }: Settled): string {
  const byComponent = Map.groupBy(open, ({ component }) => component)
  const blocks = [...byComponent].map(([component, differences]) => [component, ...differences.map(({ option = 'The component', text }) => `  ${option} ${text}.`)].join('\n'))
  if (stale.length) blocks.push(['Accepted, and not a difference:', ...stale.map(({ component, option = 'the component' }) => `  ${component}: ${option}`)].join('\n'))
  const found = open.length ? `${count(open.length, 'difference')} in ${count(byComponent.size, 'component')}` : 'React and Flutter are in sync'
  blocks.push(`${found}${stale.length ? `, and ${count(stale.length, 'accepted difference')} to take off the list` : ''}.`)
  return blocks.join('\n\n')
}
