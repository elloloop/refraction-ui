import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import { StatsGrid, ProgressBar, BadgeDisplay } from '../src/progress-display.js'

describe('StatsGrid (React)', () => {
  const stats = [
    { label: 'Score', value: 95 },
    { label: 'Streak', value: 7, icon: 'fire', color: 'success' },
  ]

  it('renders a div with grid classes', () => {
    const html = renderToString(React.createElement(StatsGrid, { stats }))
    expect(html).toContain('<div')
    expect(html).toContain('grid')
  })

  it('renders stat values', () => {
    const html = renderToString(React.createElement(StatsGrid, { stats }))
    expect(html).toContain('95')
    expect(html).toContain('Score')
  })

  it('renders stat labels', () => {
    const html = renderToString(React.createElement(StatsGrid, { stats }))
    expect(html).toContain('Streak')
    expect(html).toContain('7')
  })

  it('applies region role for accessibility', () => {
    const html = renderToString(React.createElement(StatsGrid, { stats }))
    expect(html).toContain('role="region"')
    expect(html).toContain('aria-label="Progress statistics"')
  })

  it('renders stat icons when provided', () => {
    const html = renderToString(React.createElement(StatsGrid, { stats }))
    expect(html).toContain('fire')
  })

  it('applies color variant to stat cards', () => {
    const html = renderToString(React.createElement(StatsGrid, { stats }))
    expect(html).toContain('--rfr-progress-display-stat-success-bg')
  })
})

describe('ProgressBar (React)', () => {
  it('renders a progress bar with correct role', () => {
    const html = renderToString(
      React.createElement(ProgressBar, { value: 50 }),
    )
    expect(html).toContain('role="progressbar"')
  })

  it('sets aria-valuenow', () => {
    const html = renderToString(
      React.createElement(ProgressBar, { value: 75 }),
    )
    expect(html).toContain('aria-valuenow="75"')
  })

  it('sets aria-valuemin and aria-valuemax', () => {
    const html = renderToString(
      React.createElement(ProgressBar, { value: 50 }),
    )
    expect(html).toContain('aria-valuemin="0"')
    expect(html).toContain('aria-valuemax="100"')
  })

  it('clamps percentage between 0 and 100', () => {
    const html = renderToString(
      React.createElement(ProgressBar, { value: 150 }),
    )
    expect(html).toContain('width:100%')
  })

  it('says no more than the maximum, and stays empty without one', () => {
    const over = renderToString(React.createElement(ProgressBar, { value: 150 }))
    expect(over).toContain('aria-valuenow="100"')
    const none = renderToString(React.createElement(ProgressBar, { value: 0, max: 0 }))
    expect(none).toContain('width:0%')
  })

  it('applies size variant', () => {
    const html = renderToString(
      React.createElement(ProgressBar, { value: 50, size: 'lg' }),
    )
    expect(html).toContain('--rfr-progress-display-bar-height-lg')
  })

  it('is called by its label, which stands above the bar', () => {
    const html = renderToString(<ProgressBar value={60} label="Uploading" />)
    expect(html).toContain('aria-label="Uploading"')
    expect(html.indexOf('>Uploading<')).toBeLessThan(html.indexOf('width:60%'))
    expect(html.match(/role="progressbar"/g)).toHaveLength(1)
  })

  it('is called by a label that is an element too, unless it has a name of its own', () => {
    const html = renderToString(<ProgressBar value={60} label={<b>Uploading</b>} />)
    const id = html.match(/aria-labelledby="([^"]+)"/)?.[1]
    expect(html).toContain(`<span id="${id}"`)
    const named = renderToString(<ProgressBar value={60} label={<b>60%</b>} aria-label="Upload" />)
    expect(named).toContain('aria-label="Upload"')
    expect(named).not.toContain('aria-labelledby')
  })

  it('is a circle with its label below it', () => {
    const html = renderToString(<ProgressBar value={45} type="circular" size="lg" label="Processing" />)
    expect(html).toContain('stroke-dasharray="45 100"')
    expect(html).toContain('--rfr-progress-display-circle-size-lg')
    expect(html.indexOf('</svg>')).toBeLessThan(html.indexOf('>Processing<'))
    expect(html).toContain('aria-valuenow="45"')
  })
})

describe('StatsGrid and BadgeDisplay (React)', () => {
  it('take an element as an icon', () => {
    const icon = <svg data-icon="flame" />
    expect(renderToString(<StatsGrid stats={[{ label: 'Streak', value: 7, icon }]} />)).toContain('data-icon="flame"')
    expect(renderToString(<BadgeDisplay badges={[{ name: 'First win', icon, isUnlocked: true }]} />)).toContain(
      'data-icon="flame"',
    )
  })

  it('say in your words that a badge is locked', () => {
    const html = renderToString(
      <BadgeDisplay badges={[{ name: 'First win', icon: '*', isUnlocked: false }]} lockedLabel="Noch offen" />,
    )
    expect(html).toContain('>Noch offen<')
    expect(html).toContain('aria-label="First win (noch offen)"')
  })

  it('stand as many in a row as `columns` says', () => {
    expect(renderToString(<StatsGrid stats={[]} columns={2} />)).toContain('1_*_var(--rfr-progress-display-gap,1rem))/2')
    expect(renderToString(<BadgeDisplay badges={[]} columns={5} />)).toContain(
      '4_*_var(--rfr-progress-display-gap,1rem))/5',
    )
  })
})

describe('BadgeDisplay (React)', () => {
  const badges = [
    { name: 'First Win', description: 'Win your first game', icon: 'trophy', isUnlocked: true },
    { name: 'Perfect', description: 'Get a perfect score', icon: 'star', isUnlocked: false },
  ]

  it('renders badge names', () => {
    const html = renderToString(
      React.createElement(BadgeDisplay, { badges }),
    )
    expect(html).toContain('First Win')
    expect(html).toContain('Perfect')
  })

  it('renders badge icons', () => {
    const html = renderToString(
      React.createElement(BadgeDisplay, { badges }),
    )
    expect(html).toContain('trophy')
    expect(html).toContain('star')
  })

  it('applies unlocked variant to unlocked badges', () => {
    const html = renderToString(
      React.createElement(BadgeDisplay, { badges }),
    )
    expect(html).toContain('--rfr-progress-display-badge-bg')
  })

  it('applies locked variant to locked badges', () => {
    const html = renderToString(
      React.createElement(BadgeDisplay, { badges }),
    )
    expect(html).toContain('--rfr-progress-display-badge-locked-icon-opacity')
    expect(html).toContain('grayscale')
  })

  it('shows Locked text for locked badges', () => {
    const html = renderToString(
      React.createElement(BadgeDisplay, { badges }),
    )
    expect(html).toContain('Locked')
  })

  it('sets aria-label on badges', () => {
    const html = renderToString(
      React.createElement(BadgeDisplay, { badges }),
    )
    expect(html).toContain('aria-label="First Win: Win your first game"')
    expect(html).toContain('aria-label="Perfect: Get a perfect score (locked)"')
  })

  it('is a list of badges, whose icons are not read out', () => {
    const html = renderToString(
      React.createElement(BadgeDisplay, { badges }),
    )
    expect(html.match(/role="list"/g)).toHaveLength(1)
    expect(html.match(/role="listitem"/g)).toHaveLength(2)
    expect(html.match(/aria-hidden="true"/g)).toHaveLength(2)
  })
})
