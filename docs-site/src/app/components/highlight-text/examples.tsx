'use client'

import * as React from 'react'
import { Checkbox } from '@refraction-ui/react-checkbox'
import { Input } from '@refraction-ui/react-input'
import { HighlightText, splitHighlightQuery } from '@refraction-ui/react-highlight-text'

export type HighlightTextExampleSection =
  | 'search'
  | 'diacritics'
  | 'whole-word'
  | 'ranges'

interface HighlightTextExamplesProps {
  section: HighlightTextExampleSection
}

const frame = 'rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-8'

const RECIPES = [
  { title: 'Crème brûlée', note: 'Dessert, 45 minutes' },
  { title: 'Ice cream sandwich', note: 'Dessert, 10 minutes' },
  { title: 'Creamed spinach', note: 'Side, 20 minutes' },
  { title: 'Tomato soup with cream', note: 'Starter, 30 minutes' },
  { title: 'Lemon tart', note: 'Dessert, 1 hour' },
]

function Case({ label, children }: { label: string; children: React.ReactNode }) {
  return (
    <>
      <dt className="text-muted-foreground">{label}</dt>
      <dd className="mb-2 sm:mb-0">{children}</dd>
    </>
  )
}

const cases = `${frame} grid gap-x-8 gap-y-1 text-sm text-foreground sm:grid-cols-[auto_1fr] sm:gap-y-3`

export function HighlightTextExamples({ section }: HighlightTextExamplesProps) {
  if (section === 'search') return <SearchExample />

  if (section === 'diacritics') {
    return (
      <dl className={cases}>
        <Case label="“creme” as it is">
          <HighlightText text="Crème brûlée, CREME CARAMEL" query="creme" />
        </Case>
        <Case label="“creme” with diacriticSensitive">
          <HighlightText text="Crème brûlée, CREME CARAMEL" query="creme" diacriticSensitive />
        </Case>
        <Case label="“creme” with caseSensitive">
          <HighlightText text="Crème brûlée, crème caramel" query="creme" caseSensitive />
        </Case>
      </dl>
    )
  }

  if (section === 'whole-word') {
    return (
      <dl className={cases}>
        <Case label="“cat” as it is">
          <HighlightText text="The cat sat on the garden catalogue." query="cat" />
        </Case>
        <Case label="“cat” with wholeWord">
          <HighlightText text="The cat sat on the garden catalogue." query="cat" wholeWord />
        </Case>
      </dl>
    )
  }

  if (section === 'ranges') {
    // The letters a loose search found for "cmdp".
    return (
      <dl className={cases}>
        <Case label="“cmdp”, found letter by letter">
          <HighlightText
            text="Command palette"
            ranges={[
              { start: 0, end: 1 },
              { start: 2, end: 3 },
              { start: 6, end: 7 },
              { start: 8, end: 9 },
            ]}
          />
        </Case>
      </dl>
    )
  }

  return null
}

function SearchExample() {
  const inputId = React.useId()
  const [query, setQuery] = React.useState('creme cream')
  const [caseSensitive, setCaseSensitive] = React.useState(false)
  const [wholeWord, setWholeWord] = React.useState(false)
  const terms = React.useMemo(() => splitHighlightQuery(query), [query])

  return (
    <div className={`${frame} space-y-4`}>
      <div className="space-y-2">
        <label htmlFor={inputId} className="block text-sm font-medium text-foreground">
          Search recipes
        </label>
        <Input
          id={inputId}
          type="search"
          value={query}
          onChange={(event) => setQuery(event.target.value)}
          className="max-w-sm"
          placeholder="Try “lemon tart”"
        />
      </div>
      <div className="flex flex-wrap gap-4 text-sm text-foreground">
        <label className="inline-flex min-h-11 items-center gap-2">
          <Checkbox checked={caseSensitive} onCheckedChange={(checked) => setCaseSensitive(checked === true)} />
          Match case
        </label>
        <label className="inline-flex min-h-11 items-center gap-2">
          <Checkbox checked={wholeWord} onCheckedChange={(checked) => setWholeWord(checked === true)} />
          Whole words
        </label>
      </div>
      <ul className="divide-y divide-border rounded-md border border-border text-sm text-foreground">
        {RECIPES.map(({ title, note }) => (
          <li key={title} className="flex items-baseline justify-between gap-4 px-3 py-2">
            <HighlightText
              text={title}
              query={terms}
              caseSensitive={caseSensitive}
              wholeWord={wholeWord}
            />
            <span className="shrink-0 text-xs text-muted-foreground">{note}</span>
          </li>
        ))}
      </ul>
    </div>
  )
}
