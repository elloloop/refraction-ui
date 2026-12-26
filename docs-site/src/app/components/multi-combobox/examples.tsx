'use client'

import * as React from 'react'
import { MultiCombobox, type MultiComboboxOption } from '@refraction-ui/react-multi-combobox'
import { Button } from '@refraction-ui/react-button'
import { Face, type CastMember } from '../cast'

interface Person extends MultiComboboxOption {
  value: CastMember
  email: string
}

const PEOPLE: Person[] = [
  { value: 'ada', label: 'Ada Lovelace', email: 'ada@example.com' },
  { value: 'alan', label: 'Alan Turing', email: 'alan@example.com' },
  { value: 'grace', label: 'Grace Hopper', email: 'grace@example.com' },
  { value: 'katherine', label: 'Katherine Johnson', email: 'katherine@example.com' },
  { value: 'margaret', label: 'Margaret Hamilton', email: 'margaret@example.com' },
  { value: 'edsger', label: 'Edsger Dijkstra', email: 'edsger@example.com', disabled: true },
  { value: 'barbara', label: 'Barbara Liskov', email: 'barbara@example.com' },
]

/** Simulated network latency for the async example. */
const SEARCH_DELAY_MS = 400
const MAX_REVIEWERS = 3

const TAGS: MultiComboboxOption[] = [
  { value: 'design', label: 'design' },
  { value: 'frontend', label: 'frontend' },
  { value: 'urgent', label: 'urgent' },
]

/** Stand-in for a server search; the component never fetches by itself. */
function searchPeople(query: string): Promise<Person[]> {
  const needle = query.trim().toLowerCase()
  return new Promise((resolve) => {
    setTimeout(() => {
      resolve(
        PEOPLE.filter(
          (p) => p.label.toLowerCase().includes(needle) || p.email.includes(needle),
        ),
      )
    }, SEARCH_DELAY_MS)
  })
}

interface MultiComboboxExamplesProps {
  section: 'basic' | 'async' | 'creatable' | 'max' | 'controlled'
}

export function MultiComboboxExamples({ section }: MultiComboboxExamplesProps) {
  if (section === 'basic') return <BasicExample />
  if (section === 'async') return <AsyncExample />
  if (section === 'creatable') return <CreatableExample />
  if (section === 'max') return <MaxExample />
  if (section === 'controlled') return <ControlledExample />
  return null
}

function Frame({ label, id, children }: { label: string; id: string; children: React.ReactNode }) {
  return (
    <div className="rounded-xl border border-border bg-card p-8">
      <div className="mx-auto max-w-md">
        <label htmlFor={id} className="mb-1.5 block text-sm font-medium text-foreground">
          {label}
        </label>
        {children}
      </div>
    </div>
  )
}

function BasicExample() {
  return (
    <Frame label="Invite people" id="mc-basic">
      <MultiCombobox
        inputId="mc-basic"
        options={PEOPLE}
        defaultValue={[PEOPLE[0], PEOPLE[3]]}
        placeholder="Add people…"
        renderOptionLeading={(person) => <Face who={person.value} />}
      />
    </Frame>
  )
}

function AsyncExample() {
  const [query, setQuery] = React.useState('')
  const [results, setResults] = React.useState<Person[]>([])
  const [loading, setLoading] = React.useState(false)

  React.useEffect(() => {
    let cancelled = false
    setLoading(true)
    searchPeople(query).then((found) => {
      if (cancelled) return
      setResults(found)
      setLoading(false)
    })
    return () => {
      cancelled = true
    }
  }, [query])

  return (
    <Frame label="Send a copy to" id="mc-async">
      <MultiCombobox
        inputId="mc-async"
        options={results}
        filter={false}
        loading={loading}
        query={query}
        onQueryChange={setQuery}
        placeholder="Search by name or email…"
        renderOptionLeading={(person) => <Face who={person.value} />}
      />
    </Frame>
  )
}

function CreatableExample() {
  const [tags, setTags] = React.useState<MultiComboboxOption[]>(TAGS)
  return (
    <Frame label="Labels" id="mc-create">
      <MultiCombobox
        inputId="mc-create"
        options={tags}
        defaultValue={TAGS.slice(0, 2)}
        placeholder="Add a label…"
        onCreate={(query) => {
          const created = { value: query.toLowerCase(), label: query }
          setTags((current) => [...current, created])
          return created
        }}
      />
    </Frame>
  )
}

function MaxExample() {
  return (
    <Frame label={`Reviewers, up to ${MAX_REVIEWERS}`} id="mc-max">
      <MultiCombobox
        inputId="mc-max"
        options={PEOPLE}
        defaultValue={PEOPLE.slice(0, MAX_REVIEWERS)}
        max={MAX_REVIEWERS}
        renderOptionLeading={(person) => <Face who={person.value} />}
      />
    </Frame>
  )
}

function ControlledExample() {
  const [value, setValue] = React.useState<Person[]>([PEOPLE[1], PEOPLE[4]])
  return (
    <Frame label="Group members" id="mc-controlled">
      <div className="space-y-4">
        <MultiCombobox
          inputId="mc-controlled"
          options={PEOPLE}
          value={value}
          onValueChange={setValue}
          name="members"
          renderOptionLeading={(person) => <Face who={person.value} />}
        />
        <p className="text-sm text-muted-foreground">
          {`Selected: ${value.map((p) => p.email).join(', ') || 'nobody'}`}
        </p>
        <Button variant="outline" size="sm" onClick={() => setValue([])}>
          Clear all
        </Button>
      </div>
    </Frame>
  )
}
