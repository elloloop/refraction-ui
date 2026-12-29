import * as React from 'react'
import { BottomNav } from '@refraction-ui/react-bottom-nav'
import { Mail, Plus } from '../icons'
import type { Examples } from '../main'

// The web has this bar as BottomNav: its MobileNav is the menu in mobile-nav-menu.
const tabs = [
  { label: 'Home', href: '#home', icon: <Plus /> },
  { label: 'Search', href: '#search', icon: <Plus /> },
  { label: 'Inbox', href: '#inbox', icon: <Plus />, activeIcon: <Mail /> },
]

const examples: Examples = {
  bar: () => <BottomNav position="static" tabs={tabs} currentPath="#inbox" />,
  'icons-only': () => <BottomNav position="static" tabs={tabs} currentPath="#home" showLabels={false} />,
  header: () => <BottomNav position="static" tabs={tabs} currentPath="#home" isHeader />,
  rtl: () => (
    <div dir="rtl">
      <BottomNav position="static" tabs={tabs} currentPath="#home" />
    </div>
  ),
}

export default examples
