import type { Catalog, Component, Guide, Part } from './types.js'

/** What people call a component elsewhere, and the ids it has here. */
const SYNONYMS: Record<string, string[]> = {
  alert: ['callout', 'toast', 'dialog'],
  autocomplete: ['combobox', 'command'],
  banner: ['callout'],
  chart: ['charts', 'line-chart', 'funnel-chart'],
  chat: ['conversation', 'composer', 'message-row'],
  chip: ['badge', 'color-chip'],
  confirm: ['dialog'],
  datepicker: ['date-picker'],
  drawer: ['sheet'],
  dropdown: ['dropdown-menu', 'select', 'combobox'],
  expander: ['collapsible', 'accordion'],
  grid: ['card-grid', 'data-table'],
  icon: ['icon-button', 'icon-system'],
  label: ['field', 'badge'],
  link: ['button', 'link-card', 'nav-item'],
  loader: ['spinner', 'skeleton', 'progress-display'],
  loading: ['spinner', 'skeleton', 'button', 'progress-display'],
  menu: ['dropdown-menu', 'context-menu', 'command'],
  modal: ['dialog', 'sheet'],
  notification: ['toast', 'callout'],
  poll: ['question-flow'],
  picker: ['date-picker', 'time-picker', 'emoji-picker', 'select'],
  placeholder: ['skeleton', 'empty-state'],
  questionnaire: ['question-flow'],
  quiz: ['question-flow'],
  conversational: ['question-flow'],
  progress: ['progress-display', 'radial-gauge', 'steps'],
  snackbar: ['toast'],
  spinner: ['spinner', 'button', 'skeleton'],
  stepper: ['steps', 'wizard', 'numbered-steps'],
  survey: ['question-flow'],
  tag: ['badge'],
  toggle: ['switch', 'segmented-control'],
  typeahead: ['combobox', 'command'],
  typeform: ['question-flow'],
  upload: ['file-upload'],
}

/** Words that say nothing about a component. */
const FILLER = new Set(['a', 'an', 'and', 'as', 'at', 'by', 'for', 'from', 'in', 'is', 'it', 'of', 'on', 'or', 'some', 'that', 'the', 'this', 'to', 'with'])

/** Words that say nothing about one guide, because every guide is about them. */
const GUIDE_FILLER = new Set([...FILLER, 'app', 'layout', 'page', 'screen', 'ui', 'view'])

const WEIGHT = { exact: 100, start: 40, name: 25, synonym: 60, summary: 8, prop: 3 }

export interface Match {
  component: Component
  score: number
}

function wordsOf(text: string): string[] {
  return text.toLowerCase().split(/[^a-z0-9]+/).filter(Boolean)
}

export function searchCatalog(catalog: Catalog, query: string): Match[] {
  const all = wordsOf(query)
  const words = all.filter((word) => !FILLER.has(word))
  const phrase = all.join('-')
  return catalog.components
    .map((component) => ({ component, score: scorePhrase(component, phrase) + words.reduce((sum, word) => sum + scoreWord(component, word), 0) }))
    .filter((match) => match.score > 0)
    .sort((a, b) => b.score - a.score || a.component.id.localeCompare(b.component.id))
}

function scorePhrase(component: Component, phrase: string): number {
  if (!phrase) return 0
  const compact = phrase.replace(/-/g, '')
  const exact = component.id === phrase || component.parts.some((part) => part.name.toLowerCase() === compact)
  return exact ? WEIGHT.exact : 0
}

function scoreWord(component: Component, word: string): number {
  const names = [component.id, ...component.parts.map((part) => part.name.toLowerCase())]
  const synonyms = SYNONYMS[word] ?? SYNONYMS[word.replace(/s$/, '')] ?? []
  const rank = synonyms.indexOf(component.id)
  let score = rank === -1 ? 0 : WEIGHT.synonym - rank
  if (names.some((name) => name.startsWith(word))) score += WEIGHT.start
  else if (names.some((name) => name.includes(word))) score += WEIGHT.name
  if (`${component.summary} ${component.category}`.toLowerCase().includes(word)) score += WEIGHT.summary
  if (component.parts.some((part) => part.props.some((prop) => prop.name.toLowerCase().includes(word)))) score += WEIGHT.prop
  return score
}

export function findPart(catalog: Catalog, name: string): { component: Component; part: Part } | undefined {
  // A Dart class is found by its own name too, when what it has is `RefractionDialog.show`.
  for (const matches of [(part: Part) => part.name === name, (part: Part) => part.name.startsWith(`${name}.`)]) {
    for (const component of catalog.components) {
      const part = component.parts.find(matches)
      if (part) return { component, part }
    }
  }
  return undefined
}

/** A component by its id or by the name of any of its parts, in any case. */
export function findComponent(catalog: Catalog, name: string): Component | undefined {
  const wanted = name.toLowerCase()
  return (
    catalog.components.find((component) => component.id === wanted) ??
    catalog.components.find((component) => component.parts.some((part) => part.name.toLowerCase() === wanted.replace(/[-\s]/g, ''))) ??
    catalog.components.find((component) => component.parts.some((part) => part.name.toLowerCase().startsWith(`${wanted}.`)))
  )
}

/** The guides about these words, best first. */
export function searchGuides(guides: Guide[], query: string): Guide[] {
  const phrase = wordsOf(query).join('-')
  const words = wordsOf(query).filter((word) => !GUIDE_FILLER.has(word))
  return guides
    .map((guide) => ({ guide, score: scoreGuide(guide, phrase, words) }))
    .filter(({ score }) => score > 0)
    .sort((a, b) => b.score - a.score || a.guide.id.localeCompare(b.guide.id))
    .map(({ guide }) => guide)
}

function scoreGuide({ id, title, synonyms, summary }: Guide, phrase: string, words: string[]): number {
  const names = [id, title, ...synonyms].map(wordsOf)
  const exact = names.some((name) => name.join('-') === phrase) ? WEIGHT.exact : 0
  const telling = names.map((name) => name.filter((word) => !GUIDE_FILLER.has(word))).filter((name) => name.length)
  const whole = telling.some((name) => name.every((token) => words.some((word) => isWord(token, word)))) ? WEIGHT.synonym : 0
  const named = words.filter((word) => telling.flat().some((token) => isWord(token, word)))
  const summarised = words.filter((word) => wordsOf(summary).some((token) => isWord(token, word)))
  // Most searches are for a component. A guide that only shares a word with one would be in the way.
  if (!whole && words.some((word) => !named.includes(word) && !summarised.includes(word))) return exact
  return exact + whole + named.length * WEIGHT.name + summarised.length * WEIGHT.summary
}

const SHORTEST_START = 3

/** A plural and the start of a word count as the word: `forms` is `form`, and `nav` is `navigation`. */
function isWord(token: string, word: string): boolean {
  if (word.length < SHORTEST_START) return token === word
  return token.startsWith(word.length > SHORTEST_START ? word.replace(/s$/, '') : word)
}

/** A guide by its id or its title, in any case. */
export function findGuide(guides: Guide[], name: string): Guide | undefined {
  const wanted = wordsOf(name).join('-')
  return guides.find((guide) => guide.id === wanted) ?? guides.find((guide) => wordsOf(guide.title).join('-') === wanted)
}
