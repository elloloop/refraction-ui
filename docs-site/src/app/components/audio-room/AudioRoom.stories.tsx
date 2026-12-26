import type * as React from 'react'
import { AudioRoom } from '@refraction-ui/react-audio-room'
import { AudioRoomExamples } from './examples'

const names = ['Noor Haddad', 'Theo Lindqvist', 'Imani Okoro', 'Owen Price', 'Pia Berg', 'Mina Park', 'Anneliese von Hohenberg-Lichtenstein', 'Lucia Ferrante', 'Cher', 'Sofia Lund', 'Tomás Rey']
const people = names.map((name, i) => ({
  id: name,
  name,
  avatarUrl: i % 3 === 1 ? picture(i) : undefined,
  speaking: i === 0 || i === 4,
  muted: i % 3 === 2 || i === 1,
  handRaised: i === 4 || i === 1 || i === 5,
}))

/** A drawn picture: a gradient and a horizon. */
function picture(i: number) {
  const sky = ['#dfeaf3', '#40564b', '#5b5478', '#efe3d3'][i % 4]
  const land = ['#d9735a', '#7f9a86', '#88b3b5', '#c98f6b'][i % 4]
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 80 80"><rect width="80" height="80" fill="${sky}"/><circle cx="54" cy="30" r="10" fill="#fffaf0"/><path d="M0 56 28 36l20 16 12-8 20 14v22H0Z" fill="${land}"/></svg>`
  return `data:image/svg+xml,${encodeURIComponent(svg)}`
}

const meta = { title: 'Calls & Media/AudioRoom' }
export default meta

export const Room = {
  render: () => <AudioRoomExamples section="basic" />,
}

export const OrbStates = {
  render: () => <AudioRoomExamples section="states" />,
}

export const Everything = {
  render: () => (
    <div className="flex flex-wrap items-start justify-center gap-8">
      <AudioRoom participants={people} aria-label="Eleven people" />
      <div className="w-60 border border-dashed border-border" dir="rtl">
        <AudioRoom participants={people.slice(0, 5)} aria-label="Narrow" />
      </div>
      <div className="w-60 border border-dashed border-border">
        <AudioRoom participants={people.slice(6, 7)} aria-label="One person" />
      </div>
    </div>
  ),
}

export const Branded = {
  render: () => (
    <div
      className="rounded-[1.75rem] bg-foreground"
      style={
        {
          '--rfr-avatar-radius': '1.5rem',
          '--rfr-avatar-bg': 'hsl(var(--background)/0.16)',
          '--rfr-avatar-fg': 'hsl(var(--background))',
          '--rfr-audio-room-name-fg': 'hsl(var(--background))',
          '--rfr-audio-room-badge-border': 'hsl(var(--foreground))',
          '--rfr-audio-room-badge-radius': '0.5rem',
          '--rfr-audio-room-speaking-border': 'hsl(var(--success))',
          '--rfr-audio-room-speaking-bg': 'hsl(var(--success)/0.3)',
          '--rfr-audio-room-orb-size': '6rem',
          '--rfr-audio-room-item-width': '7rem',
        } as React.CSSProperties
      }
    >
      <AudioRoom participants={people.slice(0, 3)} aria-label="Branded" />
    </div>
  ),
}
