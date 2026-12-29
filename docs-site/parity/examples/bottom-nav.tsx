import * as React from 'react'
import { BottomNav } from '@refraction-ui/react-bottom-nav'
import { Mail, Plus } from '../icons'
import type { Examples } from '../main'

const tabs = [
  { label: 'Home', href: '#home', icon: <Plus /> },
  { label: 'Search', href: '#search', icon: <Plus /> },
  { label: 'Inbox', href: '#inbox', icon: <Mail />, count: 3 },
  { label: 'Profile', href: '#profile', icon: <Plus /> },
]

const examples: Examples = {
  bar: () => <BottomNav position="static" tabs={tabs} currentPath="#inbox" />,
  variants: () => (
    <div className="flex flex-col gap-4">
      <BottomNav position="static" tabs={tabs} currentPath="#home" showLabels={false} />
      <BottomNav
        position="static"
        currentPath="#chats"
        tabs={[
          { label: 'Chats', href: '#chats', count: 120 },
          { label: 'Calls', href: '#calls', count: 0 },
          { label: 'People', href: '#people' },
        ]}
      />
      <BottomNav
        position="static"
        currentPath="#inbox"
        tabs={[
          { label: 'Inbox', href: '#inbox', icon: <Plus />, activeIcon: <Mail />, count: 120 },
          { label: 'Drafts', href: '#drafts', icon: <Plus />, activeIcon: <Mail /> },
        ]}
      />
    </div>
  ),
  long: () => (
    <BottomNav
      position="static"
      currentPath="#papers"
      tabs={[
        { label: 'Correspondence and collected papers', href: '#papers', icon: <Mail /> },
        { label: 'Minutes of the general meeting', href: '#minutes', icon: <Plus /> },
        { label: 'Members', href: '#members', icon: <Plus /> },
        { label: 'Events', href: '#events', icon: <Plus /> },
        { label: 'Settings', href: '#settings', icon: <Plus /> },
      ]}
    />
  ),
  rtl: () => (
    <div dir="rtl">
      <BottomNav position="static" tabs={tabs} currentPath="#home" />
    </div>
  ),
}

export default examples
