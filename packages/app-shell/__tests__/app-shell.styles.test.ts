import { describe, it, expect } from 'vitest'
import { appShellSidebarToggleStyles, appShellSidebarVariants } from '../src/app-shell.styles.js'

describe('AppShell styles', () => {
  it('gives the sidebar toggle a keyboard focus ring', () => {
    expect(appShellSidebarToggleStyles.split(/\s+/)).toEqual(
      expect.arrayContaining(['focus-visible:[outline:2px_solid_var(--rfr-app-shell-ring,hsl(var(--ring)))]']),
    )
  })

  const classesOf = (props: Parameters<typeof appShellSidebarVariants>[0]) => appShellSidebarVariants(props).split(/\s+/)

  it('hides a closed drawer beyond the edge it stands on, in both reading directions', () => {
    const closed = { drawer: 'true', open: 'false' } as const
    expect(classesOf({ position: 'left', ...closed })).toEqual(
      expect.arrayContaining(['invisible', 'start-0', '-translate-x-full', 'rtl:translate-x-full']),
    )
    expect(classesOf({ position: 'right', ...closed })).toEqual(
      expect.arrayContaining(['invisible', 'end-0', 'translate-x-full', 'rtl:-translate-x-full']),
    )
  })

  it('shows an open drawer, and a sidebar beside the page moves nowhere', () => {
    const open = classesOf({ position: 'right', drawer: 'true', open: 'true' })
    expect(open).toEqual(expect.arrayContaining(['end-0', 'translate-x-0']))
    expect(open).not.toContain('invisible')
    const beside = classesOf({ position: 'left' })
    expect(beside).toContain('relative')
    expect(beside).not.toContain('start-0')
    expect(beside).not.toContain('order-last')
    expect(classesOf({ position: 'right' })).toContain('order-last')
  })
})
