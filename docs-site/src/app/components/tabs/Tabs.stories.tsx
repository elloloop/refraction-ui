import type * as React from 'react'
import { Tabs, TabsContent, TabsList, TabsTrigger } from '@refraction-ui/react-tabs'
import { TabsExample } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Navigation/Tabs' }
export default meta

export const Default = { render: () => <TabsExample /> }

const views = [
  ['overview', 'Overview'],
  ['activity', 'Activity'],
  ['files', 'Files'],
  ['members', 'Members'],
] as const

function Views({ value, vertical = false }: { value: string; vertical?: boolean }) {
  return (
    <Tabs
      defaultValue={value}
      orientation={vertical ? 'vertical' : 'horizontal'}
      className={vertical ? 'flex items-start gap-6' : undefined}
    >
      <TabsList>
        {views.map(([id, name]) => (
          <TabsTrigger key={id} value={id} disabled={id === 'members'}>
            {name}
          </TabsTrigger>
        ))}
      </TabsList>
      {views.map(([id, name]) => (
        <TabsContent key={id} value={id} className={`text-sm text-muted-foreground ${vertical ? 'py-2' : 'mt-4'}`}>
          What the {name.toLowerCase()} tab shows.
        </TabsContent>
      ))}
    </Tabs>
  )
}

const icon = (
  <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
    <path d="M3 7a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z" />
  </svg>
)

/** Chosen, resting and disabled tabs; with an icon; a list in a narrow place, and one under each other. */
export const Everything = {
  render: () => (
    <div className="grid gap-10">
      <TabsExample initial="notifications" />
      <Views value="overview" />
      <Tabs defaultValue="files">
        <TabsList>
          <TabsTrigger value="files">
            {icon}
            Files
          </TabsTrigger>
          <TabsTrigger value="shared">
            {icon}
            Shared
          </TabsTrigger>
        </TabsList>
      </Tabs>
      <div className="w-64">
        <Tabs defaultValue="overview">
          <TabsList>
            {views.map(([id, name]) => (
              <TabsTrigger key={id} value={id}>
                {name}
              </TabsTrigger>
            ))}
          </TabsList>
        </Tabs>
      </div>
      <Views value="activity" vertical />
    </div>
  ),
}

/** Another look, from custom properties alone: underlined tabs, and round ones in the brand's color. */
export const Branded = {
  render: () => (
    <div className="grid gap-10">
      <div
        style={
          {
            '--rfr-tabs-bg': 'transparent',
            '--rfr-tabs-radius': '0px',
            '--rfr-tabs-padding-x': '0px',
            '--rfr-tabs-padding-y': '0px',
            '--rfr-tabs-gap': '1.5rem',
            '--rfr-tabs-shadow': 'inset 0 -1px hsl(var(--border))',
            '--rfr-tabs-trigger-height': '2.5rem',
            '--rfr-tabs-trigger-padding-x': '0px',
            '--rfr-tabs-trigger-border-width': '0px',
            '--rfr-tabs-trigger-bg-hover': 'transparent',
            '--rfr-tabs-trigger-bg-active': 'transparent',
            '--rfr-tabs-trigger-shadow-active': 'inset 0 -2px hsl(var(--primary))',
          } as React.CSSProperties
        }
      >
        <Views value="activity" />
      </div>
      <div
        style={
          {
            '--rfr-tabs-radius': '9999px',
            '--rfr-tabs-trigger-padding-x': '1.25rem',
            '--rfr-tabs-trigger-bg-active': 'hsl(var(--primary))',
            '--rfr-tabs-trigger-fg-active': 'hsl(var(--primary-foreground))',
            '--rfr-tabs-trigger-border-active': 'transparent',
          } as React.CSSProperties
        }
      >
        <Views value="overview" />
      </div>
    </div>
  ),
}
