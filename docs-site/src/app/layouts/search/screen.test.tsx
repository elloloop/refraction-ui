import { cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'
import SearchLayout, { type SearchLayoutState } from './screen'

// Finding things by role in a whole screen takes seconds on a busy machine.
vi.setConfig({ testTimeout: 30_000 })

afterEach(cleanup)

const field = () => screen.getByRole('searchbox') as HTMLInputElement
const heading = () => screen.getByRole('heading', { level: 1 })
const status = () => screen.getByRole('status').textContent
const search = (query: string) => fireEvent.change(field(), { target: { value: query } })
const results = () =>
  within(screen.getByRole('region', { name: 'Results' }))
    .queryAllByRole('link')
    .map((link) => link.textContent)

describe('SearchLayout', () => {
  it.each<[SearchLayoutState, string]>([
    ['ready', 'Results for “harbour”'],
    ['loading', 'Results for “harbour”'],
    ['empty', 'Search'],
    ['error', 'Results for “harbour”'],
  ])('has one main heading and the field while %s', (state, title) => {
    render(<SearchLayout state={state} />)
    expect(screen.getAllByRole('heading', { level: 1 })).toHaveLength(1)
    expect(heading().textContent).toBe(title)
    expect(field()).toBeTruthy()
  })

  it('puts matches in the title first, and marks why each result matched', () => {
    render(<SearchLayout />)
    expect(status()).toBe('13 results')
    expect(results().slice(0, 3)).toEqual(['Harbour Street library', 'Harbour Street site survey', 'Mina Okafor in Harbour Street library'])
    const rows = within(screen.getByRole('region', { name: 'Results' })).getAllByRole('listitem')
    expect(rows).toHaveLength(10)
    for (const row of rows) {
      const marks = [...row.querySelectorAll('mark')].map((mark) => mark.textContent?.toLowerCase())
      expect(marks).toContain('harbour')
    }
  })

  it('searches as somebody types, in any case and order of words', () => {
    render(<SearchLayout />)
    search('PLAN cost')
    expect(heading().textContent).toBe('Results for “PLAN cost”')
    expect(results()).toEqual(['Stage 2 cost plan', 'Ada Ferreira to you'])
  })

  it('shows the rest and moves the focus to the first new result', () => {
    render(<SearchLayout />)
    fireEvent.click(screen.getByRole('button', { name: 'Show 3 more' }))
    expect(results()).toHaveLength(13)
    expect(document.activeElement).toBe(screen.getAllByRole('link')[10])
    expect(screen.queryByRole('button', { name: /^Show \d+ more$/ })).toBeNull()
  })

  it('counts each kind and shows one of them', () => {
    render(<SearchLayout />)
    const kinds = within(screen.getByRole('radiogroup', { name: 'Kind' })).getAllByRole('radio')
    expect(kinds.map((kind) => kind.textContent)).toEqual(['All 13', 'Projects 2', 'Documents 5', 'Messages 4', 'People 2'])
    fireEvent.click(kinds[1])
    expect(results()).toEqual(['Harbour Street library', 'North quay ferry terminal'])
    expect(status()).toBe('2 of 13 results')
  })

  it('sorts by date and by name', () => {
    render(<SearchLayout />)
    const sort = screen.getByRole('combobox', { name: 'Sort by' })
    fireEvent.change(sort, { target: { value: 'newest' } })
    expect(results().slice(0, 2)).toEqual(['Harbour Street library', 'Ruben Castell in Site team'])
    fireEvent.change(sort, { target: { value: 'name' } })
    expect(results()[0]).toBe('Ada Ferreira to you')
  })

  it('filters from the sheet of a phone, which says how many are left', () => {
    render(<SearchLayout />)
    fireEvent.click(screen.getByRole('button', { name: 'Filters' }))
    const sheet = within(screen.getByRole('dialog', { name: 'Filters' }))
    fireEvent.click(sheet.getByRole('radio', { name: 'Past week' }))
    fireEvent.click(sheet.getByRole('checkbox', { name: 'Ada Ferreira' }))
    fireEvent.click(sheet.getByRole('button', { name: 'Show 2 results' }))
    expect(screen.queryByRole('dialog')).toBeNull()
    expect(results()).toEqual(['Stage 2 cost plan', 'Ada Ferreira to you'])
    expect(status()).toBe('2 of 13 results')
    const trigger = screen.getByRole('button', { name: 'Filters 2 on' })
    expect(document.activeElement).toBe(trigger)
  })

  it('offers a search that finds something when a word is spelled wrong', () => {
    render(<SearchLayout />)
    search('harbor')
    expect(screen.getByRole('heading', { name: 'Nothing matches “harbor”' })).toBeTruthy()
    fireEvent.click(screen.getByRole('button', { name: 'harbour 13 results' }))
    expect(field().value).toBe('harbour')
    expect(status()).toBe('13 results')
    expect(document.activeElement).toBe(heading())
  })

  it('offers to clear the search when nothing comes close', () => {
    render(<SearchLayout />)
    search('zeppelin')
    fireEvent.click(within(screen.getByRole('region', { name: 'Results' })).getByRole('button', { name: 'Clear search' }))
    expect(field().value).toBe('')
    expect(document.activeElement).toBe(field())
    expect(heading().textContent).toBe('Search')
  })

  it('says when the filters, the kind or the archive hold the matches back', () => {
    render(<SearchLayout />)
    fireEvent.click(screen.getByRole('radio', { name: 'Projects 2' }))
    search('lighting')
    expect(screen.getByRole('heading', { name: 'No projects match “lighting”' })).toBeTruthy()
    fireEvent.click(screen.getByRole('button', { name: 'Show all kinds' }))
    expect(results()).toEqual(['Reading room lighting study'])

    fireEvent.click(screen.getByRole('radio', { name: 'Past week' }))
    expect(screen.getByRole('heading', { name: 'Nothing matches with these filters' })).toBeTruthy()
    fireEvent.click(within(screen.getByRole('region', { name: 'Results' })).getByRole('button', { name: 'Clear filters' }))
    expect(results()).toEqual(['Reading room lighting study'])

    search('fee proposal')
    fireEvent.click(screen.getByRole('button', { name: 'Include archived' }))
    expect(results()).toEqual(['Harbour Street fee proposal'])
  })

  it('shows recent searches before typing, runs one, and forgets one', () => {
    render(<SearchLayout state="empty" />)
    fireEvent.click(screen.getByRole('button', { name: 'Remove “lighting” from recent searches' }))
    expect(screen.queryByRole('button', { name: 'lighting' })).toBeNull()
    fireEvent.click(screen.getByRole('button', { name: 'cost plan' }))
    expect(heading().textContent).toBe('Results for “cost plan”')

    fireEvent.click(screen.getByRole('button', { name: 'Clear search' }))
    const recent = within(screen.getByRole('region', { name: 'Recent searches' }))
    expect(recent.getAllByRole('listitem').map((row) => row.textContent)).toEqual(['cost plan', 'harbour', 'mina okafor'])
    fireEvent.click(recent.getByRole('button', { name: 'Clear all' }))
    expect(recent.getByText('Searches you run show up here.')).toBeTruthy()
  })

  it('remembers a search on Enter and not while somebody types', () => {
    render(<SearchLayout state="empty" />)
    search('crane')
    search('')
    expect(screen.queryByRole('button', { name: 'crane' })).toBeNull()
    search('crane')
    fireEvent.submit(screen.getByRole('search'))
    search('')
    expect(screen.getByRole('button', { name: 'crane' })).toBeTruthy()
  })

  it('goes to the field with "/" and through the results with the arrows', () => {
    render(<SearchLayout />)
    fireEvent.keyDown(document.body, { key: '/' })
    expect(document.activeElement).toBe(field())
    const links = screen.getAllByRole('link')
    fireEvent.keyDown(field(), { key: 'ArrowDown' })
    expect(document.activeElement).toBe(links[0])
    fireEvent.keyDown(links[0], { key: 'ArrowDown' })
    expect(document.activeElement).toBe(links[1])
    fireEvent.keyDown(links[1], { key: 'ArrowUp' })
    fireEvent.keyDown(links[0], { key: 'ArrowUp' })
    expect(document.activeElement).toBe(field())
  })

  it('keeps the words and the kinds, without counts, while loading', () => {
    render(<SearchLayout state="loading" />)
    expect(field().value).toBe('harbour')
    expect(status()).toBe('Searching…')
    expect(screen.getByRole('region', { name: 'Results' }).getAttribute('aria-busy')).toBe('true')
    expect(screen.getByRole('radio', { name: 'Documents' })).toBeTruthy()
    expect(results()).toEqual([])
  })

  it('keeps the words after an error and tries again', () => {
    render(<SearchLayout state="error" />)
    expect(within(screen.getByRole('alert')).getByRole('heading', { name: 'Results could not be loaded' })).toBeTruthy()
    expect(field().value).toBe('harbour')
    fireEvent.click(screen.getByRole('button', { name: 'Try again' }))
    expect(status()).toBe('13 results')
  })
})
