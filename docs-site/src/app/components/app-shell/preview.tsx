import type { CSSProperties } from 'react'
import { AppShell } from '@refraction-ui/react-app-shell'
import { Badge, type BadgeVariant } from '@refraction-ui/react-badge'
import { Button } from '@refraction-ui/react-button'
import { LineChart } from '@refraction-ui/react-line-chart'
import { cast, Face, Glyph, type CastMember, type GlyphName } from '../cast'

const links: [icon: GlyphName, name: string, count?: number][] = [
  ['home', 'Overview'],
  ['inbox', 'Inbox', 4],
  ['chart', 'Reports'],
  ['people', 'Customers'],
  ['calendar', 'Calendar'],
  ['settings', 'Settings'],
]

const numbers = [
  { name: 'Revenue', value: '$48,200', change: '+12%', variant: 'success' },
  { name: 'Orders', value: '1,284', change: '+4%', variant: 'success' },
  { name: 'Refunds', value: '18', change: '−2%', variant: 'secondary' },
] satisfies { name: string; value: string; change: string; variant: BadgeVariant }[]

const orders: [who: CastMember, what: string, amount: string][] = [
  ['katherine', 'Enterprise plan', '$4,820'],
  ['grace', 'Team plan', '$2,460'],
]

const look = {
  '--rfr-app-shell-gutter': '1rem',
  '--rfr-app-shell-gutter-sm': '1rem',
  '--rfr-app-shell-gutter-lg': '1rem',
  '--rfr-app-shell-content-padding-y': '1rem',
} as CSSProperties

/** What the components page shows for App shell: a small dashboard in its three regions. */
export default function Preview() {
  return (
    <div
      className="h-[14.5rem] w-full overflow-hidden [--preview-rail:3.25rem] @md:[--preview-rail:9.5rem] rounded-[var(--card-radius,var(--radius))] border border-border bg-background [transform:translateZ(0)] @md:h-[26rem]"
      style={look}
    >
      {/* It never turns into its phone form: the picture is of a wide window. */}
      <AppShell
        className="h-full"
        config={{ mobileBreakpoint: 0, tabletBreakpoint: 0, sidebarWidth: 'var(--preview-rail)', headerHeight: '3rem' }}
      >
        <AppShell.Sidebar className="gap-1 p-2.5">
          <span className="mb-2 flex items-center gap-2 px-1 text-sm font-semibold">
            <span className="flex size-6 shrink-0 items-center justify-center rounded-[calc(var(--radius)-2px)] bg-primary text-xs text-primary-foreground">
              A
            </span>
            <span className="hidden @md:inline">Acme</span>
          </span>
          {links.map(([icon, name, count], i) => (
            <span
              key={name}
              className={`flex h-8 items-center gap-2 rounded-[calc(var(--radius)-2px)] px-2 text-[0.8125rem] ${i === 0 ? 'bg-accent font-medium text-accent-foreground' : 'text-muted-foreground'}`}
            >
              <Glyph name={icon} className="size-4 shrink-0" />
              <span className="hidden @md:inline">{name}</span>
              {count && (
                <span className="ms-auto hidden @md:block">
                  <Badge size="sm">{count}</Badge>
                </span>
              )}
            </span>
          ))}
        </AppShell.Sidebar>
        <AppShell.Main>
          <AppShell.Header>
            <span className="text-sm font-semibold text-foreground">Overview</span>
            <span className="ms-auto flex items-center gap-2.5">
              <Button size="xs">
                <Glyph name="plus" className="size-3" />
                New order
              </Button>
              <Face who="ada" />
            </span>
          </AppShell.Header>
          <AppShell.Content>
            <div className="grid grid-cols-2 gap-2.5 @md:grid-cols-3">
              {numbers.map(({ name, value, change, variant }, i) => (
                <div
                  key={name}
                  className={`rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-3 ${i === 2 ? 'hidden @md:block' : ''}`}
                >
                  <p className="text-xs leading-4 text-muted-foreground">{name}</p>
                  <p className="mt-1 text-base font-semibold leading-6 tabular-nums">{value}</p>
                  <Badge variant={variant} size="sm" className="mt-1">
                    {change}
                  </Badge>
                </div>
              ))}
            </div>
            <div className="mt-2.5 hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-3 @md:block">
              <p className="text-xs font-medium">Revenue by month</p>
              <LineChart
                ariaLabel="Revenue by month"
                className="mt-1"
                showLegend={false}
                area
                width={350}
                height={96}
                labels={['May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct']}
                series={[
                  { id: 'revenue', name: 'Revenue', data: [22, 27, 25, 36, 39, 48] },
                  { id: 'last', name: 'Last year', data: [18, 19, 23, 22, 28, 31] },
                ]}
              />
            </div>
            <ul className="mt-2.5 divide-y divide-border rounded-[var(--card-radius,var(--radius))] border border-border bg-card text-xs">
              {/* A small tile has room for one of them. */}
              {orders.map(([who, what, amount], i) => (
                <li key={who} className={`items-center gap-2 px-3 py-1.5 ${i === 0 ? 'hidden @md:flex' : 'flex'}`}>
                  <Face who={who} />
                  <span className="font-medium">{cast[who]}</span>
                  <span className="hidden text-muted-foreground @md:inline">{what}</span>
                  <span className="ms-auto tabular-nums">{amount}</span>
                </li>
              ))}
            </ul>
          </AppShell.Content>
        </AppShell.Main>
      </AppShell>
    </div>
  )
}
