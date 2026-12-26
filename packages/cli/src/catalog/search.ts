import type { Catalog, Component, Part } from './types.js'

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
  picker: ['date-picker', 'time-picker', 'emoji-picker', 'select'],
  placeholder: ['skeleton', 'empty-state'],
  progress: ['progress-display', 'radial-gauge', 'steps'],
  snackbar: ['toast'],
  spinner: ['spinner', 'button', 'skeleton'],
  stepper: ['steps', 'wizard', 'numbered-steps'],
  tag: ['badge'],
  toggle: ['switch', 'segmented-control'],
  typeahead: ['combobox', 'command'],
  upload: ['file-upload'],
}

/** Words that say nothing about a component. */
const FILLER = new Set(['a', 'an', 'and', 'as', 'at', 'by', 'for', 'from', 'in', 'is', 'it', 'of', 'on', 'or', 'some', 'that', 'the', 'this', 'to', 'with'])

const WEIGHT = { exact: 100, start: 40, name: 25, synonym: 60, summary: 8, prop: 3 }

export interface Match {
  component: Component
  score: number
}

export function searchCatalog(catalog: Catalog, query: string): Match[] {
  const all = query.toLowerCase().split(/[^a-z0-9]+/).filter(Boolean)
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
