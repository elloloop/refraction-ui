import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import { AvatarGroup } from '../src/avatar-group.js'
import type { AvatarUser } from '@refraction-ui/avatar-group'

const users: AvatarUser[] = [
  { id: '1', name: 'Ada Lovelace', src: 'https://example.com/ada.png', status: 'online' },
  { id: '2', name: 'Grace Hopper' },
  { id: '3', name: 'Alan Turing' },
  { id: '4', name: 'Edsger Dijkstra', status: 'busy' },
]

describe('AvatarGroup (React)', () => {
  it('renders a group container with role and user count label', () => {
    const html = renderToString(React.createElement(AvatarGroup, { users }))
    expect(html).toContain('role="group"')
    expect(html).toContain('aria-label="4 users"')
    expect(html).toContain('flex items-center [&amp;&gt;*+*]:[margin-inline-start:calc(var(--rfr-avatar-group-overlap,0.375rem)*-1)]')
  })

  it('is named by its caller', () => {
    const own = renderToString(React.createElement(AvatarGroup, { users, 'aria-label': 'Guests' }))
    expect(own).toContain('aria-label="Guests"')
    expect(own).not.toContain('4 users')
    const heading = renderToString(React.createElement(AvatarGroup, { users, 'aria-labelledby': 'guests' }))
    expect(heading).toContain('aria-labelledby="guests"')
  })

  it('renders each visible user with role="img" and an accessible name', () => {
    const html = renderToString(React.createElement(AvatarGroup, { users, max: 2 }))
    expect(html).toContain('aria-label="Ada Lovelace (Online)"')
    expect(html).toContain('aria-label="Grace Hopper"')
    // Two avatars, then the "+2" label.
    expect(html.match(/role="img"/g)?.length).toBe(3)
  })

  it('includes the presence status in the avatar aria-label', () => {
    const html = renderToString(React.createElement(AvatarGroup, { users }))
    expect(html).toContain('aria-label="Edsger Dijkstra (Busy)"')
  })

  it('renders the photo as decoration of the named avatar, over its initials', () => {
    const html = renderToString(React.createElement(AvatarGroup, { users, max: 1 }))
    expect(html).toContain('src="https://example.com/ada.png"')
    // The avatar is already named "Ada Lovelace (Online)"; a broken photo
    // with alt text would also paint that text over the initials.
    expect(html).toMatch(/<img[^>]*alt=""/)
    expect(html).toMatch(/<span class="[^"]*rounded-\[inherit\][^"]*">AL<\/span><img/)
  })

  it('renders initials when the user has no src', () => {
    const html = renderToString(React.createElement(AvatarGroup, { users, max: 2 }))
    // Grace Hopper has no src — falls back to initials.
    expect(html).toContain('GH')
  })

  it('draws an icon in the place of the initials', () => {
    const team = { id: 't', name: 'Support team', icon: <svg data-icon="team" /> }
    const html = renderToString(<AvatarGroup users={[team]} />)
    expect(html).toContain('aria-label="Support team"')
    expect(html).toContain('data-icon="team"')
    expect(html).not.toContain('ST<')
  })

  it('takes a shape for each avatar, and words for a status and for the count', () => {
    const html = renderToString(
      <AvatarGroup
        max={1}
        overflowLabel="and three others"
        users={[{ id: 't', name: 'Design', shape: 'square', status: 'away', statusLabel: 'Out' }, ...users.slice(1)]}
      />,
    )
    expect(html).toContain('--rfr-avatar-square-radius')
    expect(html).toContain('aria-label="Design (Out)"')
    expect(html).toContain('aria-label="and three others"')
  })

  it('renders a presence dot with the status class when status is set', () => {
    const html = renderToString(React.createElement(AvatarGroup, { users, max: 1 }))
    expect(html).toContain('bg-[var(--rfr-presence-indicator-online-bg,hsl(var(--success)))]')
  })

  it('caps visible avatars at max and renders an overflow badge', () => {
    const html = renderToString(React.createElement(AvatarGroup, { users, max: 2 }))
    expect(html).toContain('+2')
    expect(html).toContain('aria-label="2 more users"')
    // Overflowed users are not rendered.
    expect(html).not.toContain('Alan Turing')
    expect(html).not.toContain('Edsger Dijkstra')
  })

  it('a badge without onOverflowClick is a label, never an inert button', () => {
    const html = renderToString(React.createElement(AvatarGroup, { users, max: 2 }))
    expect(html).toMatch(/<div role="img" aria-label="2 more users" class="[^"]*">\+2<\/div>/)
    expect(html).not.toContain('role="button"')
    expect(html).not.toContain('<button')
  })

  it('with onOverflowClick the badge is a real button with a focus ring', () => {
    const html = renderToString(
      React.createElement(AvatarGroup, { users, max: 2, onOverflowClick: () => {} }),
    )
    const button = html.match(/<button[^>]*>\+2<\/button>/)?.[0]
    expect(button).toBeDefined()
    expect(button).toContain('type="button"')
    expect(button).toContain('aria-label="2 more users"')
    expect(button).not.toContain('role=')
    expect(button).toContain('focus-visible:[outline:2px_solid_var(--rfr-avatar-group-ring,hsl(var(--ring)))]')
  })

  it('renders no overflow badge when users fit within max', () => {
    const html = renderToString(React.createElement(AvatarGroup, { users, max: 10 }))
    expect(html).not.toContain('more users')
    expect(html.match(/role="img"/g)?.length).toBe(4)
  })

  it('does not clip an avatar, so its presence dot is whole over the edge', () => {
    const html = renderToString(React.createElement(AvatarGroup, { users, max: 1 }))
    const avatar = html.match(/<div class="([^"]*)" role="img" aria-label="Ada Lovelace \(Online\)"/)?.[1]
    expect(avatar?.split(' ')).not.toContain('overflow-hidden')
    const dot = html.match(/<span class="([^"]*--rfr-presence-indicator-online-bg[^"]*)"><\/span>/)?.[1]
    expect(dot?.split(' ')).toEqual(expect.arrayContaining(['absolute', 'bottom-0', 'end-0', 'z-10']))
  })

  it('takes its id from React, not a module counter, so hydration matches', () => {
    const first = renderToString(React.createElement(AvatarGroup, { users }))
    const second = renderToString(React.createElement(AvatarGroup, { users }))
    expect(first.match(/id="([^"]+)"/)?.[1]).toBe(second.match(/id="([^"]+)"/)?.[1])
  })

  it('applies size classes to avatars', () => {
    const html = renderToString(React.createElement(AvatarGroup, { users, size: 'lg' }))
    expect(html).toContain('size-[var(--rfr-avatar-size-lg,3rem)]')
  })

  it('appends a custom className to the group', () => {
    const html = renderToString(React.createElement(AvatarGroup, { users, className: 'my-group' }))
    expect(html).toContain('my-group')
    expect(html).toContain('[&amp;&gt;*+*]:[margin-inline-start:calc(var(--rfr-avatar-group-overlap,0.375rem)*-1)]')
  })
})
