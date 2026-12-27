import { render, screen, waitFor, within } from '@testing-library/react'
import { describe, expect, it, vi } from 'vitest'
import { GuideText } from './guide-text'

vi.mock('shiki', () => ({
  createCssVariablesTheme: () => ({}),
  codeToHtml: async (code: string) => `<pre><code>${code}</code></pre>`,
}))

const show = (text: string, guide = 'data-list') => render(<GuideText guide={guide} text={text} />)

describe('GuideText', () => {
  it('gives each heading a place to link to and names its section after it', () => {
    show('## Small screens\n\nOne column.')
    expect(screen.getByRole('heading', { level: 2, name: 'Small screens' })).toHaveAttribute('id', 'small-screens')
    expect(screen.getByRole('region', { name: 'Small screens' })).toHaveTextContent('One column.')
  })

  it('shows a text as it is written, with the signs that mean something in HTML', () => {
    show('## The rule\n\nUse "A & B" when 2 < 3, and `<Button type="submit">`. A \\| is a \\|.')
    expect(screen.getByRole('region')).toHaveTextContent('Use "A & B" when 2 < 3, and <Button type="submit">. A | is a |.')
  })

  it('leads from the name of another guide to it, by its title', () => {
    show('## Use something else when\n\n- One at a time: `list-detail`.\n- Several kinds: `conversation`.')
    expect(screen.getByRole('link', { name: /list/i })).toHaveAttribute('href', '/layouts/list-detail')
    // The component of the same name is not what is meant here.
    expect(screen.getByRole('link', { name: /conversation/i }).getAttribute('href')).toMatch(/^\/layouts\/conversation/)
  })

  it('leads from the name of a component to it, and leaves words of the code alone', () => {
    show('## Arrangement\n\nA `DataTable` with `actions`, `getRowKey` and `conversation`. See `data-list`.')
    const links = screen.getAllByRole('link').map((link) => [link.textContent, link.getAttribute('href')?.replace(/\/$/, '')])
    expect(links).toEqual([
      ['DataTable', '/components/data-table'],
      ['conversation', '/components/conversation'],
    ])
  })

  it('puts what is wrong beside what is right', () => {
    show('## Mistakes\n\n- 12 numbers in `equal` cards → the 4 that matter.\n- Wrong: "Submit". Right: "Send invoice".')
    const [first, second] = screen.getAllByRole('listitem')
    expect(first).toHaveTextContent('Wrong: 12 numbers in equal cardsRight: the 4 that matter.')
    expect(second).toHaveTextContent('Wrong: "Submit".Right: "Send invoice".')
  })

  it('keeps an item that is no pair in a list', async () => {
    show('## Examples\n\n- Wrong: a pie. Right: a table.\n- Right, a table that sorts:\n\n```tsx\nconst a = 1\n```')
    expect(screen.getAllByRole('list')).toHaveLength(2)
    expect(screen.getByText('Right, a table that sorts:').closest('li')).toBeInTheDocument()
    expect(screen.getByRole('region', { name: 'Code' })).toHaveTextContent('const a = 1')
    await waitFor(() => expect(document.querySelector('[data-highlighted="true"]')).not.toBeNull())
  })

  it('names the column of each cell for a phone, where the head is not seen', () => {
    show('## How to decide\n\n| Task | Right |\n| --- | --- |\n| Rename | Inline |\n| Invite | |')
    const table = screen.getByRole('table')
    expect(within(table).getAllByRole('columnheader').map((cell) => cell.textContent)).toEqual(['Task', 'Right'])
    expect(within(table).getByRole('rowheader', { name: 'Rename' })).toBeInTheDocument()
    expect(within(table).getAllByRole('cell')[0]).toHaveTextContent('RightInline')
  })

  it('keeps the numbers of an ordered list and the list inside an item', () => {
    show('## The rule\n\n1. First.\n   - Inside.\n2. Second.')
    const [outer, inner] = screen.getAllByRole('list')
    expect(outer.tagName).toBe('OL')
    expect(within(inner).getByRole('listitem')).toHaveTextContent('Inside.')
  })

  it('stops the build at something it does not draw', () => {
    vi.spyOn(console, 'error').mockImplementation(() => {})
    expect(() => show('## The rule\n\n> A quote.')).toThrow('The guide data-list has blockquote')
    vi.mocked(console.error).mockRestore()
  })
})
