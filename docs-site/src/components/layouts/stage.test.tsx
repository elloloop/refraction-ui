import { render, screen } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import { afterEach, describe, expect, it, vi } from 'vitest'
import { Stage } from './stage'
import { hear, stubWidth } from './testing'

const show = (states: Parameters<typeof Stage>[0]['states'] = ['ready', 'loading', 'empty', 'error']) => {
  render(<Stage id="data-list" title="Data list" states={states} tint={1} after="guide" />)
  const frame = screen.getByTitle<HTMLIFrameElement>('Data list, live')
  const said = vi.spyOn(frame.contentWindow!, 'postMessage').mockImplementation(() => {})
  return { frame, said }
}

afterEach(() => vi.unstubAllGlobals())

describe('Stage', () => {
  it('starts with a desktop where there is room', () => {
    stubWidth(1080)
    const { frame } = show()
    expect(screen.getByRole('radio', { name: 'Desktop' })).toBeChecked()
    expect(frame).toHaveStyle({ width: '1280px' })
  })

  it('starts with a phone on a phone', () => {
    stubWidth(390)
    const { frame } = show()
    expect(screen.getByRole('radio', { name: 'Phone' })).toBeChecked()
    expect(frame).toHaveStyle({ width: '390px' })
  })

  it('lays the same screen out again for the other device', async () => {
    stubWidth(1080)
    const { frame } = show()
    await userEvent.click(screen.getByRole('radio', { name: 'Phone' }))
    expect(frame).toHaveStyle({ width: '390px' })
    expect(screen.getByTitle('Data list, live')).toBe(frame)
  })

  it('asks the screen for the state that is chosen, and opens that one in a window', async () => {
    stubWidth(1080)
    const { frame, said } = show()
    hear({ screen: 'drawn', state: 'ready' }, frame.contentWindow)
    expect(frame).not.toHaveAttribute('inert')

    await userEvent.click(screen.getByRole('radio', { name: 'Empty' }))
    expect(said).toHaveBeenCalledWith({ screen: 'show', state: 'empty' }, window.location.origin)
    expect(screen.getByRole('link', { name: /Full window/ }).getAttribute('href')).toMatch(/^\/layouts\/data-list\/view\/?\?state=empty$/)
    // It may put the focus in a field of its own when it is drawn.
    expect(frame).toHaveAttribute('inert')
    hear({ screen: 'drawn', state: 'empty' }, frame.contentWindow)
    expect(frame).not.toHaveAttribute('inert')
  })

  it('asks again when the screen comes later than the choice', async () => {
    stubWidth(1080)
    const { frame, said } = show()
    await userEvent.click(screen.getByRole('radio', { name: 'Error' }))
    said.mockClear()
    hear({ screen: 'drawn', state: 'ready' }, frame.contentWindow)
    expect(said).toHaveBeenCalledWith({ screen: 'show', state: 'error' }, window.location.origin)
  })

  it('does not listen to anybody else', () => {
    stubWidth(1080)
    const { frame } = show()
    hear({ screen: 'drawn', state: 'ready' }, window)
    hear({ screen: 'drawn', state: 'ready' }, frame.contentWindow, 'https://other.example')
    expect(frame).toHaveAttribute('inert')
  })

  it('offers no choice of one state', () => {
    stubWidth(1080)
    show(['ready'])
    expect(screen.getAllByRole('radiogroup')).toHaveLength(1)
  })

  it('has a way around the screen', () => {
    stubWidth(1080)
    show()
    expect(screen.getByRole('link', { name: 'Skip the live screen' })).toHaveAttribute('href', '#guide')
  })
})
