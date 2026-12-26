import type { CSSProperties } from 'react'
import { Sidebar } from '@refraction-ui/react-sidebar'
import { documentation, SidebarExamples, SidebarFrame, workspace } from './examples'

const meta = { title: 'Navigation/Sidebar' }
export default meta

export const Basic = { render: () => <SidebarExamples section="basic" /> }
export const Collapsed = { render: () => <SidebarExamples section="collapsed" /> }
export const WordsAlone = { render: () => <SidebarExamples section="words" /> }
export const Nested = { render: () => <SidebarExamples section="nested" /> }

const longLabels = [
  {
    title: 'Quarterly planning and review',
    items: [
      { label: 'Objectives for the next twelve months', href: '/objectives', icon: workspace[0].items[0].icon },
      { label: 'Budget', href: '/budget' },
    ],
  },
]

/** With and without icons, wide and collapsed, labels too long for it, and a surface of its own. */
export const Everything = {
  render: () => (
    <div className="grid gap-6 sm:grid-cols-2">
      <SidebarFrame>
        <Sidebar sections={workspace} currentPath="/inbox" className="flex! w-52" />
      </SidebarFrame>
      <SidebarFrame path="/components/button">
        <Sidebar sections={documentation} currentPath="/components/button" className="flex! w-52" />
      </SidebarFrame>
      <SidebarFrame>
        <Sidebar sections={workspace} currentPath="/inbox" collapsed className="flex!" />
      </SidebarFrame>
      <SidebarFrame path="/components/button">
        <Sidebar sections={documentation} currentPath="/components/button" collapsed className="flex!" />
      </SidebarFrame>
      <SidebarFrame path="/home" className="h-44">
        <Sidebar sections={longLabels} currentPath="/objectives" className="flex! w-52" />
      </SidebarFrame>
      <SidebarFrame path="/intro" className="h-44">
        <Sidebar sections={documentation.slice(0, 1)} className="flex! w-44 border-0 bg-muted" />
      </SidebarFrame>
    </div>
  ),
}

const brand = {
  '--rfr-sidebar-bg': 'hsl(var(--primary))',
  '--rfr-sidebar-border-width': '0px',
  '--rfr-sidebar-width': '15rem',
  '--rfr-sidebar-width-collapsed': '4.5rem',
  '--rfr-sidebar-padding': '1rem',
  '--rfr-sidebar-section-gap': '1rem',
  '--rfr-sidebar-item-height': '2.5rem',
  '--rfr-sidebar-list-gap': '0.25rem',
  '--rfr-sidebar-heading-fg': 'hsl(var(--primary-foreground))',
  '--rfr-nav-fg': 'hsl(var(--primary-foreground))',
  '--rfr-nav-fg-hover': 'hsl(var(--primary-foreground))',
  '--rfr-nav-bg-hover': 'hsl(var(--primary-foreground)/0.12)',
  '--rfr-nav-bg-active': 'hsl(var(--primary-foreground)/0.2)',
  '--rfr-nav-bg-current': 'hsl(var(--primary-foreground))',
  '--rfr-nav-fg-current': 'hsl(var(--primary))',
  '--rfr-nav-ring': 'hsl(var(--primary-foreground))',
  '--rfr-nav-radius': '9999px',
} as CSSProperties

/** Another look, from custom properties alone. */
export const Branded = {
  render: () => (
    <div className="grid gap-6 sm:grid-cols-2" style={brand}>
      <SidebarFrame className="h-96">
        <Sidebar sections={workspace} currentPath="/inbox" className="flex!" />
      </SidebarFrame>
      <SidebarFrame className="h-96">
        <Sidebar sections={workspace} currentPath="/inbox" collapsed className="flex!" />
      </SidebarFrame>
    </div>
  ),
}
