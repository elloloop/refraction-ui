'use client'

import * as React from 'react'
import { HierarchyCanvas, type HierarchyOrientation } from '@refraction-ui/react-hierarchy-canvas'
import { Button } from '@refraction-ui/react-button'
import { Card } from '@refraction-ui/react-card'
import { NativeSelect } from '@refraction-ui/react-native-select'
import { cast, Face, type CastMember } from '../cast'

const items = [
  { id: 'Product' },
  { id: 'Design', parentId: 'Product' },
  { id: 'Engineering', parentId: 'Product' },
  { id: 'Research', parentId: 'Design' },
  { id: 'Systems', parentId: 'Engineering' },
  { id: 'Applications', parentId: 'Engineering' },
]
const teams: Record<string, { lead: CastMember; people: number }> = {
  Product: { lead: 'grace', people: 24 },
  Design: { lead: 'ada', people: 6 },
  Engineering: { lead: 'margaret', people: 18 },
  Research: { lead: 'alan', people: 3 },
  Systems: { lead: 'barbara', people: 7 },
  Applications: { lead: 'edsger', people: 9 },
}
const geometry = { width: 224, height: 112, levelGap: 48 }

function TeamCard({ id, children }: { id: string; children?: React.ReactNode }) {
  const { lead, people } = teams[id]
  return (
    <Card className="flex h-full flex-col justify-center gap-2.5 px-4 py-3">
      <span className="flex items-center gap-2.5">
        <Face who={lead} size="sm" />
        <span className="min-w-0">
          <span className="block truncate text-sm font-semibold leading-5">{id}</span>
          <span className="block truncate text-xs leading-4 text-muted-foreground">{cast[lead]}</span>
        </span>
      </span>
      {children ?? <span className="text-xs tabular-nums text-muted-foreground">{`${people} people`}</span>}
    </Card>
  )
}

export function HierarchyCanvasExample({
  initialOrientation = 'vertical',
}: {
  initialOrientation?: HierarchyOrientation
}) {
  const [orientation, setOrientation] = React.useState(initialOrientation)
  const [scale, setScale] = React.useState(1)
  const [expanded, setExpanded] = React.useState(true)
  return (
    <div className="space-y-3">
      <div className="flex flex-wrap items-center gap-3">
        <NativeSelect
          aria-label="Hierarchy direction"
          value={orientation}
          onChange={(event) => setOrientation(event.target.value as HierarchyOrientation)}
        >
          <option value="vertical">Top down</option>
          <option value="horizontal">Left to right</option>
        </NativeSelect>
        <Button variant="outline" onClick={() => setScale(scale === 1 ? 0.8 : 1)}>
          {scale === 1 ? 'Zoom out' : 'Reset zoom'}
        </Button>
      </div>
      <HierarchyCanvas
        role="group"
        aria-label="Product organization"
        className="h-[31rem] rounded-[var(--card-radius,var(--radius))] border border-border bg-background"
        orientation={orientation}
        scale={scale}
        items={expanded ? items : items.slice(0, 1)}
        geometry={geometry}
        renderItem={(id) => (
          <TeamCard id={id}>
            {id === 'Product' ? (
              <Button variant="outline" size="xs" className="self-start" onClick={() => setExpanded(!expanded)}>
                {expanded ? 'Hide teams' : 'Show teams'}
              </Button>
            ) : undefined}
          </TeamCard>
        )}
      />
    </div>
  )
}
