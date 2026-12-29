// @vitest-environment jsdom
import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import { SortableList } from '../src/sortable-list.js'

interface Item {
  id: string
  label: string
}

const items: Item[] = [
  { id: 'a', label: 'Alpha' },
  { id: 'b', label: 'Beta' },
  { id: 'c', label: 'Gamma' },
]

const render = (props: Partial<React.ComponentProps<typeof SortableList<Item>>> = {}) =>
  renderToString(
    React.createElement(SortableList<Item>, {
      items,
      getKey: (item) => item.id,
      renderItem: (item) => React.createElement('span', null, item.label),
      ...props,
    }),
  )

describe('SortableList (SSR)', () => {
  it('renders role=list on the container', () => {
    const html = render()
    expect(html).toContain('role="list"')
  })

  it('renders one role=listitem per item', () => {
    const html = render()
    expect((html.match(/role="listitem"/g) ?? []).length).toBe(items.length)
  })

  it('renders a grip button (aria-label="Reorder item") per row', () => {
    const html = render()
    expect((html.match(/aria-label="Reorder item"/g) ?? []).length).toBe(
      items.length,
    )
  })

  it('names each grip after its item', () => {
    const page = new DOMParser().parseFromString(render(), 'text/html')
    const names = [...page.querySelectorAll('button')].map((grip) =>
      grip.getAttribute('aria-labelledby')!.split(' ').map((id) => {
        const part = page.getElementById(id)!
        return part.getAttribute('aria-label') ?? part.textContent
      }).join(' '),
    )
    expect(names).toEqual(['Reorder item Alpha', 'Reorder item Beta', 'Reorder item Gamma'])
  })

  it('takes the name of the grips in other words', () => {
    const html = render({ gripLabel: 'Zeile verschieben' })
    expect((html.match(/aria-label="Zeile verschieben"/g) ?? []).length).toBe(items.length)
    expect(html).not.toContain('Reorder item')
  })

  it('gives the name to a grip of the caller too', () => {
    const labels: string[] = []
    render({ renderItem: (item, { dragHandleProps }) => {
      labels.push(dragHandleProps['aria-labelledby'])
      return item.label
    } })
    expect(new Set(labels).size).toBe(items.length)
  })

  it('renders item content via renderItem', () => {
    const html = render()
    expect(html).toContain('Alpha')
    expect(html).toContain('Beta')
    expect(html).toContain('Gamma')
  })

  it('applies a custom className to the container', () => {
    const html = render({ className: 'my-custom-list' })
    expect(html).toContain('my-custom-list')
  })

  it('breaks a long word, and shows that a disabled list takes no press', () => {
    expect(render()).toContain('[overflow-wrap:anywhere]')
    expect(render({ disabled: true })).toContain('cursor-not-allowed')
  })

  it('applies data-component attribute', () => {
    const html = render()
    expect(html).toContain('data-component="sortable-list"')
  })

  it('only the grip starts a drag, and not in a disabled list', () => {
    const draggable = (html: string) => (html.match(/<(\w+)[^>]*draggable="true"/g) ?? []).map((tag) => tag.slice(1, 7))
    expect(draggable(render())).toEqual(['button', 'button', 'button'])
    expect(draggable(render({ disabled: true }))).toEqual([])
  })
})
