import * as React from 'react'
import { LiveDot } from '@refraction-ui/react-live-dot'
import { NavItem } from '@refraction-ui/react-nav-item'
import { Mail, Plus } from '../icons'
import type { Examples } from '../main'

const Items = ({ collapsed }: { collapsed?: boolean }) => (
  <>
    <NavItem collapsed={collapsed} label="Chats" icon={<Mail />} count={2} selected />
    <NavItem collapsed={collapsed} label="Drafts" icon={<Plus />} />
    <NavItem collapsed={collapsed} label="Notifications" icon={<Plus />} activeIcon={<Mail />} count={120} />
    <NavItem collapsed={collapsed} label="Rooms" icon={<Plus />} liveDot={<LiveDot />} />
    <NavItem collapsed={collapsed} label="Correspondence and collected papers of the society" icon={<Mail />} count={7} />
    <NavItem collapsed={collapsed} label="Without an icon" count={1} />
  </>
)

const examples: Examples = {
  list: () => (
    <div className="flex w-64 flex-col gap-1">
      <Items />
    </div>
  ),
  collapsed: () => (
    <div className="flex flex-col items-start gap-2">
      <Items collapsed />
    </div>
  ),
  disabled: () => (
    <div className="flex w-64 flex-col gap-1">
      <NavItem label="Archive" icon={<Mail />} count={4} disabled />
      <NavItem label="Current and disabled" icon={<Plus />} selected disabled />
    </div>
  ),
  rtl: () => (
    <div dir="rtl">
      <div className="flex w-64 flex-col gap-1">
        <Items />
      </div>
    </div>
  ),
}

export default examples
