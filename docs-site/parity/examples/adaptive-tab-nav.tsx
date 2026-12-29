import * as React from 'react'
import { AdaptiveTabNav } from '@refraction-ui/react-adaptive-tab-nav'
import { Mail, Plus } from '../icons'
import type { Examples } from '../main'

const items = [
  { id: 'home', label: 'Home', icon: <Plus /> },
  { id: 'search', label: 'Search', icon: <Plus /> },
  { id: 'inbox', label: 'Inbox', icon: <Mail />, count: 3 },
]
const text = [
  { id: 'chats', label: 'Chats', count: 120 },
  { id: 'calls', label: 'Calls' },
  { id: 'people', label: 'People' },
]
const long = [
  { id: 'papers', label: 'Correspondence and collected papers', icon: <Mail />, count: 12 },
  { id: 'minutes', label: 'Minutes of the general meeting', icon: <Plus /> },
  { id: 'members', label: 'Members and their families', icon: <Plus /> },
  { id: 'events', label: 'Events of the coming year', icon: <Plus /> },
]

function Nav({ list, first, docked }: { list: React.ComponentProps<typeof AdaptiveTabNav>['items']; first: string; docked?: boolean }) {
  const [active, setActive] = React.useState(first)
  return <AdaptiveTabNav items={list} active={active} onSelect={setActive} docked={docked} />
}

const examples: Examples = {
  auto: () => <Nav list={items} first="home" />,
  pills: () => <Nav list={items} first="inbox" docked={false} />,
  docked: () => <Nav list={items} first="inbox" docked />,
  text: () => <Nav list={text} first="chats" />,
  long: () => <Nav list={long} first="papers" />,
  rtl: () => (
    <div dir="rtl">
      <Nav list={items} first="home" />
    </div>
  ),
}

export default examples
