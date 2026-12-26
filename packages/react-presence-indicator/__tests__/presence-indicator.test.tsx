import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import { PresenceIndicator } from '../src/presence-indicator.js'
import { STATUS_COLORS, STATUS_LABELS } from '../src/index.js'

describe('PresenceIndicator (React)', () => {
  it('renders a span container with role status', () => {
    const html = renderToString(
      React.createElement(PresenceIndicator, { status: 'online' }),
    )
    expect(html).toContain('<span')
    expect(html).toContain('role="status"')
  })

  it('container applies base layout classes', () => {
    const html = renderToString(
      React.createElement(PresenceIndicator, { status: 'online' }),
    )
    expect(html).toContain('inline-flex')
    expect(html).toContain('items-center')
    expect(html).toContain('gap-[var(--rfr-presence-indicator-gap,0.375rem)]')
  })

  it('dot is a round span', () => {
    const html = renderToString(
      React.createElement(PresenceIndicator, { status: 'online' }),
    )
    expect(html).toContain('rounded-[var(--rfr-presence-indicator-radius,9999px)]')
  })

  it('aria-label reflects the status label', () => {
    const html = renderToString(
      React.createElement(PresenceIndicator, { status: 'online' }),
    )
    expect(html).toContain('aria-label="Online"')
  })

  it('does not render visible label text by default', () => {
    const html = renderToString(
      React.createElement(PresenceIndicator, { status: 'online' }),
    )
    // aria-label is present but no visible label span with the text content
    expect(html).not.toMatch(/>Online</)
  })

  it('renders visible label when showLabel is true', () => {
    const html = renderToString(
      React.createElement(PresenceIndicator, { status: 'away', showLabel: true }),
    )
    expect(html).toMatch(/>Away</)
    expect(html).toContain('text-[length:var(--rfr-presence-indicator-font-size,var(--font-size-sm,0.875rem))]')
    expect(html).toContain('text-[color:var(--rfr-presence-indicator-fg,hsl(var(--muted-foreground)))]')
  })

  it('custom label overrides the default in aria-label and visible label', () => {
    const html = renderToString(
      React.createElement(PresenceIndicator, {
        status: 'busy',
        label: 'In a meeting',
        showLabel: true,
      }),
    )
    expect(html).toContain('aria-label="In a meeting"')
    expect(html).toMatch(/>In a meeting</)
    expect(html).not.toMatch(/>Busy</)
  })

  it('custom label is used in aria-label even when label is hidden', () => {
    const html = renderToString(
      React.createElement(PresenceIndicator, {
        status: 'dnd',
        label: 'Focus time',
      }),
    )
    expect(html).toContain('aria-label="Focus time"')
    expect(html).not.toMatch(/>Focus time</)
  })

  it('applies custom className to the container', () => {
    const html = renderToString(
      React.createElement(PresenceIndicator, {
        status: 'online',
        className: 'my-presence',
      }),
    )
    expect(html).toContain('my-presence')
    expect(html).toContain('inline-flex')
  })
})

describe('PresenceIndicator (React) – status variants', () => {
  it.each([
    ['online', 'Online', 'bg-[var(--rfr-presence-indicator-online-bg,hsl(var(--success)))]'],
    ['offline', 'Offline', 'bg-[var(--rfr-presence-indicator-offline-bg,hsl(var(--neutral)))]'],
    ['away', 'Away', 'bg-[var(--rfr-presence-indicator-away-bg,hsl(var(--warning)))]'],
    ['busy', 'Busy', 'bg-[var(--rfr-presence-indicator-busy-bg,hsl(var(--destructive-text,var(--destructive))))]'],
    ['dnd', 'Do Not Disturb', 'bg-[var(--rfr-presence-indicator-dnd-bg,hsl(var(--destructive-text,var(--destructive))))]'],
  ] as const)('status "%s" has label "%s" and dot class "%s"', (status, label, dotClass) => {
    const html = renderToString(
      React.createElement(PresenceIndicator, { status }),
    )
    expect(html).toContain(`aria-label="${label}"`)
    expect(html).toContain(dotClass)
  })

  it('busy and dnd share the destructive dot color', () => {
    const busy = renderToString(
      React.createElement(PresenceIndicator, { status: 'busy' }),
    )
    const dnd = renderToString(
      React.createElement(PresenceIndicator, { status: 'dnd' }),
    )
    expect(busy).toContain('bg-[var(--rfr-presence-indicator-busy-bg,hsl(var(--destructive-text,var(--destructive))))]')
    expect(dnd).toContain('bg-[var(--rfr-presence-indicator-dnd-bg,hsl(var(--destructive-text,var(--destructive))))]')
  })
})

describe('PresenceIndicator (React) – sizes', () => {
  it('applies md size classes by default', () => {
    const html = renderToString(
      React.createElement(PresenceIndicator, { status: 'online' }),
    )
    expect(html).toContain('size-[var(--rfr-presence-indicator-size,0.625rem)]')
  })

  it('applies sm size classes', () => {
    const html = renderToString(
      React.createElement(PresenceIndicator, { status: 'online', size: 'sm' }),
    )
    expect(html).toContain('size-[var(--rfr-presence-indicator-size-sm,0.5rem)]')
    expect(html).not.toContain('--rfr-presence-indicator-size,')
  })

  it('applies lg size classes', () => {
    const html = renderToString(
      React.createElement(PresenceIndicator, { status: 'online', size: 'lg' }),
    )
    expect(html).toContain('size-[var(--rfr-presence-indicator-size-lg,0.75rem)]')
    expect(html).not.toContain('--rfr-presence-indicator-size,')
  })
})

describe('PresenceIndicator (React) – attributes', () => {
  it('passes on the other attributes of a span', () => {
    const html = renderToString(
      <PresenceIndicator
        status="online"
        id="ada"
        style={{ '--rfr-presence-indicator-online-bg': 'teal' } as React.CSSProperties}
      />,
    )
    expect(html).toMatch(/^<span[^>]* id="ada" style="--rfr-presence-indicator-online-bg:teal"/)
  })
})

describe('PresenceIndicator (React) – package re-exports', () => {
  it('re-exports headless STATUS_COLORS and STATUS_LABELS maps', () => {
    expect(STATUS_COLORS.online).toBe('green')
    expect(STATUS_COLORS.offline).toBe('gray')
    expect(STATUS_COLORS.away).toBe('yellow')
    expect(STATUS_COLORS.busy).toBe('red')
    expect(STATUS_COLORS.dnd).toBe('red')
    expect(STATUS_LABELS.online).toBe('Online')
    expect(STATUS_LABELS.dnd).toBe('Do Not Disturb')
  })
})
