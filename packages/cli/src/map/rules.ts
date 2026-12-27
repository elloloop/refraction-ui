import type { Guide } from '../catalog/types.js'
import type { Severity } from '../check/rules.js'
import { count } from '../text.js'
import { isSameThing, wordsOf } from './names.js'
import { isNothing, parseMap, type Area, type Frequency, type Person, type ScreenMap, type Task } from './parse.js'

export type GuideId = Pick<Guide, 'id' | 'kind'>

interface Fault {
  line: number
  message: string
}

interface Rule {
  severity: Severity
  find: (map: ScreenMap, guides: GuideId[]) => Fault[]
}

/**
 * What the guide product-structure says that can be decided from the map alone. An error is against
 * its Check section; a warning is against its steps, where a person may know better.
 */
export const RULES = {
  format: { severity: 'error', find: () => [] },
  'unknown-name': { severity: 'error', find: findUnknownNames },
  'listed-twice': { severity: 'error', find: findDuplicates },
  'area-count': { severity: 'error', find: findTooManyAreas },
  'area-name': { severity: 'error', find: findSystemNames },
  'not-an-area': { severity: 'error', find: (map) => findElsewhere(map, 'never') },
  'task-screen': { severity: 'error', find: findUnserved },
  'task-steps': { severity: 'error', find: findLongWays },
  'object-home': { severity: 'error', find: findHomeless },
  'address-depth': { severity: 'error', find: findDeepAddresses },
  'main-action': { severity: 'error', find: findDividedScreens },
  'area-condition': { severity: 'warning', find: (map) => findElsewhere(map, 'maybe') },
  'area-use': { severity: 'warning', find: findIdleAreas },
  'area-label': { severity: 'warning', find: findPoorLabels },
  'area-order': { severity: 'warning', find: findMisplaced },
  'vague-task': { severity: 'warning', find: findVagueTasks },
  people: { severity: 'warning', find: findIdlePeople },
  guess: { severity: 'warning', find: findGuesses },
} as const satisfies Record<string, Rule>

export type RuleName = keyof typeof RULES

export interface Finding extends Fault {
  rule: RuleName
  severity: Severity
}

/** Reads a map and lists what is wrong with it, in the order of its lines. */
export function judgeMap(text: string, guides: GuideId[]): { map: ScreenMap; findings: Finding[] } {
  const { map, problems } = parseMap(text)
  // A row that could not be read is missing everywhere else too, so the other rules wait for it.
  if (problems.length) return { map, findings: problems.map((problem) => ({ rule: 'format', severity: RULES.format.severity, ...problem })) }
  const names = Object.keys(RULES) as RuleName[]
  const findings = names.flatMap((rule) => RULES[rule].find(map, guides).map((fault): Finding => ({ rule, severity: RULES[rule].severity, ...fault })))
  return { map, findings: findings.sort((a, b) => a.line - b.line) }
}

const EVERYONE = 'everyone'

const isSame = (a: string, b: string) => a.toLowerCase() === b.toLowerCase()
const has = (names: string[], name: string) => names.some((other) => isSame(other, name))
const isAmong = (who: string[], person: Person) => has(who, person.who) || has(who, EVERYONE)
const partsOf = (address: string) => address.split('/').filter(Boolean)
const isValue = (part: string) => part.startsWith(':')
const isIn = (address: string, root: string) => address === root || (root !== '/' && address.startsWith(`${root}/`))

type Numbered = Area & { position: number }

/** The areas in the navigation, in its order. */
function numbered({ areas }: ScreenMap): Numbered[] {
  return areas.filter((area): area is Numbered => area.position !== undefined).sort((a, b) => a.position - b.position)
}

/** Two kinds of people who share no area each have a navigation of their own. */
function navigationsOf(map: ScreenMap): Numbered[][] {
  let sets: { people: Person[]; areas: Numbered[] }[] = []
  for (const area of numbered(map)) {
    const people = map.people.filter((person) => isAmong(area.who, person))
    const joined = sets.filter((set) => set.people.some((person) => people.includes(person)))
    const areas = [...joined.flatMap((set) => set.areas), area].sort((a, b) => a.position - b.position)
    sets = [...sets.filter((set) => !joined.includes(set)), { people: [...joined.flatMap((set) => set.people), ...people], areas }]
  }
  return sets.map(({ areas }) => areas)
}

/** The area with the longest address that this one begins with. */
function areaOf({ areas }: ScreenMap, address: string): Area | undefined {
  return areas.filter((area) => isIn(address, area.address)).sort((a, b) => b.address.length - a.address.length)[0]
}

function areasOfTask(map: ScreenMap, task: Task): Area[] {
  const areas = map.screens.filter(({ tasks }) => has(tasks, task.id)).map(({ address }) => areaOf(map, address))
  return [...new Set(areas.filter((area) => area !== undefined))]
}

function tasksIn(map: ScreenMap, area: Area, ...often: Frequency[]): Task[] {
  return map.tasks.filter((task) => often.includes(task.often) && areasOfTask(map, task).includes(area))
}

const objectsIn = ({ objects }: ScreenMap, area: Area) => objects.filter(({ home }) => isSame(home, area.name))

function findUnknownNames(map: ScreenMap, guides: GuideId[]): Fault[] {
  const people = map.people.map(({ who }) => who)
  const areas = map.areas.map(({ name }) => name)
  const tasks = map.tasks.map(({ id }) => id)
  const layouts = guides.filter(({ kind }) => kind === 'layout').map(({ id }) => id)
  const missing = (line: number, names: string[], known: string[], say: (name: string) => string) => names.filter((name) => !has(known, name)).map((name) => ({ line, message: say(name) }))
  const nobody = (name: string) => `PEOPLE has no ${name}. Write one of: ${people.join(', ')}, ${EVERYONE}.`
  const noArea = (name: string) => `AREAS has no ${name}. Write one of: ${areas.join(', ')}.`
  const noTask = (name: string) => `TASKS has no ${name}. Add the task, or take it out here.`
  return [
    ...[...map.tasks, ...map.areas].flatMap(({ line, who }) => missing(line, who, [...people, EVERYONE], nobody)),
    ...map.objects.flatMap(({ line, home, shownIn }) => missing(line, [home, ...shownIn], areas, noArea)),
    ...[...map.screens, ...map.overlays].flatMap((row) => missing(row.line, row.tasks, tasks, noTask)),
    ...missingScreens(map),
    ...map.screens.flatMap(({ line, guide }): Fault[] => {
      if (isNothing(guide) || layouts.includes(guide)) return []
      const wrong = guides.some(({ id }) => id === guide) ? `${guide} is a guide with rules, not a layout.` : `There is no guide called ${guide}.`
      return [{ line, message: `${wrong} Write one of: ${layouts.join(', ')}. Write none when no layout fits.` }]
    }),
  ]
}

function missingScreens(map: ScreenMap): Fault[] {
  const isScreen = (address: string) => map.screens.some((screen) => screen.address === address)
  return [
    ...map.areas.filter(({ address }) => !isScreen(address)).map(({ line, name, address }) => ({ line, message: `SCREENS has no ${address}. Add the screen that ${name} opens.` })),
    ...map.screens.filter(({ address }) => !areaOf(map, address)).map(({ line, address }) => ({ line, message: `${address} is in no area. Put it under the address of one, or add the place it opens from to AREAS, such as foot.` })),
    ...map.overlays.filter(({ address }) => !isScreen(address)).map(({ line, what, address }) => ({ line, message: `SCREENS has no ${address}. Give the address of the screen that ${what} opens over.` })),
  ]
}

function findDuplicates(map: ScreenMap): Fault[] {
  const twice = (rows: { line: number; value: string }[], instead: string) =>
    rows.flatMap(({ line, value }, index): Fault[] => {
      const first = rows.slice(0, index).find((row) => isSame(row.value, value))
      return first ? [{ line, message: `${value} is in line ${first.line} already. ${instead}` }] : []
    })
  return [
    ...twice(map.people.map(({ line, who }) => ({ line, value: who })), 'Write each kind of person once.'),
    ...twice(map.tasks.map(({ line, id }) => ({ line, value: id })), 'Give each task an id of its own.'),
    ...twice(map.objects.map(({ line, object }) => ({ line, value: object })), 'Keep one home; everywhere else it is a row or a link.'),
    ...twice(map.areas.map(({ line, name }) => ({ line, value: name })), 'Give each area a name of its own.'),
    ...twice(map.areas.map(({ line, address }) => ({ line, value: address })), 'Give each area an address of its own.'),
    ...twice(map.screens.map(({ line, address }) => ({ line, value: address })), 'Put the tasks of one address in one row, with one main action.'),
    ...twice(map.screens.map(({ line, title }) => ({ line, value: title })), 'Name each screen after what only it shows.'),
    ...navigationsOf(map).flatMap((areas) => twice(areas.map(({ line, position }) => ({ line, value: `Place ${position}` })), 'Number the areas from the top.')),
  ]
}

const MOST_AREAS = 7

function findTooManyAreas(map: ScreenMap): Fault[] {
  return navigationsOf(map)
    .filter((areas) => areas.length > MOST_AREAS)
    .map((areas) => ({ line: areas[MOST_AREAS].line, message: `There are ${areas.length} areas and ${MOST_AREAS} is the most. Join two that the same person uses in one sitting, until there are ${MOST_AREAS}.` }))
}

const SYSTEM_WORD = /\b(management|systems?|modules?|hubs?|cent(?:er|re)s?|services?|tools?|misc)\b/i

/** The word that makes it one, unless people do come for that: a salon has services. */
function systemWordIn(map: ScreenMap, area: Area): string | undefined {
  return objectsIn(map, area).some(({ object }) => isSameThing(object, area.name)) ? undefined : SYSTEM_WORD.exec(area.name)?.[0]
}

function findSystemNames(map: ScreenMap): Fault[] {
  return map.areas.flatMap((area): Fault[] => {
    const word = systemWordIn(map, area)
    return word ? [{ line: area.line, message: `"${word}" in ${area.name} says how the product is built, not what people find there. Use a word from TASKS.` }] : []
  })
}

const HOME = /^(home|today)$/i

interface Candidate {
  name: RegExp
  instead: string
  /** When it is an area after all. */
  unless?: (map: ScreenMap, area: Area) => boolean
  /** What is left for a person to judge then. */
  ask?: string
}

/** Step 5 of the guide, and what step 8 says about settings. */
const ELSEWHERE: Candidate[] = [
  { name: HOME, instead: "It is an area only when one person's daily tasks start in two or more areas. Take it out, and start in the area with the most daily tasks.", unless: isHomeNeeded },
  { name: /\b(dashboard|overview)$/i, instead: 'Put its numbers at the top of the area they count.' },
  { name: /\b(reports?|reporting|analytics)$/i, instead: 'Put each number in the area whose objects it counts.', unless: (map, area) => tasksIn(map, area, 'daily', 'weekly').length > 0, ask: 'It is an area only when its daily or weekly tasks compare areas. If they count one object, put them at the top of the area of that object.' },
  { name: /\bnotifications?$/i, instead: 'Make it a bell in the top bar that opens a popover.', unless: (map, area) => tasksIn(map, area, 'daily').length > 0 },
  { name: /^search$/i, instead: 'Make it a field or button in the top bar that opens a command-dialog.' },
  { name: /^(new|create|uploads?|import|export)$/i, instead: 'Make it a button on the list it adds to or takes from.' },
  { name: /\b(assistant|ai)\b/i, instead: 'Make it a button on the object it helps with. It is an area only when people come back to past conversations, and then those are an object with their home here.', unless: (map, area) => objectsIn(map, area).length > 0 },
  { name: /^(drafts?|archived?|trash|favou?rites?)$/i, instead: "Make it a filter on the object's list." },
  { name: /^(members|billing|integrations|api keys?|audit logs?|(.* )?settings)$/i, instead: 'Put it in the workspace settings, which open from the foot.' },
  { name: /^(profile|password|theme|sign out|help|account)$/i, instead: 'Put it in the account menu on the avatar.' },
  { name: /^(more|other|resources)$/i, instead: 'Give each thing in it a home.' },
]

function isHomeNeeded(map: ScreenMap, home: Area): boolean {
  return map.people.some((person) => {
    const daily = map.tasks.filter(({ often, who }) => often === 'daily' && isAmong(who, person))
    const areas = new Set(daily.flatMap((task) => areasOfTask(map, task)))
    areas.delete(home)
    return areas.size > 1
  })
}

/** Why an area in the navigation is none (`never`), or may be none (`maybe`). */
function elsewhere(map: ScreenMap, area: Area): { sure: 'never' | 'maybe'; message: string } | undefined {
  const whole = map.objects.find(({ parts }) => parts.some((part) => isSameThing(part, area.name)))
  if (whole) return { sure: 'never', message: `${area.name} is a part of ${whole.object} in line ${whole.line}. Show it on the page of that one.` }
  const candidate = ELSEWHERE.find(({ name }) => name.test(area.name))
  if (!candidate) return undefined
  // A gym has members and a shipper has reports, and people open one of them every day.
  if (objectsIn(map, area).some(({ object }) => isSameThing(object, area.name))) return { sure: 'maybe', message: `${area.name}: is it what people come for, or part of running the product? If the second: ${candidate.instead}` }
  if (!candidate.unless?.(map, area)) return { sure: 'never', message: `${area.name} is not an area. ${candidate.instead}` }
  return candidate.ask ? { sure: 'maybe', message: `${area.name}: ${candidate.ask}` } : undefined
}

function findElsewhere(map: ScreenMap, sure: 'never' | 'maybe'): Fault[] {
  return numbered(map).flatMap((area): Fault[] => {
    const found = elsewhere(map, area)
    return found?.sure === sure ? [{ line: area.line, message: found.message }] : []
  })
}

/** The areas that nothing above has sent elsewhere already, and that hold objects: Home only points to them. */
function realAreas(map: ScreenMap): (area: Area) => boolean {
  return (area) => !HOME.test(area.name) && !systemWordIn(map, area) && !elsewhere(map, area)
}

function findIdleAreas(map: ScreenMap): Fault[] {
  return numbered(map)
    .filter(realAreas(map))
    .flatMap((area): Fault[] => [
      ...(objectsIn(map, area).length ? [] : [{ line: area.line, message: `No object has its home in ${area.name}. Move its screens to the area whose objects they show.` }]),
      ...(tasksIn(map, area, 'daily', 'weekly').length ? [] : [{ line: area.line, message: `No daily or weekly task is done in ${area.name}. Make it a part of an area where one is.` }]),
    ])
}

const LABEL_WORDS = 2
const LABEL_CHARACTERS = 14

function findPoorLabels(map: ScreenMap): Fault[] {
  const used = map.tasks.flatMap(({ task }) => wordsOf(task))
  return numbered(map)
    .filter(realAreas(map))
    .flatMap(({ line, name }): Fault[] => {
      const words = wordsOf(name)
      const isLong = words.length > LABEL_WORDS || name.length > LABEL_CHARACTERS
      return [
        ...(isLong ? [{ line, message: `${name} has ${count(words.length, 'word')} and ${name.length} characters. ${LABEL_WORDS} words and ${LABEL_CHARACTERS} characters is the most.` }] : []),
        ...(words.some((word) => used.some((other) => isSameThing(word, other))) ? [] : [{ line, message: `No task says ${name}. Name the area with a word from TASKS.` }]),
      ]
    })
}

function findMisplaced(map: ScreenMap): Fault[] {
  const uses = (area: Area) => [tasksIn(map, area, 'daily').length, tasksIn(map, area, 'weekly').length]
  return navigationsOf(map).flatMap((areas) =>
    areas.filter(realAreas(map)).flatMap((area, index, all): Fault[] => {
      const above = all[index - 1]
      if (!above) return []
      const [[daily, weekly], [dailyAbove, weeklyAbove]] = [uses(area), uses(above)]
      if (daily < dailyAbove || (daily === dailyAbove && weekly <= weeklyAbove)) return []
      return [{ line: area.line, message: `${area.name} has ${daily} daily and ${count(weekly, 'weekly task')}, and ${above.name} above it has ${dailyAbove} and ${weeklyAbove}. Put ${area.name} first.` }]
    }),
  )
}

function findUnserved(map: ScreenMap): Fault[] {
  const screens = map.screens.filter(({ tasks }) => !tasks.length).map(({ line, title }) => ({ line, message: `${title} serves no task. Drop the screen, or write the task it is for in TASKS.` }))
  const tasks = map.tasks.flatMap((task): Fault[] => {
    const { line, id } = task
    if (!map.screens.some((screen) => has(screen.tasks, id))) return [{ line, message: `No screen in SCREENS has ${id}. Add it to the screen where the task is done.` }]
    const areas = areasOfTask(map, task)
    const locked = map.people.filter((person) => isAmong(task.who, person) && areas.length && !areas.some((area) => isAmong(area.who, person)))
    return locked.map(({ who }) => ({ line, message: `${who} does ${id} and does not see ${areas.map(({ name }) => name).join(' or ')}. Let them see the area, or give the task a screen where they are.` }))
  })
  return [...tasks, ...screens]
}

const MOST_STEPS: Record<Frequency, number> = { daily: 2, weekly: 3, rarely: 4 }

function findLongWays({ tasks }: ScreenMap): Fault[] {
  return tasks.flatMap(({ line, id, often, path, steps }): Fault[] => [
    ...(steps > MOST_STEPS[often] ? [{ line, message: `${id} takes ${steps} steps, and a ${often === 'rarely' ? 'rare' : often} task takes at most ${MOST_STEPS[often]}. Give it a shorter way, such as a button or a row on the start screen.` }] : []),
    ...(steps === path.length ? [] : [{ line, message: `The path of ${id} has ${count(path.length, 'press', 'presses')} and its last column says ${steps}. Write one entry for each press, with > between them.` }]),
  ])
}

/** How many parts at the start of every address belong to the workspace, such as `/w/:workspace`. */
function workspaceParts({ areas }: ScreenMap): number {
  const [first = [], ...others] = areas.map(({ address }) => partsOf(address))
  const differs = first.findIndex((part, index) => others.some((other) => other[index] !== part))
  return first.slice(0, differs < 0 ? first.length : differs).findLastIndex(isValue) + 1
}

function findHomeless(map: ScreenMap): Fault[] {
  const workspace = workspaceParts(map)
  const pages = map.screens.flatMap(({ line, address }) => {
    const parts = partsOf(address).slice(workspace)
    // With two values in it, it is the address of a part of the object.
    return isValue(parts.at(-1) ?? '') && parts.filter(isValue).length === 1 ? [{ line, address, list: parts.at(-2) ?? '' }] : []
  })
  const named = (object: string) => pages.filter(({ list }) => isSameThing(list, object))
  const taken = map.objects.flatMap(({ object }) => named(object))
  return map.objects.flatMap(({ line, object, home }): Fault[] => {
    const whole = map.objects.find(({ parts }) => parts.some((part) => isSameThing(part, object)))
    if (whole) return [{ line, message: `${object} is also a part of ${whole.object} in line ${whole.line}. Take it out of one of the two: it is an object only when people open it on its own.` }]
    const area = map.areas.find(({ name }) => isSame(name, home))
    if (!area) return []
    const byName = named(object)
    const [page, ...others] = byName.length ? byName : pages.filter((other) => !taken.includes(other) && isIn(other.address, area.address))
    if (!page) return [{ line, message: `No address in SCREENS ends in the :id of a ${object}. Add its page, such as ${area.address === '/' ? '' : area.address}/:id.` }]
    return [
      ...(isIn(page.address, area.address) ? [] : [{ line: page.line, message: `The home of ${object} is ${home}, and its page is at ${page.address}. Put it under ${area.address}.` }]),
      ...others.map((other) => ({ line: other.line, message: `${object} has its page at ${page.address} in line ${page.line} already. Link to that one.` })),
    ]
  })
}

const MOST_LEVELS = 3

function findDeepAddresses(map: ScreenMap): Fault[] {
  const workspace = workspaceParts(map)
  return map.screens.flatMap(({ line, address }): Fault[] => {
    const levels = partsOf(address).length - workspace
    if (levels <= MOST_LEVELS) return []
    return [{ line, message: `${address} has ${levels} parts, and ${MOST_LEVELS} is the most: area, object, part of the object. Give the last thing a home of its own and link to it, or show it in a tab or sheet.` }]
  })
}

/** `and` is left alone: "Save and close" is one button. */
const SEVERAL = /[,;+]|\s(?:\/|or)\s/i

function findDividedScreens({ screens }: ScreenMap): Fault[] {
  return screens
    .filter(({ mainAction }) => SEVERAL.test(mainAction))
    .map(({ line, title, mainAction }) => ({ line, message: `${title} has two main actions: ${mainAction}. Keep the one most people come for, or split the screen.` }))
}

const NO_RESULT = /^(view|manage|use|access)\b/i

function findVagueTasks({ tasks }: ScreenMap): Fault[] {
  return tasks.filter(({ task }) => NO_RESULT.test(task)).map(({ line, task }) => ({ line, message: `"${task}" has no result. Write what the person finds out or gets done.` }))
}

const MOST_TASKS = 10

function findIdlePeople({ people, tasks }: ScreenMap): Fault[] {
  const own = people.map((person) => tasks.filter(({ who }) => isAmong(who, person)).map(({ id }) => id))
  return people.flatMap(({ line, who }, index): Fault[] => {
    const total = own[index].length
    if (!total) return [{ line, message: `${who} has no task. Write what they come to do in TASKS, or take them out.` }]
    if (total > MOST_TASKS) return [{ line, message: `${who} has ${total} tasks and ${MOST_TASKS} is the most. Keep those they would miss first.` }]
    const same = own.slice(0, index).findIndex((other) => other.join() === own[index].join())
    return same < 0 ? [] : [{ line, message: `${who} has the same tasks as ${people[same].who}. Make them one kind of person, whatever their role.` }]
  })
}

function findGuesses({ guesses }: ScreenMap): Fault[] {
  return guesses.map(({ line }) => ({ line, message: 'What has a ? here is a guess. Ask somebody who knows, then take the ? out.' }))
}
