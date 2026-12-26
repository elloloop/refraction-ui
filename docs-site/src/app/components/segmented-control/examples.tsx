'use client'

import { useState } from 'react'
import {
  SegmentedControl,
  SegmentedControlItem,
} from '@refraction-ui/react-segmented-control'
import { GridIcon, ListIcon } from './icons'

interface SegmentedControlExamplesProps {
  section: 'basic' | 'sizes' | 'icons'
}

export function SegmentedControlExamples({
  section,
}: SegmentedControlExamplesProps) {
  const [view, setView] = useState('week')

  if (section === 'basic') {
    return (
      <div className="rounded-xl border border-border bg-card p-8">
        <div className="flex flex-col items-start gap-4">
          <SegmentedControl
            aria-label="View range"
            value={view}
            onValueChange={setView}
          >
            <SegmentedControlItem value="day">Day</SegmentedControlItem>
            <SegmentedControlItem value="week">Week</SegmentedControlItem>
            <SegmentedControlItem value="month">Month</SegmentedControlItem>
          </SegmentedControl>
          <span className="text-xs text-muted-foreground font-medium">
            Selected: {view}
          </span>
        </div>
      </div>
    )
  }

  if (section === 'sizes') {
    return (
      <div className="rounded-xl border border-border bg-card p-8">
        <div className="flex flex-wrap items-start gap-8">
          <div className="flex flex-col items-start gap-2.5">
            <SegmentedControl aria-label="Size sm" defaultValue="a" size="sm">
              <SegmentedControlItem value="a">Left</SegmentedControlItem>
              <SegmentedControlItem value="b">Center</SegmentedControlItem>
              <SegmentedControlItem value="c">Right</SegmentedControlItem>
            </SegmentedControl>
            <span className="text-xs text-muted-foreground font-medium">sm</span>
          </div>
          <div className="flex flex-col items-start gap-2.5">
            <SegmentedControl aria-label="Size md" defaultValue="a" size="md">
              <SegmentedControlItem value="a">Left</SegmentedControlItem>
              <SegmentedControlItem value="b">Center</SegmentedControlItem>
              <SegmentedControlItem value="c">Right</SegmentedControlItem>
            </SegmentedControl>
            <span className="text-xs text-muted-foreground font-medium">
              md (default)
            </span>
          </div>
        </div>
      </div>
    )
  }

  // section === 'icons'
  return (
    <div className="rounded-xl border border-border bg-card p-8">
      <SegmentedControl aria-label="Layout" defaultValue="grid">
        <SegmentedControlItem value="list">
          <ListIcon />
          List
        </SegmentedControlItem>
        <SegmentedControlItem value="grid">
          <GridIcon />
          Grid
        </SegmentedControlItem>
      </SegmentedControl>
    </div>
  )
}
