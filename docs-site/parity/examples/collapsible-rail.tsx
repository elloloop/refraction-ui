import { Button } from '@refraction-ui/react-button'
import { CollapsibleRail, RailBackdrop, RailEdgeToggle, useCollapsibleRail, type RailTone } from '@refraction-ui/react-collapsible-rail'
import type { Examples } from '../main'
import { Mail, Plus } from '../icons'

const entries = [
  ['Inbox', Mail],
  ['New letter', Plus],
] as const

function Page({ tone = 'default', small }: { tone?: RailTone; small?: boolean }) {
  const rail = useCollapsibleRail({ defaultCollapsed: small })
  const { collapsed, open, mobile } = rail.state
  return (
    <div className="relative flex h-80 overflow-hidden [transform:translateZ(0)]">
      {mobile && open && <RailBackdrop aria-label="Close navigation" onClick={rail.close} />}
      <CollapsibleRail
        collapsed={collapsed}
        open={open}
        mobile={mobile}
        onClick={rail.onChromeClick}
        className={tone === 'tertiary' ? 'bg-tertiary text-tertiary-foreground' : 'border-e border-border bg-card'}
      >
        <RailEdgeToggle tone={tone} collapsed={collapsed} open={open} onClick={rail.toggle} />
        <div className="flex h-12 items-center px-5 text-[length:0.875rem] leading-5 font-semibold">{collapsed ? 'N' : 'Northwind'}</div>
        {entries.map(([name, Icon]) => (
          <div key={name} className="flex h-10 items-center gap-3 px-5 text-[length:0.875rem] leading-5">
            <span className="size-5 shrink-0"><Icon /></span>
            {!collapsed && name}
          </div>
        ))}
      </CollapsibleRail>
      <div className="min-w-0 flex-1 p-6 ps-8">
        {mobile ? (
          <Button variant="outline" onClick={rail.open}>Open navigation</Button>
        ) : (
          'The page'
        )}
      </div>
    </div>
  )
}

const examples: Examples = {
  wide: () => <Page />,
  collapsed: () => <Page small />,
  tertiary: () => <Page tone="tertiary" />,
  rtl: () => (
    <div dir="rtl">
      <Page />
    </div>
  ),
}
export default examples
