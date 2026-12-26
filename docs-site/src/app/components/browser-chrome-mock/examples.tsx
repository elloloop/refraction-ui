'use client'

import { BrowserChromeMock } from '@refraction-ui/react-browser-chrome-mock'
import { Scenery, type Scene } from '../scenery'

interface BrowserChromeMockExamplesProps {
  section: 'basic' | 'status'
}

const FIGURES = [
  { name: 'Visitors', value: '18,204', change: '+6.1%' },
  { name: 'Sign-ups', value: '1,032', change: '+2.4%' },
  { name: 'Median visit', value: '3m 12s', change: '+0.8%' },
]

/** A page to put in the window, drawn in the colours of the theme. */
export function DashboardPage() {
  return (
    <div className="space-y-6 p-6">
      <p className="text-lg font-semibold tracking-tight text-foreground">This week</p>
      <dl className="grid gap-6 sm:grid-cols-3">
        {FIGURES.map((figure) => (
          <div key={figure.name} className="space-y-1">
            <dt className="text-xs text-muted-foreground">{figure.name}</dt>
            <dd className="text-2xl font-semibold tabular-nums tracking-tight text-foreground">{figure.value}</dd>
            <dd className="text-xs tabular-nums text-muted-foreground">{figure.change} on last week</dd>
          </div>
        ))}
      </dl>
    </div>
  )
}

/** A picture that is being sent or recorded, with what it is below it. */
export function VideoPage({ scene, title, line }: { scene: Scene; title: string; line: string }) {
  return (
    <div>
      <div className="h-40">
        <Scenery wide scene={scene} />
      </div>
      <div className="px-4 py-3">
        <p className="text-sm font-semibold text-foreground">{title}</p>
        <p className="mt-0.5 text-xs tabular-nums text-muted-foreground">{line}</p>
      </div>
    </div>
  )
}

export function BrowserChromeMockExamples({ section }: BrowserChromeMockExamplesProps) {
  if (section === 'basic') {
    return (
      <BrowserChromeMock url="app.example.com/dashboard">
        <DashboardPage />
      </BrowserChromeMock>
    )
  }

  if (section === 'status') {
    return (
      <div className="grid gap-6 sm:grid-cols-2">
        <BrowserChromeMock url="harbour.example/live" status="live">
          <VideoPage scene="sea" title="Sunrise over the north bay" line="1,204 people watching" />
        </BrowserChromeMock>
        <BrowserChromeMock url="harbour.example/studio" status="rec">
          <VideoPage scene="forest" title="A walk through the pine valley" line="02:41 recorded" />
        </BrowserChromeMock>
      </div>
    )
  }

  return null
}
