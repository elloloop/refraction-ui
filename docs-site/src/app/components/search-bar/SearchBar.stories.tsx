import type * as React from 'react'
import {
  SearchBar,
  SearchResults,
  SearchResultItem,
} from '@refraction-ui/react-search-bar'
import { SearchBarExamples } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Inputs/SearchBar' }
export default meta

const longText = 'a-very-long-search-that-does-not-fit-into-the-bar-or-into-its-row'

/** Every state, and the open list with a short, a long and an active row. */
export const Everything = {
  render: () => (
    <div className="grid h-72 grid-cols-3 content-start items-start gap-4">
      <SearchBar aria-label="Empty" placeholder="Search components…" />
      <SearchBar aria-label="Long placeholder" placeholder={longText} />
      <SearchBar aria-label="Filled" defaultValue="calendar" />
      <SearchBar aria-label="Loading" defaultValue="calendar" loading />
      <SearchBar aria-label="Disabled" defaultValue="calendar" disabled />
      <SearchBar aria-label="Read-only" defaultValue="calendar" readOnly />
      <SearchBar aria-label="Small" defaultValue="calendar" size="sm" />
      <SearchBar aria-label="Large" defaultValue="calendar" size="lg" />
      <SearchBar aria-label="No rows yet" defaultValue="cal">
        <SearchResults />
      </SearchBar>
      <SearchBar aria-label="With results" defaultValue="cal">
        <SearchResults aria-label="Results">
          <SearchResultItem>Calendar</SearchResultItem>
          <SearchResultItem>Callout</SearchResultItem>
          <SearchResultItem>
            <span className="truncate">{longText}</span>
          </SearchResultItem>
        </SearchResults>
      </SearchBar>
      <SearchBar aria-label="Long value" defaultValue={longText} />
    </div>
  ),
}

/** A brand's own search bar, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="h-40 w-80"
      style={{
        '--rfr-search-bar-radius': '999px',
        '--rfr-search-bar-height': '3rem',
        '--rfr-search-bar-padding-x': '1.25rem',
        '--rfr-search-bar-bg': 'hsl(var(--muted))',
        '--rfr-search-bar-border': 'transparent',
        '--rfr-search-bar-shadow': 'none',
        '--rfr-menu-radius': '1.25rem',
        '--rfr-menu-padding-x': '0.5rem',
        '--rfr-menu-padding-y': '0.5rem',
      } as React.CSSProperties}
    >
      <SearchBar aria-label="Search" defaultValue="cal">
        <SearchResults aria-label="Results">
          <SearchResultItem>Calendar</SearchResultItem>
          <SearchResultItem>Callout</SearchResultItem>
        </SearchResults>
      </SearchBar>
    </div>
  ),
}

export const Basic = { render: () => <SearchBarExamples section="basic" /> }

/** Open, as the focus is in the empty field. */
export const Recent = {
  render: () => (
    <div className="h-56 w-80">
      <SearchBar
        aria-label="Search guides"
        placeholder="Search guides"
        recentSearches={['refund', 'invite a teammate', longText]}
        autoFocus
      />
    </div>
  ),
}

export const Loading = {
  render: () => (
    <div className="max-w-md w-full pb-14">
      <SearchBar
        aria-label="Search components"
        placeholder="Search components…"
        defaultValue="cal"
        loading
      >
        <SearchResults aria-label="Results">
          <SearchResultItem>Calendar</SearchResultItem>
        </SearchResults>
      </SearchBar>
    </div>
  ),
}
