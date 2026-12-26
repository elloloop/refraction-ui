'use client'

import { useState } from 'react'
import { SearchBar, SearchResults, SearchResultItem } from '@refraction-ui/react-search-bar'
import { Glyph } from '../cast'

interface SearchBarExamplesProps {
  section: 'basic' | 'open' | 'recent' | 'states'
}

const guides = [
  { title: 'Take a payment', group: 'Payments' },
  { title: 'Payouts', group: 'Payments' },
  { title: 'Refund a payment', group: 'Payments' },
  { title: 'Invite a teammate', group: 'People' },
  { title: 'Change who can see a project', group: 'People' },
  { title: 'Leave a team', group: 'People' },
  { title: 'Import your calendar', group: 'Calendar' },
  { title: 'Plan a repeating meeting', group: 'Calendar' },
]

const find = (query: string) => {
  const words = query.trim().toLowerCase()
  return words ? guides.filter((guide) => `${guide.title} ${guide.group}`.toLowerCase().includes(words)) : []
}

type Guide = (typeof guides)[number]

const Row = ({ guide, ...props }: { guide: Guide; onClick?: () => void }) => (
  <SearchResultItem {...props}>
    <Glyph name="file" className="size-4 text-muted-foreground" />
    <span className="min-w-0 truncate">{guide.title}</span>
    <span className="ms-auto ps-3 text-xs text-muted-foreground">{guide.group}</span>
  </SearchResultItem>
)

function Guides() {
  const [query, setQuery] = useState('')
  const [results, setResults] = useState<Guide[]>()

  return (
    <SearchBar
      aria-label="Search guides"
      placeholder="Search guides"
      value={query}
      onValueChange={(value) => {
        setQuery(value)
        if (!value) setResults(undefined)
      }}
      onSearch={(value) => setResults(find(value))}
    >
      <SearchResults aria-label="Guides">
        {results?.map((guide) => (
          <Row
            key={guide.title}
            guide={guide}
            onClick={() => {
              setQuery(guide.title)
              setResults(undefined)
            }}
          />
        ))}
        {results?.length === 0 && (
          <li role="presentation" className="px-2 py-6 text-center text-muted-foreground">
            No guide says “{query}”.
          </li>
        )}
      </SearchResults>
    </SearchBar>
  )
}

function Recent() {
  const [recent, setRecent] = useState(['refund', 'invite a teammate'])
  return (
    <SearchBar
      aria-label="Search guides, or again"
      placeholder="Search guides"
      recentSearches={recent}
      onSearch={(value) => setRecent((before) => [value, ...before.filter((one) => one !== value)].slice(0, 5))}
    />
  )
}

export function SearchBarExamples({ section }: SearchBarExamplesProps) {
  if (section === 'basic') {
    return (
      <div className="rounded-xl border border-border bg-card p-8">
        <div className="mx-auto max-w-md">
          <Guides />
        </div>
      </div>
    )
  }

  if (section === 'recent') {
    return (
      <div className="rounded-xl border border-border bg-card p-8">
        <div className="mx-auto max-w-md">
          <Recent />
        </div>
      </div>
    )
  }

  if (section === 'open') {
    return (
      <div className="rounded-xl border border-border bg-card p-8">
        {/* The list floats, so the box keeps the room for it. */}
        <div className="mx-auto h-40 max-w-md">
          <SearchBar aria-label="Search guides, with results" defaultValue="pay">
            <SearchResults aria-label="Guides about pay">
              {find('pay').map((guide) => (
                <Row key={guide.title} guide={guide} />
              ))}
            </SearchResults>
          </SearchBar>
        </div>
      </div>
    )
  }

  return (
    <div className="rounded-xl border border-border bg-card p-8">
      <div className="mx-auto grid max-w-2xl gap-6 sm:grid-cols-2">
        <div className="space-y-2">
          <p className="text-sm font-medium text-foreground">Loading</p>
          <SearchBar aria-label="Loading" defaultValue="calendar" loading />
        </div>
        <div className="space-y-2">
          <p className="text-sm font-medium text-foreground">Disabled</p>
          <SearchBar aria-label="Disabled" placeholder="Search guides" disabled />
        </div>
        <div className="space-y-2">
          <p className="text-sm font-medium text-foreground">Read-only</p>
          <SearchBar aria-label="Read-only" defaultValue="calendar" readOnly />
        </div>
        <div className="space-y-2">
          <p className="text-sm font-medium text-foreground">Small</p>
          <SearchBar aria-label="Small" placeholder="Search guides" size="sm" />
        </div>
        <div className="space-y-2">
          <p className="text-sm font-medium text-foreground">Large</p>
          <SearchBar aria-label="Large" placeholder="Search guides" size="lg" />
        </div>
      </div>
    </div>
  )
}
