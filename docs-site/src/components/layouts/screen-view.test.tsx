import { fireEvent, render, screen } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import { ThemeProvider } from '@refraction-ui/react-theme'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { ScreenView } from './screen-view'
import { hear } from './testing'

vi.mock('@/app/layouts/screens.generated', () => ({
  screens: {
    sample: async () => ({
      default: ({ state }: { state: string }) => (
        <main>
          <h1>{state}</h1>
          <input aria-label="Name" />
          <a href="/orders">Orders</a>
          <a href="#orders">Orders here</a>
        </main>
      ),
    }),
  },
}))

const parent = { postMessage: vi.fn() } as unknown as Window

const show = () =>
  render(
    <ThemeProvider>
      <ScreenView id="sample" states={['ready', 'empty']} />
    </ThemeProvider>,
  )

const heading = (name: string) => screen.findByRole('heading', { name })

beforeEach(() => vi.stubGlobal('parent', parent))

afterEach(() => {
  vi.mocked(parent.postMessage).mockClear()
  vi.unstubAllGlobals()
  window.history.replaceState(null, '', '/')
  localStorage.clear()
})

describe('ScreenView', () => {
  it('tells the page around it when the screen is drawn', async () => {
    show()
    await heading('ready')
    expect(parent.postMessage).toHaveBeenCalledWith({ screen: 'drawn', state: 'ready' }, window.location.origin)
  })

  it('shows the state that is asked for in the address', async () => {
    document.documentElement.style.visibility = 'hidden'
    window.history.replaceState(null, '', '/?state=empty')
    show()
    await heading('empty')
    expect(document.documentElement.style.visibility).toBe('')
  })

  it('shows the ready state for one the screen does not have', async () => {
    window.history.replaceState(null, '', '/?state=error')
    show()
    await heading('ready')
  })

  it('starts the screen again for another state', async () => {
    show()
    await heading('ready')
    await userEvent.type(screen.getByRole('textbox'), 'Ana')
    hear({ screen: 'show', state: 'empty' }, parent)
    await heading('empty')
    expect(screen.getByRole('textbox')).toHaveValue('')
  })

  it('listens to the page around it and to nobody else', async () => {
    show()
    await heading('ready')
    hear({ screen: 'show', state: 'empty' }, window)
    expect(screen.getByRole('heading')).toHaveTextContent('ready')
  })

  it('stays on the screen when a link of the sample is pressed', async () => {
    show()
    await heading('ready')
    // fireEvent tells whether the browser would go on.
    expect(fireEvent.click(screen.getByRole('link', { name: 'Orders' }))).toBe(false)
    expect(fireEvent.click(screen.getByRole('link', { name: 'Orders here' }))).toBe(true)
  })

  it('follows the theme of the site', async () => {
    show()
    await heading('ready')
    fireEvent(window, new StorageEvent('storage', { key: 'rfr-theme', newValue: 'dark' }))
    expect(document.documentElement).toHaveClass('dark')
  })
})
