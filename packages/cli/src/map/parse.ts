/** Each block of the map and its columns, in the order the guide product-structure gives them. */
export const BLOCKS = {
  PEOPLE: ['who', 'comes to'],
  TASKS: ['id', 'who', 'task', 'how often', 'path from the start screen', 'steps'],
  OBJECTS: ['object', 'home', 'its parts', 'also shown in'],
  AREAS: ['place', 'name', 'address', 'who sees it'],
  SCREENS: ['address', 'title', 'tasks', 'main action', 'guide'],
  'OVER A SCREEN': ['address', 'what', 'tasks', 'place'],
} as const

type Block = keyof typeof BLOCKS

export const FREQUENCIES = ['daily', 'weekly', 'rarely'] as const
export type Frequency = (typeof FREQUENCIES)[number]

interface Line {
  line: number
}

export interface Person extends Line {
  who: string
}

export interface Task extends Line {
  id: string
  who: string[]
  task: string
  often: Frequency
  /** What is pressed on the way, one entry for each step. */
  path: string[]
  steps: number
}

export interface Thing extends Line {
  object: string
  home: string
  parts: string[]
  shownIn: string[]
}

export interface Area extends Line {
  /** The number in the navigation, or missing for one that opens from somewhere else, such as its foot. */
  position?: number
  name: string
  address: string
  who: string[]
}

export interface Screen extends Line {
  address: string
  title: string
  tasks: string[]
  mainAction: string
  guide: string
}

/** A sheet, dialog or anything else that opens over a screen. */
export interface Overlay extends Line {
  address: string
  what: string
  tasks: string[]
}

export interface ScreenMap {
  people: Person[]
  tasks: Task[]
  objects: Thing[]
  areas: Area[]
  screens: Screen[]
  overlays: Overlay[]
  /** Rows with a `?` after something nobody has confirmed yet. */
  guesses: Line[]
}

export interface Problem extends Line {
  message: string
}

type Row<Name extends Block> = Line & { values: Record<(typeof BLOCKS)[Name][number], string> }
type Rows = { [Name in Block]: Row<Name>[] }

const NAMES = Object.keys(BLOCKS) as Block[]
const HEADER = new RegExp(`^(${NAMES.join('|')})(?:\\s+(.*))?$`)
/** The map stands in a Markdown file, between two of these or before the next heading. */
const END = /^(```|#)/
/** How a cell says that there is nothing to say. */
const NOTHING = /^(-|–|—|none)$/i
const GUESS = /\s*\?$/

const headerOf = (name: Block) => `${name}   ${BLOCKS[name].join(' | ')}`
/** Without the slash at the end, which changes nothing. */
const toAddress = (text: string) => text.replace(/(.)\/+$/, '$1')
const split = (text: string, separator: string | RegExp) => text.split(separator).map((part) => part.trim()).filter((part) => part && !NOTHING.test(part))

/** Reads the map. What it could not read is in `problems`, and then the rest of the map says little. */
export function parseMap(text: string): { map: ScreenMap; problems: Problem[] } {
  const problems: Problem[] = []
  const guesses: Line[] = []
  const rows = readRows(text, problems, guesses)
  const tasks = rows.TASKS.flatMap(({ line, values }): Task[] => {
    const often = FREQUENCIES.find((frequency) => frequency === values['how often'].toLowerCase())
    const steps = Number(values.steps)
    if (!often) problems.push({ line, message: `"${values['how often']}" is not how often. Write ${FREQUENCIES.join(', ')}.` })
    if (!/^\d+$/.test(values.steps)) problems.push({ line, message: `"${values.steps}" is not a number of steps. Count what is pressed on the way.` })
    return often ? [{ line, id: values.id, who: split(values.who, ','), task: values.task, often, path: split(values['path from the start screen'], '>'), steps }] : []
  })
  const map: ScreenMap = {
    people: rows.PEOPLE.map(({ line, values }) => ({ line, who: values.who })),
    tasks,
    objects: rows.OBJECTS.map(({ line, values }) => ({ line, object: values.object, home: values.home, parts: split(values['its parts'], ','), shownIn: split(values['also shown in'], ',') })),
    areas: rows.AREAS.map(({ line, values }) => ({ line, ...(/^\d+$/.test(values.place) ? { position: Number(values.place) } : {}), name: values.name, address: toAddress(values.address), who: split(values['who sees it'], ',') })),
    screens: rows.SCREENS.map(({ line, values }) => ({ line, address: toAddress(values.address), title: values.title, tasks: split(values.tasks, /[\s,]+/), mainAction: values['main action'], guide: values.guide })),
    overlays: rows['OVER A SCREEN'].map(({ line, values }) => ({ line, address: toAddress(values.address), what: values.what, tasks: split(values.tasks, /[\s,]+/) })),
    guesses,
  }
  for (const { line, address } of [...map.areas, ...map.screens, ...map.overlays]) {
    if (!address.startsWith('/')) problems.push({ line, message: `"${address}" is not an address. Start it with /.` })
  }
  return { map, problems: problems.sort((a, b) => a.line - b.line) }
}

export const isNothing = (value: string) => NOTHING.test(value)

function readRows(text: string, problems: Problem[], guesses: Line[]): Rows {
  const rows: Rows = { PEOPLE: [], TASKS: [], OBJECTS: [], AREAS: [], SCREENS: [], 'OVER A SCREEN': [] }
  const lines = text.split(/\r?\n/)
  const found: Block[] = []
  let block: Block | undefined
  for (const [index, content] of lines.entries()) {
    const line = index + 1
    const header = HEADER.exec(content.trim())
    if (header) {
      block = header[1] as Block
      const columns = (header[2] ?? '').split('|').map((column) => column.trim().toLowerCase())
      if (columns.join('|') !== BLOCKS[block].join('|')) problems.push({ line, message: `The first line of this block is always: ${headerOf(block)}` })
      if (found.includes(block)) problems.push({ line, message: `${block} is here twice. Put its rows in one block.` })
      else if (found.some((other) => NAMES.indexOf(other) > NAMES.indexOf(block!))) problems.push({ line, message: `${block} is out of order. The blocks are ${NAMES.join(', ')}.` })
      found.push(block)
      continue
    }
    if (END.test(content)) block = undefined
    if (!block || !content.trim()) continue
    const row = readRow(BLOCKS[block], content)
    if (typeof row === 'string') problems.push({ line, message: row })
    else {
      if (row.isGuess) guesses.push({ line })
      ;(rows[block] as Line[]).push({ line, values: row.values } as Line)
    }
  }
  for (const name of NAMES) {
    if (!found.includes(name)) problems.push({ line: lines.length, message: `The block ${name} is missing. Add it, even with no rows: ${headerOf(name)}` })
  }
  return rows
}

/** The values by column, or what is wrong with the row. */
function readRow(columns: readonly string[], content: string): { values: Record<string, string>; isGuess: boolean } | string {
  const cells = content.split('|').map((cell) => cell.trim())
  if (cells.length !== columns.length) return `This row has ${cells.length} values and needs ${columns.length}: ${columns.join(' | ')}.`
  const empty = columns.filter((_, index) => !cells[index].replace(GUESS, ''))
  if (empty.length) return `Nothing is written under ${empty.join(', ')}. Write - when there is nothing.`
  return { values: Object.fromEntries(columns.map((column, index) => [column, cells[index].replace(GUESS, '')])), isGuess: cells.some((cell) => GUESS.test(cell)) }
}
