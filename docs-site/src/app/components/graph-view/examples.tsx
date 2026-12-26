'use client'

import * as React from 'react'
import { GraphView } from '@refraction-ui/react-graph-view'
import type { GraphNode, GraphEdge } from '@refraction-ui/react-graph-view'

interface GraphViewExamplesProps {
  section: 'learning-path' | 'states' | 'choose' | 'words'
}

const topics: GraphNode[] = [
  { id: 'arrays', x: 220, y: 64, label: 'Arrays', state: 'mastered' },
  { id: 'lists', x: 440, y: 64, label: 'Linked lists', state: 'mastered' },
  { id: 'recursion', x: 640, y: 64, label: 'Recursion', state: 'mastered' },
  { id: 'searching', x: 110, y: 184, label: 'Searching', state: 'mastered' },
  { id: 'sorting', x: 300, y: 184, label: 'Sorting', state: 'in-progress' },
  { id: 'trees', x: 540, y: 184, label: 'Trees', state: 'in-progress' },
  { id: 'heaps', x: 300, y: 304, label: 'Heaps', state: 'not-started' },
  { id: 'graphs', x: 480, y: 304, label: 'Graphs', state: 'not-started' },
  { id: 'dynamic', x: 680, y: 304, label: 'Dynamic programming', state: 'highlight' },
]

const edge = (source: string, target: string): GraphEdge => ({ id: `${source}-${target}`, source, target })

const steps: GraphEdge[] = [
  edge('arrays', 'searching'),
  edge('arrays', 'sorting'),
  edge('lists', 'trees'),
  edge('recursion', 'trees'),
  edge('sorting', 'heaps'),
  edge('trees', 'heaps'),
  edge('trees', 'graphs'),
  edge('recursion', 'dynamic'),
]

const stateNodes: GraphNode[] = [
  { id: 'mastered', x: 130, y: 64, label: 'Arrays', state: 'mastered' },
  { id: 'in-progress', x: 320, y: 64, label: 'Sorting', state: 'in-progress' },
  { id: 'not-started', x: 500, y: 64, label: 'Heaps', state: 'not-started' },
  { id: 'highlight', x: 690, y: 64, label: 'Graphs', state: 'highlight' },
]

const releases: GraphNode[] = [
  { id: 'design', x: 220, y: 48, label: 'Design', state: 'mastered' },
  { id: 'build', x: 220, y: 136, label: 'Build', state: 'in-progress' },
  { id: 'test', x: 130, y: 224, label: 'Test', state: 'highlight' },
  { id: 'docs', x: 310, y: 224, label: 'Help pages', state: 'not-started' },
]

export function GraphViewExamples({ section }: GraphViewExamplesProps) {
  if (section === 'learning-path') {
    return <GraphView nodes={topics} edges={steps} showLegend aria-label="Learning path" className="h-[25rem]" />
  }

  if (section === 'states') {
    return <GraphView nodes={stateNodes} edges={[]} showLegend aria-label="The four states" className="h-48" />
  }

  if (section === 'choose') {
    return <ChooseExample />
  }

  if (section === 'words') {
    return (
      <GraphView
        nodes={releases}
        edges={[edge('design', 'build'), edge('build', 'test'), edge('build', 'docs')]}
        showLegend
        labels={{ mastered: 'Done', 'in-progress': 'Under way', 'not-started': 'Planned', highlight: 'Next' }}
        aria-label="What a release needs"
        className="h-80"
      />
    )
  }

  return null
}

const labelOf = (id: string) => topics.find((topic) => topic.id === id)?.label ?? id

/** Press a topic to mark it, and to read what comes before and after it. */
function ChooseExample() {
  const [chosen, setChosen] = React.useState('trees')
  const nodes = topics.map((topic) => ({
    ...topic,
    state: topic.id === chosen ? ('highlight' as const) : ('not-started' as const),
  }))
  const before = steps.filter((step) => step.target === chosen).map((step) => labelOf(step.source))
  const after = steps.filter((step) => step.source === chosen).map((step) => labelOf(step.target))

  return (
    <div className="space-y-3">
      <GraphView
        nodes={nodes}
        edges={steps}
        onNodeClick={(node) => setChosen(node.id)}
        aria-label="Topics to choose from"
        className="h-[25rem]"
      />
      <p className="text-sm text-muted-foreground" aria-live="polite">
        <span className="font-medium text-foreground">{labelOf(chosen)}</span>
        {`. Learn first: ${before.join(', ') || 'nothing'}. Leads to: ${after.join(', ') || 'nothing yet'}.`}
      </p>
    </div>
  )
}
