import { render, screen, within } from '@testing-library/react'
import { describe, expect, it, vi } from 'vitest'
import { families, layouts, rules } from '@/app/layouts/guides'
import { LayoutGallery, leavesAGap } from './gallery'

const prefetch = vi.fn()
vi.mock('next/navigation', () => ({ useRouter: () => ({ prefetch }), usePathname: () => '/layouts/' }))

describe('LayoutGallery', () => {
  it('has a tile for each layout, in its family', () => {
    render(<LayoutGallery />)
    for (const { name, layouts } of families) {
      const tiles = within(screen.getByRole('region', { name })).getAllByRole('link')
      expect(tiles.map((tile) => tile.textContent)).toEqual(layouts.map(({ title }) => title))
    }
  })

  it('has the rules as a list to read', () => {
    render(<LayoutGallery />)
    const list = within(screen.getByRole('region', { name: 'Arrange a product' }))
    expect(list.getAllByRole('link').map((link) => link.textContent)).toEqual(rules.map(({ title }) => title))
    for (const { summary } of rules) expect(list.getByText(summary)).toBeInTheDocument()
  })

  it('loads no screen before the page is laid out', () => {
    const { container } = render(<LayoutGallery />)
    expect(container.querySelectorAll('iframe')).toHaveLength(0)
    expect(screen.getAllByRole('heading', { level: 3 })).toHaveLength(layouts.length + rules.length)
  })

  it('leaves no gap in two columns', () => {
    const family = (sizes: string[]) => ({ layouts: sizes.map((size) => ({ size })) }) as Parameters<typeof leavesAGap>[0]
    expect(leavesAGap(family(['lead', 'plain']))).toBe(true)
    expect(leavesAGap(family(['wide', 'plain', 'phone']))).toBe(false)
  })
})
